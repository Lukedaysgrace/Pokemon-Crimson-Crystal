#!/usr/bin/env python3
"""Whole duels with a player who presses anything.

usage: monkey.py [--deck N ...] [--player N] [--seeds N] [--first-seed N]

Against each opponent's deck (9-52) in tcg_standalone.gbc (make tcg-standalone), with real
buttons for the player's side: cards are looked at, played, taken back, used where they
can't be, and turns end in every way there is. Each time the menu comes up the whole table
has to add up (Side.wrong), and the duel has to go on to an end.
"""

import argparse
import random
import sys

from card_effects import read_cards
from lockstep import ROOT, Port, symbols
from scene import Side, read_all


class Player:
    def __init__(self, cards, ids, deck, player, seed):
        self.rnd = random.Random('%s %s %s' % (deck, player, seed))
        args = argparse.Namespace(deck=deck, player=player, prizes=self.rnd.choice((2, 3, 4, 6)), theme=0x15,
                                  rng=[self.rnd.randrange(256) for _ in range(3)])
        self.g = Port(ROOT / 'tcg_standalone.gbc', symbols(ROOT / 'tcg/bin/tcg.sym'), args, None)
        self.m = self.g.pb.memory
        self.g.settle = 9
        self.all = read_all(ids)
        self.wrong, self.turn, self.used = [], 0, {}
        for name in ('MainDuelLoop', 'DuelMainInterface'):
            for b in self.g.hook_banks(*self.g.sym[name]):
                self.g.pb.hook_register(b, self.g.sym[name][1], lambda _: self.look(), None)
        for name in ('PlayTrainerCard', 'UsePokemonPower', 'PlayPokemonCard', 'PlayEnergyCard', 'PlayAttackAnimation_DealAttackDamage',
                     'AttemptRetreat'):
            for b in self.g.hook_banks(*self.g.sym[name]):
                self.g.pb.hook_register(b, self.g.sym[name][1], lambda _, n=name: self.used.__setitem__(n, self.used.get(n, 0) + 1), None)

    def at(self, name):
        return self.g.sym[name][1]

    def look(self):
        if self.g.read('wDuelTurns') == 0 and not self.g.read('wPlayerNumberOfPokemonInPlayArea'):
            return
        for who in ('wPlayer', 'wOpponent'):
            side = Side(self, who)
            if side.mons and not any(s >= 60 for s in side.slots[:side.count]):
                for w in side.wrong():
                    text = '%s, turn %d: %s' % (who[1:], self.g.read('wDuelTurns'), w)
                    if text not in self.wrong:
                        self.wrong.append(text)

    def play(self, limit):
        g, rnd, last, still = self.g, self.rnd, None, 0
        mood = 0
        for n in range(limit):
            where = g.wait()
            if where == 'finished':
                return n, None
            if where.startswith('stuck'):
                return n, where
            if self.wrong:
                return n, None
            state = g.state()
            still = still + 1 if state == last else 0
            last = state
            if still > 1200:
                return n, 'nothing happens any more at %s, %s' % (where, g.callers()[:5])
            if where in ('DisplayCardPage', 'OpenGlossaryScreen') or still > 25 and rnd.random() < .5:
                g.press('b' if where == 'DisplayCardPage' else rnd.choice(('b', 'down', 'down', 'right')))  # out of what is only for looking at
                continue
            if n % 40 == 0:
                mood = rnd.random()
            if where in ('HandleDuelMenuInput', 'PrintDuelMenuAndHandleInput') and rnd.random() < .8:
                if rnd.random() < .08:
                    g.press(rnd.choice(('select', 'start')))
                    continue
                # Hand, Attack, Check, Pkmn Power, Retreat, Done: in three columns
                want, now = rnd.choices(range(6), (50, 10, 6, 14, 7, 13))[0], g.read('wCurMenuItem')
                for key in ['right'] * ((want // 2 - now // 2) % 3) + ['down'] * (want % 2 != now % 2) + ['a']:
                    g.press(key)
                continue
            if mood < .15:
                g.press(rnd.choice(('a', 'b', 'down', 'up', 'left', 'right', 'start', 'select')))
            else:
                g.press(rnd.choice(['a'] * 9 + ['down'] * 4 + ['b'] * 2 + ['up', 'left', 'right', 'right']))
        return limit, 'not over after %d buttons (turn %d)' % (limit, g.read('wDuelTurns'))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--deck', type=int, nargs='*')
    ap.add_argument('--player', type=int)
    ap.add_argument('--seeds', type=int, default=1)
    ap.add_argument('--first-seed', type=int, default=0)
    ap.add_argument('--presses', type=int, default=20000)
    args = ap.parse_args()
    cards, ids = read_cards()
    bad = runs = 0
    total = {}
    for deck in args.deck or range(9, 53):
        for seed in range(args.first_seed, args.first_seed + args.seeds):
            player = args.player or random.Random('%s %s' % (deck, seed)).choice(range(9, 53))
            p = Player(cards, ids, deck, player, seed)
            presses, problem = p.play(args.presses)
            problems = p.wrong + ([problem] if problem else [])
            runs += 1
            bad += bool(problems)
            for k, v in p.used.items():
                total[k] = total.get(k, 0) + v
            print('deck %d seed %d with %d: %d buttons, turn %d, result %s, %s' % (
                deck, seed, player, presses, p.g.read('wDuelTurns'), p.g.read('wDuelFinished'), '; '.join(problems)[:600] or 'ok'), flush=True)
            p.g.pb.stop(save=False)
    print('used by both sides:', total)
    print('%d duels, %d with something wrong' % (runs, bad))
    sys.exit(bad > 0)


if __name__ == '__main__':
    main()
