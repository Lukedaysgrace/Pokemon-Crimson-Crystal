#!/usr/bin/env python3
"""Is the doubles screen what a full redraw would draw?

Plays double battles with animations on. Before every turn the debug ROM stops
before and after DB_GfxRedrawField (DB_DebugRedrawCheck in
engine/battle/double_battle_turn.asm), and the two pictures have to match:
the screen itself, tile map, attributes, palettes and the pics in VRAM. A
difference is something an animation, a banner, a switch or a status left.

    python3 tools/battletest/doubles_redraw.py [-k filter] [--shots DIR] [file.yaml ...]
    python3 tools/battletest/doubles_redraw.py --random 200 --seed 1
"""
import argparse
import random
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import yaml
from anim_sweep import snapshot, diff
from doubles import DoublesHarness

HOOKS = ("DB_DebugRedrawCheck.before", "DB_DebugRedrawCheck.after")


BLANKS = {(0x7F, 0), (0x7F, 1), (0xA9, 1)}


def compare(a, b):
    """diff(), without the cells that are blank both times (an empty or hidden
    spot may keep the attributes of its last Pokemon)."""
    a, b = dict(a), dict(b)
    for tiles, attrs in (("tilemap", "attrmap"), ("bgmap0", "bgmap1")):
        ta, aa, tb, ab = (bytearray(x) for x in (a[tiles], a[attrs], b[tiles], b[attrs]))
        for i in range(len(ta)):
            if {(ta[i], aa[i] >> 3 & 1), (tb[i], ab[i] >> 3 & 1)} <= BLANKS or i >= 13 * 20:
                tb[i], ab[i] = ta[i], aa[i]
        b[tiles], b[attrs] = bytes(tb), bytes(ab)
    return diff(a, b)


