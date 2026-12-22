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
| M3 every card, effect and animation | done |
| M4 collection, decks, boosters, saves | done |
| M5 the 40 opponents with sprites and dialogue | done (textbox portraits left out, see Decisions) |
| M6 the clubs | 22 rooms done. **Town doors wait for the owner's approval** of the sign and the first building |
| M7 progression | done inside the clubs. In the towns, with M6 |
| M8 final checks | done as far as an emulator without MBC30 goes. To do again after the towns |

**Try it:** talk to the scientist beside the counter in the Cherrygrove Pokémon Center. He
takes you to any of the eleven places; the way out of each leads back there. Start with
Dr. Mason, who gives a deck and the Duel Case. He is temporary.

## Next

1. The owner looks at `docs/assets/tcg-sign-preview.png`: the TCG sign and Dr. Mason's
   laboratory left of the Cherrygrove Mart. Nothing of it is in the game.
2. The owner looks at `docs/assets/tcg-towns-preview.png` too: the same sign in the other
   towns. Two-storey buildings are 2x2 blocks, copied from the town's Mart, Pokémon Center or
   house, with the door in the lower left block. Lower left block (x, y) in each map: Violet 13,12;
   Azalea 12,3; Ecruteak 15,7; Olivine 0,9; Cianwood 7,15; Blackthorn 12,14; Cherrygrove 9,1. One storey:
   Mahogany 1,2; Goldenrod Lightning Club 14,7. The Challenge Hall is the house without a
   door at 12,7. They replace trees, that house, another one without a door, and in Blackthorn and
   Cianwood open ground.
   Then: the sign's three tiles in `TILESET_JOHTO` and `TILESET_JOHTO_MODERN`, the blocks
   with their collision, and the doors. Each club needs a `warp_event` in its town and its
   line of `card_club_town` in `constants/tcg_constants.asm`.
3. Indigo Plateau: Route 23 has no room beside the path to the League building. Suggested:
   a door with the sign inside `IndigoPlateauPokecenter1F`, the lobby of that building, so that the Dome is
   a wing of it. The owner has not been asked yet.
4. Remove the scientist (`CherrygrovePokecenter1FCardGuideScript`).

## Not done or not known

- Only PyBoy has run this, with the header changed to MBC5 (it can't do 256-bank
  MBC3 cartridges). **Nothing has run on a second emulator with real MBC30 support or
  on hardware.** SameBoy was planned; building it needs the owner's permission.
- PyBoy's MBC5 copy has no clock, so the clock is argued, not measured: the card game
  writes the cartridge's $4000-$5fff in one place, always with 7, and never writes the
  latch at $6000-$7fff, so the clock keeps running underneath. A duel across midnight has
  not been tried for the same reason.
- The play time does not advance during a duel.
- Building a deck at a deck machine and naming a deck have been opened but not gone
  through step by step against the original.
- Nobody has listened to the sound. It is the original's code and data, unchanged.
- The clubs play Crimson's gym and town music. TCG's club music would have to be rewritten.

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
  ReceiveCard, CardStarterDeck, CardDeckMachine, CheckCardCollection, CheckCardDeck, CheckCardWin,
  CountCardMedals. Bank 3 has 2 bytes left for more, so the rest goes through `callasm`.
- **The clubs** are map group 27, tilesets 64 to 77. See [tcg-port.md](tcg-port.md).

### Space

| | Before | Now |
|---|---|---|
| Free ROM banks | 68 ($BC-$FF) | 15 ($F1-$FF), with 46 for TCG at $C0-$ED (limit 52). The clubs share out the rest |
| ROM0 free | 69 bytes | 72 bytes (`AskTimer`, which nothing called, went) |
| HRAM free | 8 bytes | 8 bytes |
| SRAM bank 2 free | 4490 bytes | 2432 bytes |
| SRAM and RAM labels moved | | none |

## What was tested

