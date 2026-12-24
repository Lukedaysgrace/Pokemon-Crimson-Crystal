#!/usr/bin/env python3
"""Does every attack do what its card says?

usage: card_effects.py [--card ID ...] [--verbose]

The other tests compare the port with the original game. This one knows nothing about
the original: it reads the text printed on each card in tcg/src, works out from the
words what should happen, uses the attack in tcg_standalone.gbc (make tcg-standalone)
with every coin landing on heads, on tails and on heads-then-tails, and looks at the
damage, the special conditions, the Energy cards and both Benches.

An attack whose text has something in it that this doesn't know is wrong, so that nothing
passes by being skipped. What is left to luck (Mystery Attack) only has to end the turn.
"""

import argparse
import io
import re
import sys
from pathlib import Path

from lockstep import ROOT, Port, symbols

SRC = ROOT / 'tcg/src'
TYPES = {n: i for i, n in enumerate('FIRE GRASS LIGHTNING WATER FIGHTING PSYCHIC COLORLESS'.split())}
ENERGY = {0: 2, 1: 1, 2: 4, 3: 3, 4: 5, 5: 6}  # type -> card, checked in read_cards
ARENA = 0x10
CONDITION = {'Confused': 1, 'Asleep': 2, 'Paralyzed': 3}


# reading the cards ----------------------------------------------------------

def read_texts():
    texts, name = {}, None
    for path in sorted((SRC / 'text').glob('text*.asm')):
        for line in path.read_text(encoding='utf8').splitlines():
            m = re.match(r'(\w+):', line)
            if m:
                name, texts[m[1]] = m[1], ''
            m = re.match(r'\s+(?:text|line|cont|para)\s+"(.*)"', line)
            if m and name:
                texts[name] = (texts[name] + ' ' + m[1]).strip()
    return texts


def card_blocks():
    """label, body, label, body... of the cards of both games."""
    blocks = ['']
    for name in ('data/cards.asm', 'data/cards_gr.asm'):
        blocks += re.split(r'^(\w+)Card:$', (SRC / name).read_text(encoding='utf8'), flags=re.M)[1:]
    return blocks


def read_ids(memory, address):
    """The 60 card IDs of a deck, two bytes each."""
    b = bytes(memory[address:address + 120])
    return [b[i] | b[i + 1] << 8 for i in range(0, 120, 2)]


def id_bytes(ids):
    return [b for i in ids for b in (i & 255, i >> 8)]


def read_cards():
    texts, ids, cards, lines = read_texts(), {}, {}, None
    for name, value in re.findall(r'^\s+const (\w+)\s*; \$([0-9a-f]+)',
                                  (SRC / 'constants/card_constants.asm').read_text(encoding='utf8'), re.M):
        ids[name] = int(value, 16)
    for type_, card in ENERGY.items():
        ENERGY[type_] = ids[[n for n, i in TYPES.items() if i == type_][0] + '_ENERGY']
    blocks = card_blocks()
    for label, body in zip(blocks[1::2], blocks[2::2]):
        lines = [l.strip() for l in body.splitlines() if l.strip()]
        value = lambda l: l.split(';')[0].strip().split(None, 1)[1]
        text = lambda l: texts[value(l)] if l.startswith('tx') else ''
        kind = value(lines[0])
        if not kind.startswith('TYPE_PKMN'):
            continue
        number = next(ids[value(l)] for l in lines if l.startswith('dw') and value(l) in ids)
        attacks = []
        for i, line in enumerate(lines):
            if re.match(r'; attack \d', line):
                a = lines[i + 1:i + 13]
                cost = [0] * 7
                if value(a[0]) != '0':
                    parts = [p.strip() for p in value(a[0]).split(',')]
                    for t, n in zip(parts[::2], parts[1::2]):
                        cost[TYPES[t]] = int(n)
                attacks.append({'cost': cost, 'name': text(a[1]), 'text': re.sub(r'\s+', ' ', text(a[2]) + ' ' + text(a[3])).strip(),
                                'damage': int(value(a[4])), 'kind': value(a[5])})
        cards[number] = {'name': label, 'type': TYPES[kind[len('TYPE_PKMN_'):]], 'attacks': attacks,
                         'hp': next(int(value(l)) for l in lines if '; hp' in l),
                         'names': texts[value(next(l for l in lines if '; name' in l))]}
    return cards, ids


# the rules, from the text -----------------------------------------------------

