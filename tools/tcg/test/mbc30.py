#!/usr/bin/env python3
"""Run a duel across midnight on an unmodified Crimson ROM in SameBoy.

Pass the SameBoy build directory containing lib/libsameboy.so and
bin/BootROMs/cgb_boot.bin. No battery or save files are opened.
"""

import argparse
import ctypes as ct
from pathlib import Path

from crimson import Crimson, ROOT, SCRIPT_AT, load_symbols


class SameBoy(Crimson):
    """Use the existing event script driver with SameBoy's C API."""

    def __init__(self, build):
        lib = ct.CDLL(str(build / 'lib/libsameboy.so'))
        self.lib = lib
        ptr, byte = ct.c_void_p, ct.c_uint8

        def bind(name, result, *args):
            f = getattr(lib, 'GB_' + name)
            f.restype, f.argtypes = result, args
            return f

        self.gb = gb = bind('alloc', ptr)()
        bind('init', ptr, ptr, ct.c_int)(gb, 0x205)  # CGB E
        self.release = bind('dealloc', None, ptr)
        self.frame = bind('run_frame', ct.c_uint64, ptr)
        self.keys = bind('set_key_mask', None, ptr, ct.c_int)
        self.bus = bind('write_memory', None, ptr, ct.c_uint16, byte)
        bind('set_turbo_mode', None, ptr, ct.c_bool, ct.c_bool)(gb, True, False)
        bind('set_rendering_disabled', None, ptr, ct.c_bool)(gb, True)
        bind('set_rtc_mode', None, ptr, ct.c_int)(gb, 1)  # cycle-based RTC
        for loader, path in [('load_boot_rom', build / 'bin/BootROMs/cgb_boot.bin'),
                             ('load_rom', ROOT / 'pokecrystal.gbc')]:
            if bind(loader, ct.c_int, ptr, ct.c_char_p)(gb, bytes(path)):
                raise OSError(path)

        access = bind('get_direct_access', ct.POINTER(byte), ptr, ct.c_int, ptr, ptr)
        self.ram = access(gb, 1, None, None)
        size = ct.c_size_t()
        self.cart = access(gb, 2, ct.byref(size), None)
        assert size.value == 65536
        self.hram = access(gb, 4, None, None)
        self.sym = load_symbols(ROOT / 'pokecrystal.sym')
        self.tcg_sym = load_symbols(ROOT / 'tcg/bin/tcg.sym')
        self.frames = 0

    def read(self, name, offset=0):
        bank, address = self.sym[name]
        if address >= 0xff80:
            return self.hram[address - 0xff80 + offset]
        return self.ram[bank * 4096 + address % 4096 + offset]

    def write(self, name, value, offset=0):
        bank, address = self.sym[name]
        self.ram[bank * 4096 + address % 4096 + offset] = value

    def write_script(self, code):
        for offset, value in enumerate(code):
            self.bus(self.gb, SCRIPT_AT + offset, value)

    @property
    def in_card_game(self):
        return self.read('hVBlank') == 7

    def tick(self, frames=1):
        for _ in range(frames):
            self.frame(self.gb)
            self.frames += 1

    def press(self, key, hold=4, after=16):
        self.keys(self.gb, {'a': 16, 'b': 32, 'start': 128}[key])
        self.tick(hold)
        self.keys(self.gb, 0)
        self.tick(after)

    def special(self, name, value):
        number = (self.sym[name + 'Special'][1] - self.sym['SpecialsPointers'][1]) // 3
        self.script('refreshscreen', 0, 'setval', value, 'special', (number,),
                    'closetext', wait=False)
        for _ in range(300):
            self.tick()
            if self.in_card_game:
                return
        raise RuntimeError(name + ' did not start')

    def close(self):
        self.release(self.gb)


def check(c):
    c.new_game()
    c.warp('TCG_ROCK_CLUB_ENTRANCE', 4, 6)
    c.special('CardStarterDeck', 0)
    c.finish_script()
    c.tick(60)
    block = 7 * 8192 + 0x1800
    before = bytes(c.cart[block:block + 1024])
    assert before[0x101:0x10b] == b'Charmander'
    print('Started with a deck in SRAM bank 7')
    # Set both cartridge and displayed time to shortly before midnight.
    for name in ('wStartDay', 'wStartHour', 'wStartMinute', 'wStartSecond'):
        c.write(name, 0)
    c.bus(c.gb, 0, 10)
    for register, value in enumerate((50, 59, 23, 2, 0), 8):
        c.bus(c.gb, 0x4000, register)
        c.bus(c.gb, 0xa000, value)
    c.bus(c.gb, 0, 0)
    c.tick(90)
    assert (c.read('wCurDay'), c.read('hHours')) == (2, 23)
    c.special('CardDuel', 17)  # Rock Crusher
    player = c.tcg_sym['wPlayerDuelistType'][1] - 0xc000
    counter = c.tcg_sym['wDuelTurns'][1] - 0xc000
    turns = 0
    for i in range(6000):
        if not c.in_card_game:
            break
        if i > 10:
            # Give control of the player's deck to the game's AI.
            c.ram[player] = 0x80
            turns = max(turns, c.ram[counter])
        c.press('a', 3, 17)
    else:
        raise RuntimeError('Duel timed out')
    c.finish_script()
    c.tick(120)
    print('Turns', turns, 'day', c.read('wCurDay'), 'time', c.read('hHours'), c.read('hMinutes'))
    assert turns and (c.read('wCurDay'), c.read('hHours')) == (3, 0)
    assert bytes(c.cart[block:block + 0x259]) == before[:0x259]
    assert c.free_to_walk


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('build', type=Path)
    game = SameBoy(parser.parse_args().build)
    try:
        check(game)
    finally:
        game.close()
