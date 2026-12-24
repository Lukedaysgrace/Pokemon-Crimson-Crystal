#!/usr/bin/env python3
"""Play the original game and the port side by side and compare them.

usage: lockstep.py <original rom> <original sym> [options]

    --deck N        opponent's *_DECK_ID (default 9)
    --player N      *_DECK the player uses (default 5)
    --seed N        seeds both the game's RNG and the button presses
    --presses N     stop after this many (default 400)
    --ai            the AI plays both sides, each game on its own, and what
                    happened in them is compared afterwards
    --coverage FILE append the effects and animations an --ai duel used
    --shots DIR     save screenshots of both when they differ

Both games get the same decks, RNG state and buttons. A button is only pressed
when both games are waiting for one; the state of the duel and the picture on
screen are compared each time. The duel RNG only moves when the game asks for a
number, so any difference in the rules, the AI or an effect shows up.

The original is patched in memory to go straight to a duel. It is not modified
on disk. The port is tcg_standalone.gbc (make tcg-standalone).
"""

import argparse
import bisect
import json
import os
import random
import re
import signal
import sys
import tempfile
from pathlib import Path

import numpy as np
from pyboy import PyBoy

ROOT = Path(__file__).resolve().parents[3]
NAME = [6] + [ord(c) for c in 'CRIMSON'] + [0]


def symbols(path):
    out = {}
    for line in open(path):
        m = re.match(r'(\w+):(\w{4}) (\S+)', line)
        if m:
            out[m[3]] = (int(m[1], 16), int(m[2], 16))
    return out


class Game:
    def __init__(self, rom, sym):
        self.sym = sym
        self.pb = PyBoy(str(rom), window='null', cgb=True, sound_emulated=False, log_level='ERROR')
        self.pb.set_emulation_speed(0)
        # a hook makes PyBoy use its accurate stepping (see battletest/runner.py)
        self.pb.hook_register(0, 0x100, lambda c: None, None)
        self.by_bank = {}
        for name, (bank, address) in sym.items():
            if '.' not in name and address < 0x8000 and not name.startswith('Stub_'):
                self.by_bank.setdefault(bank if address >= 0x4000 else 0, []).append((address, name))
        for l in self.by_bank.values():
            l.sort()
        self.frames = 0
        self.settle = 26  # frames without a change that mean it is waiting
        self.returns = {}
        self.names = {a: n for n, (b, a) in sym.items() if n.endswith('EffectCommands')}

    def read(self, name, n=None):
        a = self.sym[name][1]
        return self.pb.memory[a] if n is None else bytes(self.pb.memory[a:a + n])

    def function(self, bank, address):
        l = self.by_bank.get(bank, [])
        i = bisect.bisect_right(l, (address, '~')) - 1
        return l[i][1] if i >= 0 else None

    def is_return_address(self, bank, a):
        """Whether the instruction before a is a call."""
        if (bank, a) not in self.returns:
            m, b = self.pb.memory, 0 if a < 0x4000 else bank
            byte = lambda x: m[0 if x < 0x4000 else b, x]
            self.returns[bank, a] = byte(a - 3) in (0xcd, 0xc4, 0xcc, 0xd4, 0xdc) or \
                byte(a - 4) in (0xef, 0xe7) or byte(a - 3) == 0xdf
        return self.returns[bank, a]

    def resolve(self, bank, w, banks):
        """Name of the function a word on the stack returns to. Code that
        switches banks by hand leaves nothing on the stack to tell which bank
        its caller is in, so try the others if this one has no call there."""
        for b in [bank] + ([] if w < 0x4000 or w < getattr(self, '_end', 0) else list(banks)):
            if self.is_return_address(b, w):
                f = self.function(b, w - 1)
                if b == bank or f in WAITING + SHALLOW + IGNORED:
                    return f
        return None

    def state(self):
        m = self.pb.memory
        return (bytes(m[0xc200:0xc500]),) + tuple(self.read(n) for n in (
            'wRNG1', 'wRNG2', 'wRNGCounter', 'wDuelTurns', 'wDuelFinished', 'hWhoseTurn',
            'wAlreadyPlayedEnergy', 'wPlayerAttackingCardIndex'))

    def tick(self, render=False):
        self.frames += 1
        self.pb.tick(1, render)

    def wait(self, limit=60 * 60 * 3):
        """Run until the game has been in the same place long enough that it
        must be waiting for a button. Returns that place."""
        last, same, away, places, still = None, 0, 0, set(), 0
        for _ in range(limit):
            self.tick()
            if self.finished():
                self.places = {'finished'}
                return 'finished'
            now, where = self.state(), self.place()
            still = still + 1 if now == last else 0
            if still > 200 and where is None and '_TossCoin' in self.callers()[:4]:
                # several coins in a row wait for a button in the same loop as the
                # flipping coin, which takes less time than this
                self.places = {'_TossCoin'}
                return '_TossCoin'
            if now == last and where is not None:
                same += 1
                away = 0
                places.add(where)
            elif now == last and same and away < 3:
                away += 1  # an interrupt
            else:
                same, places = 0, set()
            last = now
            if same >= self.settle:
                # callers() can see leftovers on the stack, so keep them all
                self.places = places
                return min(places, key=(WAITING + SHALLOW).index)
        self.places = {'stuck'}
        return 'stuck in %s' % (where or self.callers(),)

    def let_ai_play(self, more=None):
        """Make the player's side an AI as well, once the duel is set up. more: a hook for then."""
        bank, address = self.sym['HandleDuelSetup']

        def hook(_):
            m = self.pb.memory
            if more:
                more(_)
            m[self.sym['wPlayerDuelistType'][1]] = 0x80
            # not the practice duel, which this would be in a sudden death match
            m[self.sym['wDuelType'][1]] = m[self.sym['wOpponentDuelistType'][1]]
        self.pb.hook_register(bank, address, hook, None)

    def press(self, key):
        self.pb.button_press(key)
        for _ in range(3):
            self.tick()
        self.pb.button_release(key)
        for _ in range(3):
            self.tick()

    def picture(self):
        self.pb.tick(1, True)
        self.frames += 1
        return np.array(self.pb.screen.ndarray[:, :, :3]).copy()


