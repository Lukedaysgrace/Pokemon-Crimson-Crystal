#!/usr/bin/env python3
"""The deck builder and the album with every card in the collection.

usage: menu_checks.py

In pokecrystal.gbc. Every card's page is opened from the list, by moving from card to card,
and has to be the page of the card that the cursor is at. Then cards of both games are put
into a deck and taken out again, and the deck is looked at and saved.
"""

import sys

from collection_checks import ALBUM, BLOCK, DECK, DECKS, IDS, Player


class Menus(Player):
    def __init__(self):
        super().__init__()
        self.new_game()
        self.warp('CHERRYGROVE_POKECENTER_1F', 6, 4)
        self.special('CardStarterDeck', 0)
        for n in IDS:
            self.mem[7, BLOCK + n] = 4
        self.failures = 0

    def check(self, condition, label):
        self.failures += not condition
        print(('ok    ' if condition else 'FAIL  ') + label, flush=True)

    def open(self, mode):
        self.script('refreshscreen', 0, 'setval', mode, 'special', (self.special_number('CardGameScreen'),), 'closetext', wait=False)
        self.tick(200)

    def t(self, name, offset=0):
        bank, address = self.tcg_sym[name]
        return self.mem[address + offset]

    def word(self, name, offset=0):
        return self.t(name, offset) | self.t(name, offset + 1) << 8

    def list(self, name):
        out = []
        while card := self.word(name, 2 * len(out)):
            out.append(card)
        return out

    def key(self, *keys):
        for key in keys:
            self.press(key, 4, 26)

    def pages(self, name, cards):
        """From the first card's page down to the last one's, and back up."""
        seen = [self.word('wLoadedCard1ID')]
        for _ in cards[1:]:
            self.key('down')
            seen.append(self.word('wLoadedCard1ID'))
        self.check(seen == cards, f'{name}: the pages of {len(cards)} cards going down')
        back = []
        for _ in cards[1:]:
            self.key('up')
            back.append(self.word('wLoadedCard1ID'))
        self.check(back == cards[-2::-1], f'{name}: and going up')


def main():
    c = Menus()
    found = []
    c.open(DECKS)
    c.key('a', 'a')  # modify the first deck
    for n, name in enumerate(('Grass', 'Fire', 'Water', 'Lightning', 'Fighting', 'Psychic', 'Colorless', 'Trainer', 'Energy')):
        c.key('a')
        cards = c.list('wFilteredCardList')
        found += cards
        c.key('a')  # the first card's page
        c.pages(name, cards)
        c.key('b')
        shown = [c.word('wVisibleListCardIDs', 2 * k) for k in range(6)]
        c.check(shown == cards[:6], f'{name}: back in the list')
        c.key('b', 'right')
    c.check(sorted(found) == sorted(IDS), f'the deck builder has all of the {len(IDS)} cards, each once')

    failures = c.failures
    c = Menus()
    c.failures = failures
    c.open(DECKS)
    c.key('a', 'a', 'a')
    cards = c.list('wFilteredCardList')
    first = next(n for n, card in enumerate(cards) if card > 0xFF)
    c.key(*['down'] * first)
    c.key('right')
    c.check(len(c.list('wCurDeckCards')) == 61 and cards[first] in c.list('wCurDeckCards'), f'a card of the second game put in: ${cards[first]:x}')
    c.key('b', 'right', 'a')  # Fire
    fire = c.list('wFilteredCardList')
    old = next(n for n, card in enumerate(fire) if card in c.list('wCurDeckCards'))
    c.key(*['down'] * old)
    c.key('left')
    deck = c.list('wCurDeckCards')
    c.check(len(deck) == 60, 'and one of the others taken out')
    c.key('b', 'b', 'a')  # confirm: the list of the deck
    unique = c.list('wUniqueDeckCardList')
    c.check(unique == sorted(set(deck), key=unique.index) and cards[first] in unique, f'the deck\'s list has its {len(unique)} different cards')
    c.key('a')
    c.pages('the deck\'s list', unique)
    c.key('b', 'b')
    c.key('down', 'a')  # save
    c.tick(60)
    c.key('left', 'a')  # yes
    c.tick(60)
    block = c.cards[DECK + 24:DECK + 92]
    saved = [block[n] | (block[60 + n // 8] >> n % 8 & 1) << 8 for n in range(60)]
    c.check(sorted(saved) == sorted(deck), 'the deck is saved with it')

    # the album has the first game's sets on one page and the second game's on another
    found = []
    for page, sets in enumerate((5, 8)):
        for n in range(sets):
            failures = c.failures
            c = Menus()
            c.failures = failures
            c.open(ALBUM)
            c.key(*['right'] * page)
            c.tick(80)
            c.key(*['down'] * n, 'a')
            c.tick(30)
            cards = c.list('wFilteredCardList')
            found += cards
            c.key('a')
            c.tick(20)
            seen = [c.word('wLoadedCard1ID')]
            for _ in cards[1:]:
                c.key('down')
                seen.append(c.word('wLoadedCard1ID'))
            c.check(cards and seen == cards, f'album, page {page + 1}, set {n + 1}: {len(cards)} cards')
    c.check(set(found) == set(IDS), f'the album has all {len(IDS)} cards')
    print(f'{c.failures} failures')
    return c.failures


if __name__ == '__main__':
    sys.exit(main() > 0)
