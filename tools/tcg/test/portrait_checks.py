#!/usr/bin/env python3
"""Look at the duelists' portraits on the screen.

usage: portrait_checks.py [--first N] [--last N] [--pictures DIRECTORY]

For each duelist the screens with portraits are drawn in tcg_standalone.gbc (make
tcg-standalone), with each expression, and compared with tcg/src/gfx/duelists/*.png pixel
by pixel. Then the opponent's reactions are tried: what they do when drawing each kind of
card, on the last prize, and when the duel ends.
"""

import argparse
import re
import sys
from collections import Counter
from pathlib import Path

import numpy as np
from PIL import Image

from lockstep import ROOT, Port, symbols

SRC = ROOT / 'tcg/src'
NORMAL, HAPPY, SAD = range(3)
PLAYER_TURN, OPPONENT_TURN = 0xc2, 0xc3


def table():
    """The file of each *_PIC, in order."""
    text = (SRC / 'data/duel/portraits.asm').read_text()
    label = {l: f for l, f in re.findall(r'(\w+Portrait)::\n\tdb \d\n\tINCBIN "gfx/duelists/(\w+)\.', (SRC / 'gfx.asm').read_text())}
    return [(pic, label[l]) for l, pic in re.findall(r'\tportrait (\w+) +; (\w+)_PIC', text)]


def art(name, expression):
    im = np.array(Image.open(SRC / 'gfx/duelists' / (name + '.png')).convert('RGB'))
    n = im.shape[0] // 48
    e = expression if expression < n else 0
    return im[e * 48:e * 48 + 48] >> 3


class Screens:
    def __init__(self, deck, seed=(1, 2, 3)):
        args = argparse.Namespace(deck=deck, player=5, prizes=6, theme=0x15, rng=list(seed))
        self.g = Port(ROOT / 'tcg_standalone.gbc', symbols(ROOT / 'tcg/bin/tcg.sym'), args, None)
        self.m = self.g.pb.memory
        self.pending = None
        bank, address = self.at('WaitForVBlank')
        for b in self.g.hook_banks(bank, address):
            self.g.pb.hook_register(b, address, self.insert, None)

    def insert(self, _):
        """Have WaitForVBlank return to the code of call()."""
        if self.pending:
            r = self.g.pb.register_file
            r.SP -= 2
            self.m[r.SP], self.m[r.SP + 1] = self.pending & 255, self.pending >> 8
            self.pending = None

    def at(self, name):
        return self.g.sym[name]

    def write(self, name, value):
        self.m[self.at(name)[1]] = value

    def portrait(self, x, y):
        return self.g.picture()[y * 8:y * 8 + 48, x * 8:x * 8 + 48] >> 3

    def call(self, name, a=0, b=0, c=0, turn=None):
        """Call a function of the game, when it is done waiting for the next frame."""
        m = self.m
        bank, target = self.at(name)
        done, code = 0xcfe0, 0xcfe1   # not used by anything
        stub = [0xf5, 0xc5, 0xd5, 0xe5]
        if target >= self.g.end_of_common():             # rst farcall, like the linker's stubs
            body = [0xe7, bank, target & 255, target >> 8]
        else:
            body = [0xcd, target & 255, target >> 8]
        if turn:                      # with another hWhoseTurn
            h = self.at('hWhoseTurn')[1] & 0xff
            stub += [0xf0, h, 0xf5, 0x3e, turn, 0xe0, h]
            body += [0xf1, 0xe0, h]
        stub += [0x01, c, b, 0x3e, a] + body + [0x3e, 1, 0xea, done & 255, done >> 8, 0xe1, 0xd1, 0xc1, 0xf1, 0xc9]
        for i, v in enumerate(stub):
            m[code + i] = v
        m[done] = 0
        self.pending = code
        for _ in range(120):
            self.g.tick()
            if m[done]:
                return
        raise RuntimeError(name + ' did not return')


wrong, checked = [], 0


def check(what, good):
    global checked
    checked += 1
    if not good:
        wrong.append(what)
        print('WRONG:', what, flush=True)


def pictures(first, last, save):
    """Every portrait on the screen before a duel."""
    s = Screens(9)
    check('screen before the duel', s.g.wait() == 'WaitForButtonAorB')
    for n, (pic, name) in enumerate(table()):
        if not first <= n <= last or not n:
            continue
        for e in (NORMAL, HAPPY, SAD):
            s.write('wCurPortrait', n)
            s.write('wPortraitSlot', 1)
            s.write('wOpponentExpression', e)
            s.call('DrawPortrait', 1, 7, 3)
            for _ in range(3):
                s.g.tick()
            seen = s.portrait(7, 3)
            check('%s, expression %d' % (name, e), (seen == art(name, e)).all())
            if save:
                Image.fromarray((seen << 3).astype('uint8')).save(Path(save) / ('%s%d.png' % (name, e)))
    s.g.pb.stop()


