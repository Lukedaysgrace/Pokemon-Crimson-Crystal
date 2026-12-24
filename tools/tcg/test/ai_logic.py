#!/usr/bin/env python3
"""Put the AI in front of one decision at a time, in the linked ROM.

usage: ai_logic.py

Each check sets a table by hand and calls one of the AI's routines. They are about
mistakes the original game makes (docs/tcg-port-progress.md has the list): most of
them fail in a ROM that has the original's AI.
"""

import re

from card_logic import Probe
from crimson import ROOT

PLAYER, OPPONENT = 0xc2, 0xc3
DECK, HAND, DISCARD, PRIZE, ARENA = 0, 1, 2, 8, 0x10
ASLEEP, PARALYZED, POISONED = 2, 3, 0x80
SECOND = 1
ACID = 9


def ids():
    text = (ROOT / 'tcg/src/constants/card_constants.asm').read_text(encoding='utf8')
    return {n: int(v, 16) for n, v in re.findall(r'^\s+const (\w+)\s*; \$([0-9a-f]+)', text, re.M)}


ID = ids()


class Mind(Probe):
    """The AI is the opponent here, as in the game."""

    def put(self, name, *values):
        at = self.addr(name)
        for i, v in enumerate(values):
            self.mem[at + i] = v

    def get(self, name, offset=0):
        return self.mem[self.addr(name) + offset]

    def side(self, who, play, hand=(), pile=(), discard=(), prizes=4):
        """play: [(card, HP, [energy cards], {duel variable: value})], the Arena first"""
        deck, place = [], []

        def add(card, where):
            deck.append(ID[card])
            place.append(where)
            return len(deck) - 1
        slots = [add(p[0], ARENA + i) for i, p in enumerate(play)]
        for i, p in enumerate(play):
            for e in p[2]:
                add(e, ARENA + i)
        held = [add(c, HAND) for c in hand]
        gone = [add(c, DISCARD) for c in discard]
        won = [add('GAMBLER', PRIZE) for _ in range(prizes)]
        left = [add(c, DECK) for c in pile]
        while len(deck) < 60:
            left.append(add('GAMBLER', DECK))
        at = lambda n: who + n
        self.put(at('Deck'), *[byte for card in deck for byte in (card & 0xff, card >> 8)])
        self.put(at('CardLocations'), *place)
        self.put(at('Hand'), *held)
        self.put(at('NumberOfCardsInHand'), len(held))
        self.put(at('PrizeCards'), *won)
        self.put(at('Prizes'), (1 << prizes) - 1)
        self.put(at('DeckCards'), *gone, *[i for i in range(60) if i not in gone and i not in left], *left)
        self.put(at('NumberOfCardsNotInDeck'), 60 - len(left))
        self.put(at('NumberOfCardsInDiscardPile'), len(gone))
        self.put(at('NumberOfPokemonInPlayArea'), len(play))
        self.put(at('ArenaCard'), *slots, *[0xff] * (7 - len(slots)))
        self.put(at('ArenaCardFlags'), *[0x80] * 6)
        self.put(at('ArenaCardHP'), *[p[1] for p in play], *[0] * (6 - len(play)))
        self.put(at('ArenaCardStage'), *[0] * 6)
        self.put(at('ArenaCardChangedType'), *[0] * 24)
        self.put(at('ArenaCardSubstatus1'), *[0] * 5)
        self.put(at('ArenaCardAttachedDefender'), *[0] * 12)
        self.put(at('ArenaCardStatus'), 0)
        self.put(at('ArenaCardDisabledAttackIndex'), *[0] * 8)
        for i, p in enumerate(play):
            for name, value in (p[3] if len(p) > 3 else {}).items():
                self.mem[self.addr(at(name)) + (0 if name in ('ArenaCardStatus', 'ArenaCardSubstatus2') else i)] = value
        self.index = {(who, c): deck.index(ID[c]) for c in (*[p[0] for p in play], *hand, *pile, *discard)}
        return self.index

    def table(self, mine, theirs, deck='FLOWER_POWER_DECK_ID', **more):
        self.put('hWhoseTurn', OPPONENT)
        self.put('wWhoseTurn', OPPONENT)
        for name in ('wAIDuelVars',):
            at, end = self.addr(name), self.addr(name + 'End')
            self.mem[at:end] = [0] * (end - at)
        self.put('wOpponentDeckID', DECKS[deck])
        self.put('hTempPlayAreaLocation_ff9d', 0)
        self.put('wPreviousAIFlags', 0)
        self.put('wCurrentAIFlags', 0)
        self.put('wAlreadyPlayedEnergy', 0)
        self.put('wAIPlayEnergyCardForRetreat', 0)
        self.put('wAIBarrierFlagCounter', 0)
        self.side('wPlayer', theirs, **{k[2:]: v for k, v in more.items() if k.startswith('p_')})
        return self.side('wOpponent', mine, **{k: v for k, v in more.items() if not k.startswith('p_')})

    def ask(self, name, **registers):
        self.run(name, **registers)
        assert self.get('hWhoseTurn') == OPPONENT, name + ' left the wrong side playing'
        return bool(self.reg.F & 0x10)

    def trap(self, *names):
        """Stop these routines from running, and count the calls. (They would draw.)"""
        self.calls = []
        for name in names:
            bank, address = self.tcg_sym[name]
            banks = range(0xc0, self.tcg_sym['TCGModes'][0] + 1) if name == 'AIMakeDecision' and address < 0x5c00 else [bank]
            for b in banks:
                self.mem[b, address] = 0xb7      # or a
                self.mem[b, address + 1] = 0xc9  # ret
                self.pb.hook_register(b, address, lambda n: self.calls.append((n, self.reg.A)), name)


