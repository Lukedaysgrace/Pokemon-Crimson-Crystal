"""Decks for the tests, made of the second game's cards: legal ones, that can be played."""

import random

TYPES = 'FIRE GRASS LIGHTNING WATER FIGHTING PSYCHIC COLORLESS'.split()
FIRST_NEW = 0x100


class Decks:
    def __init__(self, all_cards, costs):
        """all_cards: scene.read_all's. costs: card_effects.read_cards', for the attacks."""
        self.all, self.costs = all_cards, costs
        self.new = [n for n in all_cards if n >= FIRST_NEW]
        self.by_name = {}
        for c in all_cards.values():
            if c.stage is not None:
                self.by_name.setdefault(c.name, []).append(c)

    def line(self, card, rnd):
        """The card and one of each that it evolves from."""
        out = [card]
        while out[-1].stage:
            out.append(rnd.choice(self.by_name[out[-1].before]))
        return out

    def build(self, must, seed):
        """60 cards with everything in `must`, and more new ones that go with it."""
        rnd = random.Random(seed)
        count = {}
        total = lambda: sum(count.values())
        name = lambda n: self.all[n].name

        def add(card, most):
            same = sum(k for n, k in count.items() if name(n) == card.name)
            k = min(most, 4 - same, 60 - total())
            if k > 0:
                count[card.number] = count.get(card.number, 0) + k
        lines = [self.all[n] for n in must if self.all[n].pokemon]
        types = {c.type for c in lines if c.type != 6} or {rnd.randrange(6)}
        others = [self.all[n] for n in self.new if self.all[n].pokemon and self.all[n].type in types | {6}]
        while len(lines) < 7:
            lines.append(rnd.choice(others))
        for c in lines:
            if total() > 30 and c.number not in must:
                break
            chain = self.line(c, rnd)
            for k, x in enumerate(chain):
                add(x, 2 + (k == len(chain) - 1 and len(chain) > 1))
        trainers = [n for n in must if self.all[n].trainer] + rnd.sample([n for n in self.all if self.all[n].trainer], 7)
        for n in trainers:
            if total() < 40 or n in must:
                add(self.all[n], rnd.choice((1, 2, 2)))
        for n in [n for n in must if self.all[n].energy] + rnd.sample([0x100, 0x101, 0x102, 0x103], 2):
            add(self.all[n], 2)
        need = {}
        for n in count:
            for a in self.costs[n]['attacks'] if n in self.costs else ():
                for t in range(6):
                    need[t] = need.get(t, 0) + a['cost'][t] * count[n]
        basic = [t for t in need if need[t]] or [rnd.randrange(6)]
        numbers = {0: 2, 1: 1, 2: 4, 3: 3, 4: 5, 5: 6}
        while total() < 60:
            t = rnd.choices(basic, [need.get(t) or 1 for t in basic])[0]
            count[numbers[t]] = count.get(numbers[t], 0) + 1
        out = [n for n, k in count.items() for _ in range(k)]
        assert len(out) == 60 and any(self.all[n].stage == 0 for n in out)
        rnd.shuffle(out)
        return out

    def covering(self, per_deck=8, seed=0):
        """Lists of cards that together have every new one, few types to a deck."""
        rnd = random.Random(seed)
        pokemon = sorted((n for n in self.new if self.all[n].pokemon), key=lambda n: (self.all[n].type, rnd.random()))
        rest = [n for n in self.new if not self.all[n].pokemon]
        rnd.shuffle(rest)
        groups = [pokemon[i:i + per_deck] for i in range(0, len(pokemon), per_deck)]
        for i, n in enumerate(rest):
            groups[i % len(groups)] = groups[i % len(groups)] + [n]
        return groups


def deal(game, player, opponent):
    """Give the two sides these decks in a Port that is about to start a duel."""
    def hook(_):
        for side, cards in (('wPlayerDeck', player), ('wOpponentDeck', opponent)):
            a = game.sym[side][1]
            for i, n in enumerate(cards):
                game.pb.memory[a + i * 2], game.pb.memory[a + i * 2 + 1] = n & 255, n >> 8
    bank, address = game.sym['HandleDuelSetup']
    return hook