def duel(deck, seed, save):
    """A whole duel between two AIs, looking at every screen with portraits."""
    s = Screens(deck, seed)
    g, m, names = s.g, s.m, table()
    seen, face = Counter(), []
    drawn, shown = [], 0
    g.let_ai_play()

    def draw(_):
        drawn.append(m[s.at('wPortraitSlot')[1]])
    bank, address = s.at('_DrawPortrait')
    g.pb.hook_register(bank, address, draw, None)
    bank, address = s.at('PrintDuelResultStats')
    over = []
    g.pb.hook_register(bank, address, lambda _: over.append(1), None)
    for n in range(60 * 60 * 12):
        if g.finished():
            break
        g.tick()
        if n % 40 == 0:
            g.pb.button('a', 4)
        if drawn and drawn[-1]:
            del drawn[:]
            for _ in range(12):
                g.tick()
            if drawn or g.finished():
                continue
            e, pic = s.g.read('wOpponentExpression'), s.g.read('wOpponentPortrait')
            if over:
                break
            if not shown:
                shown = 1  # the screen before the duel
                check('deck %d: before the duel' % deck, (s.portrait(7, 3) == art(names[pic][1], NORMAL)).all())
                continue
            shown += 1
            if save and shown == 3:
                Image.fromarray(g.picture()).save(Path(save) / ('draw%d.png' % deck))
            check('deck %d: %s with expression %d on the screen' % (deck, names[pic][1], e),
                  (s.portrait(13, 1) == art(names[pic][1], e)).all())
            check('deck %d: the player on the screen' % deck, (s.portrait(0, 5) == art('player', 0)).all())
            seen[e] += 1
    if over:
        for _ in range(12):
            g.tick()
        if save:
            Image.fromarray(g.picture()).save(Path(save) / ('end%d.png' % deck))
        e = s.g.read('wOpponentExpression')
        pic = s.g.read('wOpponentPortrait')
        # WIN and LOSE are over the middle
        same = lambda x, y, picture: (s.portrait(x, y) == picture)[[*range(8), *range(42, 48)]].all()
        check('deck %d: the face on the result screen' % deck, same(13, 1, art(names[pic][1], e)))
        check('deck %d: the player on the result screen' % deck, same(0, 5, art('player', 0)))
        for _ in range(100):
            g.tick()
        e, result = s.g.read('wOpponentExpression'), s.g.read('wDuelResult')
        check('deck %d: result %d, face %d' % (deck, result, e), e == (SAD, HAPPY)[result] or m[s.at('wDuelFinished')[1]] == 3)
        face = ['player won' if result == 0 else 'player lost', e]
    g.pb.stop()
    print('deck %d: faces seen %s, end %s' % (deck, dict(seen), face), flush=True)


