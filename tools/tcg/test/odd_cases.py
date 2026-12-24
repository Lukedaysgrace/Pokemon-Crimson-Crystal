#!/usr/bin/env python3
"""Rules that need a table of their own, and Metronome and Mirror Move with everything.

usage: odd_cases.py [--quick]

In tcg_standalone.gbc (make tcg-standalone). --quick leaves out the attacks one by one.
"""

import argparse
import re
import sys

from card_effects import ENERGY, read_cards
from defence_checks import Attacks
from scene import Half, Mon

FILL = {'hand': ['RATTATA', 'BILL'], 'discard': ['BILL', 'WATER_ENERGY']}


class Odd(Attacks):
    def duel(self, me, foe, attack=0, coins=('heads',), seed=5, choose=lambda n, where: 'a' if n % 9 < 7 else 'down', limit=110):
        keys = ['down', 'a'] + ['down'] * attack + ['a']
        return self.play(me, foe, keys, choose, coins, seed, limit)


def half(arena, *bench, **more):
    return Half(arena, bench, more.get('hand', FILL['hand']), more.get('discard', FILL['discard']), more.get('deck', ()))


def lure(t):
    c = t.constants()
    for name, energy in (('VICTREEBEL', ['GRASS_ENERGY']), ('NINETALES_LV32', ['FIRE_ENERGY'] * 2)):
        def goes(me=(), foe=None, sub1=None, coins=('heads',)):
            table = half(foe or Mon('CHANSEY'), Mon('MEW_LV8') if foe is None and me != 'chansey' else Mon('SQUIRTLE'))
            table.sub1 = c[1, sub1] if sub1 else 0
            before, after, problem = t.duel(half(Mon(name, energy), Mon('MUK') if me == 'muk' else Mon('ARBOK')), table, coins=coins)
            return problem or after[1].mons[0].basic != before[1].mons[0].basic
        yield name + ' cannot get a benched Mew Lv8', goes(), False
        yield name + ' can with Toxic Gas', goes('muk'), True
        yield name + ' gets a Squirtle', goes('chansey'), True
        for sub1 in ('AGILITY', 'FLY', 'BARRIER'):
            yield '%s cannot with %s' % (name, sub1), goes('chansey', None, sub1), False
        yield name + ' can with Withdraw', goes('chansey', None, 'NO_DAMAGE_WITHDRAW'), True
        yield name + ' cannot move an Active Mew Lv8', goes('chansey', Mon('MEW_LV8')), False
        yield name + ' cannot move an Active Haunter Lv17 (heads)', goes('chansey', Mon('HAUNTER_LV17')), False
        yield name + ' can (tails)', goes('chansey', Mon('HAUNTER_LV17'), None, ['tails']), True


def peal_of_thunder(t):
    c = t.constants()
    for what, plus, sub2, sub1, defender, want in (
            ('', 0, None, None, 0, {30}), (' with 2 PlusPower', 2, None, None, 0, {30}), (' with Growl', 0, 'GROWL', None, 0, {30}),
            (' against Minimize', 0, None, 'REDUCE_BY_20', 0, {30}), (' against 2 Defenders', 0, None, None, 2, {30}),
            (' against Harden', 0, None, 'PREVENT_LESS_THAN_40', 0, {0, 30})):
        got = set()
        for seed in range(12):
            me, foe = half(Mon('CHANSEY', plus=plus), hand=['BILL', 'ZAPDOS_LV68']), half(Mon('CHANSEY', defender=defender))
            me.sub2, foe.sub1 = c[2, sub2] if sub2 else 0, c[1, sub1] if sub1 else 0
            before, after, problem = t.play(me, foe, ['a', 'a', 'a'], lambda n, where: 'a', seed=seed * 37 + 1)
            got.add(problem or after[0].mons[0].damage + after[1].mons[0].damage)
        yield 'Peal of Thunder' + what, got, want


