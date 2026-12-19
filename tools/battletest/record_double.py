#!/usr/bin/env python3
"""Record a full six-against-six double battle to an MP4 (with sound).

Debug ROM only. The player's moves are scripted turn by turn (a rotation per
species, so spread moves, status moves and self-KO moves all appear); the
foe trainer uses its normal AI.

    python3 tools/battletest/record_double.py out.mp4 [--max-turns 40]
"""
import argparse
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from doubles import DoublesHarness, Position, DEBUG_FLAG_AUTO, DEBUG_FLAG_DOUBLE  # noqa: E402
from state import Request, encode_action  # noqa: E402
from symbols import STATE_WAIT, STATE_DONE, STATE_ERROR  # noqa: E402

DEBUG_FLAG_SIX = 4  # DEBUGFLAG_SIX (bit 2): slots 5/6 reuse the slot 3/4 blocks


def mon(species, moves, ability, level=60, slot=None):
    spec = {"species": species, "level": level, "ability": ability, "moves": moves}
    if slot:
        spec["ability_slot"] = slot
    return spec


PLAYER = [
    mon("CHARIZARD", ["AIR_CUTTER", "HEAT_WAVE", "FLAMETHROWER", "ROOST"], "DROUGHT", 62),
    mon("GOLEM", ["EARTHQUAKE", "ROCK_SLIDE", "EXPLOSION", "PROTECT"], "STURDY", 62),
    mon("LAPRAS", ["SURF", "BLIZZARD", "THUNDERBOLT", "PERISH_SONG"], "WATER_ABSORB", 62),
    mon("JOLTEON", ["DISCHARGE", "THUNDERBOLT", "THUNDER_WAVE", "PROTECT"], "VOLT_ABSORB", 62),
    mon("GENGAR", ["SHADOW_BALL", "SLUDGE_BOMB", "HYPNOSIS", "HAZE"], "LEVITATE", 62),
    mon("DRAGONITE", ["DRAGON_DARTS", "OUTRAGE", "DRAGON_DANCE", "FIRE_PUNCH"], "MULTISCALE", 62),
]
ENEMY = [
    mon("TYRANITAR", ["ROCK_SLIDE", "CRUNCH", "EARTHQUAKE", "DRAGON_DANCE"], "SAND_STREAM"),
    mon("GYARADOS", ["WATERFALL", "ICE_FANG", "DRAGON_DANCE", "PROTECT"], "INTIMIDATE"),
    mon("ALAKAZAM", ["PSYCHIC_M", "DAZZLING_GLEAM", "SHADOW_BALL", "CALM_MIND"], "MAGIC_GUARD"),
    mon("ARCANINE", ["FLAMETHROWER", "CRUNCH", "HEAT_WAVE", "PROTECT"], "INTIMIDATE"),
    mon("NIDOKING", ["EARTHQUAKE", "SLUDGE_BOMB", "ICE_BEAM", "THUNDERBOLT"], "SHEER_FORCE"),
    mon("SNORLAX", ["BODY_SLAM", "CRUNCH", "CURSE", "REST"], "THICK_FAT"),
]
# move slot (1-4) and target per use, cycled per species
ROTATION = {
    "CHARIZARD": [(1, None), (2, None), (3, "el"), (1, None), (3, "er")],
    "GOLEM": [(1, None), (2, None), (1, None), (3, None)],
    "LAPRAS": [(1, None), (2, None), (3, "er"), (4, None), (2, None)],
    "JOLTEON": [(1, None), (3, "el"), (2, "er"), (1, None), (4, None)],
    "GENGAR": [(3, "er"), (1, "el"), (2, "er"), (1, "er")],
    "DRAGONITE": [(1, "el"), (3, None), (2, None), (1, "er"), (4, "el")],
}


