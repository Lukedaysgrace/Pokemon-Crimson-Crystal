#!/usr/bin/env python3
"""Celadon Hotel: TILESET_HOTEL + lobby, 2F-4F hallways and guest rooms.

The graphics and the first $4d blocks come from Polished Crystal's hotel
tileset (copied into tools/celadon_hotel/source/). The layouts below are
drawn one character per step (16x16 px); the script packs each 2x2 group of
steps into a block, reusing an existing block when one matches and appending
a new one otherwise.

Writes:
  gfx/tilesets/hotel.png
  data/tilesets/hotel_metatiles.bin, hotel_attributes.bin, hotel_collision.asm
  maps/CeladonHotel*.ablk
  previews/celadon_hotel/*.png

Blocks no hotel map uses are dropped, so the tileset only holds what the
maps need. Re-running overwrites the .ablk files, so once you start editing the maps in
a map editor, edit those files directly instead of re-running this.
"""
import os, re, shutil, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'source')

# ---------------------------------------------------------------------------
# Step legend: char -> (source block, quadrant 0=TL 1=TR 2=BL 3=BR, collision
# override or None to keep the source block's collision for that quadrant)
LEGEND = {
    '.': (0x01, 0, None),   # cream marble floor
    ',': (0x02, 0, None),   # pink carpet
    'm': (0x03, 2, None),   # exit mat (warp carpet down)
    'l': (0x0c, 0, None),   # pink runner, left edge
    'r': (0x0d, 1, None),   # pink runner, right edge
    'W': (0x04, 0, None),   # wall
    'w': (0x3b, 1, None),   # window
    'U': (0x08, 0, 'STAIRCASE'),  # stairs up
    'D': (0x09, 0, 'STAIRCASE'),  # stairs down
    'S': (0x08, 1, None),   # room plaque / notice
    'd': (0x0a, 0, None),   # door
    'P': (0x13, 1, None),   # framed picture
    'p': (0x06, 0, None),   # potted plant, leaves
    'q': (0x06, 2, None),   # potted plant, pot on marble
    'Q': (0x28, 2, None),   # potted plant, pot on carpet
    '[': (0x33, 2, 'COUNTER'),  # white counter / bench, left end
    'c': (0x10, 0, None),   # white counter, middle
    ']': (0x33, 3, 'COUNTER'),  # white counter / bench, right end
    'Y': (0x1c, 0, None),   # display shelf (wall row), left
    'Z': (0x1c, 1, None),   # display shelf (wall row), right
    'y': (0x1c, 2, None),   # display shelf base, left
    'z': (0x1c, 3, None),   # display shelf base, right
    'h': (0x15, 3, None),   # pink armchair (marble floor)
    'H': (0x26, 0, None),   # gold armchair (carpet)
    'b': (0x23, 0, None),   # bed, head
    'B': (0x23, 2, None),   # bed, foot
    'k': (0x21, 0, None),   # bookshelf, top (wall row)
    'K': (0x21, 2, None),   # bookshelf, bottom
    'o': (0x21, 3, None),   # Poke Ball bin
    'x': (0x22, 2, None),   # dresser, left
    'X': (0x22, 3, None),   # dresser, right
    't': (0x43, 2, None),   # trash can (marble floor)
    '5': (0x41, 0, None),   # dining table TL
    '6': (0x41, 1, None),   # dining table TR
    '7': (0x41, 2, None),   # dining table BL
    '8': (0x41, 3, None),   # dining table BR
    '(': (0x39, 2, None),   # tea table TL
    ')': (0x39, 3, None),   # tea table TR
    '{': (0x3d, 0, None),   # tea table BL
    '}': (0x3d, 1, None),   # tea table BR
    'e': (0x38, 3, None),   # chair facing right
    'f': (0x3a, 2, None),   # chair facing left
    'v': (0x31, 2, None),   # chair facing down
}

# Carpet restyle: Polished Crystal's pink carpet ($03), exit mat ($04) and
# runner edge ($13) are redrawn as a sage diamond lattice on BG palette 6
# (the hotel's otherwise-unused roof slot; see gfx/tilesets/hotel.pal).
# Shades: 0 pale sage, 1 sage, 2 deep sage, 3 darkest.
CARPET_PAL = 6
def _carpet_px(x, y):
    d = abs(x - 3.5) + abs(y - 3.5)
    return 2 if d == 4 else 0 if d == 1 else 1
