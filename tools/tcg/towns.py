#!/usr/bin/env python3
"""Put the card clubs' buildings into the towns of Johto.

    towns.py [--check]

Works on the project's own files, once: the sign's three tiles go to
gfx/tilesets/johto.png and johto_modern.png, a wall block with the sign is added for
every kind of building, and the maps get their new blocks. Doors and signs in
maps/*.asm are written by hand. Does nothing if the sign is already there; --check
says where the buildings are.

Both tilesets were full. The sign takes the place of tiles that are mirror images of
others (one of them but for a single pixel); the blocks that used those now flip the
other one. None of them is a tile that the sea, ponds, street lights or other
animations write to.
"""

import re
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SIGN = '''
------------------------
########################
..####..................
.#++++#..###..###..###..
.##..##...#..#....#.....
.#....#...#..#....#.##..
.#....#...#..#....#..#..
..####....#...###..###..
'''.split()
# the first row goes on with the bricks above it. Goldenrod's walls have no bricks
SIGNS = {'johto': SIGN, 'johto_modern': ['.' * 24] + SIGN[1:]}
SHADES = {'.': 255, '-': 170, '+': 85, '#': 0}
SIGN_PALETTE = 1  # red, like the Mart's sign
FLIP_X, BANK_1 = 0x20, 0x08

# tileset -> tile to give up: the tile that it is the mirror image of
MIRRORED = {'johto': {0xad: 0xaf, 0xf2: 0x01, 0xf3: 0x5e},
            'johto_modern': {0x16: 0x01, 0x1c: 0x1a, 0xfb: 0xa5}}

# Map -> buildings: name, block of the door (always the lower left one), and what to copy
# in the same map: door block, wall block, and for two storeys the roof above them
TOWNS = {
    'CherrygroveCity': [("Dr. Mason's laboratory", (9, 1), (11, 1), (12, 1), ((11, 0), (12, 0)))],
    'VioletCity': [('Rock Club', (11, 12), (4, 8), (5, 8), ((4, 7), (5, 7)))],
    'AzaleaTown': [('Grass Club', (12, 3), (10, 2), (11, 2), ((10, 1), (11, 1)))],
    'EcruteakCity': [('Psychic Club', (15, 7), (14, 10), (15, 10), ((14, 9), (15, 9)))],
    'OlivineCity': [('Water Club', (0, 9), (9, 8), (10, 8), ((9, 7), (10, 7)))],
    'CianwoodCity': [('Fighting Club', (11, 18), (11, 21), (12, 21), ((11, 20), (12, 20)))],
    'MahoganyTown': [('Science Club', (1, 2), (8, 3), (9, 3), None)],
    'BlackthornCity': [('Fire Club', (12, 14), (7, 14), (8, 14), ((7, 13), (8, 13)))],
    'GoldenrodCity': [('Challenge Hall', (12, 7), (7, 3), (8, 3), ((7, 2), (8, 2))),
                      ('Lightning Club', (14, 7), (14, 2), (15, 2), None)],
}
# other blocks: petals below the trees that made room in Cherrygrove, and the way to a door
OTHER_BLOCKS = {'CherrygroveCity': {(9, 2): 0x01, (10, 2): 0x01},
                # trees. The left ones are in one block with the roof of the house below, which stays
                'VioletCity': {(11, 13): 0xc7, (12, 13): 0x02},
                'MahoganyTown': {(1, 3): 0x89},  # snow in place of ice, or nobody could stop at the door
                # a gap in the fence, and trees to the strip behind it
                'OlivineCity': {(0, 10): 0x01, (1, 10): 0x05}}

# blank blocks put to use: the upper half of one block above the lower half of another
HALVES = {'johto': {0xc7: (0x02, 0x2d)}}  # grass, and the right side of a roof


