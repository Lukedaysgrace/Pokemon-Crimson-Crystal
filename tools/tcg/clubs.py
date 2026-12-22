#!/usr/bin/env python3
"""Turn the original's card club rooms into Crimson Crystal tilesets and maps.

    clubs.py POKETCG_FOLDER [--preview FOLDER]

Both games put a step on 16x16 pixels, so rooms carry over one to one: four of TCG's
steps make a block. Writes, for each tileset, the picture, the blocks, their colours and
collision, and for each map its palettes and its .ablk:

    gfx/tilesets/tcg/*.png, *.pal      data/tilesets/tcg/*.bin, *.asm
    maps/Tcg*.ablk                     data/tilesets/tcg_clubs.asm

Once a map has been changed in a map editor, change it there: this overwrites it.

What does not fit by itself:
* TCG has 8 background palettes, and here the last one is for text. Rooms that use
  all 8 have the two merged that come closest.
* Tiles $60-$7f of the first bank belong to the text box, so a tileset is up to 96 tiles
  there and then 128 in the second bank.
* Rooms with a height that is not a whole number of blocks get black below.
"""

import argparse
import re
from pathlib import Path

from PIL import Image

from rooms import Room

ROOT = Path(__file__).resolve().parents[2]
BANK0_TILES, BANK1_AT = 96, 128
TEXT_PALETTE = '\tRGB 31,31,16, 31,31,16, 14,09,00, 00,00,00 ; text'

CLUBS = ['rock', 'grass', 'lightning', 'psychic', 'water', 'fighting', 'science', 'fire']
# map -> (tileset, room of the original, its name in the original's warp data)
MAPS = {
    'TcgMasonLaboratory': ('mason_laboratory', 'mason_laboratory', 'MasonLaboratory'),
    'TcgDeckMachineRoom': ('mason_laboratory', 'deck_machine_room', 'DeckMachineRoom'),
}
for club in CLUBS:
    MAPS['Tcg%sClubEntrance' % club.title()] = ('entrance', club + '_club_entrance', club.title() + 'ClubEntrance')
    MAPS['Tcg%sClub' % club.title()] = (club + '_club', club + '_club', club.title() + 'Club')
MAPS['TcgChallengeHall'] = ('challenge_hall', 'challenge_hall', 'ChallengeHall')
MAPS['TcgPokemonDomeEntrance'] = ('pokemon_dome_entrance', 'pokemon_dome_entrance', 'PokemonDomeEntrance')
MAPS['TcgPokemonDome'] = ('pokemon_dome', 'pokemon_dome', 'PokemonDome')
MAPS['TcgHallOfHonor'] = ('hall_of_honor', 'hall_of_honor', 'HallOfHonor')


def constant(name):
    """TcgRockClub -> TCG_ROCK_CLUB"""
    return re.sub(r'(?<=[a-z])(?=[A-Z])', '_', name).upper()


