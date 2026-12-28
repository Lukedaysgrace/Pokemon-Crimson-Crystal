#!/usr/bin/env python3
"""The card clubs' doors in the towns.

    town_checks.py [--before COMMIT] [--pictures DIR]

Walks from every town's Pokemon Center to the clubs' doors, in, and out again. With
--before (a commit from before the buildings), also makes sure that whatever could be
reached on foot in the towns then can still be reached.
"""

import argparse
import re
import subprocess
import sys
from collections import deque
from pathlib import Path

from club_checks import STEPS, Clubs, map_ids
from crimson import ROOT

sys.path.insert(0, str(ROOT / 'tools/tcg'))
import towns  # noqa: E402

BLOCKED = {'WALL', 'COUNTER', 'WATER', 'BUOY', 'HEADBUTT_TREE', 'CUT_TREE', 'WHIRLPOOL', 'WATERFALL', 'PC',
           'BOOKSHELF', 'WINDOW', 'TV', 'TOWN_MAP', 'MART_SHELF', 'RADIO', 'INCENSE_BURNER', '07'}
LEDGES = {'HOP_DOWN': 'down', 'HOP_LEFT': 'left', 'HOP_RIGHT': 'right', 'HOP_DOWN_LEFT': 'down', 'HOP_DOWN_RIGHT': 'down'}


class Town:
    def __init__(self, name, commit=None):
        def read(path, binary=False):
            if commit:
                data = subprocess.run(['git', 'show', f'{commit}:{path}'], cwd=ROOT, capture_output=True, check=True).stdout
            else:
                data = (ROOT / path).read_bytes()
            return data if binary else data.decode()
        self.name, self.constant = name, re.sub(r'(?<=[a-z])(?=[A-Z])', '_', name).upper().replace('POKECENTER1', 'POKECENTER_1')
        tileset = re.search(rf'map {name}, TILESET_(\w+)', read('data/maps/maps.asm'))[1].lower()
        size = re.search(rf'map_const {self.constant},\s*(\d+),\s*(\d+)', read('constants/map_constants.asm'))
        width, height = int(size[1]), int(size[2])
        blocks = read(f'maps/{name}.ablk', True)
        collision = re.findall(r'tilecoll (\w+), (\w+), (\w+), (\w+)', read(f'data/tilesets/{tileset}_collision.asm'))
        self.tiles = {(x, y): collision[blocks[y // 2 * width + x // 2]][y % 2 * 2 + x % 2]
                      for y in range(height * 2) for x in range(width * 2)}
        self.size = width * 2, height * 2
        text = read(f'maps/{name}.asm')
        self.warps = [(int(x), int(y), to) for x, y, to in re.findall(r'warp_event\s+(\d+),\s+(\d+), (\w+)', text)]
        self.people = {(int(x), int(y)) for x, y in re.findall(r'object_event\s+(\d+),\s+(\d+),', text)}
        self.signs = {(int(x), int(y)) for x, y in re.findall(r'bg_event\s+(\d+),\s+(\d+),', text)}
        self.scenes = {(int(x), int(y)) for x, y in re.findall(r'coord_event\s+(\d+),\s+(\d+),', text)}

    def reach(self, start, avoid=(), goal=None):
        """Every step that can be walked to from start, doors included; or the way to goal."""
        doors = {(x, y) for x, y, _ in self.warps}
        come_from, queue = {start: None}, deque([start])
        while queue:
            at = queue.popleft()
            if at == goal:
                way = []
                while come_from[at]:
                    at, button = come_from[at]
                    way.append(button)
                return way[::-1]
            if at in doors and at != start:
                continue
            for button, (dx, dy) in STEPS.items():
                to = at[0] + dx, at[1] + dy
                tile = self.tiles.get(to)
                # the top of a ledge is ground, but its own direction jumps off it
                if (tile is None or to in come_from or tile in BLOCKED or to in avoid
                        or LEDGES.get(self.tiles.get(at)) == button):
                    continue
                come_from[to] = at, button
                queue.append(to)
        return None if goal else set(come_from)


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument('--before')
    ap.add_argument('--pictures', type=Path)
    args = ap.parse_args()
    c = Clubs()
    ids = map_ids()
    places = {name: [(2 * x + 1, 2 * y + 1) for club, (x, y), *_ in buildings if club not in towns.MOVED]
              for name, buildings in towns.TOWNS.items()}
    for name, doors in towns.MOVED.values():
        places[name] = [*places.get(name, ()), *doors]
    places[towns.DOME_MAP] = towns.DOME_DOORS
    for name, doors in places.items():
        town = Town(name)
        center = next(((x, y) for x, y, to in town.warps if 'POKECENTER_1F' in to), None)
        if center is None:
            center = town.warps[1][:2]
        front = center[0], center[1] + 1

        if args.before:
            old = Town(name, args.before)
            changed = {at for at in old.tiles if old.tiles[at] != town.tiles[at]}
            was, now = old.reach(front), town.reach(front)
            lost = sorted(at for at in was - now if at not in changed or old.tiles[at] in ('DOOR', 'GRASS'))
            c.check(not lost and {w[:2] for w in old.warps if w[:2] in was} <= now,
                    f'{name}: of {len(was)} steps, only the buildings\' own {len(was - now)} are gone {lost[:6]}')
            hit = [at for at in old.people | old.signs if at in changed]
            c.check(not hit, f'{name}: nobody and no sign where the buildings are {hit}')

        for door in doors:
            to = next(t for x, y, t in town.warps if (x, y) == door)
            c.check(town.tiles[door] == 'DOOR', f'{name}: {door} is a door')
            c.check({(door[0] - 1, door[1]), (door[0] + 1, door[1])} & town.signs, f'{name}: the sign beside it')
            c.warp(town.constant, *front)
            c.tick(60)
            for attempt in range(8):  # people walk around
                around = set()
                for n in range(1, 17):
                    if (f'wMap{n}ObjectXCoord') in c.sym and c.read(f'wMap{n}ObjectSprite'):
                        around.add((c.read(f'wMap{n}ObjectXCoord') - 4, c.read(f'wMap{n}ObjectYCoord') - 4))
                way = town.reach(c.at, (around | town.scenes) - {c.at}, door)
                if way is None:
                    c.tick(60)
                    continue
                try:
                    c.walk(way[:-1])
                    break
                except RuntimeError:
                    c.tick(30)
            c.tick(40)
            # picture() advances one frame. Keep NPC movement identical with or without --pictures.
            exterior = c.picture()
            if args.pictures:
                args.pictures.mkdir(exist_ok=True, parents=True)
                exterior.save(args.pictures / f'{name}_{door[0]}.png')
            c.press('up', 10, 14)
            for _ in range(200):
                c.tick()
                if c.free_to_walk and c.map != ids[town.constant]:
                    break
            inside = c.map == ids[to]
            c.tick(40)
            interior = c.picture()
            if args.pictures:
                interior.save(args.pictures / f'{name}_{door[0]}_in.png')
            c.press('down', 10, 14)
            for _ in range(250):
                c.tick()
                if c.free_to_walk and c.map == ids[town.constant]:
                    break
            c.tick(60)
            outside = c.map == ids[town.constant] and c.at == (door[0], door[1] + 1)
            c.check(inside and outside, f'{name}: from the Pokemon Center into {to} and out again (at {c.at})')
    c.close()
    print('%d failures' % c.failures)
    return bool(c.failures)


if __name__ == '__main__':
    sys.exit(main())
