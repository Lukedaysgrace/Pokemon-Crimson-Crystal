#!/usr/bin/env python3
"""What the player can win: booster packs, and the cards that are in none.

    reward_checks.py [--packs N]

- makes N of every booster pack the way the game does, and looks at what is in them
- beats every opponent (CardBoosters) twice and wins 80 Challenge Cups in the finished
  ROM, and looks at what that added to the collection
- all of the cards of both games have to turn up somewhere: with card_sources.py's
  gifts and trades that is everything
"""

import argparse
import re
import sys
from collections import Counter

import card_sources
from collection_checks import Player, constants
from crimson import ROOT

COLLECTION, IDS = 0xB800, [*range(1, 229), *range(0x100, 0x1DC)]


def make_packs(player, each):
    """BOOSTER_* number -> a list of packs. Runs GenerateBoosterPack over and over."""
    bank, start = player.tcg_sym['GenerateBoosterPack']
    code = bytes(player.pb.memory[bank, start:start + 64])
    ret = start + code.index(0xC9)
    todo = [n for n in range(8) for _ in range(each)] + [0]  # the last one is not looked at
    packs = {}
    r = player.pb.register_file
    drawn = player.tcg_sym['wBoosterCardsDrawn'][1]

    def one_more(_):
        cards = []
        for i in range(0, 22, 2):
            card = player.mem[drawn + i] | player.mem[drawn + i + 1] << 8
            if not card:
                break
            cards.append(card)
        packs.setdefault(player.mem[player.tcg_sym['wBoosterPackID'][1]], []).append(cards)
        if todo:
            for card in range(0x1DC):  # counts stop at 127
                player.mem[7, COLLECTION + card] = 0
            r.A = todo.pop(0)
            r.PC = start

    player.pb.hook_register(bank, ret, one_more, None)
    player.script('refreshscreen', 0, 'setval', 0, 'special', (player.special_number('CardBooster'),),
                  'closetext', wait=False)
    while todo:
        player.tick(60)
    return {n: found[1:each + 1] if n == 0 else found for n, found in packs.items()}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--packs', type=int, default=300)
    args = ap.parse_args()
    failures = 0

    def check(condition, label):
        nonlocal failures
        failures += not condition
        print(('ok    ' if condition else 'FAIL  ') + label, flush=True)

    everything, contents = card_sources.cards(), card_sources.packs()
    name = {number: card for card, (number, *_) in everything.items()}
    c = Player()
    c.new_game()
    c.warp('CHERRYGROVE_POKECENTER_1F', 6, 4)
    c.special('CardStarterDeck', 0)
    base = c.save_state()

    anywhere = set()
    packs = make_packs(c, args.packs)
    for number, (constant, (held, types, energy)) in enumerate(contents.items()):
        found = packs.get(number, [])
        cards = {card for pack in found for card in pack}
        anywhere |= cards
        can = card_sources.in_pack(everything, contents[constant])
        wrong = [name.get(card, card) for card in cards if name.get(card) not in can]
        sizes = Counter(len(pack) for pack in found)
        twice = [pack for pack in found if len({x for x in pack if x > 7}) != len([x for x in pack if x > 7])]
        check(len(found) == args.packs and set(sizes) == {10} and not wrong and not twice,
              f'{constant[12:]:26} {len(found)} packs of 10, {len(cards):2} of {len(can):2} different cards'
              + (f' WRONG {wrong[:5]} {twice[:2]}' if wrong or twice else ''))
    c.close()

    c = Player()
    c.new_game()
    c.load_state(base)
    numbers = constants()
    rewards = re.findall(r'^\tdb (.*?) ; (\w+_DECK)$', (ROOT / 'data/tcg/rewards.asm').read_text(), re.M)
    check(len(rewards) == max(n for name, n in numbers.items() if re.fullmatch(r'TCG_(?!NEW).*_DECK', name)) + 1, 'every opponent has a line in rewards.asm')

    def gain(before, after):
        return Counter({n: (after[n] & 0x7F) - (before[n] & 0x7F) for n in IDS if after[n] & 0x7F != before[n] & 0x7F})

    for line, deck in rewards:
        *given, card = line.split(', ')
        given = [pack for pack in given if pack != '-1']
        start, got = c.cards, []
        for _ in range(2):
            before = c.cards
            c.special('CardBoosters', numbers['TCG_' + deck])
            got.append(gain(before, c.cards))
        promo = everything[card[13:]][0] if card != '-1' else None
        check(sum(got[0].values()) == 10 * len(given) + bool(promo) and sum(got[1].values()) == 10 * len(given)
              and (not promo or start[promo] == 0x80 and got[0][promo] == 1 and not got[1][promo]),
              f'{deck[:-5]:22} {len(given)} packs' + (f', the first time with {name[promo]}' if promo else ''))

    # the cups
    c.load_state(base)
    cups = c.tcg_sym['sCrimsonProgress'][1] + 16
    prizes = []
    bank, address = c.sym['ReceiveCupPrize']
    for n in range(80):
        before = c.cards
        c.script('refreshscreen', 0, 'callasm', bank, (address,),
                 'closetext', wait=False)
        for i in range(400):
            c.tick(20)
            if c.free_to_walk:
                break
            c.press('abb'[i % 3], 3, 0)
        got = gain(before, c.cards)
        assert sum(got.values()) == 1, got
        prizes += got
        c.mem[7, cups] = n + 1
    all_prizes = card_sources.cup_prizes(everything)
    check([name[p] for p in prizes[:4]] == ['MEWTWO_LV60', 'MEW_LV8', 'VENUSAUR_LV64', 'MEW_LV15'],
          'the first four cups are worth ' + ', '.join(name[p] for p in prizes[:4]))
    check(len(set(prizes[:len(all_prizes)])) == len(all_prizes) and {name[p] for p in prizes} == all_prizes,
          f'the first {len(all_prizes)} cups are worth a different card each: '
          + ', '.join(name[p] for p in prizes[4:len(all_prizes)]))
    anywhere |= set(prizes)
    gifts = {everything[card][0] for card in card_sources.gifts()}
    missing = [name[n] for n in IDS if n not in anywhere | gifts]
    check(not missing, f'all {len(IDS)} cards turned up' + (f' but for {missing}' if missing else ''))
    print(f'{failures} failures')
    sys.exit(failures > 0)


if __name__ == '__main__':
    main()
