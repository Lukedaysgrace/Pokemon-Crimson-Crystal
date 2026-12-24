"""A duel set up by hand, for the tests that play single cards.

A Scene is both sides of the table, made of card names. Table.play lays it, presses
buttons and returns what the table was like before and after (Side objects), so that a
test can say what the text on the card allows. Nothing here knows the original game.
"""

import io
import re
from types import SimpleNamespace

from card_effects import ARENA, ENERGY, SRC, TYPES, Table, card_blocks, id_bytes, read_ids, read_texts

DECK, HAND, DISCARD, PRIZE = 0, 1, 2, 8
STATUS = {'': 0, 'confused': 1, 'asleep': 2, 'paralyzed': 3, 'poisoned': 0x80, 'very poisoned': 0xc0}
CAN_EVOLVE, USED_POWER = 0x80, 0x20


def read_all(ids):
    """Every card by number: kind, name, stage, hp and what it evolves from."""
    texts, out = read_texts(), {}
    blocks = card_blocks()
    value = lambda l: l.split(';')[0].strip().split(None, 1)[1]
    for label, body in zip(blocks[1::2], blocks[2::2]):
        lines = [l.strip() for l in body.splitlines() if l.strip()]
        kind = value(lines[0])
        number = next(ids[value(l)] for l in lines if l.startswith('dw') and value(l) in ids)
        find = lambda what: next((value(l) for l in lines if l.endswith('; ' + what)), None)
        c = SimpleNamespace(number=number, label=label, name=texts[find('name')], pokemon=kind.startswith('TYPE_PKMN'),
                            energy=kind.startswith('TYPE_ENERGY'), trainer=kind == 'TYPE_TRAINER',
                            basic_energy=kind.startswith('TYPE_ENERGY') and 'DOUBLE' not in kind and 'SPECIAL' not in kind,
                            type=TYPES.get(kind.split('_')[-1], 6), stage=None, hp=0, before=None, power=None)
        if c.pokemon:
            c.hp = int(find('hp'))
            c.stage = ['BASIC', 'STAGE1', 'STAGE2'].index(find('stage'))
            c.before = texts[find('pre-evo name')] if c.stage else None
            c.retreat = int(find('retreat cost'))
            category = next(value(l) for l in lines if l.endswith('; category') and l.startswith('db'))
            if category == 'POKEMON_POWER':
                c.power = texts[value([l for l in lines if l.endswith('; name')][1])]
        elif label in ('ClefairyDoll', 'MysteriousFossil'):  # these count as Pokemon in play
            c.stage, c.hp, c.retreat = 0, 10, 0
        out[number] = c
    return out


class Mon:
    """One Pokemon in play: what is on the table for it."""

    def __init__(self, card, energy=(), hurt=0, status='', plus=0, defender=0, flags=CAN_EVOLVE, type=0, breeder=False):
        self.card, self.energy, self.hurt, self.status = card, list(energy), hurt, status
        self.plus, self.defender, self.flags, self.type, self.breeder = plus, defender, flags, type, breeder


class Half:
    def __init__(self, arena, bench=(), hand=(), discard=(), deck=(), prizes=('RATTATA',) * 4, rest='deck', filler=()):
        self.mons, self.hand, self.discard, self.deck = [arena, *bench], list(hand), list(discard), list(deck)
        self.prizes, self.rest, self.filler = list(prizes), rest, list(filler)
        self.sub1 = self.sub2 = self.sub3 = 0