def deck_ids():
    text = (ROOT / 'tcg/src/constants/deck_constants.asm').read_text(encoding='utf8')
    out = {n: int(v, 16) for n, v in re.findall(r'(\w+_DECK_ID)\s*(?:EQU \$|; \$)([0-9a-f]+)', text)}
    if not out:
        value = None
        for line in text.splitlines():
            m = re.match(r'\s*const_def\s*(\d*)', line)
            if m:
                value = int(m[1] or 0)
            m = re.match(r'\s*(?:const|deck_const|\w*const\w*) (\w+)', line)
            if m and value is not None:
                out[m[1] + ('' if m[1].endswith('_ID') else '_ID')] = value
                value += 1
    return out


DECKS = deck_ids()
G, F, W, L, P, X = ('%s_ENERGY' % n for n in ('GRASS', 'FIRE', 'WATER', 'LIGHTNING', 'PSYCHIC', 'FIGHTING'))
failed = 0


def expect(what, got, want):
    global failed
    if got != want:
        failed += 1
        print('WRONG  %s: %s, not %s' % (what, got, want))
    else:
        print('ok     %s' % what)


def retreat(c):
    me = [('RATTATA', 30, [X]), ('MACHOP', 50, [])]
    for name, value, carry in (('ArenaCardStatus', 0, False), ('ArenaCardStatus', POISONED, False), ('ArenaCardStatus', 1, False),
                               ('ArenaCardStatus', ASLEEP, True), ('ArenaCardStatus', PARALYZED, True),
                               ('ArenaCardSubstatus2', ACID, True), ('ArenaCardSubstatus2', 1, False)):
        c.table([(*me[0], {name: value}), me[1]], [('CHANSEY', 120, [])])
        expect('retreating with %s = %d is forbidden: %s' % (name, value, carry),
               c.ask('AITryToRetreat', a=1) and not c.calls, carry)
        expect('... and is tried otherwise', bool(c.calls), not carry)
        c.calls.clear()
    c.table([('CLEFAIRY_DOLL', 10, [], {'ArenaCardSubstatus2': ACID}), me[1]], [('CHANSEY', 120, [])])
    c.ask('AITryToRetreat', a=1)
    expect('Clefairy Doll can be discarded in spite of Acid', len(c.calls) > 0, True)
    c.calls.clear()


