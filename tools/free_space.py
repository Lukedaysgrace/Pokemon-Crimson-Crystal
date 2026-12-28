#!/usr/bin/env python3
"""How much room is left in the ROM and in memory, from a build's .map file.

    make freespace                          the usual way
    python3 tools/free_space.py [options] [pokecrystal.map]

    --all             list every ROM bank, not only those with 256 bytes or more
    --picture FILE    also draw every bank: one column each, filled from the top
"""

import argparse
import re
import struct
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SIZES = {'ROM0': 0x4000, 'ROMX': 0x4000, 'VRAM': 0x2000, 'SRAM': 0x2000,
         'WRAM0': 0x1000, 'WRAMX': 0x1000, 'HRAM': 0x7f}
STARTS = {'ROM0': 0, 'ROMX': 0x4000, 'VRAM': 0x8000, 'SRAM': 0xa000,
          'WRAM0': 0xc000, 'WRAMX': 0xd000, 'HRAM': 0xff80}


def read_map(path):
    """{(type, bank): [(start, end, section name), ...]}, end not included."""
    banks, bank = {}, None
    for line in Path(path).read_text(encoding='utf-8').splitlines():
        if m := re.match(r'(\w+) bank #(\d+):', line):
            bank = banks.setdefault((m[1], int(m[2])), [])
        elif m := re.match(r'\s+SECTION: \$([0-9a-f]{4})(?:-\$([0-9a-f]{4}))? .*\["(.*)"\]', line):
            if m[2]:
                bank.append((int(m[1], 16), int(m[2], 16) + 1, m[3]))
    if not banks:
        sys.exit(f'{path} is not a map file from rgblink')
    return banks


def used(kind, sections):
    """Bytes covered (sections in a union can overlap)."""
    total = 0
    reached = STARTS[kind]
    for start, end, _ in sorted(sections):
        total += max(0, end - max(start, reached))
        reached = max(reached, end)
    return total


def picture(path, banks, count):
    column, height, per_pixel = 6, 256, 0x4000 // 256
    rows = [[] for _ in range(height)]
    for bank in range(count):
        kind = 'ROMX' if bank else 'ROM0'
        filled = bytearray(0x4000)
        for start, end, _ in banks.get((kind, bank), []):
            start, end = start - STARTS[kind], end - STARTS[kind]
            filled[start:end] = b'\1' * (end - start)
        color = (200, 60, 60) if not bank else (70, 110, 190) if bank % 2 else (120, 90, 180)
        for y in range(height):
            part = sum(filled[y * per_pixel:(y + 1) * per_pixel]) / per_pixel
            rows[y] += [round(255 - (255 - c) * part) for c in color] * column

    def chunk(kind, data):
        return struct.pack('>I', len(data)) + kind + data + struct.pack('>I', zlib.crc32(kind + data))
    Path(path).write_bytes(b'\x89PNG\r\n\x1a\n' +
                           chunk(b'IHDR', struct.pack('>IIBBBBB', column * count, height, 8, 2, 0, 0, 0)) +
                           chunk(b'IDAT', zlib.compress(b''.join(b'\0' + bytes(row) for row in rows), 9)) +
                           chunk(b'IEND', b''))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('map', nargs='?', default=ROOT / 'pokecrystal.map')
    parser.add_argument('--all', action='store_true')
    parser.add_argument('--picture', metavar='FILE')
    args = parser.parse_args()
    if not Path(args.map).exists():
        sys.exit(f'{args.map} is missing: build the ROM first')
    banks = read_map(args.map)

    count = 2
    while count <= max(b for k, b in banks if k == 'ROMX'):
        count *= 2
    free = {b: 0x4000 - used('ROMX' if b else 'ROM0', banks.get(('ROMX' if b else 'ROM0', b), []))
            for b in range(count)}
    empty = [b for b in free if free[b] == 0x4000]
    print(f'ROM: {sum(free.values()):,} of {count * 0x4000:,} bytes free, {len(empty)} empty banks')
    print(f'Home bank ($00): {free[0]:,} bytes free\n')
    print('Bank   Free   Biggest section')
    for b in sorted(free, key=lambda b: (-free[b], b)):
        if not b or (free[b] < 256 and not args.all):
            continue
        sections = banks.get(('ROMX', b), [])
        big = max(sections, key=lambda s: s[1] - s[0], default=None)
        name = f'{big[2]} ({big[1] - big[0]:,})' if big else '(empty)'
        print(f' ${b:02x} {free[b]:>7,}   {name}')
    rest = sum(1 for b in free if b and free[b] < 256)
    if not args.all and rest:
        print(f' ...and {rest} banks with less than 256 bytes (--all lists them)')

    print('\nMemory    Free')
    for kind, bank in sorted((k for k in banks if k[0] in ('WRAM0', 'WRAMX', 'SRAM', 'HRAM')),
                             key=lambda k: (['WRAM0', 'WRAMX', 'HRAM', 'SRAM'].index(k[0]), k[1])):
        left = SIZES[kind] - used(kind, banks[kind, bank])
        print(f'{kind + (f" {bank}" if kind in ("WRAMX", "SRAM") else ""):8} {left:>5,}')
    if args.picture:
        picture(args.picture, banks, count)
        print(f'\nPicture: {args.picture} (one column per bank, white is free)')


if __name__ == '__main__':
    main()
