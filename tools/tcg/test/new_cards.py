#!/usr/bin/env python3
"""The attacks of the second game's cards that card_effects.py can't work out from their text.

usage: new_cards.py [--only NAME ...] [--verbose]

Each is a table laid by hand in tcg_standalone.gbc (make tcg-standalone), the buttons a
player would press, and what has to have come of it: also in the turn after, for what
lasts longer than the attack. card_effects.py leaves out what is in new_cards.txt, which
a whole run without mistakes writes.
"""

import argparse
import sys
from pathlib import Path

from card_effects import ENERGY, read_cards
from odd_cases import Odd
from scene import DECK, DISCARD, HAND, Half, Mon

E = {t: t + '_ENERGY' for t in 'GRASS FIRE WATER LIGHTNING FIGHTING PSYCHIC RAINBOW DOUBLE_COLORLESS POTION RECYCLE'.split()}
HERE = {}  # card number: names of attacks, filled in by Table.go
STARE = 0x10


class Nothing:
    """Stands for whatever is asked about a turn that did not work out, so that the case is
    reported as wrong and the others go on."""

    def __init__(self, why):
        self.why = why

    def __getattr__(self, name):
        return self

    def __call__(self, *_):
        return self

    __getitem__ = __and__ = __or__ = __sub__ = __rsub__ = __add__ = __radd__ = __gt__ = __lt__ = __le__ = __ge__ = __call__

    def __iter__(self):
        return iter([self])

    def __len__(self):
        return 99

    def __contains__(self, _):
        return False

    def __hash__(self):
        return hash(str(self.why))

    def __repr__(self):
        return '<%s>' % self.why


class Result:
    """What a turn did. Pokemon are numbered by where they were before it: 0 is the Arena."""

    def __init__(self, before, after, problem, table):
        self.problem, self.before, self.after, self.t = problem, before, after, table
        self.events = list(table.events)
        if not after:
            self.me = self.foe = self.status = self.own_status = self.prizes = Nothing(problem)
            self.me0, self.foe0 = before
        if after:
            (self.me, self.foe), (self.me0, self.foe0) = after, before
            self.wrong = [] if table.g.read('wDuelFinished') else [w for s in after for w in s.wrong() if 'type changed' not in w]
            self.status, self.own_status = self.foe.status, self.me.status
            self.prizes = self.me0.Prizes.bit_count() - self.me.Prizes.bit_count()

    def now(self, k, foe=True):
        a, b = (self.foe0, self.foe) if foe else (self.me0, self.me)
        if self.problem:
            return b
        return next((m for m in b.mons if m.basic == a.mons[k].basic), None)

    def damage(self, k=0, foe=True):
        a = (self.foe0 if foe else self.me0).mons[k]
        m = self.now(k, foe)
        if self.problem:
            return m
        return a.hp - m.hp if m else 'gone'

    def damages(self, foe=True):
        return [self.damage(k, foe) for k in range(len((self.foe0 if foe else self.me0).mons))]

    def own(self, k=0):
        return self.damage(k, False)

    def energy(self, k=0, foe=True):
        m = self.now(k, foe)
        if self.problem:
            return m
        return sorted((self.foe if foe else self.me).card(i).label[:-6] for i in m.energy) if m else 'gone'

    def at(self, k=0, foe=True):
        """Where that Pokemon is now."""
        m = self.now(k, foe)
        if self.problem:
            return m
        return (self.foe if foe else self.me).mons.index(m) if m else None


class New(Odd):
    def __init__(self, *args):
        self.snaps = []
        super().__init__(*args)

    def end(self, _):
        super().end(_)
        self.snaps.append(self.sides())

    def index(self, card, name):
        number = self.find(card).number
        attacks = self.cards[number]['attacks']
        i = next(i for i, a in enumerate(attacks) if a['name'] == name)
        HERE.setdefault(number, set()).add(name)
        usable = [k for k, a in enumerate(attacks) if a['name'] and a['kind'] != 'POKEMON_POWER']
        return usable.index(i), attacks[i]

    def cost(self, card, attack):
        type_ = self.find(card).type
        out = [ENERGY[t] for t in range(6) for _ in range(attack['cost'][t])]
        return out + [ENERGY[5 if type_ != 5 else 4]] * attack['cost'][6]

    def chooser(self, picks=(), yes=(), cards=(), energies=None, keys=()):
        """picks: places on play area screens. yes: answers. cards: labels to take from
        lists. energies: how many to choose where B ends it. keys: what to press first."""
        picks, yes, cards, keys = list(picks), list(yes), list(cards), list(keys)
        left = [energies]
        state = {'pick': None}

        def choose(n, where):
            g, callers = self.g, self.g.callers()
            if keys:
                return keys.pop(0)
            if where == 'DisplayCardPage' and {'DisplayCardPage', 'OpenCardPage'} & set(callers[:4]):
                return 'b'
            near = callers[:7]
            if where == 'HandleYesOrNoMenu' or 'HandleYesOrNoMenu' in near[:4]:
                want = 0 if (yes[0] if yes else True) else 1
                if g.read('wCurMenuItem') == want:
                    if yes:
                        yes.pop(0)
                    return 'a'
                return 'left'
            if 'HandleAttachedEnergyMenuInput' in near and left[0] is not None:
                if left[0] == 0:
                    return 'b'
                left[0] -= 1
                return 'a'
            if 'DisplayCardList' in callers and cards:
                if 'CardListItemSelectionMenu' in callers[:3] or where == 'CardListItemSelectionMenu':
                    if state.get('chosen'):
                        cards.pop(0)
                        state['chosen'] = False
                    return 'a'
                side = self.side_of_list()
                ids = [c for c in g.read('wDuelTempList', 61)]
                ids = ids[:ids.index(0xff)] if 0xff in ids else ids
                want = [i for i, c in enumerate(ids) if side.card(c).label == cards[0]]
                if not want:
                    return 'b'
                now = g.read('hCurMenuItem')
                if now == want[0]:
                    state['chosen'] = True
                    return 'a'
                return 'down' if now < want[0] else 'up'
            areas = [f for f in near if f in ('DisplayPlayAreaScreen', '_DisplayPlayAreaScreen', 'OpenPlayAreaScreenForSelection',
                     'SelectingBenchPokemonMenu', 'BenchMultiSelectMenuPlayerSelection', 'RockBlast_PlayerSelectEffect',
                     'EarthWave_PlayerSelectEffect')]
            if areas and picks and not where.startswith('WaitFor'):
                now = g.read('hCurMenuItem')
                if now == picks[0]:
                    picks.pop(0)
                    return 'a'
                return 'down' if now < picks[0] else 'up'
            return ('a' if n % 9 < 7 else 'down') if n < 40 else 'ab'[n % 2]
        return choose

    def side_of_list(self):
        turn = self.g.read('hWhoseTurn') if 'hWhoseTurn' in self.g.sym else 0xc2
        return self.sides()[0 if turn == self.at('wPlayerDuelVariables') >> 8 else 1]

    def halves(self, card, attack, energy, extra, me, bench, foe, foe_bench, more):
        mine = Mon(card, (self.cost(card, attack) if energy is None else list(energy)) + list(extra), **(me or {}))
        a = Half(mine, [self.mon(m) for m in bench], more.get('hand', ['RATTATA', 'BILL']), more.get('discard', ['BILL', 'WATER_ENERGY']),
                 more.get('deck', ()), rest=more.get('rest', 'deck'), filler=more.get('filler', ()))
        b = Half(self.mon(foe), [self.mon(m) for m in foe_bench], more.get('foe_hand', ['RATTATA', 'GEODUDE']), more.get('foe_discard', ['BILL']),
                 more.get('foe_deck', ()), filler=more.get('foe_filler', ['CHARIZARD', 'DRAGONITE_LV45']), prizes=more.get('foe_prizes', ('RATTATA',) * 4))
        for half, who in ((a, 'my_'), (b, 'foe_')):
            for n in ('sub1', 'sub2', 'sub3'):
                setattr(half, n, more.get(who + n, 0))
        return a, b

    @staticmethod
    def mon(m):
        return m if isinstance(m, Mon) else Mon(m)

    def go(self, card, name, foe='CHANSEY', foe_bench=('SQUIRTLE', 'PIKACHU_LV12'), coins='h', energy=None, extra=(), me=None,
           bench=('ARBOK', 'CHARMANDER'), seed=5, limit=110, **more):
        index, attack = self.index(card, name)
        a, b = self.halves(card, attack, energy, extra, me, bench, foe, foe_bench, more)
        choose = self.chooser(**{k: more[k] for k in ('picks', 'yes', 'cards', 'energies') if k in more}, keys=more.get('press', ()))
        coins = ['heads' if c == 'h' else 'tails' for c in coins]
        before, after, problem = self.play(a, b, ['down', 'a'] + ['down'] * index + ['a'], choose, coins, seed, limit)
        r = Result(before, after, problem, self)
        r.used = self.after is not None
        return r

    def rounds(self, a, b, turns, coins='h', seed=5, limit=400):
        """Whole turns of the player with the computer's between them. turns: for each, the keys
        for the menu and a chooser. Returns (sides at the start of each turn, sides at each end)."""
        self.lay(a, b, seed)
        self.coins = ['heads' if c == 'h' else 'tails' for c in coins]
        self.snaps, starts, g, self.pressed = [], [], self.g, []
        self.armed = True
        turn, keys, choose = -1, [], None
        seen = None
        for n in range(limit):
            where = g.wait()
            if where.startswith('stuck'):
                return starts, self.snaps, where
            if where == 'finished' or g.read('wDuelFinished'):
                starts.append(self.sides())
                return starts, self.snaps, None
            main = where in ('HandleDuelMenuInput', 'PrintDuelMenuAndHandleInput') and 'PrintDuelMenuAndHandleInput' in g.callers()
            if main and g.read('hWhoseTurn') == self.at('wPlayerDuelVariables') >> 8 and g.read('wDuelTurns') != seen:
                seen = g.read('wDuelTurns')
                starts.append(self.sides())
                turn += 1
                if turn == len(turns):
                    return starts, self.snaps, None
                keys, choose = list(turns[turn][0]), turns[turn][1] or self.chooser()
                count = 0
            if keys:
                key = keys.pop(0)
            else:
                key = choose(count, where)
                count += 1
            self.pressed.append(key)
            g.press(key)
        return starts, self.snaps, 'it never came to turn %d (at %s, %s)' % (turn + 1, where, g.callers()[:4])