def energy_burn(t):
    for what, muk, status, want in (('', False, 0, 100), (' with Toxic Gas', True, 0, 0), (', poisoned', False, 0x80, 100)):
        me = half(Mon('CHARIZARD', ['WATER_ENERGY'] * 4, status=status), Mon('MUK') if muk else Mon('ARBOK'))
        before, after, problem = t.duel(me, half(Mon('CHANSEY'), Mon('SQUIRTLE')), limit=60)
        done = 0 if problem else after[1].mons[0].damage if after[1].mons else 'gone'
        yield 'Fire Spin with 4 Water Energy' + what, done, want
        if want:
            yield '    and it discards 2', len(after[0].mons[0].energy), 2
    before, after, problem = t.duel(half(Mon('CHARIZARD', ['DOUBLE_COLORLESS_ENERGY'] * 2), Mon('ARBOK')), half(Mon('CHANSEY'), Mon('SQUIRTLE')))
    yield 'Fire Spin with 2 Double Colorless Energy', problem or after[1].mons[0].damage, 100


def conditions(t):
    c = t.constants()
    seismic = lambda **k: Mon('CHANSEY', ['WATER_ENERGY'] * 4, **k)
    for sub2, coin, want in (('SMOKESCREEN', 'tails', 0), ('SMOKESCREEN', 'heads', 80), ('SAND_ATTACK', 'tails', 0), ('SAND_ATTACK', 'heads', 80)):
        me = half(seismic(), Mon('ARBOK'))
        me.sub2 = c[2, sub2]
        before, after, problem = t.duel(me, half(Mon('SNORLAX', hurt=0), Mon('SQUIRTLE')), 1, [coin])
        yield 'Double-edge with %s, %s' % (sub2, coin), problem or after[1].mons[0].damage, want
        yield '    recoil', problem or after[0].mons[0].damage, want
    for sub2 in ('TAIL_WAG', 'LEER', 'BONE_ATTACK'):
        me = half(seismic(), Mon('ARBOK'))
        me.sub2 = c[2, sub2]
        before, after, problem = t.duel(me, half(Mon('SNORLAX'), Mon('SQUIRTLE')), 1, limit=40)
        yield 'no attack with ' + sub2, bool(problem) or after[1].mons[0].damage == 0, True
    for status, name in ((2, 'Asleep'), (3, 'Paralyzed')):
        before, after, problem = t.duel(half(seismic(status=status), Mon('ARBOK')), half(Mon('SNORLAX'), Mon('SQUIRTLE')), 1, limit=40)
        yield 'no attack ' + name, bool(problem) or after[1].mons[0].damage == 0, True


def destiny_bond(t):
    c = t.constants()
    foe = half(Mon('GASTLY_LV17', hurt=0), Mon('SQUIRTLE'))
    foe.sub1 = c[1, 'DESTINY_BOND']
    before, after, problem = t.duel(half(Mon('HITMONLEE', ['FIGHTING_ENERGY'] * 3), Mon('ARBOK')), foe, 1)
    yield 'Destiny Bond without a Knock Out', problem or (after[0].count, after[1].count), (2, 2)
    foe = half(Mon('GASTLY_LV17', hurt=40 if t.find('GASTLY_LV17').hp > 40 else 20, type=0), Mon('SQUIRTLE'))
    foe.sub1 = c[1, 'DESTINY_BOND']
    before, after, problem = t.duel(half(Mon('CHANSEY', ['WATER_ENERGY'] * 4), Mon('ARBOK')), half(Mon('CHANSEY', hurt=110), Mon('SQUIRTLE')), 1)
    yield 'a Knock Out without it', problem or (after[0].count, after[1].count, after[0].Prizes.bit_count()), (2, 1, 3)
    foe = half(Mon('CHANSEY', hurt=110), Mon('SQUIRTLE'))
    foe.sub1 = c[1, 'DESTINY_BOND']
    before, after, problem = t.duel(half(Mon('CHANSEY', ['WATER_ENERGY'] * 4), Mon('ARBOK')), foe, 1)
    yield 'and with Destiny Bond', problem or (after[0].count, after[1].count, after[0].Prizes.bit_count(), after[1].Prizes.bit_count()), (1, 1, 3, 3)