def switch_to(c):
    # Mew Lv8 is for the other side's evolved cards. The AI's own deck has something
    # else at the same place in the deck.
    scores = {}
    for foe in ('MACHOKE', 'RATTATA'):
        c.table([('RATTATA', 30, []), ('MEW_LV8', 40, []), ('MEOWTH_LV15', 50, [])], [(foe, 30, [])])
        c.ask('AIDecideBenchPokemonToSwitchTo')
        scores[foe] = c.get('wPlayAreaAIScore', 1)
    expect('Mew Lv8 is worth more against an evolved card', scores['MACHOKE'] > scores['RATTATA'], True)
    # the decks' own lists
    scores = []
    for deck, table in (('LEGENDARY_DRAGONITE_DECK_ID', 'LegendaryDragonite'), ('FLOWER_POWER_DECK_ID', None)):
        c.table([('RATTATA', 30, []), ('MAGIKARP', 30, [])], [('CHANSEY', 120, [])], deck=deck)
        if table:
            c.ask('AIActionTable_%s.store_list_pointers' % table)
        c.ask('AIDecideBenchPokemonToSwitchTo')
        scores.append(c.get('wPlayAreaAIScore', 1))
    expect('Legendary Dragonite would rather not switch to Magikarp', scores[1] - scores[0], 5)
    for f in ('IMRonald', 'FlowerPower', 'ZappingSelfdestruct', 'InvincibleRonald', 'LegendaryDragonite', 'WondersOfScience',
              'FireCharge', 'GoGoRainDance', 'LegendaryArticuno', 'StrangePsyshock', 'RockCrusher', 'FirstStrike',
              'LegendaryRonald', 'PowerfulRonald', 'LegendaryZapdos', 'LegendaryMoltres'):
        name = next(n for n in c.tcg_sym if n.lower() == ('AIActionTable_%s.store_list_pointers' % f).lower())
        c.put('wAICardListRetreatBonus', 0, 0)
        c.ask(name)
        at = c.tcg_sym[name.replace('store_list_pointers', 'list_retreat')][1]
        got = c.get('wAICardListRetreatBonus') | c.get('wAICardListRetreatBonus', 1) << 8
        expect('%s has its retreat list' % f, got, at)


def powers(c):
    # Shift: a Venomoth that is already of that type doesn't make a Pokemon of that type
    c.table([('VENOMOTH', 70, [], {'ArenaCardChangedType': 0x80 | 4})], [('CHANSEY', 120, [])])
    c.put('wAIDefendingPokemonWeakness', 0x80 >> 4)
    expect('Shift counts the type a Pokemon has changed to', c.ask('HandleAIShift.CheckWhetherTurnDuelistHasColor'), True)
    c.table([('VENOMOTH', 70, []), ('MACHOP', 50, [])], [('CHANSEY', 120, [])])
    c.put('wAIDefendingPokemonWeakness', 0x80 >> 4)
    expect('Shift finds a type on the Bench', c.ask('HandleAIShift.CheckWhetherTurnDuelistHasColor'), True)
    for card in ('CLEFAIRY_DOLL', 'MYSTERIOUS_FOSSIL', 'BULBASAUR'):
        c.table([('VENOMOTH', 70, []), (card, 10, [])], [('CHANSEY', 120, [])])
        c.put('wAIDefendingPokemonWeakness', 0x80 >> 4)
        expect('Shift: %s is not a Fighting Pokemon' % card, c.ask('HandleAIShift.CheckWhetherTurnDuelistHasColor'), False)
    # Cowardice
    for flags, used in ((0x80, True), (0, False)):
        c.table([('RATTATA', 30, []), ('TENTACOOL', 10, [], {'ArenaCardFlags': flags})], [('CHANSEY', 120, [])],
                deck='LEGENDARY_MOLTRES_DECK_ID')
        c.calls.clear()
        c.ask('HandleAICowardice')
        expect('Cowardice with Tentacool %s' % ('played earlier' if flags else 'played this turn'), bool(c.calls), used)
    c.calls.clear()
    c.table([('BULBASAUR', 40, []), ('CHARMANDER', 50, []), ('TENTACOOL', 10, [])], [('CHANSEY', 120, [])],
            deck='LEGENDARY_MOLTRES_DECK_ID')
    c.ask('HandleAICowardice')
    expect('Cowardice is found behind other Pokemon', bool(c.calls), True)
    c.calls.clear()