# loops that wait for a button, innermost first. everything else is the game
# doing something on its own
WAITING = ('WaitForButtonAorB', 'HandleMenuInput', 'HandleDuelMenuInput', 'HandleCardListInput',
           'WaitForWideTextBoxInput', 'WaitForPlayerToAdvanceText', 'HandleYesOrNoMenu',
           'PrintDuelMenuAndHandleInput', 'OpenAttackPage', 'DisplayCardPage', 'OpenCardPage',
           'DisplayCardDetailScreen', 'WaitForWideTextBoxInput', 'HandleDPadInput',
           'YesOrNoMenuWithText_LeftAligned', 'DisplayCardList',
           'DisplayPlayAreaScreen', '_DisplayPlayAreaScreen', 'HandleEnergyDiscardMenuInput', 'HandleAttachedEnergyMenuInput',
           'YourOrOppPlayAreaScreen_HandleInput', 'OpenDuelCheckMenu', 'HandleCheckMenuInput',
           'OpenInPlayAreaScreen', 'AIPeekScreen', 'HandlePeekSelection', 'SelectPrizeCards', '_SelectPrizeCards',
           'HandleColorChangeScreen', 'OpenGlossaryScreen',
           'DisplayPlayAreaScreenToUsePkmnPower', 'OpenPlayAreaScreenForSelection', 'OpenPlayAreaScreenForViewing')
# These wait by themselves, but also stay on the stack for all that they lead to
SHALLOW = ('DuelMenu_Attack', 'EnergyTrans_TransferEffect', 'Curse_PlayerSelectEffect',
           'DamageSwap_SelectAndSwapEffect', 'StrangeBehavior_SelectAndSwapEffect',
           'Gigashock_PlayerSelectEffect', 'HandleDefendingPokemonAttackSelection',
           'SelectingBenchPokemonMenu', 'CardListItemSelectionMenu',
           'BenchMultiSelectMenuPlayerSelection', 'RockBlast_PlayerSelectEffect', 'Rollout_PlayerSelectEffect',
           'EarthWave_PlayerSelectEffect', 'HandlePlayerMetronomeEffect_GR', 'HandlePrizeCardPlayerSelection',
           'HandleComputerErrorPlayerSelection', 'Disable_PlayerSelectEffect')
