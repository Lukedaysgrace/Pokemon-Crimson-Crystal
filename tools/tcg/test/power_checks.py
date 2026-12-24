#!/usr/bin/env python3
"""Do Pokemon Powers, evolving, Energy cards and retreating follow the rules?

usage: power_checks.py [--only NAME ...] [--runs N] [--first N] [--verbose]

Like trainer_checks.py: random tables in tcg_standalone.gbc (make tcg-standalone), the
buttons, and for each Power a rule made from the text on the card. NAME is a card with a
Power (as in tcg/src/data/cards.asm), or

    hand     any Pokemon from the hand: Bench, evolution, and Powers that work at once
    energy   Energy cards, with and without Rain Dance
    retreat  the cost, with and without Retreat Aid, and what forbids it

Muk's Toxic Gas and conditions turn up often enough to see that they stop what they
should. Backing out must leave everything as it was.
"""

import argparse
import random
import sys

from card_effects import read_cards
from scene import CAN_EVOLVE, HAND, USED_POWER, Mon, Scenes, Side
from trainer_checks import Dealer, Play, basics, damaged, draws, evolved, gone, healing_wind, swapped, unshaken

COLORLESS = 6


class Use(Play):
    """Using the Power of the Pokemon at place `slot`."""

    def __init__(self, table, before, after, heads, slot=0):
        self.t, self.heads, self.slot = table, heads, slot
        self.me, self.foe = before
        self.me2, self.foe2 = after
        self.index = None
        self.problems = []

    @property
    def mon(self):
        return self.me.mons[self.slot]

    def able(self):
        """Not stopped by a condition or by Toxic Gas."""
        return not self.muk() and not (self.slot == 0 and self.me.status & 0xf)

    def fresh(self):
        return not self.mon.flags & USED_POWER

    def used(self, k=None):
        """The Pokemon is marked as having used its Power this turn."""
        new = self.mons(self.me2).get(k or self.mon.basic)
        if new and not new.flags & USED_POWER:
            self.bad('it could be used again')
        if new:
            new.flags &= ~USED_POWER
            if self.mon.flags & USED_POWER:
                self.bad('it had been used')


def colour(side, mon):
    return mon.type & 0xf if mon.type else COLORLESS if mon.card.trainer else mon.card.type


def solar_power(p):
    p.used()
    p.moved({})
    p.same_mons(status=False)
    p.same_mons(False, status=False)
    p.expect('conditions', (p.me2.status, p.foe2.status), (0, 0))


def energy_trans(p):
    p.moved({})
    x, y = p.same_mons(but=[m.basic for m in p.me.mons])
    for k in x:
        a, b = x[k], y[k]
        p.expect('HP and so on', (b.hp, b.top, b.stage, b.type, b.flags, b.plus, b.defender), (a.hp, a.top, a.stage, a.type, a.flags, a.plus, a.defender))
        for i in a.cards ^ b.cards:
            if p.me.card(i).label != 'GrassEnergy':
                p.bad('%s went from one to another' % p.me.card(i).label)
    p.same_side(False)


def heal(p):
    p.used()
    p.moved({})
    x, y = p.mons(p.me), p.mons(p.me2)
    change = {k: y[k].hp - x[k].hp for k in x if y[k].hp != x[k].hp}
    p.expect('healed', list(change.values()), [10] if p.heads else [])
    p.same_mons(but=change)
    p.same_side(False)


def shift(p):
    p.used()
    p.moved({})
    p.same_mons(but=[p.mon.basic])
    now = p.mons(p.me2)[p.mon.basic]
    there = {colour(s, m) for s in (p.me, p.foe) for m in s.mons} - {COLORLESS}
    if not now.type & 0x80 or now.type & 0x7f not in there:
        p.bad('the type is $%02x, and there are %s' % (now.type, there))
    p.expect('HP and cards', (now.hp, now.cards), (p.mon.hp, p.mon.cards))
    p.same_side(False)


def cowardice(p):
    mon = gone(p)
    if not mon:
        return
    p.expect('who', mon.top, p.mon.top)
    p.expect('in the hand', p.me2.place[mon.top], HAND)
    rest = len(mon.cards) - 1
    p.moved({('play', 'hand'): 1, ('play', 'discard'): rest} if rest else {('play', 'hand'): 1})
    p.expect('the others', sorted(m.basic for m in p.me2.mons), sorted(m.basic for m in p.me.mons if m is not mon))
    p.same_mons(order=False, status=p.slot != 0)
    if p.slot == 0:
        p.expect('condition', p.me2.status, 0)
    p.same_side(False)