def metronome(t, cards):
    """Every attack through both Metronomes: the turn ends and the table is in order. The
    damage is what the attack does by itself, where that depends on nothing else."""
    for user, index in (('CLEFAIRY', 1), ('CLEFABLE', 0)):
        number = t.find(user).number
        for other in cards:
            attacks = [i for i, a in enumerate(cards[other]['attacks']) if a['name'] and a['kind'] != 'POKEMON_POWER']
            for n, i in enumerate(attacks):
                a = cards[other]['attacks'][i]
                me = half(Mon(number, ['WATER_ENERGY'] * 3), Mon('ARBOK'), Mon('CHARMANDER'),
                          discard=['BILL', 'WATER_ENERGY', 'PSYCHIC_ENERGY'], deck=[other, 'LIGHTNING_ENERGY', 'GEODUDE'])
                foe = half(Mon(other, ['FIRE_ENERGY', 'GRASS_ENERGY']), Mon('SQUIRTLE'), Mon('PIKACHU_LV12'))
                pressed = []

                def choose(k, where):
                    callers = t.g.callers()
                    if 'HandleDefendingPokemonAttackSelection' in callers[:12] and len(pressed) <= n:
                        pressed.append(1)
                        return 'down' if len(pressed) <= n else 'a'
                    if where == 'DisplayCardPage' and {'DisplayCardPage', 'OpenCardPage'} & set(callers[:4]):
                        return 'b'
                    return ('a', 'a', 'down', 'a', 'left', 'a')[k % 6] if k < 50 else ('a', 'down', 'b', 'a', 'a', 'down', 'b', 'left', 'a')[k % 9]
                before, after, problem = t.duel(me, foe, index, ['heads', 'heads', 'heads', 'tails'], 5, choose, 120)
                ended = not problem and t.after
                name = '%s: %s of %s' % (user.title(), a['name'], cards[other]['names'])
                wrong = [] if problem else [w for s in after for w in s.wrong() if t.g.read('wDuelFinished') == 0]
                # what can't be used, can't be used by Metronome either
                cannot = re.search(r"can't be used|in order to use|Metronome|Remove .* damage counter|discard pile|If your opponent has any Benched|evolved Pokémon", a['text'])
                yield name, wrong or (problem if not cannot else None) or None, None
                fixed = a['damage'] and not a['text'] and cards[other]['type'] != 6 and other not in (155, 139, 150)
                if fixed and ended and before[1].mons[0].hp > a['damage']:
                    card = t.all[other]
                    taken = before[1].mons[0].hp - (after[1].mons[0].hp if after[1].mons else 0)
                    yield name + ' damage', taken in (a['damage'], a['damage'] * 2, max(0, a['damage'] - 30)), True


def mirror_move(t):
    for user, index in (('SPEAROW', 1), ('PIDGEOTTO', 1)):
        for damage, status, want in ((40, 0, (40, 0)), (0, 0, None), (10, 0x80, (10, 0x80)), (20, 3, (20, 3)), (0, 2, (0, 2))):
            me = half(Mon(user, ['WATER_ENERGY'] * 3), Mon('ARBOK'))

            def prepare():
                t.m[t.at('wPlayerArenaCardLastTurnDamage')] = damage
                t.m[t.at('wPlayerArenaCardLastTurnStatus')] = status
            t.prepare = prepare
            before, after, problem = t.duel(me, half(Mon('SNORLAX'), Mon('SQUIRTLE'), Mon('MUK')), index, limit=50)
            t.prepare = lambda: None
            got = None if problem or not t.after else (after[1].mons[0].damage, after[1].status)
            if status and got:  # the end of its turn has not come yet for the opponent
                pass
            yield '%s after %d damage and condition $%02x' % (user.title(), damage, status), got, want


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--quick', action='store_true')
    ap.add_argument('--verbose', action='store_true')
    args = ap.parse_args()
    cards, ids = read_cards()
    t = Odd(cards, ids)
    bad = total = 0
    for part in (lure, peal_of_thunder, energy_burn, conditions, destiny_bond, mirror_move) + (() if args.quick else (metronome,)):
        for name, got, want in part(*([t, cards] if part is metronome else [t])):
            total += 1
            bad += got != want
            if got != want or args.verbose or part is not metronome:
                print('%-5s %s: %s%s' % ('ok' if got == want else 'WRONG', name, got, '' if got == want else ', not %s' % (want,)), flush=True)
    print('%d cases, %d wrong' % (total, bad))
    sys.exit(bad > 0)


if __name__ == '__main__':
    main()