PASS = (['right', 'right', 'down', 'a'], None)
RETREAT = ['right', 'right', 'a']


def attack_keys(index):
    return ['down', 'a'] + ['down'] * index + ['a']


# what one attack does ------------------------------------------------------------

def grass(t):
    totals, spread = set(), set()
    for seed in range(8):
        r = t.go('DARK_IVYSAUR', 'Disorderly Mess', seed=seed * 31 + 1)
        d = r.problem or r.damages()
        totals.add(sum(d))
        spread.add(tuple(d))
    yield 'Disorderly Mess does 30 in all', totals, {30}
    yield '    in more ways than one', len(spread) > 2, True
    yield 'Horrid Pollen', {t.go('DARK_VENUSAUR', 'Horrid Pollen', seed=seed * 41 + 3).status for seed in range(14)}, {0x81, 0x82, 0x83}
    for status, want in (('', 30), ('poisoned', 40), ('asleep', 30)):
        r = t.go('ARBOK_LV30', 'Deadly Poison', foe=Mon('CHANSEY', status=status))
        yield 'Deadly Poison, foe %s' % (status or 'well'), (r.damage(), r.status & 0x80), (want, 0x80)
    for k in (0, 1):
        r = t.go('DARK_ARBOK', 'Stare', foe='MACHAMP', foe_bench=['SQUIRTLE'], picks=[k])
        yield 'Stare at %d' % k, (r.damages(), [m.flags & STARE for m in r.foe.mons], r.own()), \
            ([10, 0] if k == 0 else [0, 10], [STARE, 0] if k == 0 else [0, STARE], 0)
    r = t.go('ARBOK_LV30', 'Wrap', foe=Mon('MACHAMP', flags=0x80 | STARE))
    yield 'no Strikes Back after Stare', r.own(), 0
    r = t.go('NIDORINA_LV22', 'Strength in Numbers', bench=['NIDOKING', 'NIDORANM', 'PIKACHU_LV12'])
    yield 'Strength in Numbers with two', r.damage(), 30
    yield '    and on its own', t.go('NIDORINA_LV22', 'Strength in Numbers').damage(), 10
    for coins, want in (('h', (60, 0)), ('t', (0, 20))):
        r = t.go('NIDORINO_LV23', 'High-Speed Thrust', coins=coins, foe='SNORLAX')
        yield 'High-Speed Thrust ' + coins, (r.damage(), r.own()), want
    for k in (0, 2):
        r = t.go('DARK_GOLBAT', 'Flitter', foe='MACHAMP', foe_bench=['SQUIRTLE', 'BULBASAUR'], picks=[k])
        yield 'Flitter at %d' % k, r.damages(), [20 * (i == k) for i in range(3)]
    r = t.go('PARAS_LV15', 'Scatter Spores', deck=['GEODUDE', 'PARAS_LV15', 'BILL'], cards=['ParasLv15'])
    yield 'Scatter Spores', (r.me.count, r.me.mons[-1].card.label), (4, 'ParasLv15')
    r = t.go('PARAS_LV15', 'Scatter Spores', bench=['ARBOK'] * 5, limit=30)
    yield '    not with a full Bench', r.used, False
    r = t.go('VENOMOTH_LV22', 'Tornado Gust')
    yield 'Tornado Gust', (r.damage(), r.at(0) != 0, r.at(0, False) != 0), (20, True, True)
    r = t.go('VENOMOTH_LV22', 'Tornado Gust', bench=(), foe_bench=())
    yield '    with nobody to come', (r.damage(), r.at(0), r.at(0, False)), (20, 0, 0)
    r = t.go('WEEPINBELL_LV23', 'Regrowth', me={'hurt': 30}, extra=['WATER_ENERGY'])
    yield 'Regrowth', (r.me.mons[0].card.name, r.me.mons[0].damage, r.energy(0, False), r.me.mons[0].stage), ('Bellsprout', 0, [], 0)
    for coins, want in (('h', 1), ('t', 2)):
        r = t.go('WEEPINBELL_LV23', 'Dissolve', foe=Mon('CHANSEY', ['WATER_ENERGY'] * 2), coins=coins)
        yield 'Dissolve ' + coins, (r.damage(), len(r.energy())), (20, want)
    yield 'Dissolve without Energy', t.go('WEEPINBELL_LV23', 'Dissolve').damage(), 20
    r = t.go('WEEZING_LV26', 'Gas Explosion', foe=Mon('CHANSEY', hurt=90))
    yield 'Gas Explosion', (r.damage(), r.own()), ('gone', 30)
    r = t.go('DARK_WEEZING', 'Mass Explosion', bench=['KOFFING', 'ARBOK'], foe_bench=['WEEZING_LV26', 'SQUIRTLE'])
    yield 'Mass Explosion with four', (r.damages(), r.damages(False)), ([60, 20, 0], [20, 20, 0])