class Side:
    """One side of the table as it is in the game's memory."""

    SINGLE = ('NumberOfCardsNotInDeck', 'ArenaCardSubstatus1', 'ArenaCardSubstatus2', 'ArenaCardChangedWeakness',
              'ArenaCardChangedResistance', 'ArenaCardSubstatus3', 'Prizes', 'NumberOfCardsInDiscardPile',
              'NumberOfCardsInHand', 'NumberOfPokemonInPlayArea', 'ArenaCardStatus')
    SIX = ('ArenaCardFlags', 'ArenaCardHP', 'ArenaCardStage', 'ArenaCardChangedType', 'ArenaCardAttachedDefender',
           'ArenaCardAttachedPlusPower')

    def __init__(self, table, prefix):
        m, at = table.m, lambda n: table.at(prefix + n)
        self.table, self.prefix = table, prefix
        self.raw = bytes(m[at('CardLocations'):at('CardLocations') + 0x100])
        self.place = list(self.raw[:60])
        self.ids = read_ids(m, at('Deck'))
        self.hand_list = list(m[at('Hand'):at('Hand') + 60])
        self.order = list(m[at('DeckCards'):at('DeckCards') + 60])
        self.prize_cards = list(m[at('PrizeCards'):at('PrizeCards') + 6])
        self.slots = list(m[at('ArenaCard'):at('ArenaCard') + 7])
        for n in self.SINGLE:
            setattr(self, n, m[at(n)])
        for n in self.SIX:
            setattr(self, n, list(m[at(n):at(n) + 6]))
        self.status = self.ArenaCardStatus
        self.count = self.NumberOfPokemonInPlayArea
        self.mons = [self.mon(n) for n in range(min(self.count, 6))]

    def card(self, i):
        return self.table.all[self.ids[i]]

    def zone(self, place):
        return {i for i in range(60) if self.place[i] == place}

    hand = property(lambda s: s.zone(HAND))
    discard = property(lambda s: s.zone(DISCARD))
    deck = property(lambda s: s.zone(DECK))
    prize = property(lambda s: s.zone(PRIZE))
    pile = property(lambda s: s.order[s.NumberOfCardsNotInDeck:])

    def mon(self, n):
        cards = self.zone(ARENA + n)
        top = self.slots[n]
        hp = self.ArenaCardHP[n]
        return SimpleNamespace(cards=cards, top=top, hp=hp, card=self.card(top) if top < 60 else None,
                               damage=(self.card(top).hp if top < 60 else 0) - hp, stage=self.ArenaCardStage[n],
                               type=self.ArenaCardChangedType[n], flags=self.ArenaCardFlags[n],
                               plus=self.ArenaCardAttachedPlusPower[n], defender=self.ArenaCardAttachedDefender[n],
                               energy={i for i in cards if self.card(i).energy},
                               basic=next((i for i in cards if self.card(i).stage == 0), None))

    def changed(self, other):
        """Where the memory differs in a way that means something: {address: (mine, other's)}."""
        at = 60 + 6 + 60  # DeckCards. What is in neither the discard pile nor the deck is left over
        first, last = at + self.NumberOfCardsInDiscardPile, at + self.NumberOfCardsNotInDeck
        hand = 60 + 6 + self.NumberOfCardsInHand
        return {'%02x' % i: (a, b) for i, (a, b) in enumerate(zip(self.raw, other.raw))
                if a != b and not first <= i < last and not hand <= i < 60 + 6 + 60}

    def names(self, some):
        return sorted(self.card(i).label for i in some)

    def wrong(self):
        """What can't be, whatever has happened."""
        out, hand = [], self.hand_list[:self.NumberOfCardsInHand]
        if self.NumberOfCardsInHand > 60 or sorted(hand) != sorted(self.hand):
            out.append('the hand is %s, but %s are marked as in it' % (hand, sorted(self.hand)))
        # what is between the discard pile and the deck in the list means nothing
        if sorted(self.pile) != sorted(self.deck):
            out.append('the deck is %s, but %s are marked as in it' % (sorted(self.pile), sorted(self.deck)))
        if sorted(self.order[:self.NumberOfCardsInDiscardPile]) != sorted(self.discard):
            out.append('the discard pile is %s, but %s are marked as in it' % (
                sorted(self.order[:self.NumberOfCardsInDiscardPile]), sorted(self.discard)))
        left = {self.prize_cards[i] for i in range(6) if self.Prizes >> i & 1}
        if left != self.prize:
            out.append('the prizes are %s, but %s are marked as such' % (left, self.prize))
        if any(p not in (DECK, HAND, DISCARD, PRIZE) and not ARENA <= p < ARENA + self.count for p in self.place):
            out.append('a card is nowhere: %s' % self.place)
        if any(s >= 60 for s in self.slots[:self.count]) or any(s != 0xff for s in self.slots[max(1, self.count):6]):
            out.append('the places are %s for %d Pokemon' % (self.slots, self.count))
            return out
        for n, mon in enumerate(self.mons):
            who = 'place %d (%s)' % (n, mon.card.label)
            if self.place[mon.top] != ARENA + n:
                out.append(who + ' has its card elsewhere')
            if mon.card.stage is None:
                out.append(who + ' is no Pokemon')
                continue
            if mon.hp > mon.card.hp or mon.hp % 10 or mon.hp == 0:
                out.append('%s has %d of %d HP' % (who, mon.hp, mon.card.hp))
            count = lambda name: sum(self.card(i).label == name for i in mon.cards)
            if (mon.plus, mon.defender) != (count('PlusPower'), count('Defender')):
                out.append('%s: %d PlusPower and %d Defender, but the cards there are %s' % (
                    who, mon.plus, mon.defender, self.names(mon.cards)))
            line = [i for i in mon.cards if self.card(i).stage is not None]
            if sum(self.card(i).stage == 0 for i in line) != 1:
                out.append('%s is made of %s' % (who, self.names(line)))
            if self.card(mon.top).stage != max(self.card(i).stage for i in line):
                out.append(who + ' is not the highest of its cards')
            if mon.type and (mon.card.label != 'Venomoth' or not mon.type & 0x80):
                out.append('%s has its type changed to $%02x' % (who, mon.type))
            if mon.stage & 3 not in ((mon.card.stage,) if mon.card.stage < 2 else (2, 3)):
                out.append('%s is stage %d' % (who, mon.stage))
            if any(self.card(i).trainer and self.card(i).label not in ('PlusPower', 'Defender', 'ClefairyDoll', 'MysteriousFossil')
                   for i in mon.cards):
                out.append('%s has %s' % (who, self.names(mon.cards)))
        if self.status and self.mons and (self.mons[0].card.trainer or self.status & 0x3f > 3):
            out.append('%s has condition $%02x' % (self.mons[0].card.label, self.status))
        for n in range(self.count, 6):
            if self.ArenaCardAttachedPlusPower[n] or self.ArenaCardAttachedDefender[n] or self.ArenaCardChangedType[n]:
                out.append('something is left at the empty place %d' % n)
        return out


