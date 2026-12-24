#!/usr/bin/env python3
"""Does every Trainer card do what is printed on it, and nothing if you back out?

usage: trainer_checks.py [--card NAME ...] [--runs N] [--first N] [--verbose]

Lays random tables in tcg_standalone.gbc (make tcg-standalone): evolved and damaged
Pokemon, conditions, Dolls and Fossils, Energy, PlusPower and Defender on them, full and
empty Benches, small and empty decks. Then the card is played with the buttons, a third
of the time pressing A only, else at random with a lot of B.

If the card is still in the hand afterwards, nothing at all may have changed. If it is
not, what changed has to be what the text allows. A card has to be playable if its text
says so and not otherwise. Side.wrong looks at the rest of the table.
"""

import argparse
import random
import sys

from card_effects import read_cards
from scene import CAN_EVOLVE, DISCARD, HAND, Half, Mon, Scenes, Side

POKEMON_IN_PLAY = ('ClefairyDoll', 'MysteriousFossil')


class Play:
    """One use of a card, with the questions the rules below ask about it."""

    to_hand = False  # everything in play goes to the hand, or may do

    def __init__(self, table, card, before, after, heads):
        self.t, self.card, self.heads = table, card, heads
        self.me, self.foe = before
        self.me2, self.foe2 = after
        self.index = next(i for i in range(60) if self.me.place[i] == HAND and i == self.me.hand_list[self.me.NumberOfCardsInHand - 1])
        self.problems = []

    def bad(self, text):
        self.problems.append(text)

    def expect(self, what, is_, should):
        if is_ != should:
            self.bad('%s: %s, not %s' % (what, is_, should))

    def names(self, side, some):
        return side.names(some)

    # what the rules need to know ----------------------------------------------

    def move(self, me=True):
        """Cards that are in another kind of place than before: {card: (from, to)}."""
        a, b = (self.me, self.me2) if me else (self.foe, self.foe2)
        kind = lambda p: 'play' if p >= 0x10 else {0: 'deck', 1: 'hand', 2: 'discard', 8: 'prize'}.get(p, p)
        ways = {i: (kind(a.place[i]), kind(b.place[i])) for i in range(60) if kind(a.place[i]) != kind(b.place[i])}
        if not self.to_hand:  # Recycle Energy goes to the hand when others would go to the discard pile
            for i, way in ways.items():
                if way[0] == 'play' and a.card(i).label == 'RecycleEnergy':
                    if way[1] == 'discard':
                        self.bad('Recycle Energy did not come back')
                    elif way[1] == 'hand':
                        ways[i] = 'play', 'discard'
        return ways

    def moved(self, want, me=True):
        """want: {(from, to): number or set of numbers}. The played card itself aside. Returns the cards."""
        got = {}
        for i, way in self.move(me).items():
            if not (me and i == self.index):
                got.setdefault(way, set()).add(i)
        side = self.me if me else self.foe
        for way in set(got) | set(want):
            n, allowed = len(got.get(way, ())), want.get(way, 0)
            if n != allowed if isinstance(allowed, int) else n not in allowed:
                self.bad('%d cards went from %s to %s%s (%s)' % (n, *way, '' if me else ' on the other side',
                                                                 side.names(got.get(way, ()))))
        return got

    def discarded(self):
        self.expect('the card itself', self.me2.place[self.index], DISCARD)

    def key(self, mon):
        return mon.basic

    def mons(self, side):
        return {self.key(mon): mon for mon in side.mons}

    def same_mons(self, me=True, but=(), order=True, status=True):
        """Everybody in play is as before, except those in `but`."""
        a, b = (self.me, self.me2) if me else (self.foe, self.foe2)
        x, y = self.mons(a), self.mons(b)
        who = '' if me else "the other's "
        if order:
            self.expect(who + 'places', [self.key(m) for m in b.mons], [self.key(m) for m in a.mons])
        for k in x:
            if k in but or k not in y:
                continue
            for what in ('cards', 'top', 'hp', 'stage', 'type', 'flags', 'plus', 'defender'):
                if getattr(x[k], what) != getattr(y[k], what):
                    self.bad('%s%s: %s was %s and is %s' % (who, x[k].card.label, what, getattr(x[k], what), getattr(y[k], what)))
        if status:
            self.expect(who + 'condition', b.status, a.status)
        return x, y

    def same_side(self, me=True):
        a, b = (self.me, self.me2) if me else (self.foe, self.foe2)
        self.moved({}, me)
        self.same_mons(me)
        self.expect('deck order', b.pile, a.pile)

    def is_pokemon(self, side, i):
        return side.card(i).pokemon

    def muk(self):
        return any(m.card.label == 'Muk' and (n or not side.status & 0xf) for side in (self.me, self.foe) for n, m in enumerate(side.mons))


def hand_others(p):
    return p.me.hand - {p.index}


# the cards ----------------------------------------------------------------------
# for each: whether it can be played, and what it has to have done

def basic_energies(side, some):
    return {i for i in some if side.card(i).basic_energy}


def damaged(side):
    return [m for m in side.mons if m.damage]


def basics(side, some):
    return {i for i in some if side.card(i).pokemon and side.card(i).stage == 0}


