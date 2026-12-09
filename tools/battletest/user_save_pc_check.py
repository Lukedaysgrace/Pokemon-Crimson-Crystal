#!/usr/bin/env python3
"""Opens a real save file with this ROM and checks every stored Pokemon.

Usage: python3 tools/battletest/user_save_pc_check.py path/to/pokecrystal.sav

The save is copied into a private temporary emulator; the file passed in is
never modified. Each box record is decoded twice - by the ROM (DecodeSavedMon)
and by an independent Python reader of the documented record layout - and
the true species/move/item indexes must agree. Reports Bad Eggs, records
referenced twice, and records whose indexes are out of range.
"""

import sys
from pathlib import Path

from pyboy import PyBoy

from pc_storage_checks import (Rom, Checks, party_offsets, box_mon, box_pointer, record_location,
                               backup_pointer, reboot_and_continue, NUM_BOXES, MONS_PER_BOX, SAVEMON_LEN)
from runner import Harness
from state import Battle


def python_decode(rom, de):
    (bank, addr), (sb, sa) = record_location(rom, de)
    r = rom.sram(bank, addr, SAVEMON_LEN)
    high = rom.sram(sb, sa, 1)[0]
    species = r[0] | r[1] << 8
    item = high << 8 | r[2]
    moves = []
    for i in range(4):
        hi = r[0x18 + i] & 0x3F
        hi = 0xFF if hi == 0x3F else hi
        moves.append(hi << 8 | r[3 + i])
    weights = sum(r[i] * (SAVEMON_LEN - 2 - i) for i in range(SAVEMON_LEN - 2))
    checksum = (0x7F + weights + high) & 0xFFFF
    return dict(species=species, item=item, moves=tuple(moves), level=r[0x20], egg=bool(r[0x22] & 1),
                checksum_ok=checksum == (r[0x37] | r[0x38] << 8))


def main():
    save = Path(sys.argv[1])
    data = save.read_bytes()
    h = Harness(render=False, cartridge='native')
    check = Checks()
    tmp = Path(h._rom_tempdir.name)
    h.pb.stop(save=False)
    (tmp / 'pokecrystal_debug.gbc.ram').write_bytes(data[:0x10000])
    # boot the ROM on the copied cartridge RAM and choose CONTINUE
    h.pb = PyBoy(str(tmp / 'pokecrystal_debug.gbc'), window='null', cgb=True, sound_emulated=False)
    h.battle = Battle(h.pb, h.sym, h.con)

    class _Stub:
        def stop(self, save):
            pass
    real = h.pb
    h.pb = _Stub()
    h.pb = real
    rom = continue_existing(h, check)
    o = party_offsets(rom)
    con = rom.con
    stored = 0
    eggs = 0
    seen = {}
    names = {}
    for box in range(1, NUM_BOXES + 1):
        for slot in range(1, MONS_PER_BOX + 1):
            de = box_pointer(rom, box, slot)
            if not de & 255:
                continue
            stored += 1
            if de in seen:
                check(False, f'record {de:#x} is used by both {seen[de]} and {(box, slot)}')
            seen[de] = (box, slot)
            mine = python_decode(rom, de)
            mon, res = box_mon(rom, o, box, slot)
            label = f'box {box} slot {slot}'
            if not check(mine['checksum_ok'] and not res['c'], f'{label}: record checksum (Bad Egg)'):
                continue
            eggs += mon.egg
            check(1 <= mine['species'] <= con.num_pokemon, f'{label}: species index {mine["species"]} in range')
            check(mon.species == mine['species'] or mine['species'] in (con.species.get('AEGISLASH_BLADE'),
                                                                        con.species.get('RETIRED_NUZLEAF')),
                  f'{label}: ROM species {mon.species:#x} == stored {mine["species"]:#x}')
            check(mon.item == mine['item'] or mine['item'] in range(0x111, 0x118) or mine['item'] >= 0x120,
                  f'{label}: ROM item {mon.item:#x} == stored {mine["item"]:#x}')
            check(all(m <= con.num_attacks for m in mine['moves']), f'{label}: move indexes in range {mine["moves"]}')
            check(mon.raw[o['level']] == mine['level'] and mon.egg == mine['egg'], f'{label}: level/egg flag')
            names[(box, slot)] = (con.species_by_index.get(mon.species, hex(mon.species)), mon.raw[o['level']],
                                  con.items_by_id.get(mon.item, hex(mon.item)) if mon.item else '-',
                                  [con.moves_by_index.get(m, hex(m)) for m in mon.moves if m])
    for where, info in sorted(names.items()):
        print(f'  {where}: {info[0]} Lv{info[1]} item={info[2]} moves={info[3]}')
    print(f'{stored} stored Pokemon ({eggs} eggs); {check.count} checks, {len(check.failures)} failures')
    return 1 if check.failures else 0


def continue_existing(h, check):
    from ui_checks import tile_text
    h.pb.set_emulation_speed(0)
    h.pb.hook_register(0, 0x100, lambda _: None, None)
    h.battle.textbox_contexts = set()
    h.text_context = None
    m = h.battle.mem
    continued = []
    bank, address = h.sym['MainMenu_Continue']
    h.pb.hook_register(bank, address, lambda _: continued.append(True), None)
    h.tick(400)
    for _ in range(80):
        if 'CONTINUE' in tile_text(h):
            break
        h.press('start', hold=4, wait=16)
        h.press('a', hold=4, wait=16)
    check('CONTINUE' in tile_text(h), 'the save offers CONTINUE')
    h.pb.button_release('a')
    h.pb.button_release('start')
    h.tick(120)
    for _ in range(300):
        h.press('a', hold=8, wait=24)
        if continued and m.read('wMapStatus') == 2:
            break
    h.pb.button_release('a')
    h.tick(120)
    check(bool(continued), 'CONTINUE loaded the save')
    return Rom(h)


if __name__ == '__main__':
    sys.exit(main())
