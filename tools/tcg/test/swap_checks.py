#!/usr/bin/env python3
"""Does Crimson get everything back after the card game has had the machine?

    swap_checks.py junk   [ROUNDS]   the swap alone: fill all the memory the card game
                                     may touch with random bytes and return at once
    swap_checks.py duels  [ROUNDS]   real duels, played to the end by the game's own AI
    swap_checks.py opponents         Sam's normal duel and each opponent deck from 9 to 60
    swap_checks.py hour              one duel, with an hour of nothing in the middle
    swap_checks.py save              save after both, turn the game off, and Continue

Rounds go around five maps with different weather and music, with a follower out.
Each round compares everything Crimson owns - all of WRAM, HRAM and SRAM, and the
sound and video registers - just before the swap and just after it, and then that the
map is drawn the same as if the special had done nothing.
"""

import bisect
import random
import sys

from crimson import Crimson, map_ids

# weather: thunderstorm, petals, snow, rain, none
MAPS = [('OLIVINE_CITY', 14, 22), ('CHERRYGROVE_CITY', 25, 10), ('MAHOGANY_TOWN', 11, 8),
        ('AZALEA_TOWN', 15, 10), ('UNION_CAVE_1F', 10, 20)]
OPPONENTS = [0x0E + n for n in range(30)]
ALL_OPPONENTS = [2, *range(9, 61)]  # practice has its own driver, 3-8 are starter decks

# Lent to the card game: C000-CFFF is kept here meanwhile, this is its other half, and
# this SRAM bank holds its cards.
LENT_WRAM, LENT_SRAM = (3, 6), 7

# May differ: these are clocks, or belong to the swap itself.
TICKING = ('hVBlankCounter', 'hRandom', 'hRandomSub', 'hROMBankBackup', 'wGameTimeFrames',
           'wGameTimeSeconds', 'wTextDelayFrames')


