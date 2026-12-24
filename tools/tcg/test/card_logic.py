#!/usr/bin/env python3
"""Check every linked card and run the port's effect lookup on the Game Boy CPU.

Usage: card_logic.py ORIGINAL.gbc ORIGINAL.sym
"""

import argparse
from pathlib import Path

from crimson import Crimson, ROOT, load_symbols


def offset(bank, address):
    assert bank and 0x4000 <= address < 0x8000
    return (bank - 1) * 0x4000 + address


def word(data, index):
    return data[index] | data[index + 1] << 8


def record(data, symbols, number, wide=False):
    """A card's record and where its effects are. wide: with a two-byte number, as in the port."""
    bank, base = symbols['CardPointers']
    at = offset(bank, word(data, offset(bank, base) + number * 2))
    assert data[at + 7] == number, number
    raw = bytearray(data[at:at + (65 if data[at] < 8 else 14) + wide])
    if wide:
        assert not raw.pop(8), number
    # Art and effect addresses move. Card pages are checked visually by staged.py.
    raw[1:3] = bytes(2)
    effects = []
    for i in ([24, 43] if len(raw) == 65 else [8]):
        effects.append(word(raw, i))
        raw[i:i + 2] = bytes(2)
    # and the port has other numbers for its texts, as it leaves out those that nothing uses
    texts = []
    for i in ([3, 10, 16, 18, 20, 35, 37, 39, 53, 62] if len(raw) == 65 else [3, 10, 12]):
        texts.append(word(raw, i))
        raw[i:i + 2] = bytes(2)
    return raw, effects, texts


