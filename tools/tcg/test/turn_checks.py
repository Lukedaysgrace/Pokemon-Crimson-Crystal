#!/usr/bin/env python3
"""What happens between turns, and what stops an attack.

usage: turn_checks.py [--runs N] [--first N] [--verbose]

On random tables in tcg_standalone.gbc (make tcg-standalone) the player ends the turn, or
attacks with a condition. By the rules: poison takes 10 or 20 HP from each Arena, a coin
wakes who sleeps, paralysis is over at the end of its own turn, PlusPower goes at the end
of the turn and the other side's Defenders with it, whoever has no HP left is Knocked Out
and costs a Prize (but not a Doll or a Fossil), and the last Prize or the last Pokemon
ends the duel. If both win at once it is a draw, unless one of them does in both ways.
Asleep and Paralyzed Pokemon can't attack, and a Confused one hits itself
for 20 if the coin is tails.
"""

import argparse
import random
import sys

from card_effects import read_cards
from scene import DISCARD, Scenes
from trainer_checks import Dealer


class Turns(Scenes):
    def __init__(self, *args):
        super().__init__(*args)
        self.later = None
        self.hook('MainDuelLoop.between_turns', lambda _: self.start_of_end())
        # the next turn, or the end of the duel
        self.hook('MainDuelLoop.next_turn', lambda _: self.done_now())
        self.hook('MainDuelLoop.duel_finished', lambda _: self.done_now())

    def end(self, _):
        pass

    def main(self, _):
        pass

    def start_of_end(self):
        if self.first is None:
            self.first = self.sides()

    def done_now(self):
        if self.after is None:
            self.after = self.sides()
            self.result = self.g.read('wDuelFinished')

    def run(self, me, foe, keys, coins, seed):
        self.prepare = lambda: setattr(self, 'first', None)
        self.result = 0
        before, after, problem = self.play(me, foe, keys, lambda n, where: 'a' if n % 7 < 5 else 'down' if n % 2 else 'b', coins, seed)
        return before, self.first, self.after, problem or (None if self.after else 'the turn never ended')