CARPET_TILES = {
    0x03: [''.join(str(_carpet_px(x, y)) for x in range(8)) for y in range(8)],
    0x04: ['22222222', '33333333', '33333333', '32323232', '23232323', '33333333', '33333333', '22222222'],
    0x13: ['302' + ''.join(str(_carpet_px(x, y)) for x in range(3, 8)) for y in range(8)],
}

def restyle_carpet(t, a):
    """Move carpet tiles to the sage palette; mirror the runner's right edge."""
    for i in range(16):
        if t[i] in CARPET_TILES and not a[i] & 0x08:
            a[i] = (a[i] & ~7) | CARPET_PAL
            if t[i] == 0x13 and i % 2 == 1:
                a[i] |= 0x20

# Tiles added to Polished Crystal's graphics (free slots from $74 up).
WOOD = 0x74  # plain wood tabletop
EXTRA_TILES = {
    WOOD: ['11111111'] * 8,
}

# Kitchen fixtures from the Player's House tileset and the checkered floor from
# Rage Blue's S.S. Anne kitchen (both in source/kitchen.png). Crimson
# copies png tiles 128+ to VRAM bank 1 at $9000, so in the metatiles they are
# tile IDs $00+ with the bank bit set in their attributes.
KITCHEN_SRC = ['fridge_tl', 'fridge_tr', 'fridge_ml', 'fridge_mr', 'fridge_bl', 'fridge_br',
               'stove_tl', 'stove_tr', 'stove_bl', 'stove_br', 'sink_tl', 'sink_tr', 'sink_bl', 'sink_br',
               'floor_dither', 'floor_blank',
               'trash_tl', 'trash_tr', 'trash_bl', 'trash_br']  # trash can on the tile floor (built in write_png)
K = {name: i for i, name in enumerate(KITCHEN_SRC)}
BANK1 = 0x08

# Steps built tile by tile: char -> (tiles TL TR BL BR, attributes, collision)
CUSTOM = {
    '1': ([0x46, 0x47, 0x49, WOOD], [0x05] * 4, 'WALL'),  # wooden table TL
    '2': ([0x47, 0x48, WOOD, 0x59], [0x05] * 4, 'WALL'),  # wooden table TR
    '3': ([0x49, WOOD, 0x56, 0x57], [0x05] * 4, 'WALL'),  # wooden table BL
    '4': ([WOOD, 0x59, 0x57, 0x58], [0x05] * 4, 'WALL'),  # wooden table BR
    'A': ([0x05, 0x05, K['fridge_tl'], K['fridge_tr']], [0x05, 0x05, BANK1, BANK1], 'WALL'),  # fridge, top (wall row)
    'a': ([K['fridge_ml'], K['fridge_mr'], K['fridge_bl'], K['fridge_br']], [BANK1] * 4, 'WALL'),  # fridge, bottom
    'O': ([K['stove_tl'], K['stove_tr'], K['stove_bl'], K['stove_br']], [BANK1] * 4, 'WALL'),  # stove
    'u': ([K['sink_tl'], K['sink_tr'], K['sink_bl'], K['sink_br']], [BANK1, BANK1, BANK1 | 5, BANK1 | 5], 'WALL'),  # sink
    '_': ([K['floor_blank'], K['floor_dither'], K['floor_dither'], K['floor_blank']], [BANK1] * 4, 'FLOOR'),  # kitchen tile floor
    'T': ([K['trash_tl'], K['trash_tr'], K['trash_bl'], K['trash_br']], [BANK1] * 4, 'WALL'),  # trash can on the tile floor
}

# ---------------------------------------------------------------------------
# Layouts. One character per step; spaces are ignored.
MAPS = {}

MAPS['CeladonHotel'] = """
W Y Z S d W p W P W S W W p W w W W U p
. y z . . . q . . . . . . q t . . . . q
. . . . . . . [ c c c c ] . . . . . . .
. . . . . . . . . l r . . . . . . . . .
. h 1 2 h . . . . l r . . . h 1 2 h . .
. h 3 4 h . . . . l r . . . h 3 4 h . .
. . . . . . . . . l r . . . . . . . . .
. . . . . . . . . l r . . . . . . . . .
p . . . . . . . . l r . . . . . . . . p
q . . . . . . . . m m . . . . . . . . q
"""

MAPS['CeladonHotel2F'] = """
p W S d W W S d W W S d W w W W U W D p
Q , , , , , , , , , , , , , , , , , , Q
, , , , , , , , , , , , , , , , , , , ,
, , , , , , , , , , , , , , , , , , , ,
p , , , , [ ] , , , , , , [ ] , , , , p
Q , , , , , , , , , , , , , , , , , , Q
"""