# what a waiting loop calls
SMALL = {'DoFrame', 'IncrementPlayTimeCounter', 'WaitForVBlank', 'DrawCursor', 'HblankWriteByteToBGMap0',
         'TimerHandler', 'VBlankHandler',
         # the sprites that go on moving meanwhile. (the third is next to code that has no name)
         'UpdateQueuedAnimations', 'HandleAllSpriteAnimations', 'DisableInt_LYCoincidence',
         '_HandleAllSpriteAnimations', 'LoadSpriteDataForAnimationFrame', 'FlameInferno_DiscardAndDamageBoostEffect', 'ClearProfit_DrawEffect'}  # what follows the last function is the linker's stubs
IGNORED = ('AIMakeDecision', 'WaitForSongToFinish', '_TossCoin')


class Port(Game):
    def __init__(self, rom, sym, args, deck):
        super().__init__(rom, sym)
        self.BANKS = range(0xc0, sym['TCGModes'][0] + 1)  # the code banks; that one is the last
        self.common_end = max(a for a, n in self.by_bank[0xc0] if a < 0x5c00)
        p = [0, args.deck, args.prizes, args.theme, args.player, 0, 0, *args.rng] + NAME
        for i, b in enumerate(p):
            self.pb.memory[0, 0xa000 + i] = b
        for a in range(0xa000, 0xc000):
            self.pb.memory[7, a] = 0

    def callers(self):
        m = self.pb.memory
        sp = self.pb.register_file.SP
        out, a, bank = [], sp, m[0xff9d]
        # bank words left by far calls say which bank the frames above are in
        words = [m[sp + i] | m[sp + i + 1] << 8 for i in range(0, min(0xdffe - sp, 400), 2)]
        kernel = self.sym['KernelSwitchToBankAtSP'][1]
        i, pushed = 0, []   # banks that code may have saved with push af
        while i < len(words):
            w = words[i]
            if w & 0xf == 0 and w >> 8 in self.BANKS:
                pushed.insert(0, w >> 8)
            if w == kernel and i + 1 < len(words):
                bank = words[i + 1] & 0xff
                i += 2
                continue
            if 0x4000 <= w < 0x8000:
                f = self.resolve(0xc0 if w < self.end_of_common() else bank, w, pushed)
                if f:
                    out.append(f)
            i += 1
        return out

    def hook_banks(self, bank, address):
        # the common block is in every code bank
        return self.BANKS if address < self.end_of_common() else [bank]

    def result(self):
        return self.pb.memory[0, 0xa100]

    def end_of_common(self):
        if not hasattr(self, '_end'):
            b0 = {n: a for n, (b, a) in self.sym.items() if b == 0xc0}
            self._end = min(a for n, a in b0.items() if n == 'StartDuel_VSAIOpp')
        return self._end

    def place(self):
        return place(self.callers())

    def finished(self):
        return self.pb.memory[0, 0xa101] == 0x5a