def fire(t):
    for coins, want in (('h', (70, 2)), ('t', (0, 3))):
        r = t.go('DARK_CHARMELEON', 'Fireball', coins=coins, foe='CHANSEY')
        yield 'Fireball ' + coins, (r.damage(), len(r.energy(0, False))), want
    fires = ['FIRE_ENERGY'] * 3
    for coins, energy, want in (('hht', fires, (100, ['Fire'])), ('t', fires, (0, ['Fire'] * 3)),
                                ('ht', ['FIRE_ENERGY', 'RAINBOW_ENERGY'], (50, 1)), ('hh', ['FIRE_ENERGY'] * 2, (100, []))):
        r = t.go('DARK_CHARIZARD', 'Continuous Fireball', energy=energy, coins=coins)
        e = r.energy(0, False)
        yield 'Continuous Fireball %s with %s' % (coins, energy), (r.damage(), len(e) if isinstance(want[1], int) else e), want
    r = t.go('CHARIZARD_ALT_LV76', 'Fire Spin', extra=[])
    yield 'Fire Spin', (r.damage(), len(r.energy(0, False))), (100, 2)
    r = t.go('VULPIX_LV13', 'Foxfire', picks=[1])
    yield 'Foxfire, switching', (r.damages(), r.at(1)), ([0, 10, 0], 0)
    r = t.go('VULPIX_LV13', 'Foxfire', picks=[0])
    yield 'Foxfire, not', (r.damages(), r.at(0)), ([10, 0, 0], 0)
    for coins, n in (('h', 9), ('t', 0), ('hhht', 3)):
        r = t.go('DARK_NINETALES', 'Nine-Tail Whip', coins=coins)
        yield 'Nine-Tail Whip ' + coins, r.damage(), n * 10
    r = t.go('GROWLITHE_LV16', 'Errand-Running', deck=['GEODUDE', 'POTION', 'PIKACHU_LV12'], cards=['Potion'])
    yield 'Errand-Running', (r.problem, len(r.me.hand), 'Potion' in r.me.names(r.me.hand)), (None, 3, True)
    r = t.go('GROWLITHE_LV16', 'Errand-Running', coins='t')
    yield 'Errand-Running, tails', len(r.me.hand), 2
    for coins, n in (('h', 2), ('t', 1)):
        r = t.go('PONYTA_LV8', 'Fireworks', extra=['WATER_ENERGY'], energy=['FIRE_ENERGY'], coins=coins)
        yield 'Fireworks ' + coins, (r.damage(), len(r.energy(0, False))), (20, n)
    for n in (0, 1, 2):
        r = t.go('RAPIDASH_LV30', 'Inferno', energy=['FIRE_ENERGY'] * 3, energies=n)
        yield 'Inferno, discarding %d' % n, (r.damage(), len(r.energy(0, False))), (10 + 20 * n, 3 - n)
    r = t.go('DARK_RAPIDASH', 'Flame Pillar', energies=1, yes=[True], picks=[1])
    n = len(r.me0.mons[0].energy)
    yield 'Flame Pillar', (r.damages(), len(r.energy(0, False))), ([30, 0, 10], n - 1)
    r = t.go('DARK_RAPIDASH', 'Flame Pillar', yes=[False], energies=0)
    yield 'Flame Pillar, keeping it', (r.damages(), len(r.energy(0, False))), ([30, 0, 0], n)
    r = t.go('MAGMAR_LV27', 'Blazing Fire', energy=['FIRE_ENERGY'] * 2, bench=[Mon('ARBOK', ['FIRE_ENERGY', 'WATER_ENERGY']), 'CHARMANDER'], press=['a', 'a', 'b'])
    yield 'Blazing Fire, discarding nothing', (r.damage(), len(r.energy(0, False))), (10, 2)
    r = t.go('MAGMAR_LV27', 'Blazing Fire', energy=['FIRE_ENERGY'] * 2, bench=[Mon('ARBOK', ['FIRE_ENERGY', 'WATER_ENERGY']), 'CHARMANDER'],
             press=['a', 'a', 'a', 'a', 'down', 'a', 'a', 'b'])
    yield 'Blazing Fire, discarding from two', (r.damage(), len(r.energy(0, False)), r.energy(1, False)), (30, 1, ['Water'])
    for coins, want in (('h', (50, -1)), ('t', (30, 0))):
        r = t.go('DARK_FLAREON', 'Playing with Fire', coins=coins)
        yield 'Playing with Fire ' + coins, (r.damage(), len(r.energy(0, False)) - len(r.me0.mons[0].energy)), want


def water(t):
    for extra, want in ((0, 30), (1, 50), (2, 70), (3, 70)):
        yield 'Hydrocannon +%d' % extra, t.go('DARK_BLASTOISE', 'Hydrocannon', extra=['WATER_ENERGY'] * extra).damage(), want
    for coins, sub in (('h', 0x21), ('t', 0)):
        r = t.go('DARK_BLASTOISE', 'Rocket Tackle', coins=coins)
        yield 'Rocket Tackle ' + coins, (r.damage(), r.own(), r.me.ArenaCardSubstatus1), (40, 10, sub)
    r = t.go('DARK_GOLDUCK', 'Third Eye', extra=['WATER_ENERGY'])
    yield 'Third Eye', (len(r.me.hand), len(r.me0.mons[0].energy) - len(r.energy(0, False))), (5, 1)
    r = t.go('GOLDUCK_LV28', 'Psychic', foe=Mon('BLASTOISE', ['WATER_ENERGY'] * 3))
    yield 'Psychic with three Energy', r.damage(), 40
    for status in ('poisoned', 'confused'):
        r = t.go('DEWGONG_LV24', 'Rest', me={'hurt': 50, 'status': status})
        yield 'Rest when ' + status, (r.own(), r.own_status), (-50, 2)
    r = t.go('KINGLER_LV33', 'Salt Water', deck=['WATER_ENERGY', 'BILL', 'WATER_ENERGY', 'WATER_ENERGY'], cards=['WaterEnergy'] * 3, limit=200)
    yield 'Salt Water', (r.problem, not r.problem and len(r.energy(0, False)) - len(r.me0.mons[0].energy)), (None, 3)
    r = t.go('KINGLER_LV33', 'Salt Water', coins='t')
    yield 'Salt Water, tails', len(r.energy(0, False)) - len(r.me0.mons[0].energy), 0
    for extra, picks, want in ((0, (), [20, 0, 0]), (1, (1,), [20, 0, 10]), (2, (0, 1), [20, 10, 10]), (3, (0, 0), [20, 20, 0])):
        r = t.go('SEADRA_LV26', 'Water Bomb', extra=['WATER_ENERGY'] * extra, picks=picks)
        yield 'Water Bomb +%d' % extra, r.problem or r.damages(), want
    got = set()
    for seed in range(10):
        r = t.go('DARK_STARMIE', 'Spinning Shower', foe=Mon('BLASTOISE', ['WATER_ENERGY'] * 2), foe_bench=[Mon('SQUIRTLE', ['WATER_ENERGY']), 'PIKACHU_LV12'], seed=seed * 29 + 2)
        d = r.damages()
        got.add((sum(d) in (20, 40), max(d) == 20, all((len(r.energy(k)) < len(m.energy)) == (d[k] > 0 and bool(m.energy)) for k, m in enumerate(r.foe0.mons))))
    yield 'Spinning Shower', got, {(True, True, True)}
    yield 'Spinning Shower, tails', t.go('DARK_STARMIE', 'Spinning Shower', coins='t').damages(), [0, 0, 0]
    r = t.go('MAGIKARP_LV6', 'Rapid Evolution', deck=['BILL', 'DARK_GYARADOS', 'GYARADOS'], cards=['DarkGyarados'], me={'hurt': 10})
    yield 'Rapid Evolution', r.problem or (r.me.mons[0].card.label, r.me.mons[0].damage, r.me.mons[0].stage), ('DarkGyarados', 10, 1)
    for coins, energy, n in (('hht', 3, 4), ('t', 2, 0), ('h', 1, 2)):
        r = t.go('OMASTAR_LV36', 'Tentacle Grip', energy=['WATER_ENERGY'] * energy, coins=coins)
        yield 'Tentacle Grip %s with %d' % (coins, energy), len(r.me.hand) - 2, n
    for coins, want in (('h', (3, 0)), ('t', (0, 0x29))):
        r = t.go('OMASTAR_LV36', 'Corrosive Acid', coins=coins)
        yield 'Corrosive Acid ' + coins, (r.damage(), r.status, r.me.ArenaCardSubstatus1), (40, *want)