def nothing(p):
    p.moved({})
    p.same_mons()
    p.same_side(False)


def peek(p):
    p.used()
    nothing(p)


def damage_moved(p, only_to=None):
    p.moved({})
    x, y = p.same_mons(but=[m.basic for m in p.me.mons])
    p.expect('all damage', sum(m.damage for m in y.values()), sum(m.damage for m in x.values()))
    for k in x:
        a, b = x[k], y[k]
        p.expect('cards and so on', (b.cards, b.top, b.stage, b.type, b.flags, b.plus, b.defender), (a.cards, a.top, a.stage, a.type, a.flags, a.plus, a.defender))
        if only_to is not None and k != only_to and b.damage > a.damage:
            p.bad('%s got damage' % a.card.label)
    p.same_side(False)


def curse(p):
    p.used()
    p.same_mons()
    x, y = p.mons(p.foe), p.mons(p.foe2)
    left = [k for k in x if k not in y]
    change = sorted(y[k].hp - x[k].hp for k in x if k in y and y[k].hp != x[k].hp)
    if left:  # the counter was one too many
        p.expect('change', change, [10])
        p.expect('HP of the one Knocked Out', [x[k].hp for k in left], [10])
        doll = x[left[0]].card.trainer
        p.expect('Prizes', p.me2.Prizes.bit_count(), p.me.Prizes.bit_count() - (not doll))
        p.expect('its cards', x[left[0]].cards <= p.foe2.discard, True)
    else:
        p.expect('change', change, [-10, 10])
        p.expect('Prizes', p.me2.Prizes, p.me.Prizes)
        p.moved({}, False)


def step_in(p):
    p.moved({})
    p.expect('who is in the Arena', p.me2.mons[0].basic, p.mon.basic)
    p.used()
    swapped(p)
    p.same_side(False)


def discarded(p):
    mon = gone(p)
    if mon:
        p.expect('who', mon.basic, p.mon.basic)
        p.moved({('play', 'discard'): len(mon.cards)})
        p.same_mons(order=False)
        p.same_side(False)


# the second game's

def spread(condition):
    """Heads: the Defending Pokemon gets it. Tails: the Active Pokemon of whoever tried."""
    def rule(p):
        p.used()
        p.moved({})
        p.same_mons(status=False)
        p.same_mons(False, status=False)
        p.moved({}, False)
        for hit, a, b in ((p.heads, p.foe, p.foe2), (not p.heads, p.me, p.me2)):
            p.expect('condition', b.status, a.status & 0xf0 | condition if hit and not unshaken(p, a) else a.status)
    return rule


def used_only(p):
    p.used()
    nothing(p)


def poison_mist(p):
    new = p.me2.mons[p.slot]
    p.expect('Poison Mist', bool(new.flags & 8), p.heads)
    new.flags &= ~8
    used_only(p)


def fires(p):
    """Fire Energy of the others."""
    return {i for m in p.me.mons if m is not p.mon for i in m.energy if p.me.card(i).label in ('FireEnergy', 'RainbowEnergy')}


def gather_fire(p):
    p.used()
    p.moved({})
    x, y = p.same_mons(but=[m.basic for m in p.me.mons])
    came = y[p.mon.basic].cards - p.mon.cards
    p.expect('one Fire Energy', len(came) == 1 and came <= fires(p), True)
    for k in x:
        p.expect('HP', y[k].hp, x[k].hp)
        if k != p.mon.basic:
            p.expect('cards', y[k].cards, x[k].cards - came)
    p.same_side(False)


def rebirth(p):
    there = {i for i in p.me.deck if p.me.card(i).name == 'Staryu'}
    if not there:
        return nothing(p)
    p.moved({('play', 'discard'): len(p.mon.cards), ('deck', 'play'): 1})
    new = p.me2.mons[p.slot]
    p.expect('a Staryu', new.top in there, True)
    p.expect('all of it', (new.damage, new.cards, new.stage), (0, {new.top}, 0))
    if p.slot == 0:
        p.expect('condition', p.me2.status, 0)
    others = [m.basic for m in p.me.mons if m is not p.mon]
    p.expect('the others', [m.basic for m in p.me2.mons if m is not new], others)
    x, y = p.mons(p.me), p.mons(p.me2)
    for k in others:
        p.expect('other Pokemon', (y[k].hp, y[k].cards), (x[k].hp, x[k].cards))
    p.same_side(False)


