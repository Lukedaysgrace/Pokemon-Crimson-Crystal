#!/usr/bin/env python3
"""Walk through the card clubs and talk to everybody.

    club_checks.py [--pictures DIR]

The player really walks, with a Pokemon behind, through every door and up to every
person. The card game itself is skipped: the test says who wins and notes what the
scripts asked for. (swap_checks.py, lockstep.py and staged.py are about the duels.)
"""

import argparse
import re
import sys
from collections import deque
from pathlib import Path

from collection_checks import Player
from crimson import ROOT, map_ids

CLUBS = {
    'ROCK': ('HARD_POKEMON', 'EXCAVATION', 'BLISTERING_POKEMON', 'ROCK_CRUSHER'),
    'GRASS': ('ETCETERA', 'FLOWER_GARDEN', 'KALEIDOSCOPE', 'FLOWER_POWER'),
    'LIGHTNING': ('PIKACHU', 'BOOM_BOOM_SELFDESTRUCT', 'POWER_GENERATOR', 'ZAPPING_SELFDESTRUCT'),
    'PSYCHIC': ('GHOST', 'NAP_TIME', 'STRANGE_POWER', 'STRANGE_PSYSHOCK'),
    'WATER': ('WATERFRONT_POKEMON', 'LONELY_FRIENDS', 'SOUND_OF_THE_WAVES', 'GO_GO_RAIN_DANCE'),
    'FIGHTING': ('MUSCLES_FOR_BRAINS', 'HEATED_BATTLE', 'LOVE_TO_BATTLE', 'FIRST_STRIKE'),
    'SCIENCE': ('FLYIN_POKEMON', 'LOVELY_NIDORAN', 'POISON', 'WONDERS_OF_SCIENCE'),
    'FIRE': ('ANGER', 'FLAMETHROWER', 'RESHUFFLE', 'FIRE_CHARGE'),
}
STEPS = {'up': (0, -1), 'down': (0, 1), 'left': (-1, 0), 'right': (1, 0)}


def constants():
    """The plain numbers in constants/tcg_constants.asm."""
    table, value = {}, 0
    for line in (ROOT / 'constants/tcg_constants.asm').read_text().splitlines():
        if re.match(r'\tconst_def\b', line):
            value = 0
        match = re.match(r'\tconst (\w+)', line)
        if match:
            table[match[1]], value = value, value + 1
        match = re.match(r'(?:DEF )?(\w+)\s+EQU (\$?)(\w+)\s*(;.*)?$', line)
        if match and re.fullmatch(r'[0-9a-f]+', match[3]):
            table[match[1]] = int(match[3], 16 if match[2] else 10)
    return table