def reactions():
    """How often the opponent makes each face, in positions that are set up by hand."""
    from card_effects import id_bytes
    ids = {n: int(i, 16) for n, i in re.findall(r'\tconst (\w+) +; \$(\w+)', (SRC / 'constants/card_constants.asm').read_text())}
    pics = [p for p, _ in table()]
    s = Screens(9)
    g, m = s.g, s.m
    for n in range(200):
        if g.wait() == 'HandleDuelMenuInput' and 'PrintDuelMenuAndHandleInput' in g.callers() and g.read('hWhoseTurn') == PLAYER_TURN:
            break
        g.press('b' if n % 5 == 4 else 'down' if n % 5 == 2 else 'a')
    else:
        raise SystemExit("never got to the player's menu")
    var = lambda n: s.at('wPlayer' + n)[1] & 0xff | 0xc300
    keep = bytes(m[0xc000:0xc800])
    turn = s.at('hWhoseTurn')[1]
    arena = 5

    def put(index, card):
        m[s.at('wOpponentDeck')[1] + 2 * index], m[s.at('wOpponentDeck')[1] + 2 * index + 1] = id_bytes([ids[card]])

    def faces(who, cards, whose=OPPONENT_TURN, top=None, active='BULBASAUR', bench=0, hand=(), prizes=(6, 6), empty=False,
              status=0, before=NORMAL, times=60):
        for i, v in enumerate(keep):
            if m[0xc000 + i] != v:
                m[0xc000 + i] = v
        s.write('wOpponentPortrait', pics.index(who))
        used = 60 if empty else 30
        m[var('NumberOfCardsNotInDeck')] = used
        m[var('ArenaCard')] = arena
        put(arena, active)
        for i in range(5):
            m[var('Bench') + i] = 6 + i if i < bench else 0xff
            put(6 + i, active)
        m[var('Bench') + 5] = 0xff
        m[var('NumberOfPokemonInPlayArea')] = 1 + bench
        m[var('ArenaCardStatus')] = status
        m[var('NumberOfCardsInHand')] = len(hand)
        for i, c in enumerate(hand):
            m[var('Hand') + i] = 20 + i
            put(20 + i, c)
        if top:
            m[var('DeckCards') + used] = 50
            put(50, top)
        m[var('Prizes')] = (1 << prizes[1]) - 1
        m[s.at('wPlayerPrizes')[1]] = (1 << prizes[0]) - 1
        old, count = m[turn], Counter()
        rng, temp = g.read('wRNG1', 3), g.read('wTempCardID', 1) + g.read('wTempCardType', 1)
        for _ in range(times):
            s.write('wOpponentExpression', before)
            # hWhoseTurn is only different while the function runs
            s.call('UpdateOpponentExpression', cards, turn=whose)
            count[g.read('wOpponentExpression')] += 1
        check('%s: random numbers and the AI undisturbed' % who,
              (rng, temp) == (g.read('wRNG1', 3), g.read('wTempCardID', 1) + g.read('wTempCardType', 1)) and m[turn] == old)
        return tuple(count[e] / times for e in (NORMAL, HAPPY, SAD))

    def expect(what, got, *want):
        check('%s: %s instead of %s' % (what, got, want), all(abs(a - b) < .2 for a, b in zip(got, want)))
        print('  %-62s %3d%% normal %3d%% happy %3d%% sad' % ((what,) + tuple(round(100 * x) for x in got)), flush=True)

    AMY, NIKKI, MITCH, SAM = 'AMY', 'NIKKI', 'MITCH', 'SAM'  # serious, emotional, standard, emotionless
    expect('player draws: no change', faces(NIKKI, 1, PLAYER_TURN, before=SAD), 0, 0, 1)
    expect('emotionless draws 2', faces(SAM, 2), 1, 0, 0)
    expect('emotional draws 2', faces(NIKKI, 2), .1, .9, 0)
    expect('serious draws 2', faces(AMY, 2), .9, .1, 0)
    expect('standard draws 2', faces(MITCH, 2), .5, .4, .1)
    for card in ('BILL', 'PROFESSOR_OAK', 'DOUBLE_COLORLESS_ENERGY', 'RAINBOW_ENERGY', 'BILLS_TELEPORTER'):
        expect('emotional draws ' + card, faces(NIKKI, 1, top=card, times=12), 0, 1, 0)
    expect('standard draws Bill', faces(MITCH, 1, top='BILL'), .25, .75, 0)
    expect('serious draws Bill', faces(AMY, 1, top='BILL'), .9, .1, 0)
    expect('emotional draws another Trainer', faces(NIKKI, 1, top='POKEDEX'), .25, 0, .75)
    expect('standard draws another Trainer', faces(MITCH, 1, top='POKEDEX'), .75, 0, .25)
    expect('emotional draws an Energy that fits', faces(NIKKI, 1, top='GRASS_ENERGY', times=12), 0, 1, 0)
    expect('... but has one already', faces(NIKKI, 1, top='GRASS_ENERGY', hand=('POTION', 'GRASS_ENERGY'), times=12), 1, 0, 0)
    expect('... an Energy that does not fit', faces(NIKKI, 1, top='WATER_ENERGY', bench=2, times=12), 1, 0, 0)
    expect('... the evolution', faces(NIKKI, 1, top='IVYSAUR', bench=1, times=12), 0, 1, 0)
    expect('... an evolution that does not fit', faces(NIKKI, 1, top='CHARIZARD', bench=2, times=12), 1, 0, 0)
    expect('... a Basic with an empty Bench', faces(NIKKI, 1, top='ONIX', times=12), 0, 1, 0)
    expect('... a Basic with a Bench', faces(NIKKI, 1, top='ONIX', bench=2, times=12), 1, 0, 0)
    expect('... Full Heal while Asleep', faces(NIKKI, 1, top='FULL_HEAL', status=2, times=12), 0, 1, 0)
    expect('... Full Heal while well', faces(NIKKI, 1, top='FULL_HEAL', times=12), 1, 0, 0)
    expect('no cards left', faces(MITCH, 0, empty=True, times=4), 0, 0, 1)
    for whose in (PLAYER_TURN, OPPONENT_TURN):
        expect('player 1 prize, opponent 5', faces(MITCH, 0, whose, prizes=(1, 5), times=4), 0, 0, 1)
        expect('player 5 prizes, opponent 1', faces(AMY, 0, whose, prizes=(5, 1), times=4), 0, 1, 0)
        expect('player 1 prize, opponent 6', faces(MITCH, 0, whose, prizes=(1, 6), times=4), 0, 0, 1)
        expect('1 prize each', faces(NIKKI, 0, whose, prizes=(1, 1), times=4), 0, 1, 0)
        expect('4 prizes each', faces(NIKKI, 0, whose, prizes=(4, 4), before=SAD, times=4), 1, 0, 0)
    g.pb.stop()


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('--first', type=int, default=1)
    p.add_argument('--last', type=int, default=99)
    p.add_argument('--pictures')
    p.add_argument('--decks', type=int, nargs='*', default=[16, 13])
    p.add_argument('--seed', type=int, default=1)
    args = p.parse_args()
    if args.first <= args.last:
        pictures(args.first, args.last, args.pictures)
        reactions()
    for d in args.decks:
        duel(d, (args.seed, 2, 3), args.pictures)
    print('%d checks, %d wrong' % (checked, len(wrong)))
    return bool(wrong)


if __name__ == '__main__':
    sys.exit(main())