def warps_of(source, room):
    """The warps out of a room: (x, y, destination, x and y there), in steps."""
    text = (source / 'src/data/warps.asm').read_text()
    body = re.search(r'^%sWarpData:\n(.*?)db \$00, \$00\n' % room, text, re.M | re.S)[1]
    return [(int(x, 16) // 2, int(y, 16) // 2, name, int(u, 16) // 2, int(v, 16) // 2) for x, y, name, u, v in
            re.findall(r'db \$(\w+), \$(\w+), (\w+),\s*\$(\w+), \$(\w+)', body)]


def direction(room, x, y):
    if y == 0:
        return 'UP'
    if x == 0:
        return 'LEFT'
    return 'RIGHT' if x >= room.width // 2 - 1 else 'DOWN'


# The last row of the medal on the floor of each entrance (the Grass Club's third one
# too). The original repeats another club's tiles there, although it has the right ones:
# https://github.com/pret/poketcg/blob/master/bugs_and_glitches.md
MEDALS = {
    'lightning': {3: 'BC B9 CA BF'}, 'rock': {3: 'BC B9 DA BF'}, 'psychic': {3: 'BC C9 CA BF'},
    'fire': {3: 'BC C9 CA BF'}, 'science': {3: 'BC BD C4 BF'}, 'water': {3: 'BC C9 CA BF'},
    'grass': {2: 'AC B6 B7 B8', 3: 'BC B9 BA BF'},
}


def right_medal(room):
    tiles, w = bytearray(room.tiles), room.width
    at = tiles.index(bytes.fromhex('8C8D8E8F'))
    for row, numbers in MEDALS.get(room.name.split('_')[0], {}).items():
        tiles[at + row * w:at + row * w + 4] = bytes.fromhex(numbers)
    room.tiles = bytes(tiles)


def luminance(colour):
    """Roughly. Dark blues count for more than they should, or they'd win from brown."""
    return colour[0] * 30 + colour[1] * 60 + colour[2] * 26


def outside(room):
    """The steps below the walls that show nothing. In some rooms the original draws them
    in several dark colours. There the screen ends with the room, but here it doesn't, so
    they have to be the same as what is outside the map."""
    empty = lambda i: set(room.picture[room.index(room.tiles[i], room.attributes[i])].get_flattened_data()) == {3}
    w, found = room.width, set()
    for x in range(w):
        i = (room.height - 1) * w + x
        while i >= 0 and empty(i):
            found.add(i)
            i -= w
    return found


def without_lobby(room):
    """Close the way to the lobby, which is not here: make the left wall of a club's
    entrance like the right one."""
    tiles, attributes, walls = bytearray(room.tiles), bytearray(room.attributes), bytearray(room.walls)
    w = room.width
    for y in range(room.height - 4):
        for x in range(2):
            tiles[y * w + x] = room.tiles[y * w + w - 1 - x]
            attributes[y * w + x] = room.attributes[y * w + w - 1 - x] ^ 0x20
    # the step beside the door has a bit of its frame
    for y in range(6, room.height - 4):
        for x in range(2, 6):
            tiles[y * w + x], attributes[y * w + x] = \
                room.tiles[y * w + x + 10], room.attributes[y * w + x + 10]
    for y in range(room.height // 2 - 1):
        walls[y * w // 2] = 0x80
    room.tiles, room.attributes, room.walls = bytes(tiles), bytes(attributes), bytes(walls)


def seven_palettes(room):
    """Renumber the palettes to 0-6. Returns {old: new} and the seven palettes."""
    pixels = {}
    for tile, attributes in zip(room.tiles, room.attributes):
        counts = pixels.setdefault(attributes & 7, [0] * 4)
        for value in room.picture[room.index(tile, attributes)].get_flattened_data():
            counts[value] += 1
    used = sorted(pixels)
    into = {n: n for n in used}
    if len(used) == 8:
        def cost(a, b):  # of drawing b with a's colours
            return sum(pixels[b][i] * sum((p - q) ** 2 for p, q in zip(room.palettes[a][i], room.palettes[b][i]))
                       for i in range(4))
        cheapest, keep, lose = min((cost(a, b), a, b) for a in used for b in used if a != b)
        into[lose] = keep
        print('  %s: palette %d drawn with %d, cost per pixel %.0f' % (
            room.name, lose, keep, (cheapest / sum(pixels[lose])) ** .5))
        used.remove(lose)
    numbers = {}
    for n in used:  # keep the number where possible
        numbers[n] = n if n != 7 else next(i for i in range(7) if i not in used)
    colours = [room.palettes[0]] * 7
    for n in used:
        colours[numbers[n]] = room.palettes[n]
    return {n: numbers[into[n]] for n in into}, colours


class Tileset:
    def __init__(self, name):
        self.name, self.tiles, self.blocks, self.pictures = name, {}, {}, []
        self.black = None

    def tile(self, picture):
        """(tile number, bank bit) of a picture."""
        key = picture.tobytes()
        if key not in self.tiles:
            n = len(self.tiles)
            assert n < BANK0_TILES + 128, self.name + ' has too many tiles'
            self.tiles[key] = (n, 0) if n < BANK0_TILES else (n - BANK0_TILES, 8)
            self.pictures.append(picture)
        return self.tiles[key]

    def block(self, tiles, attributes, collision):
        key = tuple(tiles), tuple(attributes), tuple(collision)
        assert len(self.blocks) < 256
        return self.blocks.setdefault(key, len(self.blocks))

    def add(self, room, warps):
        numbers, colours = seven_palettes(room)
        if not self.black:
            # below the room, and as block 0 what is outside the map
            darkest = min(range(7), key=lambda n: luminance(colours[n][3]))
            tile, bank = self.tile(Image.new('L', (8, 8), 3))
            self.black = tile, bank | darkest
            self.block([tile] * 16, [bank | darkest] * 16, ['WALL'] * 4)
        void = outside(room)
        carpets = {(x, y): 'WARP_CARPET_' + direction(room, x, y) for x, y, *_ in warps}
        # the doors that only open for a champion are signs with a script here
        carpets.update({(x, y): 'WALL' for x, y, to, *_ in warps
                        if to == 'HALL_OF_HONOR' or to == 'POKEMON_DOME' and y == 0})
        across, down = (room.width + 3) // 4, (room.height + 3) // 4
        out = []
        for by in range(down):
            for bx in range(across):
                tiles, attributes, collision = [], [], []
                for y in range(by * 4, by * 4 + 4):
                    for x in range(bx * 4, bx * 4 + 4):
                        i = y * room.width + x
                        if x < room.width and y < room.height and i not in void:
                            old = room.attributes[i]
                            tile, bank = self.tile(room.picture[room.index(room.tiles[i], old)])
                            tiles.append(tile)
                            attributes.append(old & 0xE0 & ~0x80 | bank | numbers[old & 7])
                        else:
                            tiles.append(self.black[0])
                            attributes.append(self.black[1])
                for y in (by * 2, by * 2 + 1):
                    for x in (bx * 2, bx * 2 + 1):
                        if x >= room.width // 2 or y >= room.height // 2:
                            collision.append('WALL')
                        elif (x, y) in carpets:
                            collision.append(carpets[x, y])
                        else:
                            collision.append('WALL' if room.walls[y * (room.width // 2) + x] else 'FLOOR')
                out.append(self.block(tiles, attributes, collision))
        return across, down, bytes(out), colours

    def write(self):
        count = len(self.pictures) if len(self.pictures) <= BANK0_TILES else \
            BANK1_AT + len(self.pictures) - BANK0_TILES
        sheet = Image.new('P', (128, (count + 15) // 16 * 8), 0)
        sheet.putpalette([255] * 3 + [170] * 3 + [85] * 3 + [0] * 3)
        for n, picture in enumerate(self.pictures):
            at = n if n < BANK0_TILES else n - BANK0_TILES + BANK1_AT
            sheet.paste(picture.convert('P'), (at % 16 * 8, at // 16 * 8))
        for folder in ('gfx/tilesets/tcg', 'data/tilesets/tcg'):
            (ROOT / folder).mkdir(parents=True, exist_ok=True)
        sheet.save(ROOT / f'gfx/tilesets/tcg/{self.name}.png', bits=2)
        base = ROOT / 'data/tilesets/tcg'
        (base / f'{self.name}_metatiles.bin').write_bytes(bytes(t for b in self.blocks for t in b[0]))
        (base / f'{self.name}_attributes.bin').write_bytes(bytes(t for b in self.blocks for t in b[1]))
        (base / f'{self.name}_collision.asm').write_text(''.join(
            '\ttilecoll %s ; %02x\n' % (', '.join(b[2]), n) for n, b in enumerate(self.blocks)))
        print('%-22s %3d tiles, %3d blocks' % (self.name, len(self.pictures), len(self.blocks)))


def rgb(colours):
    return '\tRGB ' + ', '.join('%02d,%02d,%02d' % tuple((v * 31 + 127) // 255 for v in c) for c in colours)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('source', type=Path)
    ap.add_argument('--preview', type=Path)
    args = ap.parse_args()
    tilesets, sizes = {}, {}
    for name, (tileset, room_name, label) in MAPS.items():
        room = Room(args.source, room_name)
        warps = warps_of(args.source, label)
        if tileset == 'entrance':
            without_lobby(room)
            right_medal(room)
            warps = [w for w in warps if not w[2].endswith('LOBBY')]
        tileset = tilesets.setdefault(tileset, Tileset(tileset))
        across, down, blocks, colours = tileset.add(room, warps)
        (ROOT / f'maps/{name}.ablk').write_bytes(blocks)
        (ROOT / 'gfx/tilesets/tcg').mkdir(parents=True, exist_ok=True)
        (ROOT / f'gfx/tilesets/tcg/{name}.pal').write_text(
            ''.join(rgb(c) + '\n' for c in colours) + TEXT_PALETTE + '\n')
        sizes[name] = across, down
        if args.preview:
            preview(tileset, across, down, blocks, colours).save(args.preview / (name + '.png'))
    for tileset in tilesets.values():
        tileset.write()
    asm = ['; The card clubs, from the original game. Made by tools/tcg/clubs.py.', '']
    for i, name in enumerate(tilesets):
        label = 'TilesetTcg' + ''.join(w.title() for w in name.split('_'))
        if i % 6 == 0:
            asm += ['', 'SECTION "Card Club Tilesets %d", ROMX' % (i // 6 + 1)]
        asm += ['', label + 'GFX:', f'\tINCBIN "gfx/tilesets/tcg/{name}.2bpp.lz"',
                label + 'Meta:', f'\tINCBIN "data/tilesets/tcg/{name}_metatiles.bin"',
                label + 'Coll:', f'INCLUDE "data/tilesets/tcg/{name}_collision.asm"',
                label + 'Attr:', f'\tINCBIN "data/tilesets/tcg/{name}_attributes.bin"']
    asm += ['', '', 'SECTION "Card Club Palettes", ROMX', '',
            'LoadCardClubPalette::', '; the background palettes of [wMapNumber], in the card clubs\' map group',
            '\tld a, [wMapNumber]', '\tdec a', '\tld hl, CardClubPalettes', '\tld bc, 8 palettes',
            '\tcall AddNTimes', '\tld de, wBGPals1', '\tld bc, 8 palettes', '\tld a, BANK(wBGPals1)',
            '\tjp FarCopyWRAM', '', 'CardClubPalettes:']
    for name in MAPS:
        asm.append(f'INCLUDE "gfx/tilesets/tcg/{name}.pal"')
    asm.append('\tassert @ - CardClubPalettes == NUM_CARD_CLUB_MAPS * 8 palettes')
    (ROOT / 'data/tilesets/tcg_clubs.asm').write_text('\n'.join(asm) + '\n')
    for name, (across, down) in sizes.items():
        print('\tmap_const %-40s %2d, %2d' % (constant(name) + ',', across, down))


def preview(tileset, across, down, blocks, colours):
    """What Crimson will show, drawn from what was made and not from the original."""
    pictures, listed = tileset.pictures, list(tileset.blocks)
    out = Image.new('RGB', (across * 32, down * 32))
    for n, block in enumerate(blocks):
        tiles, attributes, _ = listed[block]
        for i in range(16):
            a = attributes[i]
            picture = pictures[tiles[i] + (BANK0_TILES if a & 8 else 0)]
            if a & 0x20:
                picture = picture.transpose(Image.FLIP_LEFT_RIGHT)
            if a & 0x40:
                picture = picture.transpose(Image.FLIP_TOP_BOTTOM)
            piece = Image.new('RGB', (8, 8))
            piece.putdata([colours[a & 7][v] for v in picture.get_flattened_data()])
            out.paste(piece, (n % across * 32 + i % 4 * 8, n // across * 32 + i // 4 * 8))
    return out


if __name__ == '__main__':
    main()
