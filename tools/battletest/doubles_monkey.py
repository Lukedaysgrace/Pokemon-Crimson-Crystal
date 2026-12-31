#!/usr/bin/env python3
"""Random buttons in double battles, through the real menus.

FIGHT, targets, PKMN, summaries, the bag with one of everything a battle can
use, RUN and lots of B. Before every turn the working state has to agree with
the parties, and the screen with a full redraw (doubles_redraw.py).

    python3 tools/battletest/doubles_monkey.py [--count N] [--seed S] [--grow] [--tag] [--shots DIR]
"""
import argparse
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from doubles import DBB, DEBUG_FLAG_DOUBLE, DoublesHarness, MON_ITEM, POSITIONS, Position
from doubles_redraw import RedrawCheck, random_tests

ITEMS = """POTION SUPER_POTION HYPER_POTION MAX_POTION FULL_RESTORE FULL_HEAL ANTIDOTE BURN_HEAL
ICE_HEAL AWAKENING PARLYZ_HEAL REVIVE MAX_REVIVE REVIVAL_HERB ENERGY_ROOT HEAL_POWDER ETHER
MAX_ETHER ELIXER MAX_ELIXER X_ATTACK X_DEFEND X_SPEED X_SPECIAL X_ACCURACY DIRE_HIT GUARD_SPEC
BITTER_BERRY MIRACLEBERRY GOLD_BERRY MYSTERYBERRY POKE_DOLL SACRED_ASH LEFTOVERS""".split()
SUBSTATUS5, TRANSFORMED = DBB["SUBSTATUS"] + 4, 3


