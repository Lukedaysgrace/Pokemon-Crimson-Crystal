#!/usr/bin/env python3
"""Play one turn with each card, in the original game and the port side by side.

    staged.py ORIGINAL.gbc ORIGINAL.sym [--cards FROM TO | --card ID ...] [--seeds N]
              [--coverage FILE] [--pages]

A duel is set up in both games by hand, so that the card can be used at once: a
Pokemon is in the Arena with all the energy it needs, its earlier stages under it, a
Bench, cards in the discard pile and so on; a Trainer is in the hand. The opponent
gets a random Pokemon, and after the turn plays on with it. Then the card is used (each
attack, the Pokemon Power, or the Trainer) and random buttons answer whatever comes.

After every button both games must agree on all duel variables, the random numbers and
the picture, and at the end on every effect and animation.

--pages looks at all the pages of each card instead, comparing the pictures.
--turn stops at the end of the player's turn. The AI is not the original's any more, so
what it does afterwards differs. Everything the player's card did is still compared.
--exact requires matching RGB pixels, including cursors, after frame alignment.
"""

import argparse
import io
import json
import random
import signal
import sys
from pathlib import Path


from lockstep import ROOT, Original, Port, compare, configuration, deck_cards, difference, hung, layout, symbols

ARENA, HAND, DISCARD, PRIZE, PILE = 0x10, 1, 2, 8, 0
POWER = 4


class Card:
    def __init__(self, data, bank, address, number):
        at = lambda a: bank * 0x4000 + a - 0x4000
        p = at(address + number * 2)
        p = at(data[p] | data[p + 1] << 8)
        word = lambda i: data[p + i] | data[p + i + 1] << 8
        self.number, self.type, self.name = number, data[p], word(3)
        assert data[p + 7] == number
        self.pokemon = self.type < 8
        self.energy = 8 <= self.type < 16
        self.attacks, self.effects = [], []
        if self.pokemon:
            self.hp, self.stage, self.before = data[p + 8], data[p + 9], word(10)
            for start in (12, 31):
                cost = [n for b in data[p + start:p + start + 4] for n in (b >> 4, b & 15)]
                name = word(start + 4)
                self.attacks.append((name, cost, data[p + start + 11], word(start + 12)))
        else:
            self.effects = [word(8)]


def all_cards(rom, sym):
    data = Path(rom).read_bytes()
    bank, address = sym['CardPointers']
    return [None] + [Card(data, bank, address, n) for n in range(1, 229)]


