#!/usr/bin/env python3
"""From the first card to the Hall of Honor, with the card game really played.

    playthrough.py [--save FILE] [--tries N] [--log FILE]

Everything a player would do, in one sitting: Dr. Mason, the eight clubs, Ronald, the
Challenge Cup and the Dome. The computer plays both sides of every duel. A duel lost
N times (default 2) is then given away, so that the story goes on. The game is saved
and loaded again on the way. --save starts from a copy of a save file.
"""

import argparse
import sys
import time

from club_checks import CLUBS, Clubs, Room, enter, map_ids
from crimson import Crimson


class Playthrough(Clubs):
    def __init__(self, save=None, tries=2):
        # the practice duel has to be played as Dr. Mason says, which the computer can't. practice.py does that
        self.tries, self.lost, self.given = tries, {'SAMS_PRACTICE': tries}, []
        self.asked = []
        self.played, self.wins, self.packs = 0, 0, 0
        self.start = time.time()
        if save:
            Crimson.__init__(self, sram=save)
            self.to_overworld()
            self.prepare()
        else:
            super().__init__()
        self.hook('HandleDuelSetup', self.computer_plays, tcg=True)

    def computer_plays(self):
        self.mem[self.tcg_sym['wPlayerDuelistType'][1]] = 0x80
        # or a sudden death match would be the practice duel, with decks that are never shuffled
        self.mem[self.tcg_sym['wDuelType'][1]] = self.mem[self.tcg_sym['wOpponentDuelistType'][1]]

    def on_enter(self):
        read = lambda name, i=0: self.mem[self.tcg_sym[name][1] + i]
        mode = self.modes[read('wTCGMode')]
        if mode == 'DUEL':
            deck = self.decks[read('wTCGOpponentDeckID')]
            self.asked.append(deck)
            if self.lost.get(deck, 0) >= self.tries:
                self.given.append(deck)
                self.pb.register_file.A = 0
                self.pb.register_file.PC = self.ret
            else:
                self.played += 1
                self.duel = deck
        else:
            self.asked.append(mode + ' %d' % read('wTCGRewards'))
            self.packs += mode == 'BOOSTERS'

    def mash(self, answer, limit):
        super().mash(answer, 100000)  # a duel takes a while

    def press(self, button, hold=4, after=16):
        # in a booster pack, or when a hand is shown in a duel, A opens a card and B goes on
        if self.in_card_game and self.asked:
            self.presses = getattr(self, 'presses', 0) + 1
            button = 'b' if self.asked[-1].startswith('DECKS') else 'abb'[self.presses % 3] if self.asked[-1].startswith('BOOSTERS') else \
                'aaaaaaabbb'[self.presses % 10]
        super().press(button, hold, after)

    @property
    def owned(self):
        cards = self.block(7, 0xB801, 0xB8E4)
        return sum(1 for n in cards if n < 0x80)

    def fight(self, deck, meet):
        """Meet somebody until the deck is beaten."""
        number = self.numbers[f'TCG_{deck}_DECK']
        for _ in range(self.tries + 2):
            meet()
            if deck in self.asked:
                won = bool(self.progress(number // 8) >> number % 8 & 1)
                self.lost[deck] = 0 if won else self.lost.get(deck, 0) + 1
                self.wins += won
                if won:
                    return
        raise RuntimeError(f'{deck} is not to be beaten: {self.asked}')

    def say(self, text):
        print('%5d s  %3d duels, %3d packs, %3d of 448 cards: %s' % (
            time.time() - self.start, self.played, self.packs, self.owned, text), flush=True)

    def save_and_load(self):
        """Save, and go on from the save file in a new machine."""
        enter(self, 'TCG_ROCK_CLUB_ENTRANCE')  # nobody near, for to_overworld presses A
        before = self.block(7, 0xB800, 0xBCFF)
        self.save()
        self.tick(60)
        sram = self.sram
        again = Playthrough(save=sram, tries=self.tries)
        for name in ('lost', 'given', 'played', 'wins', 'packs', 'start', 'failures'):
            setattr(again, name, getattr(self, name))
        self.close()
        again.check(again.block(7, 0xB800, 0xBCFF) == before, 'saved and loaded: the cards are the same')
        return again


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument('--save')
    ap.add_argument('--medals', action='store_true', help='start with a deck and the eight medals')
    ap.add_argument('--tries', type=int, default=2)
    args = ap.parse_args()
    c = Playthrough(open(args.save, 'rb').read() if args.save else None, args.tries)
    started_with = c.party
    room = enter(c, 'TCG_MASON_LABORATORY')
    c.talk(room, 'TcgMasonScript')
    c.check(c.asked and c.asked[0].startswith('STARTER_DECK'), f'Dr. Mason: {c.asked}')
    c.say('a starter deck')
    c.talk(room, 'TcgSamScript')
    c.say('the practice duel')

    def ronald():
        for deck, medals in (('IM_RONALD', 2), ('POWERFUL_RONALD', 5)):
            number = c.numbers[f'TCG_{deck}_DECK']
            if won >= medals and not c.progress(number // 8) >> number % 8 & 1:
                def meet():
                    room = enter(c, 'TCG_ROCK_CLUB_ENTRANCE')
                    c.talk(room, 'TcgRockClubEntranceRonaldScript')
                c.fight(deck, meet)
                c.say(f'Ronald ({deck})')

    won = 8 if args.medals else 0
    for name, decks in CLUBS.items():
        if args.medals:
            c.beaten(decks[3])
            continue
        entrance = enter(c, f'TCG_{name}_CLUB_ENTRANCE')
        c.talk(entrance, f'Tcg{name.title()}ClubEntranceRonaldScript')  # the first time
        c.walk(entrance.path(c.at, {(4, 0)}, set(c.shown(entrance))))
        c.press('up', 8, 90)
        c.check(c.map == map_ids()[f'TCG_{name}_CLUB'], f'walked into the {name} club')
        room = Room(f'TCG_{name}_CLUB')
        scripts = [s for _, _, s, _ in room.people]
        for script, deck in zip(scripts, decks):
            c.fight(deck, lambda: c.talk(room, script))
        won += 1
        c.say(f'the {name} medal')
        ronald()
        if won in (1, 4):
            c = c.save_and_load()
            c.say('saved and loaded')

    room = enter(c, 'TCG_MASON_LABORATORY')
    for _ in range(3):
        c.talk(room, 'TcgMasonScript')
    c.say("Dr. Mason's packs")

    def cup():
        room = enter(c, 'TCG_CHALLENGE_HALL')
        c.walk(room.path(c.at, {(5, 10)}, set(c.shown(room))))
        c.use(room, 5, 9)
    for _ in range(12):
        cup()
        for deck in c.asked[-1:]:
            c.lost[deck] = c.lost.get(deck, 0) + 1
        if c.asked[-1].startswith('CARDS'):
            break
    c.check(c.asked[-1].startswith('CARDS'), f'a Challenge Cup: {c.asked}')
    c.say('the Challenge Cup')

    dome = map_ids()['TCG_POKEMON_DOME']
    for _ in range(20):
        room = enter(c, 'TCG_POKEMON_DOME_ENTRANCE')
        c.use(room, 11, 0)
        c.tick(60)
        room = Room('TCG_POKEMON_DOME')
        c.walk(room.path(c.at, {(7, 12)}, set(c.shown(room))))
        c.asked, c.skipping = [], True
        c.pb.button_press('up')
        for _ in range(60):
            c.tick()
            if not c.free_to_walk and c.at[1] == 11:
                break
        c.pb.button_release('up')
        c.mash('a', 200000)
        c.tick(60)
        if c.map == dome:
            break
        c.lost[c.asked[-1]] = c.lost.get(c.asked[-1], 0) + 1
    c.check(c.map == dome, f'the Dome: {c.asked}')
    c.say('the Dome')
    c.use(room, 7, 0)
    c.tick(60)
    c.use(Room('TCG_HALL_OF_HONOR'), 5, 5)
    c.say('the Legendary Cards')
    c.check(c.mem[7, 0xB800 + c.numbers['TCG_CARD_DRAGONITE_LV41']] == 1, 'Dragonite is in the album')
    c = c.save_and_load()
    c.check(c.party == started_with, 'the party is as it was')
    print(f'{c.played} duels, {c.wins} opponents beaten, given away: {c.given}, {c.failures} failures')
    return bool(c.failures)


if __name__ == '__main__':
    sys.exit(main())