def between(table, a, b, heads, bad):
    """a: at the end of the turn, b: when the next one starts. For (player, opponent)."""
    prizes = [side.Prizes.bit_count() for side in a]
    out = [False, False]
    for n, (x, y) in enumerate(zip(a, b)):
        who = 'the player' if n == 0 else 'the opponent'
        now = {m.basic: m for m in y.mons}
        for i, old in enumerate(x.mons):
            hurt = 0
            if i == 0 and x.status & 0xf0:
                hurt = 20 if x.status & 0x40 else 10
            new = now.get(old.basic)
            gone = {j for j in old.cards if x.card(j).label == ('PlusPower' if n == 0 else 'Defender')}
            if old.hp <= hurt:
                if new and b[0].table.result == 0:
                    bad('%s: %s has %d HP and is still there' % (who, old.card.label, old.hp))
                if not old.card.trainer:
                    prizes[1 - n] -= 1
                back = {j for j in old.cards if x.card(j).label == 'RecycleEnergy'}
                if new is None and not (old.cards - back <= y.discard and back <= y.hand):
                    bad('%s: %s of %s are not in the discard pile' % (who, y.names(old.cards - y.discard), old.card.label))
                out[n] = len(x.mons) == 1
                continue
            if new is None:
                bad('%s: %s is gone with %d HP and %d damage' % (who, old.card.label, old.hp, hurt))
                continue
            if new.hp != old.hp - hurt:
                bad('%s: %s has %d HP, not %d' % (who, old.card.label, new.hp, old.hp - hurt))
            if new.cards != old.cards - gone:
                bad('%s: %s has %s, not %s' % (who, old.card.label, y.names(new.cards), y.names(old.cards - gone)))
            if any(y.place[j] != DISCARD for j in gone):
                bad('%s: PlusPower or Defender are not in the discard pile' % who)
            if i == 0:
                status = x.status
                if status & 0xf == 2 and heads or status & 0xf == 3 and n == 0:
                    status &= 0xf0
                if y.mons[0].basic == old.basic and y.status != status:
                    bad('%s: condition was $%02x and is $%02x, not $%02x' % (who, x.status, y.status, status))
    prizes = [max(0, p) for p in prizes]
    won = [out[1] + (not prizes[0]), out[0] + (not prizes[1])]  # in how many ways
    if [s.Prizes.bit_count() for s in b] != prizes and not any(won):
        bad('Prizes are %s, not %s' % ([s.Prizes.bit_count() for s in b], prizes))
    want = 0 if not any(won) else 3 if won[0] == won[1] else 1 if won[0] > won[1] else 2
    if table.result != want:
        bad('the duel is %s, not %s (Prizes %s, without Pokemon %s)' % (*[['going on', 'won', 'lost', 'a draw'][r] for r in (table.result, want)], prizes, out))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--runs', type=int, default=200)
    ap.add_argument('--first', type=int, default=0)
    ap.add_argument('--verbose', action='store_true')
    args = ap.parse_args()
    table = Turns(*read_cards())
    dealer = Dealer(table)
    counts, wrong = {}, 0
    for seed in range(args.first, args.first + args.runs):
        rnd = random.Random(seed)
        me, foe = dealer.half(rnd), dealer.half(rnd)
        for half in (me, foe):
            half.prizes = half.prizes[:rnd.choice((1, 1, 2, 3, 4))]
            half.mons[0].defender = rnd.choice((0, 0, 1, 2))
            for m in half.mons[1:]:
                m.defender = int(rnd.random() < .3)
            if rnd.random() < .5:
                half.mons[0].status = (0 if half.mons[0].status == '' else half.mons[0].status) | rnd.choice((0x80, 0xc0)) \
                    if not table.find(half.mons[0].card).trainer else 0
            if rnd.random() < .3:
                half.mons[0].hurt = table.find(half.mons[0].card).hp - 10
        me.mons[0].plus = rnd.choice((0, 0, 1, 2))
        heads = rnd.random() < .5
        problems = []
        status = me.mons[0].status or 0
        kind = 'done'
        if seed % 4 == 0 and not table.find(me.mons[0].card).trainer:  # Tackle, with a condition or without
            kind = {0: 'attack', 1: 'confused', 2: 'asleep', 3: 'paralyzed'}[status & 3]
            me.mons[0].card = card = table.by_label['Chansey']
            me.mons[0].hurt = 0
            me.mons[0].energy = ['WATER_ENERGY'] * 4
            me.mons[0].breeder = False
            me.sub1 = 0
        keys = ['right', 'right', 'down', 'a'] if kind in ('done', 'asleep', 'paralyzed') else ['down', 'a', 'down', 'a']
        if kind in ('asleep', 'paralyzed'):  # try to, and then end the turn
            keys = ['down', 'a', 'a', 'b', 'b', 'right', 'right', 'a', 'b', 'a']
        before, first, after, problem = table.run(me, foe, keys, ['heads' if heads else 'tails'], seed + 1)
        counts[kind] = counts.get(kind, 0) + 1
        if not problem and table.result:
            what = {1: 'won', 2: 'lost', 3: 'a draw'}[table.result]
            counts[what] = counts.get(what, 0) + 1
        if problem:
            problems.append(problem)
        else:
            if kind == 'confused' and not heads:
                # its own weakness doesn't count for Chansey, and PlusPower does
                want = 20 + 10 * me.mons[0].plus - 20 * me.mons[0].defender
                if first[0].mons[0].hp != before[0].mons[0].hp - max(0, want):
                    problems.append('it hit itself for %d, not %d' % (before[0].mons[0].hp - first[0].mons[0].hp, want))
                if [m.hp for m in first[1].mons] != [m.hp for m in before[1].mons]:
                    problems.append('the attack went on')
            if kind in ('done', 'asleep', 'paralyzed') and [m.hp for s in first for m in s.mons] != [m.hp for s in before for m in s.mons]:
                problems.append('something was hurt')
            if len(first[0].mons) == len(before[0].mons) and len(first[1].mons) == len(before[1].mons):
                between(table, first, after, heads, problems.append)
            if not table.result:
                problems += [who + w for who, side in zip(('', "the other's "), after) for w in side.wrong()]
        if problems:
            wrong += 1
            print('run %d (%s): %s' % (seed, kind, '; '.join(problems)[:500]), flush=True)
            if args.verbose:
                show = lambda h: [(table.find(m.card).label, m.hurt, m.status, m.plus, m.defender) for m in h.mons] + [len(h.prizes)]
                print('   ', show(me), '\n   ', show(foe), heads, table.pressed)
    print(counts)
    print('%d turns, %d wrong' % (args.runs, wrong))
    sys.exit(wrong > 0)


if __name__ == '__main__':
    main()