class Original(Game):
    BANKS = (1, 2, 4, 5, 6, 7, 8, 0xb)

    def __init__(self, rom, sym, args, deck):
        data = bytearray(Path(rom).read_bytes())
        far = lambda n: bytes([0xef, sym[n][0], sym[n][1] & 255, sym[n][1] >> 8])
        call = far('_GameLoop')
        at = data.index(call, 0x4000, 0x8000)
        data[at:at + 4] = bytes([0xef, 1, 0, 0x76])
        code = (b'\xaf\xea' + sym['wLineSeparation'][1].to_bytes(2, 'little') +
                far('LoadConsolePaletteData') + far('SetDefaultPalettes') + far('Duel_Init') +
                far('Func_12871') + b'\xcd' + sym['StartDuel_VSAIOpp'][1].to_bytes(2, 'little') +
                b'\x00\x18\xfe')
        data[0x7600:0x7600 + len(code)] = code
        self.end = 0x7600 + len(code) - 3   # not on the loop: hooks there never let go
        self.tmp = tempfile.NamedTemporaryFile(suffix='.gbc')
        self.tmp.write(data)
        self.tmp.flush()
        super().__init__(self.tmp.name, sym)
        self.done = False
        self.pb.hook_register(1, 0x7600, self.setup, (args, deck))
        self.pb.hook_register(1, self.end, self.end_hook, None)

    def hook_banks(self, bank, address):
        return [bank]

    def result(self):
        return self.read('wDuelResult')

    def end_hook(self, _):
        self.done = True

    def setup(self, context):
        args, port = context
        m = self.pb.memory

        def put(name, *values):
            for i, v in enumerate(values):
                m[self.sym[name][1] + i] = v
        put('wNPCDuelDeckID', args.deck)
        for n in ('wOpponentPortrait', 'wNPCDuelPrizes', 'wDuelTheme', 'wMatchStartTheme'):
            put(n, port[n])
        put('wOpponentName', *port['wOpponentName'])
        put('wRNG1', *args.rng)
        put('wTextSpeed', 0)
        put('wAnimationsDisabled', 0)
        put('wSkipDelayAllowed', 0)
        for i, b in enumerate(NAME):
            m[0, self.sym['sPlayerName'][1] + i] = b
        m[0, self.sym['sCurrentlySelectedDeck'][1]] = 0
        for i, b in enumerate(port['deck']):
            m[0, self.sym['sDeck1Cards'][1] + i] = b
        m[0, self.sym['sSkipDelayAllowed'][1]] = 0
        m[0, self.sym['sReceivedLegendaryCards'][1]] = 0

    def callers(self):
        m = self.pb.memory
        sp = self.pb.register_file.SP
        out, bank = [], m[self.sym['hBankROM'][1]]
        words = [m[sp + i] | m[sp + i + 1] << 8 for i in range(0, min(0xdffe - sp, 400), 2)]
        back = self.sym['SwitchToBankAtSP'][1]
        i, pushed = 0, []   # banks that code may have saved with push af
        while i < len(words):
            w = words[i]
            if w & 0xf == 0 and w >> 8 in self.BANKS:
                pushed.insert(0, w >> 8)
            if w == back and i + 1 < len(words):
                bank = words[i + 1] & 0xff
                i += 2
                continue
            if 0x150 <= w < 0x8000:
                f = self.resolve(0 if w < 0x4000 else bank, w, pushed)
                if f:
                    out.append(f)
            i += 1
        return out

    def place(self):
        return place(self.callers())

    def finished(self):
        return self.done


def place(callers):
    for i, n in enumerate(callers):
        if n in IGNORED and 'PrintDuelMenuAndHandleInput' not in callers[i:i + 2]:
            return None
        if n in WAITING or n in SHALLOW and set(callers[:i]) <= SMALL:
            return 'DisplayCardPage' if n == 'OpenCardPage' else n  # which one is chance
    return None


def deck_cards(sym_path, rom, deck):
    """The 60 cards of a *_DECK, from the original ROM's DeckPointers."""
    sym = symbols(sym_path)
    data = Path(rom).read_bytes()
    bank, address = sym['DeckPointers']
    at = lambda a: bank * 0x4000 + a - 0x4000
    p = at(address + deck * 2)
    p = at(data[p] | data[p + 1] << 8)
    cards = []
    while data[p]:
        cards += [data[p + 1]] * data[p]
        p += 2
    if len(cards) != 60:  # Reshuffle has 63
        raise SystemExit('deck %d has %d cards, so the player cannot use it' % (deck, len(cards)))
    return cards


def configuration(sym, data, deck):
    bank, address = sym['DeckIDDuelConfigurations']
    p = bank * 0x4000 + address - 0x4000
    while data[p] != deck:
        assert data[p] != 0xff, 'deck ID %d is not an opponent' % deck
        p += 10
    return data[p:p + 10]


def run_ai(g, limit):
    """Let the AI play a whole duel against itself. Returns everything that
    matters about it: the duel's state at the start of each turn and every
    effect, animation and attack in order."""
    log, m = [], g.pb.memory
    code = lambda a: g.names.get(a, '%04x' % a)

    def effect(_):
        p = g.sym['wLoadedAttackEffectCommands'][1]
        log.append(('effect', code(m[p] | m[p + 1] << 8), g.pb.register_file.A))

    def turn(_):
        log.append(('turn',) + g.state())

    def animation(_):
        log.append(('animation', g.pb.register_file.A))
    for name, hook in (('TryExecuteEffectCommandFunction', effect), ('MainDuelLoop', turn),
                       ('PlayDuelAnimation', animation)):
        bank, address = g.sym[name]
        for b in g.hook_banks(bank, address):
            g.pb.hook_register(b, address, hook, None)
    last, unchanged = None, 0
    for n in range(limit):
        signal.alarm(120)
        where = g.wait()
        if where == 'finished':
            return log + [('result', g.result())]
        if where.startswith('stuck'):
            return log + [(where,)]
        # A opens card details in some AI inspection screens. Back out if
        # repeated confirmations haven't advanced the duel or its effects.
        progress = (len(log), g.state())
        unchanged = unchanged + 1 if progress == last else 0
        last = progress
        g.press('b' if unchanged >= 10 and unchanged % 12 in (10, 11) else 'a')
    return log + [('not over after %d presses' % limit,)]


