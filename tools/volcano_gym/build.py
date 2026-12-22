#!/usr/bin/env python3
"""Paint Blaine's volcano gym (CinnabarGym) and write its tileset and map.

The gym is a bowl of rock rings around a lava lake.  The challenger enters
on the outer rim and walks a spiral down: each ring sits lower (and hotter)
than the last, a gap in its ring of rocks leads down to the next one, and one gym
trainer guards each ring.  At the bottom a rock bridge crosses the lava to
Blaine's platform.

    python3 tools/volcano_gym/build.py

Writes gfx/tilesets/volcano_gym.{png,pal}, data/tilesets/volcano_gym_*,
maps/CinnabarGym.ablk and a preview in _artifacts/volcano_gym/.
The cavern wall round the bowl and the exit mat at the bottom are not
generated: they are copied, pixel for pixel, from cavern_walls.png (a full
render of the gym; only its '#' and 'E' steps are read, so keep the bowl's
shape in step with it).  The mat's yellow uses colours 1-2 of the text
palette, which only trainer portraits borrow, and Blaine's portrait is never
on screen with the door.
The lava lies mostly still; a few widely spaced tiles, picked at random and
randomly flipped, bubble in the eight slots $41-$48 that TilesetVolcanoGymAnim
(shared with Clair's gym) runs, each slot on its own slow pattern
(AnimateDragonLava, engine/tilesets/tileset_anims.asm).
"""

import importlib.util
import random
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tileset_kit'))
from kit import (ROOT, Canvas, TileStore, TILE_SLOTS, encode_room,  # noqa: E402
                 write_tileset, write_palette, load_png_tiles, WALL, FLOOR, WARP_DOWN)

OUT = ROOT / '_artifacts/volcano_gym'
CAVE = load_png_tiles(ROOT / 'gfx/tilesets/cave.png')
LAVA = [load_png_tiles(ROOT / f'gfx/tilesets/lava/{i}.png')[0] for i in range(1, 5)]

# Clair's gym builder holds the calm lava art and the eight bubbling-slot marker
# tiles (each distinct under every flip; the animation overwrites them in game).
_spec = importlib.util.spec_from_file_location(
    'gym_themes_build', Path(__file__).resolve().parents[1] / 'gym_themes/build.py')
_gym_themes = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_gym_themes)
CALM_LAVA = _gym_themes.CALM_LAVA
LAVA_MARKERS = _gym_themes.LAVA_MARKERS
LAVA_SLOTS = _gym_themes.LAVA_PHASE_SLOTS       # $41-$48
BUBBLE_SPACING = 3      # at least two still tiles between any two bubbles

# Each ring's palette: c0 highlight, c1 ground, c2 rock, c3 outline.
# The rings darken and redden as they sink toward the lava.
PALETTES = [
    [(27, 23, 15), (22, 16, 9), (14, 9, 5), (5, 3, 2)],     # 0 ring 1 (rim)
    [(25, 19, 11), (19, 12, 6), (12, 7, 3), (4, 2, 1)],     # 1 ring 2
    [(25, 16, 8), (17, 9, 4), (11, 5, 2), (4, 1, 1)],       # 2 ring 3
    [(27, 15, 6), (17, 7, 3), (11, 4, 1), (4, 1, 0)],       # 3 ring 4 (scorched)
    [(31, 29, 12), (31, 18, 3), (27, 8, 2), (9, 2, 1)],     # 4 lava
    [(17, 12, 9), (11, 8, 6), (7, 5, 3), (2, 1, 1)],        # 5 cavern wall
    [(20, 12, 10), (12, 7, 7), (7, 4, 4), (2, 1, 1)],       # 6 Blaine's basalt dais
    # 7 text: the font uses only c0 and c3, so c1/c2 colour the exit mat
    [(31, 31, 16), (30, 30, 11), (17, 12, 9), (0, 0, 0)],
]

