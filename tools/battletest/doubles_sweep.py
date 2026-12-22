"""Exercise every current move and ability in a live double battle.

python3 tools/battletest/doubles_sweep.py --jobs 4

Smoke checks cover execution, battler integrity and turn cleanup. Precise
mechanical outcomes are covered separately by doubles_tests/*.yaml.
"""
import argparse
from concurrent.futures import ProcessPoolExecutor

from doubles import DoublesHarness, POSITIONS, STATE_WAIT
from move_sweep import generate_move_smoke_tests


def mon(species, move="SPLASH", ability="NO_ABILITY", level=50):
    return dict(species=species, level=level, moves=[move], ability=ability)


def cases(con):
    # Attack across the field from the right slot, with reserves for moves
    # that cause a switch or knock the user out.
    for case in generate_move_smoke_tests(con):
        yield dict(case, player=mon("SNORLAX", level=100),
                   player2=mon("MEW", case["player"]["moves"][0]),
                   player3=mon("JOLTEON"), enemy=mon("SNORLAX", level=100),
                   enemy2=mon("LUGIA", level=100), enemy3=mon("MEW"),
                   target_script2=["el"])

    for index, ability in sorted(con.abilities_by_id.items()):
        if ability in ("NO_ABILITY", "NUM_ABILITIES"):
            continue
        # Both holders act and receive a contact hit. Keep their partners
        # ability-free to expose effects that incorrectly leak across slots.
        yield dict(name=f"Ability smoke {index}: {ability}", turns=1,
                   rng="seeded", rng_value=(index * 23 + 20) & 255,
                   player=mon("MEW", "TACKLE"),
                   player2=mon("SNORLAX", "TACKLE", ability),
                   enemy=mon("SNORLAX", "TACKLE", ability),
                   enemy2=mon("MEW", "TACKLE"), target_script2=["el"])


def run_batch(batch):
    h = DoublesHarness(instant_text=True, render=False, short_delays=True)
    h.ensure_fixture()
    failed = []
    for test in batch:
        state = h.run_double(test)
        if state != STATE_WAIT:
            failed.append((test["name"], f"state={state} {h.where(12)}"))
            continue
        env = h.env()
        for name in POSITIONS:
            pos = env[name]
            if pos.active and not (0 < pos.hp <= pos.maxhp and
                                   all(-6 <= stage <= 6 for stage in pos.stat_levels)):
                failed.append((test["name"], str(pos)))
        for name in ("wDBMirror", "wDBSpread", "wDBSpreadHit", "wDBSpreadAnimated",
                     "wDBMoveEndPending", "wDBPendKind", "wInAbility"):
            value = env["wram"](name)
            if value:
                failed.append((test["name"], f"{name}={value}"))
    h.pb.stop(save=False)
    return failed


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--jobs", type=int, default=1)
    ap.add_argument("-k", default="", help="match part of a case name")
    args = ap.parse_args()
    if args.jobs < 1:
        ap.error("--jobs must be positive")
    h = DoublesHarness()
    h.ensure_fixture()
    tests = [t for t in cases(h.con) if args.k.lower() in t["name"].lower()]
    h.pb.stop(save=False)
    if not tests:
        ap.error("no cases match")
    moves = sum(t["name"].startswith("Move ") for t in tests)
    print(f"Running {moves} moves and {len(tests) - moves} abilities", flush=True)
    failures = []
    with ProcessPoolExecutor(max_workers=args.jobs) as pool:
        batches = [tests[i:i + 32] for i in range(0, len(tests), 32)]
        for i, problems in enumerate(pool.map(run_batch, batches)):
            failures.extend(problems)
            for name, reason in problems:
                print(f"FAIL {name} {reason}", flush=True)
            print(f"{min(len(tests), (i + 1) * 32)}/{len(tests)} checked", flush=True)
    print(f"{len(tests)} battles, {len({name for name, _ in failures})} failed")
    return int(bool(failures))


if __name__ == "__main__":
    raise SystemExit(main())