def ai_duel(args, old, new):
    logs = []
    for g in (old, new):
        g.let_ai_play()
        logs.append(run_ai(g, args.presses))
    # PyBoy calls a hook twice if an interrupt arrives just as it is reached
    a, b = [[e for i, e in enumerate(log) if not i or e != log[i - 1]] for log in logs]
    name = 'deck %d (AI) against %d, seed %d' % (args.deck, args.player, args.seed)
    for i, (x, y) in enumerate(zip(a, b)):
        if x != y:
            print('%s: DIFFERENT at event %d of %d/%d\n  original %s\n  port     %s\n  before that: %s' % (
                name, i, len(a), len(b), str(x)[:200], str(y)[:200],
                [e if e[0] != 'turn' else 'turn' for e in a[max(0, i - 8):i]]))
            return False
    ok = len(a) == len(b) and a[-1][0] == 'result'
    effects = sorted({'%s %d' % e[1:] for e in a if e[0] == 'effect'})
    animations = sorted({e[1] for e in a if e[0] == 'animation'})
    print('%s: %s, %d events, %d turns, %s, frames %d/%d' % (
        name, 'same' if ok else 'INCONCLUSIVE', len(a), sum(e[0] == 'turn' for e in a), a[-1],
        old.frames, new.frames))
    if args.coverage:
        with open(args.coverage, 'a') as f:
            f.write(json.dumps({'deck': args.deck, 'player': args.player, 'seed': args.seed, 'ok': ok,
                                'effects': effects, 'animations': animations}) + '\n')
    return ok


def difference(a, b):
    """How many pixels of the original's picture and the port's are not the same. The line
    between the two sides is orange in the port instead of green."""
    line = (a == (0, 144, 0)).all(axis=2) & (b == (208, 80, 0)).all(axis=2)
    return int(((np.abs(a.astype(int) - b).max(axis=2) > 8) & ~line).sum())


def layout(old, new):
    """Where the port keeps what the original has at $c200-$c4ff: address -> address. The second
    game's cards made it move some variables, and decks have two bytes for each card."""
    out = {}
    for side, page in (('wPlayer', 0xc200), ('wOpponent', 0xc300)):
        names = {a: n for n, (_, a) in old.items() if n.startswith(side) and page <= a < page + 0x100 and n in new}
        label = None
        for a in range(page, page + 0xfa):
            label = a if a in names else label
            if label is not None:
                out[a] = new[names[label]][1] + a - label
        for n in range(60):
            out[old[side + 'Deck'][1] + n] = new[side + 'Deck'][1] + 2 * n
    return out


def compare(a, b):
    """Names of what differs between two games' states."""
    out = []
    sa, sb = [list(g.state()) for g in (a, b)]
    if not hasattr(b, 'layout'):
        b.layout = layout(a.sym, b.sym)
    sa[0] = [sa[0][n] if n + 0xc200 in b.layout else 0 for n in range(0x300)]
    sb[0] = [sb[0][b.layout[n + 0xc200] - 0xc200] if n + 0xc200 in b.layout else 0 for n in range(0x300)]
    if sa[0] != sb[0]:
        bad = [i for i in range(len(sa[0])) if sa[0][i] != sb[0][i]]
        out.append('duel RAM at ' + ' '.join('%04x' % (0xc200 + i) for i in bad[:12]))
    for n, x, y in zip(('wRNG1', 'wRNG2', 'wRNGCounter', 'wDuelTurns', 'wDuelFinished', 'hWhoseTurn',
                        'wAlreadyPlayedEnergy', 'wPlayerAttackingCardIndex'), sa[1:], sb[1:]):
        if x != y:
            out.append('%s %02x/%02x' % (n, x, y))
    return out