def lightning(t):
    r = t.go('PIKACHU_LV13', 'Recharge', deck=['BILL', 'LIGHTNING_ENERGY'], cards=['LightningEnergy'])
    yield 'Recharge', r.problem or len(r.energy(0, False)), 1 + sum(t.cards[t.find('PIKACHU_LV13').number]['attacks'][0]['cost'])
    r = t.go('PIKACHU_LV13', 'Recharge', deck=['BILL', 'WATER_ENERGY'], filler=['BILL'], cards=['none'])
    yield 'Recharge without any', r.problem or r.energy(0, False), ['Lightning'] * sum(t.cards[t.find('PIKACHU_LV13').number]['attacks'][0]['cost'])
    for k, want in ((0, [20, 0, 0]), (1, [0, 10, 0])):
        r = t.go('RAICHU_LV32', 'Short-Circuit', foe=Mon('BLASTOISE', ['WATER_ENERGY'] * 2 + ['FIRE_ENERGY']), foe_bench=[Mon('SQUIRTLE', ['RAINBOW_ENERGY']), 'PIKACHU_LV12'], picks=[k])
        yield 'Short-Circuit at %d' % k, r.problem or r.damages(), want
    yield 'Short-Circuit without Water Energy', t.go('RAICHU_LV32', 'Short-Circuit', limit=30).used, False
    got = {tuple(t.go('DARK_RAICHU', 'Surprise Thunder', seed=s * 37 + 1).damages()) for s in range(12)}
    yield 'Surprise Thunder', (got <= {(30, x, x) for x in (0, 10, 20)}, len(got) > 1), (True, True)
    r = t.go('MAGNEMITE_LV12', 'Magnetism', bench=['MAGNEMITE_LV14', 'DARK_MAGNETON', 'ARBOK'])
    yield 'Magnetism with two', r.damage(), 30
    for k, coins in ((0, 'h'), (1, 'h'), (1, 't')):
        r = t.go('MAGNETON_LV30', 'Microwave', foe=Mon('BLASTOISE', ['WATER_ENERGY']), foe_bench=[Mon('SQUIRTLE', ['WATER_ENERGY'] * 2)], coins=coins, picks=[k])
        yield 'Microwave at %d, %s' % (k, coins), r.problem or (r.damages(), len(r.energy(k))), ([20 * (i == k) for i in range(2)], 1 + k - (coins == 'h'))
    r = t.go('DARK_MAGNETON', 'Magnetic Lines', foe=Mon('CHANSEY', ['WATER_ENERGY']), picks=[1])
    yield 'Magnetic Lines', r.problem or (r.damage(), r.energy(0), r.energy(1), r.energy(2)), (30, [], [], ['Water'])
    r = t.go('DARK_MAGNETON', 'Magnetic Lines', foe=Mon('CHANSEY', ['DOUBLE_COLORLESS_ENERGY']))
    yield '    with no basic Energy there', r.problem or (r.damage(), r.energy(0)), (30, ['DoubleColorless'])
    r = t.go('VOLTORB_LV8', 'Group Spark', bench=['VOLTORB_LV13'], foe_bench=['VOLTORB', 'SQUIRTLE'])
    yield 'Group Spark with three', r.damage(), 50
    r = t.go('DARK_ELECTRODE', 'Energy Bomb', picks=[0, 1, 0, 0, 0])
    n = len(r.me0.mons[0].energy)
    yield 'Energy Bomb', r.problem or (r.damage(), r.energy(0, False), len(r.energy(1, False)) + len(r.energy(2, False))), (30, [], n)
    r = t.go('DARK_ELECTRODE', 'Energy Bomb', bench=())
    yield '    with an empty Bench', (r.damage(), r.energy(0, False), len(r.me.discard) - len(r.me0.discard)), (30, [], n)
    for k in (0, 1):
        r = t.go('ZAPDOS_LV28', 'Raging Thunder', coins='t', picks=[k])
        yield 'Raging Thunder, tails, at %d' % k, r.problem or (r.damage(), r.damages(False)), (50, [30 * (i == k) for i in range(3)])
    yield 'Raging Thunder, heads', t.go('ZAPDOS_LV28', 'Raging Thunder').damages(False), [0, 0, 0]
    got = {(sum(len(m.energy) for m in r.me.mons), len(r.energy(0, False))) for r in (t.go('MAGNEMITE_LV14', 'Magnetic Storm', bench=[Mon('ARBOK', ['WATER_ENERGY'] * 2), 'CHARMANDER'], seed=s * 23 + 1) for s in range(6))}
    yield 'Magnetic Storm loses nothing', len({a for a, b in got}), 1
    yield '    and moves it about', len(got) > 1, True


def fighting(t):
    for coins, n in (('h', 3), ('t', 0), ('hht', 2)):
        r = t.go('SANDSLASH_LV35', 'Rolling Needle', coins=coins, foe='BLASTOISE')
        yield 'Rolling Needle ' + coins, (r.damage(), r.own()), (40 + 10 * n, 10 * n)
    for k in (0, 1):
        r = t.go('DIGLETT_LV15', 'Dig Under', picks=[k])
        yield 'Dig Under at %d' % k, r.damages(), [10 * (i == k) for i in range(3)]
    r = t.go('DUGTRIO_LV40', 'Earth Wave', foe='BLASTOISE', foe_bench=['SQUIRTLE', 'PIKACHU_LV12', 'GEODUDE'], picks=[0, 2])
    yield 'Earth Wave', r.problem or r.damages(), [30, 10, 0, 10]
    r = t.go('DUGTRIO_LV40', 'Earth Wave', foe='BLASTOISE', foe_bench=['SQUIRTLE'], picks=[0])
    yield '    with one on the Bench', r.problem or r.damages(), [30, 10]
    r = t.go('DUGTRIO_LV40', 'Earth Wave', foe='BLASTOISE', foe_bench=[])
    yield '    with an empty Bench', r.problem or r.damages(), [30]
    for coins, want in (('h', 20), ('t', 40)):
        yield 'Knockdown ' + coins, t.go('DARK_DUGTRIO', 'Knockdown', foe='BLASTOISE', coins=coins).damage(), want
    r = t.go('MANKEY_LV14', 'Mischief')
    yield 'Mischief', (sorted(r.foe.pile) == sorted(r.foe0.pile), r.foe.pile != r.foe0.pile), (True, True)
    for coins, want in (('h', 0x19), ('t', 0x27)):
        yield 'Focus Energy ' + coins, t.go('MACHOP_LV18', 'Focus Energy', coins=coins).me.ArenaCardSubstatus1, want
    for k, foe, want in ((0, 'BLASTOISE', [20, 0, 0]), (0, 'CHANSEY', [40, 0, 0]), (1, 'BLASTOISE', [0, 0, 'gone'])):
        r = t.go('MACHOKE_LV24', 'Focus Blast', foe=foe, picks=[2 if k else 0])
        yield 'Focus Blast at %d of %s' % (k, foe), r.problem or r.damages(), want
    r = t.go('MACHOKE_LV24', 'Focus Blast', coins='t')
    yield 'Focus Blast, tails', r.damages(), [0, 0, 0]
    r = t.go('DARK_MACHOKE', 'Drag Off', foe='BLASTOISE', picks=[0])
    yield 'Drag Off', r.problem or (r.damages(), r.at(1)), ([0, 20, 0], 0)
    yield '    not with an empty Bench', t.go('DARK_MACHOKE', 'Drag Off', foe_bench=(), limit=30).used, False
    for hurt, coins, want in ((30, 'h', 50), (30, 't', 20), (50, 'hht', 40), (0, 'h', 20)):
        yield 'Explosion of Rage, hurt %d, %s' % (hurt, coins), t.go('MACHAMP_LV54', 'Explosion of Rage', foe='BLASTOISE', me={'hurt': hurt}, coins=coins).damage(), want
    r = t.go('DARK_MACHAMP', 'Fling', foe=Mon('BLASTOISE', ['WATER_ENERGY'] * 2))
    top = r.foe0.mons[0]
    yield 'Fling', (r.damage(), top.cards <= r.foe.deck, r.foe.count, r.prizes), ('gone', True, 2, 0)
    yield '    not with an empty Bench', t.go('DARK_MACHAMP', 'Fling', foe_bench=(), limit=30).used, False
    for coins, picks, want in (('h', (0, 0), [30, 20, 0]), ('h', (0, 1), [30, 10, 10]), ('ht', (1,), [30, 0, 10]), ('t', (), [30, 0, 0])):
        r = t.go('GRAVELER_LV27', 'Boulder Smash', foe='BLASTOISE', coins=coins, picks=picks)
        yield 'Boulder Smash %s %s' % (coins, picks), r.problem or r.damages(), want
    for n, picks, want in ((3, (0, 0, 1), [40, 20, 0]), (1, (2,), [0, 0, 20]), (2, (0, 0), [40, 0, 0])):
        r = t.go('GOLEM_LV37', 'Rock Blast', foe='BLASTOISE', energy=['FIGHTING_ENERGY'] * 4, energies=n, picks=picks)
        yield 'Rock Blast with %d' % n, r.problem or (r.damages(), len(r.energy(0, False))), (want, 4 - n)
    r = t.go('CUBONE_LV14', 'Bone Toss', foe='BLASTOISE')
    yield 'Bone Toss, heads', r.damages(), [30, 0, 0]
    r = t.go('CUBONE_LV14', 'Bone Toss', foe='BLASTOISE', coins='t', picks=[1])
    yield 'Bone Toss, tails', r.problem or r.damages(), [0, 0, 10]
    r = t.go('CUBONE_LV14', 'Bone Toss', foe='BLASTOISE', coins='t', foe_bench=())
    yield '    with an empty Bench', r.problem or r.damages(), [0]
    got = set()
    for seed in range(12):
        r = t.go('DARK_MAROWAK', 'Multiple Bone Hit', foe='BLASTOISE', seed=seed * 19 + 1)
        d = r.damages()
        got.add((d[0] == 20, sum(d[1:]) in (0, 10, 20), r.at(0) != 0))
    yield 'Multiple Bone Hit', got, {(True, True, True)}
    for coins, want in (('h', [20, 0, 10]), ('t', [20, 0, 0])):
        yield 'Mach Punch ' + coins, t.go('HITMONCHAN_LV23', 'Mach Punch', foe='BLASTOISE', coins=coins, picks=[1]).damages(), want
    r = t.go('RHYDON_LV37', 'Mountain Break', foe='BLASTOISE', deck=['FIGHTING_ENERGY', 'BILL', 'GEODUDE', 'FIGHTING_ENERGY', 'POTION', 'FIGHTING_ENERGY'])
    yield 'Mountain Break', (r.damage(), len(r.me.hand), len(r.me.discard), len(r.me.deck) - len(r.me0.deck)), (10, 4, 5, -5)


