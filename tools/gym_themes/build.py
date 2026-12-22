#!/usr/bin/env python3
"""Repaint the Johto and Kanto gyms with type-themed Gen 2 art.

    python3 tools/gym_themes/build.py

Each gym gets its own tileset and palette set, painted from a snapshot of the
old maps in original_layouts.json. The build checks that each step keeps its
original collision, except for Vermilion's new puzzle doors. The art is made with
tiles lifted from existing Crystal tilesets (wood floors, cave rock, park
grass and trees, ice, statues, exit mats) plus a few small hand-drawn motifs.

Cinnabar (tools/volcano_gym) and Cerulean (tools/build_cerulean_gym.py) are
left alone.  Blackthorn 1F/2F share one tileset; its lava is mostly calm, and
a spaced-out few tiles bubble, using eight animated slots ($41-$48) that each
run on their own phase (TilesetBlackthornGymAnim), scattered with random flips.  Vermilion is the
original Game Corner art recoloured, with brown doors for the trash-can puzzle.

Writes gfx/tilesets/<gym>_gym.{png,pal}, gfx/tilesets/ecruteak_gym_flame.png (Morty's
candle flicker frames), data/tilesets/<gym>_gym_*,
maps/<Gym>.ablk, the block IDs used by the Blackthorn and Vermilion map scripts,
and previews in _artifacts/gym_themes/.
"""

import json
import random
import sys
from copy import deepcopy
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / 'tools/tileset_kit'))
from kit import (Canvas, TileStore, TILE_SLOTS, encode_room, write_tileset,  # noqa: E402
                 write_palette, load_png_tiles, WALL, FLOOR, rgb8)

OUT = ROOT / '_artifacts/gym_themes'
ORIG = json.loads((HERE / 'original_layouts.json').read_text())
TEXT = [(31, 31, 16), (31, 31, 16), (14, 9, 0), (0, 0, 0)]
STONE = [(30, 30, 29), (21, 21, 22), (12, 12, 14), (4, 4, 6)]   # statue bases
LAVA = [load_png_tiles(ROOT / f'gfx/tilesets/lava/{i}.png')[0] for i in range(1, 5)]


# -- source art ------------------------------------------------------------------

_SRC = {}


def _src(ts):
    if ts not in _SRC:
        _SRC[ts] = (load_png_tiles(ROOT / f'gfx/tilesets/{ts}.png'),
                    (ROOT / f'data/tilesets/{ts}_metatiles.bin').read_bytes(),
                    (ROOT / f'data/tilesets/{ts}_attributes.bin').read_bytes())
    return _SRC[ts]


def src_tile(ts, block, i):
    """8x8 colour indices and source palette of tile i (0-15) of a block."""
    tiles, meta, attr = _src(ts)
    t, a = meta[block * 16 + i], attr[block * 16 + i]
    pix = tiles[(t & 0x7f) | (0x80 if a & 8 else 0)]
    if a & 0x20:
        pix = tuple(tuple(r[::-1]) for r in pix)
    if a & 0x40:
        pix = tuple(reversed(pix))
    return [list(r) for r in pix], a & 7


def src_quad(ts, block, q):
    qx, qy = q % 2, q // 2
    return [src_tile(ts, block, (qy * 2 + ty) * 4 + qx * 2 + tx) for ty in range(2) for tx in range(2)]


def art(s):
    """ASCII art: . : + # are colours 0-3, _ is transparent."""
    rows = [r for r in s.strip('\n').split('\n')]
    return [[None if ch == '_' else '.:+#'.index(ch) for ch in r.strip()] for r in rows]


def remap(g, m):
    return [[None if v is None else m.get(v, v) for v in r] for r in g]


def hflip(g):
    return [r[::-1] for r in g]


def gen(fn, w=16, h=16):
    return [[fn(x, y) for x in range(w)] for y in range(h)]


# -- hand-drawn motifs --------------------------------------------------------------


BOULDER = art('''
________________
_____######_____
___##::..::##___
__#::.....:::#__
_#::::...:::::#_
_#:::::::::::+#_
#+::::::::::++:#
#+:::::::::+++:#
#++::::::::+++:#
#+++::::::+++++#
#+++++::++++++##
_#+++++++++++##_
_##++++++++####_
__###########___
________________
________________
''')


PERCH = art('''
________________
________________
_##############_
#..............#
#::::::::::::::#
_##############_
______#..#______
______#.:#______
______#.:#______
______#.:#______
______#.:#______
______#.:#______
____##+:++##____
___#::::::++#___
___##########___
________________
''')


SCROLL_TOP = art('''
________________
_______##_______
______#__#______
_____#____#_____
____#______#____
_##############_
#++++++++++++++#
_##############_
___#........##__
___#..####..##__
___#...##...##__
___#..#..#..##__
___#........##__
___#.######.##__
___#...#....##__
___#..#.#...##__
''')

SCROLL_BOTTOM = art('''
___#..#.#...##__
___#........##__
___#.##..##.##__
___#..#..#..##__
___#.######.##__
___#........##__
___#...##...##__
___#..#..#..##__
___#........##__
___#::::::::##__
_##############_
#++++++++++++++#
_##############_
___############_
________________
________________
''')


PEBBLES = art('''
________________
________________
____##__________
___#.:#_________
___#::#_____##__
____##_____#.:#_
___________#:+#_
____________##__
______##________
_____#.:#_______
_____#:+#_______
______##________
________________
________________
________________
________________
''')

COLUMN = art('''
.##############.
#..............#
#::::::::::::::#
#++++++++++++++#
.##############.
...#:.:::+++##..
...#:.:::+++##..
...#:.:::+++##..
...#:.:::+++##..
...#:.:::+++##..
...#:.:::+++##..
...#:.:::+++##..
.##############.
#:::::::::::+++#
#++++++++++++++#
################
''')


def _hole(x, y):
    d = ((x - 7.5) ** 2 + (y - 7.5) ** 2) ** 0.5
    if d > 7.4:
        return None
    if d > 6.4:
        return 3                                 # a full dark rim
    if d > 5.2:
        return 2
    if d > 3.0:
        return 3
    return 0                                     # lava glowing far below


HOLE = gen(_hole)


def _noren():
    def f(X, y):
        if y == 0:
            return 3
        if y == 1:
            return 2
        dx, dy = X - 15.5, y - 9.5
        d = (dx * dx + dy * dy) ** 0.5
        if d < 4.4:                                   # the house crest
            if d > 3.4:
                return 0
            if abs(dx) < 0.9 or abs(dy) < 0.9:
                return 0
            return 1
        if y >= 6 and X % 8 == 0 and 0 < X < 32:      # slits between panels
            return 3
        if y == 15:
            return 2
        px = X % 8
        if px == 7 or (px == 3 and y > 6):
            return 2                                  # folds
        return 1
    full = gen(f, 32, 16)
    return [r[:16] for r in full], [r[16:] for r in full]


NOREN_L, NOREN_R = _noren()


CALM_LAVA = [art(t) for t in ("""
++++++++
++:+++++
+++++++#
++++++++
+#+++:++
++++++++
++++#+++
:+++++++
""", """
++++++++
+++++#++
+:++++++
++++++++
+++++++:
++#+++++
++++++++
+++++:++
""", """
+++:++++
++++++++
++++++#+
+#++++++
++++++++
+++++:++
++++++++
++++++++
""")]


# Morty's candles: three flame shapes (rows 0-6, the wax rim is row 7) that the
# tile animation flickers between (AnimateCandleFlames, gfx/tilesets/ecruteak_gym_flame.png).
FLAMES = [art(t) for t in ('''
________________
_______##_______
______#..#______
______#..#______
_____#....#_____
_____#....#_____
______#..#______
_____######_____
''', '''
________________
______##________
_____#..#_______
______#..#______
_____#....#_____
_____#....#_____
______#..#______
_____######_____
''', '''
_______##_______
______#..#______
______#..#______
______#..#______
_____#....#_____
_____#....#_____
______#..#______
_____######_____
''')]

CANDLE_WAX = art('''
_____#.::+#_____
_____#.::+#_____
____##.::+#_____
____#:.::+#_____
_____#.::+#_____
_____#.:++#_____
_____#.:++#_____
_____#::++#_____
''')

CANDLESTICK = art('''
__############__
__#..........#__
___##########___
______#.:#______
______#.:#______
_____#.::+#_____
______#.:#______
______#.:#______
______#.:#______
______#.:#______
_____#.::+#_____
____#.::::+#____
___#.:::::++#___
___##########___
____++++++++____
________________
''')

CRYSTALS = art('''
________________
_______+________
______+.+_______
______+.#+______
__+___+.#+______
_+.+__+.#+__+___
_+.#+_+.#+_+.+__
_+.#+_+.#+_+.#+_
_+.#++..#+_+.#+_
__+.#+.##++.##+_
__+.#+.#+.##+___
___+.#.#.##+____
___+++++++++____
____::::::::____
________________
________________
''')