# Step map: 26 x 24 steps = 13 x 12 blocks, generated ring by ring below.
#  #  cavern wall (cavern_walls.png)  T  cavern wall face    E  exit mat (cavern_walls.png)
#  1-4  ring floors               a-c  rim of rings 1-3 (boulders)
#  A-C  cliff face below rings 1-3 (north side of the bowl)
#  s/t/u  gaps in the rocks down out of rings 1/2/3
#  p/q/r/z  loose boulders blocking rings 1-4
#  ~  lava    =  rock bridge    P  Blaine's dais
W, H = 26, 24
# The bowl is round: a near-circle filling cols 1-24 and rows 2-22.  A touch
# squarer than a true ellipse (ROUNDNESS 2) so the inner rings and the lava
# lake keep their room where the curve runs diagonally.
CX, CY = (W - 1) / 2, 12.0
RX, RY = (W - 2) / 2, 10.5
ROUNDNESS = 2.25
EXIT = (12, 23)
DAIS = [(x, y) for y in (11, 12) for x in range(11, 15)]
# (x, y, char): the spiral route.  Enter ring 1 at the bottom, go right and
# round to the gap at the top left; ring 2 runs down the left side to the
# gap at the bottom right; ring 3 runs up the right side to the gap at
# the top left; ring 4 leads down the left side to the bridge.
SPECIALS = [
    (10, 22, 'p'), (8, 4, 's'),
    (10, 5, 'q'), (16, 18, 't'),
    (14, 17, 'r'), (10, 8, 'u'),
    (12, 9, 'z'),
    (13, 13, '='), (13, 14, '='),
    # trainer nooks, cut into the wall/rim beside each ring's path
    (15, 1, '1'), (2, 12, '2'), (21, 12, '3'), (7, 12, '4'),
]
TRAINERS = [  # (x, y, facing) of the nook each ring's trainer stands in
    (15, 1, 'DOWN'), (2, 12, 'RIGHT'), (21, 12, 'LEFT'), (7, 12, 'RIGHT'),
]
BLAINE = (13, 11)

# Hand-drawn cavern wall and exit mat (see the module docstring).
CAVERN_ART = Path(__file__).resolve().parent / 'cavern_walls.png'


def load_cavern_art():
    """The art as 5-bit colours, each 8x8 tile snapped to whichever gym
    palette fits it best (the drawing mixes pure black into a few wall-ridge
    tiles, which the wall palette shows as its near-black)."""
    im = Image.open(CAVERN_ART).convert('RGB')
    assert im.size == (W * 16, H * 16), f'{CAVERN_ART.name} must be {W * 16}x{H * 16}'
    px = im.load()

    def dist(a, b):
        return sum((p - q) ** 2 for p, q in zip(a, b))

    art = [[None] * im.width for _ in range(im.height)]
    for ty in range(0, im.height, 8):
        for tx in range(0, im.width, 8):
            tile = [[tuple(round(v * 31 / 255) for v in px[tx + x, ty + y]) for x in range(8)]
                    for y in range(8)]
            best = None
            for pal in PALETTES:
                snapped = [[min(pal, key=lambda p: dist(p, c)) for c in row] for row in tile]
                err = sum(dist(a, b) for r1, r2 in zip(tile, snapped) for a, b in zip(r1, r2))
                if best is None or err < best[0]:
                    best = (err, snapped)
            for y in range(8):
                art[ty + y][tx:tx + 8] = best[1][y]
    return art


CAVERN = load_cavern_art()
# Block 0 (the map border) is open cavern: this 32x32 corner of the art is
# plain wall fill that repeats every 8 pixels, so it tiles seamlessly.
BORDER_ORIGIN = (0, 0)

N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))
N8 = N4 + ((1, 1), (1, -1), (-1, 1), (-1, -1))


def design():
    """Peel the round bowl into rings from the outside in.  Each ring floor is
    the bowl's edge taken with diagonal neighbours (so it is always walkable
    step by step), and each rim the next edge taken without them (one boulder
    is enough to wall two rings apart).  What is left in the middle is lava."""
    region = {(x, y) for y in range(H) for x in range(W)
              if (abs(x - CX) / RX) ** ROUNDNESS + (abs(y - CY) / RY) ** ROUNDNESS < 1}
    g = [['#'] * W for _ in range(H)]
    for ch, nb in (('1', N8), ('a', N4), ('2', N8), ('b', N4), ('3', N8), ('c', N4), ('4', N8)):
        edge = {(x, y) for (x, y) in region if any((x + dx, y + dy) not in region for dx, dy in nb)}
        for x, y in edge:
            g[y][x] = ch
        region -= edge
    for x, y in region:
        g[y][x] = '~'
    for x, y in DAIS:
        g[y][x] = 'P'
    for x, y, c in SPECIALS:
        g[y][x] = c
    g[EXIT[1]][EXIT[0]] = 'E'
    rows = [''.join(r) for r in g]
    check_route(rows)
    return rows