def fossil_guidance(p):
    p.used()
    i = next(iter(p.moved({('discard', 'hand'): 1} if p.heads else {}).get(('discard', 'hand'), {None})))
    if p.heads:
        p.expect('it', p.me.card(i).label if i is not None else None, 'MysteriousFossil')
    p.same_mons()
    p.same_side(False)


def fossilization(p):
    if not p.heads:
        return used_only(p)
    p.to_hand = True
    got = p.move()
    evolutions = {i for i, w in got.items() if w == ('play', 'hand')}
    owner = [m for m in p.me.mons if m.cards & evolutions]
    if len(owner) != 1:
        return p.bad('cards of %d Pokemon' % len(owner))
    mon = owner[0]
    p.expect('a fossil', p.me.card(mon.basic).label, 'MysteriousFossil')
    p.expect('all its Evolution cards', evolutions >= {i for i in mon.cards if p.me.card(i).stage}, True)
    left = p.mons(p.me2).get(mon.basic)
    if mon.damage >= 10:
        p.expect('Knocked Out', left, None)
        p.expect('Prizes', p.foe2.Prizes, p.foe.Prizes)
    elif left:
        p.expect('HP', left.hp, 10)
        p.expect('others', len(got), len(evolutions))


def matter_exchange(p):
    p.used()
    got = p.moved({('hand', 'discard'): 1, ('deck', 'hand'): 1})
    draws(p, p.me, p.me2, 1)
    p.same_mons()
    p.same_side(False)


def play_tricks(p):
    p.used()
    p.same_mons()
    p.moved({})
    x, y = p.mons(p.foe), p.mons(p.foe2)
    p.expect('nobody is gone', list(x), list(y))
    p.expect('all damage', sum(m.damage for m in x.values()), sum(m.damage for m in y.values()))
    for k in x:
        p.expect('cards', y[k].cards, x[k].cards)


def trickery(p):
    p.used()
    top = p.me.pile[0]
    got = p.moved({('deck', 'prize'): 1, ('prize', 'deck'): 1})
    p.expect('the top card', got.get(('deck', 'prize')), {top})
    p.expect('deck', p.me2.pile[1:], p.me.pile[1:])
    p.expect('Prizes', p.me2.Prizes, p.me.Prizes)
    p.same_mons()
    p.same_side(False)


def helping_hand(p):
    p.used()
    p.moved({})
    p.same_mons(status=False)
    p.same_side(False)
    s = p.me.status
    one = {s & 0xf0, s & 0x0f} if s & 0xf0 and s & 0x0f else {0}
    if p.me2.status not in (one if p.heads else {s}):
        p.bad('condition was $%02x and is $%02x' % (s, p.me2.status))


def evolutionary_light(p):
    p.used()
    there = {i for i in p.me.deck if p.me.card(i).pokemon and p.me.card(i).stage}
    got = p.moved({('deck', 'hand'): 1 if there else 0}).get(('deck', 'hand'), set())
    p.expect('Evolution card', got <= there, True)
    p.same_mons()
    p.same_side(False)


def special_delivery(p):
    p.used()
    top = p.me.pile[0]
    now = p.me2.pile
    p.expect('deck', now[1:], p.me.pile[1:])
    p.expect('hand and top card', p.me2.hand | {now[0]}, p.me.hand | {top})
    p.same_mons()
    p.same_side(False)


def is_magnemite(p, i):
    return p.me.card(i).name == 'Magnemite'


def magnet(p):
    """Heads: a Magnemite from the deck to the Bench."""
    p.used()
    got = p.move()
    new = [i for i, way in got.items() if way == ('deck', 'play')]
    p.expect('others', len(got), len(new))
    there = any(is_magnemite(p, i) for i in p.me.deck)
    if not p.heads or not there:
        p.expect('cards for the Bench', len(new), 0)
    elif len(new) != 1 or not is_magnemite(p, new[0]):
        p.bad('it brought %s' % p.me.names(new))
    p.expect('Pokemon', p.me2.count, p.me.count + len(new))
    p.expect('places', [m.basic for m in p.me2.mons], [m.basic for m in p.me.mons] + new)
    p.same_mons(order=False)
    p.same_side(False)


def grass(p):
    return any(p.me.card(i).label == 'GrassEnergy' for m in p.me.mons for i in m.cards)