def trainers(c):
    def decide(name, card, mine, theirs, deck='FLOWER_POWER_DECK_ID', **more):
        i = c.table(mine, theirs, deck, hand=[card, *more.pop('others', ())], **more)
        c.put('wAITrainerCardToPlay', i['wOpponent', card])
        return c.ask(name)
    # Defender
    for hp, use in ((10, True), (20, False)):
        expect('Defender at %d HP against Rage for 10' % hp, decide(
            'AIDecide_Defender_Phase13', 'DEFENDER', [('SQUIRTLE', hp, [])], [('CUBONE', 40, [X, X])]), use)
    # PlusPower does nothing for an attack without damage
    expect('PlusPower for Spit Poison at 10 HP', decide(
        'AIDecide_PlusPower_Phase13', 'PLUSPOWER', [('GLOOM', 60, [G])], [('CHANSEY', 10, [])]), False)
    expect('PlusPower for Tackle at 20 HP', decide(
        'AIDecide_PlusPower_Phase13', 'PLUSPOWER', [('CATERPIE', 40, [G])], [('CHANSEY', 20, [])]), True)
    # Energy Removal
    use = decide('AIDecide_EnergyRemoval', 'ENERGY_REMOVAL', [('SQUIRTLE', 40, [])], [('SNORLAX', 90, [X])])
    expect("Energy Removal takes the Active Pokemon's only Energy", (use, c.reg.A), (True, 0))
    expect('... and has nothing to take when there is none', decide(
        'AIDecide_EnergyRemoval', 'ENERGY_REMOVAL', [('SQUIRTLE', 40, [])], [('SNORLAX', 90, [])]), False)
    # Full Heal
    attacker, helpless = [('CATERPIE', 40, [G])], [('CATERPIE', 40, []), ('MACHOP', 50, [])]
    for status in (ASLEEP, PARALYZED):
        for side, use in ((attacker, True), ([helpless[0]], False)):
            expect('Full Heal for %d with%s an attack' % (status, '' if use else 'out'), decide(
                'AIDecide_FullHeal', 'FULL_HEAL', [(*side[0], {'ArenaCardStatus': status}), *side[1:]],
                [('CHANSEY', 120, [])]), use)
            expect('... and the condition is still there', c.get('wOpponentArenaCardStatus'), status)
    # Energy Retrieval must not pay with itself
    for card, routine, others in (('ENERGY_RETRIEVAL', 'AIDecide_EnergyRetrieval', ('ENERGY_RETRIEVAL', 'BILL')),
                                  ('SUPER_ENERGY_RETRIEVAL', 'AIDecide_SuperEnergyRetrieval', ('SUPER_ENERGY_RETRIEVAL', 'BILL', 'BILL'))):
        i = c.table([('SQUIRTLE', 40, [])], [('CHANSEY', 120, [])], hand=[card, *others], discard=[W, W, W])
        c.put('wAITrainerCardToPlay', i['wOpponent', card])
        expect('%s: no second copy of anything' % card, c.ask(routine), False)
        i = c.table([('SQUIRTLE', 40, [])], [('CHANSEY', 120, [])], hand=[card, 'POTION', 'POTION', 'BILL', 'BILL'], discard=[W, W, W])
        c.put('wAITrainerCardToPlay', i['wOpponent', card])
        use, paid = c.ask(routine), c.reg.A
        expect('%s: pays with a duplicate' % card, use and paid != i['wOpponent', card], True)
    # Professor Oak in the Legendary Articuno deck, without any Energy in the hand
    c.table([('SEEL', 60, []), ('CHANSEY', 120, []), ('LAPRAS', 80, [])], [('CHANSEY', 120, [])], 'LEGENDARY_ARTICUNO_DECK_ID',
            hand=['PROFESSOR_OAK'])
    expect('Legendary Articuno: Professor Oak with nothing else to play', c.ask('AIDecide_ProfessorOak'), True)
    c.ask('CountOppEnergyCardsInHand')
    expect('... no Energy counts as none', c.reg.A, 0)
    # Gust of Wind: brings out the one that is weak to the AI's card
    use = decide('AIDecide_GustOfWind', 'GUST_OF_WIND', [('SQUIRTLE', 40, [W, W])],
                 [('CHANSEY', 120, []), ('BULBASAUR', 40, [G, G]), ('CHARMANDER', 50, [F])])
    expect('Gust of Wind brings out the weak one', (use, c.reg.A), (True, 2))
    # Dragonite Lv41 for a Dratini in the Arena with little damage
    for hurt, use in ((10, False), (30, False)):
        i = c.table([('DRATINI', 40 - hurt, [G] * 3)], [('CHANSEY', 120, [])], hand=['POKEMON_BREEDER', 'DRAGONITE_LV41'])
        expect('Pokemon Breeder: Dragonite Lv41 with %d damage' % hurt, c.ask('AIDecide_PokemonBreeder'), use)