class Monkey:
    def __init__(self, h, shots):
        self.h, self.m = h, h.battle.mem
        self.redraw = RedrawCheck(h, shots)
        self.redraw.name = None
        self.problems, self.turns, self.on = [], 0, False
        self.log = []
        bank, addr = h.sym["DB_StartOfTurn"]
        h.pb.hook_register(bank, addr, self.start_of_turn, None)
        # (the tester's trainer has no speech for a won or lost battle: stop there)
        bank, addr = h.sym["PrintWinLossText"]
        h.pb.hook_register(bank, addr, lambda _: setattr(self, "over", True), None)
        for label in ("BattleMenu_Fight", "BattleMenu_PKMN", "BattleMenu_Pack", "BattleMenu_Run",
                      "DB_TargetSelectUI", "BattleStatsScreenInit", "DB_AfterBagItem", "DB_RecordPlayerSwitch",
                      "DB_PlayerPickReplacement"):
            if label in h.sym.by_name:
                bank, addr = h.sym[label]
                h.pb.hook_register(bank, addr, lambda name: self.on and self.log.append(name), label)

    def bag(self):
        rows = bytearray()
        for name in ITEMS:
            index = self.h.con.item_id(name)
            rows += bytes((index >> 8, index & 255, 30))
        self.m.write("wNumItems", len(ITEMS))
        self.m.write_bytes("wItems", bytes(rows) + b"\\xff")

    def start_of_turn(self, _):
        if not self.on:
            return
        self.turns += 1
        self.log.append(f'turn {self.turns}')
        m = self.m
        if m.read("wDBMirror"):
            self.problems.append("mirrored pair at the start of a turn")
            return
        held = {}
        for name, pos in POSITIONS.items():
            p = Position(self.h, pos)
            if not p.active:
                continue
            side = "wPartyMon" if pos % 2 == 0 else "wOTPartyMon"
            slot = p.party_index
            where = f"turn {self.turns} {name} (slot {slot})"
            if held.setdefault((pos % 2, slot), name) != name:
                self.problems.append(f"{where}: also at {held[pos % 2, slot]}")
            party = f"{side}{slot + 1}"
            hp = m.read_u16_be(party + "HP")
            loaded = pos in (m.read("wDBLoadedPlayer"), m.read("wDBLoadedEnemy"))
            if not 0 < p.hp <= p.maxhp:
                self.problems.append(f"{where}: HP {p.hp}/{p.maxhp}")
            if loaded:
                continue # its block may be behind; the redraw stores it
            if hp != p.hp:
                self.problems.append(f"{where}: HP {p.hp}, party {hp}")
            if m.read(party + "Status") != p.status:
                self.problems.append(f"{where}: status {p.status:02x}, party {m.read(party + 'Status'):02x}")
            if m.read(party + "Item") != p.item:
                self.problems.append(f"{where}: item {p.item:02x}, party {m.read(party + 'Item'):02x}")
            if not p._byte(SUBSTATUS5) >> TRANSFORMED & 1:
                if [m.read(party + "PP", i) & 63 for i in range(4)] != p.pp:
                    self.problems.append(f"{where}: PP {p.pp}, party {[m.read(party + 'PP', i) & 63 for i in range(4)]}")

    def play(self, test, seed, minutes=8):
        h, m = self.h, self.m
        r = random.Random(f"monkey {seed}")
        self.on, self.over, self.problems, self.turns, self.log = False, False, [], 0, []
        h.load_fixture()
        m.write("wOptions", m.read("wOptions") & 0x7F if r.random() < .4 else m.read("wOptions") | 0x80)
        self.bag()
        self.redraw.findings, self.redraw.before = [], None
        self.redraw.name = test["name"]
        h.write_request(test)
        m.write("wDebugBattleFlags", DEBUG_FLAG_DOUBLE) # hand mode
        self.on = True
        frames = quiet = last = 0
        ended = False
        while frames < 60 * 60 * minutes:
            if self.over or self.turns and not m.read("wBattleMode"):
                ended = True
                break
            if h.state() == 0xFF:
                self.problems.append("crash")
                break
            # (a forced replacement only ends on the right row, so wander more in lists)
            in_list = self.log and self.log[-1] in ("DB_PlayerPickReplacement", "BattleMenu_PKMN", "BattleMenu_Pack")
            b = r.choices(("a", "b", "up", "down", "left", "right", "select", "start"),
                          (24, 10, 20, 34, 5, 6, 1, 0) if in_list else (50, 12, 8, 13, 7, 8, 1, 1))[0]
            h.pb.button(b, 3)
            n = r.choice((4, 6, 8, 12, 20))
            h.tick(n)
            frames += n
            quiet = quiet + n if len(self.log) == last else 0
            last = len(self.log)
            if quiet > 60 * 60 * 3:
                self.problems.append(f"no menu or new turn for three minutes: {h.where(20)}")
                break
        self.on, self.redraw.name = False, None
        problems = list(dict.fromkeys(self.problems)) + h.text_overflows
        problems += [f"screen before turn {t + 1}: {'; '.join(p)}" for t, p in
                     ((i, p) for i, (_, p) in enumerate(self.redraw.findings))]
        return ended, problems


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--count", type=int, default=20)
    ap.add_argument("--first", type=int, default=0)
    ap.add_argument("--seed", default="1")
    ap.add_argument("--shots")
    ap.add_argument("--grow", action="store_true", help="weak foes: levels, new moves, evolutions")
    ap.add_argument("--tag", action="store_true", help="with a partner trainer")
    ap.add_argument("--log", action="store_true", help="the menus opened in a failed battle")
    args = ap.parse_args()
    h = DoublesHarness(instant_text=True)
    h.ensure_fixture()
    monkey = Monkey(h, args.shots)
    failed = 0
    tests = list(random_tests(h.con, f"m{args.seed}", args.first + args.count, args.grow, args.tag))[args.first:]
    for i, test in enumerate(tests, args.first):
        ended, problems = monkey.play(test, f"{args.seed}-{i}")
        failed += bool(problems)
        print("FAIL" if problems else "ok  ", test["name"], f"{monkey.turns} turns", "over" if ended else "",
              {k: monkey.log.count(k) for k in dict.fromkeys(monkey.log) if not k.startswith("turn")}, flush=True)
        for p in problems[:8]:
            print("      ", p[:300], flush=True)
        if problems and args.log:
            print("      ", " ".join(monkey.log))
    print(f"{args.count - failed} passed, {failed} failed")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
