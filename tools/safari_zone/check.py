#!/usr/bin/env python3
"""Walk the SAFARI ZONE maps (on foot, surfing and hopping ledges) and check
that every item, sign and warp can be reached, and that nowhere you can get
to strands you (you can always walk back to the entrance)."""
import os, re
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
coll = [re.findall(r'[A-Z_0-9]+', l.split('tilecoll')[1].split(';')[0])
        for l in open(os.path.join(ROOT, 'data/tilesets/johto_collision.asm')) if l.strip().startswith('tilecoll')]
WALK = {'FLOOR', 'TALL_GRASS', 'LONG_GRASS', 'PUDDLE', 'ICE', 'WARP_CARPET_DOWN', 'WARP_CARPET_UP', 'UP_WALL'}
HOP = {'HOP_DOWN': (0, 1), 'HOP_LEFT': (-1, 0), 'HOP_RIGHT': (1, 0), 'HOP_DOWN_LEFT': (0, 1), 'HOP_DOWN_RIGHT': (0, 1)}
MAPS = {'SafariZone': 28, 'SafariZoneNorth': 28}

def tiles(name):
    w = MAPS[name]
    d = open(os.path.join(ROOT, 'maps/%s.ablk' % name), 'rb').read()
    T = [[None] * (w * 2) for _ in range(len(d) // w * 2)]
    for i, b in enumerate(d):
        for q in range(4):
            T[(i // w) * 2 + q // 2][(i % w) * 2 + q % 2] = coll[b][q]
    return T

def moves(T, x, y):
    H, W = len(T), len(T[0])
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        nx, ny = x + dx, y + dy
        if not (0 <= nx < W and 0 <= ny < H):
            continue
        c = T[ny][nx]
        here = T[y][x]
        if here in HOP and HOP[here] == (dx, dy):
            # standing on a ledge tile: jump over the next tile
            jx, jy = x + 2 * dx, y + 2 * dy
            if 0 <= jx < W and 0 <= jy < H and (T[jy][jx] in WALK or T[jy][jx] in HOP):
                yield jx, jy
            continue
        if c in HOP:
            yield nx, ny
            continue
        if c == 'UP_WALL' and dy == 1:
            continue
        if T[y][x] == 'UP_WALL' and dy == -1:
            continue
        if c in WALK or c == 'WATER':
            yield nx, ny

def reach(T, start):
    seen = {start}; todo = [start]
    while todo:
        p = todo.pop()
        for q in moves(T, *p):
            if q not in seen:
                seen.add(q); todo.append(q)
    return seen

def check(name, start):
    T = tiles(name)
    r = reach(T, start)
    stuck = [p for p in r if start not in reach(T, p)] if len(r) < 4000 else []
    src = open(os.path.join(ROOT, 'maps/%s.asm' % name)).read()
    bad = []
    for m in re.finditer(r'(warp|bg|object)_event\s+(\d+),\s*(\d+),\s*([^\n]*)', src):
        kind, x, y, rest = m.group(1), int(m.group(2)), int(m.group(3)), m.group(4)
        adj = any((x + dx, y + dy) in r for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        ok = (x, y) in r if kind in ('warp', 'object') else adj
        if not ok:
            bad.append((kind, x, y, T[y][x], rest.split(',')[-1].strip()))
    print('%s: %d tiles reachable, %d strand you, %d unreachable events' % (name, len(r), len(stuck), len(bad)))
    for b in bad: print('   UNREACHABLE', b)
    for p in sorted(stuck)[:20]: print('   STRANDED at', p)
    return not bad and not stuck

if __name__ == '__main__':
    ok = check('SafariZone', (27, 47)) & check('SafariZoneNorth', (27, 43))
    raise SystemExit(0 if ok else 1)