class RedrawCheck:
    def __init__(self, h, shots=None):
        self.h, self.shots = h, shots
        self.findings, self.before, self.name = [], None, None
        self.stop = None
        for label in HOOKS:
            bank, addr = h.sym[label]
            h.pb.hook_register(bank, addr, self._stopped, label)
        bank, addr = h.sym["DB_TurnLoop"]
        h.pb.hook_register(bank, addr, lambda _: h.battle.mem.write("wDBSweepActive", 2), None)

    def _stopped(self, label):
        if self.name is None:
            return
        snap = snapshot(self.h)
        snap["image"] = self.h.pb.screen.image.convert("RGB").copy()
        turn = self.h.battle.turns_done
        if label.endswith("before"):
            self.before = snap
            return
        problems = compare(self.before, snap)
        # (the text box still shows the last message; only the field counts)
        box = (0, 0, 160, 104)
        a, b = self.before["image"].crop(box), snap["image"].crop(box)
        if a.tobytes() != b.tobytes():
            p, q = a.tobytes(), b.tobytes()
            px = [(i % 160, i // 160) for i in range(160 * 104) if p[i * 3:i * 3 + 3] != q[i * 3:i * 3 + 3]]
            problems.append(f"picture: {len(px)} pixels from {px[0]} to {px[-1]}")
            if self.shots:
                from PIL import Image
                both = Image.new("RGB", (330, 144))
                both.paste(self.before["image"], (0, 0))
                both.paste(snap["image"], (170, 0))
                Path(self.shots).mkdir(parents=True, exist_ok=True)
                safe = "".join(c if c.isalnum() else "_" for c in self.name)[:60]
                both.resize((990, 432)).save(Path(self.shots) / f"{safe}-{turn}.png")
        if problems:
            self.findings.append((turn, problems))

    def run(self, test):
        h = self.h
        h.load_fixture()
        m = h.battle.mem
        m.write("wOptions", m.read("wOptions") & 0x7F)  # battle scene on
        self.findings, self.before = [], None
        h.write_request(test)
        self.name = test["name"]
        frames, state = 0, None
        while frames < 60 * 60 * 6:
            state = h.state()
            if state in (4, 5, 0xFF):
                break
            h.pb.button("a", 2)
            h.tick(4)
            frames += 4
        self.name = None
        return state, list(self.findings)


def held_items():
    text = (Path(__file__).resolve().parents[2] / "data/items/attributes.asm").read_text()
    found = re.findall(r"^; (\w+)\n\titem_attribute \w+, (HELD_\w+)", text, re.M)
    return [name for name, effect in found if effect != "HELD_NONE" and name != "UNUSED"]


def random_tests(con, seed, count, grow=False, tag=False):
    """Any Pokemon, moves, abilities and items; the first turns of a battle."""
    skip = {"NO_MOVE", "SKETCH"}
    moves = [m for i, m in con.moves_by_index.items() if 0 < i <= con.num_attacks
             and m not in skip and not m.startswith("RETIRED")]
    species = [s for s in con.species_abilities if s in con.species]
    abilities = [a for a in con.abilities_by_id.values() if a not in ("NO_ABILITY", "NUM_ABILITIES")]
    items = held_items()
    for n in range(count):
        r = random.Random(f"{seed}-{n}")

        def mon(slot):
            m = dict(species=r.choice(species), level=r.randint(40, 80), dvs=r.randrange(65536),
                     item=r.choice(items) if r.random() < .5 else None,
                     moves=r.sample(moves, 4 if slot < 2 else 2))
            if slot < 2:
                m["ability"] = r.choice(abilities)
                m["status_byte"] = r.choice([0, 0, 0, 8, 16, 32, 64])
            return {k: v for k, v in m.items() if v is not None}
        t = dict(name=f"random {seed}-{n}", rng="seeded", rng_value=r.randint(1, 250), turns=5)
        for side in ("player", "enemy"):
            for i in range(4):
                t[side + (str(i + 1) if i else "")] = mon(i)
        for k in ("move_script", "move_script2"):
            t[k] = [r.randint(1, 4) if r.random() > .15 else f"switch:{3 if k == 'move_script' else 4}"
                    for _ in range(5)]
        t["target_script"] = [r.choice(["el", "er", "pr"]) for _ in range(5)]
        t["target_script2"] = [r.choice(["el", "er", "pl"]) for _ in range(5)]
        if grow: # a level for every foe that faints
            for i in ("", "2", "3", "4"):
                t["player" + i]["level"] = r.randint(8, 30)
                t["enemy" + i].update(level=r.randint(25, 60), hp=1)
        if tag:
            t["tag"] = [r.choice(("YOUNGSTER", "LASS", "BUG_CATCHER")), r.randint(1, 3)]
        yield t


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("paths", nargs="*")
    ap.add_argument("-k", dest="keyword")
    ap.add_argument("--shots")
    ap.add_argument("--random", type=int, default=0)
    ap.add_argument("--first", type=int, default=0)
    ap.add_argument("--seed", type=int, default=1)
    args = ap.parse_args()
    h = DoublesHarness(instant_text=True, short_delays=False)
    h.ensure_fixture()
    check = RedrawCheck(h, args.shots)
    if args.random:
        tests = list(random_tests(h.con, args.seed, args.first + args.random))[args.first:]
    else:
        paths = [Path(p) for p in args.paths] or sorted((Path(__file__).parent / "doubles_tests").glob("*.yaml"))
        tests = [t for p in paths for t in yaml.safe_load(p.read_text())]
    failed = total = 0
    for test in tests:
        if args.keyword and args.keyword.lower() not in test["name"].lower():
            continue
        total += 1
        state, findings = check.run(test)
        ok = not findings and state in (4, 5)
        failed += not ok
        print("ok  " if ok else "FAIL", test["name"], "" if state in (4, 5) else f"state={state} {h.where(30)}", flush=True)
        for turn, problems in findings:
            print(f"       before turn {turn + 1}: {'; '.join(problems)}", flush=True)
    print(f"{total - failed} passed, {failed} failed")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
