#!/usr/bin/env python3
"""Record a six-against-six double battle to an MP4 (with sound), playing the
player's side through the real menus.

Debug ROM only. Unlike record_double.py (auto mode, menus skipped), this
drives the battle the way a player would: "What will X do?", the battle
menu, the move list, the target cursor and the party menu for replacements
all appear on screen. The player's moves follow a rotation per species
(spread moves, single-target moves aimed at a chosen foe, friendly fire);
the foe uses its normal AI.

    python3 tools/battletest/record_double_menus.py out.mp4
"""
import argparse
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from doubles import DoublesHarness, Position, DEBUG_FLAG_DOUBLE  # noqa: E402
from state import Request  # noqa: E402
from symbols import STATE_DONE, STATE_ERROR, STATE_IDLE, STATE_READY  # noqa: E402


DEBUG_FLAG_SIX = 4  # DEBUGFLAG_SIX: slots 5/6 reuse the slot 3/4 blocks
LEVEL = 100  # no experience at 100: no level-up or new-move prompts
FOE_LEVEL = 74


def mon(species, moves, ability, level=LEVEL):
    return {"species": species, "level": level, "ability": ability, "moves": moves}


PLAYER = [
    mon("CHARIZARD", ["AIR_CUTTER", "HEAT_WAVE", "FLAMETHROWER", "ROOST"], "BLAZE"),
    mon("GOLEM", ["EARTHQUAKE", "ROCK_SLIDE", "EXPLOSION", "PROTECT"], "STURDY"),
    mon("LAPRAS", ["SURF", "BLIZZARD", "THUNDERBOLT", "ICE_BEAM"], "WATER_ABSORB"),
    mon("JOLTEON", ["DISCHARGE", "THUNDERBOLT", "THUNDER_WAVE", "PROTECT"], "VOLT_ABSORB"),
    mon("GENGAR", ["SHADOW_BALL", "SLUDGE_BOMB", "HYPNOSIS", "THUNDERBOLT"], "LEVITATE"),
    mon("DRAGONITE", ["DRAGON_CLAW", "EXTREMESPEED", "EARTHQUAKE", "FIRE_PUNCH"], "INNER_FOCUS"),
]
ENEMY = [
    mon("TYRANITAR", ["ROCK_SLIDE", "CRUNCH", "EARTHQUAKE", "DRAGON_DANCE"], "SAND_STREAM", FOE_LEVEL),
    mon("GYARADOS", ["WATERFALL", "ICE_FANG", "DRAGON_DANCE", "PROTECT"], "INTIMIDATE", FOE_LEVEL),
    mon("ALAKAZAM", ["PSYCHIC_M", "DAZZLING_GLEAM", "SHADOW_BALL", "CALM_MIND"], "MAGIC_GUARD", FOE_LEVEL),
    mon("ARCANINE", ["FLAMETHROWER", "CRUNCH", "HEAT_WAVE", "PROTECT"], "INTIMIDATE", FOE_LEVEL),
    mon("NIDOKING", ["EARTHQUAKE", "SLUDGE_BOMB", "ICE_BEAM", "THUNDERBOLT"], "SHEER_FORCE", FOE_LEVEL),
    mon("SNORLAX", ["BODY_SLAM", "CRUNCH", "CURSE", "REST"], "THICK_FAT", FOE_LEVEL),
]
# (move slot 1-4, target: el/er/pl/pr or None for the default) per use
ROTATION = {
    "CHARIZARD": [(1, None), (3, "er"), (2, None), (1, None), (3, "el")],
    "GOLEM": [(1, None), (2, None), (4, None), (1, None), (3, None)],
    "LAPRAS": [(1, None), (2, None), (3, "er"), (4, "el")],
    "JOLTEON": [(1, None), (2, "el"), (3, "er"), (4, None), (2, "er")],
    "GENGAR": [(1, "el"), (2, "er"), (3, "el"), (4, "er")],
    "DRAGONITE": [(3, None), (1, "el"), (2, "er"), (4, "el")],
}
POS_NAMES = {"pl": 0, "el": 1, "pr": 2, "er": 3}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("out")
    ap.add_argument("--max-minutes", type=float, default=20)
    args = ap.parse_args()

    h = DoublesHarness(instant_text=False, sound_emulated=True)
    h.ensure_fixture()
    h.load_fixture()
    # A fixture saved by a harness without sound (the test runners) restores
    # a silent APU: rebuild it from a fresh emulator with sound on.
    samples = 0
    for _ in range(30):
        h.pb.tick(1, False)
        snd = h.pb.sound.ndarray
        samples += 0 if snd is None else len(snd)
    if not samples:
        Path(h.fixture_path()).unlink()
        h = DoublesHarness(instant_text=False, sound_emulated=True)
        h.ensure_fixture()
    h.load_fixture()
    m = h.battle.mem
    req = Request(h.battle)
    test = {"player": PLAYER[0], "player2": PLAYER[1], "player3": PLAYER[2], "player4": PLAYER[3],
            "enemy": ENEMY[0], "enemy2": ENEMY[1], "enemy3": ENEMY[2], "enemy4": ENEMY[3],
            "enemy_class": "TWINS", "rng": "seeded", "rng_value": 0x5A, "turns": 1}
    h.write_request(test)
    # hand mode (no DEBUGFLAG_AUTO): the real menus run
    m.write("wDebugBattleFlags", DEBUG_FLAG_DOUBLE | DEBUG_FLAG_SIX)

    def refill(player):
        side = PLAYER if player else ENEMY
        a, b = ("wDebugPlayer3", "wDebugPlayer4") if player else ("wDebugEnemy3", "wDebugEnemy4")
        m.write_bytes(a, req._side_bytes(side[4]))
        m.write_bytes(b, req._side_bytes(side[5]))
    for name, player in (("DebugBattleSetup.six_hook", True), ("DebugModifyOTParty.six_hook", False)):
        bank, addr = h.sym[name]
        h.pb.hook_register(bank, addr, refill, player)

    # --- input driver -------------------------------------------------------
    st = {"mode": None, "since": 0, "plan": None, "presses": 0}
    uses = {}
    frame = [0]
    pending = []  # (due frame, button)

    def set_mode(mode):
        st["mode"], st["since"], st["presses"] = mode, frame[0], 0
        pending.clear()

    def on_selecting(_):
        pos = m.read("wDBSelecting")
        name = str(Position(h, pos).species)
        rot = ROTATION.get(name, [(1, None)])
        i = uses.get(name, 0)
        uses[name] = i + 1
        st["plan"] = rot[i % len(rot)]
        set_mode("prompt")

    hooks = {
        "DB_GfxShowSelecting": on_selecting,
        "BattleMenu": lambda _: set_mode("menu"),
        "MoveSelectionScreen": lambda _: set_mode("moves"),
        "DB_TargetSelectUI": lambda _: set_mode("target"),
        "DB_GfxHideSelecting": lambda _: set_mode(None),
        "DB_PlayerPickReplacement": lambda _: set_mode("party"),
        "DB_GfxSendOut": lambda _: set_mode(None),
    }
    for name, fn in hooks.items():
        bank, addr = h.sym[name]
        h.pb.hook_register(bank, addr, fn, None)

    def press(button, delay):
        pending.append((frame[0] + delay, button))

    def drive():
        mode, age = st["mode"], frame[0] - st["since"]
        if pending:
            return
        if mode is None:
            if frame[0] % 40 == 0:
                press("a", 0)  # advance battle text
        elif mode == "menu":
            if age >= 40 and st["presses"] == 0:
                st["presses"] = 1
                press("a", 0)  # FIGHT (the cursor starts there)
        elif mode == "moves":
            if age < 40 or st["presses"] > 8:
                return
            want = st["plan"][0]
            cur = m.read("wMenuCursorY")
            st["presses"] += 1
            if cur < want:
                press("down", 0)
            elif cur > want:
                press("up", 0)
            else:
                st["presses"] = 99
                press("a", 20)
            st["since"] = frame[0] - 30  # next look in ~10 frames
        elif mode == "target":
            if age < 50 or st["presses"] > 8:
                return
            target = st["plan"][1]
            cur = m.read("wDBCursorPos")
            want = POS_NAMES.get(target, cur) if target else cur
            if not Position(h, want).active:
                want = cur  # that foe is gone: keep the default
            st["presses"] += 1
            if cur != want and st["presses"] <= 6:
                press("right", 0)
                st["since"] = frame[0] - 30
            else:
                st["presses"] = 99
                press("a", 15)
        elif mode == "party":
            if age < 70 or st["presses"] > 10:
                return
            want = replacement_slot()
            cur = m.read("wMenuCursorY") - 1
            st["presses"] += 1
            if cur < want:
                press("down", 0)
                st["since"] = frame[0] - 60
            elif cur > want:
                press("up", 0)
                st["since"] = frame[0] - 60
            else:
                # pick it; if refused, look again (and clear the message)
                press("a", 20)
                st["presses"] = 0
                st["since"] = frame[0] + 40

    mon_len = h.sym["wPartyMon2"][1] - h.sym["wPartyMon1"][1]

    def replacement_slot():
        # never the Pokemon in either player position (fainted or not): the
        # party copy of a fainted battler's HP can lag behind its block
        out = {Position(h, p).party_index for p in (0, 2)}
        count = m.read("wPartyCount")
        for i in range(count):
            hp = m.read_u16_be("wPartyMon1HP", i * mon_len)
            if hp and i not in out:
                return i
        return 0

    # --- recording ----------------------------------------------------------
    ff = subprocess.Popen(
        ["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "160x144",
         "-r", "29.8638", "-i", "-", "-vf", "scale=640:576:flags=neighbor", "-r", "30",
         "-c:v", "libx264", "-crf", "18", "-preset", "veryfast", "-pix_fmt", "yuv420p",
         args.out + ".video.mp4"], stdin=subprocess.PIPE)
    audio = open(args.out + ".audio.raw", "wb")

    def tick():
        h.pb.tick(1, True)
        frame[0] += 1
        snd = h.pb.sound.ndarray
        if snd is not None and len(snd):
            audio.write(snd.astype("int8").tobytes())
        if frame[0] % 2 == 0:
            ff.stdin.write(h.pb.screen.image.convert("RGB").tobytes())
        due = [p for p in pending if p[0] <= frame[0]]
        for p in due:
            pending.remove(p)
            h.pb.button(p[1], 3)
        drive()

    limit = int(args.max_minutes * 60 * 60)
    state, started = None, False
    while frame[0] < limit:
        state = h.state()
        started = started or state == STATE_READY
        # a hand-mode debug battle ends by leaving the tester (state IDLE),
        # which soft-resets a little later: stop there
        if state in (STATE_DONE, STATE_ERROR) or (started and state == STATE_IDLE):
            break
        tick()
    ff.stdin.close()
    ff.wait()
    audio.close()
    rate = h.pb.sound.sample_rate
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", args.out + ".video.mp4",
                    "-f", "s8", "-ar", str(rate), "-ac", "2", "-i", args.out + ".audio.raw",
                    "-c:v", "copy", "-c:a", "aac", "-b:a", "160k", "-shortest", args.out], check=True)
    Path(args.out + ".video.mp4").unlink()
    Path(args.out + ".audio.raw").unlink()
    print(f"state {state}, frames {frame[0]}, seconds {frame[0] / 59.7275:.0f}, uses {uses}")


if __name__ == "__main__":
    main()
