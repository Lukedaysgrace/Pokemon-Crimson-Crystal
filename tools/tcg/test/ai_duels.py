#!/usr/bin/env python3
"""Duels between two AIs, watched by a referee.

usage: ai_duels.py [--deck N ...] [--seeds N] [--first-seed N] [--player DECK] [--champion]

Plays each opponent's deck (9-52) in tcg_standalone.gbc (make tcg-standalone), with the AI
on both sides, to the end. Each action is checked against the rules when the AI takes it:
no retreating while Asleep, Paralyzed or under Acid, no attack that is a Pokemon Power or
that there isn't the Energy for, one Energy card a turn, no Trainers under Headache. Between
turns every card has to be in one place, and the HP of everybody has to be possible.
A duel in which nothing happens any more is reported, with what was going on.

--new gives both sides decks of the second game's cards, which between them have every one.
--champion plays as after the Hall of Honor: the AI no longer skips anything at random.
"""

import argparse
import random
import sys

from card_effects import ENERGY, read_cards, read_ids
from lockstep import ROOT, Port, configuration, symbols
from new_decks import Decks, deal
from scene import read_all

DECK, HAND, DISCARD, PRIZE, ARENA = 0, 1, 2, 8, 0x10
ACTIONS = ('OppAction_AttemptRetreat', 'OppAction_UseAttack', 'OppAction_PlayEnergyCard', 'OppAction_PlayTrainerCard',
           'OppAction_ExecuteTrainerCardEffectCommands', 'OppAction_UsePokemonPower')


class Referee:
    def __init__(self, deck, seed, player, champion, decks=None):
        rnd = random.Random('%s %s' % (deck, seed))
        args = argparse.Namespace(deck=deck, player=player, prizes=6, theme=0x15, rng=[rnd.randrange(256) for _ in range(3)])
        self.g = g = Port(ROOT / 'tcg_standalone.gbc', SYMBOLS, args, None)
        self.m = g.pb.memory
        self.m[7, g.sym['sReceivedLegendaryCards'][1]] = int(champion)
        self.log, self.wrong, self.energy_turn = [], [], None
        self.decks = decks
        g.let_ai_play(decks and deal(g, *decks))
        for name in ACTIONS:
            self.hook(name, lambda _, n=name: self.act(n))
        self.hook('HandleBetweenTurnsEvents', lambda _: self.count())

    def hook(self, name, function):
        bank, address = self.g.sym[name]

        def run(context):
            try:
                function(context)
            except Exception as error:  # PyBoy says nothing about these
                self.wrong.append('%s: %r' % (name, error))
        for b in self.g.hook_banks(bank, address):
            self.g.pb.hook_register(b, address, run, None)

    def at(self, name, n=None):
        """A duel variable of whose turn it is."""
        a = self.g.sym['wPlayer' + name][1] & 0xff | self.m[self.g.sym['hWhoseTurn'][1]] << 8
        return self.m[a] if n is None else list(self.m[a:a + n])

    def turn(self):
        return self.g.read('wDuelTurns'), self.m[self.g.sym['hWhoseTurn'][1]]

    def fault(self, text):
        self.wrong.append('turn %d: %s (%s)' % (self.turn()[0], text, ' '.join(map(str, self.log[-3:]))))

    def deck(self):
        side = 'wPlayerDeck' if self.turn()[1] == 0xc2 else 'wOpponentDeck'
        return read_ids(self.m, self.g.sym[side][1])

    def act(self, name):
        h = lambda n: self.m[self.g.sym[n][1]]
        cards = self.deck()
        card = lambda i: cards[i] if i < 60 else None
        arena = card(self.at('ArenaCard'))
        status, turn = self.at('ArenaCardStatus') & 0xf, self.turn()
        self.log.append((turn[0], name[10:], arena, card(h('hTempCardIndex_ff9f'))))
        if name == 'OppAction_AttemptRetreat':
            if status in (2, 3):
                self.fault('retreats although it is Asleep or Paralyzed')
            if self.at('ArenaCardSubstatus2') == 9:
                self.fault('retreats in spite of Acid')
        elif name == 'OppAction_UseAttack':
            index = self.g.read('wSelectedAttack')
            if index == 0xFF and any('switch' in a['text'] for a in CARDS[arena]['attacks']):
                # the other side has chosen who comes in, and had to know the attack from
                # wPlayerAttackingAttackIndex, which only a real player's attack sets
                return
            attack = CARDS[arena]['attacks'][index]
            if attack['kind'] == 'POKEMON_POWER' or not attack['name']:
                self.fault('attacks with %s' % (attack['name'] or 'nothing'))
            places = self.at('CardLocations', 60)
            have, count, any_type = [0] * 6, 0, 0
            for i, p in enumerate(places):
                if p == ARENA and ALL[cards[i]].energy:
                    count += 2 if cards[i] == 7 else 1
                    any_type += cards[i] == RAINBOW
                    for type_, number in ENERGY.items():
                        have[type_] += type_ < 6 and cards[i] == number
            if arena in (CHARIZARD, IDS['CHARIZARD_ALT_LV76']) and self.g.read('wOpponentDuelistType'):  # Energy Burn
                have[0] = count
            if count < sum(attack['cost']) or sum(max(0, attack['cost'][t] - have[t]) for t in range(6)) > any_type:
                self.fault('attacks with %s without the Energy: %s' % (attack['name'], have + [count]))
        elif name == 'OppAction_PlayEnergyCard':
            if self.energy_turn == turn and BLASTOISE not in cards and IDS['BLASTOISE_ALT_LV52'] not in cards:
                self.fault('a second Energy card')
            self.energy_turn = turn
            if self.at('CardLocations', 60)[h('hTemp_ffa0')] != HAND:
                self.fault('an Energy card that is not in the hand')
        elif name == 'OppAction_PlayTrainerCard':
            if self.at('ArenaCardSubstatus3') & 2:
                self.fault('plays a Trainer in spite of Headache')
            if self.at('CardLocations', 60)[h('hTempCardIndex_ff9f')] != HAND:
                self.fault('a Trainer that is not in the hand')

    def count(self):
        """Nobody loses or gains a card."""
        for side in ('wPlayer', 'wOpponent'):
            g = lambda n, c=None: self.g.read(side + n, c)
            places, cards = g('CardLocations', 60), read_ids(self.m, self.g.sym[side + 'Deck'][1])
            hand = g('Hand', g('NumberOfCardsInHand')) if g('NumberOfCardsInHand') else []
            if sorted(hand) != [i for i in range(60) if places[i] == HAND]:
                self.fault('%s hand is not what is in it' % side)
            if places.count(DECK) != 60 - g('NumberOfCardsNotInDeck'):
                self.fault('%s deck is not what is in it' % side)
            if places.count(DISCARD) != g('NumberOfCardsInDiscardPile'):
                self.fault('%s discard pile is not what is in it' % side)
            if places.count(PRIZE) != bin(g('Prizes')).count('1'):
                self.fault('%s Prizes are not what is there' % side)
            play = [i for i in g('ArenaCard', 6)][:g('NumberOfPokemonInPlayArea')]
            for n, i in enumerate(play):
                if i > 59 or places[i] != ARENA + n:
                    self.fault('%s: nobody is in place %d' % (side, n))
                    continue
                hp = g('ArenaCardHP', 6)[n]
                most = CARDS[cards[i]]['hp'] if cards[i] in CARDS else 10
                if hp > most or hp % 10:
                    self.fault('%s: card %d has %d HP' % (side, cards[i], hp))
            if any(p >= ARENA + len(play) for p in places):
                self.fault('%s: cards are attached to nobody' % side)

    def play(self, patience=900):
        g, last, idle = self.g, None, 0
        for n in range(40000):
            g.press('b' if n % 12 in (10, 11) else 'a')
            for _ in range(12):
                g.tick()
            if g.finished():
                return n
            now = self.turn(), len(self.log)
            idle = 0 if now != last else idle + 1
            last = now
            if idle > patience:
                self.wrong.append('nothing happens after %s, in %s' % (self.log[-4:], g.callers()[:12]))
                if self.args.keep:
                    with open('%s-%s.state' % self.args.keep, 'wb') as f:
                        g.pb.save_state(f)
                return n
        self.wrong.append('not over after %d presses' % n)
        return n


