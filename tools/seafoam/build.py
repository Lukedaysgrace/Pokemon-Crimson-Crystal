#!/usr/bin/env python3
"""Rebuild Seafoam Islands 1F-B4F from the Red/Blue layouts.

    python3 tools/seafoam/build.py

Each Gen 1 step (gen1_layouts.py) is redrawn with Crystal cave art: the
quadrants are lifted from existing TILESET_CAVE metatiles (light ledge floor,
brown cave floor, boulder rims, cliff faces, stairs, ladders, holes, water),
combined into 32x32 blocks and written as TILESET_SEAFOAM, which shares the
cave graphics and animation.  Water steps on B3F/B4F can carry a current; for
every block holding a current the builder also emits a calm twin and writes
the changeblock lines that swap them once the boulders have dammed the flow
(maps/seafoam/*_calm_water.asm).

Writes data/tilesets/seafoam_*, maps/SeafoamIslands*.ablk,
maps/seafoam/*_calm_water.asm and previews in _artifacts/seafoam/.
It also walks the floors (warps, stairs, surfing, currents) to check that
every item and Articuno can be reached, and that the currents really bar the
way until the boulders fall.
"""

import sys
from collections import deque
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
from gen1_layouts import grid  # noqa: E402
from plan import FLOORS  # noqa: E402

from PIL import Image, ImageDraw  # noqa: E402

OUT = ROOT / '_artifacts/seafoam'

CAVE_META = (ROOT / 'data/tilesets/cave_metatiles.bin').read_bytes()
CAVE_ATTR = (ROOT / 'data/tilesets/cave_attributes.bin').read_bytes()
CAVE_COLL = [l.split('tilecoll')[1].split(';')[0].replace(' ', '').split(',')
             for l in (ROOT / 'data/tilesets/cave_collision.asm').read_text().splitlines() if 'tilecoll' in l]


def quad(m, q, coll=None):
    """Tiles/attrs of quadrant q (0 TL, 1 TR, 2 BL, 3 BR) of cave metatile m."""
    qx, qy = q % 2, q // 2
    idx = [(qy * 2 + ty) * 4 + qx * 2 + tx for ty in range(2) for tx in range(2)]
    return (tuple(CAVE_META[m * 16 + i] for i in idx), tuple(CAVE_ATTR[m * 16 + i] for i in idx),
            coll or CAVE_COLL[m][q])


# Quadrants lifted from TILESET_CAVE.
Q = {
    'B': lambda x, y: quad(0x02, 0),
    'L': lambda x, y: quad(0x09, 0),
    'L_top': lambda x, y: quad(0x05, x % 2, 'FLOOR'),        # ledge floor under a rock wall
    'rock': lambda x, y: quad(0x1d, 0),                       # boulder pile on cave floor
    'rock_light': lambda x, y: quad(0x35, 1 if y % 2 == 0 else 3),
    'face': lambda x, y: quad(0x0d, 2 + x % 2),               # cliff face below a ledge
    'side_drop': lambda x, y: quad(0x0a, 1 if y % 2 == 0 else 3),   # ledge on the left
    'side_rise': lambda x, y: quad(0x08, 0 if y % 2 == 0 else 2),   # ledge on the right
    'stairs': lambda x, y: quad(0x12, 3),
    'ladder_up_B': lambda x, y: quad(0x1b, 3),
    'ladder_up_L': lambda x, y: quad(0x07, 3),
    'ladder_down_B': lambda x, y: quad(0x1f, 3),
    'ladder_down_L': lambda x, y: quad(0x0b, 3),
    'hole': lambda x, y: quad(0x3f, 2),
    'exit': lambda x, y: quad(0x24, 3),
    'loose_rock': lambda x, y: quad(0x28, 0),
    'water': lambda x, y: quad(0x0f, 0),
    'water_edge_top': lambda x, y: quad(0x27, x % 2),
    'water_edge_left': lambda x, y: quad(0x26, 0 if y % 2 == 0 else 2),
    'water_edge_right': lambda x, y: quad(0x25, 1 if y % 2 == 0 else 3),
}