def draws(p, side, side2, n, what='draw'):
    p.expect(what, side2.pile, side.pile[n:])


def professor_oak(p):
    n = min(7, len(p.me.deck))
    got = p.moved({('hand', 'discard'): len(p.me.hand) - 1, ('deck', 'hand'): n})
    p.expect('drawn', got.get(('deck', 'hand'), set()), set(p.me.pile[:n]))
    draws(p, p.me, p.me2, n)
    p.same_mons()


def imposter(p):
    p.expect('own cards moved', {i: w for i, w in p.move().items() if i != p.index}, {})
    p.expect("the other's hand", len(p.foe2.hand), min(7, len(p.foe.hand | p.foe.deck)))
    p.expect("the other's hand and deck", p.foe2.hand | p.foe2.deck, p.foe.hand | p.foe.deck)
    p.same_mons()


def bill(p):
    n = min(2, len(p.me.deck))
    got = p.moved({('deck', 'hand'): n})
    p.expect('drawn', got.get(('deck', 'hand'), set()), set(p.me.pile[:n]))
    draws(p, p.me, p.me2, n)
    p.same_mons()


def unshaken(p, side):
    """Nothing can give a condition to whoever is in the Arena."""
    active = side.mons[0].card
    return active.trainer or active.label == 'Snorlax' and not p.muk() and not side.status & 0xf


def gone(p, me=True):
    """The one Pokemon that is not in play any more, and the others are in order."""
    a, b = (p.me, p.me2) if me else (p.foe, p.foe2)
    x, y = p.mons(a), p.mons(b)
    out = [k for k in x if k not in y]
    if len(out) != 1 or set(y) - set(x):
        p.bad('%d Pokemon left and %d came' % (len(out), len(set(y) - set(x))))
        return None
    return x[out[0]]


def mr_fuji(p):
    mon = gone(p)
    if mon:
        if mon.top == p.me.mons[0].top:
            p.bad('the Active Pokemon went')
        p.moved({('play', 'deck'): len(mon.cards)})
        p.expect('in the deck', mon.cards <= p.me2.deck, True)
        p.expect('order', [m.basic for m in p.me2.mons], [m.basic for m in p.me.mons if m.basic != mon.basic])
    p.same_mons(order=False)


def lass(p):
    for me, side in ((True, p.me), (False, p.foe)):
        trainers = {i for i in side.hand if side.card(i).trainer} - ({p.index} if me else set())
        got = p.moved({('hand', 'deck'): len(trainers)}, me)
        p.expect('Trainers', got.get(('hand', 'deck'), set()), trainers)
        p.same_mons(me)


def imakuni(p):
    p.same_mons(status=False)
    p.moved({})
    p.expect('condition', p.me2.status, p.me.status if unshaken(p, p.me) else p.me.status & 0xf0 | 1)


def pokemon_trader(p):
    got = p.move()
    got.pop(p.index, None)
    if got:  # else the same card came back
        got = p.moved({('hand', 'deck'): 1, ('deck', 'hand'): 1})
        for i in set().union(*got.values()):
            if not p.is_pokemon(p.me, i):
                p.bad('%s is no Pokemon' % p.me.card(i).label)
    p.same_mons()


def can_breed(p, side=None):
    side = side or p.me
    aero = any(m.card.label == 'Aerodactyl' and (n or not s.status & 0xf) for s in (p.me, p.foe) for n, m in enumerate(s.mons))
    if aero and not p.muk():
        return []
    out = []
    for i in side.hand:
        c = side.card(i)
        if c.pokemon and c.stage == 2:
            line = p.t.line(c)
            for m in side.mons:
                if m.card.stage == 0 and m.card.name == line[-1].name and m.flags & CAN_EVOLVE:
                    out.append((i, m.basic))
    return out


def evolved(p, i, k, breeder):
    x, y = p.mons(p.me), p.mons(p.me2)
    old, new = x[k], y.get(k)
    if new is None:
        return p.bad('it is gone')
    p.expect('top card', new.top, i)
    p.expect('cards there', new.cards, old.cards | {i})
    p.expect('damage', new.damage, old.damage)
    p.expect('may evolve again', new.flags & CAN_EVOLVE, 0)
    p.expect('changed type', new.type, 0)
    p.expect('stage', new.stage, 3 if breeder else p.me.card(i).stage)
    if k == p.me.mons[0].basic:
        p.expect('condition', p.me2.status, 0)
        p.expect('effects', (p.me2.ArenaCardSubstatus1, p.me2.ArenaCardSubstatus2), (0, 0))


def healing_wind(p, i):
    """What 20 damage less each does to the table, if card i is the Dragonite that brings it."""
    if p.me.card(i).label != 'DragoniteLv41' or p.muk():
        return
    for side in (p.me,):
        for m in side.mons:
            m.hp += min(20, m.damage)
            m.damage -= min(20, m.damage)


def breeder(p):
    got = p.moved({('hand', 'play'): 1})
    i = next(iter(got.get(('hand', 'play'), {None})))
    k = next((m.basic for m in p.me2.mons if i in m.cards), None)
    if (i, k) not in can_breed(p):
        return p.bad('%s is on the wrong Pokemon' % (i is not None and p.me.card(i).label))
    healing_wind(p, i)
    evolved(p, i, k, True)
    p.same_mons(but=[k], status=k != p.me.mons[0].basic)


