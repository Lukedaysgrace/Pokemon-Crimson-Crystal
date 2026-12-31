#!/usr/bin/env python3
"""Compare all club graphics loaded in VRAM and WRAM with their source assets."""

import re
import sys

from club_checks import Room, enter
from crimson import Crimson, ROOT


def animated_frames(c, constant):
    """Allowed VBlank replacements. An empty set marks a reserved, unused slot."""
    def frames(label, count):
        bank, start = c.sym[label]
        return {c.block(bank, addr, addr + 15) for addr in range(start, start + count * 16, 16)}

    if constant == 'TCG_GRASS_CLUB':
        return {(0, 3): frames('FlowerTileFrames', 4)}
    if constant == 'TCG_WATER_CLUB':
        return {(0, slot): set() if slot in (7, 8) else frames(f'CeruleanGymWater{slot:02X}Frames', 8)
                for slot in range(1, 15)}
    if constant == 'TCG_FIRE_CLUB':
        lava = frames('LavaBubbleFrames', 5)
        allowed = {(0, slot): lava for slot in range(0x41, 0x49)}
        for slot, quadrant in zip(range(0x10, 0x20, 4), ('TL', 'TR', 'BL', 'BR')):
            allowed[0, slot] = frames(f'FireClubFlame{quadrant}Frames', 4)
        return allowed
    if constant.endswith('_CLUB_ENTRANCE'):
        water = frames('WaterTileFrames', 4) if constant == 'TCG_WATER_CLUB_ENTRANCE' else set()
        lava = frames('LavaBubbleFrames', 5) if constant == 'TCG_FIRE_CLUB_ENTRANCE' else set()
        allowed = {(0, slot): lava for slot in (0x48, 0x49, 0x4c, 0x4d, 0x5b, 0x5c, 0x5d, 0x5e)}
        allowed[0, 0x5f] = water
        return allowed
    return {}


def check_room(c, constant, maps):
    name = Room.names[constant]
    room = enter(c, constant)
    tileset = re.search(rf'map {name}, TILESET_TCG_(\w+)', maps)[1].lower()
    gfx = ROOT / 'gfx/tilesets'
    data = ROOT / 'data/tilesets'
    tiles = (gfx / f'tcg_{tileset}.2bpp').read_bytes()
    blocks = (ROOT / f'maps/{name}.ablk').read_bytes()
    attrs = (data / f'tcg_{tileset}_attributes.bin').read_bytes()
    meta = (data / f'tcg_{tileset}_metatiles.bin').read_bytes()
    collision = (data / f'tcg_{tileset}_collision.asm').read_text().count('tilecoll ')
    assert len(blocks) == room.size[0] * room.size[1] // 4
    assert len(attrs) == len(meta) == collision * 16 and max(blocks) < collision
    used = set()
    for block in set(blocks):
        for i in range(16 * block, 16 * block + 16):
            bank, tile = (attrs[i] >> 3) & 1, meta[i]
            assert tile < (128 if bank else 96) and attrs[i] & 7 != 7, (block, i)
            used.add((bank, tile))
    animated = animated_frames(c, constant)
    assert used.intersection(animated) == {key for key, frames in animated.items() if frames}
    initial = {}
    for bank, tile in sorted(used):
        start = 16 * (bank * 128 + tile)
        actual = c.block(bank, 0x9000 + tile * 16, 0x900f + tile * 16)
        expected = animated.get((bank, tile), {tiles[start:start + 16]})
        assert actual in expected, ('VRAM', bank, tile)
        if len(expected) > 1:
            initial[bank, tile] = actual

    # Frame zero is also in the tileset. Check for motion over a full lava cycle.
    if initial and tileset != 'entrance':
        changed = set()
        for _ in range(32):
            c.tick(8)
            for (bank, tile), first in initial.items():
                actual = c.block(bank, 0x9000 + tile * 16, 0x900f + tile * 16)
                assert actual in animated[bank, tile], ('animation frame', bank, tile)
                if actual != first:
                    changed.add((bank, tile))
        assert changed == initial.keys(), ('stationary tiles', initial.keys() - changed)

    rgb = re.findall(r'(\d+),(\d+),(\d+)', (ROOT / f'maps/{name}.pal').read_text())
    expected = b''.join((int(r) | int(g) << 5 | int(b) << 10).to_bytes(2, 'little')
                        for r, g, b in rgb[:28])
    # The final palette belongs to the text box.
    bank, start = c.sym['wBGPals1']
    assert c.block(bank, start, start + 55) == expected, 'palettes'
    print(f'{name} passed ({len(used)} tiles, {len(set(blocks))} blocks)')


if __name__ == '__main__':
    game = Crimson()
    failed = 0
    try:
        game.new_game()
        maps = (ROOT / 'data/maps/maps.asm').read_text()
        for constant in sorted(Room.names):
            try:
                check_room(game, constant, maps)
            except AssertionError as error:
                print('FAIL', constant, error)
                failed += 1
    finally:
        game.close()
    print(f'{len(Room.names) - failed} of {len(Room.names)} rooms passed')
    sys.exit(bool(failed))
