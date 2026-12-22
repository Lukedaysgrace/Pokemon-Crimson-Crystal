#!/usr/bin/env python3
"""Frame-by-frame screen check for double battles (docs/double-battles.md).

Runs double battle tests (the doubles.py YAML format) with real text speed
and checks every frame of VRAM while the doubles screen is up:

  mixed     a cell shows a (tile, VRAM bank) pair that neither the current
            wTileMap/wAttrMap nor any of the last frames held: a tile drawn
            from the wrong bank (wrong letters, pieces of another pic) or a
            half-sent screen. Frames where every palette is one colour
            (screen blanked) are skipped; blank $7f counts as blank in
            either bank.
  layout    inside a pic rectangle, a font glyph (bank 0 $80+) or a HUD
            tile (bank 1 $80-$a8): the attribute map itself is wrong.
            Skipped for a test with `boxes_over_field: true`.

Usage:
    python3 tools/battletest/doubles_frames.py [-k filter] [file.yaml ...]
"""
import argparse
import sys
from collections import deque
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import yaml
from doubles import DoublesHarness

ROOT = Path(__file__).resolve().parents[2]
PIC_RECTS = [(0, 7, 6, 6), (6, 0, 7, 7), (6, 7, 6, 6), (13, 0, 7, 7)]
BLANKS = {(0x7F, 0), (0x7F, 1), (0xA9, 1)}


class ScreenMonitor:
    def __init__(self, h, history=12):
        self.h = h
        self.m = h.battle.mem
        self.tm = h.sym["wTileMap"][1]
        self.am = h.sym["wAttrMap"][1]
        self.hist = deque(maxlen=history)
        self.shown = None
        self.frame = 0
        self.mixed = []   # (frame, x, y, shown pair, map pair, frames shown)
        self._open = {}   # cell -> index into mixed
        self.layout = []  # (frame, x, y, pair)
        self._layout_seen = set()

    def _vram(self, x, y):
        mem = self.h.pb.memory
        a = 0x9800 + y * 32 + x
        return mem[0, a], (mem[1, a] >> 3) & 1

    def step(self):
        mem = self.h.pb.memory
        self.frame += 1
        cur = [(mem[self.tm + i], (mem[self.am + i] >> 3) & 1) for i in range(18 * 20)]
        self.hist.append(cur)
        pals = self.m.read_bytes("wBGPals2", 64)
        if len(set(zip(pals[0::2], pals[1::2]))) == 1:
            return
        if not self.m.read("wDBScreenActive"):
            self.shown = None
            return
        if self.shown is None:
            self.shown = [self._vram(i % 20, i // 20) for i in range(18 * 20)]
        for (px, py, w, hgt) in PIC_RECTS:
            for y in range(py, py + hgt):
                for x in range(px, px + w):
                    t, b = self._vram(x, y)
                    if t >= 0x80 and (b == 0 or t <= 0xA8):
                        key = (x, y, t, b)
                        if key not in self._layout_seen:
                            self._layout_seen.add(key)
                            self.layout.append((self.frame, x, y, (t, b)))
        for i in range(18 * 20):
            v = self._vram(i % 20, i // 20)
            if i in self._open and v == cur[i]:
                k = self._open.pop(i)
                self.mixed[k][5] = self.frame - self.mixed[k][0]
            if v == self.shown[i]:
                continue
            self.shown[i] = v
            if v in BLANKS and cur[i] in BLANKS:
                continue
            if any(v == past[i] for past in self.hist):
                continue
            self._open[i] = len(self.mixed)
            self.mixed.append([self.frame, i % 20, i // 20, v, cur[i], None])


def events(items):
    """Group findings by frame: [(frame, count, example)]."""
    out = {}
    for item in items:
        out.setdefault(item[0], []).append(item)
    return [(f, len(v), v[0]) for f, v in out.items()]


def run(h, test):
    h.load_fixture()
    h.write_request(test)
    mon = ScreenMonitor(h)
    frames = 0
    while frames < 60 * 60 * 8:
        if h.state() in (4, 5, 0xFF):
            break
        if frames % 4 == 0:
            h.pb.button("a", 2)
        h.pb.tick(1, False)
        mon.step()
        frames += 1
    return mon


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("paths", nargs="*")
    ap.add_argument("-k", dest="keyword")
    ap.add_argument("--max-mixed-cells", type=int, default=24,
                    help="a mixed event this size or smaller that lasts one "
                         "frame is reported but not failed (animation frames "
                         "drawn between two map states)")
    args = ap.parse_args()
    paths = [Path(p) for p in args.paths] or sorted((ROOT / "tools/battletest/doubles_tests").glob("*.yaml"))
    h = DoublesHarness(instant_text=False)
    h.ensure_fixture()
    failed = total = 0
    for path in paths:
        for test in yaml.safe_load(path.read_text()):
            name = test.get("name", path.stem)
            if args.keyword and args.keyword.lower() not in name.lower():
                continue
            total += 1
            mon = run(h, test)
            mixed = events(mon.mixed)
            layout = events(mon.layout)
            # an intro frame draws the singles text box before the doubles
            # one; row 12 box-drawing tiles there are not a pic problem
            layout = [e for e in layout if not (e[2][2] == 12 and 0xBA <= e[2][3][0] <= 0xC4)]
            # the level-up and move boxes are meant to cover the pics
            if test.get("boxes_over_field"):
                layout = []
            # a small single-frame mixed event is an animation frame drawn
            # between two map states; count lasting or large ones
            bad_mixed = []
            for f, n, ex in mixed:
                cells = [m for m in mon.mixed if m[0] == f]
                lasting = any(m[5] is None or m[5] > 1 for m in cells)
                if n > args.max_mixed_cells or lasting:
                    bad_mixed.append((f, n, ex))
            ok = not bad_mixed and not layout
            failed += not ok
            print(("ok  " if ok else "FAIL"), name)
            for f, n, ex in bad_mixed + layout:
                print(f"       frame {f}: {n} cells, e.g. ({ex[1]},{ex[2]}) shows "
                      f"{ex[3][0]:02x}/bank{ex[3][1]}")
    print(f"{total - failed} passed, {failed} failed")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