class Probe(Crimson):
    """Call routines in the linked ROM with interrupts off in a disposable machine."""

    def __init__(self):
        super().__init__()
        self.tick(120)
        self.reg = self.pb.register_file
        self.mem[0xff70] = 6
        image = (ROOT / 'pokecrystal.gbc').read_bytes()
        p = offset(*self.tcg_sym['KernelImage'])
        start, end = (self.addr(n) for n in ('KernelStart', 'KernelEnd'))
        self.mem[start:end] = list(image[p:p + end - start])

    def addr(self, name):
        return self.tcg_sym[name][1]

    def run(self, name, a=0, de=0, hl=0):
        bank, address = self.tcg_sym[name]
        # DI, select the code bank and its HRAM mirror, load inputs, CALL, spin.
        code = [0xf3, 0x3e, bank, 0xea, 0, 0x20, 0xe0, self.addr('hBankROM') & 255,
                0x3e, a, 0x11, de & 255, de >> 8, 0x21, hl & 255, hl >> 8,
                0xcd, address & 255, address >> 8, 0x18, 0xfe]
        self.mem[0xc000:0xc000 + len(code)] = code
        self.reg.SP, self.reg.PC = 0xdffe, 0xc000
        for _ in range(60):  # longer ones, such as the AI's, take a few frames
            self.tick()
            if self.reg.PC == 0xc000 + len(code) - 2:
                return
        raise AssertionError('%s does not return, and is at %04x' % (name, self.reg.PC))

    def deck(self, side, cards, first=0):
        at = self.addr(side + 'Deck') + 2 * first
        self.mem[at:at + 2 * len(cards)] = [byte for card in cards for byte in (card & 0xff, card >> 8)]

    def damage(self):
        for branch in ('halve_damage', 'kabuto_armor'):
            for value in (0, 10, 20, 30, 100, 250, 260, 270, 300, 510, 520):
                self.run('HandleDamageReductionExceptSubstatus2.' + branch, de=value)
                actual = self.reg.D * 256 + self.reg.E
                assert actual == value // 20 * 10, (branch, value, actual)
        print('Light Screen and Kabuto Armor passed 22 damage checks')

    def healing(self):
        # Preserve PlayAttackAnimation's side selection, then skip the actual
        # renderer and its VBlank wait in this interrupt-free machine.
        for name in ('PlayAttackAnimationCommands', 'WaitAttackAnimation'):
            self.mem[self.tcg_sym[name]] = 0xc9  # ret
        for prefix, side in [('wPlayer', 0xc2), ('wOpponent', 0xc3)]:
            self.mem[self.addr('hWhoseTurn')] = side
            self.mem[self.addr('wWhoseTurn')] = side
            self.deck(prefix, [8])  # Bulbasaur, 40 HP
            self.mem[self.addr(prefix + 'ArenaCard')] = 0
            hp = self.addr(prefix + 'ArenaCardHP')
            self.mem[hp] = 20
            for expected in (30, 40):
                self.mem[self.addr('wDamageAnimPlayAreaLocation')] = 255
                self.run('ApplyAndAnimateHPRecovery', de=10 if expected == 30 else 20)
                assert self.mem[hp] == expected
                assert self.mem[self.addr('wDamageAnimPlayAreaSide')] == side
                assert self.mem[self.addr('wDamageAnimPlayAreaLocation')] == 0
        print('Healing targets the correct side and caps at maximum HP')

    def settings(self):
        for skip in (0, 1):
            self.mem[self.addr('wSkipDelayAllowed')] = skip
            self.run('InitVariablesToBeginDuel')
            for held in (0, 2):
                self.mem[self.addr('hKeysHeld')] = held
                self.run('CheckSkipDelayAllowed')
                assert bool(self.reg.F & 0x10) == bool(skip and held)
        print('B skips waits only when enabled')

    def cursor(self):
        self.mem[self.addr('hWhoseTurn')] = 0xc2
        p = self.addr('wMenuInputTablePointer')
        pos = self.addr('wInPlayAreaCurPosition')
        for table in (1, 2):  # with and without Clairvoyance
            address = self.addr(f'OpenInPlayAreaScreen_TransitionTable{table}')
            self.mem[p:p + 2] = [address & 255, address >> 8]
            for active, bench, key, overview in ((5, 0, 128, 16), (8, 11, 64, 17)):
                for n, start, end in ((1, active, overview), (2, bench, overview),
                                      (2, active, bench)):
                    for side in ('wPlayer', 'wOpponent'):
                        self.mem[self.addr(side + 'NumberOfPokemonInPlayArea')] = n
                    self.mem[pos] = start
                    self.mem[self.addr('hDPadHeld')] = key
                    self.mem[self.addr('hKeysPressed')] = key | 1  # direction + A
                    self.run('OpenInPlayAreaScreen_HandleInput')
                    assert self.mem[pos] == end
                    # Only the 16 selectable positions have jump table entries.
                    assert bool(self.reg.F & 0x10) == (end < 16)
                    if end < 16:
                        assert self.reg.A == end
        print('Play area handles simultaneous direction and A on both sides')

    def readiness(self):
        self.mem[self.addr('hWhoseTurn')] = 0xc2
        self.mem[self.addr('wPlayerNumberOfPokemonInPlayArea')] = 2
        self.mem[self.addr('wPlayerArenaCard')] = 0
        bench = self.addr('wPlayerBench')
        self.mem[bench:bench + 2] = [1, 255]
        p = self.addr('wPlayerCardLocations')
        # Machop only has Low Kick. Hitmonchan needs three Energy for Special Punch.
        for card, hp, cost in ((0x7d, 50, 1), (0x88, 70, 3)):
            self.deck('wPlayer', [card, card] + [5] * 58)
            for n in (0, 1, 3):
                self.mem[p:p + 60] = [16, 17] + [16] * n + [17] * n + [2] * (58 - n * 2)
                for health in (10, hp):
                    self.mem[self.addr('wPlayerArenaCardHP')] = health
                    self.mem[self.addr('wPlayerBench1CardHP')] = health
                    ready = health == hp and n >= cost
                    self.run('CheckIfArenaCardIsFullyPowered')
                    assert bool(self.reg.F & 0x10) == ready, ('active', card, n, health)
                    self.run('CountNumberOfSetUpBenchPokemon')
                    assert self.reg.A == int(ready), ('bench', card, n, health)
        print('AI checks the last available attack on active and Benched cards')

    def energy_score(self):
        # Hitmonchan has reached First Strike's three-Energy target. The
        # penalty should still combine with the boss's play area adjustment.
        self.mem[self.addr('hWhoseTurn')] = 0xc2
        self.mem[self.addr('wOpponentDeckID')] = 16
        table = self.addr('AIActionTable_FirstStrike.list_energy')
        p = self.addr('wAICardListEnergyBonus')
        self.mem[p:p + 2] = [table & 255, table >> 8]
        self.mem[self.addr('wPlayerArenaCard')] = 0
        self.mem[self.addr('wPlayerBench')] = 255
        self.mem[self.addr('wPlayerNumberOfPokemonInPlayArea')] = 1
        self.mem[self.addr('hTempPlayAreaLocation_ff9d')] = 0
        self.mem[self.addr('wTempAI')] = 255
        p = self.addr('wPlayerCardLocations')
        self.mem[p:p + 60] = [16] * 4 + [2] * 56
        self.deck('wPlayer', [0x88, 5, 5, 5])
        # Stop before the outer loop pops the registers of its caller.
        stop = self.tcg_sym['AIProcessEnergyCards.store_score']
        original = self.mem[stop]
        try:
            self.mem[stop] = 0xc9
            for bonus in (0, 5):
                self.mem[self.addr('wAIScore')] = 128
                self.mem[self.addr('wPlayAreaEnergyAIScore')] = 128 + bonus
                self.run('AIProcessEnergyCards.ai_score_bonus')
                assert self.mem[self.addr('wAIScore')] == 128 - 10 + 1 + bonus
        finally:
            self.mem[stop] = original
        print('AI retains boss adjustments at the Energy target')

    def decisions(self):
        self.mem[self.addr('hWhoseTurn')] = 0xc2
        self.mem[self.addr('wPlayerNumberOfCardsNotInDeck')] = 0
        top = self.addr('wPlayerDeckCards')
        self.mem[top:top + 5] = [1, 0, 4, 3, 2]
        self.deck('wPlayer', [1, 8, 0xcb, 0x7d, 2])
        order = self.addr('wce1a')
        for opponent, expected in ((22, [1, 3, 2, 0, 4]), (21, [0, 4, 1, 3, 2])):
            self.mem[self.addr('wOpponentDeckID')] = opponent
            self.run('AIDecide_Pokedex.pick_cards')
            assert list(self.mem[order:order + 5]) == expected
        print('Pokédex uses the Wonders of Science ordering only for that deck')

        table = self.addr('AIActionTable_FirstStrike.list_prize')
        p = self.addr('wAICardListAvoidPrize')
        self.mem[p:p + 2] = [table & 255, table >> 8]
        for card in (0x87, 0x88, 0xb9, 0xba, 1, 8):
            self.deck('wPlayer', [card], 5)
            self.run('SetUpBossStartingHandAndDeck.CheckIfIDIsInList', a=5)
            assert bool(self.reg.F & 0x10) == (card in (0x87, 0x88)), ('prize', card)
            self.mem[self.addr('wPlayerNumberOfCardsInDiscardPile')] = 1
            self.mem[self.addr('wPlayerDeckCards')] = 5
            self.mem[self.addr('wPlayerNumberOfPokemonInPlayArea')] = 1
            self.run('AIDecide_Revive')
            expected = card in (0x87, 0x88, 0xb9, 0xba)
            assert bool(self.reg.F & 0x10) == expected, ('Revive', card)
            if expected:
                assert self.reg.A == 5
        print('Boss prize exclusions and Revive targets passed')

        # Wonders of Science has Grass and Psychic Energy, no Fire or Lightning.
        self.mem[self.addr('wPlayerArenaCard')] = 0
        self.deck('wPlayer', [8] * 60)
        places = self.addr('wPlayerCardLocations')
        self.mem[places:places + 60] = [0x10] + [0] * 59
        for energy in (1, 6):
            self.deck('wPlayer', [energy], 9)
            self.run('AIDecide_EnergySearch.wonders_of_science')
            assert bool(self.reg.F & 0x10) == (energy == 1), ('Energy Search', energy)
            if energy == 1:
                assert self.reg.A == 9
        print('Wonders of Science finds useful Grass Energy')

    def play_area(self):
        self.mem[self.addr('hWhoseTurn')] = 0xc2
        self.mem[self.addr('wPlayerPrizes')] = 1
        hp = self.addr('wPlayerBench1CardHP')
        for bench, prizes, expected in (([], 1, 128), ([20], 1, 128), ([10], 1, 0),
                                        ([10], 3, 128), ([20, 10, 20, 10, 30], 3, 0)):
            self.mem[self.addr('wPlayerNumberOfPokemonInPlayArea')] = 1 + len(bench)
            self.mem[self.addr('wOpponentPrizes')] = prizes
            for i, value in enumerate(bench):
                self.mem[hp + i] = value
            self.run('HandleSpecialAIAttacks.Earthquake')
            assert self.reg.A == expected, ('Earthquake', bench, prizes, self.reg.A)
            assert self.mem[self.addr('hWhoseTurn')] == 0xc2
        print('Earthquake counts the full bench and opponent prizes')

        self.mem[self.addr('wPlayerNumberOfPokemonInPlayArea')] = 1
        self.mem[self.addr('wPlayerArenaCard')] = 0
        self.mem[self.addr('wPlayerBench')] = 255
        self.mem[self.addr('wAIDefendingPokemonWeakness')] = 0x40  # Grass
        for card in (8, 0xcb, 0xcc):  # Bulbasaur, Clefairy Doll, Mysterious Fossil
            self.deck('wPlayer', [card])
            self.run('HandleAIShift.CheckWhetherTurnDuelistHasColor')
            assert bool(self.reg.F & 0x10) == (card == 8)
        print('Shift handles Trainers in the play area')

        self.mem[self.addr('wOpponentArenaCard')] = 0
        self.mem[self.addr('wOpponentBench')] = 255
        self.deck('wOpponent', [0x94])  # Gastly Lv8
        self.deck('wPlayer', [8])
        status = self.addr('wPlayerArenaCardStatus')
        for value in (0, 2):  # healthy, asleep
            self.mem[status] = value
            self.run('AIDecide_FullHeal')
            assert bool(self.reg.F & 0x10) == bool(value)
            assert self.mem[status] == value and self.mem[self.addr('hWhoseTurn')] == 0xc2
        print('Full Heal checks the opposing Gastly and preserves turn and status')

    def decks(self, original, sym):
        bank, base = sym['DeckPointers']
        names = {}  # the port's numbers for the original's texts
        for number in range(55):
            p = offset(bank, word(original, offset(bank, base) + number * 2))
            expected = []
            while original[p]:
                expected.extend([original[p + 1]] * original[p])
                p += 2
            # The original Reshuffle list includes three unused cards after 60.
            count = 30 if number in (6, 8, 10) else 60
            assert len(expected) >= count and all(1 <= n <= 228 for n in expected)
            for side, name in ((0xc2, 'wPlayerDeck'), (0xc3, 'wOpponentDeck')):
                self.mem[self.addr('hWhoseTurn')] = side
                self.run('LoadDeck', a=number)
                start = self.addr(name)
                assert list(self.mem[start:start + 2 * count:2]) == expected[:count] and not any(self.mem[start + 1:start + 2 * count:2]), (name, number)
                name = self.mem[self.addr('wDeckName')] | self.mem[self.addr('wDeckName') + 1] << 8
                # a few lists have no name, and other bytes there, the same ones
                there = word(original, p + 1)
                assert name == there or names.setdefault(there, name) == name, (number, name)
        print('All 55 deck table entries loaded correctly on both sides')