def check_route(rows):
    """The way from the door to Blaine must exist and must pass in front of
    every trainer (each only looks one step ahead)."""
    walk = set('1234stu=PE')
    blocked = {(x, y) for x, y, _ in TRAINERS} | {BLAINE}
    step = {'DOWN': (0, 1), 'UP': (0, -1), 'LEFT': (-1, 0), 'RIGHT': (1, 0)}

    def reach(extra=frozenset()):
        start = EXIT
        seen, todo = {start}, [start]
        while todo:
            x, y = todo.pop()
            for dx, dy in N4:
                n = (x + dx, y + dy)
                if (0 <= n[0] < W and 0 <= n[1] < H and n not in seen and n not in blocked
                        and n not in extra and rows[n[1]][n[0]] in walk):
                    seen.add(n)
                    todo.append(n)
        return seen

    goal = (BLAINE[0], BLAINE[1] + 1)
    if goal not in reach():
        raise SystemExit('volcano gym: no way from the door to Blaine')
    for x, y, facing in TRAINERS:
        dx, dy = step[facing]
        watched = (x + dx, y + dy)
        if goal in reach({watched}):
            raise SystemExit(f'volcano gym: the trainer at {x},{y} can be walked around')


ROWS = design()


LEVEL = {'1': 0, '2': 1, '3': 2, '4': 3, 'a': 0, 'b': 1, 'c': 2, 'A': 0, 'B': 1, 'C': 2,
         's': 0, 't': 1, 'u': 2, 'p': 0, 'q': 1, 'r': 2, 'z': 3, '=': 3}


def paint_tile(cv, px, py, idx, pal, xflip=False, yflip=False):
    rows = list(idx)
    if yflip:
        rows = rows[::-1]
    for y, row in enumerate(rows):
        row = list(row)
        if xflip:
            row = row[::-1]
        for x, v in enumerate(row):
            cv.set(px + x, py + y, pal[v])