# The way to the Pokemon Dome, inside the League building on Indigo Plateau, whose
# grounds have no room for another house: a doorway and a sign on a plain wall.
DOME_MAP, DOME_TILESET, DOME_AT, DOME_WALL = 'IndigoPlateauPokecenter1F', 'pokecenter', (4, 3), 0x10
DOME_TILES = {0x4a: (0, 0), 0x4b: (8, 0), 0x5a: (16, 0), 0x5b: (16, 8)}  # unused: where in the picture
DOME_ART = '''
########################
#..............##-------
#.###..##..###.##-++++++
#..#..#...#....##-+#####
#..#..#...#.##.##-+#####
#..#..#...#..#.##-+#####
#..#...##..###.##-+#####
#################-+#####
................#-+#####
................#-+#####
................#-+#####
................#-+#####
................#-+#####
................#-+#####
................#-+#####
................#-+#####
'''.split()


class Tileset:
    def __init__(self, name):
        self.name = name
        self.meta = bytearray((ROOT / f'data/tilesets/{name}_metatiles.bin').read_bytes())
        self.attr = bytearray((ROOT / f'data/tilesets/{name}_attributes.bin').read_bytes())
        self.collision = (ROOT / f'data/tilesets/{name}_collision.asm').read_text().rstrip('\n')
        self.image = Image.open(ROOT / f'gfx/tilesets/{name}.png').convert('L')
        self.sign_blocks = {}

    def add_sign(self):
        for number, (gone, mirror) in enumerate(MIRRORED[self.name].items()):
            for i in range(len(self.meta)):
                if self.meta[i] & 0x7f | (0x80 if self.attr[i] & BANK_1 else 0) == gone:
                    self.meta[i] = mirror & 0x7f
                    self.attr[i] = (self.attr[i] ^ FLIP_X) & ~BANK_1 | (BANK_1 if mirror & 0x80 else 0)
            for y, row in enumerate(SIGNS[self.name]):
                for x in range(8):
                    self.image.putpixel((gone % 16 * 8 + x, gone // 16 * 8 + y), SHADES[row[number * 8 + x]])

    def add_halves(self):
        for block, (upper, lower) in HALVES.get(self.name, {}).items():
            for data in (self.meta, self.attr):
                assert not any(data[block * 16:block * 16 + 16]), 'block in use'
                data[block * 16:block * 16 + 16] = data[upper * 16:upper * 16 + 8] + data[lower * 16 + 8:lower * 16 + 16]
            rows = re.findall(r'tilecoll (.*?) ;', self.collision)
            new = ', '.join(rows[upper].split(', ')[:2] + rows[lower].split(', ')[2:])
            self.collision = re.sub(r'tilecoll .* ; %02x\b' % block, 'tilecoll %s ; %02x' % (new, block), self.collision)

    def wall_with_sign(self, wall):
        """Copy a wall block and hang the sign on it. Returns the new block."""
        if wall not in self.sign_blocks:
            block = len(self.meta) // 16
            assert block < 0x100, 'no blocks left'
            self.meta += self.meta[wall * 16:wall * 16 + 16]
            self.attr += self.attr[wall * 16:wall * 16 + 16]
            for number, tile in enumerate(MIRRORED[self.name]):
                self.meta[block * 16 + 8 + number] = tile & 0x7f
                self.attr[block * 16 + 8 + number] = SIGN_PALETTE | (BANK_1 if tile & 0x80 else 0)
            self.collision += '\n\ttilecoll WALL, WALL, WALL, WALL ; %02x' % block
            self.sign_blocks[wall] = block
        return self.sign_blocks[wall]

    def write(self):
        (ROOT / f'data/tilesets/{self.name}_metatiles.bin').write_bytes(self.meta)
        (ROOT / f'data/tilesets/{self.name}_attributes.bin').write_bytes(self.attr)
        (ROOT / f'data/tilesets/{self.name}_collision.asm').write_text(self.collision + '\n')
        self.image.save(ROOT / f'gfx/tilesets/{self.name}.png')


def add_dome_door():
    tileset = Tileset(DOME_TILESET)
    for tile, (left, top) in DOME_TILES.items():
        for y in range(8):
            for x in range(8):
                tileset.image.putpixel((tile % 16 * 8 + x, tile // 16 * 8 + y), SHADES[DOME_ART[top + y][left + x]])
    block = len(tileset.meta) // 16
    meta = tileset.meta[DOME_WALL * 16:DOME_WALL * 16 + 16]
    attr = tileset.attr[DOME_WALL * 16:DOME_WALL * 16 + 16]
    for i, tile, attribute in ((0, 0x4a, SIGN_PALETTE), (1, 0x4b, SIGN_PALETTE), (2, 0x5a, 0), (3, 0x5a, FLIP_X),
                               (6, 0x5b, 0), (7, 0x5b, FLIP_X)):
        meta[i], attr[i] = tile, attribute
    for i in (10, 11):  # no skirting board in a doorway
        meta[i], attr[i] = meta[14], attr[14]
    tileset.meta += meta
    tileset.attr += attr
    tileset.collision += '\n\ttilecoll WALL, DOOR, FLOOR, FLOOR ; %02x' % block
    tileset.write()
    width = int(re.search(r'map_const INDIGO_PLATEAU_POKECENTER_1F,\s*(\d+)',
                          (ROOT / 'constants/map_constants.asm').read_text())[1])
    path = ROOT / f'maps/{DOME_MAP}.ablk'
    blocks = bytearray(path.read_bytes())
    assert blocks[DOME_AT[1] * width + DOME_AT[0]] == DOME_WALL
    blocks[DOME_AT[1] * width + DOME_AT[0]] = block
    path.write_bytes(blocks)
    print(DOME_MAP, '%02x' % block)


def is_there(tileset):
    tile = next(iter(MIRRORED[tileset.name]))
    return all(tileset.image.getpixel((tile % 16 * 8 + x, tile // 16 * 8 + y)) == SHADES[row[x]]
               for y, row in enumerate(SIGNS[tileset.name]) for x in range(8))


def main():
    tilesets = {name: Tileset(name) for name in MIRRORED}
    if '--check' in sys.argv or any(is_there(t) for t in tilesets.values()):
        for town, buildings in TOWNS.items():
            for name, (x, y), *_ in buildings:
                print(f'{name}: door of {town} at ({2 * x + 1}, {2 * y + 1})')
        print(f'Pokemon Dome: door of {DOME_MAP} at ({2 * DOME_AT[0] + 1}, {2 * DOME_AT[1]})')
        return
    for tileset in tilesets.values():
        tileset.add_sign()
        tileset.add_halves()
    maps = (ROOT / 'data/maps/maps.asm').read_text()
    sizes = (ROOT / 'constants/map_constants.asm').read_text()
    for town, buildings in TOWNS.items():
        constant = re.sub(r'(?<=[a-z])(?=[A-Z])', '_', town).upper()
        width = int(re.search(rf'map_const {constant},\s*(\d+)', sizes)[1])
        tileset = tilesets[re.search(rf'map {town}, TILESET_(\w+)', maps)[1].lower()]
        path = ROOT / f'maps/{town}.ablk'
        blocks = bytearray(path.read_bytes())
        old = lambda at: blocks[at[1] * width + at[0]]
        new = {}
        for name, (x, y), door, wall, roof in buildings:
            new[x, y] = old(door)
            new[x + 1, y] = tileset.wall_with_sign(old(wall))
            if roof:
                new[x, y - 1], new[x + 1, y - 1] = old(roof[0]), old(roof[1])
        new.update(OTHER_BLOCKS.get(town, {}))
        for (x, y), block in new.items():
            blocks[y * width + x] = block
        path.write_bytes(blocks)
    for tileset in tilesets.values():
        tileset.write()
        print(tileset.name, {'%02x' % wall: '%02x' % block for wall, block in tileset.sign_blocks.items()})
    add_dome_door()


if __name__ == '__main__':
    main()