MAPS['CeladonHotel3F'] = """
p W w W d S W W d S W W d S W W D W U p
q . . . . . . . . . . . . . t . . . . q
. . . . . . . . . . . . . . . . . . . .
. . . . . . . . . . . . . . . . . . . .
. . . h 1 2 h . . . . . . . . . . . . .
. . . h 3 4 h . . . . . . . . . . . . .
"""

MAPS['CeladonHotel4F'] = """
p W w W d S W w W P W w W S d W W W D p
Q , , , , , , , , , , , , , , , , , , Q
, , , , , , , , , , , , , , , , , , , ,
, , , v v , , , , , , , , , , , , , , ,
, , e 5 6 f , , , , , , , [ ] , , , , ,
, , e 7 8 f , , , , , , , , , , , , , ,
p , , , , , , , , , , , , , , , , , , p
Q , , , , , , , , , , , , , , , , , , Q
"""

MAPS['CeladonHotelRoom201'] = """
k W W w W W P W W W
K , , , , , , , b ,
, , , , , , , , B ,
, , , , , , , , , ,
, e ( ) f , , , , ,
, e { } f , , , , ,
, , , , , , , , , ,
, , , , m m , , , ,
"""

MAPS['CeladonHotelRoom202'] = """
W W W w W W W W W w W W
b , x X , , , b , , , o
B , , , , , , B , , , ,
, , , , , , , , , , , ,
, , , , , , , , ( ) , ,
, , , , , , , , { } , ,
, , , , , , , , , , , ,
, , , , , m m , , , , ,
"""

MAPS['CeladonHotelRoom203'] = """
W w W W P W W W k W
b , , , , , , , K ,
B , , , , , , , , ,
, , , , , , , , , ,
, , , , , e ( ) f ,
, , , , , e { } f ,
, , , , , , , , , ,
, , m m , , , , , ,
"""

MAPS['CeladonHotelRoom301'] = """
k W W W w W W w W W W k
K , b , , o , , , b , K
, , B , , , , , , B , ,
, , , , , , , , , , , ,
, , , , e 5 6 f , , , ,
, , , , e 7 8 f , , , ,
, , , , , , , , , , , ,
, , , , , m m , , , , ,
"""

MAPS['CeladonHotelRoom302'] = """
W W w W W W P W W W w W W k
b , x X , , , , , , , , , K
B , , , , , , , , , , , , ,
, , , , , , , , , , , , , ,
, , , , , , , , H 1 2 H , ,
, , , , , , , , H 3 4 H , ,
, , , , , , , , , , , , , ,
, , , m m , , , , , , , , ,
"""

MAPS['CeladonHotelRoom303'] = """
W W k W W w W W W W
, , K , , x X , , b
, , , , , , , , , B
, v v , , , , , , ,
, ( ) , , , , , , ,
, { } , , , , , , ,
, , , , , , , , , ,
, , , , , , m m , ,
"""

MAPS['CeladonHotelRoom401'] = """
W w W W W W W W W w W W
b , b , , , , x X , , o
B , B , , , , , , , , ,
, , , , , , , , , , , ,
, , , , , , , v v , , ,
, , , , , , e 5 6 f , ,
, , , , , , e 7 8 f , ,
, , , m m , , , , , , ,
"""

MAPS['CeladonHotelPenthouse'] = """
k W w W W P W W W W P W W w W k
K b , b , , , , , , , , x X , K
, B , B , , , , , , , , , , , ,
, , , , , , v v , , , , , , , ,
, , , , , e 5 6 f , , H 1 2 H ,
, , , , , e 7 8 f , , H 3 4 H ,
, , , , , , , , , , , , , , , ,
p , , , , , , , , , , , , , , p
Q , , , , , , , , , , , , , , Q
, , , , , , , m m , , , , , , ,
"""

MAPS['CeladonHotelKitchen'] = """
A W W W W S W W W W P W W W W A
a O u O u _ _ T _ O u O u _ _ a
_ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _
_ [ c c c c ] _ _ [ c c c ] _ _
_ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _
_ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _
_ _ [ c c ] _ _ _ ( ) ( ) _ _ _
_ _ _ _ _ _ _ _ _ { } { } _ _ _
T _ _ _ _ _ _ _ _ _ _ _ _ _ _ T
_ _ _ _ _ _ _ m m _ _ _ _ _ _ _
"""

# ---------------------------------------------------------------------------
STAIR_TILES = {0x08, 0x09, 0x18, 0x19, 0x0a, 0x0b, 0x1a, 0x1b}
COLL_RENAME = {'VOID': 'WALL', 'TRASH_CAN': 'WALL'}