SYMBOLS = symbols(ROOT / 'tcg/bin/tcg.sym')
CARDS, IDS = read_cards()
CHARIZARD, BLASTOISE, RAINBOW = IDS['CHARIZARD'], IDS['BLASTOISE'], IDS['RAINBOW_ENERGY']
ALL = read_all(IDS)


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument('--deck', type=int, nargs='*', default=[*range(9, 53)])
    ap.add_argument('--seeds', type=int, default=1)
    ap.add_argument('--first-seed', type=int, default=0)
    ap.add_argument('--player', type=int, help='a *_DECK. If not given, different ones')
    ap.add_argument('--champion', action='store_true')
    ap.add_argument('--new', action='store_true')
    ap.add_argument('--keep', help='save the state of a duel that got stuck in this folder')
    args = ap.parse_args()
    bad = 0
    if args.new:
        maker = Decks(ALL, CARDS)
        groups = maker.covering()
        if args.deck == [*range(9, 53)]:
            args.deck = [*range(len(groups))]
    for deck in args.deck:
        for seed in range(args.first_seed, args.first_seed + args.seeds):
            player = args.player or 11 + (deck * 7 + seed * 5) % 44
            decks = None
            if args.new:
                player = (deck + 3 + seed) % len(groups)
                decks = maker.build(groups[player], 'p%d %d' % (deck, seed)), maker.build(groups[deck], 'o%d %d' % (deck, seed))
            r = Referee(9 if args.new else deck, seed + deck * 100 * args.new, 9 if args.new else player, args.champion, decks)
            r.args = argparse.Namespace(keep=args.keep and (args.keep + '/%d' % deck, seed))
            presses = r.play()
            bad += bool(r.wrong)
            print('deck %2d seed %2d against %2d: %3d turns, %4d presses, %s' % (
                deck, seed, player, r.turn()[0], presses, '; '.join(r.wrong[:4]) or 'ok'), flush=True)
            r.g.pb.stop(save=False)
    print('%d duels, %d with something wrong' % (len(args.deck) * args.seeds, bad))
    sys.exit(bad > 0)


if __name__ == '__main__':
    main()
