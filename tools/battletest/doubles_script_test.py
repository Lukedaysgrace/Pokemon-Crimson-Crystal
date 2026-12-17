#!/usr/bin/env python3
"""Run the double battle script commands from a real overworld script.

Debug ROM: starts a New Game, then queues DebugDoublesScript, DebugTwinsScript or
DebugTagScript (engine/battle/double_battle_turn.asm) as a map re-entry
script, the way the overworld runs scripts, and plays the battle by
pressing A. Checks that the battle was a double (and a tag battle with the
partner's own texts), that it ended and that the game is back on the map.

    python3 tools/battletest/doubles_script_test.py [--shots DIR]
"""
import argparse
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from runner import Harness  # noqa: E402
from gameplay_rules_checks import new_game  # noqa: E402
from ui_checks import tile_text  # noqa: E402


def run(script, shots=None):
    h = Harness(instant_text=False)
    new_game(h)
    m = h.battle.mem
    seen = {"double": False, "tag": False, "texts": [], "ended": False}
    bank, addr = h.sym[script]

    def on_battle(_):
        seen["double"] = seen["double"] or m.read("wDoubleBattle") == 1
        seen["tag"] = seen["tag"] or m.read("wDBTagSplit") != 0

    b, a = h.sym["DB_TurnLoop"]
    h.pb.hook_register(b, a, on_battle, None)
    # let the room settle, then queue the script
    h.tick(120)
    m.write("wMapReentryScriptQueueFlag", 1)
    m.write("wMapReentryScriptBank", bank)
    m.write("wMapReentryScriptAddress", addr & 0xFF)
    m.write("wMapReentryScriptAddress", addr >> 8, 1)
    # the first trainer's win text lives in a map script; a test has none
    m.write("wDebugFlags", m.read("wDebugFlags") | 1)  # DEBUG_BATTLE_F (bit 0)
    frames = 0
    in_battle = False
    shot_n = 0
    while frames < 60 * 60 * 8:
        h.pb.button("a", 2)
        h.tick(10)
        frames += 10
        text = tile_text(h)
        if text and (not seen["texts"] or seen["texts"][-1] != text):
            seen["texts"].append(text)
        mode = m.read("wBattleMode")
        if mode:
            in_battle = True
        elif in_battle:
            seen["ended"] = True
            h.tick(240)
            break
        if shots and frames % 120 == 0:
            os.makedirs(shots, exist_ok=True)
            h.pb.tick(1, True)
            h.pb.screen.image.save(f"{shots}/{script}_{shot_n:03}.png")
            shot_n += 1
    seen["map"] = (m.read("wMapGroup"), m.read("wMapNumber"))
    seen["split_after"] = m.read("wDBTagSplit")
    return seen


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--shots")
    args = ap.parse_args()
    ok = True
    r = run("DebugDoublesScript", args.shots)
    good = r["double"] and not r["tag"] and r["ended"] and r["map"] == (24, 7)
    print(("ok  " if good else "FAIL"), "doublebattle from a map script:",
          {k: r[k] for k in ("double", "tag", "ended", "map")})
    ok &= good
    r = run("DebugTwinsScript", args.shots)
    good = r["double"] and not r["tag"] and r["ended"] and r["map"] == (24, 7)
    print(("ok  " if good else "FAIL"), "TWINS trainer battles in doubles by class:",
          {k: r[k] for k in ("double", "tag", "ended", "map")})
    ok &= good
    r = run("DebugTagScript", args.shots)
    joined = " | ".join(r["texts"])
    good = (r["double"] and r["tag"] and r["ended"] and r["map"] == (24, 7)
            and r["split_after"] == 0 and "joins the battle" in joined
            and "lost together" in joined)
    print(("ok  " if good else "FAIL"), "tagbattle + tagwintext from a map script:",
          {k: r[k] for k in ("double", "tag", "ended", "map", "split_after")})
    if not good:
        print("   texts:", joined[-1500:])
    ok &= good
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