class Gym:
    def __init__(self, rows):
        self.rows = rows
        self.hs = len(rows)
        self.ws = len(rows[0])
        for r in rows:
            assert len(r) == self.ws, (len(r), r)
        self.cv = Canvas(self.ws, self.hs)
        self.rng = random.Random(7)
        self.bubbles = self.place_bubbles()

    def at(self, x, y):
        if 0 <= x < self.ws and 0 <= y < self.hs:
            return self.rows[y][x]
        return '#'

    # -- pieces ----------------------------------------------------------------
    def floor(self, sx, sy, pal):
        for ty in range(2):
            for tx in range(2):
                r = self.rng.random()
                self.paint_cave(sx, sy, tx, ty, 0x01, pal, xflip=r < .5, yflip=(r * 10) % 1 < .5)

    def paint_cave(self, sx, sy, tx, ty, tile, pal, xflip=False, yflip=False):
        paint_tile(self.cv, sx * 16 + tx * 8, sy * 16 + ty * 8, CAVE[tile], pal, xflip, yflip)

    def boulder(self, sx, sy, pal):
        for i, t in enumerate((0x0c, 0x0d, 0x1c, 0x1d)):
            self.paint_cave(sx, sy, i % 2, i // 2, t, pal)

    def face(self, sx, sy, pal, lip=True):
        flip = (sx % 2) == 1
        for tx in range(2):
            self.paint_cave(sx, sy, tx, 0, 0x26, pal, xflip=flip)
            self.paint_cave(sx, sy, tx, 1, 0x27, pal, xflip=flip)
        if lip:
            self.cv.hline(sx * 16, sy * 16, 16, pal[0])
            self.cv.hline(sx * 16, sy * 16 + 1, 16, pal[1])
        # dark foot where the face meets the ground below
        self.cv.hline(sx * 16, sy * 16 + 15, 16, pal[3])

    def cavern(self, sx, sy, ox=None, oy=None):
        """Copy one step of the hand-drawn wall (by default the same step)."""
        ox = sx * 16 if ox is None else ox
        oy = sy * 16 if oy is None else oy
        for y in range(16):
            for x in range(16):
                self.cv.set(sx * 16 + x, sy * 16 + y, CAVERN[oy + y][ox + x])

    def stairs(self, sx, sy, pal):
        for ty in range(2):
            self.paint_cave(sx, sy, 0, ty, 0x36, pal)
            self.paint_cave(sx, sy, 1, ty, 0x37, pal)

    def hole(self, sx, sy, pal):
        for i, t in enumerate((0x0e, 0x0f, 0x1e, 0x1f)):
            self.paint_cave(sx, sy, i % 2, i // 2, t, pal)

    def lava_tile(self, tx, ty):
        """One 8x8 lava tile; bubbling frames in the open, crusted at the shore."""
        land = {}
        for name, (dx, dy) in {'n': (0, -1), 's': (0, 1), 'w': (-1, 0), 'e': (1, 0),
                               'nw': (-1, -1), 'ne': (1, -1), 'sw': (-1, 1), 'se': (1, 1)}.items():
            land[name] = not self.is_lava_tile(tx + dx, ty + dy)
        pal = PALETTES[4]
        if not any(land.values()):
            r = random.Random(tx * 131 + ty * 977)
            if (tx, ty) in self.bubbles:
                frame = LAVA_MARKERS[self.bubbles[(tx, ty)]]
            else:
                frame = CALM_LAVA[r.randrange(len(CALM_LAVA))]
            paint_tile(self.cv, tx * 8, ty * 8, frame, pal, xflip=r.random() < .5, yflip=r.random() < .5)
            return
        # static molten base
        base = [[2] * 8 for _ in range(8)]
        r = random.Random(tx * 31 + ty * 17)
        for _ in range(3):
            base[r.randrange(2, 6)][r.randrange(2, 6)] = 1
        def crust(cells):
            for (x, y, v) in cells:
                base[y][x] = v
        for i in range(8):
            if land['n']:
                crust([(i, 0, 3), (i, 1, 3 if (i + tx) % 3 else 2), (i, 2, 1 if i % 2 else 2)])
            if land['s']:
                crust([(i, 7, 3), (i, 6, 3 if (i + tx) % 3 else 2), (i, 5, 1 if i % 2 else 2)])
            if land['w']:
                crust([(0, i, 3), (1, i, 3 if (i + ty) % 3 else 2), (2, i, 1 if i % 2 else 2)])
            if land['e']:
                crust([(7, i, 3), (6, i, 3 if (i + ty) % 3 else 2), (5, i, 1 if i % 2 else 2)])
        for name, (cx, cy) in {'nw': (0, 0), 'ne': (6, 0), 'sw': (0, 6), 'se': (6, 6)}.items():
            if land[name]:
                crust([(cx, cy, 3), (cx + 1, cy, 3), (cx, cy + 1, 3), (cx + 1, cy + 1, 3)])
        paint_tile(self.cv, tx * 8, ty * 8, base, pal)

    def place_bubbles(self):
        """Scatter the bubbling tiles over the open lava: random spots, kept well
        apart, and no two neighbours sharing a slot (so none pulse together)."""
        open_lava = [(tx, ty) for ty in range(self.hs * 2) for tx in range(self.ws * 2)
                     if all(self.is_lava_tile(tx + dx, ty + dy)
                            for dx in (-1, 0, 1) for dy in (-1, 0, 1))]
        if not open_lava:
            return {}
        # The moat round the dais is narrow, so try a few random scatterings and
        # keep the one that fits the most bubbles.
        best = None
        for seed in range(200):
            r = random.Random(seed)
            cand = open_lava[:]
            r.shuffle(cand)
            picked = []
            for t in cand:
                if all(max(abs(t[0] - b[0]), abs(t[1] - b[1])) >= BUBBLE_SPACING for b in picked):
                    picked.append(t)
            if best is None or len(picked) > len(best[1]):
                best = (r, picked)
        r, picked = best
        if len(picked) < 5:
            raise SystemExit(f'volcano gym: only room for {len(picked)} bubbling lava tiles')
        slots = {}
        order = list(range(len(LAVA_SLOTS)))
        for i, t in enumerate(picked):
            if i % len(order) == 0:
                r.shuffle(order)
            slots[t] = order[i % len(order)]
        return slots

    def is_lava_tile(self, tx, ty):
        return self.at(tx // 2, ty // 2) == '~'

    def dais(self, sx, sy):
        pal = PALETTES[6]
        self.floor(sx, sy, pal)
        x0, y0 = sx * 16, sy * 16
        if self.at(sx, sy - 1) != 'P':
            self.cv.hline(x0, y0, 16, pal[0])
        if self.at(sx, sy + 1) != 'P':
            self.cv.hline(x0, y0 + 15, 16, pal[3])
            self.cv.hline(x0, y0 + 14, 16, pal[2])
        if self.at(sx - 1, sy) != 'P':
            self.cv.vline(x0, y0, 16, pal[0])
        if self.at(sx + 1, sy) != 'P':
            self.cv.vline(x0 + 15, y0, 16, pal[3])

    # -- whole map ---------------------------------------------------------------
    def build(self):
        cv = self.cv
        for sy in range(self.hs):
            for sx in range(self.ws):
                c = self.at(sx, sy)
                coll = WALL
                if c in '1234':
                    self.floor(sx, sy, PALETTES[LEVEL[c]])
                    coll = FLOOR
                elif c == '=':
                    self.floor(sx, sy, PALETTES[3])
                    coll = FLOOR
                elif c == 'P':
                    self.dais(sx, sy)
                    coll = FLOOR
                elif c in 'abc':
                    self.boulder(sx, sy, PALETTES[LEVEL[c]])
                elif c in 'pqrz':
                    self.boulder(sx, sy, PALETTES[LEVEL[c]])
                elif c in 'ABC':
                    self.face(sx, sy, PALETTES[LEVEL[c]])
                elif c in 'stu':
                    # a gap left in the rocks leads down to the next ring
                    self.floor(sx, sy, PALETTES[LEVEL[c]])
                    coll = FLOOR
                elif c == '#':
                    self.cavern(sx, sy)
                elif c == 'T':
                    self.face(sx, sy, PALETTES[5], lip=False)
                elif c == 'E':
                    self.cavern(sx, sy)
                    coll = WARP_DOWN
                elif c == '~':
                    for ty in range(2):
                        for tx in range(2):
                            self.lava_tile(sx * 2 + tx, sy * 2 + ty)
                else:
                    raise ValueError(f'unknown step {c!r} at {sx},{sy}')
                cv.coll[sy][sx] = coll
        return cv


def main():
    gym = Gym(ROWS)
    cv = gym.build()
    seeded = {slot: tuple(tuple(r) for r in t) for slot, t in zip(LAVA_SLOTS, LAVA_MARKERS)}
    store = TileStore(seeded, TILE_SLOTS)
    # Block 0 is the map border: open cavern wall.
    border = Canvas(2, 2)
    bg = Gym(['##', '##'])
    bg.cv = border
    bx, by = BORDER_ORIGIN
    for y in range(2):
        for x in range(2):
            bg.cavern(x, y, bx + x * 16, by + y * 16)
            border.coll[y][x] = WALL
    store, blocks, _ = encode_room(border, PALETTES, {}, store)
    store, blocks, blk = encode_room(cv, PALETTES, {}, store, blocks)
    write_tileset('volcano_gym', store, blocks)
    write_palette('volcano_gym', PALETTES, "Blaine's volcano gym (tools/volcano_gym/build.py)")
    (ROOT / 'maps/CinnabarGym.ablk').write_bytes(blk)
    cv.save_preview(OUT / 'CinnabarGym.png', scale=3)
    cv.save_preview(OUT / 'CinnabarGym_collision.png', scale=3, grid=True)
    # Slots without a bubble stay reserved anyway: the animation writes all eight.
    print(f'{len(store.slots)} tiles (max slot ${max(store.slots):02x}), {len(blocks)} blocks, '
          f'map {gym.ws // 2}x{gym.hs // 2} blocks, {len(gym.bubbles)} bubbling lava tiles')


if __name__ == '__main__':
    main()