def psychic(t):
    for k in (0, 2):
        yield 'Psychic Beam at %d' % k, t.go('ABRA_LV8', 'Psychic Beam', picks=[k]).damages(), [10 * (i == k) for i in range(3)]
    r = t.go('ABRA_LV14', 'Vanish', extra=['WATER_ENERGY'])
    mon = r.me0.mons[0]
    yield 'Vanish', (r.own(), mon.top in r.me.deck, mon.energy <= r.me.discard, r.me.count), ('gone', True, True, 2)
    for user in ('KADABRA_LV39', 'ALAKAZAM_LV45'):
        for foe, want in (('BLASTOISE', 30), ('GASTLY_LV8', 'gone'), ('MEWTWO_LV53', None)):
            r = t.go(user, 'Psy-Panic', foe=foe, me={'status': 0})
            if want is not None:
                yield 'Psy-Panic of %s at %s' % (user, foe), r.damage(), want
        yield 'Psy-Panic of %s at a weak Psychic Pokemon' % user, t.go(user, 'Psy-Panic', foe=Mon('MEWTWO_LV53')).damage(), 'gone'
    r = t.go('ALAKAZAM_LV45', 'Trans Damage', me={'hurt': 50}, foe=Mon('BLASTOISE', hurt=20))
    yield 'Trans Damage', (r.own(), r.damage(), r.energy(0, False)), (-50, 50, [])
    r = t.go('DARK_ALAKAZAM', 'Teleport Blast', yes=[True], picks=[1], foe='BLASTOISE')
    yield 'Teleport Blast', r.problem or (r.damage(), r.at(2, False)), (30, 0)
    r = t.go('DARK_ALAKAZAM', 'Teleport Blast', yes=[False], foe='BLASTOISE')
    yield 'Teleport Blast, staying', r.problem or (r.damage(), r.at(0, False)), (30, 0)
    r = t.go('SLOWPOKE_LV16', 'Afternoon Nap', deck=['BILL', 'PSYCHIC_ENERGY'], cards=['PsychicEnergy'])
    yield 'Afternoon Nap', r.problem or len(r.energy(0, False)) - len(r.me0.mons[0].energy), 1
    r = t.go('SLOWBRO_LV35', 'Big Snore', me={'status': 'asleep'}, foe='BLASTOISE')
    yield 'Big Snore, asleep', r.problem or r.damage(), 30
    yield '    awake', t.go('SLOWBRO_LV35', 'Big Snore', limit=30).used, False
    for left, want in ((4, 20), (2, 40), (1, 50)):
        yield 'Grudge, %d Prizes left' % left, t.go('HAUNTER_LV25', 'Grudge', foe='BLASTOISE', foe_prizes=('RATTATA',) * left, my_prizes=4).damage(), 20 + 10 * (4 - left)
    r = t.go('HAUNTER_LV26', 'Poltergeist', foe='BLASTOISE', foe_hand=['BILL', 'RATTATA', 'POTION', 'BILL'], press=['a', 'a', 'b', 'b'])
    yield 'Poltergeist with three Trainers', r.problem or r.damage(), 30
    for coins, n in (('h', 1), ('t', 0)):
        r = t.go('DARK_HAUNTER', 'Harass', foe='BLASTOISE', foe_hand=['BILL', 'RATTATA', 'POTION'], coins=coins)
        yield 'Harass ' + coins, (r.damage(), 3 - len(r.foe.hand), all(r.foe.card(i).trainer for i in r.foe0.hand - r.foe.hand)), (30, n, True)
    got = set()
    for seed in range(10):
        r = t.go('DARK_GENGAR', 'Push Aside', foe=Mon('BLASTOISE', ['WATER_ENERGY']), foe_bench=[Mon('IVYSAUR', ['WATER_ENERGY']), 'SQUIRTLE'], seed=seed * 27 + 4)
        gone = [k for k in range(3) if r.damage(k) == 'gone']
        got.add((len(gone), all(r.foe0.mons[k].cards <= r.foe.deck for k in gone), r.prizes))
    yield 'Push Aside', got, {(1, True, 0)}
    yield 'Push Aside, tails', t.go('DARK_GENGAR', 'Push Aside', coins='t').foe.count, 3
    for coins, want in (('h', 0), ('t', 40), ('ht', 20)):
        yield 'Bench Manipulation ' + coins, t.go('DARK_HYPNO', 'Bench Manipulation', foe='BLASTOISE', coins=coins).damage(), want
    r = t.go('MEWTWO_LV30', 'Energy Spike', foe=Mon('BLASTOISE', ['WATER_ENERGY']), picks=[0, 2])
    yield 'Energy Spike', r.problem or (r.energy(0), r.energy(1), r.energy(2)), ([], [], ['Water'])
    yield 'Energy Spike, tails', t.go('MEWTWO_LV30', 'Energy Spike', foe=Mon('BLASTOISE', ['WATER_ENERGY']), coins='t').energy(0), ['Water']
    for k in (0, 1):
        yield 'Telekinesis at %d' % k, t.go('MEWTWO_LV30', 'Telekinesis', foe='MACHAMP', picks=[k]).damages(), [30 * (i == k) for i in range(3)]
    r = t.go('MEWTWO_LV54', 'Psy-Crash', foe=Mon('BLASTOISE', ['PSYCHIC_ENERGY'] * 2), foe_bench=[Mon('SQUIRTLE', ['PSYCHIC_ENERGY', 'WATER_ENERGY']), Mon('GEODUDE', ['RAINBOW_ENERGY'])])
    yield 'Psy-Crash', r.damage(), 40
    r = t.go('MEWTWO_LV67', 'Complete Recovery', me={'hurt': 60, 'status': 'poisoned'})
    yield 'Complete Recovery', (r.own(), r.own_status, r.energy(0, False)), (-60, 0, [])
    for coins, n in (('h', 1), ('t', 2)):
        r = t.go('MEWTWO_LV67', 'Psy-Blast', foe=Mon('BLASTOISE', ['WATER_ENERGY'] * 2), coins=coins)
        yield 'Psy-Blast ' + coins, (r.damage(), len(r.energy())), (30, n)
    got = {t.go('GRS_MEWTWO', 'Dark Power', foe='BLASTOISE', bench=['DARK_MUK', 'ARBOK', 'DARK_GOLBAT'], coins=c, seed=s).damage() for c in ('h',) for s in range(3)}
    yield 'Dark Power, two heads', got, {60}
    yield '    without any', t.go('GRS_MEWTWO', 'Dark Power', foe='BLASTOISE').damage(), 20


