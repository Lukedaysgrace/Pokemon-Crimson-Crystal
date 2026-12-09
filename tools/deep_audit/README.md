# Deep audit tools

Checks written during a full-game bug sweep. Outputs go to `.tmpbuild/deep_audit/` (git-ignored).

## Static checks (a few seconds)

```sh
python3 tools/deep_audit/static_checks.py            # all checks
python3 tools/deep_audit/static_checks.py --only callbacks text
```

Needs `rgbasm` (it reads `RGBDS` from `local.mk`, then `.env.make`) and, for the cross-bank check, a built `pokecrystal.sym`.

| Check | What it catches |
| --- | --- |
| `map-events` | `db N ; warp events` etc. counts that don't match the macros below them; warps into a missing map or warp number; events outside the map; object script pointers that point at map data or movement data |
| `callbacks` | a map callback that `scall`/`farscall`s a subroutine ending in `return`. Inside a callback, `return` stops the whole callback, so the caller's remaining lines never run and its script-stack frame leaks. Subroutines must end in `end`. |
| `flags` | one trainer flag shared by different trainers (twins excepted), one hidden-item flag reused for different items, item balls hidden by temporary flags |
| `blocks` | `.ablk` sizes that don't match the map, block IDs past the end of the tileset (including `changeblock`) |
| `tables` | move table lengths and the `;NAME` comments in `data/moves/moves.asm` against the move constants |
| `text` | `text`/`line`/`cont`/`para` lines wider than the 18-tile text box |
| `crossbank` | `call`/`jp` from one ROMX bank straight into another ROMX bank (needs `farcall`) |

## Runtime smoke tests (PyBoy + `pokecrystal_debug.gbc`)

Build with `make debug` first. These use the battle tester harness in `tools/battletest`.

- `map_smoke.py [--all-warps] [--walk] [--only NAME]` warps onto every map (at each warp tile with `--all-warps`), optionally walks around, and flags crashes (`rst $38`) or a map that doesn't finish loading. Maps whose warps lead to "last map" (elevators, Pokécenter 2F) are not walked.
- `npc_smoke.py [--bg] [--only NAME]` stands next to every object (or sign with `--bg`) with a level-100 party, presses A, plays through any battle and flags crashes and scripts that never finish. Marts, quizzes and the Move Deleter show up as "stuck" because the button masher loops in their menus.
- `monkey.py [--seeds N] [--frames N]` random walking, menus, talking and battles on every map.

Battle Tower maps crash when entered out of order (no tower state is set up). That is expected for these harnesses.

Long runs can freeze PyBoy outright. If that happens, restart with `--start N` to skip the target that froze.