def load_base():
    meta = open(os.path.join(SRC, 'hotel_metatiles.bin'), 'rb').read()
    attr = open(os.path.join(SRC, 'hotel_attributes.bin'), 'rb').read()
    colls = []
    for line in open(os.path.join(SRC, 'hotel_collision.asm')):
        m = re.match(r'\s*tilecoll\s+([A-Z_0-9]+),\s*([A-Z_0-9]+),\s*([A-Z_0-9]+),\s*([A-Z_0-9]+)', line)
        if m:
            colls.append([COLL_RENAME.get(c, c) for c in m.groups()])
    blocks = []
    for b in range(len(meta) // 16):
        t = list(meta[b*16:b*16+16]); a = list(attr[b*16:b*16+16]); c = colls[b]
        for q in range(4):  # Crimson convention: stairs are STAIRCASE, not DOOR
            if c[q] == 'DOOR' and quad_tiles(t, q)[0] in STAIR_TILES:
                c[q] = 'STAIRCASE'
        restyle_carpet(t, a)
        blocks.append((t, a, c))
    return blocks

def quad_index(q):
    r0, c0 = (q // 2) * 2, (q % 2) * 2
    return [(r0 + dy) * 4 + c0 + dx for dy in (0, 1) for dx in (0, 1)]

def quad_tiles(t, q):
    return [t[i] for i in quad_index(q)]

def get_quad(blocks, ch):
    if ch in CUSTOM:
        t, a, c = CUSTOM[ch]
        return list(t), list(a), c
    b, q, override = LEGEND[ch]
    t, a, c = blocks[b]
    idx = quad_index(q)
    return [t[i] for i in idx], [a[i] for i in idx], override or c[q]

def parse(text):
    rows = [r.replace(' ', '') for r in text.strip('\n').splitlines()]
    w = len(rows[0])
    for r in rows:
        assert len(r) == w, 'ragged row: %r' % r
    assert w % 2 == 0 and len(rows) % 2 == 0, 'layout must be an even number of steps'
    return rows

def build_map(blocks, rows):
    out = []
    for by in range(0, len(rows), 2):
        for bx in range(0, len(rows[0]), 2):
            t = [0] * 16; a = [0] * 16; c = [None] * 4
            for q in range(4):
                ch = rows[by + q // 2][bx + q % 2]
                qt, qa, qc = get_quad(blocks, ch)
                for i, dst in enumerate(quad_index(q)):
                    t[dst] = qt[i]; a[dst] = qa[i]
                c[q] = qc
            key = (t, a, c)
            for i, blk in enumerate(blocks):
                if blk == key:
                    out.append(i); break
            else:
                blocks.append(key); out.append(len(blocks) - 1)
    assert len(blocks) <= 256
    return bytes(out)

# ---------------------------------------------------------------------------
def render(blocks, png, ablk, width, out, scale=2):
    from PIL import Image
    pals = []
    for line in open(os.path.join(ROOT, 'gfx/tilesets/hotel.pal')):
        m = re.findall(r'(\d+),\s*(\d+),\s*(\d+)', line.split(';')[0])
        if len(m) == 4:
            pals.append([tuple(int(v) * 255 // 31 for v in c) for c in m])
    im = Image.open(png).convert('L')
    tiles = []
    for ty in range(im.size[1] // 8):
        for tx in range(im.size[0] // 8):
            tiles.append([[3 - im.getpixel((tx*8+x, ty*8+y)) // 85 for x in range(8)] for y in range(8)])
    data = open(ablk, 'rb').read(); h = len(data) // width
    img = Image.new('RGB', (width * 32, h * 32))
    for i, b in enumerate(data):
        t, a, _ = blocks[b]
        for j in range(16):
            tile = tiles[t[j] + (0x80 if a[j] & 0x08 else 0)]; pal = pals[a[j] & 7]
            for y in range(8):
                for x in range(8):
                    sx = 7 - x if a[j] & 0x20 else x
                    sy = 7 - y if a[j] & 0x40 else y
                    img.putpixel(((i % width) * 32 + (j % 4) * 8 + x, (i // width) * 32 + (j // 4) * 8 + y), pal[tile[sy][sx]])
    img.resize((img.size[0] * scale, img.size[1] * scale), Image.NEAREST).save(out)

def write_png():
    from PIL import Image
    base = Image.open(os.path.join(SRC, 'hotel.png')).convert('L')
    im = Image.new('L', (128, 112), 255)  # 224 tiles: $00-$7f bank 0, $80-$df bank 1
    im.paste(base, (0, 0))
    kitchen = Image.open(os.path.join(SRC, 'kitchen.png')).convert('L')
    for i in range(kitchen.size[0] // 8):
        t = 0x80 + K[KITCHEN_SRC[i]]
        im.paste(kitchen.crop((i * 8, 0, i * 8 + 8, 8)), ((t % 16) * 8, (t // 16) * 8))
    # Trash can on the kitchen floor: the marble trash can (hotel tiles $42 $43
    # $52 $53) with everything outside its outline, row by row, swapped for the
    # checkered floor. Both use the gray palette.
    def tile_at(idx):
        return [[im.getpixel(((idx % 16) * 8 + x, (idx // 16) * 8 + y)) for x in range(8)] for y in range(8)]
    can = [[0] * 16 for _ in range(16)]; floor = [[0] * 16 for _ in range(16)]
    floor_q = [K['floor_blank'], K['floor_dither'], K['floor_dither'], K['floor_blank']]
    for q, (ct, ft) in enumerate(zip([0x42, 0x43, 0x52, 0x53], floor_q)):
        cp, fp = tile_at(ct), tile_at(0x80 + ft)
        for y in range(8):
            for x in range(8):
                can[(q // 2) * 8 + y][(q % 2) * 8 + x] = cp[y][x]
                floor[(q // 2) * 8 + y][(q % 2) * 8 + x] = fp[y][x]
    for y in range(16):
        dark = [x for x in range(16) if can[y][x] <= 85]   # shades 2 and 3: the can itself
        for x in range(16):
            if not dark or x < dark[0] or x > dark[-1]:
                can[y][x] = floor[y][x]
    for q, name in enumerate(['trash_tl', 'trash_tr', 'trash_bl', 'trash_br']):
        t = 0x80 + K[name]
        for y in range(8):
            for x in range(8):
                im.putpixel(((t % 16) * 8 + x, (t // 16) * 8 + y), can[(q // 2) * 8 + y][(q % 2) * 8 + x])
    for t, rows in list(EXTRA_TILES.items()) + list(CARPET_TILES.items()):
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                im.putpixel(((t % 16) * 8 + x, (t // 16) * 8 + y), 255 - 85 * int(ch))
    im.save(os.path.join(ROOT, 'gfx/tilesets/hotel.png'))

def main():
    write_png()
    blocks = load_base()
    base = len(blocks)
    sizes = {}; datas = {}
    for name, text in MAPS.items():
        rows = parse(text)
        datas[name] = build_map(blocks, rows)
        sizes[name] = (len(rows[0]) // 2, len(rows) // 2)
    # Drop every block no hotel map uses (block 0 stays: the border/void block).
    total_before = len(blocks)
    used = {0} | {b for d in datas.values() for b in d}
    keep = [b for b in range(len(blocks)) if b in used]
    remap = {old: new for new, old in enumerate(keep)}
    blocks[:] = [blocks[b] for b in keep]
    for name, data in datas.items():
        open(os.path.join(ROOT, 'maps', name + '.ablk'), 'wb').write(bytes(remap[b] for b in data))
    with open(os.path.join(ROOT, 'data/tilesets/hotel_metatiles.bin'), 'wb') as f:
        f.write(bytes(x for t, a, c in blocks for x in t))
    with open(os.path.join(ROOT, 'data/tilesets/hotel_attributes.bin'), 'wb') as f:
        f.write(bytes(x for t, a, c in blocks for x in a))
    with open(os.path.join(ROOT, 'data/tilesets/hotel_collision.asm'), 'w', newline='\n') as f:
        for i, (t, a, c) in enumerate(blocks):
            f.write('\ttilecoll %s ; %02x\n' % (', '.join(c), i))
    print('blocks: %d kept, %d unused ones dropped' % (len(keep), total_before - len(keep)))
    for name, (w, h) in sizes.items():
        print('  %-24s %2d x %d blocks' % (name, w, h))
    if '--no-preview' not in sys.argv:
        os.makedirs(os.path.join(ROOT, 'previews/celadon_hotel'), exist_ok=True)
        for name, (w, h) in sizes.items():
            render(blocks, os.path.join(ROOT, 'gfx/tilesets/hotel.png'), os.path.join(ROOT, 'maps', name + '.ablk'),
                   w, os.path.join(ROOT, 'previews/celadon_hotel', name + '.png'))

if __name__ == '__main__':
    main()