def colorless(t):
    for coins, want in (('h', ([], 5)), ('t', (['Fire', 'Water'], 2))):
        r = t.go('PIDGEOTTO_LV38', 'Twister', foe=Mon('BLASTOISE', ['WATER_ENERGY', 'FIRE_ENERGY'], defender=1), coins=coins)
        yield 'Twister ' + coins, (r.energy(0), len(r.foe.hand), r.now(0).defender), (*want, 0 if coins == 'h' else 1)
    r = t.go('PIDGEOTTO_LV38', 'Twister', foe=Mon('BLASTOISE', ['WATER_ENERGY'], hurt=80))
    yield 'Twister, Knocked Out', (r.damage(), len(r.foe.hand)), ('gone', 2)
    r = t.go('DARK_FEAROW', 'Drill Dive')
    yield 'Drill Dive', (r.damage(), r.me.ArenaCardSubstatus1), (40, 0x2a)
    for coins, k in (('h', 0), ('h', 1), ('t', 1)):
        yield 'Coin Hurl at %d, %s' % (k, coins), t.go('MEOWTH_LV10', 'Coin Hurl', coins=coins, picks=[k]).damages(), [20 * (i == k and coins == 'h') for i in range(3)]
    got = {tuple(t.go('MEOWTH_LV13', 'Cat Punch', seed=s * 33 + 1).damages()) for s in range(12)}
    yield 'Cat Punch', (all(sorted(g) == [0, 0, 20] for g in got), len(got) > 1), (True, True)
    r = t.go('CLEFAIRY_LV15', 'Follow Me', picks=[1])
    yield 'Follow Me', r.problem or r.at(2), 0
    r = t.go('DARK_CLEFABLE', 'Dark Song', foe_bench=['SQUIRTLE', 'DARK_GOLBAT'])
    yield 'Dark Song', (r.damages(), r.status), ([20, 10, 0], 2)
    r = t.go('DARK_PERSIAN_LV28', 'Fascinate', picks=[1])
    yield 'Fascinate', r.problem or r.at(2), 0
    yield '    not with an empty Bench', t.go('DARK_PERSIAN_LV28', 'Fascinate', foe_bench=(), limit=30).used, False
    r = t.go('TAUROS_LV35', 'Kicking and Stamping', coins='t')
    yield 'Kicking and Stamping, tails', (r.damage(), r.at(0) != 0), (20, True)
    r = t.go('PORYGON_LV18', 'Conversion 2')
    yield 'Conversion 2', bool(r.me.ArenaCardChangedResistance), True
    r = t.go('PORYGON_LV20', 'Conversion 1')
    yield 'Conversion 1', bool(r.foe.ArenaCardChangedWeakness), True
    r = t.go('COOL_PORYGON', 'Texture Magic')
    yield 'Texture Magic', r.problem or (bool(r.me.ArenaCardChangedResistance), bool(r.foe.ArenaCardChangedWeakness)), (True, True)
    for coins in 'ht':
        r = t.go('TOGEPI', 'Metronome', coins=coins, foe='HITMONLEE', press=['a'])
        yield 'Metronome of Togepi, ' + coins, r.problem or sum(r.damages()) > 0, coins == 'h'


def food(t):
    """Hungry Snorlax: the counters come, stay and go."""
    index, attack = t.index('HUNGRY_SNORLAX', 'Eat')
    index2, attack2 = t.index('HUNGRY_SNORLAX', 'Rollout')
    a, b = t.halves('HUNGRY_SNORLAX', attack, ['WATER_ENERGY'] * 4, [], None, ['ARBOK'], 'CHANSEY', ['SQUIRTLE'], {'filler': ['CHARIZARD']})
    count = lambda: t.m[t.at('wPlayerArenaCardFoodCounters')]
    starts, ends, problem = t.rounds(a, b, [(attack_keys(index), None), (attack_keys(index), None)])
    yield 'Eat twice', problem or count(), 2
    starts, ends, problem = t.rounds(a, b, [(attack_keys(index), None), (attack_keys(index), None), (attack_keys(index), None)], limit=150)
    yield '    and not a third time', bool(problem) and count(), 2
    for n in (0, 1, 2):
        t.prepare = lambda: t.m.__setitem__(t.at('wPlayerArenaCardFoodCounters'), 2)
        r = t.go('HUNGRY_SNORLAX', 'Rollout', press=['a'] + ['down'] * n + ['a'])
        t.prepare = lambda: None
        yield 'Rollout with %d of 2 counters' % n, (r.damage(), count()), (20 + 30 * n, 2 - n)


# what lasts ----------------------------------------------------------------------

def later(t):
    """Attacks that change the user's next turn."""
    def twice(card, first, second, coins='hhhh', foe='CHANSEY', **k):
        i, a1 = t.index(card, first)
        j, a2 = t.index(card, second)
        need = t.cost(card, a1) + t.cost(card, a2)
        a, b = t.halves(card, a1, need, k.get('extra', []), None, ['ARBOK'], foe, ['SQUIRTLE'], {'filler': ['CHARIZARD']})
        starts, ends, problem = t.rounds(a, b, [(attack_keys(i), None), (attack_keys(j), None)], coins, limit=170)
        if len(starts) < 2:
            return problem
        hp = lambda s: next((m.hp for m in s[1].mons if m.basic == starts[0][1].mons[0].basic), 0)
        # what can't be used leads back to the menu, and the keys then end the turn
        return hp(starts[0]) - hp(starts[1]), 0 if problem else hp(starts[1]) - hp(starts[2])
    yield "Focus Energy doubles Horn Rush", twice('NIDORANM_LV22', 'Focus Energy', 'Horn Rush'), (0, 80)
    yield "Water Power makes Pound 30", twice('SQUIRTLE_LV15', 'Water Power', 'Pound'), (0, 30)
    yield "Focus Energy makes Corkscrew Punch 60", twice('MACHOP_LV18', 'Focus Energy', 'Corkscrew Punch', foe='BLASTOISE'), (0, 60)
    yield "    or, with tails, impossible", twice('MACHOP_LV18', 'Focus Energy', 'Corkscrew Punch', 't', foe='BLASTOISE'), (0, 0)
    yield "Fly High doubles Drill Dive", twice('DARK_FEAROW', 'Fly High', 'Drill Dive'), (0, 80)
    yield "Drill Dive stops everything", twice('DARK_FEAROW', 'Drill Dive', 'Drill Dive'), (40, 0)
    yield "Slashing Strike not twice", twice('SCYTHER_LV23', 'Slashing Strike', 'Slashing Strike', foe='SNORLAX'), (40, 0)
    yield "Corrosive Acid not after tails", twice('OMASTAR_LV36', 'Corrosive Acid', 'Corrosive Acid', 't'), (40, 0)
    yield "    but after heads", twice('OMASTAR_LV36', 'Corrosive Acid', 'Corrosive Acid', 'h'), (40, 40)
    yield "Leek Slap not again", twice('FARFETCHD_ALT_LV20', 'Leek Slap', 'Leek Slap'), (30, 0)
    yield "    but Pot Smash", twice('FARFETCHD_ALT_LV20', 'Leek Slap', 'Pot Smash'), (30, 30)
    # and it is over a turn later
    i, a1 = t.index('SCYTHER_LV23', 'Slashing Strike')
    a, b = t.halves('SCYTHER_LV23', a1, None, [], None, ['ARBOK'], 'CHANSEY', ['SQUIRTLE'], {'filler': ['CHARIZARD']})
    starts, ends, problem = t.rounds(a, b, [(attack_keys(i), None), PASS, (attack_keys(i), None)])
    yield "Slashing Strike again two turns later", problem or 120 - starts[-1][1].mons[0].hp, 80