CRACK = art('''
________________
________________
__+_____________
___+____________
___++___________
_____+__________
_____+++________
________+_______
________+++_____
___________+____
___________+____
____________+___
________________
________________
________________
________________
''')


def _boulder_sprite():
    from PIL import Image
    im = Image.open(ROOT / 'gfx/sprites/boulder.png').convert('L')
    return [[None if (v := 3 - im.getpixel((x, y)) // 85) == 0 else v for x in range(16)] for y in range(16)]


BOULDER_SPRITE = _boulder_sprite()


FOSSIL_AMMONITE = art('''
___##########___
__#..........#__
_#....####....#_
#....#:+:+#....#
#...#+####:#...#
#..#:#.++#+:#..#
#..#+#+##+#:#..#
#..#:#+#.#+:#..#
#..#+:####:+#..#
#...#:+:+:+#...#
#....######....#
_#............#_
__############__
________________
________________
________________
''')

FOSSIL_TRILOBITE = art('''
___##########___
__#....##....#__
_#...#++++#...#_
#...#+#++#+#...#
#...#++++++#...#
#..#:#:##:#:#..#
#..##:#++#:##..#
#..#:#:##:#:#..#
#..##:#++#:##..#
#...#:#++#:#...#
#....#++++#....#
_#....####....#_
__############__
________________
________________
________________
''')

# Little grass tufts and clover for Bugsy's lawn (short grass, not wild-encounter grass).
TUFT = art('''
+___+
:+_+:
_+++_
''')

CLOVER = art('''
_::_
:++:
_::_
''')

# Bugsy's glass bug cases: the frame, and six different bugs to put in them
# ('.' glass, ':' twig, '+' green, '#' dark).
BUG_CASE = art('''
################
#::::::::::::::#
#:############:#
#:#.........:#:#
#:#.........:#:#
#:#.........:#:#
#:#.........:#:#
#:#.........:#:#
#:#.........:#:#
#:#.........:#:#
#:#.........:#:#
#:#+++++++++:#:#
#:############:#
#::::::::::::::#
#++++++++++++++#
################
''')

BUGS = [art(t) for t in ('''
.........
.........
.....##..
....#++#.
.##+++++#
#++#+#+#.
.##.#.#..
:::::::::
''', '''
:::::::::
....#....
...#:#...
..#:+:#..
..#+:+#..
..#:+:#..
...#:#...
....#....
''', '''
.........
...#.#...
...###...
..#:#:#..
.#::#::#.
.#::#::#.
..#:#:#..
.#.###.#.
''', '''
#...:...#
.#..:..#.
..#.:.#..
:::###:::
..#.#.#..
.#.###.#.
#...:...#
....:....
''', '''
.........
.##...##.
#++#.#++#
#+++#+++#
.#++#++#.
.#+#.#+#.
..#...#..
.........
''', '''
.........
....##...
...####..
..#+#++#.
..#++#+#.
..#+#++#.
...####..
.........
''')]


# -- procedural textures -------------------------------------------------------------

def plate(x, y, rivets=True, diamonds=True):
    """Riveted steel plate."""
    if x == 15 or y == 15:
        return 3
    if x == 0 or y == 0:
        return 0
    if x == 14 or y == 14:
        return 2
    if rivets and (x, y) in ((2, 2), (12, 2), (2, 12), (12, 12)):
        return 3
    if rivets and (x, y) in ((3, 3), (13, 3), (3, 13), (13, 13)):
        return 2
    if diamonds and 4 <= x <= 11 and 4 <= y <= 11:
        if (x + y) % 4 == 0 and (x - y) % 4 == 0:
            return 2
        if (x + y) % 4 == 2 and (x - y) % 4 == 2:
            return 0
    return 1


def slate(sx, sy):
    r = random.Random(sx * 131 + sy * 71)
    specks = {(r.randrange(2, 7), r.randrange(2, 7)) for _ in range(2)}

    def f(x, y):
        lx, ly = x % 8, y % 8
        if lx == 7 or ly == 7:
            return 3
        if lx == 0 or ly == 0:
            return 0
        if lx == 6 or ly == 6:
            return 2
        return 2 if (lx, ly) in specks and (x // 8 + y // 8) % 2 else 1
    return gen(f)


def tatami(sx, sy):
    left = (sx + sy % 2) % 2 == 0

    def f(x, y):
        if y == 15:
            return 3
        if y in (0, 14):
            return 2
        if left and x == 0:
            return 3
        if x % 3 == 0:
            return 1
        return 1 if (y % 4 == 2 and x % 3 == 1) else 0
    return gen(f)


def marble(sx, sy):
    r = random.Random(sx * 17 + sy * 101)
    vein = r.randrange(4)

    def f(x, y):
        if x == 15 or y == 15:
            return 2
        if x == 0 or y == 0:
            return 0
        if vein == 0 and abs((x - y) - 2) < 1 and 3 < x < 13:
            return 1
        if vein == 1 and abs((x + y) - 16) < 1 and 3 < x < 13:
            return 1
        if (x * 7 + y * 3 + sx + sy) % 23 == 0:
            return 1
        return 0
    return gen(f)


def psychic_floor(x, y):
    d = abs(x - 7.5) + abs(y - 7.5)
    if d < 1.5:
        return 2
    if 6.5 <= d < 7.5:
        return 2
    if d < 6.5:
        return 0
    return 1


# -- the painter --------------------------------------------------------------------

class Room:
    def __init__(self, name, pals):
        o = ORIG[name]
        self.name = name
        self.rows, self.coll0 = o['rows'], o['collision']
        self.w, self.h = o['w'], o['h']
        self.ws, self.hs = self.w * 2, self.h * 2
        self.P = pals
        self.cv = Canvas(self.ws, self.hs)
        self.coll = [row[:] for row in self.coll0]
        self.collision_changes = {}

    def at(self, sx, sy, default=None):
        if 0 <= sx < self.ws and 0 <= sy < self.hs:
            return self.rows[sy][sx]
        return default

    def pal(self, p):
        return self.P[p] if isinstance(p, int) else p

    def grid(self, px, py, g, p):
        pal = self.pal(p)
        for y, row in enumerate(g):
            for x, v in enumerate(row):
                if v is not None:
                    self.cv.set(px + x, py + y, pal[v])

    def step(self, sx, sy, g, p):
        self.grid(sx * 16, sy * 16, g, p)

    def fill(self, sx, sy, p, v=1):
        self.step(sx, sy, gen(lambda x, y: v), p)

    def quad(self, sx, sy, ts, block, q, p):
        """Copy a source quadrant; p is a palette or {source palette: palette}."""
        for i, (pix, sp) in enumerate(src_quad(ts, block, q)):
            pal = p.get(sp, p.get('*')) if isinstance(p, dict) else p
            if pal is None:
                raise ValueError(f'{self.name}: no palette for {ts} {block:02x} palette {sp}')
            self.grid(sx * 16 + (i % 2) * 8, sy * 16 + (i // 2) * 8, pix, pal)

    def tiled(self, sx, sy, ts, block, p):
        self.quad(sx, sy, ts, block, (sx % 2) + (sy % 2) * 2, p)

    # common furniture
    def statue_top(self, sx, sy, p):
        self.quad(sx, sy, 'elite_four_room', 0x1e, 1, self.pal(p))

    def statue_base(self, sx, sy, p=STONE):
        self.quad(sx, sy, 'elite_four_room', 0x1e, 3, self.pal(p))

    def exit_mat(self, sx, sy, p):
        self.quad(sx, sy, 'elite_four_room', 0x1c, 2, self.pal(p))

    def lava_tile(self, tx, ty, is_lava, p):
        """Bubbling lava (animated slots) in the open, a crusted rim at the shore."""
        land = {n: not is_lava(tx + dx, ty + dy) for n, (dx, dy) in {
            'n': (0, -1), 's': (0, 1), 'w': (-1, 0), 'e': (1, 0),
            'nw': (-1, -1), 'ne': (1, -1), 'sw': (-1, 1), 'se': (1, 1)}.items()}
        if not any(land.values()):
            self.grid(tx * 8, ty * 8, [list(r) for r in LAVA[(tx + ty) % 2]], p)
            return
        base = [[2] * 8 for _ in range(8)]
        r = random.Random(tx * 31 + ty * 17)
        for _ in range(3):
            base[r.randrange(2, 6)][r.randrange(2, 6)] = 1
        for i in range(8):
            if land['n']:
                base[0][i], base[1][i], base[2][i] = 3, 3 if (i + tx) % 3 else 2, 1 if i % 2 else 2
            if land['s']:
                base[7][i], base[6][i], base[5][i] = 3, 3 if (i + tx) % 3 else 2, 1 if i % 2 else 2
            if land['w']:
                base[i][0], base[i][1], base[i][2] = 3, 3 if (i + ty) % 3 else 2, 1 if i % 2 else 2
            if land['e']:
                base[i][7], base[i][6], base[i][5] = 3, 3 if (i + ty) % 3 else 2, 1 if i % 2 else 2
        for n, (cx, cy) in {'nw': (0, 0), 'ne': (6, 0), 'sw': (0, 6), 'se': (6, 6)}.items():
            if land[n]:
                for dx in range(2):
                    for dy in range(2):
                        base[cy + dy][cx + dx] = 3
        self.grid(tx * 8, ty * 8, base, p)

    def paint(self, painters):
        for sy in range(self.hs):
            for sx in range(self.ws):
                painters[self.rows[sy][sx]](self, sx, sy)
        return self


# -- the gyms -------------------------------------------------------------------------

def violet():
    """Falkner: wooden walkways on scaffolding high up in the tower."""
    P = [
        [(29, 26, 19), (24, 19, 11), (17, 12, 6), (7, 4, 2)],     # 0 planks
        [(22, 17, 11), (15, 10, 6), (9, 6, 3), (3, 2, 1)],        # 1 scaffolding below
        [(29, 31, 31), (19, 25, 30), (11, 15, 24), (3, 4, 10)],   # 2 wall
        [(31, 31, 31), (24, 19, 11), (14, 9, 4), (6, 3, 1)],      # 3 exit
        STONE,
        [(29, 26, 19), (24, 19, 11), (17, 12, 6), (7, 4, 2)],
        [(31, 31, 31), (17, 25, 31), (6, 13, 27), (2, 3, 9)],     # 6 sky orb
        TEXT]
    low = {'f'}

    def floor(r, sx, sy):
        r.tiled(sx, sy, 'tower', 0x09, 0)
        if r.at(sx - 1, sy) in low:                 # walkway edge over the drop
            r.grid(sx * 16, sy * 16, gen(lambda x, y: 3 if x == 0 else 2, 2, 16), 0)
        if r.at(sx + 1, sy) in low:
            r.grid(sx * 16 + 14, sy * 16, gen(lambda x, y: 2 if x == 0 else 3, 2, 16), 0)

    def under_wall(r, sx, sy):
        floor(r, sx, sy)
        r.grid(sx * 16, sy * 16, gen(lambda x, y: 3 if y == 0 else 2, 16, 2), 0)

    def wall(r, sx, sy):
        def f(x, y):
            if y in (0, 15):
                return 3
            if y in (12, 14):
                return 2
            if 3 <= x <= 12 and 2 <= y <= 9:
                if x in (3, 12) or y in (2, 9):
                    return 3
                if x == 7 or y == 5:
                    return 2
                return 0 if (x + y) % 5 else 1
            return 1 if y != 1 else 0
        r.step(sx, sy, gen(f), 2)

    def scaffold(r, sx, sy):
        """The floor below, seen through the gap: beams and cross-bracing."""
        gx = sx * 16

        def f(x, y):
            X, Y = gx + x, sy * 16 + y
            if X % 32 in (0, 1) or X % 32 in (30, 31):    # posts
                return 0 if X % 32 in (1, 30) else 3
            if Y % 32 in (14, 15, 16):                      # cross beam
                return 3 if Y % 32 == 16 else (0 if Y % 32 == 14 else 1)
            d = (X + Y) % 32
            e = (X - Y) % 32
            if d in (0, 1) or e in (0, 1):                  # bracing
                return 1 if d == 0 or e == 0 else 2
            return 3 if (X * 7 + Y * 3) % 13 == 0 else 2
        r.step(sx, sy, gen(f), 1)
        if r.at(sx, sy - 1) not in low | {None}:          # shadow under the walkway
            r.grid(sx * 16, sy * 16, gen(lambda x, y: 3, 16, 3), 1)

    def railing(r, sx, sy):
        floor(r, sx, sy)
        g = art('''
________________
_##__________##_
#..#________#..#
################
................
::::::::::::::::
################
#::#________#::#
#::#________#::#
################
................
::::::::::::::::
################
#::#________#::#
####________####
________________
''')
        r.step(sx, sy, g, 0)

    def perch(r, sx, sy):
        floor(r, sx, sy)
        r.step(sx, sy, PERCH, 0)

    room = Room('VioletGym', P).paint({
        'a': wall, 'b': under_wall, 'c': floor, 'd': perch, 'e': railing, 'f': scaffold,
        'g': lambda r, x, y: r.statue_top(x, y, 6), 'h': lambda r, x, y: r.statue_base(x, y, 4),
        'i': lambda r, x, y: r.exit_mat(x, y, 3)})
    return 'violet_gym', P, [room]


def azalea():
    """Bugsy: a forest clearing indoors: grass and wild flowers, a flagstone trail, a wall of
    trees and his glass cases of captured bugs, around the old tree."""
    MOSS = (22, 31, 10)          # the grass colour behind the trees and bushes
    P = [
        [MOSS, (12, 25, 1), (5, 14, 0), (7, 7, 7)],               # 0 grass (the overworld grass)
        [(29, 29, 25), (23, 22, 18), (15, 14, 11), (5, 5, 4)],    # 1 flagstone trail
        [MOSS, (31, 19, 24), (30, 10, 6), (7, 7, 7)],             # 2 red and pink flowers
        [MOSS, (24, 18, 7), (18, 12, 4), (6, 3, 1)],              # 3 trunks
        [(26, 31, 29), (23, 16, 8), (10, 20, 6), (6, 3, 1)],      # 4 bug cases: glass, frame, leaf bug
        STONE,
        [MOSS, (18, 26, 31), (6, 15, 31), (7, 7, 7)],             # 6 blue flowers
        TEXT]

    def moss(r, sx, sy):
        # assorted grass, with wild flowers scattered through it
        h = ((sx * 73856093) ^ (sy * 19349663)) % 20
        if h < 3:
            r.tiled(sx, sy, 'johto', 0xa4, {2: P[0], 1: P[2]})      # red flowers
        elif h < 5:
            r.tiled(sx, sy, 'johto', 0x04, {2: P[0], 6: P[6]})      # blue flowers
        elif h < 6:
            r.tiled(sx, sy, 'park', 0x05, {2: P[0], 1: P[2]})       # pink flowers
        else:
            r.tiled(sx, sy, 'johto', 0x02, 0)                       # short grass, with
            rnd = random.Random(sx * 31 + sy * 57)
            for _ in range(rnd.choice((1, 2, 2, 3))):               # tufts and clover
                kind = TUFT if rnd.random() < 0.7 else CLOVER
                r.grid(sx * 16 + rnd.randrange(0, 11), sy * 16 + rnd.randrange(0, 12), kind, 0)

    def trail(r, sx, sy):
        r.step(sx, sy, slate(sx, sy), 1)

    def treeline(r, sx, sy):
        # row 0: the canopy, row 1: the trunks
        q = (sx % 2) + (0 if sy == 0 else 2)
        r.quad(sx, sy, 'park', 0x00, q, {2: P[0], 5: P[3]})

    def bush(r, sx, sy):
        r.tiled(sx, sy, 'train_station', 0x1a, 0)

    def bug_case(r, sx, sy):
        r.step(sx, sy, BUG_CASE, 4)
        r.grid(sx * 16 + 3, sy * 16 + 3, BUGS[(sx * 3 + sy * 5) % len(BUGS)], 4)

    def tree(q):
        return lambda r, sx, sy: r.quad(sx, sy, 'elite_four_room', 0x21, q, {2: P[0], 5: P[3]})

    def deco(kind):
        def paint(r, sx, sy):
            if sy <= 1:
                return treeline(r, sx, sy)
            (bug_case if kind == 'a' else bush)(r, sx, sy)
        return paint

    room = Room('AzaleaGym', P).paint({
        'a': deco('a'), 'b': deco('b'), 'c': moss, 'd': moss, 'e': moss, 'f': moss,
        'g': lambda r, x, y: (moss if x in (0, r.ws - 1) else trail)(r, x, y),
        'h': tree(0), 'i': tree(1), 'j': tree(2), 'k': tree(3),
        'l': lambda r, x, y: r.statue_top(x, y, 0), 'm': lambda r, x, y: r.statue_base(x, y, 5),
        'n': lambda r, x, y: r.exit_mat(x, y, 1)})
    return 'azalea_gym', P, [room]


def goldenrod():
    """Whitney: a soft pink hall; flower planters trace the Clefairy."""
    FLOOR_PINK = (31, 26, 28)
    P = [
        [FLOOR_PINK, (30, 21, 25), (26, 14, 20), (12, 5, 9)],    # 0 floor
        [FLOOR_PINK, (18, 28, 12), (8, 18, 6), (6, 3, 4)],       # 1 leaves
        [FLOOR_PINK, (31, 22, 27), (29, 8, 18), (8, 2, 6)],      # 2 pink blooms, exit
        [FLOOR_PINK, (28, 20, 15), (20, 11, 8), (7, 3, 3)],      # 3 planter boxes
        STONE,
        [(31, 31, 31), (31, 21, 27), (26, 9, 19), (8, 2, 6)],    # 5 pink orb
        [FLOOR_PINK, (31, 31, 31), (24, 15, 30), (8, 2, 6)],     # 6 lilac blooms
        TEXT]

    def floor(r, sx, sy):
        def f(x, y):
            if x == 15 or y == 15:
                return 1
            if (x, y) in ((7, 7), (8, 8), (7, 8), (8, 7)):
                return 1
            return 0
        r.step(sx, sy, gen(f), 0)

    def planter(blooms, flip):
        def paint(r, sx, sy):
            for i, (pix, sp) in enumerate(src_quad('house', 0x30, 0)):
                if flip:
                    pix = [row[::-1] for row in pix]
                    i ^= 1
                pal = {4: P[blooms], 2: P[1], 5: P[3]}[sp]
                r.grid(sx * 16 + (i % 2) * 8, sy * 16 + (i // 2) * 8, pix, pal)
        return paint

    room = Room('GoldenrodGym', P).paint({
        'a': planter(2, False), 'b': planter(6, True), 'c': floor,
        'd': lambda r, x, y: r.statue_top(x, y, 5), 'e': lambda r, x, y: r.statue_base(x, y, 4),
        'f': lambda r, x, y: r.exit_mat(x, y, 2)})
    return 'goldenrod_gym', P, [room]


def ecruteak():
    """Morty: a dark shrine hall lit by candles; the void hides the path."""
    P = [
        [(20, 16, 22), (14, 10, 17), (9, 6, 12), (3, 2, 5)],      # 0 floorboards
        [(9, 6, 14), (5, 3, 9), (3, 1, 6), (1, 0, 2)],            # 1 the void
        [(22, 16, 18), (15, 9, 12), (9, 5, 8), (3, 1, 4)],        # 2 pillars
        [(31, 26, 10), (15, 9, 12), (9, 5, 8), (3, 1, 4)],        # 3 candle flame on the dark wood
        STONE,
        [(29, 24, 31), (20, 12, 28), (11, 4, 18), (3, 1, 6)],     # 5 ghost orb
        [(31, 26, 31), (24, 14, 27), (15, 6, 18), (3, 1, 4)],     # 6 exit mat
        TEXT]
    void = {'g', 'h'}

    def candle_pixels(flame):
        # the wall behind, minus its brightest highlight (that slot holds the flame)
        g = [[None] * 16 for _ in range(16)]
        for i, (pix, sp) in enumerate(src_quad('tower', 0x04, 1)):
            for y, row in enumerate(remap(pix, {0: 1})):
                for x, v in enumerate(row):
                    g[(i // 2) * 8 + y][(i % 2) * 8 + x] = v
        for y, row in enumerate(FLAMES[flame] + CANDLE_WAX):
            for x, v in enumerate(row):
                if v is not None:
                    g[y][x] = v
        return g

    # The flame tiles (top half of each candle) animate between three shapes.
    frames = [[row[:] for row in candle_pixels(k)[:8]] for k in range(3)]
    ECRUTEAK_FLAMES[:] = [[[r[:8] for r in f], [r[8:] for r in f]] for f in frames]

    def floor(r, sx, sy):
        r.tiled(sx, sy, 'tower', 0x09, 0)

    def darkness(r, sx, sy):
        # Identical for pits and the hidden path.
        def f(x, y):
            gx, gy = sx * 16 + x, sy * 16 + y
            h = ((gx * 73856093) ^ (gy * 19349663)) & 0x3ff
            if h < 9:
                return 1
            if h < 11:
                return 0
            return 3
        r.step(sx, sy, gen(f), 1)

    def posts(q):
        return lambda r, sx, sy: r.quad(sx, sy, 'tower', 0x04, q, 2)

    def candle(r, sx, sy):
        r.step(sx, sy, candle_pixels(0), 3)

    def candlestick(r, sx, sy):
        r.tiled(sx, sy, 'tower', 0x09, 0)
        r.step(sx, sy, CANDLESTICK, 0)

    room = Room('EcruteakGym', P).paint({
        'a': posts(0), 'b': posts(1), 'd': posts(2), 'e': floor,
        'c': candle, 'f': candlestick,
        'g': darkness, 'h': darkness,
        'i': lambda r, x, y: r.statue_top(x, y, 5), 'j': lambda r, x, y: r.statue_base(x, y, 4),
        'k': lambda r, x, y: r.exit_mat(x, y, 6), 'l': lambda r, x, y: r.exit_mat(x, y, 6)})
    return 'ecruteak_gym', P, [room]


def mahogany():
    """Pryce: a frozen rink between ice boulders; snow patches are the stops."""
    P = [
        [(29, 31, 31), (21, 28, 31), (12, 21, 30), (4, 9, 18)],   # 0 ice
        [(31, 31, 31), (26, 29, 31), (18, 23, 29), (7, 10, 17)],  # 1 snow, ice rocks
        [(30, 31, 31), (18, 26, 31), (8, 15, 26), (2, 4, 11)],    # 2 (spare)
        [(27, 30, 31), (16, 22, 29), (8, 12, 21), (2, 3, 9)],     # 3 wall
        STONE,
        [(31, 31, 31), (20, 28, 31), (8, 18, 29), (2, 4, 12)],    # 5 ice orb
        [(31, 31, 31), (20, 26, 31), (9, 15, 26), (2, 4, 11)],    # 6 exit
        TEXT]

    def wall(r, sx, sy):
        # a whole band of ice boulders across the two wall rows
        r.quad(sx, sy, 'ice_path', 0x0b, (sx % 2) + (sy % 2) * 2, 3)

    def ice_rock(r, sx, sy):
        # one complete ice boulder per step, sitting in a drift of snow
        r.quad(sx, sy, 'ice_path', 0x20, 0, 1)

    room = Room('MahoganyGym', P).paint({
        'a': wall, 'b': wall,
        'c': lambda r, x, y: r.tiled(x, y, 'ice_path', 0x09, 1),
        'd': lambda r, x, y: r.tiled(x, y, 'elite_four_room', 0x39, 0),
        'e': ice_rock,
        'f': lambda r, x, y: r.tiled(x, y, 'ice_path', 0x02, 1),
        'g': lambda r, x, y: r.statue_top(x, y, 5), 'h': lambda r, x, y: r.statue_base(x, y, 4),
        'i': lambda r, x, y: r.exit_mat(x, y, 6)})
    return 'mahogany_gym', P, [room]


def olivine():
    """Jasmine: riveted steel, girder walls and a polished runway to her dais."""
    P = [
        [(26, 28, 30), (19, 21, 24), (12, 14, 17), (4, 5, 7)],    # 0 deck plate
        [(30, 31, 31), (22, 26, 30), (12, 16, 23), (3, 5, 10)],   # 1 runway / dais
        [(22, 23, 26), (14, 15, 19), (8, 9, 12), (2, 2, 4)],      # 2 girders
        [(31, 30, 16), (27, 22, 6), (11, 10, 8), (2, 2, 3)],      # 3 brass / hazard
        STONE,
        [(31, 31, 31), (22, 25, 29), (11, 13, 18), (3, 3, 6)],    # 5 steel orb
        [(28, 30, 31), (18, 22, 27), (9, 12, 18), (2, 3, 6)],     # 6 exit
        TEXT]

    def deck(r, sx, sy):
        r.step(sx, sy, gen(plate), 0)

    def runway(r, sx, sy):
        left = r.at(sx - 1, sy) != 'm'

        def f(x, y):
            if (x == 0 and left) or (x == 15 and not left):
                return 3
            if (x == 1 and left) or (x == 14 and not left):
                return 2
            if y % 8 == 7:
                return 2
            return 0 if y % 8 == 0 else 1
        r.step(sx, sy, gen(f), 1)

    def girder(r, sx, sy):
        def f(x, y):
            if x in (0, 15) or y in (0, 15):
                return 3
            if x in (1, 14) or y in (1, 14):
                return 0 if (x in (1,) or y in (1,)) else 2
            if abs(x - y) <= 1 or abs(x + y - 15) <= 1:
                return 1 if (x + y) % 2 else 0
            return 2 if (x + y) % 4 else 3
        r.step(sx, sy, gen(f), 2)

    def column(r, sx, sy):
        def f(x, y):
            if x in (0, 15):
                return 3
            if x in (3, 12):
                return 3
            if 4 <= x <= 11:
                return 0 if x == 5 else (2 if x == 10 else 1)
            return 2 if y % 8 == 0 else 1
        r.step(sx, sy, gen(f), 2)

    def dais(r, sx, sy):
        r.step(sx, sy, gen(lambda x, y: plate(x, y, rivets=False)), 1)

    def dais_edge(r, sx, sy):
        dais(r, sx, sy)
        c = r.at(sx, sy)
        g = gen(lambda x, y: None)
        if c in 'cde':
            for x in range(16):
                g[0][x], g[1][x], g[2][x] = 3, 0, 3
        if c in 'cf':
            for y in range(16):
                g[y][0], g[y][1], g[y][2] = 3, 0, 3
        if c in 'eh':
            for y in range(16):
                g[y][15], g[y][14], g[y][13] = 3, 2, 3
        r.step(sx, sy, g, 1)

    def dais_front(r, sx, sy):
        def f(x, y):
            if y == 0:
                return 0
            if y == 15:
                return 3
            if (x, y % 8) in ((3, 4), (12, 4)):
                return 3
            if y % 8 == 0:
                return 3
            return 2 if y > 8 else 1
        r.step(sx, sy, gen(f), 0)

    def stairs(r, sx, sy):
        def f(x, y):
            if x in (0, 15):
                return 3
            return (0, 1, 2, 3)[y % 4] if y % 4 != 3 else 3
        r.step(sx, sy, gen(f), 1)

    def hazard_post(r, sx, sy):
        r.step(sx, sy, gen(lambda x, y: 3 if x in (0, 15) or y == 15 else
                           (1 if ((x + y) // 4) % 2 else 3)), 3)

    room = Room('OlivineGym', P).paint({
        'a': column, 'b': girder, 'c': dais_edge, 'd': dais_edge, 'e': dais_edge,
        'f': dais_edge, 'g': dais, 'h': dais_edge, 'i': dais_front, 'j': dais_front,
        'k': stairs, 'l': dais_front, 'm': runway, 'n': deck,
        'o': lambda r, x, y: r.statue_top(x, y, 5), 'p': lambda r, x, y: r.statue_base(x, y, 4),
        'q': hazard_post, 'r': lambda r, x, y: r.exit_mat(x, y, 6)})
    return 'olivine_gym', P, [room]


def cianwood():
    """Chuck: a tatami dojo with training fences, hanging scrolls and rocks to smash."""
    P = [
        [(29, 30, 19), (24, 18, 7), (20, 15, 3), (7, 7, 7)],      # 0 tatami, boulders
        [(30, 28, 20), (22, 14, 7), (14, 8, 3), (5, 3, 1)],       # 1 wood and scrolls
        STONE,
        [(31, 29, 24), (31, 17, 9), (22, 7, 3), (6, 2, 1)],       # 3 fist orb
        [(31, 28, 22), (29, 15, 9), (19, 6, 4), (6, 2, 1)],       # 4 exit
        None, None, TEXT]
    P[5] = P[6] = P[1]

    def posts(q):
        return lambda r, sx, sy: r.quad(sx, sy, 'tower', 0x04, q, 1)

    def tatami_step(r, sx, sy):
        r.step(sx, sy, tatami(sx, sy), 0)

    def rock(r, sx, sy):
        # the same boulder as the Strength boulder sprites beside them
        tatami_step(r, sx, sy)
        r.step(sx, sy, BOULDER_SPRITE, 0)

    def scroll_top(r, sx, sy):
        r.quad(sx, sy, 'tower', 0x04, 1, 1)
        r.step(sx, sy, SCROLL_TOP, 1)

    def scroll_bottom(r, sx, sy):
        r.quad(sx, sy, 'tower', 0x04, 1, 1)
        r.step(sx, sy, SCROLL_BOTTOM, 1)

    room = Room('CianwoodGym', P).paint({
        'a': posts(0), 'b': posts(1), 'd': posts(2),
        'c': scroll_top, 'f': scroll_bottom, 'e': tatami_step, 'g': rock,
        'h': lambda r, x, y: r.statue_top(x, y, 3), 'i': lambda r, x, y: r.statue_base(x, y, 2),
        'j': lambda r, x, y: r.exit_mat(x, y, 4), 'k': lambda r, x, y: r.exit_mat(x, y, 4)})
    return 'cianwood_gym', P, [room]


BLACKTHORN_PALS = [
    [(22, 20, 25), (15, 13, 19), (10, 8, 14), (3, 2, 6)],      # 0 slate
    [(31, 29, 12), (31, 18, 3), (27, 8, 2), (9, 2, 1)],         # 1 lava (animated)
    [(20, 15, 14), (13, 9, 9), (8, 5, 6), (2, 1, 2)],           # 2 rock wall
    [(31, 18, 3), (15, 13, 19), (10, 8, 14), (3, 2, 6)],        # 3 holes / boulder in lava
    [(15, 13, 19), (14, 18, 31), (6, 7, 22), (2, 2, 8)],        # 4 dragon statues
    STONE,
    [(29, 30, 31), (14, 18, 31), (6, 7, 22), (2, 2, 8)],        # 6 dragon orb
    TEXT]

# Clair's lava: eight animated tile slots, each bubbling on its own phase
# (TilesetBlackthornGymAnim / AnimateDragonLava).  The tiles stored in those
# slots only differ by a marker pixel, so the encoder can tell them apart; the
# animation overwrites them with the real frames as soon as the map is shown.
LAVA_PHASE_SLOTS = list(range(0x41, 0x49))
ECRUTEAK_FLAMES = []        # filled by ecruteak(): [frame][left, right] 8x8 tiles
FLAME_SLOTS = (0x5e, 0x5f)


def lava_markers():
    """Eight lava tiles that stay distinct under every flip."""
    seen, out = set(), []
    for k in range(len(LAVA_PHASE_SLOTS)):
        base = [list(r) for r in LAVA[k % 4]]
        for (mx, my) in [(None, None), (1, 2), (2, 5), (5, 1), (6, 6), (3, 3), (4, 6), (2, 1)]:
            t = [r[:] for r in base]
            if mx is not None:
                t[my][mx] = 3 if t[my][mx] != 3 else 0
            tt = tuple(tuple(r) for r in t)
            vs = {tt, tuple(r[::-1] for r in tt), tuple(reversed(tt)), tuple(reversed([r[::-1] for r in tt]))}
            if not vs & seen:
                seen |= vs
                out.append(t)
                break
        else:
            raise SystemExit('could not make distinct lava markers')
    return out


LAVA_MARKERS = lava_markers()


def blackthorn():
    """Clair: slate walkways over bubbling lava inside a rock cavern."""
    P = BLACKTHORN_PALS
    lava1 = set('bdefijklm')

    def is_lava(r, sx, sy):
        c = r.at(sx, sy, 'X')
        return c in lava1 and sy > 1 and r.name == 'BlackthornGym1F'

    def slate_floor(r, sx, sy):
        r.step(sx, sy, slate(sx, sy), 0)
        # The walkway is raised: a dark lip where it meets the lava.
        for (dx, dy) in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            if is_lava(r, sx + dx, sy + dy):
                if dy == 1:
                    g = gen(lambda x, y: 2 if y == 0 else 3, 16, 3)
                    r.grid(sx * 16, sy * 16 + 13, g, 0)
                elif dy == -1:
                    r.grid(sx * 16, sy * 16, gen(lambda x, y: 3, 16, 1), 0)
                elif dx == 1:
                    r.grid(sx * 16 + 14, sy * 16, gen(lambda x, y: 2 if x == 0 else 3, 2, 16), 0)
                else:
                    r.grid(sx * 16, sy * 16, gen(lambda x, y: 3 if x == 0 else 2, 2, 16), 0)

    def rock_wall(r, sx, sy):
        r.tiled(sx, sy, 'cave', 0x2e, 2)
        if sy == 1:                                 # foot of the cavern wall
            r.grid(sx * 16, sy * 16 + 13, gen(lambda x, y: 2 if y == 0 else 3, 16, 3), 2)

    def stairs(r, sx, sy):
        # the gym's original stair tiles: going down from Clair's floor, up from the other
        block = 0x28 if r.name == 'BlackthornGym1F' else 0x29
        for i, (pix, sp) in enumerate(src_quad('elite_four_room', block, 3)):
            if sp == 0:                      # stone steps, a shade lighter so they stand out
                pix, pal = remap(pix, {1: 0, 2: 1}), STONE
            else:
                pal = P[0]
            r.grid(sx * 16 + (i % 2) * 8, sy * 16 + (i // 2) * 8, pix, pal)

    def pillar(r, sx, sy):
        r.tiled(sx, sy, 'cave', 0x1d, 2)

    def dragon_statue(r, sx, sy):
        # Clair's dragon statues, as in the original gym
        r.quad(sx, sy, 'elite_four_room', 0x30, 0, 4)

    # Mostly calm lava; a spaced-out few tiles bubble, each on its own phase.
    probe = Room('BlackthornGym1F', P)
    lava_tiles = sorted((sx * 2 + tx, sy * 2 + ty) for sy in range(probe.hs) for sx in range(probe.ws)
                        if is_lava(probe, sx, sy) for ty in range(2) for tx in range(2))

    def tile_hash(gx, gy):
        return ((gx * 73856093) ^ (gy * 19349663) ^ (gx * gy * 83492791)) & 0xffff

    bubbling = []
    for gx, gy in sorted(lava_tiles, key=lambda t: tile_hash(*t)):
        if tile_hash(gx, gy) % 5 >= 2:
            continue
        if any(abs(gx - bx) <= 1 and abs(gy - by) <= 1 for bx, by in bubbling):
            continue
        bubbling.append((gx, gy))
    phase = {t: i % 8 for i, t in enumerate(bubbling)}

    def lava(r, sx, sy):
        for ty in range(2):
            for tx in range(2):
                gx, gy = sx * 2 + tx, sy * 2 + ty
                h = tile_hash(gx, gy)
                if (gx, gy) in phase:
                    t = [row[:] for row in LAVA_MARKERS[phase[(gx, gy)]]]
                else:
                    t = [row[:] for row in CALM_LAVA[h % 3]]
                flip = (h >> 3) % 4
                if flip & 1:
                    t = [row[::-1] for row in t]
                if flip & 2:
                    t = t[::-1]
                r.grid(gx * 8, gy * 8, t, 1)

    def boulder_in_lava(r, sx, sy):
        r.fill(sx, sy, 3, 0)
        r.step(sx, sy, remap(BOULDER, {0: 1, 1: 1}), 3)

    one = Room('BlackthornGym1F', P)

    def lava_or_wall(r, sx, sy):
        return (rock_wall if sy <= 1 else lava)(r, sx, sy)

    painters1 = {c: lava_or_wall for c in lava1}
    painters1.update({
        'a': rock_wall, 'c': rock_wall, 'g': slate_floor, 'h': dragon_statue, 'n': stairs,
        'o': lambda r, x, y: r.statue_top(x, y, 6), 'p': lambda r, x, y: r.statue_base(x, y, 5),
        'q': lambda r, x, y: r.exit_mat(x, y, 3)})
    one.paint(painters1)

    # Fallen boulders (BlackthornGym1F.asm changeblock): the block with one lava step
    # filled by a boulder, which can be walked over.
    fallen = []
    for (bx, by), (fx, fy) in (((4, 1), (8, 3)), ((1, 2), (2, 5)), ((4, 3), (8, 7))):
        v = Room('BlackthornGym1F', P)
        v.cv.px = [row[:] for row in one.cv.px]
        v.coll = [row[:] for row in one.coll]
        boulder_in_lava(v, fx, fy)
        v.coll[fy][fx] = FLOOR
        fallen.append((f'BLACKTHORN_GYM_FALLEN_BOULDER_{len(fallen) + 1}', v, bx, by))

    def wall2(r, sx, sy):
        (rock_wall if sy <= 1 else pillar)(r, sx, sy)

    def hole(r, sx, sy):
        base = remap(slate(sx, sy), {0: 1})
        r.step(sx, sy, base, 3)
        r.step(sx, sy, HOLE, 3)

    two = Room('BlackthornGym2F', P).paint({'a': wall2, 'b': slate_floor, 'c': hole, 'd': stairs})
    return 'blackthorn_gym', P, [one, two], ('themed_gym_blocks.inc', fallen)


def pewter():
    """Brock: a rock cavern: cracked earth, boulders and crystal clusters, a cut-stone
    path up to his raised arena, fossils set in the back wall."""
    P = [
        [(27, 23, 17), (22, 17, 11), (15, 11, 6), (6, 4, 2)],     # 0 cave floor, boulders
        [(23, 19, 14), (17, 13, 9), (11, 8, 5), (4, 2, 1)],       # 1 cave wall
        STONE,
        [(31, 29, 22), (27, 19, 10), (17, 10, 4), (5, 3, 1)],     # 3 amber orb
        [(29, 25, 17), (24, 17, 9), (15, 9, 4), (5, 3, 1)],       # 4 exit
        [(30, 28, 23), (25, 22, 16), (18, 15, 10), (7, 5, 3)],    # 5 cut stone
        [(27, 23, 17), (22, 17, 11), (15, 11, 6), (10, 23, 27)],  # 6 crystals on the cave floor
        TEXT]
    crystal_spots = {(3, 6), (6, 8)}

    def cave_floor(r, sx, sy, pal=0):
        r.tiled(sx, sy, 'cave', 0x02, pal)

    def wall(r, sx, sy):
        if (sx, sy) in crystal_spots:
            cave_floor(r, sx, sy, 6)
            r.step(sx, sy, CRYSTALS, 6)
            return
        if sy == 0 or sx in (0, r.ws - 1):
            r.tiled(sx, sy, 'cave', 0x2e, 1)
            if sy == 0 and sx in (2, 7):
                r.step(sx, sy, FOSSIL_TRILOBITE if sx == 2 else FOSSIL_AMMONITE, 1)
            if sy == 0:
                r.grid(sx * 16, 13, gen(lambda x, y: 2 if y == 0 else 3, 16, 3), 1)
        elif sy == 4:
            # the ledge below Brock's arena
            r.tiled(sx, sy, 'cave', 0x2e, 1)
            r.grid(sx * 16, sy * 16, gen(lambda x, y: 0 if y == 0 else 1, 16, 2), 1)
            r.grid(sx * 16, sy * 16 + 13, gen(lambda x, y: 2 if y == 0 else 3, 16, 3), 1)
        else:
            r.tiled(sx, sy, 'cave', 0x1d, 0)

    def floor(r, sx, sy):
        arena = 1 <= sy <= 3
        path = sx in (4, 5) and 4 <= sy <= 12
        if arena or path:
            r.step(sx, sy, slate(sx, sy), 5)
            if arena and sy == 1:
                r.grid(sx * 16, sy * 16, gen(lambda x, y: 3 if y == 0 else 2, 16, 2), 5)
            return
        cave_floor(r, sx, sy)
        h = (sx * 7 + sy * 13) % 11
        if h in (0, 6) and sy < r.hs - 2:
            r.step(sx, sy, PEBBLES if h == 0 else CRACK, 0)

    room = Room('PewterGym', P).paint({
        'a': wall, 'b': floor,
        'c': lambda r, x, y: r.statue_top(x, y, 3), 'd': lambda r, x, y: r.statue_base(x, y, 2),
        'e': lambda r, x, y: r.exit_mat(x, y, 4), 'f': lambda r, x, y: r.exit_mat(x, y, 4)})
    return 'pewter_gym', P, [room]


def viridian():
    """Blue: the former Champion's hall: marble, a navy runway, raised walls and columns."""
    P = [
        [(30, 30, 29), (24, 24, 26), (17, 17, 20), (6, 6, 9)],    # 0 marble
        [(31, 27, 11), (11, 15, 27), (5, 7, 18), (1, 2, 7)],      # 1 navy carpet, gold trim
        [(22, 25, 31), (12, 15, 26), (6, 8, 17), (1, 2, 7)],      # 2 navy walls
        [(30, 30, 29), (22, 23, 26), (13, 14, 18), (4, 4, 8)],    # 3 marble columns
        [(31, 27, 11), (12, 15, 26), (6, 8, 17), (1, 2, 7)],      # 4 gold trim on the walls
        STONE,
        [(31, 31, 31), (17, 21, 31), (6, 9, 26), (1, 2, 8)],      # 6 blue orb
        TEXT]
    walls = set('abc')
    objects = set('efg')

    def floor(r, sx, sy):
        if 2 <= sy <= 16 and sx in (4, 5):
            left = sx == 4

            def f(x, y):
                if (x == 1 and left) or (x == 14 and not left):
                    return 0
                if (x == 0 and left) or (x == 15 and not left):
                    return 3
                if (x + (0 if left else 16)) % 8 == 3 and y % 8 == 3:
                    return 0
                return 2 if (x + y) % 6 == 0 else 1
            r.step(sx, sy, gen(f), 1)
            shade, pal = (3, 2), 1
        else:
            r.step(sx, sy, marble(sx, sy), 0)
            shade, pal = (2, 1), 0
        if r.at(sx, sy - 1) in walls:               # the walls cast a shadow
            r.grid(sx * 16, sy * 16, gen(lambda x, y: shade[y], 16, 2), pal)

    def wall_top(r, sx, sy):
        """Raised wall seen from above, with a face where it drops to the floor."""
        face = r.at(sx, sy + 1) not in walls | {None} and r.at(sx, sy) != 'c'
        n, s = r.at(sx, sy - 1) in walls | {None}, r.at(sx, sy + 1) in walls | {None}
        w, e = r.at(sx - 1, sy) in walls | {None}, r.at(sx + 1, sy) in walls | {None}
        top_end = 9 if face else 16

        def f(x, y):
            if y >= top_end:                        # front face
                if y == top_end:
                    return 0
                if y == 15:
                    return 3
                return 2 if y < 14 else 3
            if not n and y == 0:
                return 0
            if not w and x == 0:
                return 0
            if not e and x == 15:
                return 2
            if (x % 8 == 0 and y % 8 == 0):
                return 0
            if x % 8 == 7 or y % 8 == 7:
                return 2
            return 1
        r.step(sx, sy, gen(f), 2)

    def wall_face(r, sx, sy):
        def f(x, y):
            if y == 0:
                return 0
            if y >= 14:
                return 3
            if 2 <= x <= 13 and 3 <= y <= 11:
                if y == 3 or x == 2:
                    return 3                         # recessed panel: shadow top/left
                if y == 11 or x == 13:
                    return 1                         # lit bottom/right lip
                return 2
            return 1
        r.step(sx, sy, gen(f), 2)
        r.step(sx, sy, gen(lambda x, y: 0 if y == 13 else None), 4)

    def column(r, sx, sy):
        r.step(sx, sy, gen(lambda x, y: 0), 3)
        r.step(sx, sy, COLUMN, 3)

    room = Room('ViridianGym', P).paint({
        'a': wall_top, 'b': wall_top, 'c': wall_face, 'd': floor,
        'e': column, 'f': column, 'g': column,
        'h': lambda r, x, y: r.statue_top(x, y, 6), 'i': lambda r, x, y: r.statue_base(x, y, 5),
        'j': lambda r, x, y: r.exit_mat(x, y, 1)})
    return 'viridian_gym', P, [room]


def vermilion():
    """Lt. Surge: electric colours and a pair of brown lock doors."""
    P = [
        [(30, 31, 26), (22, 23, 19), (13, 14, 12), (4, 4, 3)],    # 0 floor, cans, machines (OG grays)
        [(31, 31, 22), (31, 27, 6), (24, 16, 0), (6, 4, 0)],      # 1 electric yellow
        [(18, 18, 22), (11, 11, 15), (6, 6, 9), (2, 2, 4)],       # 2 dark steel
        [(31, 30, 22), (31, 22, 4), (22, 12, 0), (6, 3, 0)],      # 3 exit
        STONE,
        [(31, 31, 26), (31, 28, 6), (24, 15, 0), (6, 4, 0)],      # 5 thunder orb
        [(29, 21, 12), (22, 13, 6), (14, 7, 3), (6, 3, 1)],     # 6 brown doors
        TEXT]
    og = {0: P[0], 6: P[1], 3: P[2], 1: P[3]}

    def src(block, q):
        return lambda r, sx, sy: r.quad(sx, sy, 'game_corner', block, q, og)

    room = Room('VermilionGym', P).paint({
        'a': src(0x22, 0), 'b': src(0x22, 1), 'c': src(0x26, 0), 'd': src(0x24, 0),
        'e': src(0x22, 2), 'f': src(0x22, 3), 'g': src(0x26, 2), 'h': src(0x24, 2),
        'i': src(0x20, 0), 'j': src(0x20, 1), 'k': src(0x21, 1), 'l': src(0x20, 2), 'm': src(0x21, 3),
        'n': src(0x1f, 3),
        'o': lambda r, x, y: r.statue_top(x, y, 5), 'p': lambda r, x, y: r.statue_base(x, y, 4),
        'q': src(0x0c, 2)})
    open_room = deepcopy(room)
    door = art('''
################
#...............
#.##############
#.#::::::::::::#
#.#:........+::#
#.#:....+...+::#
#.#:....+...+::#
#.#:....+..##::#
#.#:....+..#.::#
#.#:..+.+..##::#
#.#:..+.+...+::#
#.#:..+.....+::#
#.#:+++++++++::#
#.##############
#+++++++++++++++
################
''')
    room.step(4, 4, door, 6)
    room.step(5, 4, hflip(door), 6)
    room.coll[4][4:6] = [WALL, WALL]
    room.collision_changes = {(4, 4): WALL, (5, 4): WALL}
    door_blocks = [('VERMILION_GYM_CLOSED_DOORS_BLOCK', room, 2, 2),
                   ('VERMILION_GYM_OPEN_DOORS_BLOCK', open_room, 2, 2)]
    return 'vermilion_gym', P, [room], ('vermilion_gym_blocks.inc', door_blocks)


def saffron():
    """Sabrina: mirrored violet rooms joined only by warp pads."""
    P = [
        [(30, 28, 31), (25, 21, 30), (18, 14, 26), (7, 4, 12)],   # 0 lavender rooms
        [(31, 28, 30), (29, 21, 27), (23, 14, 22), (10, 4, 10)],  # 1 rose rooms
        [(22, 16, 28), (14, 8, 21), (8, 4, 14), (2, 1, 5)],       # 2 walls
        [(31, 31, 31), (31, 18, 29), (22, 8, 24), (6, 2, 8)],     # 3 warp pads
        [(31, 24, 31), (14, 8, 21), (8, 4, 14), (2, 1, 5)],       # 4 glow line in the walls
        STONE,
        [(31, 30, 31), (29, 19, 29), (20, 7, 22), (6, 1, 8)],     # 6 psychic orb
        TEXT]

    def tint(sx, sy):
        rx = 0 if sx < 6 else (1 if sx < 13 else 2)
        ry = 0 if sy < 6 else (1 if sy < 12 else 2)
        return (rx + ry) % 2

    def floor(r, sx, sy):
        r.step(sx, sy, gen(psychic_floor), tint(sx, sy))

    def wall(r, sx, sy):
        horiz = r.at(sx, sy) in 'abcd'

        def f(x, y):
            a, b = (y, x) if horiz else (x, y)
            if a in (0, 15):
                return 3
            if a in (7, 8):
                return 0
            if a in (1, 14):
                return 1
            return 2 if (b // 4) % 2 else 1
        r.step(sx, sy, gen(f), 4)

    def pad(r, sx, sy):
        def f(x, y):
            if x in (0, 15) or y in (0, 15):
                return 3
            d = abs(x - 7.5) + abs(y - 7.5)
            if d < 2:
                return 0
            if d < 4:
                return 1
            if d < 5:
                return 2
            if d < 8:
                return 1 if (x + y) % 2 else 0
            return 2
        r.step(sx, sy, gen(f), 3)

    room = Room('SaffronGym', P).paint({
        'a': wall, 'b': wall, 'c': wall, 'd': wall, 'f': wall, 'e': floor, 'g': pad,
        'h': lambda r, x, y: r.statue_top(x, y, 6), 'i': lambda r, x, y: r.statue_base(x, y, 5),
        'j': lambda r, x, y: r.exit_mat(x, y, 3)})
    return 'saffron_gym', P, [room]


def celadon():
    """Erika: a glasshouse garden: lawns, round trees, bordered flower beds, a boardwalk."""
    P = [
        [(26, 31, 16), (17, 27, 8), (9, 19, 4), (3, 8, 2)],       # 0 lawn, bed leaves
        [(31, 31, 22), (31, 26, 6), (22, 14, 2), (6, 4, 1)],      # 1 yellow blooms
        [(22, 31, 12), (11, 22, 4), (5, 13, 2), (1, 5, 1)],       # 2 trees
        [(27, 31, 27), (31, 16, 22), (26, 6, 12), (7, 7, 7)],     # 3 pink blooms, orb, exit
        [(29, 25, 18), (24, 17, 9), (16, 10, 4), (6, 3, 1)],      # 4 bed borders, boardwalk
        [(29, 31, 31), (20, 28, 27), (10, 18, 17), (3, 7, 6)],    # 5 glasshouse panes
        STONE,
        TEXT]
    beds = set('ce')

    def glass(r, sx, sy):
        def f(x, y):
            if x in (0, 15) or y == 15:
                return 3
            if x in (7, 8):
                return 2
            if y in (0, 7):
                return 2
            return 0 if (x - y) % 7 in (0, 1) and y < 7 else 1
        r.step(sx, sy, gen(f), 5)
        if sx % 2 == 0:                              # vines trailing from the frames
            g = gen(lambda x, y: (2 if (x + y) % 3 else 3) if (x in (7, 8) and y >= 8) or
                    (y == 13 and 4 <= x <= 11 and x % 2) else None)
            r.step(sx, sy, g, 5)

    def tree(r, sx, sy):
        r.tiled(sx, sy, 'train_station', 0x1a, 2)

    def lawn(r, sx, sy):
        r.tiled(sx, sy, 'park', 0x04, 0)

    def boardwalk(r, sx, sy):
        def f(x, y):
            gy = sy * 16 + y
            if gy % 6 == 5:
                return 3
            if gy % 6 == 0:
                return 0
            if x in (3, 12) and gy % 6 == 2:
                return 2                             # nail heads
            return 1
        r.step(sx, sy, gen(f), 4)

    def bed(r, sx, sy):
        """Flower beds with the park's brick border, built 8x8 tile by tile."""
        for ty in range(2):
            for tx in range(2):
                gx, gy = sx * 2 + tx, sy * 2 + ty

                def inbed(x, y):
                    return r.at(x // 2, y // 2) in beds
                n, s, w, e = inbed(gx, gy - 1), inbed(gx, gy + 1), inbed(gx - 1, gy), inbed(gx + 1, gy)
                if not n and not w:
                    block, i = 0x1c, 0
                elif not n and not e:
                    block, i = 0x1e, 3
                elif not s and not w:
                    block, i = 0x24, 12
                elif not s and not e:
                    block, i = 0x26, 15
                elif not n:
                    block, i = 0x1d, 1
                elif not s:
                    block, i = 0x25, 13
                elif not w:
                    block, i = 0x20, 4
                elif not e:
                    block, i = 0x22, 7
                else:
                    block, i = 0x21, (gx % 2) + (gy % 2) * 4
                pix, sp = src_tile('park', block, i)
                flowers = P[3] if (gx // 4 + gy // 4) % 2 == 0 else P[1]
                r.grid(gx * 8, gy * 8, pix, {5: P[4], 1: flowers, 2: P[0]}[sp])

    room = Room('CeladonGym', P).paint({
        'a': glass, 'b': tree, 'c': bed, 'e': bed, 'd': tree, 'f': lawn, 'g': boardwalk,
        'h': lambda r, x, y: r.statue_top(x, y, 3), 'i': lambda r, x, y: r.statue_base(x, y, 6),
        'j': lambda r, x, y: r.exit_mat(x, y, 3)})
    return 'celadon_gym', P, [room]


def fuchsia():
    """Janine: a ninja hall of violet mats under shoji and noren; the invisible walls stay invisible."""
    P = [
        [(25, 21, 27), (19, 15, 22), (12, 8, 16), (4, 2, 7)],     # 0 violet mats
        [(31, 30, 26), (24, 22, 18), (15, 12, 14), (5, 3, 6)],    # 1 shoji
        [(31, 31, 30), (22, 10, 26), (12, 3, 16), (5, 3, 6)],     # 2 noren (deep violet, white crest)
        STONE,
        [(29, 24, 31), (22, 11, 28), (12, 3, 18), (4, 1, 7)],     # 4 poison orb
        [(30, 24, 31), (24, 12, 27), (14, 5, 18), (4, 1, 7)],     # 5 exit
        [(20, 15, 23), (14, 10, 18), (9, 5, 13), (3, 1, 5)],      # 6 dark mats
        TEXT]

    def mats(r, sx, sy):
        # Painted by position only, so a wall step looks exactly like the floor.
        mat = (sx + sy % 2) // 2 + sy
        r.step(sx, sy, tatami(sx, sy), 0 if mat % 2 else 6)

    def shoji(r, sx, sy):
        def f(x, y):
            if y == 15:
                return 3
            if x in (0, 15) or y in (0, 14):
                return 3
            if x in (5, 10) or y in (5, 10):
                return 2
            return 0
        r.step(sx, sy, gen(f), 1)

    def noren(r, sx, sy):
        left = sx in (1, 4, 7)
        r.step(sx, sy, NOREN_L if left else NOREN_R, 2)

    def wall(r, sx, sy):
        (noren if sx % 3 != 0 else shoji)(r, sx, sy)

    room = Room('FuchsiaGym', P).paint({
        'a': wall, 'b': mats, 'c': mats,
        'd': lambda r, x, y: r.statue_top(x, y, 4), 'e': lambda r, x, y: r.statue_base(x, y, 3),
        'f': lambda r, x, y: r.exit_mat(x, y, 5)})
    return 'fuchsia_gym', P, [room]
GYMS = [violet, azalea, goldenrod, ecruteak, mahogany, olivine, cianwood, blackthorn,
        pewter, viridian, vermilion, saffron, celadon, fuchsia]


# -- output ---------------------------------------------------------------------------

def check_collision(room):
    for sy in range(room.hs):
        for sx in range(room.ws):
            expected = room.collision_changes.get((sx, sy), room.coll0[sy][sx])
            if room.coll[sy][sx] != expected:
                raise SystemExit(f'{room.name}: collision at ({sx},{sy}) changed '
                                 f'{expected} -> {room.coll[sy][sx]}')


def encode(room, palettes, store, blocks):
    for sy in range(room.hs):
        for sx in range(room.ws):
            room.cv.coll[sy][sx] = room.coll[sy][sx]
    return encode_room(room.cv, palettes, {}, store, blocks)


def preview(room, path, scale=3):
    from PIL import Image
    im = Image.new('RGB', (room.cv.w, room.cv.h))
    im.putdata([rgb8(c) for row in room.cv.px for c in row])
    im.resize((im.width * scale, im.height * scale), Image.NEAREST).save(path)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    dry = '--preview' in sys.argv     # only draw previews, write nothing else
    only = {a for a in sys.argv[1:] if not a.startswith('--')}
    changed = []
    for build in GYMS:
        result = build()
        name, pals, rooms = result[:3]
        if only and name not in only:
            continue
        block_include, variants = result[3] if len(result) > 3 else (None, [])
        seeded = {}
        if name == 'ecruteak_gym':
            seeded = {slot: tuple(tuple(r) for r in t) for slot, t in zip(FLAME_SLOTS, ECRUTEAK_FLAMES[0])}
        if name == 'azalea_gym':
            # the overworld flower tile, which AnimateFlowerTile sways in slot $03
            seeded = {0x03: tuple(tuple(r) for r in load_png_tiles(ROOT / 'gfx/tilesets/flower/cgb_1.png')[0])}
        if name == 'celadon_gym':
            # the bed flowers: TilesetCeladonGymAnim sways them in slot $0d
            seeded = {0x0d: tuple(tuple(r) for r in load_png_tiles(ROOT / 'gfx/tilesets/flower/cgb_1.png')[0])}
        if name == 'blackthorn_gym':
            seeded = {slot: tuple(tuple(r) for r in t) for slot, t in zip(LAVA_PHASE_SLOTS, LAVA_MARKERS)}
        store = TileStore(seeded, TILE_SLOTS)
        # Block 0 is the map border: solid darkness.
        border = Canvas(2, 2, fill=pals[2][3])
        for y in range(2):
            for x in range(2):
                border.coll[y][x] = WALL
        store, blocks, _ = encode_room(border, pals, {}, store)
        for room in rooms:
            check_collision(room)
            store, blocks, blk = encode(room, pals, store, blocks)
            if not dry:
                (ROOT / f'maps/{room.name}.ablk').write_bytes(blk)
            preview(room, OUT / f'{room.name}.png')
        block_consts = []
        for const, v, bx, by in variants:
            store, blocks, blk = encode(v, pals, store, blocks)
            block_consts.append(f'{const} EQU ${blk[by * v.w + bx]:02x}')
        if dry:
            print(f'{name}: {len(store.slots)} tiles, {len(blocks)} blocks (preview only)')
            continue
        if block_include:
            inc = ['; Generated by tools/gym_themes/build.py for map changeblock scripts.',
                   *block_consts]
            (ROOT / 'data/tilesets' / block_include).write_text('\n'.join(inc) + '\n')
        assert len(blocks) <= 256
        if seeded:
            used = {t | (0x80 if a & 8 else 0) for b in blocks for t, a in zip(b[0], b[1])}
            missing = [f'${s:02x}' for s in seeded if s not in used]
            if missing:
                raise SystemExit(f'{name}: animated lava slots never used: {missing}')
        write_tileset(name, store, blocks)
        if name == 'ecruteak_gym':
            from PIL import Image
            im = Image.new('L', (16, 8 * len(ECRUTEAK_FLAMES)), 255)
            for k, (left, right) in enumerate(ECRUTEAK_FLAMES):
                for y in range(8):
                    for x in range(8):
                        im.putpixel((x, k * 8 + y), 255 - left[y][x] * 85)
                        im.putpixel((8 + x, k * 8 + y), 255 - right[y][x] * 85)
            im.save(ROOT / 'gfx/tilesets/ecruteak_gym_flame.png')
        write_palette(name, pals, f'{name} (tools/gym_themes/build.py)')
        changed.append(name)
        print(f'{name}: {len(store.slots)} tiles (max ${max(store.slots):02x}), {len(blocks)} blocks')
    return changed


if __name__ == '__main__':
    main()
