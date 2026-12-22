# Card game port: progress

The plan is `tcg-port-prompt.md` (the owner has it). This file and the plan are
enough to pick the work up again. Work is on the branch `tcg-setup`, local commits
only. `poketcg-master` is read only.

## Where it stands

| | |
|---|---|
| M0 baseline, swap proof | done |
| M1 card game as a program of its own | done |
| M2 a duel inside Crimson | done |
| M3 every card, effect and animation | in progress: comparing each card with the original |
| M4 collection, decks, boosters, saves | done, but for where every card comes from (with M7) |

**Try it:** talk to the scientist beside the counter in the Cherrygrove Pokémon Center.
He gives a starter deck and the Duel Case (a key item: deck builder, album, glossary,
settings), then offers a guided practice duel and four opponents. Wins give the
original's booster packs. He is temporary.

## Not done or not known

- Only PyBoy has run this, with the header changed to MBC5 (it can't do 256-bank
  MBC3 cartridges). **Nothing has run on a second emulator with real MBC30 support or
  on hardware.** SameBoy was planned; building it needs the owner's permission.
- PyBoy's MBC5 copy has no clock, so the clock is argued, not measured: the card game
  writes the cartridge's $4000-$5fff in one place, always with 7, and never writes the
  latch at $6000-$7fff, so the clock keeps running underneath.
- The play time does not advance during a duel.
- Building a deck at a deck machine and naming a deck have been opened but not gone
  through step by step against the original.
- Nobody has listened to the sound. It is the original's code and data, unchanged.

## How it works

TCG is not assembled together with Crimson. It is a second program with its own
assembler version (rgbds 1.0.x), linked into finished 16 KB banks that Crimson only
INCBINs (`tcg_banks.asm`). The banks are committed in `tcg/bin/`, so building Crimson
needs nothing new.

| Path | What |
|---|---|
| `tcg/src/` | The trimmed game. `src/crimson/` is new: kernel, entry, stubs for what was removed |
| `tcg/layout.txt`, `sections.txt` | Which bank everything goes in |
| `tools/tcg/link.py` | The linker (`rgbobj.py` reads object files, `sectionize.py` cuts the sources into pieces) |
| `tcg/bin/` | The result: `bank_XX.bin`, addresses for Crimson (`entry.asm`), `layout.txt` is a map |
| `engine/tcg/swap.asm` | Crimson's side: hands over the machine and takes it back |
| `tools/tcg/test/` | The tests |

- **ROM0 stays Crimson's.** TCG's old home bank is the *common block*, the same bytes at
  $4000 in every TCG code bank. The little that has to run while another bank is mapped
  is the *kernel*, 443 bytes copied to $D700 in WRAM. Calls between banks get a 5 byte
  stub from the linker (`rst $20`).
- **The swap.** C000-CFFF goes to WRAM bank 3 (Battle Tower RAM), HRAM and registers to
  the section "TCG Swap" in bank 4. TCG gets C000-CFFF, and bank 6 (scratch) as its
  D000-DFFF. So **no duels inside the Battle Tower**, which uses bank 3.
- Scripts must run `opentext` or `refreshscreen` before `special CardDuel`, as for every
  game corner game. `CardDuel` takes a `TCG_*_DECK` in wScriptVar, returns TRUE for a win.
- **Interrupts.** VBlank: entry 7 of Crimson's table. Timer: `hMobile` = $80. LCD: the
  custom handler hook. Crimson's own handlers only gain one compare, in the timer's.
- **SRAM.** TCG uses bank 7 only: $A000-$B7FF scratch, $B800 up the cards. Crimson's
  reachable code there only writes zeros, at $AA47-$AA8D and $BE46 (Battle Tower desk,
  clock reset); the code that reads that bank is in unreferenced mobile scripts.

- **Saving.** What the card game works on is the live card block, `sCardBlock` ($B800-$BBFF,
  bank 7). It counts only once Crimson saves: `engine/tcg/save.asm` copies it to
  `sCardSave` and `sBackupCardSave` in bank 2, along with Crimson's own main and backup
  copies, each with a magic number, version and checksum. Loading copies it back. A save
  from before the card game has something else there, which means no cards. `SAVE_FORMAT_VERSION`
  is unchanged. The block has $100 bytes for Crimson's own use (`sCrimsonProgress`: who has been
  beaten and so on, for M7) and room after that.
- **Specials** (`engine/tcg/specials.asm`): CardDuel, CardGameScreen, CardBoosters, CardBooster,
  ReceiveCard, CardStarterDeck, CardDeckMachine, CheckCardCollection.

