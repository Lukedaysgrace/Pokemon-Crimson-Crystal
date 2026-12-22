#!/usr/bin/env python3
"""The card collection and Crimson's save file.

    collection_checks.py [--old-rom ROM] [--pictures DIR]

--old-rom is a build from before the card game: a save made with it has to load and
be able to start a collection. Everything runs in memory; no save file is touched.
"""

import argparse
import random
import re
import sys
from collections import Counter
from pathlib import Path

from crimson import ROOT, Crimson

BLOCK, SIZE = 0xB800, 0x400
DECKS, ALBUM, GLOSSARY, SETTINGS = 1, 2, 3, 4
BOOSTER_ENERGY_RANDOM = 28


class Player(Crimson):
    def special_number(self, name):
        return (self.sym[name + 'Special'][1] - self.sym['SpecialsPointers'][1]) // 3

    def special(self, name, value, keys='ab'):
        """Run a special like a script does, pressing buttons until it is over."""
        self.script('refreshscreen', 0, 'setval', value, 'special', (self.special_number(name),),
                    'closetext', wait=False)
        for n in range(400):
            self.tick(20)
            if self.free_to_walk:
                return
            self.press(keys[n % len(keys)], 3, 0)
        raise RuntimeError(name + ' never came back')

    @property
    def cards(self):
        return self.block(7, BLOCK, BLOCK + SIZE - 1)

    @property
    def money(self):
        return bytes(self.read('wMoney', i) for i in range(3))

    @money.setter
    def money(self, value):
        for i, byte in enumerate(value):
            self.write('wMoney', byte, i)

    @property
    def sram(self):
        return b''.join(self.block(bank, 0xA000, 0xBFFF) for bank in range(8))

    def cursor_text(self):
        for row in range(18):
            for column in range(20):
                if self.read('wTileMap', row * 20 + column) == 0xED:
                    return self.row_text(row, column + 1)
        return ''

    def row_text(self, row, start=0):
        letters = ''
        for column in range(start, 20):
            tile = self.read('wTileMap', row * 20 + column)
            letters += chr(tile - 0x80 + 65) if 0x80 <= tile < 0x9A else ' '
        return letters.strip()

    def open_save_screen(self):
        self.press('start', 4, 40)
        for _ in range(9):
            if self.cursor_text().startswith('SAVE'):
                break
            self.press('down', 4, 12)
        else:
            raise RuntimeError('no SAVE in the menu')
        self.press('a', 4, 60)

    def save(self):
        self.open_save_screen()
        for _ in range(60):
            if self.free_to_walk:
                return
            self.press('a', 4, 40)
        raise RuntimeError('saving never ended')

    def to_overworld(self):
        """From power on: Continue."""
        for _ in range(100):
            self.press('a', 4, 26)
            if self.free_to_walk:
                self.tick(30)
                return self
        raise RuntimeError('Continue never reached the overworld')


def constants():
    """The numbers in constants/tcg_constants.asm that a `const` gives."""
    out, n = {}, 0
    for line in (ROOT / 'constants/tcg_constants.asm').read_text().splitlines():
        m = re.match(r'\s*const_def(?:\s+(\d+))?|\s*const (\w+)', line)
        if m and m[2]:
            out[m[2]] = n
            n += 1
        elif m:
            n = int(m[1] or 0)
    return out


# in the order of the page, from the left
MASTERS = ('FLOWER_POWER', 'WONDERS_OF_SCIENCE', 'FIRE_CHARGE', 'GO_GO_RAIN_DANCE',
           'ZAPPING_SELFDESTRUCT', 'STRANGE_PSYSHOCK', 'ROCK_CRUSHER', 'FIRST_STRIKE')


