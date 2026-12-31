#!/usr/bin/env python3
"""Is the duel's table still drawn right after everything that happens on it?

usage: screen_checks.py [--deck N ...] [--seeds N] [--first-seed N] [--new] [--pictures DIR]

Plays duels with random buttons like monkey.py, in tcg_standalone.gbc (make tcg-standalone).
Whenever the duel menu comes up, the screen is compared with what it looks like once a
card's page has been opened over it and closed again, which draws everything anew.
"""

import argparse
import io
import random
import sys
from pathlib import Path

import numpy as np
from PIL import Image

import monkey
from card_effects import read_cards
from new_decks import Decks
from scene import read_all

MENUS = ('HandleDuelMenuInput', 'PrintDuelMenuAndHandleInput')
# the cursor's places in the menu blink
CURSOR = [(x, y) for x in (0, 1, 2, 7, 8, 13, 14) for y in (13, 14, 15, 16)]


class Player(monkey.Player):
    def __init__(self, *args, pictures=None):
        super().__init__(*args)
        self.pictures, self.checks, self.seen = pictures, 0, None
        self.label = '%s-%s-%s' % args[2:5]
        self.real_wait, self.g.wait = self.g.wait, self.wait

    def wait(self, *args):
        where = self.real_wait(*args)
        if where in MENUS and self.g.read('wDuelTurns'):
            state = self.g.state()[0], self.g.read('hWhoseTurn')
            if state != self.seen:
                self.seen = state
                self.check()
        return where

    def cells(self, a, b):
        diff = (a != b).any(axis=2)
        return [(x, y) for y in range(18) for x in range(20)
                if (x, y) not in CURSOR and diff[y * 8:y * 8 + 8, x * 8:x * 8 + 8].any()]

    def check(self):
        g = self.g
        back = io.BytesIO()
        g.pb.save_state(back)
        before = g.picture()
        g.press('start')
        where = self.real_wait()
        for _ in range(8):
            g.press('b')
            where = self.real_wait()
            if where in MENUS:
                break
        after = g.picture()
        self.checks += 1
        bad = self.cells(before, after)
        if where not in MENUS:
            self.wrong.append('turn %d: the card page led to %s' % (g.read('wDuelTurns'), where))
        elif bad:
            self.wrong.append('turn %d: %d cells change when drawn anew, %s' % (g.read('wDuelTurns'), len(bad), bad[:6]))
            if self.pictures:
                Image.fromarray(np.hstack([before, after])).resize((960, 432), 0).save(
                    self.pictures / ('%s-%d.png' % (self.label, g.read('wDuelTurns'))))
        back.seek(0)
        g.pb.load_state(back)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--deck', type=int, nargs='*')
    ap.add_argument('--seeds', type=int, default=1)
    ap.add_argument('--first-seed', type=int, default=0)
    ap.add_argument('--presses', type=int, default=20000)
    ap.add_argument('--new', action='store_true', help="decks of the second game's cards")
    ap.add_argument('--pictures', type=Path)
    args = ap.parse_args()
    if args.pictures:
        args.pictures.mkdir(parents=True, exist_ok=True)
    cards, ids = read_cards()
    maker = Decks(read_all(ids), cards)
    groups = maker.covering()
    bad = runs = 0
    for deck in args.deck or (range(len(groups)) if args.new else range(9, 53)):
        for seed in range(args.first_seed, args.first_seed + args.seeds):
            player, decks = random.Random('%s %s' % (deck, seed)).choice(range(9, 53)), None
            if args.new:
                player = (deck + 5 + seed) % len(groups)
                decks = maker.build(groups[deck], 'p%d %d' % (deck, seed)), maker.build(groups[player], 'o%d %d' % (deck, seed))
            p = Player(cards, ids, 9 if args.new else deck, 9 if args.new else player, seed + deck * 100 * args.new, decks,
                       pictures=args.pictures)
            presses, problem = p.play(args.presses)
            runs += 1
            bad += bool(p.wrong)
            print('deck %d seed %d: %d buttons, turn %d, %d looks, %s' % (
                deck, seed, presses, p.g.read('wDuelTurns'), p.checks, '; '.join(p.wrong)[:600] or 'ok'), flush=True)
            p.g.pb.stop(save=False)
    print('%d duels, %d with something wrong' % (runs, bad))
    sys.exit(bad > 0)


if __name__ == '__main__':
    main()