def as_pokemon(p):
    p.moved({})
    x, y = p.same_mons(order=False)
    p.expect('places', [m.basic for m in p.me2.mons], [m.basic for m in p.me.mons] + [p.index])
    new = y.get(p.index)
    if new:
        p.expect('it', (new.hp, new.cards, new.stage, new.plus, new.defender), (10, {p.index}, 0, 0, 0))


def energy_retrieval(n, up_to):
    def rule(p):
        got = p.moved({('hand', 'discard'): n, ('discard', 'hand'): range(up_to + 1)})
        back = got.get(('discard', 'hand'), set())
        p.expect('basic Energy', basic_energies(p.me, back), back)
        p.same_mons()
    return rule


def energy_search(p):
    there = basic_energies(p.me, p.me.deck)
    got = p.moved({('deck', 'hand'): 1 if there else 0}).get(('deck', 'hand'), set())
    p.expect('basic Energy', got <= there, True)
    p.same_mons()


def energy_removal(p):
    got = p.moved({('play', 'discard'): 1}, False).get(('play', 'discard'), set())
    p.expect('Energy', all(p.foe.card(i).energy for i in got), True)
    without(p, False, got)
    p.moved({})
    p.same_mons()


def without(p, me, lost, status=True):
    """Everybody is as before but for the cards in `lost`. Returns whose they were."""
    a, b = (p.me, p.me2) if me else (p.foe, p.foe2)
    x, y = p.mons(a), p.mons(b)
    owners = {k for k in x if x[k].cards & lost}
    for k in owners:
        if k in y:
            p.expect('cards left', y[k].cards, x[k].cards - lost)
            p.expect('HP', y[k].hp, x[k].hp)
    p.same_mons(me, owners, status=status)
    return owners


def super_energy_removal(p):
    mine = p.moved({('play', 'discard'): 1}).get(('play', 'discard'), set())
    theirs = p.moved({('play', 'discard'): range(3)}, False).get(('play', 'discard'), set())
    p.expect('Energy', all(p.me.card(i).energy for i in mine) and all(p.foe.card(i).energy for i in theirs), True)
    without(p, True, mine)
    if len(without(p, False, theirs)) > 1:
        p.bad('Energy left two Pokemon')


def swapped(p, me=True):
    a, b = (p.me, p.me2) if me else (p.foe, p.foe2)
    old, new = [m.basic for m in a.mons], [m.basic for m in b.mons]
    n = old.index(new[0]) if new and new[0] in old else 0
    if not n:
        return p.bad('nobody new is in the Arena')
    old[0], old[n] = old[n], old[0]
    p.expect('places', new, old)
    p.expect('condition', b.status, 0)
    p.expect('effects', (b.ArenaCardSubstatus1, b.ArenaCardSubstatus2, b.ArenaCardChangedWeakness, b.ArenaCardChangedResistance),
             (0, 0, 0, 0))
    p.same_mons(me, order=False, status=False)


def switch(p):
    p.moved({})
    swapped(p)


def gust(p):
    p.moved({}, False)
    swapped(p, False)
    p.moved({})
    p.same_mons()


def pokemon_center(p):
    hurt = [m for m in p.me.mons if m.damage]
    lost = set().union(*(m.energy for m in hurt))
    got = p.moved({('play', 'discard'): len(lost)}).get(('play', 'discard'), set())
    p.expect('discarded', got, lost)
    x, y = p.same_mons(but=[m.basic for m in hurt])
    for m in hurt:
        if m.basic in y:
            p.expect('damage left', y[m.basic].damage, 0)
            p.expect('cards', y[m.basic].cards, m.cards - m.energy)


def poke_ball(p):
    there = {i for i in p.me.deck if p.is_pokemon(p.me, i)}
    got = p.moved({('deck', 'hand'): 1 if there and p.heads else 0}).get(('deck', 'hand'), set())
    p.expect('Pokemon', got <= there, True)
    p.same_mons()


def scoop_up(p):
    mon = gone(p)
    if not mon:
        return
    p.moved({('play', 'hand'): 1, ('play', 'discard'): len(mon.cards) - 1} if len(mon.cards) > 1 else {('play', 'hand'): 1})
    p.expect('in the hand', p.me2.place[mon.basic], HAND)
    arena = mon.basic == p.me.mons[0].basic
    left, now = [m.basic for m in p.me.mons if m.basic != mon.basic], [m.basic for m in p.me2.mons]
    if arena:
        p.expect('condition', p.me2.status, 0)
        p.expect('Pokemon', sorted(now), sorted(left))
    else:
        p.expect('order', now, left)
    p.same_mons(order=False, status=not arena)


def computer_search(p):
    p.moved({('hand', 'discard'): 2, ('deck', 'hand'): 1})
    p.same_mons()


def pokedex(p):
    p.moved({})
    n = min(5, len(p.me.deck))
    p.expect('top cards', sorted(p.me2.pile[:n]), sorted(p.me.pile[:n]))
    p.expect('the rest', p.me2.pile[n:], p.me.pile[n:])
    p.same_mons()


