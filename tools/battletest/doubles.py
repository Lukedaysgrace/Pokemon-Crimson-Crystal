#!/usr/bin/env python3
"""Double battle test driver (docs/double-battles.md).

Usage:
    python3 tools/battletest/doubles.py [-k filter] [--shots DIR] [file.yaml ...]

Boots pokecrystal_debug.gbc through the regular battle tester (runner.py),
requests a double battle, and checks each position's state from the battler
blocks (wDBBattlers). Positions: pl (player left, 0), el (enemy left, 1),
pr (player right, 2), er (enemy right, 3).

Test spec keys, beyond the singles ones (player/player2/enemy/enemy2...):
    player3, player4, enemy3, enemy4   extra party members (reserves)
    move_script2                       moves for the right-hand player mon
    target_script, target_script2      per turn: el / er / pl / pr / default
Assertions see pl, el, pr, er (hp, maxhp, status, species, active,
stat_levels, ...), plus wram(), text_seen(), textbox_seen() as in runner.py.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import yaml
from runner import Harness
from symbols import STATE_WAIT, STATE_DONE, STATE_ERROR

ROOT = Path(__file__).resolve().parents[2]
POSITIONS = {"pl": 0, "el": 1, "pr": 2, "er": 3}
DEBUG_FLAG_AUTO = 1
DEBUG_FLAG_DOUBLE = 2

SIZE_CONSTANTS = {
    "DB_BATTLE_STRUCT_LENGTH": 34, "MON_NAME_LENGTH": 11, "MOVE_LENGTH": 8,
    "NUM_BATTLE_STATS * 2": 10, "NUM_LEVEL_STATS": 8, "NUM_MOVES": 4,
}


def block_layout():
    """DBB_* offsets, parsed from data/battle/double_battler_vars.asm."""
    text = (ROOT / "data/battle/double_battler_vars.asm").read_text()
    offsets, offset = {}, 0
    for kind, args in re.findall(r"^\t(dbvar[pe]?|dbbit) (.+)$", text, re.M):
        parts = [p.strip() for p in args.split(";")[0].split(",")]
        name = parts[0]
        size = 1 if kind == "dbbit" else parts[-1]
        size = SIZE_CONSTANTS.get(size, size)
        offsets[name] = offset
        offset += int(size)
    block = int(re.search(r"DB_BATTLER_BLOCK_SIZE EQU (\d+)",
                          (ROOT / "constants/double_battle_constants.asm").read_text())[1])
    return offsets, block


DBB, BLOCK_SIZE = block_layout()
MON_HP, MON_MAXHP, MON_STATUS, MON_LEVEL, MON_ITEM = 18, 20, 16, 13, 1
MON_PP = 8  # MON_PP within the block's battle_struct
MON_TYPE1 = 32  # DB_MON_TYPE1 (constants/double_battle_constants.asm)


class Position:
    def __init__(self, harness, pos):
        self.h, self.pos = harness, pos
        self.mem = harness.battle.mem
        self.con = harness.battle.con

    def _byte(self, offset):
        return self.mem.read("wDBBattlers", self.pos * BLOCK_SIZE + offset)

    def _u16(self, offset):
        return self._byte(offset) << 8 | self._byte(offset + 1)

    @property
    def active(self):
        return bool(self.mem.read("wDBActive", self.pos))

    @property
    def hp(self):
        return self._u16(DBB["MON"] + MON_HP)

    @property
    def maxhp(self):
        return self._u16(DBB["MON"] + MON_MAXHP)

    @property
    def status(self):
        return self._byte(DBB["MON"] + MON_STATUS)

    @property
    def last_move(self):
        """Name of the move this battler last used (its LAST_MOVE var)."""
        rid = self._byte(DBB["LAST_MOVE"])
        if not rid:
            return None
        return self.con.moves_by_index.get(self.mem.move_index_of(rid), f"MOVE_{rid}")

    @property
    def moves(self):
        """Runtime move ids of the four move slots."""
        return [self._byte(DBB["MON"] + 2 + i) for i in range(4)]

    @property
    def item(self):
        return self._byte(DBB["MON"] + MON_ITEM)

    @property
    def pp(self):
        return [self._byte(DBB["MON"] + MON_PP + i) & 0x3F for i in range(4)]

    @property
    def type1(self):
        return self._byte(DBB["MON"] + MON_TYPE1)

    @property
    def type2(self):
        return self._byte(DBB["MON"] + MON_TYPE1 + 1)

    @property
    def level(self):
        return self._byte(DBB["MON"] + MON_LEVEL)

    @property
    def species(self):
        runtime = self._byte(DBB["MON"])
        index = self.mem.species_index_of(runtime)
        return self.con.species_by_index.get(index, f"SPECIES_{index}") if hasattr(
            self.con, "species_by_index") else index

    @property
    def party_index(self):
        return self._byte(DBB["PARTY_INDEX"])

    @property
    def stat_levels(self):
        return [self._byte(DBB["STAT_LEVELS"] + i) - 7 for i in range(7)]

    @property
    def substatus(self):
        return [self._byte(DBB["SUBSTATUS"] + i) for i in range(5)]

    @property
    def ability(self):
        return self._byte(DBB["ABILITY"])

    def __repr__(self):
        return (f"<{list(POSITIONS)[self.pos]} active={self.active} hp={self.hp}/{self.maxhp} "
                f"status={self.status:#x} stages={self.stat_levels}>")


def target_byte(value):
    if value in (None, 0, "default"):
        return 0
    return POSITIONS[value] + 1


class DoublesHarness(Harness):
    def write_request(self, test):
        from state import Request, encode_action
        Request(self.battle).write(test)  # arms wDebugMagic; nothing runs until we tick
        m = self.battle.mem
        m.write("wDebugBattleFlags", DEBUG_FLAG_AUTO | DEBUG_FLAG_DOUBLE)
        req = Request(self.battle)
        for key, sym in (("player3", "wDebugPlayer3"), ("player4", "wDebugPlayer4"),
                         ("enemy3", "wDebugEnemy3"), ("enemy4", "wDebugEnemy4")):
            m.write_bytes(sym, req._side_bytes(test.get(key)))
        tag = test.get("tag")  # [CLASS, id]: a tag battle partner
        if tag:
            m.write("wDBTagTrainerClass", self.con.trainer_classes[tag[0]])
            m.write("wDBTagTrainerID", int(tag[1]))
        script2 = test.get("move_script2") or []
        for i in range(8):
            m.write("wDebugMoveScript2", encode_action(script2[i] if i < len(script2) else 0), i)
        for key, sym in (("target_script", "wDebugTargetScript"),
                         ("target_script2", "wDebugTargetScript2")):
            script = test.get(key) or []
            for i in range(8):
                m.write(sym, target_byte(script[i] if i < len(script) else None), i)

    def run_double(self, test):
        self.load_fixture()
        self.write_request(test)
        frames = 0
        while frames < 60 * 60 * 6:
            st = self.state()
            if st in (STATE_WAIT, STATE_DONE, STATE_ERROR):
                return st
            self.pb.button("a", 2)
            self.tick(4)
            frames += 4
        return None

    def env(self):
        b = self.battle
        env = {name: Position(self, pos) for name, pos in POSITIONS.items()}
        env.update({
            "wram": lambda name, offset=0: b.mem.read(name, offset),
            "text_seen": b.text_seen,
            "textbox_seen": lambda label: any(c == label or c.startswith(label + "+")
                                             for c in b.textbox_contexts),
            "turns_done": b.turns_done,
            "species": lambda p: p.species,
            "abs": abs, "min": min, "max": max, "sorted": sorted,
        })
        return env


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("files", nargs="*")
    ap.add_argument("-k", dest="filt")
    ap.add_argument("--shots", help="save a screenshot per test here")
    args = ap.parse_args()
    files = [Path(f) for f in args.files] or sorted(
        (Path(__file__).parent / "doubles_tests").glob("*.yaml"))
    h = DoublesHarness(instant_text=True)
    h.ensure_fixture()
    passed = failed = 0
    for f in files:
        for test in yaml.safe_load(f.read_text()):
            if args.filt and args.filt.lower() not in test["name"].lower():
                continue
            st = h.run_double(test)
            env = h.env()
            problems = list(h.text_overflows) # text drawn outside the textbox, as in runner.py
            if st != STATE_WAIT and not test.get("expect_end"):
                problems.append(f"state={st} ({h.where(40)})")
            for expr in test.get("assert", []):
                try:
                    if not eval(expr, {"__builtins__": {}}, env):
                        problems.append(expr)
                except Exception as e:
                    problems.append(f"{expr} [{e!r}]")
            if args.shots:
                Path(args.shots).mkdir(parents=True, exist_ok=True)
                h.pb.tick(1, True)
                safe = re.sub(r"[^A-Za-z0-9_.-]+", "_", test["name"])
                h.pb.screen.image.save(Path(args.shots) / f"{safe}.png")
            if problems:
                failed += 1
                print(f"FAIL {test['name']}")
                for p in problems:
                    print(f"     {p}")
                print("     " + " ".join(repr(env[k]) for k in POSITIONS))
            else:
                passed += 1
                print(f"ok   {test['name']}")
    print(f"{passed} passed, {failed} failed")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