class Expected:
    """What the text says for a run of coins (a function of how many were tossed)."""

    def __init__(self, card, attack, coins, setup):
        text = re.sub(r' ?\([^()]*\)', '', attack['text'])  # what is in brackets are reminders
        text = text.replace('Pokémon.Switch', 'Pokémon. Switch')
        self.damage, self.status, self.own_status, self.recoil = attack['damage'], 0, 0, 0
        self.healed, self.discarded, self.unknown = 0, 0, []
        self.bench = [0, 0]  # to each of the user's, and of the other side's
        self.stolen = 0
        self.one = [0, 0]  # damage to one Pokemon: of the other's Bench, or of anybody
        self.switched = {}  # who has somebody else in the Arena: True or False
        self.count = 0  # Pokemon put onto the user's Bench
        self.hand = 0
        heads = coins[0] == 'heads'
        Expected.missed = 'tails' in coins[:2]
        for sentence in re.split(r'(?<=[.;]) ', text):
            self.sentence(sentence.strip(' .;'), heads, coins, card, attack, setup)
        if self.nothing(text, heads):
            self.damage = self.status = self.recoil = 0
            self.switched = {}
        if self.healed == 'half':
            self.healed = -(-self.damage // 20) * 10
        elif self.healed == 'damage':
            self.healed = self.damage
        self.healed = min(self.healed, setup['hurt'])

    @staticmethod
    def nothing(text, heads):
        return not heads and re.search(r'If tails, this attack does nothing', text) or \
            re.search(r'If at least one of them is tails, this attack does nothing', text) and Expected.missed

    def sentence(self, s, heads, coins, card, attack, setup):
        name = card['names']
        m = re.match(r'(If heads|if heads|If tails|if tails)(?:,? and if ([^,]*))?, (.*)', s)
        when = True
        if m:
            when, s = heads == (m[1].lower() == 'if heads'), m[3]
        if not s or re.match(r"Flip (a|2|3|4|8|9) coins?$|If at least one of them is tails|Benching either Pokémon ends|Your opponent flips a coin$|Flip a coin until|Flip a number of coins|"
                             r"Unless all damage|You can't add more|this attack does nothing|"
                             r"Don't apply Weakness", s) and 'you may remove' not in s:
            return
        amount = lambda pattern: re.search(pattern, s)
        m = amount(r'^this attack does (\d+) additional damage$')
        if m:
            self.damage += int(m[1]) * when
            return
        m = amount(r'^This attack does (\d+) damage plus (\d+) (?:more )?damage (?:times the number of|for each) heads$')
        if m:
            self.damage = int(m[1]) + int(m[2]) * sum(c == 'heads' for c in coins[:setup['tosses']])
            return
        m = amount(r"^Does (\d+) extra damage for each <WATER> Energy attached to this Pokémon but not used")
        if m:
            self.damage += int(m[1]) * min(2, setup['extra'])
            return
        m = amount(r'^This Pokémon does (\d+) damage to itself$')
        if m:
            self.recoil = int(m[1])
            return
        m = amount(r'^this attack does no damage to the Defending Pokémon and .* does (\d+) damage to itself$')
        if m:
            if when:
                self.damage, self.recoil = 0, int(m[1])
            return
        if re.search(r'^Discard 1 <FIRE> Energy card in order to use this attack$', s):
            self.discarded = 1
            return
        if re.match(r"If you get 2 or more heads, .* is now Confused", s):
            self.own_status |= sum(c == 'heads' for c in coins[:setup['tosses']]) >= 2
            return
        if re.match(r'After dealing damage, .* is now Asleep$', s):
            self.own_status |= 2
            return
        if re.match(r'the Defending Pokémon is now Asleep and this attack does 10 damage to each', s):
            if when:
                self.status, self.bench[1] = 2, 10
            return
        if re.match(r'Both the Defending Pokémon and .* are now Asleep$', s):
            self.status = self.own_status = 2
            return
        if re.match(r'(this attack|This attack) does (\d+) damage plus (\d+) more damage and the Defending', s):
            if when:  # Sticky Hands
                self.damage, self.status = 30, 3
            return
        if re.search(r'switch it with the Defending Pokémon$', s) and re.match('choose 1', s):
            self.switched['foe'] = when
            return
        if re.match(r'If this Pokémon has any damage counters on it, you may remove 1 of them', s):
            self.healed = 10
            return
        if re.match(r'Search your deck for a <\w+> Energy card and attach it to', s):
            self.discarded = -1
            return
        if re.match(r"This attack's damage isn't affected by", s):
            return
        if re.search(r'fewer (damage counters|than 3 Benched Pokémon|Basic Pokémon)', s) or \
                re.search(r"^Shuffle your deck|shuffles? his or her deck afterward$|^This attack can't be used if|"
                          r"^Choose a Pokémon other than|^If the Defending Pokémon isn't Colorless|"
                          r"^For each of your opponent's Benched Pokémon, flip a coin|^You may discard any number", s) \
                and 'does 10 damage' not in s:
            return
        if re.search(r'he or she chooses 1 of them and switches it|choose 1 of them and switch it', s):
            if when:
                self.switched['foe'] = True
            return
        if re.match(r'Switch %s with 1 of your Benched' % re.escape(name), s):
            self.switched['me'] = True
            return
        m = amount(r'choose 1 of them and this attack does (\d+) damage to it$')
        if m:
            self.one[0] = int(m[1])
            return
        m = amount(r"Does (\d+) damage to 1 of your opponent's Pokémon chosen at random|This attack does (\d+) damage to that Pokémon$")
        if m:
            self.one[1] = int(m[1] or m[2])
            return
        m = amount(r"^this attack does (\d+) damage to that Pokémon$")
        if m:  # a coin for each
            self.each = [int(m[1]) * (c == 'heads') for c in coins[:2]]
            return
        m = amount(r'^Then, .* does (\d+) damage times the number of tails to itself')
        if m:
            self.recoil = int(m[1]) * sum(c == 'tails' for c in coins[:2])
            return
        m = amount(r"^Choose 3 of your opponent's Benched Pokémon and this attack does (\d+) damage to each")
        if m:
            self.bench[1] = int(m[1])
            return
        m = amount(r'does (\d+) damage to each Benched Pokémon of the same type as the Defending')
        if m:  # the other's Squirtle is, and nobody else. Blastoise is weak to it
            self.damage *= 2
            self.each = [int(m[1]), 0]
            return
        if re.match(r'Search your deck for .* put it onto your Bench', s):
            self.count = 1
            return
        if s.startswith('Each player fills his or her Bench'):
            self.count = 3
            return
        if s.startswith('Search your deck for a basic Energy card and attach it'):
            self.discarded = -1  # it comes to the only one that can use it, or to another
            return
        m = amount(r'^Does (\d+) damage plus (\d+) more damage for each damage counter on the Defending')
        if m:
            self.damage = int(m[1]) + int(m[2]) * setup['foe hurt'] // 10
            return
        m = amount(r'^Does (\d+) damage plus (\d+) more damage for each Energy card attached to the Defending')
        if m:
            self.damage = int(m[1]) + int(m[2]) * 2
            return
        m = amount(r'^Does (\d+) damage times the number of Energy cards attached to the Defending')
        if m:
            self.damage = int(m[1]) * 2
            return
        m = amount(r'^Does (\d+) damage plus (\d+) more damage for each of your Benched Pokémon')
        if m:
            self.damage = int(m[1]) + int(m[2]) * 2
            return
        if s.startswith("Does damage to the Defending Pokémon equal to half the Defending Pokémon's remaining HP"):
            self.damage = -(-setup['foe hp'] // 20) * 10
            return
        if re.search(r'has any Benched Pokémon, switch the Defending Pokémon with 1 of them', s):
            self.switched['foe'] = True
            return
        if re.match(r'If .* was attacked last turn', s):
            self.damage = 30  # Table.use has seen to it
            return
        if re.match(r"Either way, you can't use this attack again", s):
            return  # in effect only later
        if s == 'Remove 1 damage counter from ' + name:
            self.healed = 10
            return
        if s.startswith('put a Basic Pokémon card chosen at random from your deck onto your Bench'):
            self.count = 1 if when else 0
            return
        if s.lower() == 'draw a card':
            self.hand = 1 if when else 0
            return
        if re.match(r'Put a Trainer card from your discard pile into your hand', s):
            self.hand = 1
            return
        if re.match(r'Put up to 2 Energy cards from your discard pile into your hand', s):
            self.hand = 2
            return
        m = amount(r'(?:the Defending Pokémon|The Defending Pokémon|^it) is now ([\w ]+)$')
        if m:
            if when:
                for word in m[1].split(' and '):
                    self.status |= 0x80 if word == 'Poisoned' else CONDITION[word]
            return
        if s.startswith('It now takes 20 Poison damage'):
            self.status |= 0xc0
            return
        m = amount(r'^Both the Defending Pokémon and .* are now Confused')
        if m:
            self.status |= 1
            self.own_status |= 1
            return
        if re.search(re.escape(name) + r' is now Confused$', s):
            if when:
                self.own_status |= 1
            return
        m = amount(r'^[Tt]his attack does (\d+) damage times the number of heads')
        if m:
            self.damage = int(m[1]) * sum(c == 'heads' for c in coins[:setup['tosses']])
            return
        m = amount(r'^this attack does (\d+) damage plus (\d+) more damage$')
        if m:
            if when:
                self.damage = int(m[1]) + int(m[2])
            return
        m = amount(r'^this attack does (\d+) damage(?: and .* does (\d+) damage to itself)?$')
        if m:
            if when:
                self.damage, self.recoil = int(m[1]), int(m[2] or 0)
            return
        m = amount(r'^' + re.escape(name) + r' does (\d+) damage to itself$')
        if m:
            if when:
                self.recoil = int(m[1])
            return
        m = amount(r'(\d+) damage plus (\d+) more damage for each damage counter on')
        if m:
            self.damage = int(m[1]) + int(m[2]) * setup['hurt'] // 10
            return
        m = amount(r'(\d+) damage minus (\d+) damage for each damage counter on')
        if m:
            self.damage = max(0, int(m[1]) - int(m[2]) * setup['hurt'] // 10)
            return
        m = amount(r'^Does (\d+) damage times the number of damage counters on')
        if m:
            self.damage = int(m[1]) * setup['hurt'] // 10
            return
        m = amount(r'^Does (\d+) damage plus (\d+) more damage for each <WATER> Energy attached')
        if m:
            self.damage = int(m[1]) + int(m[2]) * min(2, setup['extra'])
            return
        if re.search(r'more damage for each Nidoking you have in play', s):
            return  # there is none
        m = amount(r'^Discard (\d+) (?:<\w+> )?Energy cards? attached to .* in order to use this attack')
        if m:
            self.discarded = int(m[1])
            return
        if s.startswith('Discard all Energy cards attached to'):
            self.discarded = 'all'
            return
        if s.startswith('Remove a number of damage counters'):
            self.healed = 'half' if 'half the damage' in s else 'damage'
            return
        if s.startswith('Remove all damage counters from ' + name):
            self.healed = 1000
            return
        if 'you may remove 1 damage counter from ' + name in s or \
                re.search(r'^remove (a|1) damage counter from ' + name, s):
            if when:
                self.healed = 10
            return
        m = amount(r'(\d+) damage to each Pokémon on each player\'s Bench')
        if m:
            self.bench = [int(m[1])] * 2
            return
        m = amount(r'(\d+) damage to each of your own Benched Pokémon')
        if m:
            if when:
                self.bench[0] = int(m[1])
            return
        m = amount(r'(\d+) damage to each of your opponent\'s Benched Pokémon')
        if m:
            if when:
                self.bench[1] = int(m[1])
            return
        if re.search(r'has any Energy cards attached to it, choose 1 of them and discard it', s):
            self.stolen = 1
            return
        self.unknown.append(s)


# playing ----------------------------------------------------------------------

class Table:
    def __init__(self, cards, ids):
        self.cards, self.ids = cards, ids
        args = argparse.Namespace(deck=9, player=5, prizes=4, theme=0x15, rng=[1, 2, 3])
        g = self.g = Port(ROOT / 'tcg_standalone.gbc', symbols(ROOT / 'tcg/bin/tcg.sym'), args, None)
        self.m = g.pb.memory
        for n in range(200):
            where = g.wait()
            if where == 'HandleDuelMenuInput' and 'PrintDuelMenuAndHandleInput' in g.callers() \
                    and g.read('hWhoseTurn') == 0xc2:
                break
            g.press('b' if n % 5 == 4 else 'down' if n % 5 == 2 else 'a')
        else:
            raise SystemExit('never got to the main menu')
        stream = io.BytesIO()
        g.pb.save_state(stream)
        self.start = stream.getvalue()
        self.coins, self.tossed, self.after = ['heads'], 0, None
        for name, function in (('_TossCoin.got_result', self.coin), ('HandleBetweenTurnsEvents', self.end)):
            bank, address = g.sym[name]
            for b in g.hook_banks(bank, address):
                g.pb.hook_register(b, address, function, None)

    def at(self, name):
        return self.g.sym[name][1]

    def coin(self, _):
        heads = self.coins[min(self.tossed, len(self.coins) - 1)] == 'heads'
        self.tossed += 1
        r = self.g.pb.register_file
        # _TossCoin has the animation in d and the result in e here
        spin = self.animations
        r.D, r.E = (spin[0], 1) if heads else (spin[1], 0)

    @property
    def animations(self):
        if not hasattr(self, '_animations'):
            text = (SRC / 'constants/duel_animation_constants.asm').read_text() if \
                (SRC / 'constants/duel_animation_constants.asm').exists() else ''
            if 'DUEL_ANIM_COIN_TOSS_GOING_HEADS' not in text:
                text = ''.join(p.read_text(encoding='utf8') for p in (SRC / 'constants').glob('*.asm')
                               if 'DUEL_ANIM_COIN_TOSS_GOING_HEADS' in p.read_text(encoding='utf8'))
            find = lambda n: int(re.search(n + r'\s*(?:EQU \$|; \$)([0-9a-f]+)', text)[1], 16)
            self._animations = find('DUEL_ANIM_COIN_TOSS_GOING_HEADS'), find('DUEL_ANIM_COIN_TOSS_GOING_TAILS')
        return self._animations

    def end(self, _):
        if self.after is None:
            self.after = {s: self.look(s) for s in ('wPlayer', 'wOpponent')}

    def look(self, side):
        m, at = self.m, lambda n: self.at(side + n)
        places = list(m[at('CardLocations'):at('CardLocations') + 60])
        slots = list(m[at('ArenaCard'):at('ArenaCard') + 6])
        mine = slots.index(0) if 0 in slots else None
        hp = list(m[at('ArenaCardHP'):at('ArenaCardHP') + 6])
        ids = read_ids(m, at('Deck'))
        energy = [i for i in range(60) if ids[i] in ENERGY.values()]
        return {'hp': None if mine is None else hp[mine], 'slot': mine,
                'all energy': sum(places[i] >= ARENA for i in energy),
                'status': m[at('ArenaCardStatus')] if mine == 0 else None,
                'energy': sum(places[i] == ARENA + (mine or 0) for i in energy),
                'bench': {i: hp[slots.index(i)] for i in (1, 2) if i in slots},
                'sub1': m[at('ArenaCardSubstatus1')], 'sub2': m[at('ArenaCardSubstatus2')],
                'hand': m[at('NumberOfCardsInHand')], 'count': m[at('NumberOfPokemonInPlayArea')],
                'card': ids[slots[0]] if slots[0] < 60 else None,
                'weakness': m[at('ArenaCardChangedWeakness')], 'resistance': m[at('ArenaCardChangedResistance')],
                'sub3': m[at('ArenaCardSubstatus3')], 'deck': m[at('NumberOfCardsNotInDeck')]}

    def side(self, side, active, energies, hp, bench, search=()):
        m, at = self.m, lambda n: self.at(side + n)
        deck = [active, *bench, *energies]
        place = [ARENA, ARENA + 1, ARENA + 2] + [ARENA] * len(energies)
        prizes = len(deck)
        filler = [self.ids[n] for n in ('RATTATA', 'BILL', 'WATER_ENERGY')]
        deck += filler * 2 + [self.ids['PSYCHIC_ENERGY']] * 2 + [self.ids['BILL']] + filler[:1]  # prizes, hand, discard pile
        deck += [*search] + filler * 20
        deck = deck[:60]
        place += [8] * 4 + [1] * 2 + [2] * 3 + [1]
        held = [prizes + 4, prizes + 5, prizes + 9]
        gone = [prizes + 6, prizes + 7, prizes + 8]
        place += [0] * (60 - len(place))
        out = [i for i in range(60) if place[i]]
        order = gone + [i for i in out if i not in gone] + [i for i in range(60) if not place[i]]

        def put(name, values):
            for i, v in enumerate(values):
                m[at(name) + i] = v
        put('Deck', id_bytes(deck))
        put('CardLocations', place)
        put('PrizeCards', [prizes + i for i in range(4)] + [0, 0])
        put('Hand', held)
        put('NumberOfCardsInHand', [3])
        put('DeckCards', order)
        put('NumberOfCardsNotInDeck', [len(out)])
        put('NumberOfCardsInDiscardPile', [3])
        put('ArenaCard', [0])
        put('Bench', [1, 2, 0xff, 0xff, 0xff, 0xff])
        put('ArenaCardFlags', [0x80] * 6)
        put('ArenaCardHP', [hp] + [self.cards[c]['hp'] for c in bench] + [0] * 3)
        put('ArenaCardStage', [0] * 6)
        put('ArenaCardChangedType', [0] * 24)  # and what is attached
        put('ArenaCardSubstatus1', [0] * 5)
        put('ArenaCardStatus', [0])
        put('ArenaCardLastTurnDamage', [0] * 2)
        put('ArenaCardLastTurnStatus', [0])
        put('ArenaCardDisabledAttackIndex', [0] * 7)
        put('Prizes', [0x0f])
        put('NumberOfPokemonInPlayArea', [3])

    def use(self, number, index, coins, extra=0, asleep=False):
        card = self.cards[number]
        attack = card['attacks'][index]
        g = self.g
        g.pb.load_state(io.BytesIO(self.start))
        g.done = False
        # neither weak nor resistant to it
        target = 'BLASTOISE' if card['type'] in (4, 5) or 'isn\'t Colorless' in attack['text'] else 'CHANSEY'
        energies = [ENERGY[t] for t in range(6) for _ in range(attack['cost'][t])]
        energies += [ENERGY[5 if card['type'] != 5 else 4]] * attack['cost'][6]
        energies += [ENERGY[3]] * extra
        self.setup = {'hurt': min(30, card['hp'] - 10), 'extra': extra, 'energy': len(energies),
                      'foe hurt': 20, 'foe hp': self.cards[self.ids[target]]['hp'] - 20}
        search = [self.ids['GEODUDE'] if '<FIGHTING> Basic' in attack['text'] else
                  ENERGY[2] if 'basic Energy card' in attack['text'] else number] * 2
        self.side('wPlayer', number, energies, card['hp'] - self.setup['hurt'], [self.ids['BULBASAUR'], self.ids['CHARMANDER']], search)
        self.side('wOpponent', self.ids[target], [ENERGY[0], ENERGY[1]], self.setup['foe hp'], [self.ids['SQUIRTLE'], self.ids['PIKACHU_LV12']])
        self.piles = {s: self.look(s)['deck'] for s in ('wPlayer', 'wOpponent')}
        if 'was attacked last turn' in attack['text']:
            self.m[self.at('wPlayerArenaCardLastTurnDamage')] = 30
        if asleep:
            self.m[self.at('wOpponentArenaCardStatus')] = 2
        self.coins, self.tossed, self.after = coins, 0, None
        first = [i for i, a in enumerate(card['attacks']) if a['name'] and a['kind'] != 'POKEMON_POWER']
        keys = ['down', 'a'] + ['down'] * first.index(index) + ['a']
        # where several have to be chosen, one after the other
        choose = ['a', 'down', 'a', 'down', 'a', 'up', 'up'] if 'Choose 3' in attack['text'] else ['a']
        order = ['a', 'down', 'a', 'down', 'a', 'left', 'a']  # Prophecy, and then yes
        for n in range(90):
            where = g.wait()
            if self.after:
                break
            if where.startswith('stuck'):
                return where
            if order and 'HandleProphecyScreen' in g.callers():
                g.press(order.pop(0))
                continue
            g.press(keys[n] if n < len(keys) else choose[n % len(choose)] if n < 60 or n % 2 else 'b')
        return None if self.after else 'the turn never ended (at %s)' % where


# what is left in Expected.unknown for these is looked at here instead
SPECIAL = [
    (r'^prevent all damage done to', 'sub1', {0x0f, 0x10, 0x11, 0x17, 0x21, 0x23, 0x24}, 'heads'),
    (r'^during your opponent\'s next turn, prevent all effects', 'sub1', {0x0c, 0x0d, 0x14, 0x26, 0x2b}, 'heads'),
    (r'^During your opponent\'s next turn, prevent all effects', 'sub1', {0x14}, None),
    (r'whenever 30 or less damage is done', 'sub1', {0x0e}, None),
    (r'whenever 20 or less damage is done', 'sub1', {0x22}, None),
    (r'takes an equal amount of damage$', 'sub1', {0x20}, None),
    (r'In the opponent.s next turn, any damage', 'sub1', {0x1e}, None),
    (r'the damage done by the attack is reduced by 10$', 'sub2', {0x12}, None),
    (r'next turn is reduced by 20$', 'sub1', {0x13}, None),
    (r'next turn, any damage done by the attack is reduced by 20$', 'sub2', {0x03}, None),
    (r'next turn, any damage done by the attack is reduced by 10$', 'sub2', {0x07, 0x12}, None),
    (r'next turn is reduced by 10$', 'sub1', {0x1e}, None),
    (r'attack only does half the damage', 'sub1', {0x15}, None),
    (r'base damage is doubled$', 'sub1', {0x19}, None),
    (r'Knock Out that Pokémon$', 'sub1', {0x16}, None),
    (r'tries to attack during your opponent\'s next turn', 'sub2', {0x01, 0x02, 0x0c}, None),
    (r'^the Defending Pokémon can\'t retreat', 'sub2', {0x09, 0x0e}, 'heads'),
    (r'^the Defending Pokémon can\'t attack during', 'sub2', {0x0b}, 'heads'),
    (r'^the Defending Pokémon can\'t attack \w+', 'sub2', {0x05, 0x06, 0x07}, 'heads'),
    (r'^That Pokémon can\'t use that attack', 'sub2', {0x04, 0x0f}, 'heads'),
]
OTHER = (r'^[Cc]hoose 1 of the Defending Pokémon\'s attacks$', r'^your opponent flips a coin$|^that attack does nothing$')


def shuffled(text, me, foe, start, coins):
    """The attacks of which the outcome is a matter of luck. Returns a problem or None."""
    if 'any <FIRE> Energy' in text or 'any number of <FIRE> Energy' in text:  # Wildfire
        return None if foe['deck'] - start['deck'] == start['energy'] - me['energy'] > 0 else 'Wildfire discarded the wrong number'
    if 'reattach each of them' in text:  # Magnetic Storm
        return None if me['all energy'] == start['energy'] else 'Energy was lost'
    if 'shuffles them into his or her deck' in text:  # Mix-Up
        return None if foe['hand'] == start['hand'] else "the other's hand has %d cards" % foe['hand']
    if 'random amount of damage' in text:  # Mystery Attack
        return None
    if 'look at up to 3 cards' in text.lower() or 'rearrange' in text:  # Prophecy
        return None
    if "can't play Trainer cards" in text:  # Headache
        return None if foe['sub3'] & 2 else 'Trainers are still allowed'
    if 'attach' in text and 'from your discard pile' in text:  # Energy Absorption
        return None if me['energy'] == start['energy'] + 2 else 'Energy left is %d' % me['energy']
    if text.startswith('Unless this attack Knocks Out'):  # Hurricane
        return None if (foe['slot'], foe['hand'], foe['count']) == (None, 6, 2) else 'it is not all in the hand'
    if text.startswith("Choose 1 of the Defending Pokémon's attacks. Metronome"):  # Chansey's Scrunch
        return None if (me['sub1'] == 0x17) == (coins[0] == 'heads') else 'sub1 is $%02x' % me['sub1']
    if 'replace Ditto with a copy' in text:  # Morph
        return None if me['card'] != start['card'] and me['status'] == 0 else 'it is still a Ditto'
    if 'has a Weakness, you may change it' in text:  # Conversion 1
        return None if foe['weakness'] else 'the Weakness is as it was'
    if "Resistance to a type of your choice" in text:  # Conversion 2
        return None if me['resistance'] else 'the Resistance is as it was'
    return 'nothing here knows what to expect'


def check(table, number, index, coins, extra=0):
    card = table.cards[number]
    attack = card['attacks'][index]
    asleep = 'unless the Defending Pokémon is Asleep' in attack['text']
    problem = table.use(number, index, coins, extra, asleep)
    if problem:
        return [problem]
    before = table.setup
    text = attack['text']
    m = re.search(r'Flip (\d|a) coin', text)
    before['tosses'] = int(m[1]) if m and m[1] != 'a' else 1
    if 'equal to the number of Energy' in text:
        before['tosses'] = before['energy']
    if 'until you get tails' in text:
        before['tosses'] = 9
    before['hand'], before['card'] = 3, number
    want = Expected(card, attack, coins + [coins[-1]] * 9, before)
    me, foe = table.after['wPlayer'], table.after['wOpponent']
    before['deck'] = table.piles['wOpponent']
    problems, unknown = [], []

    def same(what, is_, should):
        if is_ != should:
            problems.append('%s is %s, not %s' % (what, is_, should))
    heads = coins[0] == 'heads'
    for s in want.unknown:
        for pattern, key, values, when in SPECIAL:
            if re.search(pattern, s):
                on = when is None or heads
                got = (me if key == 'sub1' else foe)[key]
                if on and got not in values or not on and got in values:
                    problems.append('%s is $%02x (%s)' % (key, got, s))
                break
        else:
            if not any(re.search(p, s) for p in OTHER) and not (asleep and 'unless' in s):
                unknown.append(s)
    if unknown:
        problem = shuffled(text, me, foe, before, coins)
        if problem:
            problems.append('%s (%s)' % (problem, ' / '.join(unknown)))
        if re.search('random amount|^Unless this attack|replace Ditto', text):
            return problems
    left = {'other': [foe['bench'].get(1), foe['bench'].get(2)], 'own': [me['bench'].get(1), me['bench'].get(2)]}
    names = {'other': ('SQUIRTLE', 'PIKACHU_LV12'), 'own': ('BULBASAUR', 'CHARMANDER')}
    full = {who: [table.cards[table.ids[n]]['hp'] for n in names[who]] for who in names}
    hurt = lambda who: [a - (b or 0) for a, b in zip(full[who], left[who])]
    taken = before['foe hp'] - (foe['hp'] or 0)
    if want.one[1]:  # somebody
        got = [taken, *hurt('other')] + ([0] if foe['hp'] is None else [])
        if "opponent's Pokémon" not in text:
            got += hurt('own')
        hit = [d for d in got if d]
        if len(hit) != 1 or hit[0] < min(want.one[1], min(full['own'] + full['other'])):
            problems.append('damage went to %s' % got)
    else:
        same('damage', taken, min(before['foe hp'], want.damage))
        if want.one[0]:
            same("damage to the other's Bench", sorted(hurt('other')), [0, want.one[0]])
        else:
            each = getattr(want, 'each', None) or [want.bench[1]] * 2
            same("damage to the other's Bench", hurt('other'), each)
            same('damage to the own Bench', hurt('own'), [want.bench[0]] * 2)
    for who, side in (('me', me), ('foe', foe)):
        if side['hp']:
            same('%s switched' % who, side['slot'] != 0, want.switched.get(who, False))
    if foe['slot'] == 0 and foe['hp']:
        same('condition', foe['status'], want.status or (2 if asleep else 0))
        same("the other's Energy", foe['energy'], 2 - want.stolen)
    if me['slot'] == 0 and me['hp'] is not None:
        same('own condition', me['status'], want.own_status)
        same('own HP', me['hp'], max(0, card['hp'] - before['hurt'] + want.healed - want.recoil))
        if want.discarded == -1:
            same('Energy in play', me['all energy'], before['energy'] + 1)
        elif not re.search('reattach|any number of|from your discard pile and attach|discard pile to', text):
            same('Energy left', me['energy'], 0 if want.discarded == 'all' else before['energy'] - want.discarded)
        same('Pokemon in play', me['count'], 3 + want.count)
        won = (not foe['hp']) + sum(not hp for hp in left['other'])  # Prizes
        same('cards in the hand', me['hand'], 3 + want.hand + won)
    return problems


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument('--card', type=int, nargs='*')
    ap.add_argument('--verbose', action='store_true')
    args = ap.parse_args()
    cards, ids = read_cards()
    table = Table(cards, ids)
    runs = bad = 0
    # what new_cards.py looks at
    elsewhere = {tuple(line.split(' ', 1)) for line in Path(__file__).with_name('new_cards.txt').read_text().splitlines()}
    for number in args.card or sorted(cards):
        if number not in cards:
            continue  # no Pokemon
        for index, attack in enumerate(cards[number]['attacks']):
            if not attack['name'] or attack['kind'] == 'POKEMON_POWER' or attack['name'] == 'Devolution Beam' \
                    or (str(number), attack['name']) in elsewhere:
                continue  # the last of these needs a table of its own: see staged.py
            ways = [(['heads'], 0)]
            if 'coin' in attack['text']:
                ways += [(['tails'], 0), (['heads', 'tails'], 0)]
            if 'until you get tails' in attack['text']:
                ways = [(['tails'], 0), (['heads', 'heads', 'heads', 'tails'], 0)]
            if 'not used to pay' in attack['text']:
                ways += [([coins], extra) for coins in ('heads',) for extra in (1, 2, 4)]
            for coins, extra in ways:
                problems = check(table, number, index, coins, extra)
                runs += 1
                bad += bool(problems)
                if problems or args.verbose:
                    print('%3d %s, %s, %s%s: %s' % (
                        number, cards[number]['name'], attack['name'], '-'.join(coins), ' +%d' % extra if extra else '',
                        'WRONG: ' + '; '.join(problems) if problems else 'ok'), flush=True)
    print('%d attacks used, %d wrong' % (runs, bad))
    sys.exit(bad > 0)


if __name__ == '__main__':
    main()