def defended(t):
    """What the opponent's attack does in the turn after. It is a Machop with Low Kick."""
    foe = lambda **k: Mon('HITMONLEE_LV23', ['FIGHTING_ENERGY'] * 3, **k)

    def after(card, name, coins='hhhhhh', foe_card=None, bench=('ARBOK',), me=None):
        i, a1 = t.index(card, name)
        a, b = t.halves(card, a1, None, [], me, list(bench), foe_card or foe(), ['SQUIRTLE'], {'filler': ['CHARIZARD'], 'foe_hand': []})
        starts, ends, problem = t.rounds(a, b, [(attack_keys(i), None)], coins)
        if problem:
            return problem
        k0 = starts[0][0].mons[0]
        mine = next((m for m in starts[1][0].mons if m.basic == k0.basic), None)
        theirs0 = starts[0][1].mons[0]
        theirs = next((m for m in starts[1][1].mons if m.basic == theirs0.basic), None)
        end = next(m for m in ends[0][0].mons if m.basic == k0.basic)
        return end.hp - (mine.hp if mine else 0), (theirs0.hp - (theirs.hp if theirs else 0))
    plain = lambda card, **k: after(card, next(a['name'] for a in t.cards[t.find(card).number]['attacks'] if a['name'] and a['kind'] != 'POKEMON_POWER'), **k)
    # Hitmonlee Lv23: Double Kick 30 x heads for less, Rolling Kick 30
    base = after('PIDGEY_LV10', 'Gust')
    yield 'the opponent attacks by itself', base[0] > 0 if isinstance(base, tuple) else base, True
    r = after('HORSEA_LV20', 'Hide', 'hh')
    yield 'Hide', r[0], 0
    r = after('BELLSPROUT_LV10', 'Sway', 'h')
    yield 'Sway', r[0], 0
    r = after('SANDSLASH_LV35', 'Sand Veil', 'h')
    yield 'Sand Veil', r[0], 0
    for coins, want in (('h', 0), ('t', 20)):
        r = after('KADABRA_LV39', 'Blink', coins, foe_card=Mon('RATTATA', ['WATER_ENERGY']))
        yield 'Blink, ' + coins, r[0], want
    r = after('DARK_WARTORTLE', 'Mirror Shell')
    yield 'Mirror Shell gives back the same', r[0] == r[1] and r[0] > 0 if isinstance(r, tuple) else r, True
    r = after('GEODUDE_LV15', 'Harden', foe_card=Mon('HITMONLEE_LV23', ['FIGHTING_ENERGY'] * 3))
    yield 'Harden 20 lets 30 through', r[0] > 0 if isinstance(r, tuple) else r, True
    r = after('GEODUDE_LV15', 'Harden', foe_card=Mon('RATTATA', ['WATER_ENERGY'] * 1))
    yield '    and stops 20', r[0], 0
    r = after('FLYING_PIKACHU_ALT_LV12', 'Fly', 'h')
    yield 'Fly', r[0], 0
    r = after('DARK_BLASTOISE', 'Rocket Tackle', 'h')
    yield 'Rocket Tackle, heads', r[0], 0
    r = after('PIDGEOTTO_LV38', 'Fly', 'h')
    yield 'Fly of Pidgeotto', r[0], 0
    # 20 from Rattata's Bite, 30 from Snorlax's Body Slam, 10 from Pikachu's Gnaw
    bite = Mon('RATTATA', ['WATER_ENERGY'])
    yield 'Growl of Seel', after('SEEL_LV10', 'Growl', foe_card=bite)[0], 10
    yield '    of another', after('SEEL_LV10', 'Growl', foe_card=Mon('SNORLAX', ['WATER_ENERGY'] * 4), coins='tttt')[0], 20
    yield "Double-Edged Claw", after('KINGLER_LV33', 'Double-Edged Claw', foe_card=Mon('SNORLAX', ['WATER_ENERGY'] * 4), coins='tttt'), (60, 80)
    gnaw = lambda: Mon('PIKACHU_LV12', ['LIGHTNING_ENERGY'])
    yield 'Strange Beam: no Weakness', after('STARYU_LV17', 'Strange Beam', foe_card=gnaw())[0], 10
    yield '    which there is without it', after('SQUIRTLE', 'Bubble', foe_card=gnaw(), coins='tttt')[0], 20
    for coins, want in (('h', 0), ('t', 20)):
        yield 'Disable, ' + coins, after('VENONAT_LV15', 'Disable', coins, foe_card=bite)[0], want


# Powers that work by themselves ------------------------------------------------------

def powers(t):
    c = t.constants()
    plain = 'Gust'
    for what, foe, bench, want in (
            ('Green Shield', 'BULBASAUR', ['METAPOD_LV20'], 30), ('no Green Shield', 'BULBASAUR', ['SQUIRTLE'], 'gone'),
            ('Green Shield, asleep', Mon('METAPOD_LV20', status='asleep'), ['SQUIRTLE'], 60), ('Green Shield, awake', 'METAPOD_LV20', ['SQUIRTLE'], 30)):
        r = t.go('CHARMANDER_LV12', 'Flame Tail', foe=foe, foe_bench=bench)
        yield what, r.damage(), want
    for foe, want in (('KAKUNA_LV20', 0x80), (Mon('KAKUNA_LV20', hurt=50), 0x80), (Mon('KAKUNA_LV20', status='asleep'), 0)):
        r = t.go('PIDGEY_LV10', plain, foe=foe)
        yield 'Poisonous Secretion', r.own_status, want
    for user, coins, foe, want in (('PIDGEY_LV10', 'h', {}, 40), ('PIDGEY_LV10', 't', {}, 0), ('PIDGEY_LV10', 'h', {'status': 'asleep'}, 0), ('CHARMANDER_LV12', 'h', {}, 'gone')):
        r = t.go(user, plain if user == 'PIDGEY_LV10' else 'Flame Tail', foe=Mon('DARK_GYARADOS', ['WATER_ENERGY'] * 2, hurt=60, **foe), coins=coins)
        yield 'Final Beam at %s, %s %s' % (user, coins, foe), (r.damage(), r.own()), ('gone', want)
    for foe, want in (('ARTICUNO_LV34', [0, 0]), (Mon('ARTICUNO_LV34', status='confused'), [10, 10]), ('ARTICUNO_LV35', [10, 10])):
        r = t.go('DARK_ARBOK', 'Poison Vapor', foe=foe)
        yield 'Aurora Veil', r.damages()[1:], want
    r = t.go('DARK_ARBOK', 'Poison Vapor', foe_bench=['DUGTRIO_LV40', 'SQUIRTLE'])
    yield 'Go Underground', r.damages(), [10, 0, 10]
    for status, coins, want in (('confused', 'h', (70, 0)), ('confused', 't', (0, 50)), ('', 'h', (40, 0))):
        r = t.go('DARK_PRIMEAPE', 'Frenzied Attack', foe='BLASTOISE', me={'status': status}, coins=coins)
        yield 'Frenzy %s %s' % (status, coins), (r.damage(), r.own()), want
    for foe, bench, want in (('CHANSEY', ['MR_MIME_LV20'], 30), ('CHANSEY', ['SQUIRTLE'], 60), ('MEWTWO_LV53', ['MR_MIME_LV20'], 30)):
        r = t.go('HITMONLEE_LV23', 'Rolling Kick', foe=foe, foe_bench=bench)
        yield 'Neutral Damage for %s' % foe, r.damage(), want
    r = t.go('HITMONLEE_LV23', 'Rolling Kick', bench=['MR_MIME_LV20'])
    yield '    from this side', r.damage(), 30
    got = {t.go('DARK_GOLBAT', 'Flitter', bench=['GRS_MEWTWO'], picks=[1], seed=s * 17 + 3).damage(1) for s in range(8)}
    yield 'Dark Edge does not add to what the text of Flitter fixes', got <= {20, 30, 'gone'}, True
    got = {t.go('DARK_MUK', 'Sludge Punch', bench=['GRS_MEWTWO'], seed=s * 17 + 3).damage() for s in range(16)}
    yield 'Dark Edge', got, {20, 30, 40}
    yield '    and not for others', {t.go('PIDGEY_LV10', plain, bench=['GRS_MEWTWO'], seed=s * 17 + 3).damage() for s in range(8)}, {10}
    got = {t.go('CHARMANDER_LV12', 'Flame Tail', foe='DARK_MUK', foe_bench=['DARK_CLEFABLE'], seed=s * 17 + 3).damage() for s in range(16)}
    yield 'Darkness Veil', got, {10, 20, 30}
    got = {t.go('CHARMANDER_LV12', 'Flame Tail', foe='BLASTOISE', foe_bench=['DARK_CLEFABLE'], seed=s * 17 + 3).damage() for s in range(8)}
    yield '    and not for others', got, {30}


def set_byte(t, name, value):
    t.prepare = lambda: t.m.__setitem__(t.at(name), value)


