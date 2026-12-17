#!/usr/bin/env python3
"""Doubles HUD data check (debug ROM).

Hooks every doubles HUD draw (DB_DrawHUDText.gender) through a battle full
of ability banners and checks the shiny/gender flags it uses against the
party data. Banner dismissals redraw the HUDs with WRAMX bank 2 selected;
reading the party structs (bank 1) there once gave random gender symbols.

    python3 tools/battletest/doubles_hud_check.py
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from doubles import DoublesHarness, DBB, BLOCK_SIZE  # noqa: E402
from symbols import STATE_WAIT, STATE_DONE, STATE_ERROR  # noqa: E402


def mon(species, ability, moves):
    return {"species": species, "level": 60, "ability": ability, "moves": moves}


TEST = {
    # Intimidate, Sand Stream and Drought banners on entry, Air Cutter and
    # Rock Slide hitting both foes' HUDs.
    "player": mon("CHARIZARD", "DROUGHT", ["AIR_CUTTER"]),
    "player2": mon("GOLEM", "STURDY", ["ROCK_SLIDE"]),
    "enemy": mon("TYRANITAR", "SAND_STREAM", ["ROCK_SLIDE"]),
    "enemy2": mon("GYARADOS", "INTIMIDATE", ["WATERFALL"]),
    "enemy_class": "TWINS", "rng": "seeded", "rng_value": 0x5A, "turns": 2,
}


def main():
    h = DoublesHarness(instant_text=False)
    h.ensure_fixture()
    h.load_fixture()
    m = h.battle.mem
    h.write_request(TEST)
    stride = h.sym["wPartyMon2Unused"][1] - h.sym["wPartyMon1Unused"][1]
    bad, draws = [], [0]

    def on_gender(_):
        pos = m.read("wDBGfxPos")
        if m.read("wDBBattlers", pos * BLOCK_SIZE + DBB["ILLUSION_SLOT"]):
            return  # a disguise shows the disguise's flags
        index = m.read("wDBBattlers", pos * BLOCK_SIZE + DBB["PARTY_INDEX"])
        party = "wOTPartyMon1Unused" if pos & 1 else "wPartyMon1Unused"
        want = m.read(party, index * stride)
        got = m.read("wDBGfxTmp", 3)
        draws[0] += 1
        if got != want:
            bad.append((pos, hex(got), hex(want)))

    bank, addr = h.sym["DB_DrawHUDText.gender"]
    h.pb.hook_register(bank, addr, on_gender, None)
    frames = 0
    while frames < 60 * 60 * 4:
        if h.state() in (STATE_WAIT, STATE_DONE, STATE_ERROR) and h.battle.turns_done >= 2:
            break
        h.pb.tick(1, False)
        frames += 1
        if frames % 30 == 0:
            h.pb.button("a", 2)
    ok = draws[0] > 8 and not bad
    print(("ok  " if ok else "FAIL"), f"{draws[0]} HUD draws, {len(bad)} with wrong flags", bad[:6])
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