LAND = set('LBSUDHXRN')


class Floor:
    def __init__(self, name):
        self.name = name
        self.g = grid(name)
        self.plan = FLOORS[name]
        for (x, y), c in self.plan.get('overrides', {}).items():
            self.g[y][x] = c

    def at(self, x, y):
        if 0 <= x < 30 and 0 <= y < 18:
            return self.g[y][x]
        return '#'

    def level(self, x, y):
        c = self.at(x, y)
        if c == 'L':
            return 'L'
        if c in 'BHX':
            return 'B'
        if c == '~':
            return 'W'
        if c == '#':
            return '#'
        if c == 'S':
            return 'S'
        # ladders and loose rocks sit on whichever floor surrounds them
        votes = [self.at(x + dx, y + dy) for dx, dy in ((0, -1), (0, 1), (-1, 0), (1, 0))]
        return 'L' if votes.count('L') > sum(v in 'BHX' for v in votes) else 'B'

    def step_quad(self, x, y):
        c = self.at(x, y)
        lv = self.level
        if c == 'B':
            return Q['B'](x, y)
        if c == 'L':
            return Q['L_top'](x, y) if self.at(x, y - 1) == '#' else Q['L'](x, y)
        if c == 'S':
            return Q['stairs'](x, y)
        if c == 'U':
            return Q['ladder_up_' + lv(x, y)](x, y)
        if c == 'D':
            return Q['ladder_down_' + lv(x, y)](x, y)
        if c == 'H':
            return Q['hole'](x, y)
        if c == 'X':
            return Q['exit'](x, y)
        if c in 'RN':
            return Q['loose_rock'](x, y) if lv(x, y) == 'B' else Q['rock_light'](x, y)
        if c == '~':
            if self.at(x, y - 1) not in '~':
                q = Q['water_edge_top'](x, y)
            elif self.at(x - 1, y) not in '~':
                q = Q['water_edge_left'](x, y)
            elif self.at(x + 1, y) not in '~':
                q = Q['water_edge_right'](x, y)
            else:
                q = Q['water'](x, y)
            d = self.plan.get('currents', {}).get((x, y))
            return (q[0], q[1], 'CURRENT_' + d if d else 'WATER')
        assert c == '#', (self.name, x, y, c)
        up, dn, lf, rt = lv(x, y - 1), lv(x, y + 1), lv(x - 1, y), lv(x + 1, y)
        if up == 'L' and dn in 'BW':
            return Q['face'](x, y)
        if lf == 'L' and rt != 'L':
            return Q['side_drop'](x, y)
        if lf != 'L' and rt == 'L':
            return Q['side_rise'](x, y)
        around = [lv(x + dx, y + dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1)]
        if 'L' in around and not any(a in 'BW' for a in around):
            return Q['rock_light'](x, y)
        return Q['rock'](x, y)

    def blocks(self, calm=False):
        out = []
        for by in range(9):
            for bx in range(15):
                tiles, attrs, coll = [0] * 16, [0] * 16, []
                for q in range(4):
                    sx, sy = bx * 2 + q % 2, by * 2 + q // 2
                    t, a, c = self.step_quad(sx, sy)
                    if calm and c.startswith('CURRENT_'):
                        c = 'WATER'
                    for i in range(4):
                        ti = ((q // 2) * 2 + i // 2) * 4 + (q % 2) * 2 + i % 2
                        tiles[ti], attrs[ti] = t[i], a[i]
                    coll.append(c)
                out.append((bytes(tiles), bytes(attrs), tuple(coll)))
        return out


# -- rendering ----------------------------------------------------------------------

def load_pals():
    import re
    pals = []
    for line in (ROOT / 'gfx/tilesets/bg_tiles.pal').read_text().splitlines():
        m = re.findall(r'(\d+),\s*(\d+),\s*(\d+)', line.split(';')[0])
        if len(m) == 4 and 'RGB' in line:
            pals.append([tuple(int(v) * 255 // 31 for v in t) for t in m])
    return [pals[i] for i in range(16, 24)]  # dungeon nite


def render(blocks, blk, scale=2):
    im8 = Image.open(ROOT / 'gfx/tilesets/cave.png').convert('L')
    tiles = []
    for ty in range(im8.height // 8):
        for tx in range(16):
            tiles.append([3 - round(p / 85) for p in im8.crop((tx * 8, ty * 8, tx * 8 + 8, ty * 8 + 8)).tobytes()])
    pals = load_pals()
    img = Image.new('RGB', (15 * 32, 9 * 32))
    for i, b in enumerate(blk):
        t, a, _ = blocks[b]
        for k in range(16):
            data, p = tiles[t[k]], pals[a[k] & 7]
            for j in range(64):
                px, py = j % 8, j // 8
                if a[k] & 0x20:
                    px = 7 - px
                if a[k] & 0x40:
                    py = 7 - py
                img.putpixel(((i % 15) * 32 + (k % 4) * 8 + px, (i // 15) * 32 + (k // 4) * 8 + py), p[data[j]])
    return img.resize((img.width * scale, img.height * scale), Image.NEAREST)


def annotate(img, floor, scale=2):
    d = ImageDraw.Draw(img)
    s = 16 * scale
    plan = floor.plan

    def box(x, y, colour, w=2):
        d.rectangle([x * s + 1, y * s + 1, x * s + s - 2, y * s + s - 2], outline=colour, width=w)

    for (x, y), dirn in plan.get('currents', {}).items():
        cx, cy = x * s + s // 2, y * s + s // 2
        dx, dy = {'RIGHT': (1, 0), 'LEFT': (-1, 0), 'UP': (0, -1), 'DOWN': (0, 1)}[dirn]
        d.line([cx - dx * 6, cy - dy * 6, cx + dx * 6, cy + dy * 6], fill=(255, 255, 0), width=2)
        d.ellipse([cx + dx * 6 - 2, cy + dy * 6 - 2, cx + dx * 6 + 2, cy + dy * 6 + 2], fill=(255, 255, 0))
    for i, w in enumerate(plan['warps'], 1):
        box(w[0], w[1], (0, 220, 255))
        d.text((w[0] * s + 3, w[1] * s + 2), str(i), fill=(0, 255, 255))
    for b in plan.get('boulders', []):
        d.ellipse([b[0] * s + 4, b[1] * s + 4, b[0] * s + s - 5, b[1] * s + s - 5], outline=(255, 0, 255), width=3)
    for it in plan.get('items', []):
        d.ellipse([it[0] * s + 8, it[1] * s + 8, it[0] * s + s - 9, it[1] * s + s - 9], fill=(255, 40, 40))
    for o in plan.get('objects', []):
        box(o[0], o[1], (255, 255, 255), 3)
    return img


# -- reachability --------------------------------------------------------------------

DIRS = {'UP': (0, -1), 'DOWN': (0, 1), 'LEFT': (-1, 0), 'RIGHT': (1, 0)}


def walk(floors, start, calm, dammed):
    """Breadth-first walk over every floor.  calm: set of floors whose currents
    are stilled.  dammed: {floor: [(x, y)]} boulders sitting in the water."""
    seen = set()
    todo = deque([start])
    problems = []
    while todo:
        st = todo.popleft()
        if st in seen:
            continue
        seen.add(st)
        name, x, y = st
        f = floors[name]
        c = f.at(x, y)
        cur = f.plan.get('currents', {}).get((x, y)) if name not in calm else None
        if (x, y) in f.plan.get('coord_warps', {}):
            todo.append(f.plan['coord_warps'][(x, y)])
            continue
        if cur:
            dx, dy = DIRS[cur]
            nx, ny = x + dx, y + dy
            if not passable(f, nx, ny, dammed.get(name, ())):
                problems.append(f'current at {name} {x},{y} pushes into a wall')
            else:
                todo.append((name, nx, ny))
            continue
        for dx, dy in DIRS.values():
            nx, ny = x + dx, y + dy
            if not passable(f, nx, ny, dammed.get(name, ())):
                continue
            todo.append(arrive(floors, name, nx, ny))
    return seen, problems


def passable(f, x, y, dammed):
    if not (0 <= x < 30 and 0 <= y < 18):
        return False
    if (x, y) in dammed or (x, y) in [tuple(o[:2]) for o in f.plan.get('objects', [])]:
        return False
    if (x, y) in [tuple(i[:2]) for i in f.plan.get('items', [])]:
        return False
    return f.at(x, y) in 'LBSUDHX~'


def arrive(floors, name, x, y):
    f = floors[name]
    for w in f.plan['warps']:
        if (w[0], w[1]) == (x, y) and f.at(x, y) in 'UDHX' and w[2] in floors:
            dest = floors[w[2]].plan['warps'][w[3] - 1]
            return (w[2], dest[0], dest[1])
    return (name, x, y)


def check(floors):
    ok = True
    starts = [('1F', 4, 16), ('1F', 26, 16)]
    for label, calm, dammed in [
        ('before any boulder falls', set(), {}),
        ('after every boulder falls', {'B3F', 'B4F'},
         {'B3F': FLOORS['B3F']['dam'], 'B4F': FLOORS['B4F']['dam']}),
    ]:
        seen, problems = set(), []
        for s in starts:
            r, p = walk(floors, s, calm, dammed)
            seen |= r
            problems += p
        for p in sorted(set(problems)):
            print('  !!', label, p)
            ok = False
        def near(name, x, y):
            return any((name, x + dx, y + dy) in seen for dx, dy in DIRS.values())
        for name, f in floors.items():
            for it in f.plan.get('items', []) + f.plan.get('hidden', []):
                r = near(name, it[0], it[1])
                print(f'  {label:26s} {name:3s} {it[2]:14s} {"reachable" if r else "UNREACHABLE"}')
                if not r and calm:
                    ok = False
        art = near('B4F', *FLOORS['B4F']['articuno'])
        print(f'  {label:26s} B4F ARTICUNO       {"reachable" if art else "out of reach"}')
        if bool(art) != bool(calm):
            ok = False
    return ok


def main():
    floors = {n: Floor(n) for n in FLOORS}
    blocks, index = [], {}

    def block_id(b):
        if b not in index:
            index[b] = len(blocks)
            blocks.append(b)
        return index[b]

    # block 0: plain rock (map border)
    block_id((CAVE_META[0x1d * 16:0x1e * 16], CAVE_ATTR[0x1d * 16:0x1e * 16], ('WALL',) * 4))
    calm_dir = ROOT / 'maps/seafoam'
    calm_dir.mkdir(exist_ok=True)
    OUT.mkdir(parents=True, exist_ok=True)
    for name, f in floors.items():
        blk = [block_id(b) for b in f.blocks()]
        calm = [block_id(b) for b in f.blocks(calm=True)]
        (ROOT / f'maps/SeafoamIslands{name}.ablk').write_bytes(bytes(blk))
        swaps = [(i, c) for i, (b, c) in enumerate(zip(blk, calm)) if b != c]
        if f.plan.get('currents'):
            lines = [f'; {name}: still the currents once the boulders have fallen (tools/seafoam/build.py).']
            lines += [f'\tchangeblock {(i % 15) * 2:2d}, {(i // 15) * 2:2d}, ${c:02x}' for i, c in swaps]
            (calm_dir / f'{name}_calm_water.asm').write_text('\n'.join(lines) + '\n')
        annotate(render(blocks, blk), f).save(OUT / f'SeafoamIslands{name}.png')
    assert len(blocks) <= 256, len(blocks)
    (ROOT / 'data/tilesets/seafoam_metatiles.bin').write_bytes(b''.join(b[0] for b in blocks))
    (ROOT / 'data/tilesets/seafoam_attributes.bin').write_bytes(b''.join(b[1] for b in blocks))
    (ROOT / 'data/tilesets/seafoam_collision.asm').write_text(
        ''.join(f'\ttilecoll {", ".join(b[2])} ; {i:02x}\n' for i, b in enumerate(blocks)))
    print(f'{len(blocks)} blocks')
    if not check(floors):
        raise SystemExit('reachability check failed')


if __name__ == '__main__':
    main()