class Room:
    """One map, from its source."""
    names = {re.sub(r'(?<=[a-z])(?=[A-Z])', '_', p.stem).upper(): p.stem
             for p in (ROOT / 'maps').glob('Tcg*.asm')}

    def __init__(self, constant):
        self.constant, name = constant, self.names[constant]
        text = (ROOT / f'maps/{name}.asm').read_text()
        line = re.search(rf'map_const {constant},\s*(\d+),\s*(\d+)',
                         (ROOT / 'constants/map_constants.asm').read_text())
        across, down = int(line[1]), int(line[2])
        tileset = re.search(rf'map {name}, TILESET_TCG_(\w+)', (ROOT / 'data/maps/maps.asm').read_text())[1]
        blocks = (ROOT / f'maps/{name}.ablk').read_bytes()
        collision = re.findall(r'tilecoll (\w+), (\w+), (\w+), (\w+)',
                               (ROOT / f'data/tilesets/tcg_{tileset.lower()}_collision.asm').read_text())
        self.walls = {(x, y) for y in range(down * 2) for x in range(across * 2)
                      if collision[blocks[y // 2 * across + x // 2]][y % 2 * 2 + x % 2] in ('WALL', 'COUNTER')}
        self.size = across * 2, down * 2
        self.warps = [(int(x), int(y), to) for x, y, to in
                      re.findall(r'warp_event\s+(\d+),\s+(\d+), (\w+)', text)]
        self.signs = [(int(x), int(y), s) for x, y, s in
                      re.findall(r'bg_event\s+(\d+),\s+(\d+), BGEVENT_READ, (\w+)', text)]
        self.people = [(int(x), int(y), s, e) for x, y, s, e in
                       re.findall(r'object_event\s+(\d+),\s+(\d+),.*OBJECTTYPE_SCRIPT, 0, (\w+), (\S+)', text)]

    def path(self, start, goals, blocked=()):
        """Buttons from start to one of the goals, around people and doors."""
        doors = {(x, y) for x, y, _ in self.warps} - set(goals)
        come_from, queue = {start: None}, deque([start])
        while queue:
            at = queue.popleft()
            if at in goals:
                buttons = []
                while come_from[at]:
                    at, button = come_from[at]
                    buttons.append(button)
                return buttons[::-1]
            for button, (dx, dy) in STEPS.items():
                to = at[0] + dx, at[1] + dy
                if (to in come_from or to in self.walls or to in blocked or to in doors
                        or not (0 <= to[0] < self.size[0] and 0 <= to[1] < self.size[1])):
                    continue
                come_from[to] = at, button
                queue.append(to)
        return None


class Clubs(Player):
    def __init__(self):
        super().__init__()
        self.new_game()
        self.script('givepoke', (155,), 20, 0, 0)
        self.write('wFollowerState', 1)
        self.prepare()

    def prepare(self):
        self.numbers = constants()
        self.decks = {v: k[4:-5] for k, v in self.numbers.items() if re.fullmatch(r'TCG_\w+_DECK', k)
                      and k not in ('TCG_PLAYERS_OWN_DECK', 'TCG_LOAN_DECK')}
        self.modes = {v: k[9:] for k, v in self.numbers.items() if k.startswith('TCG_MODE_')}
        text = (ROOT / 'constants/tcg_constants.asm').read_text()
        self.cards_by_number = {int(number) + (0x100 if new else 0): name for new, name, number
                                in re.findall(r'^(?:DEF )?TCG_(NEW_)?CARD_(\w+)\s+EQU (\d+)', text, re.M)}
        # the card that a deck gives, once
        text = (ROOT / 'data/tcg/rewards.asm').read_text()
        self.promos = {deck: '+' + card for card, deck in re.findall(r'TCG_NEW_CARD_(\w+) ; (\w+)_DECK', text)}
        self.win = True
        self.asked = []
        self.ret = next(a for a in range(0x150, 0x4000) if self.mem[a] == 0xC9)
        self.skipping = False
        self.hook('EnterTCG', lambda: self.on_enter(), tcg=True)
        self.failures = 0

    def on_enter(self):
        if not self.skipping:
            return
        read = lambda name, i=0: self.mem[self.tcg_sym[name][1] + i]
        mode = self.modes[read('wTCGMode')]
        if mode == 'DUEL':
            self.asked.append(self.decks[read('wTCGOpponentDeckID')])
        elif mode in ('CARDS', 'NEW_CARDS'):
            card = read('wTCGRewards') + (0x100 if mode == 'NEW_CARDS' else 0)
            self.asked.append('+' + self.cards_by_number[card])
            self.mem[7, 0xB800 + card] = self.mem[7, 0xB800 + card] % 0x80 + 1
        else:
            self.asked.append(mode + ''.join(' %d' % read('wTCGRewards', i) for i in range(4)
                                             if read('wTCGRewards', i) != 0xFF))
        self.pb.register_file.A = 0 if self.win else 1
        self.pb.register_file.PC = self.ret

    @property
    def party(self):
        return [self.read('wPartyCount', n) for n in range(7)], [self.read('wPartyMon1', n) for n in range(48)]

    def check(self, condition, label):
        if not condition:
            self.failures += 1
        print('ok  ' if condition else 'FAIL', label, flush=True)

    # walking ------------------------------------------------------------------

    @property
    def at(self):
        return self.read('wXCoord'), self.read('wYCoord')

    @property
    def map(self):
        return self.read('wMapGroup'), self.read('wMapNumber')

    def walk(self, buttons):
        for button in buttons:
            x, y = self.at
            want, here = (x + STEPS[button][0], y + STEPS[button][1]), self.map
            for _ in range(4):
                self.press(button, 6, 14)
                for _ in range(120):
                    if self.free_to_walk and self.read('wPlayerStepDirection') == 0xFF:
                        break
                    self.tick()
                if self.at == want or self.map != here:
                    break
            else:
                raise RuntimeError(f'could not walk {button} from {(x, y)} in {here}')
            if self.map != here:
                return

    def shown(self, room):
        """Where people are: (x, y) -> script."""
        out = {}
        for n, (x, y, script, event) in enumerate(room.people, 1):
            hidden = event != '-1' and self.read('wEventFlags') >> int(event[-1]) - 1 & 1
            if not hidden:
                struct = self.read(f'wMap{n}ObjectStructID')
                where = (f'wMap{n}ObjectXCoord', f'wMap{n}ObjectYCoord') if struct == 0xFF else (
                    f'wObject{struct}StandingMapX', f'wObject{struct}StandingMapY')
                out[self.read(where[0]) - 4, self.read(where[1]) - 4] = script
        return out

    def talk(self, room, script, answer='a', limit=600):
        """Walk up to somebody and talk. Returns what the card game was asked for."""
        people = self.shown(room)
        x, y = next((at for at, name in people.items() if name == script), (None, None))
        if x is None:
            return None
        return self.use(room, x, y, set(people), answer, limit)

    def use(self, room, x, y, people=None, answer='a', limit=600):
        if people is None:
            people = set(self.shown(room))
        beside = {(x - dx, y - dy): button for button, (dx, dy) in STEPS.items()}
        if self.at not in beside:
            way = room.path(self.at, set(beside), people)
            if way is None:
                if script_optional(room, x, y):
                    return []
                raise RuntimeError(f'nobody can get to {(x, y)} in {room.constant} from {self.at}')
            self.walk(way)
        self.press(beside[self.at], 2, 14)
        for _ in range(30):
            self.tick()
        self.asked = []
        self.skipping = True
        self.press('a', 4, 10)
        started = not self.free_to_walk
        self.mash(answer, limit * 4)
        self.skipping = False
        self.tick(20)
        if not started:
            raise RuntimeError(f'nothing happened at {(x, y)} in {room.constant} (player at {self.at})')
        return self.asked

    @property
    def screen(self):
        """The text on the screen, without knowing the whole character set."""
        out = ''
        for n in range(20 * 18):
            tile = self.read('wTileMap', n)
            out += (chr(tile - 0x80 + 65) if 0x80 <= tile < 0x9A else chr(tile - 0xA0 + 97)
                    if 0xA0 <= tile < 0xBA else '?' if tile == 0xE6 else ' ')
        return ' '.join(out.split())

    def mash(self, answer, limit):
        """Press buttons until the script is over, but B if it is about changing decks."""
        presses = 0
        while not self.free_to_walk:
            button = answer[min(presses, len(answer) - 1)]
            text = self.screen
            if 'YES NO your deck' in text or 'hange your deck' in text or 'ROD Would you' in text or 'decks ready' in text:
                button = 'b'
            self.press(button, 3, 1)
            for _ in range(24):  # long enough for a box to close, or A would start it again
                if self.free_to_walk:
                    break
                self.tick()
            presses += 1
            if presses > limit:
                raise RuntimeError(f'it never ended: {text}, {self.asked}')

    # progress -----------------------------------------------------------------

    def progress(self, offset):
        return self.mem[7, self.tcg_sym['sCrimsonProgress'][1] + offset]

    def set_progress(self, offset, value):
        self.mem[7, self.tcg_sym['sCrimsonProgress'][1] + offset] = value

    def beaten(self, deck, value=True):
        number = self.numbers[f'TCG_{deck}_DECK']
        old = self.progress(number // 8)
        self.set_progress(number // 8, old | 1 << number % 8 if value else old & ~(1 << number % 8))

    def event(self, name, value=True):
        number = self.numbers['CARD_EVENT_' + name]
        old = self.progress(8 + number // 8)
        self.set_progress(8 + number // 8, old | 1 << number % 8 if value else old & ~(1 << number % 8))


def script_optional(room, x, y):
    """The host of the Challenge Hall can only be reached during a cup."""
    return room.constant == 'TCG_CHALLENGE_HALL' and (x, y) == (8, 2)


def doors(c):
    """Every warp between the clubs' maps leads to its counterpart and back."""
    towns = map_ids()
    for constant in Room.names:
        room = Room(constant)
        for number, (x, y, to) in enumerate(room.warps):
            if (x, y) in room.walls or 'DOME' in constant and y == 1:
                continue  # opened by a script
            start = next((x + dx, y + dy) for dx, dy in STEPS.values()
                         if (x + dx, y + dy) not in room.walls and 0 <= x + dx < room.size[0]
                         and 0 <= y + dy < room.size[1]
                         and (x + dx, y + dy) not in [(a, b) for a, b, _ in room.warps])
            c.warp(constant, *start)
            c.tick(40)
            button = next(b for b, (dx, dy) in STEPS.items() if (start[0] + dx, start[1] + dy) == (x, y))
            for _ in range(3):
                c.press(button, 8, 14)
                for _ in range(200):
                    c.tick()
                    if c.free_to_walk and c.map != towns[constant]:
                        break
                if c.map != towns[constant]:
                    break
            c.tick(60)
            if to not in towns:  # TCG_*_TOWN: constants/tcg_constants.asm says which it is
                to = re.search(rf'card_club_town {to[4:-5]}, (\w+),', (ROOT / 'constants/tcg_constants.asm').read_text())[1]
            want = towns[to]
            there = Room(to) if to in Room.names else None
            ok = c.map == want
            if ok and there:
                ok = c.at not in there.walls and any(abs(a - c.at[0]) + abs(b - c.at[1]) <= 2 and t == constant
                                                     for a, b, t in there.warps)
            if number % 2 == 0 or not ok:
                c.check(ok, f'door at {(x, y)} of {constant} to {to}: at {c.at}')


def enter(c, constant):
    x, y = {'TCG_MASON_LABORATORY': (7, 13), 'TCG_DECK_MACHINE_ROOM': (1, 5), 'TCG_CHALLENGE_HALL': (7, 14),
            'TCG_POKEMON_DOME_ENTRANCE': (7, 7), 'TCG_POKEMON_DOME': (7, 13), 'TCG_HALL_OF_HONOR': (5, 10),
            'TCG_FIGHTING_CLUB': (5, 10), 'TCG_PSYCHIC_CLUB': (6, 12)}.get(
                constant, (4, 7) if constant.endswith('ENTRANCE') else (6, 13))
    c.warp(constant, x, y)
    c.tick(40)
    return Room(constant)


def won(c, got, deck, first=True):
    """Whether that was a win against a deck, with its packs and, the first time, its card."""
    card = [c.promos[deck]] if first and deck in c.promos else []
    return got[0] == deck and len(got) == 2 + len(card) and got[1].startswith('BOOSTERS') and got[2:] == card


def club(c, name):
    members, master = CLUBS[name][:3], CLUBS[name][3]
    constant = f'TCG_{name}_CLUB'
    room = enter(c, constant)
    scripts = [s for _, _, s, _ in room.people]
    c.win = False
    c.check(c.talk(room, scripts[3]) == [], f'{name}: the Master is not to be had yet')
    c.check([c.talk(room, s) for s in scripts[:3]] == [[m] for m in members], f'{name}: lost to all members')
    c.check(c.talk(room, scripts[0], 'b') == [], f'{name}: no thanks')
    c.check(c.talk(room, scripts[3]) == [], f'{name}: the Master still not')
    c.win = True
    for number, (script, deck) in enumerate(zip(scripts[:3], members)):
        got = c.talk(room, script)
        c.check(won(c, got, deck), f'{name}: beat {script[3:-6]}: {got}')
        if number == 0:
            c.check(c.talk(room, scripts[3]) == [], f'{name}: the Master after 1 win')
        if number == 1:  # any two members will do
            c.win = False
            for pair in ((0, 1), (0, 2), (1, 2)):
                for k, member in enumerate(members):
                    c.beaten(member, k in pair)
                c.check(c.talk(room, scripts[3]) == [master], f'{name}: the Master after beating {pair}')
            for k, member in enumerate(members):
                c.beaten(member, k == 2)
            c.check(c.talk(room, scripts[3]) == [], f'{name}: the Master after only the last member')
            for k, member in enumerate(members):
                c.beaten(member, k < 2)
            c.win = True
    c.win = False
    c.check(c.talk(room, scripts[3]) == [master], f'{name}: lost to the Master')
    c.win = True
    for times in ('', ' again'):
        got = c.talk(room, scripts[3])
        c.check(won(c, got, master, not times),
                f'{name}: beat the Master{times}: {got}')
    got = c.talk(room, scripts[1])
    c.check(len(got) == 2, f'{name}: a member again: {got}')


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument('--pictures', type=Path)
    ap.add_argument('--only', nargs='*')
    args = ap.parse_args()
    c = Clubs()
    wanted = lambda name: not args.only or name in args.only

    if wanted('doors'):
        doors(c)

    if wanted('empty'):
        # without any cards: nobody duels, and nothing breaks
        for constant in Room.names:
            if constant in ('TCG_POKEMON_DOME', 'TCG_HALL_OF_HONOR'):  # not that far yet
                continue
            room = enter(c, constant)
            for script in [s for _, _, s, _ in room.people if s not in ('TcgMasonScript', 'TcgSamScript')]:
                asked = c.talk(room, script)
                if asked:
                    c.check(False, f'{script} without cards: {asked}')
            seen = set()
            for x, y, script in room.signs:
                if script not in seen:
                    seen.add(script)
                    if c.use(room, x, y):
                        c.check(False, f'{script} without cards: {c.asked}')
        c.check(True, 'talked to everybody without any cards')

    # Dr. Mason
    room = enter(c, 'TCG_MASON_LABORATORY')
    c.check(c.talk(room, 'TcgSamScript') == [], 'Sam without cards')
    c.check(c.talk(room, 'TcgMasonScript', 'ab') == [], 'Dr. Mason: no thanks')
    c.write('wNumKeyItems', 0)
    c.write('wKeyItems', 0xFF)
    c.check(c.talk(room, 'TcgMasonScript') == ['STARTER_DECK 0'], f'Dr. Mason: a starter deck {c.asked}')
    c.skipping = False
    c.special('CardStarterDeck', 0)  # what was skipped
    c.check(c.talk(room, 'TcgMasonScript') == [], 'Dr. Mason: advice')
    c.check(c.talk(room, 'TcgSamScript') == ['SAMS_PRACTICE'], f'Sam: practice {c.asked}')
    c.state = c.save_state()

    for name in CLUBS:
        if wanted(name.lower()) or wanted('clubs'):
            club(c, name)
    if wanted('rest') or wanted('dome'):
        rest(c, args)
    c.close()
    print('%d failures' % c.failures)
    return bool(c.failures)


def rest(c, args):
    medals = [club[3] for club in CLUBS.values()]
    masters = lambda n: [c.beaten(deck, k < n) for k, deck in enumerate(medals)]

    def picture(name):
        if args.pictures:
            args.pictures.mkdir(exist_ok=True, parents=True)
            c.picture().save(args.pictures / f'{name}.png')

    def ronald(club='ROCK'):
        """What happens when Ronald is met in a club's entrance, or None."""
        room = enter(c, f'TCG_{club}_CLUB_ENTRANCE')
        name = next(s for *_, s, _ in room.people if s.endswith('RonaldScript'))
        got = c.talk(room, name)
        if got is not None:
            c.check(name not in c.shown(room).values(), 'Ronald has left')
        return got

    def person(constant, script, *answer):
        return c.talk(enter(c, constant), script, *answer)

    if args.only == ['dome']:
        c.event('MET_RONALD')
        for deck in ('IM_RONALD', 'POWERFUL_RONALD'):
            c.beaten(deck)
        return cups_and_dome(c, args, picture, masters, person, ronald)
    masters(0)
    for deck in ('IM_RONALD', 'POWERFUL_RONALD'):
        c.beaten(deck, False)
    c.check(ronald() == [], 'Ronald: first meeting')
    c.check(ronald() is None, 'Ronald: not twice')
    masters(2)
    c.win = False
    c.check(ronald('GRASS') == ['IM_RONALD'], f'Ronald: lost {c.asked}')
    c.win = True
    got = ronald('WATER')
    c.check(got == ['IM_RONALD', '+JIGGLYPUFF_LV12'], f'Ronald: won {got}')
    c.check(ronald() is None, 'Ronald: gone until there are 5 medals')
    masters(5)
    got = ronald('FIRE')
    c.check(got == ['POWERFUL_RONALD', '+SUPER_ENERGY_RETRIEVAL'], f'Ronald: won again {got}')
    c.check(ronald() is None, 'Ronald: gone until the Dome')

    # Dr. Mason's packs for medals; Aaron; the machines
    room = enter(c, 'TCG_MASON_LABORATORY')
    got = [c.talk(room, 'TcgMasonScript') for _ in range(3)]
    c.check([len(g) for g in got] == [3, 3, 0], f'Dr. Mason: packs for 5 medals {got}')
    got = c.talk(room, 'TcgTech1Script')
    c.check(got in ([], ['BOOSTERS 0']), f'an assistant with Energy cards {got}')
    room = enter(c, 'TCG_DECK_MACHINE_ROOM')
    got = c.talk(room, 'TcgAaronScript')
    c.check(got == ['LIGHTNING_AND_FIRE', 'BOOSTERS 0'], f'Aaron: {got}')
    works = {}
    for x, y, script in room.signs:
        works.setdefault(script, c.use(room, x, y))
    c.check([bool(v) for v in works.values()].count(True) == 6, f'5 medals and the plain machine: {works}')

    # trades
    def has(name, number):
        c.mem[7, 0xB800 + c.numbers['TCG_CARD_' + name]] = number

    for constant, script, trades in (
            ('TCG_ROCK_CLUB_ENTRANCE', 'TcgIshiharaScript', (
                ('CLEFABLE', 'SURFING_PIKACHU_LV13'), ('DITTO', 'FLYING_PIKACHU'),
                ('CHANSEY', 'SURFING_PIKACHU_ALT_LV13'))),
            ('TCG_GRASS_CLUB_ENTRANCE', 'TcgOddishLassScript', (
                ('ODDISH', 'VILEPLUME'), ('CLEFAIRY', 'PIKACHU_LV16'), ('CHARIZARD', 'BLASTOISE'))),
            ('TCG_LIGHTNING_CLUB_ENTRANCE', 'TcgElectabuzzChapScript', (('ELECTABUZZ_LV35', 'ELECTABUZZ_LV20'),)),
            ('TCG_WATER_CLUB_ENTRANCE', 'TcgLaprasGalScript', (('LAPRAS', 'ARCANINE_LV34'),))):
        for give, receive in trades:
            card = 0xB800 + c.numbers['TCG_CARD_' + give]
            deck = c.tcg_sym['sDeck2Cards'][1] + 30
            c.mem[7, card] = 0x80
            c.check(person(constant, script) == [], f'{give}: has none')
            c.mem[7, deck] = c.numbers['TCG_CARD_' + give]
            c.check(person(constant, script) == [] and c.mem[7, card] == 0x80, f'{give}: only in a deck')
            c.mem[7, deck] = 0
            has(give, 2)
            c.check(person(constant, script, 'b') == [] and c.mem[7, card] == 2, f'{give}: no thanks')
            got = person(constant, script)
            c.check(got == ['+' + receive] and c.mem[7, card] == 1, f'{give} for {got}')
        c.check(person(constant, script) == [], f'{script}: wants nothing more')
    for number, card in enumerate(('GRAVELER', 'OMASTAR', 'PARASECT', 'RAPIDASH', 'WEEZING')):
        has(card, 0)
        c.check(person('TCG_FIGHTING_CLUB_ENTRANCE', 'TcgCollectorScript') == [], f'the collector: no {card}')
        has(card, 1)
        got = person('TCG_FIGHTING_CLUB_ENTRANCE', 'TcgCollectorScript')
        c.check(got == (['+PIKACHU_ALT_LV16'] if number == 4 else [])
                and c.mem[7, 0xB800 + c.numbers['TCG_CARD_' + card]] == 0, f'the collector: {card} for {got}')
    c.check(person('TCG_FIGHTING_CLUB_ENTRANCE', 'TcgCollectorScript') == [], 'the collector is happy')
    got = person('TCG_PSYCHIC_CLUB_ENTRANCE', 'TcgMewtwoPappyScript')
    c.check(got == ['+MEWTWO_ALT_LV60'], f'the old man: {got}')
    c.check(person('TCG_PSYCHIC_CLUB_ENTRANCE', 'TcgMewtwoPappyScript') == [], 'the old man: only once')
    has('GRASS_ENERGY', 3)
    has('DOUBLE_COLORLESS_ENERGY', 2)
    got = person('TCG_FIRE_CLUB_ENTRANCE', 'TcgEnergyLadScript')
    c.check(got == ['+SLOWPOKE_LV9'] and not any(n % 0x80 for n in c.block(7, 0xB801, 0xB807)), f'Energy for {got}')
    c.check(person('TCG_FIRE_CLUB_ENTRANCE', 'TcgEnergyLadScript') == [], 'Energy: only once')

    # Imakuni? turns up sooner or later
    wins, visits = [], 0
    while len(wins) < 6 and visits < 200:
        visits += 1
        room = enter(c, 'TCG_SCIENCE_CLUB_ENTRANCE')
        got = c.talk(room, 'TcgScienceClubEntranceImakuniScript')
        if got is not None:
            wins.append(got)
            if len(wins) == 1:
                picture('imakuni')
    c.check([w[-1] for w in wins] == ['+IMAKUNI', '+COMPUTER_ERROR', '+IMAKUNI', 'BOOSTERS 5 3 7', 'BOOSTERS 5 3 7', '+IMAKUNI'],
            f'Imakuni? in {visits} visits: {wins}')

    cups_and_dome(c, args, picture, masters, person, ronald)


def cups_and_dome(c, args, picture, masters, person, ronald):
    # the Challenge Cup
    members = {m for club in CLUBS.values() for m in club[:3]}
    masters(2)
    room = enter(c, 'TCG_CHALLENGE_HALL')
    c.check(c.talk(room, 'TcgHallClerk1Script') == [], 'the Cup: not with 2 medals')
    for script in ('TcgHallClerk2Script', 'TcgHallGuideScript'):
        c.talk(room, script)
    masters(5)

    def play(room, x, y, results):
        """Press A at (x, y), and B whenever changing the deck is offered. The duels
        end like results says."""
        results = iter(results)
        real = Clubs.on_enter

        def on_enter():
            if c.modes[c.mem[c.tcg_sym['wTCGMode'][1]]] == 'DUEL' and c.skipping:
                c.win = next(results)
            real(c)
        c.on_enter = on_enter
        got = c.use(room, x, y, limit=3000)
        del c.on_enter
        return got

    def cup(results, side=(5, 10)):
        room = enter(c, 'TCG_CHALLENGE_HALL')
        c.walk(room.path(c.at, {side}, set(c.shown(room))))
        got = play(room, 5, 9, results)
        c.check(c.at == (5, 10) and room.path(c.at, {(7, 14)}, set(c.shown(room))) is not None,
                f'the Cup: back at {c.at}')
        return got

    for results, side in (([False], (5, 10)), ([True, False], (4, 9)), ([True, True, False], (5, 10))):
        got = cup(results, side)
        c.check(len(got) == len(results) and len(set(got)) == len(got)
                and all(d in members or d == 'INVINCIBLE_RONALD' for d in got), f'the Cup: {results}: {got}')
    got = cup([True] * 3)
    c.check(got[2:] == ['INVINCIBLE_RONALD', '+MEWTWO_LV60'], f'the first Cup won: {got}')
    got = cup([True] * 3)
    c.check(got[2:] == ['INVINCIBLE_RONALD', '+MEW_LV8'], f'the second Cup won: {got}')
    c.check(person('TCG_CHALLENGE_HALL', 'TcgHallClerk1Script') == [], 'no third Cup before the Dome')

    # the Dome
    masters(7)
    room = enter(c, 'TCG_POKEMON_DOME_ENTRANCE')
    c.use(room, 11, 0)
    c.check(c.map == map_ids()['TCG_POKEMON_DOME_ENTRANCE'], 'the Dome is closed with 7 medals')
    masters(8)
    dome = map_ids()['TCG_POKEMON_DOME']

    def challenge(results, x=7):
        """From the entrance, through the door, onto the stage."""
        room = enter(c, 'TCG_POKEMON_DOME_ENTRANCE')
        c.use(room, 11, 0)
        c.tick(60)
        if c.map != dome:
            raise RuntimeError('the door to the Dome did not open')
        room = Room('TCG_POKEMON_DOME')
        c.walk(room.path(c.at, {(x, 12)}, set(c.shown(room))))
        return room, play_step(results)

    def play_step(results):
        # the stage starts by itself, so this is play() with a step instead of A
        results = iter(results)
        real = Clubs.on_enter

        def on_enter():
            if c.modes[c.mem[c.tcg_sym['wTCGMode'][1]]] == 'DUEL' and c.skipping:
                c.win = next(results)
            real(c)
        c.on_enter = on_enter
        c.asked, c.skipping = [], True
        c.pb.button_press('up')
        for _ in range(60):
            c.tick()
            if not c.free_to_walk and c.at[1] == 11:
                break
        c.pb.button_release('up')
        c.mash('a', 12000)
        c.skipping = False
        c.tick(60)
        del c.on_enter
        return c.asked

    grand = ['LEGENDARY_MOLTRES', 'LEGENDARY_ZAPDOS', 'LEGENDARY_ARTICUNO', 'LEGENDARY_DRAGONITE', 'LEGENDARY_RONALD']
    for wins in range(5):
        room, got = challenge([True] * wins + [False], 7 + wins % 2)
        c.check(got == grand[:wins + 1] and c.map == map_ids()['TCG_POKEMON_DOME_ENTRANCE'],
                f'the Dome: lost to number {wins + 1}: {got}, back at the entrance {c.at}')
    room, got = challenge([True] * 5)
    c.check(got == grand and c.map == dome, f'the Dome: won everything: {got}')
    picture('dome')
    for script in ('TcgCourtneyScript', 'TcgSteveScript', 'TcgJackScript', 'TcgRodScript'):
        c.check(c.talk(room, script) == [], f'{script} is where he was')
    c.use(room, 7, 0)
    c.tick(60)
    c.check(c.map == map_ids()['TCG_HALL_OF_HONOR'], 'into the Hall of Honor')
    room = Room('TCG_HALL_OF_HONOR')
    c.check(c.use(room, 5, 1) == [], 'the legendary machine is off')
    got = c.use(room, 5, 5)
    c.check(got == ['+ZAPDOS_LV68', '+MOLTRES_LV37', '+ARTICUNO_LV37', '+DRAGONITE_LV41'], f'the Legendary Cards: {got}')
    c.check(c.use(room, 5, 5) == [], 'the Legendary Cards: only once')
    c.check(c.use(room, 5, 1) == ['DECK_MACHINE 9'], 'the legendary machine is on')
    room, got = challenge([True] * 4)
    c.check(got[:4] == grand[:4] and won(c, got[3:], 'LEGENDARY_DRAGONITE'), f'the Dome again: {got}')

    prizes = []
    for _ in range(4):
        got = cup([True] * 3)
        prizes.append(got[3:])
        c.check(len(got) == 4 and got[3][0] == '+', f'another Cup: {got}')
    c.check(prizes[:2] == [['+VENUSAUR_LV64'], ['+MEW_LV15']], 'the third and fourth Cup')
    visits, seen = 0, None
    while seen is None and visits < 100:
        visits += 1
        seen = ronald('ROCK')
    c.check(won(c, seen, 'INVINCIBLE_RONALD'), f'Ronald again after {visits} visits: {seen}')


if __name__ == '__main__':
    sys.exit(main())