def attack(c):
    # PlusPower was played for the first attack of Doduo. Dodrio has a Pokemon Power there.
    for flag, index in ((1, 0), (1, 1), (0, 0)):
        c.table([('DODRIO', 70, [X] * 4)], [('CHANSEY', 120, [])])
        c.put('wPreviousAIFlags', flag)
        c.put('wAIPlusPowerAttack', index)
        used = c.ask('AIProcessButDontUseAttack')
        expect('PlusPower %d for attack %d: Dodrio attacks with Rage' % (flag, index), (used, c.get('wSelectedAttack')), (True, SECOND))
    c.put('wPreviousAIFlags', 0xff)
    c.ask('AIForgetPlusPowerAttack')
    expect('only the PlusPower flag is forgotten', c.get('wPreviousAIFlags'), 0xfe)
    # no Energy is needed, so none is found
    c.table([('CATERPIE', 40, [G])], [('CHANSEY', 120, [])], hand=[G])
    c.put('wSelectedAttack', 0)
    expect('nothing to look for with enough Energy', c.ask('LookForEnergyNeededForAttackInHand'), False)
    c.table([('CATERPIE', 40, [])], [('CHANSEY', 120, [])], hand=[G])
    expect('Energy is found when it is needed', c.ask('LookForEnergyNeededForAttackInHand'), True)
    # attaching to the Bench counts a knock-out too
    score = {}
    for hp in (20, 120):
        c.table([('RATTATA', 30, []), ('SQUIRTLE', 40, [])], [('CHANSEY', hp, [])], hand=[W])
        c.put('hTempPlayAreaLocation_ff9d', 1)
        c.put('wTempAI', 0xff)
        c.put('wAIScore', 128)
        c.ask('DetermineAIScoreOfAttackEnergyRequirement', a=0)
        score[hp] = c.get('wAIScore')
    expect('Energy for a Benched card that could knock out', score[20] - score[120], 0 if 20 > 10 else 20)
    score = {}
    for hp in (10, 120):
        c.table([('RATTATA', 30, []), ('SQUIRTLE', 40, [])], [('CHANSEY', hp, [])], hand=[W])
        c.put('hTempPlayAreaLocation_ff9d', 1)
        c.put('wTempAI', 0xff)
        c.put('wAIScore', 128)
        c.ask('DetermineAIScoreOfAttackEnergyRequirement', a=0)
        score[hp] = c.get('wAIScore')
    expect('... is worth 20 more', score[10] - score[120], 20)


def evolve(c):
    c.trap('AIMakeDecision')
    # Chansey's Double-edge does 80: Machoke (80 HP) would live with 10 damage less
    for hurt, name in ((0, 'survives'),):
        c.table([('SQUIRTLE', 40 - hurt, [W])], [('HITMONCHAN', 70, [X] * 3)], hand=['WARTORTLE'])
        c.put('wAIScore', 0)
        c.ask('AIDecideEvolution')
        expect('evolving gives %d more HP' % c.get('wEvolutionHPDifference'), c.get('wEvolutionHPDifference'), 30)
        expect('... and the HP is put back', c.get('wOpponentArenaCardHP'), 40 - hurt)


def main():
    c = Mind()
    try:
        c.trap('AIMakeDecision')
        retreat(c)
        switch_to(c)
        powers(c)
        trainers(c)
        attack(c)
        evolve(c)
    finally:
        c.close()
    print('%d wrong' % failed)
    raise SystemExit(failed > 0)


if __name__ == '__main__':
    main()