def play(args):
    osym, psym = symbols(args.sym), symbols(args.port_sym)
    data = Path(args.rom).read_bytes()
    c = configuration(osym, data, args.deck)
    args.theme = 0x15
    rnd = random.Random(args.seed)
    args.rng = [rnd.randrange(256) for _ in range(3)]
    port = {'wOpponentPortrait': c[1], 'wOpponentName': (c[2], c[3]),
            'wNPCDuelPrizes': args.prizes or c[4], 'wDuelTheme': c[5] or 2, 'wMatchStartTheme': args.theme,
            'deck': deck_cards(args.sym, args.rom, args.player)}
    new = Port(args.port, psym, args, port)
    old = Original(args.rom, osym, args, port)
    if args.ai:
        return ai_duel(args, old, new)
    log, pictures, picture_misses = [], 0, 0
    keys = ['a'] * 55 + ['b'] * 9 + ['down'] * 16 + ['up'] * 5 + ['right'] * 8 + ['left'] * 5 + ['start', 'select']
    for n in range(args.presses):
        signal.alarm(120)   # PyBoy can hang for good in tick()
        places = [g.wait() for g in (old, new)]
        # before the duel starts its RAM still holds whatever was there
        diff = [] if 'Duel_Init' in old.callers() else compare(old, new)
        if diff and not old.places & new.places:
            diff.append('original is at %s, port at %s' % tuple(places))
        if diff:
            print('deck %d seed %d: DIFFERENT after %d presses (turn %d): %s' %
                  (args.deck, args.seed, n, old.read('wDuelTurns'), '; '.join(diff)))
            print('  last buttons: ' + ' '.join(log[-12:]))
            print('  original:', ' < '.join(old.callers()[:12]))
            print('  port:    ', ' < '.join(new.callers()[:12]))
            save(args, old, new, n)
            return False
        if places[0] == 'finished' or places[0].startswith('stuck'):
            result = (old.read('wDuelResult'), new.pb.memory[0, 0xa100]) if places[0] == 'finished' else None
            print('deck %d seed %d: same to the end, %s, %d presses, %d turns, result %s, pictures %d compared %d differ, frames %d/%d' %
                  (args.deck, args.seed, places[0], n, old.read('wDuelTurns'), result, pictures, picture_misses,
                   old.frames, new.frames))
            return places[0] == 'finished' and result[0] == result[1] and not picture_misses
        a, b = old.picture(), new.picture()
        pictures += 1
        # cursors blink and backgrounds may be a frame apart
        off = difference(a, b)
        if off > 96:
            # a slow blink or an idle animation: try again a few times
            for _ in range(12):
                a = old.picture()
                off = min(off, *(difference(a, new.picture()) for _ in range(3)))
                if off <= 96:
                    break
        if off > 96:
            picture_misses += 1
            if picture_misses <= 5:
                print('deck %d seed %d: picture differs in %d pixels after %d presses, at %s' %
                      (args.deck, args.seed, off, n, places[0]))
                save(args, old, new, n)
        key = rnd.choice(keys)
        log.append(key)
        old.press(key)
        new.press(key)
    print('deck %d seed %d: same for all %d presses, turn %d, %d pictures compared, %d differ, frames %d/%d' %
          (args.deck, args.seed, args.presses, old.read('wDuelTurns'), pictures, picture_misses, old.frames, new.frames))
    return picture_misses == 0


def save(args, old, new, n):
    if not args.shots:
        return
    from PIL import Image
    Path(args.shots).mkdir(parents=True, exist_ok=True)
    im = np.concatenate([old.picture(), new.picture()], axis=1)
    Image.fromarray(im).save(Path(args.shots) / ('deck%02d_seed%d_%04d.png' % (args.deck, args.seed, n)))


def hung(*_):
    print('PyBoy hung; nothing learned after this point', flush=True)
    os._exit(3)


def main():
    signal.signal(signal.SIGALRM, hung)
    ap = argparse.ArgumentParser()
    ap.add_argument('rom')
    ap.add_argument('sym')
    ap.add_argument('--port', default=ROOT / 'tcg_standalone.gbc')
    ap.add_argument('--port-sym', default=ROOT / 'tcg/bin/tcg.sym')
    ap.add_argument('--deck', type=int, default=9)
    ap.add_argument('--player', type=int, default=5)
    ap.add_argument('--prizes', type=int, default=0)
    ap.add_argument('--seed', type=int, default=1)
    ap.add_argument('--presses', type=int, default=400)
    ap.add_argument('--ai', action='store_true')
    ap.add_argument('--coverage')
    ap.add_argument('--shots')
    sys.exit(not play(ap.parse_args()))


if __name__ == '__main__':
    main()