POWERS = {
    'VenusaurLv64': (lambda p: p.able() and p.fresh() and (p.me.status or p.foe.status), solar_power),
    'VenusaurLv67': (lambda p: p.able() and grass(p), energy_trans),
    'Vileplume': (lambda p: p.able() and p.fresh() and damaged(p.me), heal),
    'Venomoth': (lambda p: p.able() and p.fresh(), shift),
    'Tentacool': (lambda p: p.able() and p.me.count > 1 and p.mon.flags & CAN_EVOLVE, cowardice),
    'Mankey': (lambda p: p.able() and p.fresh(), peek),
    'Alakazam': (lambda p: p.able() and damaged(p.me), damage_moved),
    'Slowbro': (lambda p: p.able() and damaged(p.me) and p.mon.hp > 10, lambda p: damage_moved(p, p.mon.basic)),
    'Gengar': (lambda p: p.able() and p.fresh() and p.foe.count > 1 and damaged(p.foe), curse),
    'DragoniteLv45': (lambda p: p.able() and p.fresh() and p.slot, step_in),
    'VenusaurAltLv67': (lambda p: p.able() and grass(p), energy_trans),
    'DarkGloom': (lambda p: p.able() and p.fresh(), spread(1)),
    'WeezingLv26': (lambda p: p.able() and p.fresh(), poison_mist),
    'CharmanderLv9': (lambda p: p.able() and p.fresh() and fires(p), gather_fire),
    'DarkStarmie': (lambda p: p.able() and any(p.me.card(i).name == 'Staryu' for i in p.me.deck), rebirth),
    'OmanyteLv20': (lambda p: p.able() and p.fresh(), used_only),
    'OmanyteLv22': (lambda p: p.able() and p.fresh() and any(p.me.card(i).label == 'MysteriousFossil' for i in p.me.discard), fossil_guidance),
    'MankeyAltLv7': (lambda p: p.able() and p.fresh(), peek),
    'KabutoLv22': (lambda p: p.able() and p.fresh(), fossilization),
    'DarkKadabra': (lambda p: p.able() and p.fresh() and p.me.hand and p.me.deck, matter_exchange),
    'DarkGengar': (lambda p: p.able() and p.fresh() and p.foe.count > 1 and damaged(p.foe), play_tricks),
    'DrowzeeLv10': (lambda p: p.able() and p.fresh(), spread(2)),
    'RattataLv12': (lambda p: p.able() and p.fresh() and p.me.deck, trickery),
    'WigglytuffLv40': (lambda p: p.able() and p.fresh() and p.slot and p.me.status, helping_hand),
    'DarkDragonair': (lambda p: p.able() and p.fresh() and p.me.deck, evolutionary_light),
    'DragoniteLv43': (lambda p: p.able() and p.fresh() and p.me.deck, special_delivery),
    'MagnemiteGB2Lv15': (lambda p: p.able() and p.fresh() and p.me.deck and p.me.count < 6, magnet),
    'ClefairyDoll': (lambda p: p.me.count > 1, discarded),
    'MysteriousFossil': (lambda p: p.me.count > 1, discarded),
}
# these say when they work by themselves. The menu must not do anything with them
PASSIVE = ('Muk', 'Charizard', 'MoltresLv37', 'Blastoise', 'Omanyte', 'ArticunoLv37', 'ZapdosLv68', 'Machamp', 'Kabuto', 'Aerodactyl',
           'HaunterLv17', 'MrMime', 'MewLv8', 'Dodrio', 'Snorlax', 'DragoniteLv41',
           'DarkIvysaur', 'MetapodLv20', 'KakunaLv20', 'DarkGolbat', 'DarkVileplume', 'DarkMuk', 'CharizardAltLv76', 'MoltresLv40', 'BlastoiseAltLv52',
           'DarkGyarados', 'ArticunoLv34', 'DugtrioLv40', 'DarkDugtrio', 'DarkPrimeape', 'DarkSlowbro', 'GengarLv40', 'HypnoLv30', 'MrMimeLv20',
           'GRsMewtwo', 'DarkClefable', 'SnorlaxLv35', 'DarkDragonite')


# from the hand -------------------------------------------------------------------

def aerodactyl(p):
    return not p.muk() and any(m.card.label == 'Aerodactyl' and (n or not s.status & 0xf) for s in (p.me, p.foe) for n, m in enumerate(s.mons))


def can_go_on(p, card):
    return [] if aerodactyl(p) else [m.basic for m in p.me.mons if m.card.name == card.before and m.flags & CAN_EVOLVE]


