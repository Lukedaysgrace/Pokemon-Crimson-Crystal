#!/usr/bin/env python3
"""Make the picture of the trainer card's medals page from the card game's own medals.

    medals.py POKETCG

POKETCG is a checkout of pret/poketcg. gfx/medals.png from there becomes

    gfx/trainer_card/tcg_medals.png  4x4 tiles for each medal, one below the other. The
                                     medals are three tiles wide: in each column they stand
                                     a little further to the right in their four, so that
                                     there are 10 pixels between them on the card
    gfx/trainer_card/tcg_title.png   MEDALS, in the letters of leaders.png
"""

import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'gfx/trainer_card'
SIZE, PLACE = 24, 32
RIGHT, DOWN = (1, 3, 5, 7), 4
M = ('#...#', '##.##', '#.#.#', '#...#', '#...#')
L = ('#...', '#...', '#...', '#...', '####')


def medals(source):
    sheet = Image.open(source / 'gfx/medals.png').convert('L')
    out = Image.new('L', (PLACE, PLACE * 8), 255)
    for i in range(8):
        x, y = i % 4 * SIZE, i // 4 * SIZE
        out.paste(sheet.crop((x, y, x + SIZE, y + SIZE)), (RIGHT[i % 4], i * PLACE + DOWN))
    out.save(OUT / 'tcg_medals.png')


def title():
    letters = Image.open(OUT / 'leaders.png').convert('L').crop((0, 64, 40, 72)).point(lambda v: 255 * (v > 127))
    out, x = Image.new('L', (40, 8), 255), 2
    for letter in (M, (27, 4), (15, 5), (9, 5), L, (32, 5)):
        if isinstance(letter[0], str):
            for y, row in enumerate(letter):
                for i, c in enumerate(row):
                    if c == '#':
                        out.putpixel((x + i, 3 + y), 0)
            x += len(letter[0]) + 1
        else:
            at, width = letter
            out.paste(letters.crop((at, 3, at + width, 8)), (x, 3))
            x += width + 1
    out.save(OUT / 'tcg_title.png')


def main():
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    source = Path(sys.argv[1])
    source = source / 'src' if (source / 'src').exists() else source
    medals(source)
    title()


if __name__ == '__main__':
    main()
