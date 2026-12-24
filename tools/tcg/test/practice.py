#!/usr/bin/env python3
"""Play Sam's practice duel as Dr. Mason says, in the original and the port together.

    practice.py ORIGINAL.gbc ORIGINAL.sym [--port tcg_standalone.gbc] [--shots DIR]

It is the one duel with a script of its own: decks that are not shuffled, instructions
every turn and a check that they were followed.
"""

import argparse
import signal
import sys
from pathlib import Path

import numpy as np
from PIL import Image

from lockstep import ROOT, Original, Port, compare, configuration, deck_cards, hung, symbols
from staged import Stage

ARENA, BENCH1, BENCH2 = 0, 1, 2
WATER, PSYCHIC = 3, 6
# what to play and where, and which attack to use, turn by turn
TURNS = [
    ([(WATER, ARENA)], 0),
    ([('SEAKING', ARENA), (PSYCHIC, ARENA)], 1),
    ([(WATER, BENCH1)], 0),
    ([('DROWZEE', None), (WATER, BENCH2)], 1),
    ([(WATER, ARENA)], 0),
    ([('POTION', ARENA), (WATER, ARENA)], 0),
    ([('STARMIE', ARENA)], 1),
    ([], 1),
]


def card_ids():
    out, value = {}, 0
    for line in (ROOT / 'tcg/src/constants/card_constants.asm').read_text().splitlines():
        words = line.split()
        if len(words) > 1 and words[0] == 'const':
            value += 1
            out[words[1]] = value
    return out


class Practice:
    def __init__(self, args):
        osym, psym = symbols(args.sym), symbols(args.port_sym)
        data = Path(args.rom).read_bytes()
        args.deck, args.player, args.prizes, args.theme, args.rng = 0, 5, 0, 0x15, [1, 2, 3]
        c = configuration(osym, data, 0)
        port = {'wOpponentPortrait': c[1], 'wOpponentName': (c[2], c[3]), 'wNPCDuelPrizes': c[4],
                'wDuelTheme': c[5] or 2, 'wMatchStartTheme': args.theme,
                'deck': deck_cards(args.sym, args.rom, args.player)}
        self.old, self.new = Original(args.rom, osym, args, port), Port(args.port, psym, args, port)
        self.games = self.old, self.new
        for g in self.games:
            g.settle = 40
        self.ids, self.args, self.pictures, self.shots, self.missed = card_ids(), args, 0, [], 0

    def look(self):
        signal.alarm(180)
        places = [g.wait() for g in self.games]
        # before the duel starts its RAM still holds whatever was there
        problems = [] if 'Duel_Init' in self.old.callers() else compare(*self.games)
        # the Pokemon that the last attack knocks out isn't Paralyzed any more: the port does that like the second game
        problems = [x for x in problems if x != 'duel RAM at c3f0 c3f5']
        if places[0] != places[1] and not self.old.places & self.new.places:
            problems.append('original at %s, port at %s' % tuple(places))
        if problems:
            raise SystemExit('DIFFERENT in turn %d: %s' % (self.old.read('wDuelTurns'), problems))
        if places[0] == 'finished' or places[0].startswith('stuck'):
            return places[0]
        self.pictures += 1
        if not Stage.same_picture(self):
            self.missed += 1
            print('picture differs in turn', self.old.read('wDuelTurns'), 'at', places[0])
        self.shots.append(Image.fromarray(self.new.picture()))
        return places[0]

    def press(self, key):
        for g in self.games:
            g.press(key)
        return self.look()

    def in_list(self, where):
        callers = self.old.callers()
        return 'DisplayCardList' in callers and where not in (
            'WaitForWideTextBoxInput', 'WaitForPlayerToAdvanceText', 'WaitForButtonAorB') \
            and 'CardListItemSelectionMenu' not in callers

    @property
    def in_menu(self):
        return 'PrintDuelMenuAndHandleInput' in self.old.callers()[:4] and self.old.read('hWhoseTurn') == 0xC2

    def to_menu(self):
        where = self.look()
        for _ in range(200):
            if where == 'finished' or self.in_menu:
                return where
            where = self.press('a')
        raise SystemExit('lost at ' + where)

    def menu(self, item):
        now = self.old.read('wCurMenuItem')
        if now % 2 != item % 2:
            self.press('down')
        while self.old.read('wCurMenuItem') // 2 != item // 2:
            self.press('right')
        return self.press('a')

    def choose_card(self, card):
        card = self.ids.get(card, card)
        deck = self.old.read('wPlayerDeck', 60)
        shown = self.old.read('wDuelTempList', 60)
        shown = [deck[n] for n in shown[:shown.index(0xFF)]]
        for _ in range(shown.index(card)):
            self.press('down')
        self.press('a')

    def play(self, card, target):
        self.menu(0)
        self.choose_card(card)
        self.press('a')  # PLAY
        if target is not None:
            for _ in range(target):
                self.press('down')
            self.press('a')
        self.to_menu()

    def set_up(self):
        where = self.look()
        for card in ('GOLDEEN', 'STARYU'):
            for _ in range(60):
                if self.in_list(where):
                    break
                where = self.press('a')
            self.choose_card(card)
            where = self.press('a')
        for _ in range(60):
            if self.in_list(where):
                break
            where = self.press('a')
        self.press('b')

    def run(self):
        self.set_up()
        for number, (cards, attack) in enumerate(TURNS):
            if self.to_menu() == 'finished':
                break
            for card, target in cards:
                self.play(card, target)
            self.menu(1)
            if attack:
                self.press('down')
            self.press('a')
        where = self.to_menu()
        print('practice duel: %s after turn %d, result %s/%s, %d pictures compared, %d differ' % (
            where, self.old.read('wDuelTurns'), self.old.result(), self.new.result(), self.pictures, self.missed))
        return where == 'finished' and self.old.result() == self.new.result() and not self.missed


def main():
    signal.signal(signal.SIGALRM, hung)
    ap = argparse.ArgumentParser()
    ap.add_argument('rom')
    ap.add_argument('sym')
    ap.add_argument('--port', default=ROOT / 'tcg_standalone.gbc')
    ap.add_argument('--port-sym', default=ROOT / 'tcg/bin/tcg.sym')
    ap.add_argument('--shots')
    args = ap.parse_args()
    practice = Practice(args)
    try:
        ok = practice.run()
    finally:
        if args.shots and practice.shots:
            width, shots = 10, practice.shots
            sheet = Image.new('RGB', (width * 160, (len(shots) + width - 1) // width * 144))
            for i, shot in enumerate(shots):
                sheet.paste(shot, (i % width * 160, i // width * 144))
            sheet.save(args.shots)
    sys.exit(not ok)


if __name__ == '__main__':
    main()