def play_pokemon(p, i):
    """What playing card i has to have done, its Power included."""
    card = p.me.card(i)
    x, y = p.mons(p.me), p.mons(p.me2)
    muk = p.muk() or card.label == 'Muk'
    if card.label == 'Muk':  # Toxic Gas makes Venomoths Grass Pokemon again
        for side in (p.me, p.foe):
            for m in side.mons:
                m.type = 0
    power = None if muk else card.label
    if card.stage:
        k = next((m.basic for m in p.me2.mons if i in m.cards), None)
        if k not in can_go_on(p, card):
            return p.bad('%s is on the wrong Pokemon' % card.label)
        if power:
            healing_wind(p, i)
        evolved(p, i, k, False)
        p.index = i
        came = {('deck', 'play'): range(3)} if power == 'DarkDragonite' else {('discard', 'hand'): range(4)} if power == 'DarkSlowbro' else {}
        got = p.moved(came)
        p.same_mons(but=[k], status=k != p.me.mons[0].basic, order=power != 'DarkDragonite')
        for i in set().union(*got.values()) if got else ():
            c = p.me.card(i)
            p.expect('the right kind', bool(c.pokemon and (power == 'DarkSlowbro' or not c.stage)), True)
        if power == 'DarkGolbat':
            hit_by_golbat(p)
        elif power == 'GengarLv40' and p.heads:
            sent_home(p)
        else:
            p.same_side(False)
        return
    p.index = i
    new = y.get(i)
    zapped = power == 'ZapdosLv68'
    if not zapped:
        p.same_mons(order=False)
        p.expect('places', [m.basic for m in p.me2.mons], [m.basic for m in p.me.mons] + [i])
    if new:
        p.expect('it', (new.hp, new.cards, new.stage, new.flags & CAN_EVOLVE, new.type), (card.hp, {i}, 0, 0, 0))
    if power in ('MoltresLv37', 'MoltresLv40'):
        fire = {j for j in p.me.deck if p.me.card(j).label == 'FireEnergy'}
        got = p.moved({('deck', 'hand'): range(min(1, len(fire)), min(4, len(fire)) + 1)}).get(('deck', 'hand'), set())
        p.expect('Fire Energy', got <= fire, True)
        p.same_side(False)
    elif power == 'ArticunoLv37':
        p.moved({})
        immune = unshaken(p, p.foe)
        p.same_mons(False, status=False)
        want = p.foe.status & 0xf0 | 3 if p.heads and not immune else p.foe.status
        p.expect("the other's condition", p.foe2.status, want)
    elif zapped:
        hurt = []
        for a, b in ((p.me, p.me2), (p.foe, p.foe2)):
            after = p.mons(b)
            for m in a.mons:
                left = after[m.basic].hp if m.basic in after else 0
                if left != m.hp:
                    hurt.append((m.card.label, m.hp - left, m.hp))
        if len(hurt) != 1 or hurt[0][1] != min(30, hurt[0][2]):
            p.bad('damage: %s' % hurt)
        if new and new.hp != card.hp:
            p.bad('it hit itself')
    else:
        p.moved({})
        p.same_side(False)


def hit_by_golbat(p):
    x, y = p.mons(p.foe), p.mons(p.foe2)
    change = [x[k].hp - (y[k].hp if k in y else 0) for k in x]
    p.expect('damage', [d for d in change if d], [10])
    p.expect('Prizes', p.me2.Prizes.bit_count(), p.me.Prizes.bit_count() - sum(k not in y and not x[k].card.trainer for k in x))


def sent_home(p):
    """Power of Darkness: one of the other's Pokemon is in the hand again, with everything."""
    mon = gone(p, False)
    if mon:
        p.expect('in the hand', mon.cards <= p.foe2.hand, True)
        p.expect('and nothing else', p.foe2.hand, p.foe.hand | mon.cards)
        p.same_mons(False, order=False, status=mon.basic != p.foe.mons[0].basic)
        p.expect('Prizes', p.me2.Prizes, p.me.Prizes)