def species_name(h, pos):
    return str(Position(h, pos).species)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("out")
    ap.add_argument("--max-turns", type=int, default=40)
    ap.add_argument("--press-every", type=int, default=45, help="frames between A presses")
    args = ap.parse_args()

    h = DoublesHarness(instant_text=False, sound_emulated=True)
    h.ensure_fixture()
    h.load_fixture()
    m = h.battle.mem
    req = Request(h.battle)
    test = {"player": PLAYER[0], "player2": PLAYER[1], "player3": PLAYER[2], "player4": PLAYER[3],
            "enemy": ENEMY[0], "enemy2": ENEMY[1], "enemy3": ENEMY[2], "enemy4": ENEMY[3],
            "enemy_class": "TWINS", "rng": "seeded", "rng_value": 0x5A, "turns": 1}
    h.write_request(test)
    m.write("wDebugBattleFlags", DEBUG_FLAG_AUTO | DEBUG_FLAG_DOUBLE | DEBUG_FLAG_SIX)

    # Slots 5 and 6: refill the slot 3/4 blocks at the tester's hooks.
    def refill(player):
        side = PLAYER if player else ENEMY
        a, b = ("wDebugPlayer3", "wDebugPlayer4") if player else ("wDebugEnemy3", "wDebugEnemy4")
        m.write_bytes(a, req._side_bytes(side[4]))
        m.write_bytes(b, req._side_bytes(side[5]))
    for name, player in (("DebugBattleSetup.six_hook", True), ("DebugModifyOTParty.six_hook", False)):
        bank, addr = h.sym[name]
        h.pb.hook_register(bank, addr, refill, player)

    uses = {}

    def plan_turn():
        acts, targets = [], []
        for pos in (0, 2):
            name = species_name(h, pos)
            rot = ROTATION.get(name, [(1, None)])
            i = uses.get(name, 0)
            uses[name] = i + 1
            slot, target = rot[i % len(rot)]
            acts.append(slot)
            targets.append(target)
        for i in range(8):
            m.write("wDebugMoveScript", encode_action(acts[0]), i)
            m.write("wDebugMoveScript2", encode_action(acts[1]), i)
            m.write("wDebugTargetScript", 0 if not targets[0] else ["pl", "el", "pr", "er"].index(targets[0]) + 1, i)
            m.write("wDebugTargetScript2", 0 if not targets[1] else ["pl", "el", "pr", "er"].index(targets[1]) + 1, i)

    ff = subprocess.Popen(
        ["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "160x144",
         "-r", "29.8638", "-i", "-", "-vf", "scale=640:576:flags=neighbor", "-r", "30",
         "-c:v", "libx264", "-crf", "18", "-preset", "veryfast", "-pix_fmt", "yuv420p",
         args.out + ".video.mp4"], stdin=subprocess.PIPE)
    audio = open(args.out + ".audio.raw", "wb")
    frame = [0]

    def tick():
        h.pb.tick(1, True)
        frame[0] += 1
        snd = h.pb.sound.ndarray
        if snd is not None and len(snd):
            audio.write(snd.astype("int8").tobytes())
        if frame[0] % 2 == 0:
            ff.stdin.write(h.pb.screen.image.convert("RGB").tobytes())
        if frame[0] % args.press_every == 0:
            h.pb.button("a", 2)

    def run_until_turn(n):
        limit = frame[0] + 60 * 60 * 4
        while frame[0] < limit:
            st = h.state()
            if st in (STATE_DONE, STATE_ERROR):
                return st
            if st == STATE_WAIT and h.battle.turns_done >= n:
                return st
            tick()
        return None

    plan_turn()
    st = run_until_turn(1)
    turn = 1
    while st == STATE_WAIT and turn < args.max_turns:
        turn += 1
        plan_turn()
        m.write("wDebugTurnTarget", turn)
        m.write("wDebugControl", 1)
        st = run_until_turn(turn)
    # let the ending play out
    for _ in range(60 * 6):
        tick()
    ff.stdin.close()
    ff.wait()
    audio.close()
    rate = h.pb.sound.sample_rate
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", args.out + ".video.mp4",
                    "-f", "s8", "-ar", str(rate), "-ac", "2", "-i", args.out + ".audio.raw",
                    "-c:v", "copy", "-c:a", "aac", "-b:a", "128k", "-shortest", args.out], check=True)
    print(f"turns {turn}, state {st}, frames {frame[0]}, seconds {frame[0] / 59.7275:.0f}")


if __name__ == "__main__":
    main()