class Checks:
    def __init__(self, junk, all_opponents=False):
        self.c = c = Crimson()
        self.opponents = ALL_OPPONENTS if all_opponents else OPPONENTS
        self.junk, self.random = junk, random.Random(1)
        self.before = None
        self.differences = []
        self.swaps = 0
        c.new_game()
        c.script('givepoke', (155,), 20, 0, 0)
        c.write('wFollowerState', 1)
        c.hook('RunTCG', self.on_enter)
        c.hook('RestartMapMusic', self.on_leave)  # the last thing the swap does
        self.skip = False
        self.idle = 0  # frames to do nothing for, in the middle of a duel
        c.hook('EnterTCG', self.on_tcg, tcg=True)
        c.hook('HandleDuelSetup', self.on_setup, tcg=True)
        self.names = sorted((address, name, bank) for name, (bank, address) in c.sym.items()
                            if address >= 0xA000)
        # an address with a `ret`, to leave EnterTCG through
        self.ret = next(a for a in range(0x150, 0x4000) if c.mem[a] == 0xC9)

    # the comparison -----------------------------------------------------------

    def snapshot(self):
        c = self.c
        parts = {(0, 0xC000): c.block(0, 0xC000, 0xCFFF), (0, 0xFF80): bytes(c.mem[0xFF80:0x10000])}
        for bank in range(1, 8):
            if bank not in LENT_WRAM:
                parts[bank, 0xD000] = c.block(bank, 0xD000, 0xDFFF)
        for bank in range(8):
            if bank != LENT_SRAM:
                parts[bank, 0xA000] = c.block(bank, 0xA000, 0xBFFF)
        parts[0, 0xFF06] = bytes(c.mem[a] & m for a, m in
                                 ((0xFF06, 0xFF), (0xFF07, 7), (0xFF4D, 0x80), (0xFF70, 7)))
        return parts

    def on_enter(self):
        if self.skip:
            self.c.pb.register_file.PC = self.ret
            return
        self.before, self.stack = self.snapshot(), self.c.pb.register_file.SP

    def on_leave(self):
        if self.before is None:
            return
        self.swaps += 1
        c, after = self.c, self.snapshot()
        # expected: music stopped and about to restart, the dead part of the stack, clocks,
        # and the swap's own buffer
        allowed = set()
        first, last = c.sym['wMusic'][1], c.sym['wMapMusic'][1]
        allowed.update((0, a) for a in range(first, last))
        allowed.update((0, a) for a in range(0xC000, self.stack))
        for name in TICKING:
            bank, address = c.sym[name]
            allowed.add((bank, address))
        bank, first = c.sym['wTCGSwapSP']
        allowed.update((bank, a) for a in range(first, c.sym['wTCGSwapHRAM'][1] + 0x7F))
        # stopping the map's song notes where it was (audio/resume_song.asm)
        bank, first = c.sym['wSavedSong']
        allowed.update((bank, a) for a in range(first, c.sym['wSavedSongChannels'][1]
                       + c.sym['wSFXChannels'][1] - c.sym['wChannels'][1]))
        for (bank, start), old in self.before.items():
            new = after[bank, start]
            for offset, value in enumerate(old):
                if new[offset] != value and (bank, start + offset) not in allowed:
                    self.differences.append((bank, start + offset, value, new[offset]))
        self.before = None

    def name(self, bank, address):
        spot = bisect.bisect_right(self.names, (address, '\xff', 0))
        while spot:
            spot -= 1
            at, name, where = self.names[spot]
            if where == bank or address >= 0xFF00:
                return f'{name}+{address - at}'
        return '?'

    # what the card game does ----------------------------------------------------

    def on_tcg(self):
        if not self.junk:
            return
        c, registers = self.c, self.c.pb.register_file
        noise = self.random.randbytes
        c.mem[0xC000:0xD000] = list(noise(0x1000))
        stack = registers.SP
        for address in range(0xD000, stack):
            c.mem[6, address] = self.random.randrange(256)
        for bank in range(2):
            for address in range(0x8000, 0xA000):
                c.mem[bank, address] = self.random.randrange(256)
        for address in range(0xFF80, 0xFFFF):
            if address != c.sym['hROMBank'][1]:
                c.mem[address] = self.random.randrange(256)
        for address in range(0xFE00, 0xFEA0):
            c.mem[address] = self.random.randrange(256)
        for register in (0x42, 0x43, 0x4A, 0x4B, 0x45, 0x06, 0x24, 0x25, 0x12, 0x17, 0x21):
            c.mem[0xFF00 + register] = self.random.randrange(256)
        registers.A = self.random.randrange(2)
        registers.PC = self.ret

    def on_setup(self):
        """Let the AI play the player's side as well."""
        c = self.c
        c.mem[c.tcg_sym['wPlayerDuelistType'][1]] = 0x80
        # In a sudden death match the kind of duel is worked out again, from the player's
        # type. $80 is the practice duel there: nobody shuffles, and it may never begin.
        c.mem[c.tcg_sym['wDuelType'][1]] = c.mem[c.tcg_sym['wOpponentDuelistType'][1]]

    # rounds ---------------------------------------------------------------------

    def play(self, opponent):
        c = self.c
        # refreshscreen first and closetext after, like every other game's script
        c.script('refreshscreen', 0, 'setval', opponent, 'special', (self.special,), 'closetext',
                 wait=False)
        for _ in range(200):
            c.tick()
            if self.swaps > self.start or c.in_card_game or (self.skip and c.free_to_walk):
                break
        entered = c.frames
        presses = 0
        while c.in_card_game:
            presses += 1
            # A can loop forever inspecting a card when an AI reveals a hand.
            back = not self.junk and presses % 12 in (10, 11)
            c.press('b' if back else 'a', 3, 17)
            if presses == 60:
                c.tick(self.idle)
            if presses > 12000:
                raise RuntimeError(f'the duel against {opponent} never ended')
        c.finish_script()
        return c.frames - entered

    @property
    def special(self):
        bank, address = self.c.sym['CardDuelSpecial']
        return (address - self.c.sym['SpecialsPointers'][1]) // 3

    def map_drawn(self):
        """What the screen shows, without the sprites and the tiles that move."""
        c = self.c
        for _ in range(40):
            c.tick()
        registers = [c.mem[0xFF00 + r] for r in (0x40, 0x42, 0x43, 0x4A, 0x4B)]
        across, down = c.mem[0xFF43] // 8, c.mem[0xFF42] // 8
        tiles = [[c.mem[bank, 0x9800 + (row + down) % 32 * 32 + (column + across) % 32]
                  for row in range(18) for column in range(20)] for bank in range(2)]
        graphics = [c.block(bank, 0x8000, 0x97FF) for bank in range(2)]
        palettes = c.block(5, *(c.sym[n][1] for n in ('wBGPals2', 'wOBPals2')))
        music = c.read('wMapMusic')
        place = [c.read(n) for n in ('wXCoord', 'wYCoord', 'wMapNumber', 'hCurWeather',
                                     'wFollowerState', 'wMap17ObjectStructID', 'wPlayerDirection')]
        return registers, tiles, graphics, palettes, music, place

    def round(self, number):
        name, x, y = MAPS[number % len(MAPS)]
        c = self.c
        c.warp(name, x, y)
        c.press('down', 16, 20)
        opponent = self.opponents[number % len(self.opponents)]
        state = c.save_state()
        self.skip, self.start = True, self.swaps
        self.play(opponent)
        expected = self.map_drawn()
        c.load_state(state)
        self.differences.clear()
        self.skip, self.start = False, self.swaps
        frames = self.play(opponent)
        got = self.map_drawn()
        problems = [f'{self.name(b, a)} was {old:02x}, is {new:02x}'
                    for b, a, old, new in self.differences]
        if self.swaps != self.start + 1:
            problems.append('the swap did not run once')
        for label, one, two in zip(('registers', 'tilemap', 'tiles', 'palettes', 'music', 'place'),
                                   expected, got):
            if one != two:
                if label == 'tiles':
                    moved = {(bank, i // 16) for bank in range(2) for i in range(len(one[bank]))
                             if one[bank][i] != two[bank][i]} & self.tiles_in_use()
                    if moved:
                        # water, flowers and weather are at another step by now
                        moved -= self.moving(c)
                    if not moved:
                        continue
                    label += f' {sorted(moved)[:8]}'
                problems.append(f'{label} differ')
        # wMusicID is also scratch space for cries and sound effects (e.g. thunder).
        # The first four channels retain the IDs of the actual song.
        playing = {c.read(f'wChannel{i}MusicID') for i in range(1, 5)
                   if c.read(f'wChannel{i}Flags1') & 1}
        if not c.read('wMusicPlaying') or c.read('wMapMusic') not in playing:
            problems.append('the map music is not playing')
        won = 'junk' if self.junk else ('won' if c.read('wScriptVar') else 'lost')
        print(f'{number + 1:3} {name:18} weather {c.read("hCurWeather")} music {c.read("wMapMusic"):3} '
              f'against {opponent:2} {won:4} {frames:6} frames: {"; ".join(problems[:12]) or "ok"}', flush=True)
        return not problems

    def tiles_in_use(self):
        """What the screen shows, and the graphics of every sprite this map has loaded.
        Other tiles hold what earlier maps left there."""
        c = self.c
        used = set()
        across, down = c.mem[0xFF43] // 8, c.mem[0xFF42] // 8
        for row in range(19):
            for column in range(21):
                at = 0x9800 + (row + down) % 32 * 32 + (column + across) % 32
                tile, attributes = c.mem[0, at], c.mem[1, at]
                used.add((attributes >> 3 & 1, tile if tile & 0x80 else tile + 0x100))
        for sprite in range(40):
            y, _, tile, attributes = c.mem[0xFE00 + sprite * 4:0xFE04 + sprite * 4]
            if 0 < y < 160:
                used.add((attributes >> 3 & 1, tile))
        for slot in range((c.sym['wUsedSpritesEnd'][1] - c.sym['wUsedSprites'][1]) // 2):
            sprite, tile = c.read('wUsedSprites', slot * 2), c.read('wUsedSprites', slot * 2 + 1)
            if sprite and not 1 <= tile <= 6:
                # facing down, which even the smallest have
                used |= {(0 if tile & 0x80 else 1, (tile & 0x7F) + n) for n in range(4)}
        return used

    def moving(self, c):
        """The tiles that this map animates by itself."""
        one = [c.block(bank, 0x8000, 0x97FF) for bank in range(2)]
        moved = set()
        for _ in range(24):
            c.tick(6)
            two = [c.block(bank, 0x8000, 0x97FF) for bank in range(2)]
            moved |= {(bank, i // 16) for bank in range(2) for i in range(0x1800)
                      if one[bank][i] != two[bank][i]}
        return moved


def check_save():
    """Duel, save from the START menu, turn off, and Continue."""
    checks = Checks(junk=False)
    c = checks.c
    duel_ok = checks.round(0)

    c.press('start', 4, 40)
    for _ in range(8):
        if screen_text(c, row_of_cursor(c)).strip().startswith('SAVE'):
            break
        c.press('down', 4, 12)
    else:
        raise RuntimeError('no SAVE in the menu')
    before = kept(c)
    c.press('a', 4, 60)
    for _ in range(60):  # yes to everything, until the menu is gone
        if c.free_to_walk:
            break
        c.press('a', 4, 40)
    sram = b''.join(c.block(bank, 0xA000, 0xBFFF) for bank in range(8))
    c.close()

    again = Crimson(sram=sram)
    for _ in range(100):
        again.press('a', 4, 26)
        if again.free_to_walk:
            break
    else:
        raise RuntimeError('Continue never reached the overworld')
    again.tick(60)
    after = kept(again)
    problems = [name for name in before if before[name] != after[name]]
    again.picture().save('/tmp/continued.png')
    again.close()
    print('save after a duel, then Continue:', 'ok' if not problems else f'{problems} differ')
    return duel_ok and not problems


def row_of_cursor(c):
    for row in range(18):
        for column in range(20):
            if c.read('wTileMap', row * 20 + column) == 0xED:
                return row
    return 0


def screen_text(c, row):
    out = ''
    for column in range(20):
        tile = c.read('wTileMap', row * 20 + column)
        out += chr(tile - 0x80 + ord('A')) if 0x80 <= tile < 0x9A else ' '
    return out


def kept(c):
    """Everything a player would miss."""
    out = {}
    for name, length in (('wPlayerName', 11), ('wPlayerID', 2), ('wMoney', 3), ('wPartyCount', 8),
                         ('wPartyMon1', 48), ('wNumItems', 40), ('wEventFlags', 250),
                         ('wMapGroup', 2), ('wXCoord', 1), ('wYCoord', 1), ('wFollowerState', 1),
                         ('wJohtoBadges', 2), ('wMapMusic', 1)):
        out[name] = [c.read(name, offset) for offset in range(length)]
    return out


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else 'junk'
    if mode == 'save':
        sys.exit(not check_save())
    rounds = int(sys.argv[2]) if len(sys.argv) > 2 else (50 if mode == 'junk' else 20)
    if mode == 'opponents':
        rounds = len(ALL_OPPONENTS)
    checks = Checks(mode == 'junk', all_opponents=mode == 'opponents')
    if mode == 'hour':
        checks.idle, rounds = 60 * 60 * 60, 1
    passed = sum(checks.round(number) for number in range(rounds))
    checks.c.close()
    print(f'{passed} of {rounds} rounds ok')
    sys.exit(passed != rounds)


if __name__ == '__main__':
    main()
