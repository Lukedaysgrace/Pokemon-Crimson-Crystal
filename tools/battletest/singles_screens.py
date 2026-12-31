#!/usr/bin/env python3
"""Is the field of a single battle still right after everything that changes it?

Random battles through the real menus. Before every action the player opens
and closes a full-screen menu (party, summary or bag), which draws the field
anew: nothing may look different from what the turns before had left there.
Sprites (weather, cursors) are not compared.

    python3 tools/battletest/singles_screens.py [--count N] [--first N] [--seed S] [--shots DIR]
"""
import argparse
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import numpy as np
from PIL import Image
from doubles import DoublesHarness
from doubles_redraw import random_tests
from ui_checks import tile_text

ROWS = 12 # above the text box


class Screens:
    def __init__(self, h, shots):
        self.h, self.shots, self.over, self.on = h, shots, False, False
        self.opened = set()
        def hook(label, function):
            bank, addr = h.sym[label]
            h.pb.hook_register(bank, addr, function, label)
        hook("PrintWinLossText", lambda _: setattr(self, "over", True))
        for label in ("BattleMenu_PKMN", "BattleStatsScreenInit", "BattleMenu_Pack"):
            hook(label, self.opened.add)

    def field(self):
        """The background as shown: (picture, tiles as pixels with their palettes)."""
        m = self.h.pb.memory
        lcdc = m[0xFF40]
        base = 0x9C00 if lcdc & 8 else 0x9800
        pals = self.h.battle.mem.read_bytes("wBGPals2", 64)
        cells = []
        for y in range(ROWS):
            for x in range(20):
                at = base + y * 32 + x
                tile, attr = m[0, at], m[1, at]
                addr = 0x8000 + tile * 16 if lcdc & 16 or tile >= 128 else 0x9000 + tile * 16
                data = np.frombuffer(bytes(m[attr >> 3 & 1, addr:addr + 16]), np.uint8).reshape(8, 2)
                bits = np.unpackbits(data[:, :1], axis=1) + 2 * np.unpackbits(data[:, 1:], axis=1)
                if attr & 0x20:
                    bits = bits[:, ::-1]
                if attr & 0x40:
                    bits = bits[::-1]
                p = pals[(attr & 7) * 8:(attr & 7) * 8 + 8]
                colors = np.array([p[i * 2] | p[i * 2 + 1] << 8 for i in range(4)])
                cells.append(colors[bits])
        return cells

    def ready(self):
        return "FIGHT" in tile_text(self.h)

    def settle(self):
        """Wait until the menu is there and the field stands still."""
        h, last = self.h, None
        for _ in range(60):
            h.tick(20)
            now = b"".join(c.tobytes() for c in self.field())
            if self.ready() and now == last:
                return True
            last = now
        return False

    def press(self, button, frames):
        self.h.press(button, hold=5, wait=frames)

    def menu(self, which):
        """Open a menu from FIGHT and close it. False if it isn't there."""
        self.opened.clear()
        self.press("up", 10); self.press("left", 10)
        self.press("right" if which != "pack" else "down", 15)
        self.press("a", 140)
        if which == "summary":
            self.press("down", 20)
            self.press("a", 40); self.press("down", 20); self.press("a", 200)
            self.press("right", 60)
        for _ in range(12):
            self.press("b", 60)
            if self.ready():
                break
        self.press("up", 10); self.press("left", 10)
        return self.opened and self.ready()

    def shoot(self):
        self.h.pb.tick(1, True)
        return self.h.pb.screen.image.convert("RGB").copy()

    def play(self, test, seed, turns=8):
        h, m = self.h, self.h.battle.mem
        r = random.Random(f"screens {seed}")
        h.load_fixture()
        m.write("wOptions", m.read("wOptions") & 0x7F | (0x80 if r.random() < .3 else 0))
        h.write_request(test)
        m.write("wDebugBattleFlags", 0) # hand mode
        self.over = False
        problems, looks = [], 0
        for turn in range(turns):
            for n in range(6000): # play on until the menu comes back
                if self.over or turn and not m.read("wBattleMode"):
                    return looks, problems
                if h.state() == 0xFF:
                    return looks, problems + ["crash"]
                if self.ready():
                    break
                h.press(r.choices(("a", "b", "down"), (6, 1, 1))[0], hold=3, wait=r.choice((4, 8, 12)))
            else:
                return looks, problems + [f"no menu any more on turn {turn}: {h.where(20)}"]
            if not self.settle():
                continue
            before, shot = self.field(), self.shoot()
            which = r.choice(("party", "summary", "pack"))
            if self.menu(which) and self.settle():
                looks += 1
                after = self.field()
                bad = [(i % 20, i // 20) for i, (a, b) in enumerate(zip(before, after)) if (a != b).any()]
                if bad:
                    problems.append(f"turn {turn}, {which}: {len(bad)} cells, {bad[:5]}")
                    if self.shots:
                        Path(self.shots).mkdir(parents=True, exist_ok=True)
                        both = Image.new("RGB", (330, 144))
                        both.paste(shot, (0, 0)); both.paste(self.shoot(), (170, 0))
                        both.resize((990, 432)).save(Path(self.shots) / f"{seed}-{turn}.png")
            # the move, or now and then another mon
            if r.random() < .15:
                self.press("right", 15); self.press("a", 140)
                self.press("down", 20); self.press("a", 40); self.press("a", 40)
            else:
                self.press("a", 40)
                for _ in range(r.randrange(4)):
                    self.press("down", 10)
                self.press("a", 40)
        return looks, problems


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--count", type=int, default=20)
    ap.add_argument("--first", type=int, default=0)
    ap.add_argument("--seed", default="1")
    ap.add_argument("--shots")
    args = ap.parse_args()
    h = DoublesHarness(instant_text=True)
    h.ensure_fixture()
    screens = Screens(h, args.shots)
    failed = 0
    tests = list(random_tests(h.con, f"singles {args.seed}", args.first + args.count))[args.first:]
    for i, test in enumerate(tests, args.first):
        looks, problems = screens.play(test, f"{args.seed}-{i}")
        failed += bool(problems)
        print("FAIL" if problems else "ok  ", f"{args.seed}-{i}", f"{looks} looks", "/".join(
            test[s]["species"] for s in ("player", "enemy")), flush=True)
        for p in problems[:6]:
            print("      ", p[:300], flush=True)
    print(f"{args.count - failed} passed, {failed} failed")
    return bool(failed)


if __name__ == "__main__":
    sys.exit(main())
