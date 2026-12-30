#!/usr/bin/env python3
"""The card counters in the Game Corners' prize corners: booster packs for coins.

    counter_checks.py [--pictures DIR]

Talks to both sellers without cards, without a COIN CASE and without enough coins, looks
through the packs both ways, and buys every one of them.
"""

import argparse
import re
import sys
from pathlib import Path

from collection_checks import Player, constants
from crimson import ROOT

COUNTERS = {  # map, where to stand
    'GOLDENROD': ('GOLDENROD_GAME_CORNER', 13, 1),
    'CELADON': ('CELADON_GAME_CORNER_PRIZE_ROOM', 5, 2),
}
COIN_CASE = 0x36


def sold():
    """CARD_COUNTER_* -> its TCG_BOOSTER_*_PACK, in order."""
    text = (ROOT / 'data/tcg/card_counters.asm').read_text()
    return {name.upper(): re.findall(r'db (TCG_BOOSTER_\w+)', body)
            for name, body in re.findall(r'^\.(\w+):\n((?:\t.*\n)+)', text, re.M)}


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--pictures')
    args = ap.parse_args()
    price = int(re.search(r'BOOSTER_PACK_COINS EQU (\d+)', (ROOT / 'constants/tcg_constants.asm').read_text())[1])
    number, failures, opened = constants(), 0, []
    c = Player()
    c.new_game()
    c.hook('EnterTCG', lambda: opened.append(c.mem[c.tcg_sym['wTCGRewards'][1]]), tcg=True)

    def check(good, text):
        nonlocal failures
        failures += not good
        print(('ok    ' if good else 'WRONG ') + text)

    def picture(name):
        if args.pictures:
            Path(args.pictures).mkdir(parents=True, exist_ok=True)
            c.picture().save(f'{args.pictures}/{name}.png')

    def coins(value=None):
        if value is not None:
            c.write('wCoins', value >> 8)
            c.write('wCoins', value & 0xFF, 1)
        return c.read('wCoins') << 8 | c.read('wCoins', 1)

    def text():
        return ' '.join(c.row_text(row) for row in range(1, 5))

    def in_counter():
        """Is the picker on the screen: its text box is a low window."""
        return c.mem[c.sym['hWY'][1]] == 104 and not c.in_card_game

    def on_map():
        """Free to walk, and not only between two commands of a script."""
        for _ in range(12):
            if not c.free_to_walk:
                return False
            c.tick()
        return True

    def reach_counter():
        c.press('a', 4, 0)
        for _ in range(120):
            if not c.free_to_walk:
                break
            c.tick()
        else:
            raise RuntimeError('nobody answered')
        for _ in range(100):
            if in_counter():
                c.tick(30)
                return True
            if on_map():
                return False
            c.press('a', 4, 10)
        raise RuntimeError('the talk never ended')

    def leave():
        for _ in range(150):
            if on_map():
                return
            c.press('b', 4, 10)
        raise RuntimeError('never got back to the map')

    start = c.save_state()
    for counter, (room, x, y) in COUNTERS.items():
        packs = sold()[counter]
        c.load_state(start)
        c.warp(room, x, y)
        c.press('right', 4, 20)
        c.tick(30)
        picture(f'{counter} room')
        coins(9999)
        check(not reach_counter() and coins() == 9999, f'{counter}: nothing for somebody without cards')
        c.special('CardStarterDeck', 0)
        c.tick(30)
        c.press('right', 4, 20)
        check(not reach_counter() and coins() == 9999, f'{counter}: nothing without a COIN CASE')
        c.script('giveitem', (COIN_CASE,), 1)
        c.press('right', 4, 20)
        ready = c.save_state()
        opened.clear()  # the starter deck
        before = c.picture()
        check(reach_counter(), f'{counter}: open')
        picture(f'{counter} 0')

        # through all of them, both ways and around
        seen = []
        for key, step in (('right', 1), ('left', -1)):
            at = 0
            for i in range(len(packs)):
                at = (at + step) % len(packs)
                c.press(key, 4, 30)
                seen.append((c.read('wCardCounterPack'), at))
                if step == 1:
                    picture(f'{counter} {at}')
        check(all(a == b for a, b in seen), f'{counter}: left and right through {len(packs)} packs')
        c.press('b', 4, 60)
        leave()
        after = c.picture()
        check(before.tobytes() == after.tobytes() and coins() == 9999, f'{counter}: looking costs nothing, and the room is as it was')

        # not enough, and changing your mind
        c.load_state(ready)
        coins(price - 1)
        reach_counter()
        c.press('a', 4, 30)
        picture(f'{counter} not enough')
        c.press('a', 4, 30)
        still = in_counter()
        leave()
        check(still and coins() == price - 1 and len(opened) == 0, f'{counter}: {price - 1} coins are not enough')
        c.load_state(ready)
        reach_counter()
        c.press('a', 4, 30)
        picture(f'{counter} question')
        c.press('right', 4, 20)
        c.press('a', 4, 30)
        still = in_counter()
        c.press('a', 4, 30)
        c.press('b', 4, 30)
        still = still and in_counter()
        leave()
        check(still and coins() == 9999 and len(opened) == 0, f'{counter}: NO and B buy nothing')

        # buy each, one after the other without leaving, down to the last coin
        c.load_state(ready)
        coins(price * len(packs))
        reach_counter()
        for i, pack in enumerate(packs):
            if i:
                c.press('right', 4, 30)
            had = c.cards
            opened.clear()
            c.press('a', 4, 30)
            c.press('a', 4, 0)
            for n in range(400):
                c.tick(20)
                if opened and in_counter():
                    break
                if c.in_card_game:
                    if n == 14:
                        picture(f'{counter} opening {i}')
                    c.press('a' if n % 3 == 0 else 'b', 3, 0)
            c.tick(40)
            gained = sum((b & 0x7F) - (a & 0x7F) for a, b in zip(had, c.cards) if (b & 0x7F) > (a & 0x7F) and b - a <= 10)
            check(opened == [number[pack]] and coins() == price * (len(packs) - i - 1) and had != c.cards,
                  f'{counter}: {pack[12:]} for {price}, {coins()} left, {gained} cards more')
        picture(f'{counter} broke')
        c.press('b', 4, 60)
        c.tick(60)
        picture(f'{counter} bought')
        leave()
        check(before.tobytes() == c.picture().tobytes(), f'{counter}: the room is as it was')
    c.close()
    print(f'{failures} failures')
    sys.exit(failures > 0)


if __name__ == '__main__':
    main()