def attached(p, what, only_arena):
    where = p.me2.place[p.index] - 0x10
    if not 0 <= where < p.me.count or only_arena and where:
        return p.bad('it is at $%02x' % p.me2.place[p.index])
    p.moved({})
    k = p.me.mons[where].basic
    x, y = p.same_mons(but=[k])
    p.expect('cards', y[k].cards, x[k].cards | {p.index})
    p.expect('HP', y[k].hp, x[k].hp)
    p.expect(what, getattr(y[k], what), getattr(x[k], what) + 1)


def item_finder(p):
    got = p.moved({('hand', 'discard'): 2, ('discard', 'hand'): 1}).get(('discard', 'hand'), set())
    p.expect('a Trainer', all(p.me.card(i).trainer for i in got), True)
    p.same_mons()


def devolution_spray(p):
    if p.me2.count < p.me.count:  # knocked out
        mon = gone(p)
        if not mon:
            return
        evolutions = sorted((p.me.card(i).stage, p.me.card(i).hp) for i in mon.cards if p.me.card(i).stage)
        lowest = [c.hp for c in (p.me.card(i) for i in mon.cards) if c.stage is not None and c.stage < mon.card.stage]
        if mon.damage < min(lowest):
            p.bad('knocked out with %d damage and %s HP' % (mon.damage, lowest))
        if p.foe2.Prizes.bit_count() != p.foe.Prizes.bit_count() - (p.me.card(mon.basic).label != 'MysteriousFossil'):
            p.bad('no Prize was taken (%s)' % evolutions)
        return
    got = p.moved({('play', 'discard'): range(1, 3)}).get(('play', 'discard'), set())
    owner = [m for m in p.me.mons if m.cards & got]
    if len(owner) != 1:
        return p.bad('cards of %d Pokemon went' % len(owner))
    mon = owner[0]
    stages = sorted(p.me.card(i).stage for i in mon.cards if p.me.card(i).stage)
    p.expect('evolution cards', sorted(p.me.card(i).stage or 0 for i in got), stages[-len(got):])
    x, y = p.same_mons(but=[mon.basic], status=mon.basic != p.me.mons[0].basic)
    new = y[mon.basic]
    p.expect('damage', new.damage, mon.damage)
    p.expect('cards', new.cards, mon.cards - got)
    p.expect('changed type', new.type, 0)
    if mon.basic == p.me.mons[0].basic:
        p.expect('condition', p.me2.status, 0)


def healed(p, most, but=()):
    x, y = p.mons(p.me), p.mons(p.me2)
    who = [k for k in x if k in y and x[k].hp != y[k].hp]
    if len(who) != 1:
        return p.bad('%d Pokemon were healed' % len(who))
    p.expect('healed', y[who[0]].hp - x[who[0]].hp, min(most, x[who[0]].damage))
    p.same_mons(but=who)
    return x[who[0]], y[who[0]]


def potion(p):
    p.moved({})
    pair = healed(p, 20)
    if pair:
        p.expect('cards', pair[1].cards, pair[0].cards)


def super_potion(p):
    lost = p.moved({('play', 'discard'): 1}).get(('play', 'discard'), set())
    pair = healed(p, 40)
    if pair:
        p.expect('cards', pair[1].cards, pair[0].cards - lost)
        p.expect('Energy of that Pokemon', lost <= pair[0].energy, True)


def full_heal(p):
    p.moved({})
    p.same_mons(status=False)
    p.expect('condition', p.me2.status, 0)