def play_energy(p, i, played, played2):
    card = p.me.card(i)
    k = next((m.basic for m in p.me2.mons if i in m.cards), None)
    p.index = i
    if card.label == 'RainbowEnergy' and any(m.hp == 10 for m in p.me.mons) and p.me2.count < p.me.count:
        mon = gone(p)
        if mon:
            p.expect('its HP', mon.hp, 10)
            p.expect('Prizes', p.foe2.Prizes.bit_count(), p.foe.Prizes.bit_count() - (not mon.card.trainer))
        return
    if k is None:
        return p.bad('the Energy is nowhere')
    p.moved({})
    cured = card.label == 'FullHealEnergy' and k == p.me.mons[0].basic
    p.same_mons(but=[k], status=not cured)
    if cured:
        p.expect('condition', p.me2.status, 0)
    x, y = p.mons(p.me), p.mons(p.me2)
    p.expect('cards', y[k].cards, x[k].cards | {i})
    p.expect('HP', y[k].hp, x[k].hp + {'PotionEnergy': min(10, x[k].damage), 'RainbowEnergy': -10}.get(card.label, 0))
    blastoise = not p.muk() and any(m.card.label in ('Blastoise', 'BlastoiseAltLv52') and (n or not p.me.status & 0xf) for n, m in enumerate(p.me.mons))
    free = blastoise and card.label == 'WaterEnergy' and colour(p.me, x[k]) == 3
    if played and not free:
        p.bad('a second Energy card')
    p.expect('Energy card played', bool(played2), bool(played or not free))
    p.same_side(False)


def retreat_cost(p):
    active = p.me.mons[0].card
    aid = 0 if p.muk() else sum(m.card.label == 'Dodrio' for m in p.me.mons[1:])
    goo = 2 if facing(p, 'DarkMuk') else 0
    return max(0, active.retreat - aid + goo)


def facing(p, label):
    """Whether the other's Active Pokemon is that one, with its Power."""
    return p.foe.mons[0].card.label == label and not p.foe.status & 0xf and not p.muk()


def worth(p, some):
    return sum(2 if p.me.card(i).label == 'DoubleColorlessEnergy' else 1 for i in some)


def can_retreat(p):
    active = p.me.mons[0]
    return not (active.card.trainer or p.me.count < 2 or p.me.status & 0xf in (2, 3) or facing(p, 'SnorlaxLv35') or p.me.ArenaCardSubstatus2 == 9
                or worth(p, active.energy) < retreat_cost(p))


def retreated(p):
    cost = retreat_cost(p)
    lost = {i for i, way in p.move().items() if way == ('play', 'discard')}
    p.expect('other cards', len(p.move()), len(lost))
    if not lost <= p.me.mons[0].energy:
        p.bad('it paid with %s' % p.me.names(lost))
    if worth(p, lost) < cost or lost and worth(p, lost) - max(worth(p, {i}) for i in lost) >= cost:
        p.bad('it paid %s for %d' % (p.me.names(lost), cost))
    old, new = p.me.mons[0], p.mons(p.me2)
    if p.me.status & 0xf == 1 and not p.heads:  # confused: paid for nothing
        p.expect('places', [m.basic for m in p.me2.mons], [m.basic for m in p.me.mons])
        p.expect('condition', p.me2.status, p.me.status)
        p.same_mons(but=[old.basic])
        p.expect('HP', new[old.basic].hp, old.hp)
        p.same_side(False)
        return
    if old.card.label == 'DarkIvysaur' and old.basic in new:
        new[old.basic].flags = old.flags  # Vine Pull is once a turn, and is marked
    for i in lost:  # so that swapped finds the same cards
        old.cards.discard(i)
        old.energy.discard(i)
    holes = 0 if p.muk() or p.heads else sum(m.card.label == 'DarkDugtrio' and (n or not p.foe.status & 0xf) for n, m in enumerate(p.foe.mons))
    if holes:  # Sinkhole
        if old.basic in new:
            p.expect('HP after Sinkhole', new[old.basic].hp, old.hp - 20 * holes)
            old.hp, old.damage = old.hp - 20 * holes, old.damage + 20 * holes
            swapped(p)
        else:
            p.expect('Knocked Out by Sinkhole', old.hp <= 20 * holes, True)
    else:
        swapped(p)
        p.expect('HP', new[old.basic].hp, old.hp)
    if old.card.label == 'DarkIvysaur' and not p.muk() and p.foe.count > 1:  # Vine Pull
        p.expect('Vine Pull', p.foe2.mons[0].basic != p.foe.mons[0].basic, True)
        p.same_mons(False, order=False, status=False)
    else:
        p.same_side(False)


