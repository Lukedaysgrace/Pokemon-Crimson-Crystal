#!/usr/bin/env python3
"""Use the ROM's load, ID and box routines to verify an editor-exported save."""
import argparse
import json
import sys
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument('--crimson', type=Path, default=Path(__file__).resolve().parents[3])
parser.add_argument('--save', type=Path, default=Path('tests/output/edited.sav'))
parser.add_argument('--expected', type=Path, default=Path('tests/output/edited.json'))
args = parser.parse_args()
sys.path.insert(0, str(args.crimson / 'tools/battletest'))
from runner import Harness
from probability_checks import call

h = Harness(rom_path=args.crimson / 'pokecrystal.gbc')
m = h.battle.mem


def index(kind, runtime_id):
    call(h, f'Get{kind}IndexFromID', A=runtime_id)
    return h.pb.register_file.HL


try:
    h.tick(400)
    save = args.save.read_bytes()
    assert len(save) >= 65536
    h.pb.memory[0] = 0x0a
    for bank in range(8):
        h.pb.memory[0x4000] = bank
        h.pb.memory[0xa000:0xc000] = list(save[bank * 8192:(bank + 1) * 8192])
    h.pb.memory[0] = 0
    call(h, 'TryLoadSaveFile')
    assert not h.pb.register_file.F & 0x10, 'ROM rejected edited save as corrupt'
    expected = json.loads(args.expected.read_text())
    assert m.read('wPartyCount') == len(expected['party'])
    for i, mon in enumerate(expected['party'], 1):
        assert index('Pokemon', m.read(f'wPartyMon{i}Species')) == mon['species'], f'party species {i}'
        assert index('Item', m.read(f'wPartyMon{i}Item')) == mon['item'], f'party held item {i}'
        assert m.read(f'wPartyMon{i}Level') == mon['level']
        assert (m.read('wPartySpecies', i - 1) == 253) == mon['egg']
        for j, move in enumerate(mon['moves']):
            assert index('Move', m.read(f'wPartyMon{i}Moves', j)) == move
    for mon in expected['boxes']:
        call(h, 'GetStorageBoxMon', B=mon['box'], C=mon['slot'])
        flags = h.pb.register_file.F
        assert not flags & 0x90, f'Bad Egg/empty (flags {flags:02x}): {mon}'
        assert m.read('wTempMonSpeciesIndex') | (m.read('wTempMonSpeciesIndex', 1) << 8) == mon['species']
        assert index('Item', m.read('wTempMonItem')) == mon['item']
        assert bool(m.read('wTempMonUnused') & 128) == mon['shiny']
        for j, move in enumerate(mon['moves']):
            assert index('Move', m.read('wTempMonMoves', j)) == move
    for key, count, contents in [('items', 'wNumItems', 'wItems'), ('pc', 'wNumPCItems', 'wPCItems')]:
        assert m.read(count) == len(expected['bag'][key])
        for i, stack in enumerate(expected['bag'][key]):
            offset = i * 3
            assert m.read(contents, offset) << 8 | m.read(contents, offset + 1) == stack['item']
            assert m.read(contents, offset + 2) == stack['quantity']
    for i, stack in enumerate(expected['bag']['key']):
        assert index('Item', m.read('wKeyItems', i)) == stack['item']
    print(f"ROM accepted {len(expected['party'])} party and {len(expected['boxes'])} boxed Pokémon, including expanded items.")
finally:
    h.pb.stop(save=False)
