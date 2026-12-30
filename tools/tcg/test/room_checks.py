#!/usr/bin/env python3
"""Compare all club graphics loaded in VRAM and WRAM with their source assets."""

import re
import sys

from club_checks import Room, enter
from crimson import Crimson, ROOT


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
    for bank, tile in sorted(used):
        start = 16 * (bank * 128 + tile)
        actual = c.block(bank, 0x9000 + tile * 16, 0x900f + tile * 16)
        assert actual == tiles[start:start + 16], ('VRAM', bank, tile)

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
