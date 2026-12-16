#!/usr/bin/env python3
"""Play every move's battle animation in a double battle, for every
user/target pair, and check the screen is put back afterwards.

Debug ROM only (DB_DebugAnimSweep in engine/battle/double_battle_turn.asm).
After each animation the ROM stops at DB_DebugSweepCheck.hook; this script
compares the tile map, attribute map, BG map in VRAM, the four pic slots'
tile data and the BG palettes with the state before the first animation.

    python3 tools/battletest/anim_sweep.py [--from N] [--to N] [--shots DIR]

Writes a report of every animation that left something different (or hung)
and exits non-zero if there was any.
"""
import argparse
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from doubles import DoublesHarness  # noqa: E402

COMBOS = ["P-L>E-L", "P-L>E-R", "P-R>E-L", "P-R>E-R", "E-L>P-L", "E-L>P-R",
          "E-R>P-L", "E-R>P-R", "P-L>P-R", "P-R>P-L", "E-L>E-R", "E-R>E-L"]

# (name, vram bank, first tile, tile count) of the pic slots
PIC_SLOTS = [("E-L pic", 0, 0x9000, 49), ("P-L pic", 0, 0x9000 + 0x31 * 16, 36),
             ("P-R pic", 1, 0x8800 + (0xAB - 0x80) * 16, 36),
             ("E-R pic", 1, 0x8800 + (0xCF - 0x80) * 16, 49)]

REQUEST = {
    "player":  {"species": "PIKACHU", "level": 100, "ability": "NO_ABILITY", "moves": ["SPLASH"]},
    "player2": {"species": "JOLTEON", "level": 100, "ability": "NO_ABILITY", "moves": ["SPLASH"]},
    "enemy":   {"species": "SNORLAX", "level": 100, "ability": "NO_ABILITY", "moves": ["SPLASH"]},
    "enemy2":  {"species": "GENGAR", "level": 100, "ability": "NO_ABILITY", "moves": ["SPLASH"]},
    "rng": "forced_low",
    "turns": 1,
}


def snapshot(h):
    m, pb = h.battle.mem, h.pb
    snap = {
        "tilemap": bytes(m.read_bytes("wTileMap", 20 * 18)),
        "attrmap": bytes(m.read_bytes("wAttrMap", 20 * 18)),
        "bgmap0": bytes(pb.memory[0, 0x9800 + r * 32 + c] for r in range(18) for c in range(20)),
        "bgmap1": bytes(pb.memory[1, 0x9800 + r * 32 + c] for r in range(18) for c in range(20)),
        "pals": bytes(m.read_bytes("wBGPals2", 64)),
    }
    for name, bank, start, count in PIC_SLOTS:
        snap[name] = bytes(pb.memory[bank, start + i] for i in range(count * 16))
    return snap


def diff(base, now):
    out = []
    for key in ("tilemap", "attrmap", "bgmap0", "bgmap1"):
        cells = [i for i in range(20 * 18) if base[key][i] != now[key][i]]
        if cells:
            out.append(f"{key}: {len(cells)} cells, e.g. " + ", ".join(
                f"({i % 20},{i // 20})" for i in cells[:4]))
    pals = [p for p in range(8) if base["pals"][p * 8:p * 8 + 8] != now["pals"][p * 8:p * 8 + 8]]
    if pals:
        out.append(f"BG palettes {pals}")
    for name, *_ in PIC_SLOTS:
        if base[name] != now[name]:
            tiles = sorted({i // 16 for i in range(len(base[name])) if base[name][i] != now[name][i]})
            out.append(f"{name} ({len(tiles)} tiles, e.g. {tiles[:6]})")
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--from", dest="first", type=int, default=1)
    ap.add_argument("--to", dest="last", type=int, default=0)
    ap.add_argument("--shots", help="save a mid-animation frame per animation here")
    ap.add_argument("--report", default="anim_sweep_report.txt")
    args = ap.parse_args()

    h = DoublesHarness(instant_text=True)
    h.ensure_fixture()
    h.load_fixture()
    con = h.con
    last = args.last or con.num_attacks
    h.write_request(REQUEST)
    m = h.battle.mem
    armed = []

    def arm(_):
        # (the battle's setup clears the doubles RAM, so arm it once the
        # turn loop starts)
        if armed:
            return
        armed.append(1)
        m.write("wDBSweepActive", 1)
        m.write("wDBSweepMove", args.first & 0xFF)
        m.write("wDBSweepMove", args.first >> 8, 1)
        m.write("wDBSweepEnd", last & 0xFF)
        m.write("wDBSweepEnd", last >> 8, 1)

    bank, addr = h.sym["DB_TurnLoop"]
    h.pb.hook_register(bank, addr, arm, None)

    state = {"base": None, "results": [], "done": False, "count": 0, "since": 0}

    def on_check(_):
        combo = m.read("wDBSweepCombo")
        if combo == 0xFF:
            state["base"] = snapshot(h)
            return
        if combo == 0xFE:
            state["done"] = True
            return
        move = m.read("wDBSweepMove") | (m.read("wDBSweepMove", 1) << 8)
        name = con.moves_by_index.get(move, f"MOVE_{move}")
        d = diff(state["base"], snapshot(h))
        user = COMBOS[combo].split(">")[0]
        if name in ("TRANSFORM", "SUBSTITUTE") and d == [x for x in d if x.startswith(user + " pic")]:
            d = []  # the user's pic is meant to change
        if name in ("BATON_PASS", "TELEPORT") and all(x.startswith(("tilemap", "bgmap0")) for x in d):
            d = []  # the user leaves the field; the switch redraws it
        state["results"].append((move, name, COMBOS[combo], d, state["since"]))
        state["count"] += 1
        state["since"] = 0

    bank, addr = h.sym["DB_DebugSweepCheck.hook"]
    h.pb.hook_register(bank, addr, on_check, None)

    hung = None
    while not state["done"]:
        h.pb.button("a", 2)
        h.tick(8)
        state["since"] += 8
        if state["since"] > 60 * 60 * (3 if state["base"] is None else 1):  # a minute of game time without a checkpoint
            move = m.read("wDBSweepMove") | (m.read("wDBSweepMove", 1) << 8)
            hung = (move, con.moves_by_index.get(move, f"MOVE_{move}"))
            break
        if h.state() == 0xFF:
            hung = ("crash", h.state())
            break

    bad = [r for r in state["results"] if r[3]]
    with open(args.report, "w") as f:
        f.write(f"{state['count']} animations played, {len(bad)} left a difference\n")
        if hung:
            f.write(f"HUNG/CRASHED at {hung}\n")
        for move, name, combo, d, frames in bad:
            f.write(f"{move:3} {name:16} {combo}: {'; '.join(d)}\n")
    print(open(args.report).read()[:3000])
    sys.exit(1 if bad or hung else 0)


if __name__ == "__main__":
    main()