def revive(p):
    i = next(iter(p.moved({('discard', 'play'): 1}).get(('discard', 'play'), {None})))
    if i not in basics(p.me, p.me.discard):
        return p.bad('that is no Basic Pokemon')
    x, y = p.same_mons(order=False)
    p.expect('places', [m.basic for m in p.me2.mons], [m.basic for m in p.me.mons] + [i])
    p.expect('damage', y[i].damage, y[i].card.hp // 20 * 10)


def flute(p):
    i = next(iter(p.moved({('discard', 'play'): 1}, False).get(('discard', 'play'), {None})))
    if i not in basics(p.foe, p.foe.discard):
        return p.bad('that is no Basic Pokemon')
    x, y = p.same_mons(False, order=False)
    p.expect('places', [m.basic for m in p.foe2.mons], [m.basic for m in p.foe.mons] + [i])
    p.expect('damage', y[i].damage, 0)
    p.moved({})
    p.same_mons()


def maintenance(p):
    p.expect('hand', len(p.me2.hand), len(p.me.hand) - 2)
    p.expect('hand and deck', p.me2.hand | p.me2.deck | {p.index}, p.me.hand | p.me.deck)
    p.expect('kept', len(p.me2.hand & p.me.hand) >= len(p.me.hand) - 3, True)
    p.same_mons()


def gambler(p):
    p.expect('hand', len(p.me2.hand), min(8 if p.heads else 1, len(p.me.hand | p.me.deck) - 1))
    p.expect('hand and deck', p.me2.hand | p.me2.deck | {p.index}, p.me.hand | p.me.deck)
    p.same_mons()


def recycle(p):
    if not p.heads:
        p.moved({})
        p.expect('deck', p.me2.pile, p.me.pile)
    else:
        i = next(iter(p.moved({('discard', 'deck'): 1}).get(('discard', 'deck'), {None})))
        p.expect('deck', p.me2.pile, [i] + p.me.pile)
    p.same_mons()


always = lambda p: True
others = lambda n: lambda p: len(p.me.hand) > n
bench = lambda p: p.me.count > 1
has_deck = lambda p: bool(p.me.deck)
room = lambda p: p.me.count < 6
energy_in_play = lambda side: any(m.energy for m in side.mons)

RULES = {
    'ProfessorOak': (always, professor_oak),
    'ImposterProfessorOak': (always, imposter),
    'Bill': (always, bill),
    'MrFuji': (bench, mr_fuji),
    'Lass': (always, lass),
    'Imakuni': (always, imakuni),
    'PokemonTrader': (lambda p: any(p.is_pokemon(p.me, i) for i in p.me.hand), pokemon_trader),
    'PokemonBreeder': (can_breed, breeder),
    'ClefairyDoll': (room, as_pokemon),
    'MysteriousFossil': (room, as_pokemon),
    'EnergyRetrieval': (lambda p: others(1)(p) and basic_energies(p.me, p.me.discard), energy_retrieval(1, 2)),
    'SuperEnergyRetrieval': (lambda p: others(2)(p) and basic_energies(p.me, p.me.discard), energy_retrieval(2, 4)),
    'EnergySearch': (has_deck, energy_search),
    'EnergyRemoval': (lambda p: energy_in_play(p.foe), energy_removal),
    'SuperEnergyRemoval': (lambda p: energy_in_play(p.foe) and energy_in_play(p.me), super_energy_removal),
    'Switch': (bench, switch),
    'PokemonCenter': (lambda p: damaged(p.me), pokemon_center),
    'PokeBall': (has_deck, poke_ball),
    'ScoopUp': (bench, scoop_up),
    'ComputerSearch': (lambda p: others(2)(p) and has_deck(p), computer_search),
    'Pokedex': (has_deck, pokedex),
    'PlusPower': (always, lambda p: attached(p, 'plus', True)),
    'Defender': (always, lambda p: attached(p, 'defender', False)),
    'ItemFinder': (lambda p: others(2)(p) and any(p.me.card(i).trainer for i in p.me.discard), item_finder),
    'GustOfWind': (lambda p: p.foe.count > 1, gust),
    'DevolutionSpray': (lambda p: any(m.card.stage for m in p.me.mons), devolution_spray),
    'Potion': (lambda p: damaged(p.me), potion),
    'SuperPotion': (lambda p: [m for m in damaged(p.me) if m.energy], super_potion),
    'FullHeal': (lambda p: p.me.status, full_heal),
    'Revive': (lambda p: room(p) and basics(p.me, p.me.discard), revive),
    'Maintenance': (others(2), maintenance),
    'PokemonFlute': (lambda p: p.foe.count < 6 and basics(p.foe, p.foe.discard), flute),
    'Gambler': (always, gambler),
    'Recycle': (lambda p: bool(p.me.discard), recycle),
}
# the second game's ---------------------------------------------------------------

def excavation(p):
    way = p.move()
    way.pop(p.index, None)
    if len(way) > 1 or any(p.me.card(i).label != 'MysteriousFossil' or w not in (('deck', 'hand'), ('discard', 'hand')) for i, w in way.items()):
        p.bad('moved: %s' % {p.me.card(i).label: w for i, w in way.items()})
    if not way and any(p.me.card(i).label == 'MysteriousFossil' for i in p.me.discard) and not has_deck(p):
        p.bad('it found nothing')
    p.same_mons()


def max_revive(p):
    got = p.moved({('hand', 'discard'): 2, ('discard', 'play'): 1})
    p.expect('Energy', all(p.me.card(i).energy for i in got.get(('hand', 'discard'), ())), True)
    i = next(iter(got.get(('discard', 'play'), {None})))
    if i not in basics(p.me, p.me.discard):
        return p.bad('that is no Basic Pokemon')
    x, y = p.same_mons(order=False)
    p.expect('places', [m.basic for m in p.me2.mons], [m.basic for m in p.me.mons] + [i])
    p.expect('damage', y[i].damage, 0)


def super_scoop_up(p):
    if not p.heads:
        p.moved({})
        return p.same_mons()
    mon = gone(p)
    if not mon:
        return
    p.to_hand = True
    p.moved({('play', 'hand'): len(mon.cards)})
    p.expect('in the hand', mon.cards <= p.me2.hand, True)
    arena = mon.basic == p.me.mons[0].basic
    if arena:
        p.expect('condition', p.me2.status, 0)
    p.same_mons(order=False, status=not arena)


def challenge(p):
    if len(p.me2.hand) > len(p.me.hand) - 1:  # turned down
        return bill(p)
    for me, a, b in ((True, p.me, p.me2), (False, p.foe, p.foe2)):
        got = p.moved({('deck', 'play'): range(6 - a.count + 1)}, me).get(('deck', 'play'), set())
        p.expect('Basic Pokemon', got <= basics(a, a.deck), True)
        x, y = p.same_mons(me, order=False)
        for i in got:
            p.expect('damage', y[i].damage if i in y else None, 0)


def one_from_deck(which):
    def rule(p):
        there = {i for i in p.me.deck if which(p, p.me.card(i))}
        got = p.moved({('deck', 'hand'): 1 if there else 0}).get(('deck', 'hand'), set())
        p.expect('the right kind', got <= there, True)
        p.same_mons()
    return rule


def oaks_revenge(p):
    p.moved({('hand', 'discard'): 1})
    p.same_mons()
    p.expect("the other's hand", len(p.foe2.hand), min(4, len(p.foe.hand | p.foe.deck)))
    p.expect("the other's hand and deck", p.foe2.hand | p.foe2.deck, p.foe.hand | p.foe.deck)
    p.same_mons(False)


def sleep(p):
    p.moved({})
    p.same_mons()
    p.same_mons(False, status=False)
    p.moved({}, False)
    p.expect('condition', p.foe2.status, p.foe.status & 0xf0 | 2 if p.heads and not unshaken(p, p.foe) else p.foe.status)


def computer_error(p):
    p.expect('the turn is over', p.t.after is not None, True)
    for me, a in ((True, p.me), (False, p.foe)):
        p.moved({('deck', 'hand'): range(min(5, len(a.deck)) + 1)}, me)
        p.same_mons(me)


def digger(p):
    who = p.me if not p.heads else p.foe
    now = p.me2 if not p.heads else p.foe2
    hit = next((m for m in now.mons if m.basic == who.mons[0].basic), None)
    p.expect('damage', who.mons[0].hp - (hit.hp if hit else 0), 10)


def recall(p):
    i = next(iter(p.moved({('discard', 'deck'): 1}).get(('discard', 'deck'), {None})))
    p.expect('an Evolution card', bool(i is not None and p.me.card(i).pokemon and p.me.card(i).stage), True)
    p.expect('deck', p.me2.pile, [i] + p.me.pile)
    p.same_mons()


def goop(p):
    p.moved({})
    p.same_mons(but=[m.basic for m in p.me.mons if m.type])  # a Venomoth is what it was again
    p.expect('no Powers', p.t.g.read('wGoopGasAttackActiveTurns') != 0, True)


def teleporter(p):
    n = min(4, len(p.me.deck)) if p.heads else 0
    p.moved({('deck', 'hand'): n})
    draws(p, p.me, p.me2, n)
    p.same_mons()


def master_ball(p):
    top = p.me.pile[:7]
    there = {i for i in top if p.is_pokemon(p.me, i)}
    got = p.moved({('deck', 'hand'): range(bool(there) + 1)}).get(('deck', 'hand'), set())
    p.expect('from the top 7', got <= there, True)
    p.same_mons()


def garbage_run(p):
    got = p.moved({('discard', 'deck'): range(4)}).get(('discard', 'deck'), set())
    p.expect('the right kind', all(p.me.card(i).pokemon or p.me.card(i).basic_energy for i in got), True)
    p.same_mons()


def sneak_attack(p):
    there = {i for i in p.foe.hand if p.foe.card(i).trainer}
    got = p.moved({('hand', 'deck'): range(bool(there), bool(there) + 1)}, False).get(('hand', 'deck'), set())
    p.expect('a Trainer', got <= there, True)
    p.moved({})
    p.same_mons()
    p.same_mons(False)


def here_comes(p):
    p.moved({})
    p.same_mons()


def rockets_trap(p):
    n = min(3, len(p.foe.hand)) if p.heads else 0
    p.moved({('hand', 'deck'): n}, False)
    p.moved({})
    p.same_mons()
    p.same_mons(False)


def evolution_of(what):
    return lambda p, c: c.pokemon and c.stage and what(c)


COLORLESS_ONE, DARK_ONE = evolution_of(lambda c: c.type == 6), evolution_of(lambda c: c.name.startswith('Dark '))
RULES.update({
    'FossilExcavation': (lambda p: has_deck(p) or any(p.me.card(i).label == 'MysteriousFossil' for i in p.me.discard), excavation),
    'MaxRevive': (lambda p: room(p) and basics(p.me, p.me.discard) and sum(p.me.card(i).energy for i in hand_others(p)) > 1, max_revive),
    'SuperScoopUp': (bench, super_scoop_up),
    'Challenge': (always, challenge),
    'MoonStone': (has_deck, one_from_deck(COLORLESS_ONE)),
    'ImposterOaksRevenge': (others(1), oaks_revenge),
    'Sleep': (always, sleep),
    'ComputerError': (always, computer_error),
    'Digger': (always, digger),
    'PokemonRecall': (lambda p: any(p.me.card(i).pokemon and p.me.card(i).stage for i in p.me.discard), recall),
    'TheBosssWay': (has_deck, one_from_deck(DARK_ONE)),
    'GoopGasAttack': (always, goop),
    'BillsTeleporter': (has_deck, teleporter),
    'BillsComputer': (lambda p: False, None),
    'MasterBall': (has_deck, master_ball),
    'NightlyGarbageRun': (lambda p: any(p.me.card(i).pokemon or p.me.card(i).basic_energy for i in p.me.discard), garbage_run),
    'RocketsSneakAttack': (always, sneak_attack),
    'HereComesTeamRocket': (always, here_comes),
    'TheRocketsTrap': (lambda p: bool(p.foe.hand), rockets_trap),
})
SEARCHES = {'MoonStone': COLORLESS_ONE, 'TheBosssWay': DARK_ONE}  # what can be taken from the list


STAYS = ('ClefairyDoll', 'MysteriousFossil', 'PlusPower', 'Defender')
OTHER_SIDE = ('Challenge', 'ImposterOaksRevenge', 'Sleep', 'ComputerError', 'Digger', 'RocketsSneakAttack', 'TheRocketsTrap', 'GoopGasAttack', 'ImposterProfessorOak', 'Lass', 'EnergyRemoval', 'SuperEnergyRemoval', 'GustOfWind', 'PokemonFlute', 'DevolutionSpray')


# tables at random -----------------------------------------------------------------

class Dealer:
    def __init__(self, table):
        self.all = list(table.all.values())
        self.table = table
        self.pokemon = [c for c in self.all if c.pokemon]
        self.basics = [c for c in self.pokemon if not c.stage]
        self.energy = [c for c in self.all if c.energy]
        self.trainers = [c for c in self.all if c.trainer]

    def mon(self, rnd, arena, card=None):
        r = rnd.random()
        card = card or (self.table.by_label[rnd.choice(POKEMON_IN_PLAY)] if r < .08 else
                        rnd.choice(self.pokemon if r < .65 else self.basics))
        mon = Mon(card, [rnd.choice(self.energy) for _ in range(rnd.choice((0, 0, 1, 2, 3)))])
        mon.hurt = rnd.choice((0, 0, 10, 20, 30, 40, 50, card.hp - 10))
        if mon.hurt >= card.hp:
            mon.hurt = 0
        if card.pokemon:
            mon.breeder = card.stage == 2 and rnd.random() < .3
            if arena and rnd.random() < .5:
                mon.status = rnd.choice((0, 0x80, 0xc0)) | rnd.choice((0, 1, 2, 3))
        if card.label == 'Venomoth' and rnd.random() < .5:
            mon.type = 0x80 | rnd.randrange(6)
        mon.flags = rnd.choice((0x80, 0x80, 0x80, 0))
        mon.plus = int(arena and rnd.random() < .15)
        mon.defender = int(rnd.random() < .1)
        return mon

    def cards(self, rnd, n):
        return [rnd.choice(rnd.choice((self.pokemon, self.basics, self.energy, self.trainers))) for _ in range(n)]

    def half(self, rnd, first=None):
        mons = [self.mon(rnd, not n, first if not n else None) for n in range(rnd.choice((1, 2, 3, 3, 4, 6)))]
        half = Half(mons[0], mons[1:], self.cards(rnd, rnd.choice((0, 1, 2, 3, 5, 7))), self.cards(rnd, rnd.choice((0, 0, 1, 4, 6))))
        used = sum(1 + len(m.energy) + m.plus + m.defender + len(self.table.line(self.table.find(m.card))) - (m.breeder) for m in mons)
        room = 60 - 4 - used - len(half.hand) - len(half.discard) - 8
        half.filler = self.cards(rnd, 7)
        if rnd.random() < .25:
            half.rest = 'discard'
            half.deck = self.cards(rnd, min(room, rnd.choice((0, 1, 2, 3, 4, 6, 9))))
        return half


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--card', nargs='*')
    ap.add_argument('--runs', type=int, default=60)
    ap.add_argument('--first', type=int, default=0)
    ap.add_argument('--verbose', action='store_true')
    ap.add_argument('--animations', action='store_true')
    args = ap.parse_args()
    table = Scenes(*read_cards())
    dealer = Dealer(table)
    missing = {c.label for c in table.all.values() if c.trainer} - set(RULES)
    bad = total = 0
    if missing:
        print('no rule for', missing)
        bad += 1
    for label in args.card or RULES:
        card = table.by_label[label]
        possible, rule = RULES[label]
        count = {'played': 0, 'backed out': 0, 'not possible': 0}
        for seed in range(args.first, args.first + args.runs):
            rnd = random.Random('%s %d' % (label, seed))
            me, foe = dealer.half(rnd), dealer.half(rnd)
            if label == 'PokemonBreeder' and rnd.random() < .8:
                two = rnd.choice([c for c in dealer.pokemon if c.stage == 2])
                me.hand.append(two)
                mon = me.mons[rnd.randrange(len(me.mons))]
                mon.__init__(table.line(two)[-1], mon.energy, 0, mon.status, mon.plus, mon.defender, mon.flags)
                if mon.card.trainer:
                    mon.status = 0
            if rnd.random() < .7:  # enough for what most of them ask for
                me.hand += dealer.cards(rnd, 3)
                for half in (me, foe):
                    if half.rest == 'deck':
                        half.discard += [rnd.choice(dealer.energy[:6]), rnd.choice(dealer.trainers), rnd.choice(dealer.basics)]
            headache = rnd.random() < .05
            me.sub3 = 2 if headache else 0
            me.hand.append(card)
            only_a = seed % 3 == 0
            heads = rnd.random() < .6

            def choose(n, where):
                callers = table.g.callers()
                if where == 'DisplayCardPage' and {'DisplayCardPage', 'OpenCardPage'} & set(callers[:4]):
                    return 'b'
                if label == 'FossilExcavation' and only_a and 'HandleYesOrNoMenu' in callers[:4]:
                    return 'a'  # the deck
                if (only_a or label == 'Pokedex') and (where == 'HandleYesOrNoMenu' or 'HandleYesOrNoMenu' in callers[:4]):
                    return 'a' if table.pressed[-1] == 'left' else 'left'  # NO is what the cursor is at
                if label in ('RocketsSneakAttack', 'MasterBall', 'PokemonTrader') and n > 40 and 'DisplayCardList' in callers:
                    if 'CardListItemSelectionMenu' in callers[:3] or where == 'CardListItemSelectionMenu':
                        return 'a'
                    there = table.g.read('wDuelTempList', 61)
                    side = Side(table, 'wOpponent' if label == 'RocketsSneakAttack' else 'wPlayer')
                    allowed = [i for i, c in enumerate(there[:there.index(0xff)]) if (side.card(c).trainer if label == 'RocketsSneakAttack' else side.card(c).pokemon)]
                    now = table.g.read('hCurMenuItem')
                    return 'b' if not allowed or n % 9 == 8 else 'a' if now == allowed[0] else 'down' if now < allowed[0] else 'up'
                if (label in ('EnergySearch', 'PokeBall') or label in SEARCHES) and n > 20 and 'DisplayCardList' in callers:
                    # a long list, and most of it is not allowed: go to the first one that is
                    side = Side(table, 'wPlayer')
                    allowed = [i for i, c in enumerate(side.pile) if (
                        SEARCHES[label](None, side.card(c)) if label in SEARCHES else side.card(c).basic_energy if label == 'EnergySearch' else side.card(c).pokemon)]
                    if not allowed:
                        return rnd.choice(('b', 'a'))
                    if 'CardListItemSelectionMenu' in callers[:3] or where == 'CardListItemSelectionMenu':
                        return 'a'
                    if n > 60 and n % 6 == 0:
                        return 'b'  # out of Select and Check, if that is what it moves in
                    now = table.g.read('hCurMenuItem')  # with what is scrolled away
                    return 'a' if now == allowed[0] else 'down' if now < allowed[0] else 'up'
                if label == 'Pokedex' and n:  # each of five has to be chosen
                    return 'b' if not only_a and rnd.random() < .08 else ('up' if n // 14 % 2 else 'down') if n % 2 else 'a'
                if only_a and (label not in ('Lass', 'RocketsSneakAttack') or n < 20):  # which ends by looking at a hand
                    if n > 70:  # there may be nothing to choose
                        return rnd.choice(('a', 'b', 'down'))
                    return 'a' if n < 6 else rnd.choice(('a', 'a', 'down'))
                if n > 90:
                    return rnd.choice(('b', 'a', 'down'))
                return rnd.choice(['a'] * 10 + ['down'] * 4 + ['b'] * 4 + ['up', 'left', 'right'])
            coins = ['heads', 'tails'] if label == 'Digger' and heads else ['heads' if heads else 'tails']
            before, after, problem = table.play(me, foe, ['a', 'a', 'a'], choose, coins, seed + 1,
                                                limit=260, animations=args.animations)
            total += 1
            problems = [problem] if problem else []
            if any(s.wrong() for s in before):
                problems.append('THE TEST laid a wrong table: %s' % [s.wrong() for s in before])
            if not problems:
                p = Play(table, card, before, after, heads)
                hay_fever = not p.muk() and any(m.card.label == 'DarkVileplume' and (n or not s.status & 0xf) for s in before for n, m in enumerate(s.mons))
                can = bool(possible(p)) and not headache and not hay_fever
                was = after[0].place[p.index] != HAND
                if was and not can:
                    p.bad('it could be played')
                elif not was and can and 'PlayTrainerCard.cant_use' in table.events:
                    p.bad('it could not be played')
                elif not was:
                    count['backed out' if can else 'not possible'] += 1
                    for side, side2 in zip(before, after):
                        if side.changed(side2):
                            p.bad('something changed: %s' % side.changed(side2))
                else:
                    count['played'] += 1
                    rule(p)
                    if label not in STAYS:
                        p.discarded()
                    if label not in OTHER_SIDE:
                        p.same_side(False)
                    if label != 'Digger':
                        p.expect('Prizes', p.me2.Prizes, p.me.Prizes)
                for who, side in zip(('', "the other's "), after):
                    p.problems += [who + w for w in side.wrong()]
                problems = p.problems
            if problems:
                bad += 1
                print('%-20s run %d: %s' % (label, seed, '; '.join(problems)[:600]), flush=True)
                if args.verbose:
                    show = lambda h: '%s | hand %s | discard %s' % ([(table.find(m.card).label, m.hurt, m.status, len(m.energy)) for m in h.mons],
                                                                    [table.find(c).label for c in h.hand], [table.find(c).label for c in h.discard])
                    print('   ', show(me), '\n   ', show(foe), '\n   ', table.pressed, table.events)
        print('%-20s %s' % (label, ', '.join('%d %s' % (n, w) for w, n in count.items())), flush=True)
    print('%d plays, %d wrong' % (total, bad))
    sys.exit(bad > 0)


if __name__ == '__main__':
    main()
