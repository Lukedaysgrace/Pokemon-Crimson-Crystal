#!/usr/bin/env python3
"""Turn TCG's overworld characters into Crimson Crystal sprite sheets.

    characters.py POKETCG_FOLDER [--preview PNG]

Reads the sheets and the frame data of the original (a clone of pret/poketcg, which is
only read) and writes gfx/tcg/characters/*.png: 16x96, six frames of 16x16 in the order
overworld sprites have here: standing down, up and left, then a step down, up and left.
In TCG a walk goes step, stand, mirrored step, stand, as it does here, and left is right
mirrored.
"""

import argparse
import re
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]

# direction -> (animation, which of its frames is the stand, which is the step)
FRAMES = [('DOWN', 1), ('UP', 1), ('LEFT', 0), ('DOWN', 0), ('UP', 0), ('LEFT', 1)]
NOT_CHARACTERS = ('torch', 'legendary_card')
# clerk has one frame for each direction, and Amy only a few of getting up from her
# deck chair: the last one is used for every direction
AMY_UP = 47


def blocks(source):
    """label -> its lines, for every AnimData and AnimFrameTable."""
    out, name = {}, None
    for path in [*sorted((source / 'src').rglob('*.asm'))]:
        for line in path.read_text().splitlines():
            match = re.match(r'(Anim(?:Data|FrameTable)\d+)::', line)
            if match:
                name = match[1]
                out[name] = []
            elif re.match(r'\w+::?', line):
                name = None
            elif name:
                out[name].append(line.split(';')[0].strip())
    return out


def frames_of(data, animation):
    """The frames of an animation, each a list of (y, x, tile, mirrored)."""
    lines = data['AnimData%d' % animation]
    table = data[lines[0].split()[1]]
    order = [int(line.split()[1].rstrip(',')) for line in lines[1:] if line.startswith('frame_data')]
    pointers = [line.split()[1] for line in table if line.startswith('dw')]
    out = []
    for frame in order:
        at = table.index(pointers[frame])
        tiles = []
        for line in table[at + 2:at + 2 + int(table[at + 1].split()[1])]:
            y, x, tile, flags = [part.strip() for part in line[2:].split(',')]
            tiles.append((int(y), int(x), int(tile), 'XFLIP' in flags))
        out.append(tiles)
    return out


def draw(sheet, tiles):
    """One 16x16 frame, as colour numbers 0-3."""
    out = Image.new('P', (16, 16), 0)
    for y, x, tile, mirrored in tiles:
        left, top = tile % (sheet.width // 8) * 8, tile // (sheet.width // 8) * 8
        piece = sheet.crop((left, top, left + 8, top + 8))
        if mirrored:
            piece = piece.transpose(Image.FLIP_LEFT_RIGHT)
        out.paste(piece, (x, y))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('source', type=Path)
    ap.add_argument('--preview', type=Path)
    args = ap.parse_args()
    data = blocks(args.source)
    names = {'UP': 0, 'RIGHT': 1, 'DOWN': 2, 'LEFT': 3}
    animations = {name: frames_of(data, number) for name, number in names.items()}
    clerk = {name: frames_of(data, 10 + number) for name, number in names.items()}
    target = ROOT / 'gfx/tcg/characters'
    target.mkdir(parents=True, exist_ok=True)
    done = []
    for path in sorted((args.source / 'src/gfx/overworld_sprites').glob('*.png')):
        name = path.stem
        if name in NOT_CHARACTERS:
            continue
        sheet = Image.open(path).convert('L').point(lambda v: 3 - v // 85)
        out = Image.new('P', (16, 96), 0)
        out.putpalette([255] * 3 + [170] * 3 + [85] * 3 + [0] * 3)
        for i, (direction, frame) in enumerate(FRAMES):
            if name == 'amy':
                tiles = frames_of(data, AMY_UP)[2]
                top, left = min(t[0] for t in tiles), min(t[1] for t in tiles)
                tiles = [(y - top, x - left, tile, mirrored) for y, x, tile, mirrored in tiles]
            elif name == 'clerk':
                tiles = clerk[direction][0]
            else:
                tiles = animations[direction][frame]
            out.paste(draw(sheet, tiles), (0, i * 16))
        out.save(target / (name + '.png'), bits=2)
        done.append((name, out))
    print(len(done), 'characters')
    if args.preview:
        picture = Image.new('RGB', (len(done) * 18, 100), (160, 200, 160))
        for i, (name, sheet) in enumerate(done):
            colours = sheet.convert('RGB')
            mask = sheet.convert('L').point(lambda v: 0 if v == 255 else 255)
            picture.paste(colours, (i * 18 + 1, 2), mask)
        picture.resize((picture.width * 3, 300), Image.NEAREST).save(args.preview)


if __name__ == '__main__':
    main()
