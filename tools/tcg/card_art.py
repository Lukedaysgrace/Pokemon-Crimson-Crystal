#!/usr/bin/env python3
"""The pictures of the cards, packed so that all of them have room.

usage: card_art.py pack PICTURE.2bpp PALETTES OUT.card
       card_art.py sections GFX_FIXED.asm FOLDER

A .card is the 48 tiles, packed, and then the palettes (8 bytes, or 40 for the second
game's cards: three palettes, and two bits for each tile that say which it uses),
filled up to a multiple of 8, because cards refer to their pictures by address / 8.

Packing: of every 8 bytes one says which of them are the same as the byte two before (the
same bit plane, one row up), starting at bit 7. The others follow. "Two before" goes on
over the end of a tile, and is 0 at the start. KernelCopyCardGfx in crimson/kernel.asm
unpacks this.

"sections" distributes the pictures over the "Card Gfx" sections of gfx_fixed.asm, as many
to each bank as fit. Run it when pictures were added or have changed so much that a
section has become too long. FOLDER is where the .card files are (tcg/build/src).
"""

import re
import sys
from pathlib import Path

TILES, BANK = 48, 0x4000


def pack(data):
    assert len(data) == TILES * 16, len(data)
    out, before = bytearray(), bytes(2) + data
    for i in range(0, len(data), 8):
        same = [data[i + k] == before[i + k] for k in range(8)]
        out.append(sum(s << 7 - k for k, s in enumerate(same)))
        out += bytes(data[i + k] for k in range(8) if not same[k])
    return bytes(out)


def card(picture, palettes):
    out = pack(picture) + palettes
    return out + bytes(-len(out) % 8)


def sections(path, folder):
    text = Path(path).read_text(encoding='utf8')
    head, rest = text.split('SECTION "Card Gfx 1"', 1)
    new = rest.index('NewCardGraphics::')
    entry = re.compile(r'^(\w+CardGfx)::\n\tINCBIN "(gfx/cards/[\w/]+)\.card"', re.M)
    out, number = [head.rstrip() + '\n'], 0
    for start, part in (('CardGraphics::', rest[:new]), ('NewCardGraphics::', rest[new:])):
        used = BANK
        if start == 'NewCardGraphics::':
            out.append("\n; The second game's cards, with three palettes each. They have to start a bank.\n")
        for label, name in entry.findall(part):
            size = (Path(folder) / (name + '.card')).stat().st_size
            if used + size > BANK:
                number, used = number + 1, 0
                out.append('\nSECTION "Card Gfx %d", ROMX\n' % number)
                if start:
                    out.append('\n%s\n' % start)
                    start = ''
            used += size
            out.append('\n%s::\n\tINCBIN "%s.card"\n' % (label, name))
    Path(path).write_text(''.join(out), encoding='utf8')
    print('%d sections' % number)


if __name__ == '__main__':
    if len(sys.argv) == 5 and sys.argv[1] == 'pack':
        Path(sys.argv[4]).write_bytes(card(Path(sys.argv[2]).read_bytes(), Path(sys.argv[3]).read_bytes()))
    elif len(sys.argv) == 4 and sys.argv[1] == 'sections':
        sections(*sys.argv[2:])
    else:
        sys.exit(__doc__)