def states(t):
    """What an attack or a Power has left behind."""
    c = t.constants()
    for boost, user, name, want in ((1, 'OMASTAR_LV36', 'Corrosive Acid', 50), (2, 'OMASTAR_LV36', 'Corrosive Acid', 60), (1, 'PIDGEY_LV10', 'Gust', 10)):
        set_byte(t, 'wPrehistoricDreamBoost', boost)
        yield 'Prehistoric Dream %d for %s' % (boost, user), t.go(user, name).damage(), want
        t.prepare = lambda: None
        t.after or None
    for sub3, want in ((0x40, 20), (0, 40)):
        yield 'Strange Beam $%02x' % sub3, t.go('MAGNEMITE_LV12', 'Tackle', foe='BLASTOISE', foe_sub3=sub3).damage(), want
    yield 'Double-Edged Claw', t.go('PIDGEY_LV10', 'Gust', foe_sub1=c[1, 'DOUBLE_DAMAGE']).damage(), 20
    for coins, want in (('h', 10), ('t', 0)):
        yield 'Lightning Flash ' + coins, t.go('PIDGEY_LV10', 'Gust', my_sub2=c[2, 'LIGHTNING_FLASH'], coins=coins).damage(), want
    r = t.go('PIDGEY_LV10', 'Gust', foe='MACHAMP')
    yield 'Strikes Back', r.own(), 10
    set_byte(t, 'wGoopGasAttackActiveTurns', 2)
    r = t.go('PIDGEY_LV10', 'Gust', foe='MACHAMP')
    yield 'no Strikes Back with Goop Gas', r.own(), 0
    t.prepare = lambda: None
    # Recycle Energy comes back, Rainbow Energy pays for anything
    r = t.go('DARK_GOLDUCK', 'Third Eye', energy=['PSYCHIC_ENERGY', 'RECYCLE_ENERGY'], energies=None, press=['a', 'a', 'down', 'a'])
    yield 'Recycle Energy, or the other one', 'RecycleEnergy' in r.me.names(r.me.hand) or 'PsychicEnergy' in r.me.names(r.me.discard), True
    r = t.go('PIKACHU_LV13', 'Thunderbolt', extra=['RECYCLE_ENERGY'])
    yield 'Thunderbolt with Recycle Energy', ('RecycleEnergy' in r.me.names(r.me.hand), r.energy(0, False)), (True, [])
    r = t.go('CHARMANDER_LV12', 'Flame Tail', energy=['RAINBOW_ENERGY'] * 3)
    yield 'Rainbow Energy pays', r.damage(), 30
    r = t.go('CHARMANDER_LV12', 'Flame Tail', energy=['RECYCLE_ENERGY'] * 3, limit=30)
    yield 'Recycle Energy does not pay for colours', r.used, False
    for energy, want in ((['RAINBOW_ENERGY'], 1), (['WATER_ENERGY'], 0)):
        r = t.go('PONYTA_LV15', 'Ember', energy=energy + ['FIRE_ENERGY'], limit=60)
        yield 'Ember with ' + energy[0], r.problem or len(r.energy(0, False)), 1
    for muk, want in (('ARBOK', 100), ('MUK', 'not')):
        r = t.go('CHARIZARD_ALT_LV76', 'Fire Spin', energy=['WATER_ENERGY'] * 4, bench=[muk], limit=60)
        yield 'Energy Burn of the other Charizard with ' + muk, r.damage() if r.used else 'not', want
    # Hypno and the doll
    r = t.go('HYPNO_LV30', 'Mind Shock')
    hypno = Mon('HYPNO_LV30', t.cost('HYPNO_LV30', t.index('HYPNO_LV30', 'Mind Shock')[1]))
    for mon, want in ((hypno, 30), ('HYPNO_LV30', None)):
        a = Half(Mon('CLEFAIRY_DOLL'), [t.mon(mon)], ['BILL'], ['BILL'])
        b = Half(Mon('BLASTOISE'), [Mon('SQUIRTLE')], ['CHARIZARD'], ['BILL'], filler=['CHARIZARD'])
        before, after, problem = t.play(a, b, ['down', 'a', 'a'], t.chooser(), ['heads'], 5, 40)
        r = Result(before, after, problem, t)
        yield 'Puppet Master' + ('' if want else ' without Energy'), r.damage() if t.after else None, want


def between(t):
    """What goes on between turns and in the turn after."""
    foe = {'filler': ['CHARIZARD'], 'foe_hand': []}
    i, a1 = t.index('PIDGEY_LV10', 'Gust')
    # with and without the mark of Weezing's Power, which power_checks.py sees it leave
    for flags, status, want in ((0x88, '', 40), (0x80, '', 20), (0x88, 'asleep', 20)):
        a, b = t.halves('PIDGEY_LV10', a1, None, [], None, ['ARBOK'], Mon('CHANSEY', status='poisoned'), ['SQUIRTLE'], foe)
        weezing = Mon('WEEZING_LV26', flags=flags, status=status)
        if status:
            a.mons = [weezing, Mon('ARBOK')]
        else:
            a.mons[1] = weezing
        starts, ends, problem = t.rounds(a, b, [PASS], 't')
        # this turn's end and the opponent's: the mark goes when the user's next turn starts
        yield 'Poison Mist $%02x %s' % (flags, status), problem or starts[0][1].mons[0].hp - starts[1][1].mons[0].hp, want
    i, a1 = t.index('DARK_NINETALES', 'Mislead')
    for coins, want in (('t', 0), ('h', 1)):
        a, b = t.halves('DARK_NINETALES', a1, None, [], None, ['ARBOK'], 'CHANSEY', ['SQUIRTLE'], foe)
        starts, ends, problem = t.rounds(a, b, [(attack_keys(i), None)], coins)
        yield 'Mislead ' + coins, problem or len(starts[0][1].deck) - len(starts[1][1].deck), want
    i, a1 = t.index('GASTLY_LV13', 'Frighten')
    a, b = t.halves('GASTLY_LV13', a1, None, [], None, ['ARBOK'], 'CHANSEY', ['SQUIRTLE'], {'filler': ['CHARIZARD'], 'foe_hand': ['BILL'] * 3})
    starts, ends, problem = t.rounds(a, b, [(attack_keys(i), None)])
    yield 'no Trainers after Frighten', problem or (starts[1][1].names(starts[1][1].hand).count('Bill'), starts[1][1].ArenaCardSubstatus3 & 8), (3, 0)
    i, a1 = t.index('WEEZING_LV26', 'Gas Explosion')
    a, b = t.halves('WEEZING_LV26', a1, None, [], None, ['ARBOK'], Mon('CHANSEY', hurt=100), ['MEOWTH_LV15'], foe)
    starts, ends, problem = t.rounds(a, b, [(attack_keys(i), None)])
    yield 'Gas Explosion poisons who comes next', problem or (starts[1][1].mons[0].card.label, starts[1][1].status & 0x80), ('MeowthLv15', 0x80)


def twins(t):
    """The three that have the name and level of a card of the first game."""
    for coins, left in (('t', 4), ('ht', 3), ('hhht', 1), ('hhhhhht', 1)):
        r = t.go('MOLTRES_GB2_LV37', 'Dry Up', foe=Mon('BLASTOISE', ['WATER_ENERGY'] * 2 + ['RAINBOW_ENERGY', 'FIRE_ENERGY']), picks=[0], coins=coins)
        yield 'Dry Up in the Arena, ' + coins, r.problem or (len(r.energy(0)), r.damage(), 'Fire' in r.energy(0)), (left, 0, True)
    r = t.go('MOLTRES_GB2_LV37', 'Dry Up', foe='BLASTOISE', foe_bench=['PIKACHU_LV12', Mon('SQUIRTLE', ['FIRE_ENERGY', 'WATER_ENERGY'])], picks=[2], coins='hht')
    yield 'Dry Up on the Bench', r.problem or r.energy(2), ['Fire']
    r = t.go('MOLTRES_GB2_LV37', 'Dry Up', foe=Mon('BLASTOISE', ['FIRE_ENERGY']), limit=30)
    yield '    not without Water Energy', r.used, False
    yield 'Fire Wing', t.go('MOLTRES_GB2_LV37', 'Fire Wing').damage(), 50
    for k in range(3):
        r = t.go('MAGNEMITE_GB2_LV15', 'Superconductivity', foe='GYARADOS', foe_bench=['SQUIRTLE', 'PSYDUCK'], picks=[k])
        yield 'Superconductivity at %d' % k, r.damages(), [10 * (i == k) for i in range(3)]
    for coins, n in (('t', 0), ('ht', 1), ('hhht', 3)):
        r = t.go('MEOWTH_GB2_LV14', 'Clear Profit', coins=coins)
        yield 'Clear Profit ' + coins, r.problem or (len(r.me.hand) - len(r.me0.hand), r.damage()), (n, 0)
    yield 'Scratch', t.go('MEOWTH_GB2_LV14', 'Scratch').damage(), 10


PARTS = (twins, powers, states, between, grass, fire, water, lightning, fighting, psychic, colorless, food, later, defended)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--only', nargs='*')
    ap.add_argument('--verbose', action='store_true')
    args = ap.parse_args()
    t = New(*read_cards())
    bad = total = 0
    for part in PARTS:
        if args.only and part.__name__ not in args.only:
            continue
        for name, got, want in part(t):
            total += 1
            bad += got != want
            if got != want or args.verbose:
                print('%-5s %s: %s%s' % ('ok' if got == want else 'WRONG', name, got, '' if got == want else ', not %s' % (want,)), flush=True)
    print('%d cases, %d wrong' % (total, bad))
    if not bad and not args.only:
        Path(__file__).with_suffix('.txt').write_text(
            ''.join('%d %s\n' % (n, name) for n in sorted(HERE) for name in sorted(HERE[n])))
    sys.exit(bad > 0)


if __name__ == '__main__':
    main()