def medal_checks(d, check):
    """The trainer card's page: which medals are on it, and when there is one."""
    number, wins = constants(), d.tcg_sym['sCrimsonProgress'][1]
    base = d.save_state()
    name = ''
    for i in range(8):
        letter = d.read('wPlayerName', i)
        if not 0x80 <= letter < 0x9A:
            break
        name += chr(letter - 0x80 + 65)

    def page(won, kanto):
        d.load_state(base)
        for master in won:
            n = number[f'TCG_{master}_DECK']
            d.mem[7, wins + n // 8] = d.mem[7, wins + n // 8] | 1 << n % 8
        d.write('wKantoBadges', kanto)
        d.press('start', 4, 40)
        for _ in range(9):
            if name and d.cursor_text().startswith(name):
                break
            d.press('down', 4, 12)
        d.press('a', 4, 100)
        for _ in range(3 if kanto else 2):
            d.press('right', 4, 50)
        state = d.read('wJumptableIndex')
        shown = [m for i, m in enumerate(MASTERS)
                 if d.read('wTileMap', (9 + i // 4 * 4) * 20 + 2 + i % 4 * 4) == i * 16
                 and d.read('wAttrMap', (9 + i // 4 * 4) * 20 + 2 + i % 4 * 4) & 8]
        d.press('b', 4, 120)
        d.press('b', 4, 60)
        return state, shown

    for kanto in (0, 0xFF):
        for won in ([], [MASTERS[0]], [MASTERS[3], MASTERS[6]], list(MASTERS)):
            state, shown = page(won, kanto)
            last = 7 if won else 5 if kanto else 3  # TRAINERCARDSTATE_PAGE4, 3 or 2_JOYPAD
            check(state == last and shown == won,
                  f'trainer card: {len(won)} medals{" after the Kanto badges" if kanto else ""}')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--old-rom')
    args = ap.parse_args()
    failures = 0

    def check(condition, label):
        nonlocal failures
        failures += not condition
        print(('ok    ' if condition else 'FAIL  ') + label, flush=True)

    nothing = bytes(SIZE)
    # a cartridge full of junk
    junk = random.Random(5).randbytes(0x10000)
    c = Player(sram=junk)
    c.new_game()
    check(c.cards == nothing, 'a new game on a cartridge full of junk has no cards')
    c.special('CheckCardCollection', 9)
    check(c.read('wScriptVar') == 0, 'and scripts can tell')
    c.warp('CHERRYGROVE_POKECENTER_1F', 6, 4)

    for number, name in enumerate(('Charmander', 'Squirtle', 'Bulbasaur')):
        c.special('CardStarterDeck', number)
        cards = c.cards
        owned = [n for n in range(1, 229) if cards[n] < 0x80]
        check(cards[0x100:0x120].find(name.encode()) == 1 and sum(cards[n] for n in owned) == 30
              and cards[0x118:0x154].count(0) == 0, f'starter deck: {name}, 60 cards and 30 more')
    c.special('CheckCardCollection', 9)
    check(c.read('wScriptVar') == 1, 'and scripts can tell')

    before = c.cards
    for mode, name in ((DECKS, 'deck builder'), (ALBUM, 'album'), (GLOSSARY, 'glossary')):
        c.special('CardGameScreen', mode, 'b')
        check(c.cards == before, f'opening the {name} changes nothing')

    # deeds and saves
    c.money = b'\x00\x11\x11'
    first = c.cards
    c.save()
    c.special('CardBooster', 0)
    second = c.cards
    gained = sum((b & 0x7F) - (a & 0x7F) for a, b in zip(first[:256], second[:256]))
    check(gained == 10, f'a booster pack has 10 cards ({gained})')
    c.money = b'\x00\x22\x22'
    unsaved = c.sram

    d = Player(sram=unsaved).to_overworld()
    check(d.cards == first and d.money == b'\x00\x11\x11', 'turning off without saving undoes the pack')
    d.close()

    # New Game, looked at and not saved: the old file is still there with its cards
    d = Player(sram=unsaved)
    for _ in range(30):
        d.press('a', 4, 26)
        if 'NEW' in ' '.join(d.row_text(r) for r in range(18)):
            break
    for _ in range(4):
        if d.cursor_text().startswith('NEW'):
            break
        d.press('down', 4, 12)
    d.new_game()
    check(d.cards == nothing, 'a new game over that file starts without cards')
    abandoned = d.sram
    e = Player(sram=abandoned).to_overworld()
    check(e.cards == first, 'and giving it up leaves the old file its cards')
    e.close()
    d.save()
    e = Player(sram=d.sram).to_overworld()
    check(e.cards == nothing, 'but saving it does not')
    e.close()
    d.close()

    # power loss while saving: cards and money must be from the same moment
    moments = []

    def moment():
        now = c.sram
        if not moments or moments[-1] != now:
            moments.append(now)
    copied = [0]

    def every_so_often():
        copied[0] += 1
        if copied[0] % 300 == 1:
            moment()
    for name in ('SaveCardBlock', 'SumCardBlock', 'SaveBackupCardBlock', 'SaveOptions', 'SavePlayerData',
                 'SavePokemonData', 'SaveIndexTables', 'SetSavePhase', 'SaveChecksum', 'WriteBackupSave',
                 'ValidateBackupSave', 'SaveBackupOptions', 'SaveBackupPlayerData', 'SaveBackupPokemonData',
                 'SaveBackupIndexTables', 'SaveBackupChecksum', 'UpdateStackTop'):
        c.hook(name, moment)
    c.hook('WriteCardSave.copy', every_so_often)
    moment()
    c.save()
    moment()
    old, new, wrong = 0, 0, 0
    for sram in moments:
        d = Player(sram=sram).to_overworld()
        state = d.cards, d.money
        if state == (first, b'\x00\x11\x11'):
            old += 1
        elif state == (second, b'\x00\x22\x22'):
            new += 1
        else:
            wrong += 1
        d.close()
    check(not wrong and old and new, f'power loss at {old + new + wrong} moments of a save: {old} times the old '
                                     f'game, {new} times the new one, {wrong} times a mixture')
    c.close()

    # A pre-fix champion has the Hall of Honor event, but a stale AI byte.
    d = Player(sram=moments[-1]).to_overworld()
    flag = d.tcg_sym['sReceivedLegendaryCards'][1]
    check(not d.mem[7, flag], 'ordinary collection uses the pre-champion AI')
    d.start_script(*d.sym['TcgLegendaryCards'])
    d.finish_script(6000)
    check(d.mem[7, flag] == 1, 'collecting the Legendary Cards switches the duel AI')
    d.mem[7, flag] = 0
    d.save()
    e = Player(sram=d.sram).to_overworld()
    check(e.mem[7, flag] == 1, 'loading repairs a pre-fix champion collection')
    d.close()
    e.close()

    d = Player(sram=moments[-1]).to_overworld()
    medal_checks(d, check)
    d.close()

    # Build the first recipe at every machine from a full stock of loose cards.
    # Loading the same snapshot keeps the other slots free between machines.
    d = Player(sram=moments[-1]).to_overworld()
    for card in range(1, 229):
        d.mem[7, BLOCK + card] = 60
    base = d.save_state()
    for machine in range(10):
        d.load_state(base)
        before = d.cards
        d.script('refreshscreen', 0, 'setval', machine, 'special',
                 (d.special_number('CardDeckMachine'),), 'closetext', wait=False)
        d.tick(160)
        recipes = d.tcg_sym['sAutoDecks'][1]
        recipe = d.block(7, recipes + 24, recipes + 83)
        slot = d.tcg_sym['sDeck2Cards'][1]
        for _ in range(30):
            d.press('a', 3, 24)
            if d.mem[7, slot]:
                break
        d.finish_script(1500)
        built = d.block(7, slot, slot + 59)
        spent = Counter(recipe)
        after = d.cards
        check(built == recipe and all(1 <= n <= 228 for n in built)
              and before[256:340] == after[256:340]
              and all(before[i] - after[i] == spent[i] for i in range(1, 229)),
              f'machine {machine} builds 60 cards in slot 2 and charges exactly those cards')
    d.close()

    if args.old_rom:
        o = Player(rom=args.old_rom)
        o.new_game()
        o.warp('CHERRYGROVE_POKECENTER_1F', 6, 4)
        o.save()
        d = Player(sram=o.sram).to_overworld()
        check(d.cards == nothing, 'a save from before the card game loads, without cards')
        d.special('CardStarterDeck', 1)
        cards = d.cards
        d.save()
        e = Player(sram=d.sram).to_overworld()
        check(e.cards == cards and any(cards), 'and can start a collection and keep it')
        for p in (o, d, e):
            p.close()
    print(f'{failures} failures')
    sys.exit(failures > 0)


if __name__ == '__main__':
    main()