class Scenes(Table):
    """Table with whole scenes. `entered` and `left` are filled in by hooks."""

    def __init__(self, cards, ids):
        super().__init__(cards, ids)
        self.all = read_all(ids)
        self.by_label = {c.label: c for c in self.all.values()}
        self.by_const = {n: self.all[i] for n, i in ids.items() if i in self.all}
        self.back = None
        self.events = []
        self.g.settle = 9  # enough to be pressing something, which is all that is needed here
        for name in ('DuelMainInterface', 'DuelMenu_Retreat.unable_to_retreat', 'DuelMenu_Retreat.unable_due_to_confusion'):
            self.hook(name, self.main)
        for name in ('PlayTrainerCard', 'PlayTrainerCard.cant_use', 'UsePokemonPower', 'PlayPokemonCard', 'PlayEnergyCard',
                     'ReloadCardListScreen', 'OpenPlayerHandScreen'):
            self.hook(name, lambda _, n=name: self.events.append(n))

    def prepare(self):
        """For anything else to be put into memory before the start."""

    def hook(self, name, function):
        bank, address = self.g.sym[name]
        for b in self.g.hook_banks(bank, address):
            self.g.pb.hook_register(b, address, function, None)

    def main(self, _):
        if self.back is None and self.armed:
            self.back = self.sides()
            self.played_after = self.g.read('wAlreadyPlayedEnergy')

    def end(self, _):
        if self.after is None:
            self.after = self.sides()

    def sides(self):
        return Side(self, 'wPlayer'), Side(self, 'wOpponent')

    def find(self, card):
        if isinstance(card, str):
            return self.by_const[card] if card in self.by_const else self.by_label[card]
        return self.all[card] if isinstance(card, int) else card

    def line(self, card):
        out = []
        while card.stage:
            card = next(c for c in self.all.values() if c.name == card.before and c.stage is not None)
            out.append(card)
        return out

    def lay_half(self, prefix, half):
        m, at = self.m, lambda n: self.at(prefix + n)
        deck, place = [], []

        def add(card, where):
            deck.append(self.find(card).number)
            place.append(where)
            return len(deck) - 1
        mons = half.mons
        tops = [add(mon.card, ARENA + n) for n, mon in enumerate(mons)]
        held = [add(c, HAND) for c in half.hand]
        for n, mon in enumerate(mons):
            under = self.line(self.find(mon.card))
            for c in under[1:] if mon.breeder and len(under) == 2 else under:
                add(c, ARENA + n)
            for c in mon.energy:
                add(c, ARENA + n)
            for c in ['PlusPower'] * mon.plus + ['Defender'] * mon.defender:
                add(c, ARENA + n)
        prizes = [add(c, PRIZE) for c in half.prizes]
        gone = [add(c, DISCARD) for c in half.discard]
        pile = [add(c, DECK) for c in half.deck]
        filler = half.filler or ['RATTATA', 'BILL', 'WATER_ENERGY']
        n = 0
        while len(deck) < 60:
            i = add(filler[n % len(filler)], DECK if half.rest == 'deck' else DISCARD)
            (pile if half.rest == 'deck' else gone).append(i)
            n += 1
        assert len(deck) == 60, len(deck)
        order = gone + [i for i in range(60) if i not in gone and i not in pile] + pile

        def put(name, values):
            for i, v in enumerate(values):
                m[at(name) + i] = v
        six = lambda values: list(values) + [0] * (6 - len(mons))
        put('Deck', id_bytes(deck))
        put('CardLocations', place)
        put('PrizeCards', prizes + [0] * (6 - len(prizes)))
        put('Hand', held + [0] * (60 - len(held)))
        put('NumberOfCardsInHand', [len(held)])
        put('DeckCards', order)
        put('NumberOfCardsNotInDeck', [60 - len(pile)])
        put('NumberOfCardsInDiscardPile', [len(gone)])
        put('ArenaCard', tops + [0xff] * (7 - len(tops)))
        put('ArenaCardFlags', six(mon.flags for mon in mons))
        put('ArenaCardHP', six(self.find(mon.card).hp - mon.hurt for mon in mons))
        put('ArenaCardStage', six(3 if mon.breeder else self.find(mon.card).stage for mon in mons))
        put('ArenaCardChangedType', six(mon.type for mon in mons))
        put('ArenaCardAttachedDefender', six(mon.defender for mon in mons))
        put('ArenaCardAttachedPlusPower', six(mon.plus for mon in mons))
        put('ArenaCardFoodCounters', [0] * 6)
        put('ArenaCardSubstatus1', [half.sub1, half.sub2, 0, 0, half.sub3])
        status = mons[0].status
        put('ArenaCardStatus', [status if isinstance(status, int) else STATUS[status]])
        put('ArenaCardDisabledAttackIndex', [0] * 7)
        put('Prizes', [(1 << len(prizes)) - 1])
        put('NumberOfPokemonInPlayArea', [len(mons)])

    def lay(self, me, foe, seed=1, animations=False):
        g = self.g
        g.pb.load_state(io.BytesIO(self.start))
        g.done = False
        for name, n in (('wRNG1', 1), ('wRNG2', 7), ('wRNGCounter', 31)):
            self.m[self.at(name)] = seed * n + seed // 256 & 255
        self.m[self.at('wTextSpeed')] = 0
        self.m[self.at('wAnimationsDisabled')] = 0 if animations else 1
        self.lay_half('wPlayer', me)
        self.lay_half('wOpponent', foe)
        self.prepare()
        self.back = self.after = self.played_after = None
        self.armed = False
        self.tossed = 0
        self.events = []

    def play(self, me, foe, keys, choose, coins=('heads',), seed=1, limit=140, animations=False):
        """keys, then choose(n, where) until the duel menu is there again or the turn is over.
        Returns before, after, problem."""
        self.lay(me, foe, seed, animations)
        self.coins = list(coins)
        before = self.sides()
        g, where = self.g, None
        self.pressed = []
        for n in range(limit):
            where = g.wait()
            if where.startswith('stuck'):
                return before, None, where
            if self.after or where == 'finished' or g.read('wDuelFinished'):
                break
            if self.back and where in ('HandleDuelMenuInput', 'PrintDuelMenuAndHandleInput') and 'PrintDuelMenuAndHandleInput' in g.callers():
                break
            if self.back:  # what comes now is only the way back to the menu
                key = 'b'
            elif n < len(keys):
                key = keys[n]
            elif 'ReloadCardListScreen' in self.events or self.events.count('OpenPlayerHandScreen') > 1:
                key = 'b'
            else:
                key = choose(n - len(keys), where)
            if n >= 1:
                self.armed = True
            self.pressed.append(key)
            g.press(key)
        else:
            return before, None, 'it never came back (at %s, %s)' % (where, g.callers()[:4])
        return before, self.back or self.after or self.sides(), None

    def coin(self, _):
        super().coin(_)
