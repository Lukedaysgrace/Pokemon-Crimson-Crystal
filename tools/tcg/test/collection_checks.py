#!/usr/bin/env python3
"""The card collection and Crimson's save file.

    collection_checks.py [--old-rom ROM] [--pictures DIR]

--old-rom is a build from before the card game: a save made with it has to load and
be able to start a collection. Everything runs in memory; no save file is touched.
"""

import argparse
import random
import sys
from pathlib import Path

from crimson import Crimson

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
