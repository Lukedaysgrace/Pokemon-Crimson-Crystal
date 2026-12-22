#!/usr/bin/env python3
"""Drive the finished Crimson Crystal ROM in PyBoy, for the card game's tests.

PyBoy gives an MBC3 cartridge 7 bits of bank number, so - like
tools/battletest/runner.py - this plays a copy whose header says MBC5. The copy
and its save live in a temporary folder; nothing in the repo is written.
"""

import io
import re
import tempfile
from pathlib import Path

from pyboy import PyBoy

ROOT = Path(__file__).resolve().parents[3]
SCRIPT_AT = 0xC000  # the bottom of the stack area, which nothing gets down to


def load_symbols(path):
    table = {}
    for line in Path(path).read_text().splitlines():
        match = re.match(r'(\w+):(\w{4}) (\S+)', line)
        if match:
            table.setdefault(match[3], (int(match[1], 16), int(match[2], 16)))
    return table


def script_commands():
    """The number of every event script command, from the macros' own comments."""
    text = (ROOT / 'macros/scripts/events.asm').read_text()
    return {name: int(value, 16) for name, value
            in re.findall(r'enum (\w+)_command\s*; \$([0-9a-f]+)', text)}


def map_ids():
    """Map name -> (group, number), counting the way constants/map_constants.asm does."""
    table, group, number = {}, 0, 0
    for line in (ROOT / 'constants/map_constants.asm').read_text().splitlines():
        if re.match(r'\tnewgroup\b', line):
            group, number = group + 1, 0
        match = re.match(r'\s*map_const (\w+)', line)
        if match:
            number += 1
            table[match[1]] = group, number
    return table


class Crimson:
    def __init__(self, rom=ROOT / 'pokecrystal.gbc', sram=None, sound=False):
        rom = Path(rom)
        image = bytearray(rom.read_bytes())
        image[0x147] = 0x1B  # MBC5+RAM+BATTERY
        check = 0
        for value in image[0x134:0x14D]:
            check = (check - value - 1) & 0xFF
        image[0x14D] = check
        self.folder = tempfile.TemporaryDirectory(prefix='crimson-')
        copy = Path(self.folder.name) / 'crimson.gbc'
        copy.write_bytes(image)
        if sram is not None:
            Path(str(copy) + '.ram').write_bytes(sram)
        self.pb = PyBoy(str(copy), window='null', cgb=True, sound_emulated=sound, log_level='CRITICAL')
        self.pb.set_emulation_speed(0)
        # any hook at all makes PyBoy keep exact time between instructions
        self.pb.hook_register(0, 0x100, lambda _: None, None)
        self.sym = load_symbols(rom.with_suffix('.sym'))
        self.tcg_sym = load_symbols(ROOT / 'tcg/bin/tcg.sym')
        self.mem = self.pb.memory
        self.frames = 0
        self.hook_error = None

    # memory -----------------------------------------------------------------

    def read(self, name, offset=0):
        bank, address = self.sym[name]
        address += offset
        if 0xD000 <= address < 0xE000:
            return self.mem[bank, address]
        return self.mem[address]

    def write(self, name, value, offset=0):
        bank, address = self.sym[name]
        address += offset
        if 0xD000 <= address < 0xE000:
            self.mem[bank, address] = value
        else:
            self.mem[address] = value

    def block(self, bank, start, end):
        """end is included: PyBoy won't take a slice that ends on the region's edge."""
        return bytes([*self.mem[bank, start:end], self.mem[bank, end]])

    def hook(self, name, function, tcg=False):
        """PyBoy swallows what a hook raises, so keep it for tick() to raise."""
        bank, address = (self.tcg_sym if tcg else self.sym)[name]

        def run(_):
            try:
                function()
            except Exception as error:
                self.hook_error = self.hook_error or error

        self.pb.hook_register(bank, address, run, None)

    @property
    def in_card_game(self):
        return self.mem[self.sym['hVBlank'][1]] == 7

    # playing ----------------------------------------------------------------

    def tick(self, frames=1, render=False):
        for _ in range(frames):
            self.pb.tick(1, render)
            self.frames += 1
            if self.hook_error:
                raise self.hook_error

    def press(self, key, hold=4, after=16):
        self.pb.button_press(key)
        self.tick(hold)
        self.pb.button_release(key)
        self.tick(after)

    def picture(self):
        self.tick(1, True)
        return self.pb.screen.image.convert('RGB')

    def save_state(self):
        stream = io.BytesIO()
        self.pb.save_state(stream)
        return stream.getvalue()

    def load_state(self, state):
        self.pb.load_state(io.BytesIO(state))

    @property
    def free_to_walk(self):
        return (self.read('wMapGroup') and self.read('wMapStatus') == 2
                and not self.read('wScriptMode') and not self.read('wScriptRunning'))

    def new_game(self):
        """Mash through Oak's speech to the bedroom."""
        for press in range(400):
            self.press('start' if press < 14 and press % 2 else 'a', 4, 26)
            if press > 60 and self.free_to_walk:
                return
        raise RuntimeError('the new game never reached the overworld')

    def script(self, *steps, wait=True, limit=3000):
        """Run an event script written here: a number is a byte, a word is a command,
        and (n,) is a two-byte value. `end` is added."""
        commands, code = script_commands(), []
        for step in (*steps, 'end'):
            if isinstance(step, str):
                code.append(commands[step])
            elif isinstance(step, tuple):
                code += [step[0] & 0xFF, step[0] >> 8]
            else:
                code.append(step)
        self.write_script(code)
        self.start_script(0, SCRIPT_AT)
        if wait:
            self.finish_script(limit)

    def write_script(self, code):
        for offset, value in enumerate(code):
            self.mem[SCRIPT_AT + offset] = value

    def start_script(self, bank, address):
        self.write('wScriptBank', bank)
        self.write('wScriptPos', address & 0xFF)
        self.write('wScriptPos', address >> 8, 1)
        self.write('wScriptStackSize', 0)
        self.write('wScriptRunning', 0xFF)
        self.write('wScriptMode', 1)

    def finish_script(self, limit=1200):
        """B gets past any text or question on the way."""
        for _ in range(limit // 20):
            for _ in range(20):
                self.tick()
                if self.free_to_walk:
                    return
            self.press('b', 3, 0)
        raise RuntimeError('the script never ended')

    def warp(self, name, x, y):
        group, number = map_ids()[name]
        self.script('warp', group, number, x, y)
        self.tick(30)
        if (self.read('wMapGroup'), self.read('wMapNumber')) != (group, number):
            raise RuntimeError(f'the warp to {name} did not work')

    def close(self):
        self.pb.stop(save=False)
        self.folder.cleanup()
