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


# Bank 1 tiles the doubles screen may show (DB layout): HP fills, HUD text
# and blank, the two right-hand pics, the ability banner and the prompt.
def bank1_ok(t):
    return 0x80 <= t <= 0xA9 or t >= 0xAB or t <= 0x4D


PIC_RECTS = {  # position -> (x, y, w, h, first tile, bank)
    "P-L": (0, 7, 6, 6, 0x31, 0), "E-L": (6, 0, 7, 7, 0x00, 0),
    "P-R": (6, 7, 6, 6, 0xAB, 1), "E-R": (13, 0, 7, 7, 0xCF, 1),
}
PAL_OF = {"P-L": 0, "E-L": 1, "P-R": 6, "E-R": 5}


def read_map(pb):
    tiles = [pb.memory[0, 0x9800 + r * 32 + c] for r in range(13) for c in range(20)]
    attrs = [pb.memory[1, 0x9800 + r * 32 + c] for r in range(13) for c in range(20)]
    return tiles, attrs


def frame_problems(base_tiles, base_attrs, tiles, attrs, pals, base_pals, combo):
    """Cells of the field (rows 0-12) that are neither as before, blank, nor
    a tile of that cell's own pic; and palettes of Pokemon not in the move
    changing on their own."""
    user, target = COMBOS[combo].split(">")
    out = []
    for i in range(13 * 20):
        t, a = tiles[i], attrs[i]
        bank = (a >> 3) & 1
        if (t, a) == (base_tiles[i], base_attrs[i]):
            continue
        if bank == 0 and t == 0x7F or bank == 1 and t == 0xA9:
            continue  # blank
        x, y = i % 20, i // 20
        own = False
        for pos, (px, py, w, h, first, pbank) in PIC_RECTS.items():
            if px <= x < px + w and py <= y < py + h:
                # a pic tile of this slot (possibly moved within it)
                own = bank == pbank and first <= t < first + w * h
        if own:
            continue
        if bank == 1 and not bank1_ok(t):
            out.append(f"bad bank-1 tile {t:02x} at ({x},{y}) was {base_tiles[i]:02x}/{base_attrs[i]:02x} now attr {a:02x}")
        elif base_tiles[i] == t and (base_attrs[i] >> 3 & 1) != bank:
            out.append(f"wrong VRAM bank at ({x},{y})")
        elif base_tiles[i] != t:
            out.append(f"stray tile {t:02x}/{a:02x} at ({x},{y})")
    involved = {PAL_OF[user], PAL_OF[target]}
    changed = {p for p in range(8) if pals[p * 8:p * 8 + 8] != base_pals[p * 8:p * 8 + 8]}
    others = {p for p in changed if p in (0, 1, 5, 6) and p not in involved}
    if others and not (changed & involved):
        out.append(f"palette {sorted(others)} changed without the user/target's")
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--from", dest="first", type=int, default=1)
    ap.add_argument("--to", dest="last", type=int, default=0)
    ap.add_argument("--shots", help="save a mid-animation frame per animation here")
    ap.add_argument("--report", default="anim_sweep_report.txt")
    ap.add_argument("--frames", action="store_true",
                    help="also check every frame while an animation plays")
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
        playing["on"] = False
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

    playing = {"on": False, "combo": 0}
    frame_bad = {}

    def on_play(_):
        if state["base"] is None:
            return
        playing["on"] = True
        playing["combo"] = (len(state["results"])) % len(COMBOS)
        tiles, attrs = read_map(h.pb)
        playing["base"] = (tiles, attrs, bytes(m.read_bytes("wBGPals2", 64)))

    if args.frames:
        b, a = h.sym["PlayBattleAnim"]
        h.pb.hook_register(b, a, on_play, None)

    hung = None
    while not state["done"]:
        h.pb.button("a", 2)
        if args.frames and playing["on"]:
            for _ in range(8):
                h.pb.tick(1, False)
                if not playing["on"]:
                    break
                tiles, attrs = read_map(h.pb)
                pals = bytes(m.read_bytes("wBGPals2", 64))
                bt, ba, bp = playing["base"]
                probs = frame_problems(bt, ba, tiles, attrs, pals, bp, playing["combo"])
                # The palette buffer can be caught mid-copy; hardware only
                # takes it once complete, so a palette finding must hold for
                # two frames in a row.
                pal_now = {q for q in probs if q.startswith("palette")}
                probs = [q for q in probs if not q.startswith("palette")] + \
                    sorted(pal_now & playing.get("pal_prev", set()))
                playing["pal_prev"] = pal_now
                if probs:
                    move = m.read("wDBSweepMove") | (m.read("wDBSweepMove", 1) << 8)
                    key = (move, COMBOS[playing["combo"]])
                    frame_bad.setdefault(key, set()).update(probs[:3])
        else:
            h.tick(8)
        state["since"] += 8
        if state["since"] > 60 * 60 * (3 if state["base"] is None else 1):  # a minute of game time without a checkpoint
            move = m.read("wDBSweepMove") | (m.read("wDBSweepMove", 1) << 8)
            hung = (move, con.moves_by_index.get(move, f"MOVE_{move}"))
            break
        if h.state() == 0xFF:
            hung = ("crash", h.state())
            break

    for (move, combo), probs in frame_bad.items():
        name = con.moves_by_index.get(move, f"MOVE_{move}")
        state["results"].append((move, name, combo, ["during: " + "; ".join(sorted(probs)[:4])], 0))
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