class Stage:
    def __init__(self, args):
        self.args = args
        self.osym, self.psym = symbols(args.sym), symbols(args.port_sym)
        data = Path(args.rom).read_bytes()
        self.cards = all_cards(args.rom, self.osym)
        self.energies = {c.type & 7: c.number for c in self.cards[1:] if c.energy and c.type != 0x0e}
        args.deck, args.player, args.prizes, args.theme, args.rng = 9, 5, 4, 0x15, [1, 2, 3]
        c = configuration(self.osym, data, args.deck)
        port = {'wOpponentPortrait': c[1], 'wOpponentName': (c[2], c[3]), 'wNPCDuelPrizes': 4,
                'wDuelTheme': c[5] or 2, 'wMatchStartTheme': args.theme,
                'deck': deck_cards(args.sym, args.rom, args.player)}
        self.old, self.new = Original(args.rom, self.osym, args, port), Port(args.port, self.psym, args, port)
        self.games = self.old, self.new
        # get through choosing the first Pokemon to the player's menu
        for g in self.games:
            for n in range(200):
                where = g.wait()
                if where == 'HandleDuelMenuInput' and 'PrintDuelMenuAndHandleInput' in g.callers() \
                        and g.read('hWhoseTurn') == 0xc2:
                    break
                g.press('b' if n % 5 == 4 else 'down' if n % 5 == 2 else 'a')
            else:
                raise SystemExit('never got to the main menu')
        self.states = []
        for g in self.games:
            stream = io.BytesIO()
            g.pb.save_state(stream)
            self.states.append(stream.getvalue())
            g.log, g.over = [], None
            self.watch(g)

    def watch(self, g):
        m = g.pb.memory

        def effect(_):
            p = g.sym['wLoadedAttackEffectCommands'][1]
            a = m[p] | m[p + 1] << 8
            t = g.pb.register_file.A
            # Trainers and Powers pass the list in hl as well; the name of what is in hl counts
            hl = g.pb.register_file.HL
            g.log.append(('effect', g.names.get(hl) or g.names.get(a, '%04x' % a), t))

        def animation(_):
            g.log.append(('animation', g.pb.register_file.A))

        def matching(_):
            g.log.append(('effect', g.names.get(g.pb.register_file.HL, '%04x' % g.pb.register_file.HL),
                          g.pb.register_file.A))
        def over(_):
            if g.over is None:
                g.over = len(g.log), g.state()[:4]
        for name, hook in (('HandleBetweenTurnsEvents', over), ('CheckMatchingCommand', matching), ('PlayDuelAnimation', animation)):
            bank, address = g.sym[name]
            for b in g.hook_banks(bank, address):
                g.pb.hook_register(b, address, hook, None)

    def restore(self, seed):
        rnd = random.Random(seed)
        noise = [rnd.randrange(256) for _ in range(3)]
        for g, state in zip(self.games, self.states):
            g.pb.load_state(io.BytesIO(state))
            g.log.clear()
            g.done, g.over = False, None
            for name, value in zip(('wRNG1', 'wRNG2', 'wRNGCounter'), noise):
                g.pb.memory[g.sym[name][1]] = value
        return rnd

    # laying the table -------------------------------------------------------

    def line(self, card):
        """The cards under an evolved one."""
        out = []
        while card.stage:
            under = [c for c in self.cards[1:] if c.pokemon and c.name == card.before]
            if not under:  # a fossil
                under = [c for c in self.cards[1:] if c.name == card.before]
                return out + [under[0]] if under else out
            card = under[0]
            out.append(card)
        return out

    def side(self, prefix, active, rnd, hand):
        """Give one player a table with `active` in the Arena. Returns {address: value}."""
        address = lambda n: self.osym[prefix + n][1]
        deck, place = [], []

        def add(card, where):
            deck.append(card if isinstance(card, int) else card.number)
            place.append(where)
            return len(deck) - 1
        poke = {}
        pokemon = [c for c in self.cards[1:] if c.pokemon]
        basics = [c for c in pokemon if c.stage == 0]
        play = [active] + [rnd.choice(pokemon if rnd.random() < .5 else basics) for _ in range(rnd.choice((2, 3, 5)))]
        slots = [add(c, ARENA + n) for n, c in enumerate(play)]
        for n, c in enumerate(play):
            for under in self.line(c):
                if len(deck) < 24:
                    add(under, ARENA + n)
        need = [max(a[1][t] for a in active.attacks) for t in range(8)]
        cost = [t for t in range(6) for _ in range(need[t])] + \
               [rnd.choice([t for t in range(6)]) for _ in range(need[6])]
        for t in (cost + [rnd.choice(cost or [0]) for _ in range(2)])[:8]:
            add(self.energies[t], ARENA)
        for n in range(1, len(play)):
            if len(deck) < 34:
                add(self.energies[rnd.randrange(6)], ARENA + n)
        prizes = [add(rnd.choice(self.cards[1:]), PRIZE) for _ in range(4)]
        discard = [add(c, DISCARD) for c in (
            self.energies[rnd.randrange(6)], self.energies[rnd.randrange(6)], rnd.choice(basics),
            rnd.choice(pokemon), rnd.choice([c for c in self.cards[1:] if c.type == 0x10]))]
        held = [add(c, HAND) for c in hand]
        pile = []
        while len(deck) < 60:
            kind = rnd.random()
            pile.append(add(self.energies[rnd.randrange(6)] if kind < .4 else
                            rnd.choice(basics if kind < .8 else self.cards[1:]), PILE))
        rnd.shuffle(pile)
        order = discard + [n for n in range(60) if n not in discard and n not in pile] + pile

        def put(name, values):
            for i, v in enumerate(values):
                poke[address(name) + i] = v
        put('CardLocations', place)
        put('PrizeCards', prizes + [0, 0])
        put('Hand', held + [0] * (60 - len(held)))
        put('DeckCards', order)
        put('NumberOfCardsNotInDeck', [60 - len(pile)])
        put('ArenaCard', [slots[0]])
        put('Bench', slots[1:] + [0xff] * (6 - len(slots[1:])))
        put('ArenaCardFlags', [0x80] * 6)
        hp = []
        for n, c in enumerate(play):
            hurt = rnd.choice((0, 0, 10, 20))
            hp.append(max(10, c.hp - hurt))
        put('ArenaCardHP', hp + [0] * (6 - len(hp)))
        put('ArenaCardStage', [c.stage for c in play] + [0] * (6 - len(play)))
        put('ArenaCardChangedType', [0] * 18)
        put('ArenaCardSubstatus1', [0] * 5)
        put('Prizes', [0x0f])
        put('NumberOfCardsInDiscardPile', [len(discard)])
        put('NumberOfCardsInHand', [len(held)])
        put('NumberOfPokemonInPlayArea', [len(play)])
        put('ArenaCardStatus', [0])
        put('ArenaCardDisabledAttackIndex', [0] * 8)
        put('Deck', deck)
        return poke

    def lay(self, card, rnd, how):
        trainers = [c for c in self.cards[1:] if c.type == 0x10]
        pokemon = [c for c in self.cards[1:] if c.pokemon]
        hand = [self.energies[rnd.randrange(6)], rnd.choice(pokemon), rnd.choice(trainers),
                rnd.choice(pokemon), self.energies[rnd.randrange(6)]]
        active = card
        if how in ('trainer', 'play'):
            hand.insert(0, card)
            active = self.line(card)[0] if card.pokemon and card.stage else rnd.choice(pokemon)
            if not active.pokemon:
                active = rnd.choice(pokemon)
        foe = rnd.choice(pokemon)
        if how == 'foe':
            active, foe = foe, card
        poke = self.side('wPlayer', active, rnd, hand)
        poke.update(self.side('wOpponent', foe, rnd,
                              [rnd.choice(self.cards[1:]) for _ in range(6)]))
        poke.update(self.ending(rnd))
        self.poke(poke)

    def poke(self, values):
        where = layout(self.osym, self.psym)
        for address, value in values.items():
            self.old.pb.memory[address] = value
            self.new.pb.memory[where[address]] = value
            if address >= 0xc400:
                self.new.pb.memory[where[address] + 1] = 0  # high byte of a card in a deck

    def ending(self, rnd):
        """--end: a table where this turn, or the next, is the last."""
        at = lambda prefix, name: self.osym[prefix + name][1]
        weak = {at(p, 'ArenaCardHP'): 10 for p in ('wPlayer', 'wOpponent')}
        one = {at(p, 'Prizes'): 1 for p in ('wPlayer', 'wOpponent')}
        alone = {}
        for prefix in ('wPlayer', 'wOpponent'):
            alone[at(prefix, 'NumberOfPokemonInPlayArea')] = 1
            alone[at(prefix, 'Bench')] = 0xff
            for n in range(5):
                alone[at(prefix, 'ArenaCardHP') + 1 + n] = 0
        empty = lambda prefix: {at(prefix, 'NumberOfCardsNotInDeck'): 60}
        return {None: {}, 'prizes': weak | one, 'alone': weak | alone,
                'out': empty('wOpponent'), 'both-out': empty('wOpponent') | empty('wPlayer')}[self.args.end]

    # playing ------------------------------------------------------------------

    def step(self, key):
        for g in self.games:
            g.press(key)

    def same(self):
        places = [g.wait() for g in self.games]
        problems = compare(*self.games)
        # the name of the place is worked out from what is on the stack, leftovers
        # included. what is on the screen is better evidence
        if places[0] != places[1] and not self.old.places & self.new.places and not self.same_picture():
            problems.append('original is at %s, port at %s' % tuple(places))
        return problems, places[0]

    def same_picture(self):
        if getattr(self.args, 'exact', False):
            if difference(self.old.picture(), self.new.picture()) == 0:
                return True
            for _ in range(5):
                a = self.old.picture()
                if any(difference(a, self.new.picture()) == 0 for _ in range(3)):
                    return True
            return False
        off = difference(self.old.picture(), self.new.picture())
        for _ in range(12):
            if off <= 96:
                return True
            a = self.old.picture()
            off = min(difference(a, self.new.picture()) for _ in range(3))
        return off <= 96

    def use(self, card, how, seed, presses):
        """how: 0 or 1 for an attack, 'power', 'trainer', 'play' to put a Pokemon down,
        or 'foe' to let the AI have it.
        A button can be too early for one game and in time for the other, which says
        nothing about the rules: before believing a difference, try again unhurried."""
        # Multi-target animations can pause for more than 80 frames while
        # the stack still contains a text prompt (e.g. Seaking, seed 1).
        for settle in (26, 80, 180):
            for g in self.games:
                g.settle = settle
            problem = self.try_use(card, how, seed, presses)
            if not problem:
                break
        return problem

    def try_use(self, card, how, seed, presses):
        rnd = self.restore('%s %s %s' % (card.number, how, seed))
        self.lay(card, rnd, how)
        # into a menu and out again, to have the new table drawn
        keys = ['down', 'a'] + (['down'] if how == 1 else []) + ['a']
        if how == 'power':
            keys = ['right', 'down', 'a', 'a', 'left', 'a']
        if how in ('trainer', 'play'):
            keys = ['a', 'a', 'a']
        if how == 'foe':  # Done, and watch
            keys = ['left', 'down', 'a', 'a', 'a', 'a', 'a', 'a', 'a', 'a', 'a', 'a']
        done, self.endings = [], set()
        for n in range(presses):
            signal.alarm(180)
            problems, where = self.same()
            if self.args.turn and self.old.over and self.new.over:
                if self.old.over[1] != self.new.over[1]:
                    return 'DIFFERENT at the end of the turn after %s' % ' '.join(done[-14:])
                break
            if not problems and where != 'finished' and not self.same_picture():
                problems = ['the picture']
            if problems:
                return 'DIFFERENT after %s (%s): %s' % (' '.join(done[-14:]), where, '; '.join(problems))
            finished = [g.read('wDuelFinished') for g in self.games]
            if finished[0]:
                self.endings.add({1: 'won', 2: 'lost', 3: 'a draw'}.get(finished[0], str(finished[0])))
            if self.args.end and self.old.read('wDuelInitialPrizes') == 1:
                self.endings.add('sudden death')
            if where == 'finished':
                break
            if where.startswith('stuck'):
                return 'stuck: %s after %s' % (where, ' '.join(done[-14:]))
            key = keys[n] if n < len(keys) else rnd.choice(['a'] * 11 + ['down'] * 4 + ['b', 'up', 'right', 'left'])
            done.append(key)
            self.step(key)
        if self.args.turn:
            for g in self.games:
                if g.over:
                    del g.log[g.over[0]:]
        a, b = [[e for i, e in enumerate(g.log) if not i or e != g.log[i - 1]] for g in self.games]
        # the last press may have got further in one than in the other
        short = min(len(a), len(b))
        if a[:short] != b[:short] or abs(len(a) - len(b)) > 6:
            i = next((i for i in range(short) if a[i] != b[i]), short)
            return 'DIFFERENT effects: %s and %s' % (a[i:i + 3], b[i:i + 3])
        self.effects = {'%s %d' % e[1:] for e in a if e[0] == 'effect'}
        self.animations = {e[1] for e in a if e[0] == 'animation'}
        return None

    def pages(self, card):
        """Look at every page of a card from the hand."""
        self.restore(card.number)
        rnd = random.Random(card.number)
        poke = self.side('wPlayer', self.cards[8], rnd, [card])
        self.poke(poke)
        seen = 0
        for n, key in enumerate(['a', 'a', 'down', 'a'] + ['a'] * 6):
            signal.alarm(120)
            self.step(key)
            problems, where = self.same()
            if problems:
                return seen, '; '.join(problems)
            if not self.same_picture():
                return seen, 'the picture'
            seen += 'DisplayCardPage' in self.old.callers() or 'OpenCardPage' in self.old.callers()
            shown = self.old.read('wLoadedCard1ID')
            if n == 3 and shown != card.number:
                return seen, 'this is card %d' % shown
        return seen, None if seen else 'never got to see it'