def compare(c, original, sym):
    c.decks(original, sym)
    data = (ROOT / 'pokecrystal.gbc').read_bytes()
    port = c.tcg_sym
    commands, texts = {}, {}
    for number in range(1, 229):
        old, old_effects, old_texts = record(original, sym, number)
        new, new_effects, new_texts = record(data, port, number, True)
        assert old == new, ('card data', number)
        for src, dest in zip(old_texts, new_texts):
            assert texts.setdefault(src, dest) == dest, ('text', number, src)
        for src, dest in zip(old_effects, new_effects):
            assert bool(src) == bool(dest), ('missing effects', number)
            if src:
                assert commands.setdefault(src, dest) == dest
    print('All 228 card records match')

    # Compare function identities, including the bank selected at runtime. This
    # catches mislinked effects even if the AI never chooses a particular move.
    names = {}
    for name, (bank, address) in sym.items():
        if bank == sym['BulbasaurLeechSeedEffect'][0] and name in port:
            names.setdefault(address, set()).add(name)
    steps = 0
    for src, dest in commands.items():
        p = offset(sym['EffectCommands'][0], src)
        q = offset(port['EffectCommands'][0], dest)
        while original[p]:
            kind = original[p]
            assert data[q] == kind, ('command', hex(src), kind)
            c.run('CheckMatchingCommand', a=kind, hl=dest)
            target = c.mem[c.addr('wEffectFunctionsBank')], c.reg.HL
            candidates = names[word(original, p + 1)]
            assert not c.reg.F & 0x10 and any(port[n] == target for n in candidates), (candidates, target)
            p += 3
            q += 3
            steps += 1
        assert not data[q], ('extra commands', hex(dest))
        c.run('CheckMatchingCommand', a=255, hl=dest)
        assert c.reg.F & 0x10, ('missing terminator', hex(dest))
    print(f'{steps} commands in {len(commands)} effect lists resolved correctly')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('rom', type=Path)
    parser.add_argument('sym', type=Path)
    args = parser.parse_args()
    game = Probe()
    try:
        game.damage()
        game.settings()
        game.cursor()
        game.readiness()
        game.energy_score()
        game.decisions()
        game.play_area()
        compare(game, args.rom.read_bytes(), load_symbols(args.sym))
        game.healing()
    finally:
        game.close()