| Test | Result |
|---|---|
| The linker rebuilds the original TCG ROM from its own objects | identical but for the header |
| Same buttons in the original and the port, comparing all duel state and every picture | 8 decks, 400-800 presses each: no difference |
| Every card but the energies, each attack, Pokémon Power and Trainer card, on a staged table, 2 seeds, then random buttons: duel state, pictures, effects and animations | 807 runs, no difference |
| The AI using cards that only do something for it | 162 runs, no difference |
| Effect code reached by all this | 595 of 653 steps. 7 lists were never run; the original doesn't reach them either |
| Every page of all 228 cards | the same pictures |
| Last prize for both at once, both without Pokémon, no cards left to draw (each side) | 108 runs, no difference: win, loss, draw, sudden death |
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
| Every door of the 22 rooms, both ways | 31 of 31 |
| Everybody in the clubs, with a follower out: without cards; saying no; losing; winning; again. Trades with the card missing, only in a deck, there. Ronald, Imakuni?, the Challenge Cup and the Dome with every way to lose | as they should be |
| `card_sources.py` | all 228 cards can be had |
| `playthrough.py`: starter deck, 8 clubs, Ronald, Cup, saving and loading twice, with real duels (the computer plays both sides), from a new game and from the owner's save with 16 badges | 8 medals after 35 duels, 185 different cards. Every opponent was dueled for real, and one who won was beaten by decree the next time. The Cup, Dome and Hall of Honor were then run again from the 8 medals, because the first try gave up at the Dome after 20 losses: done, 0 failures. The party is as before |
| A duel left alone for an hour | everything as before |
| The owner's save of 2026-12-21, copied | loads as in the ROM from before the port. `pokecrystal-new.sav` offers no Continue in either |

Run them (PyBoy needed):

    python3 tools/tcg/test/swap_checks.py junk
    python3 tools/tcg/test/swap_checks.py duels
    python3 tools/tcg/test/swap_checks.py save
    python3 tools/tcg/test/collection_checks.py [--old-rom A_BUILD_FROM_BEFORE.gbc]
    python3 tools/tcg/test/club_checks.py
    python3 tools/tcg/test/card_sources.py
    python3 tools/tcg/test/playthrough.py [--save FILE]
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

- The Dome: people outside the screen don't exist for the overworld engine, so the Grand
  Masters stood still and Ronald's walk never ended. They come through the gate now.
- The Science Club's Joseph blocked the only way to Rick. He stands beside it.

## Where cards come from that are not in boosters

| Card | Source |
|---|---|
| Zapdos Lv68, Moltres Lv37, Articuno Lv37, Dragonite Lv41 | Hall of Honor, after the Dome |
| Mewtwo Lv60 | first Challenge Cup (3 medals) |
| Mew Lv8 | second Challenge Cup (5 medals) |
| Venusaur Lv64, Mew Lv15 (Card Pop! only in the original) | third and fourth Challenge Cup, after the Dome |
| Mewtwo Lv60 (other picture) | old man in the Psychic Club, for beating Murray |
| Jigglypuff Lv12, Super Energy Retrieval | Ronald, with 2 and 5 medals |
| Imakuni? | Imakuni?, for the 1st, 3rd and 6th win |
| Surfing Pikachu, Flying Pikachu, Surfing Pikachu (other picture) | Mr. Ishihara in the Rock Club, for Clefable, Ditto and Chansey |
| Pikachu Lv16 | girl in the Grass Club, for a Clefairy |
| Pikachu Lv16 (other picture) | collector in the Fighting Club, for five cards |
| Electabuzz Lv20 | man in the Lightning Club, for Electabuzz Lv35 |
| Arcanine Lv34 | woman in the Water Club, for a Lapras |
| Slowpoke Lv9 | boy in the Fire Club, for all loose Energy cards (3 medals) |

Later cups give one of eleven of these at random.

## Decisions

- Textbox portraits for the TCG characters are left out: 33 pictures for a detail the original
  doesn't have. In duels their portraits are there.
- No lobbies. Matthew, Brittany and Robert, who were in them, are in their clubs. The people who
  give cards, and Mr. Ishihara, are in the entrances. The Pupils' and Nikki's errands are gone.
- Ronald stays until beaten, or his cards could be lost for good.
- A lost Challenge Cup can be entered again at once.
- After the Dome, Ronald, Imakuni? and the Grand Masters give trainer packs.
- Medals work the deck machines without having to be put in first.
- Club rooms play the gym music, entrances the town's.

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