def main():
    signal.signal(signal.SIGALRM, hung)
    ap = argparse.ArgumentParser()
    ap.add_argument('rom')
    ap.add_argument('sym')
    ap.add_argument('--port', default=ROOT / 'tcg_standalone.gbc')
    ap.add_argument('--port-sym', default=ROOT / 'tcg/bin/tcg.sym')
    ap.add_argument('--cards', type=int, nargs=2, default=(1, 228))
    ap.add_argument('--card', type=int, nargs='*')
    ap.add_argument('--seeds', type=int, default=1)
    ap.add_argument('--first-seed', type=int, default=0)
    ap.add_argument('--presses', type=int, default=34)
    ap.add_argument('--coverage')
    ap.add_argument('--pages', action='store_true')
    ap.add_argument('--turn', action='store_true', help="only the player's turn")
    ap.add_argument('--exact', action='store_true')
    ap.add_argument('--end', choices=('prizes', 'alone', 'out', 'both-out'),
                    help='both sides one prize from winning, without a Bench, or without cards to draw. With an '
                         'attack like Selfdestruct, the first two end in a draw and a sudden death match')
    ap.add_argument('--how', help='only this: 0, 1, power, play, trainer, or foe, to give the card to the AI')
    args = ap.parse_args()
    stage = Stage(args)
    bad = runs = 0
    for number in args.card or range(args.cards[0], args.cards[1] + 1):
        card = stage.cards[number]
        if args.pages:
            seen, problem = stage.pages(card)
            runs += 1
            bad += bool(problem)
            print('card %3d: %d pages %s' % (number, seen, problem or 'ok'), flush=True)
            continue
        if card.energy:
            continue
        ways = ['power' if a[2] & POWER else n for n, a in enumerate(card.attacks) if a[0]] or ['trainer']
        if 'power' in ways:
            ways.append('play')
        if args.how:
            ways = [int(args.how) if args.how in '01' else args.how]
        for how in ways:
            for seed in range(args.first_seed, args.first_seed + args.seeds):
                problem = stage.use(card, how, seed, args.presses)
                runs += 1
                bad += bool(problem)
                print('card %3d %-7s seed %d: %s' % (number, how, seed, problem or 'same, %d effect steps, %d animations%s' % (
                    len(stage.effects), len(stage.animations),
                    ', then ' + ', '.join(sorted(stage.endings)) if args.end else '')), flush=True)
                if args.coverage and not problem:
                    with open(args.coverage, 'a') as f:
                        f.write(json.dumps({'deck': number, 'player': str(how), 'seed': seed, 'ok': True,
                                            'effects': sorted(stage.effects),
                                            'animations': sorted(stage.animations)}) + '\n')
    print('%d of %d ok' % (runs - bad, runs))
    sys.exit(bad > 0)


if __name__ == '__main__':
    main()