### Space

| | Before | Now |
|---|---|---|
| Free ROM banks | 68 ($BC-$FF) | 18, with 46 for TCG at $C0-$ED (limit 52) |
| ROM0 free | 69 bytes | 72 bytes (`AskTimer`, which nothing called, went) |
| HRAM free | 8 bytes | 8 bytes |
| SRAM bank 2 free | 4490 bytes | 2432 bytes |
| SRAM and RAM labels moved | | none |

## What was tested

| Test | Result |
|---|---|
| The linker rebuilds the original TCG ROM from its own objects | identical but for the header |
| Same buttons in the original and the port, comparing all duel state and every picture | 8 decks, 400-800 presses each: no difference |
| AI against AI to the end, comparing every turn, effect and animation | 43 of 44 decks (9-52) identical. Deck 46: one attack reads a pointer nobody set, $AEC3 in the original and 0 in the port; no effect either way and the other 1762 events are the same. 47 was not run |
| Swap with all of TCG's memory filled with noise, 50 in a row, 5 maps with storm, petals, snow, rain and a cave, follower out | all WRAM, HRAM, SRAM, registers, map, sprites, palettes and music as before |
| 20 whole duels in a row on the same maps, wins and losses | the same |
| Save from the menu after a duel, power off, Continue | same party, money, bag, flags, place, follower |
| A save from the untouched ROM in the new ROM | loads, the same |
| A+B+START+SELECT during a duel, then Continue | loads, the same |
| From talking to the first picture of the duel | 38 frames, 0.6 s |
| `tools/audit_save.py` | passes |

`tools/save_layout_lock.py` says the lock is out of date. It did before this work too:
the editor's generated profile is for save format 8 and the lock is for 9. It never
looks at the ROM.

| The practice duel, following every instruction, side by side with the original | won in 14 turns, 284 pictures the same |
| New game on a junk-filled cartridge; each starter deck; a booster; resetting without saving; New Game over an old file, saved and not saved | as they should be |
| Power loss at every step of a save | always all of the old game or all of the new one |
| Existing tests: follower, save menu, save recovery, PC storage, gameplay rules, UI | the same results as before the port (`gameplay_rules_checks` has 2 failures, there before) |

Draws have not come up by themselves in a test yet; sudden death is the original's code.

Run them (PyBoy needed):

    python3 tools/tcg/test/swap_checks.py junk
    python3 tools/tcg/test/swap_checks.py duels
    python3 tools/tcg/test/swap_checks.py save
    python3 tools/tcg/test/collection_checks.py [--old-rom A_BUILD_FROM_BEFORE.gbc]
    make tcg-standalone
    python3 tools/tcg/test/lockstep.py ORIGINAL.gbc ORIGINAL.sym --port tcg_standalone.gbc \
        --port-sym tcg/bin/tcg.sym --deck 12 --seed 1 [--ai]
    python3 tools/tcg/test/staged.py ORIGINAL.gbc ORIGINAL.sym [--cards 1 228] [--pages]
    python3 tools/tcg/test/practice.py ORIGINAL.gbc ORIGINAL.sym

## Changing the card game

`make tcg` after editing `tcg/`, then `make`. It needs rgbds 1.0.x beside Crimson's 0.5.2;
say where in `local.mk`: `TCG_RGBDS := $(HOME)/opt/rgbds-1.0.0/`.

## Bugs found on the way, and what they were

- AI card lists were read with the wrong bank mapped. Now `ReadAIList_DE/HL`.
- A screen shake during an attack crashed duels in Crimson but not standalone: Crimson
  leaves the HBlank interrupt selected in rSTAT, and TCG's shake lets interrupts nest.
  The swap now clears rSTAT.
- Damage digits lost their animations when "unused" ones were removed: they are used by
  computed number.

## Decisions

- Beast Triad is gone from this branch ("beast triad removed"), so nothing replaces or
  imports it.
- Two programs and a linker of our own instead of converting TCG to rgbds 0.5.2.
- Mid-duel saving is removed. Turning off during a duel loses only the duel.
- The soft reset buttons in a duel restart Crimson.
- Losing costs nothing.
- The Duel Case is a new item at the end of the list. It does nothing in the Battle Tower.
- The Deck Save Machine (60 decks in storage) is left out: it would need 5 KB of save space.
  The four deck slots and the auto deck machines are in.
- Dueling without a collection lends Charmander and Friends.
- The rgbds 0.5.2 archive in `rgbds/` is damaged (line ending conversion, 13 bytes
  short). The official download was used. The file was left alone.