# ---------------------------------------------------------------------------------

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--only', nargs='*')
    ap.add_argument('--runs', type=int, default=60)
    ap.add_argument('--first', type=int, default=0)
    ap.add_argument('--verbose', action='store_true')
    args = ap.parse_args()
    table = Scenes(*read_cards())
    dealer = Dealer(table)
    missing = {c.label for c in table.all.values() if c.power} - set(POWERS) - set(PASSIVE)
    bad = total = 0
    if missing:
        print('no rule for', missing)
        bad += 1
    muk, m = table.by_label['Muk'], table.m
    fields = {n: table.g.sym[n][1] for n in ('wAlreadyPlayedEnergy',)}
    for name in args.only or [*POWERS, *PASSIVE, 'hand', 'energy', 'retreat']:
        count = {'done': 0, 'backed out': 0, 'not possible': 0}
        for seed in range(args.first, args.first + args.runs):
            rnd = random.Random('%s %d' % (name, seed))
            me, foe = dealer.half(rnd), dealer.half(rnd)
            # a Pokemon that has just come has not used anything
            slot, card = 0, table.by_label.get(name)
            if rnd.random() < .1:
                victim = rnd.choice((me, foe))
                n = rnd.randrange(len(victim.mons))
                victim.mons[n] = dealer.mon(rnd, not n, muk)
            if card:
                slot = rnd.randrange(len(me.mons))
                me.mons[slot] = mon = dealer.mon(rnd, not slot, card)
                mon.flags |= USED_POWER if rnd.random() < .2 else 0
                if slot == 0 and rnd.random() < .5:
                    mon.status = 0
                if name == 'CharmanderLv9':
                    rnd.choice(me.mons).energy.append(table.by_label['FireEnergy'])
                elif name == 'KabutoLv22' and rnd.random() < .7:
                    mon.hurt = 0
                elif name in ('OmanyteLv22', 'DarkStarmie') and rnd.random() < .8:
                    (me.discard if name == 'OmanyteLv22' else me.deck).append(table.by_label['MysteriousFossil' if name == 'OmanyteLv22' else 'Staryu'])
                elif name == 'MagnemiteGB2Lv15' and rnd.random() < .8:
                    me.deck += [table.by_label[n] for n in rnd.sample(('MagnemiteLv13', 'MagnemiteLv15', 'MagnemiteLv12', 'MagnemiteGB2Lv15', 'MagnetonLv28'), 2)]
                if name in ('VenusaurLv67', 'VenusaurAltLv67'):
                    rnd.choice(me.mons).energy.append(table.by_label['GrassEnergy'])
            played = 0
            keys = ['a', 'a', 'a']
            if name == 'hand':
                triggers = [table.by_label[n] for n in (
                    'MoltresLv37', 'ArticunoLv37', 'ZapdosLv68', 'DragoniteLv41', 'Muk', 'MoltresLv40', 'DarkGolbat', 'DarkSlowbro', 'GengarLv40', 'DarkDragonite')]
                card = rnd.choice(triggers if rnd.random() < .4 else dealer.pokemon)
                if card.stage and rnd.random() < .8:
                    n = rnd.randrange(len(me.mons))
                    under = table.line(card)[0]
                    me.mons[n] = mon = dealer.mon(rnd, not n, under)
                    if under.trainer:
                        mon.status = 0
                me.hand.append(card)
            elif name == 'energy':
                card = rnd.choice(dealer.energy[:6] + [table.by_label['WaterEnergy']] * 5 + dealer.energy[6:] * 2)
                if rnd.random() < .6:
                    n = rnd.randrange(len(me.mons))
                    me.mons[n] = dealer.mon(rnd, not n, table.by_label['Blastoise'])
                me.hand.append(card)
                played = int(rnd.random() < .5)
            elif name == 'retreat':
                if rnd.random() < .4 and len(me.mons) > 1:
                    n = rnd.randrange(1, len(me.mons))
                    me.mons[n] = dealer.mon(rnd, False, table.by_label['Dodrio'])
                if rnd.random() < .5:  # what has a say in it
                    foe.mons[0] = dealer.mon(rnd, True, table.by_label[rnd.choice(('DarkMuk', 'SnorlaxLv35', 'DarkDugtrio'))])
                    if rnd.random() < .7:
                        foe.mons[0].status = 0
                if rnd.random() < .15:
                    me.mons[0] = dealer.mon(rnd, True, table.by_label['DarkIvysaur'])
                me.mons[0].energy += [rnd.choice(dealer.energy) for _ in range(rnd.randrange(3))]
                me.sub2 = 9 if rnd.random() < .1 else 0
                keys = ['right', 'right', 'a']
            else:
                keys = ['right', 'down', 'a'] + ['down'] * slot + ['a']
            only_a = seed % 3 == 0
            heads = rnd.random() < .6

            def choose(n, where):
                callers = table.g.callers()
                if where == 'DisplayCardPage' and {'DisplayCardPage', 'OpenCardPage'} & set(callers[:4]):
                    return 'b'
                if name in POWERS or name in PASSIVE:
                    if 'UsePokemonPower' not in table.events:
                        if where == 'HandleYesOrNoMenu' or 'HandleYesOrNoMenu' in callers[:4]:
                            return 'a' if table.pressed[-1] == 'left' or rnd.random() < .1 and not only_a else 'left'
                        return 'b' if n > 6 else 'a'
                if name in ('DarkDragonair', 'MagnemiteGB2Lv15', 'hand') and n > (30 if name != 'MagnemiteGB2Lv15' else 6) and 'DisplayCardList' in callers:
                    if 'CardListItemSelectionMenu' in callers[:3] or where == 'CardListItemSelectionMenu':
                        return 'a'
                    there = table.g.read('wDuelTempList', 61)
                    side = Side(table, 'wPlayer')
                    allowed = [i for i, c in enumerate(there[:there.index(0xff)]) if side.card(c).pokemon and (name != 'DarkDragonair') != bool(side.card(c).stage)
                               and (name != 'MagnemiteGB2Lv15' or side.card(c).name == 'Magnemite')]
                    now = table.g.read('hCurMenuItem')
                    return 'b' if not allowed or n % 9 == 8 else 'a' if now == allowed[0] else 'down' if now < allowed[0] else 'up'
                if only_a and n < 100:
                    return 'a' if n < 4 else rnd.choice(('a', 'a', 'down', 'up'))
                return rnd.choice(('b', 'a', 'down') if n > 70 else ['a'] * 10 + ['down'] * 5 + ['up'] * 2 + ['b'] * 3 + ['left', 'right'])
            table.prepare = lambda: m.__setitem__(fields['wAlreadyPlayedEnergy'], played)
            before, after, problem = table.play(me, foe, keys, choose, ['heads' if heads else 'tails'], seed + 1)
            total += 1
            problems = [problem] if problem else []
            if any(s.wrong() for s in before):
                problems.append('THE TEST laid a wrong table: %s' % [s.wrong() for s in before])
            if not problems:
                p = Use(table, before, after, heads, slot)
                same = not any(a.changed(b) for a, b in zip(before, after))
                if name in PASSIVE:
                    can, rule = False, nothing
                elif name in POWERS:
                    possible, rule = POWERS[name]
                    can = bool(possible(p))
                elif name == 'retreat':
                    can, rule = can_retreat(p), retreated
                    if can and same and p.me.status & 0xf == 1 and not heads and not retreat_cost(p):
                        same = False
                elif name == 'energy':
                    i = before[0].hand_list[before[0].NumberOfCardsInHand - 1]
                    can, rule = not played, lambda p: play_energy(p, i, played, table.played_after)
                    p.index = i
                else:
                    i = before[0].hand_list[before[0].NumberOfCardsInHand - 1]
                    can = bool(can_go_on(p, card)) if card.stage else p.me.count < 6
                    rule = lambda p: play_pokemon(p, i)
                if not same:
                    if not can and name != 'energy':
                        p.bad('it was possible')
                    count['done'] += 1
                    rule(p)
                elif can and only_a and name not in ('Mankey', 'VenusaurLv67', 'VenusaurAltLv67', 'MankeyAltLv7', 'CharmanderLv9', 'Alakazam', 'Slowbro', 'Venomoth', 'retreat', 'energy'):
                    p.bad('it was not possible')
                else:
                    count['backed out' if can else 'not possible'] += 1
                for who, side in zip(('', "the other's "), after):
                    p.problems += [who + w for w in side.wrong()]
                problems = p.problems
            if problems:
                bad += 1
                print('%-16s run %d: %s' % (name, seed, '; '.join(problems)[:500]), flush=True)
                if args.verbose:
                    show = lambda h: '%s | hand %s' % ([(table.find(x.card).label, x.hurt, x.status, x.flags, [table.find(e).label[:-6] for e in x.energy])
                                                        for x in h.mons], [table.find(c).label for c in h.hand])
                    print('   ', show(me), '\n   ', show(foe), '\n    slot', slot, 'heads', heads, 'card', card and card.label, table.pressed, table.events)
        print('%-16s %s' % (name, ', '.join('%d %s' % (n, w) for w, n in count.items())), flush=True)
    print('%d plays, %d wrong' % (total, bad))
    sys.exit(bad > 0)


if __name__ == '__main__':
    main()
