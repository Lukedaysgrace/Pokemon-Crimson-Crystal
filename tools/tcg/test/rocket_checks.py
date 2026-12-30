#!/usr/bin/env python3
"""The Rocket Hideout's B4F: what is left of Team Rocket, playing cards.

    rocket_checks.py [--pictures DIR]

Walks up to everybody and everything, through the stairs and the lift, which lead to
two halves that don't meet. The card game itself is skipped, as in club_checks.py.
"""

import argparse
import re
import sys
from pathlib import Path

from club_checks import Clubs, Room, won
from crimson import ROOT, map_ids

MAP = 'ROCKET_HIDEOUT_B4F'
TURNED = {'LEFT': 8, 'RIGHT': 12}
LIFT, STAIRS = (24, 14), (19, 11)
GRUNTS = ['EVENT_BEAT_ROCKET_HIDEOUT_GRUNT_' + floor for floor in ('B1F', 'B2F', 'B3F')]


def event_numbers():
    table, number = {}, 0
    for line in (ROOT / 'constants/event_flags.asm').read_text().splitlines():
        skip = re.match(r'\s*const_skip\b\s*(\d*)', line)
        jump = re.match(r'\s*const_next\s+(\$?)(\w+)', line)
        name = re.match(r'\s*const (EVENT_\w+)', line)
        if skip:
            number += int(skip[1] or 1)
        elif jump:
            number = int(jump[2], 16 if jump[1] else 10)
        elif name:
            table[name[1]], number = number, number + 1
    return table


class Halves(Clubs):
    """Comes in by the stairs or the lift, whichever leads there."""
    def use(self, room, x, y, people=None, *args, **kwargs):
        shown = set(self.shown(room))
        beside = {(x + dx, y + dy) for dx, dy in ((0, 1), (0, -1), (1, 0), (-1, 0))}
        if self.at not in beside and room.path(self.at, beside, shown) is None:
            for door in (LIFT, STAIRS):
                if room.path(door, beside, shown) is not None:
                    self.warp(MAP, *door)
                    self.tick(60)
                    people = None
                    break
        return super().use(room, x, y, people, *args, **kwargs)


class Hideout(Room):
    def __init__(self):
        text = (ROOT / 'maps/RocketHideoutB4F.asm').read_text()
        self.constant, self.size, across = MAP, (30, 24), 15
        blocks = (ROOT / 'maps/RocketHideoutB4F.ablk').read_bytes()
        collision = re.findall(r'tilecoll (\w+), (\w+), (\w+), (\w+)',
                               (ROOT / 'data/tilesets/rocket_club_collision.asm').read_text())
        self.walls = {(x, y) for y in range(24) for x in range(30)
                      if collision[blocks[y // 2 * across + x // 2]][y % 2 * 2 + x % 2] in ('WALL', 'COUNTER')}
        self.warps = [(int(x), int(y), to) for x, y, to in
                      re.findall(r'warp_event\s+(\d+),\s+(\d+), (\w+)', text)]
        self.signs = [(int(x), int(y), s) for x, y, s in
                      re.findall(r'bg_event\s+(\d+),\s+(\d+), BGEVENT_READ, (\w+)', text)]
        objects = re.findall(r'object_event\s+(\d+),\s+(\d+), \w+, SPRITEMOVEDATA_STANDING_(\w+),.*'
                             r'OBJECTTYPE_(\w+), 0, (\w+), (\S+)', text)
        self.people = [(int(x), int(y), s, e) for x, y, _, _, s, e in objects]
        self.facing = [f for _, _, f, _, _, _ in objects]
        self.kinds = {k for *_, k, _, _ in objects}
        self.duelists = re.findall(r'(\w+Script):\n\tscall .Duel\n.*\n\tend\n\n.Duel:\n\tcard_duelist \w+, TCG_(\w+)_DECK',
                                   text)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--pictures')
    args = ap.parse_args()
    c, room, towns = Halves(), Hideout(), map_ids()

    def picture(name):
        if args.pictures:
            Path(args.pictures).mkdir(parents=True, exist_ok=True)
            c.pb.tick(1, True)
            c.pb.screen.image.convert('RGB').save(f'{args.pictures}/{name}.png')

    def facing(script):
        n = next(i for i, p in enumerate(room.people, 1) if p[2] == script)
        size = c.sym['wObject2Struct'][1] - c.sym['wObject1Struct'][1]
        return c.read('wObject1Direction', (c.read(f'wMap{n}ObjectStructID') - 1) * size) & 12

    c.check(room.kinds == {'SCRIPT'} and len(room.duelists) == 8, 'eight duelists, and nobody who battles')
    c.check(room.path(LIFT, {STAIRS}) is None, 'only the lift goes to its side')
    flags = event_numbers()
    c.warp(MAP, 24, 12)
    c.tick(60)
    c.press('up', 6, 40)
    c.check(c.at == (24, 12), 'the back room is locked')
    picture('locked')
    for flag in GRUNTS:
        c.script('setevent', (flags[flag],))
    c.warp(MAP, *LIFT)
    c.tick(60)
    picture('lift')

    c.check([c.talk(room, s) for s, _ in room.duelists] == [[]] * 8, 'nobody duels without a deck')
    c.special('CardStarterDeck', 0)
    c.warp(MAP, 24, 14)
    c.tick(60)

    c.win = False
    for script, deck in room.duelists:
        got = c.talk(room, script)
        want = TURNED[room.facing[[p[2] for p in room.people].index(script)]]
        c.check(got == [deck] and facing(script) == want, f'{script}: lost to {deck}, and turns back')
        c.check(c.talk(room, script, 'b') == [], f'{script}: no thanks')
        picture(script)
    c.win = True
    for script, deck in room.duelists:
        got = c.talk(room, script)
        packs = set(got[1].split()[1:]) if len(got) > 1 else ()
        c.check(won(c, got, deck) and packs <= {'6', '7'}, f'{script}: beaten, {got[1:]}')
        c.check(won(c, c.talk(room, script), deck, False), f'{script}: again')
    for _, _, script, _ in room.people:
        if script not in dict(room.duelists):
            c.check(c.talk(room, script) == [], f'{script} talks')
    for x, y, script in room.signs:
        if script == 'RocketClubBackRoomDoor':
            continue  # open by now: nothing to read
        c.check(c.use(room, x, y) == [], f'{script} at {(x, y)}')
    picture('signs')

    for goal, last, to in (((19, 11), 'up', 'ROCKET_HIDEOUT_B3F'), ((24, 14), 'down', 'ROCKET_HIDEOUT_ELEVATOR'),
                           ((25, 14), 'down', 'ROCKET_HIDEOUT_ELEVATOR')):
        c.warp(MAP, *((18, 8) if last == 'up' else (22, 13)))
        c.tick(40)
        c.walk(room.path(c.at, {goal}, set(c.shown(room))))
        for _ in range(3):
            c.press(last, 8, 14)
            for _ in range(200):
                c.tick()
                if c.free_to_walk and c.map != towns[MAP]:
                    break
            if c.map != towns[MAP]:
                break
        c.tick(60)
        c.check(c.map == towns[to], f'{goal} {last} to {to}')
    c.close()
    print('%d failures' % c.failures)
    sys.exit(bool(c.failures))


if __name__ == '__main__':
    main()
