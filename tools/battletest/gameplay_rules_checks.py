#!/usr/bin/env python3
"""New Game helpers shared by the test tools, plus a Normal/Hard smoke test.

The New Game screen only asks for Normal or Hard mode; typing, stats and
abilities have no per-save options.
"""

import json
from pathlib import Path

from pyboy import PyBoy

from runner import Harness
from state import Battle
from ui_checks import tile_text


OUTPUT = Path('.tmpbuild/new-game-modes')


def hook(h, name, fn):
    bank, address = h.sym[name]
    h.pb.hook_register(bank, address, fn, None)


def new_game(h, rules=0, hard=False):
    """Start a New Game and stop in the player's room.

    `rules` is accepted for older callers and ignored."""
    completed = []
    h.tick(400)
    for iteration in range(2400):
        m, text = h.battle.mem, tile_text(h)
        if (m.read('wMapGroup'), m.read('wMapNumber'), m.read('wMapStatus')) == (24, 7, 2):
            h.tick(120)
            return completed
        if 'WHICH MODE?' in text:
            h.tick(40)
            if hard:
                h.press('down', hold=4, wait=24)
            completed.append(('Difficulty', 'HARD' if hard else 'NORMAL'))
            h.press('a', hold=4, wait=24)
        else:
            if iteration % 12 == 11:
                h.press('start', hold=4, wait=12)
            h.press('a', hold=4, wait=20)
    raise RuntimeError('New Game did not finish: ' + tile_text(h))


def save_continue(h, map_id=(24, 7)):
    saved = []
    hook(h, 'SavedTheGame', lambda _: saved.append(True))
    h.press('start', hold=4, wait=80)
    for _ in range(15):
        if h.battle.mem.read('wMenuSelection') == 4:
            break
        h.press('down', hold=4, wait=20)
    if h.battle.mem.read('wMenuSelection') != 4:
        raise RuntimeError('Could not select SAVE')
    h.press('a', hold=4, wait=30)
    for _ in range(600):
        h.press('a', hold=4, wait=20)
        if saved:
            h.tick(120)
            break
    if not saved:
        raise RuntimeError('SAVE did not finish: ' + tile_text(h))
    private_rom = Path(h._rom_tempdir.name) / 'pokecrystal_debug.gbc'
    h.pb.stop(save=True)
    h.pb = PyBoy(str(private_rom), window='null', cgb=True, sound_emulated=False)
    h.pb.set_emulation_speed(0)
    h.pb.hook_register(0, 0x100, lambda _: None, None)
    h.battle = Battle(h.pb, h.sym, h.con)
    h.battle.textbox_contexts = set()
    h.battle.textbox_order = []
    h.text_context = None
    h.text_overflows.clear()
    for symbol, callback in (('PrintTextboxText', h._begin_text),
                             ('PrintTextboxText.done', h._end_text),
                             ('CheckDict.place', h._check_text_glyph)):
        hook(h, symbol, callback)
    h.tick(400)
    for _ in range(100):
        if 'CONTINUE' in tile_text(h):
            h.tick(120)
            break
        h.press('start', hold=4, wait=16)
        h.press('a', hold=4, wait=16)
    else:
        raise RuntimeError('Fresh boot did not offer CONTINUE')
    for _ in range(500):
        h.press('a', hold=4, wait=20)
        m = h.battle.mem
        if (m.read('wMapGroup'), m.read('wMapNumber'), m.read('wMapStatus')) == (*map_id, 2):
            h.tick(120)
            return
    raise RuntimeError('CONTINUE did not return to the overworld')


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    checks, failures, results = 0, [], []
    for hard in (False, True):
        label = 'hard' if hard else 'normal'
        h = Harness()
        def check(ok, what):
            nonlocal checks
            checks += 1
            if not ok:
                failures.append(f'{label}: {what}')
                print('FAIL ' + failures[-1], flush=True)
        try:
            completed = new_game(h, hard=hard)
            check(len(completed) >= 1, 'mode screen answered')
            check(h.battle.mem.read('wPartyCount') == 0, 'fresh game has no party')
            h.pb.screen.image.save(str(OUTPUT / f'{label}-new.png'))
            save_continue(h)
            h.pb.screen.image.save(str(OUTPUT / f'{label}-continued.png'))
            results.append(dict(mode=label, selections=completed))
            print(f'MODE {label}: completed New Game/save/reboot/Continue', flush=True)
        except Exception as error:
            failures.append(f'{label}: {error}')
            print('ERROR ' + failures[-1], flush=True)
            h.pb.screen.image.save(str(OUTPUT / f'{label}-error.png'))
        finally:
            h.pb.stop(save=False)
    report = dict(checks=checks, failures=failures, modes=results)
    (OUTPUT / 'results.json').write_text(json.dumps(report, indent=2) + '\n')
    print(f'NEW GAME MODES: {checks} checks; {len(failures)} failures; {len(results)}/2 modes', flush=True)
    return int(bool(failures) or len(results) != 2)


if __name__ == '__main__':
    raise SystemExit(main())
