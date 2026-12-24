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
| M6 the clubs | done: 22 rooms, 10 buildings in 9 towns, the Dome at Indigo Plateau |
| M7 progression | done |
| M8 final checks | PyBoy and SameBoy, including an MBC30 duel across midnight |
| M9 the second game's cards and packs | done, see "The second game's cards" |

**Try it:** Dr. Mason's laboratory is the building left of the Cherrygrove Mart. He gives a
deck and the Duel Case.

## The second game's cards

All 220 cards of *Pokémon Card GB2: GR Dan Sanjou!* that the first game doesn't have are in,
with its seven booster packs. Their data, attacks, Powers, Trainers, animations and AI
rules come from the disassembly `poketcg2-master`, the texts from its English version.

- **IDs.** Cards need two bytes now. They are kept as words in the card game, and a saved
  deck has a ninth bit for each card behind the 60 bytes it always had.
- **Saves.** The card block grew from $400 to $500 bytes: version 2 in `engine/tcg/save.asm`.
  A save of version 1 is converted when it is loaded (`ConvertCardSave`), main copy or backup,
  and written as version 2 with the next save. An older build of the ROM can't read a
  version 2 save.
- **Packs.** Every opponent who gave two packs gives a third, one of Premier, Legends, Lost
  Isle, Assault, Flight, Rocket and Ambition. Mason has some of them after the medals, too.
- **Promotional cards.** The 30 cards that are in no pack come from the first win over an
  opponent and from the Challenge Cups. That includes those that only events or Card Pop!
  gave in the second game, and Computer Error, Hungry Snorlax and Cool Porygon.
- **Phantom cards.** Venusaur Lv64 and Mew Lv15 are the third and fourth Cup's prizes, and the
  second game's two, GR's Mewtwo and Lugia, the fifth and sixth's. No cable or infrared is needed.
- **What the text says, not what the original did:** attacks that switch the Defending
  Pokémon (Drag Off, Follow Me, Fascinate, Fox Fire, Bone Headbutt) respect Agility, Fly, Barrier
  and Transparency, like Lure here. In the original they only ask about the Benched Pokémon.
  Regrowth takes the effect of the Defenders it discards away, and Complete Recovery
  discards Energy cards only, not PlusPower and Defender.
- **Not in:** the second game's opponents, islands, coins and special duel rules.

`lockstep.py`, `staged.py` and `practice.py` compare with the first game's ROM and now find
differences that are on purpose: the damage calculation, the order of some animations and
the AI's estimates are the second game's, and the line in the middle of the duel screen is orange.

| Test | Result |
|---|---|
| `new_cards.py` | 291 attacks, Powers and Trainer cards of the new cards, each against its text: 0 wrong |
| `card_effects.py` | 971 attacks used, heads and tails: 0 wrong |
| `power_checks.py`, `trainer_checks.py` | 4,200 and 3,180 plays: 0 wrong |
| `turn_checks.py` | 600 turns: 0 wrong |
| `defence_checks.py` | 853 attacks (heads and tails) against each of 24 defences: 0 wrong |
| `odd_cases.py` | 1,580 unusual situations: 0 wrong |
| `ai_duels.py`, `--new --seeds 3` | 44 and 75 duels between two computer players: all to an end, by the rules |
| `monkey.py`, `--new --seeds 3` | 44 and 75 duels with random buttons: all to an end |
| `collection_checks.py`, `menu_checks.py` | all 448 cards in the collection, deck builder and album: 0 failures |
| `reward_checks.py`, `card_sources.py` | seven new packs drawn from; no card without a source |
| `club_checks.py`, `room_checks.py`, `town_checks.py` | 0 failures |
| `playthrough.py --medals` | Mason, the eight clubs, Ronald, Challenge Cup, Dome, Hall of Honor, save and load: 0 failures |

## Follow-up audit

The reference was [pret/poketcg at 3054a44](https://github.com/pret/poketcg/tree/3054a4465938cfd744bab6f976c090884561d433).
Its build passed the upstream checksum test. A forced source rebuild of the port
reproduced all 46 original banks before the fixes. An ordinary `make tcg` can
reuse current banks. Use `make -B -C tcg TCG_RGBDS=/path/to/bin/` for a forced rebuild.

The port still uses the TCG game's deck-specific AI. The following fixes can
change decisions and RNG use relative to the reference.

- Boss decks read their prize exclusion lists from the correct bank. Evolution
  and retreat scores ignore the separate flag for having an evolution.
- Professor Oak recognizes Basic Pokémon. Revive recognizes Kangaskhan. The Power
  Generator deck needs a valid Pokémon Trader target. Wonders of Science searches
  for Grass Energy. Full Heal considers the other side's sleep threats and checks
  attacks with the status temporarily cleared.
- Earthquake counts vulnerable Benched Pokémon against the other duelist's
  remaining prizes. Shift treats in-play Trainers as Colorless. Cowardice stops
  if no replacement is available.
- The Hall of Honor event now updates the AI's separate Legendary Cards byte.
  Loading a pre-fix collection also restores that byte without a save format change.
- Light Screen and Kabuto Armor halve the whole damage word. Healing animations
  target the recovering side. Duel setup preserves the option to skip waits with B.
- Moving past either Bench while pressing A opens the play area overview. The
  two overview positions used to index beyond the cursor and jump tables.
- The AI now checks the only attack on a single-attack Pokémon when judging
  readiness, both in the Arena and on the Bench. Energy scoring still considers
  attack costs and boss adjustments at the deck's Energy target. Wonders of
  Science uses its Pokémon-first Pokédex ordering.

### Second audit

Read all of the AI, checked upstream's
[list of bugs](https://github.com/pret/poketcg/blob/master/bugs_and_glitches.md) against
it, and tried every attack against the text on its card. Everything on that list that
concerns this port is fixed now. `*` marks what is on the list; the others were found here.

The AI broke the rules, or acted without sense:

- `*` It retreated in spite of Victreebel's Acid, and used Cowardice in the turn Tentacool
  was played.
- `*` After playing PlusPower and then evolving, it could attack with a Pokémon Power (Doduo
  and Dodrio). The choice is forgotten when the Arena card changes, and checked before use.
- Energy Retrieval and Super Energy Retrieval could be paid for with the card being played.
- `*` Energy Trans for a retreat came after the retreat. It comes before now, and not if the
  card can't retreat anyway.

The AI judged wrongly:

- `*` The retreat lists of 15 decks were never read. `*` Mew Lv8 looked up the other side's
  card in its own deck. `*` Sam compared a deck index with a card ID.
- `*` Evolving did not count the HP gained. `*` Energy that lets a Benched card knock out
  counts now, with more for the Arena card.
- `*` Shift counts types that Pokémon have changed to. Cowardice was not found behind a
  Pokémon with a lower card ID.
- `*` Full Heal is for a card that could then attack, or that the AI would then retreat.
- Defender was never used against 10 damage. PlusPower was played for attacks without any.
- Energy Removal looked for the Active Pokémon's Energy in an empty place. Gust of Wind tried
  its attacks on the wrong card.
- "Energy needed in the hand" was found for attacks that needed none.
- The Legendary Articuno deck took no Energy in the hand for 255 and kept Professor Oak.
  Pokémon Breeder compared Dragonite's damage in HP with a number of counters.

What one sees:

- `*` Big Lightning and Dive Bomb have their missing and misplaced tiles. `*` Misspelled
  texts, on cards and in duels.
- `*` The medals in the clubs' entrances. `*` Under the Water Club, and six other rooms, the
  darkness had two colours. Both are in `clubs.py`.
- The TCG signs in Goldenrod had a pink line from Cherrygrove's bricks.
- Moving past a Bench in the play area made no sound since the fix above.

### Third audit: Trainers, Pokémon Powers and what happens between turns

Every Trainer card and every Power was read against the text on its card, and played on
random tables with real buttons and a lot of backing out. That and the rules between turns
found these, all of them the original's:

- PlusPower added to Zapdos's Peal of Thunder, which is a Power and not an attack; Growl,
  Pounce, Snivel and Minimize reduced it. Defender was already left out.
- Lure (Victreebel, Ninetales) switched a Pokémon that Agility, Fly, Barrier, Neutralizing
  Shield or Transparency protects from all effects of attacks. Whirlwind never did.
- Lure could not get a benched Mew Lv8 or Haunter Lv17 even under Toxic Gas.
- PlusPower added 10 to an attack that Resistance had brought down to nothing.
- Energy Removal said that the opponent's *Active* Pokémon had no Energy when nobody had.

The trainer card has a page with the medals now (`engine/tcg/medals_page.asm`, pictures by
`tools/tcg/medals.py`), after the badges and from the first medal on.

### Coverage

| Check | Result |
|---|---|
| Linked card data and CPU effect lookup | 228 records matched. All 629 entries in 316 distinct card-referenced lists resolved to the expected functions. This checks dispatch, not every function path. |
| Deck loading | 55 table entries loaded on both sides, including the three 30-card starter extras. The original Reshuffle list has three unused cards beyond its playable 60. |
| Visual comparisons | The final build matched all 2,280 RGB screen comparisons covering 228 cards. Two required frame alignment. All 284 practice duel screenshots passed through turn 14. |
| AI regression cases | For decks 46 and 47 with seed 1, all turn states, 272 animation events and both results matched. Strict event traces differ by three extra AI checks for Pidgey's Whirlwind and Meowth's Pay Day, both single-attack cards. |
| Full matches | Sam's normal deck and decks 9 through 52 all finished in the updated Crimson ROM with the game's AI on both sides. The player side won 19 and lost 26. All 45 post-duel checks passed across the five test maps, including tiles, palettes and memory. |
| Player controls | Four separate normal matches used button inputs on the player side with no forced outcomes. Decks 2, 9, 17 and 46 finished with losses and returned control to the player. All 400 aligned screen comparisons matched under the conditions below. |
| Towns and clubs | 11 town entrances and 31 reported door checks passed. All 22 room layouts, palettes, collision data and decoded tilesets matched a fresh conversion. The live VRAM and palette checks passed in all 22 rooms. |
| Collection | The first recipe at each of the ten deck machines built in slot two with exact deductions. Both new and previously saved Hall of Honor progress activated the AI flag. |
| Saves | 185 layout and recovery checks passed. Interrupting saves at 11 sampled points always recovered a consistent state. A new save from the immediate pre-port commit `228b68478` loaded and kept new cards. Version 7 saves were rejected by both that commit and the port. |
| Attacks against their text | `card_effects.py`: 573 attacks used, none wrong, with every coin heads, tails and heads then tails. Damage, conditions, Energy, both Benches, hand and recoil are what the cards say. Devolution Beam is in `staged.py` only, and Mystery Attack only has to end the turn. |
| Trainers | `trainer_checks.py`: all 34 on random tables, 2,040 plays with a lot of backing out |
| Powers, evolving, Energy, retreating | `power_checks.py`: all 26 Powers, with Toxic Gas and conditions, and discarding Dolls and Fossils |
| Protection from attacks | `defence_checks.py`: 413 uses of attacks against each of 24 protections |
| Between turns | `turn_checks.py`: poison, sleep, paralysis, PlusPower, Defender, Knock Outs and the end of the duel |
| Special cases | `odd_cases.py`: Lure, Peal of Thunder, Energy Burn, Destiny Bond, Mirror Move, and both Metronomes with every attack |
| Players who press anything | `monkey.py`: a whole duel against each of 44 decks |
| AI decisions | `ai_logic.py`: 70 questions, one table each. 32 of them have the wrong answer in the build from before the second audit. |
| Integration | 20 baseline duel returns, 50 memory stress rounds and five post-fix duel returns across different maps passed. The story test with `--tries 0` scripted duel wins through the Hall of Honor and used real rewards and save reloads. Separate tests played full duels. |
| MBC30 | Before the cursor and AI follow-up, SameBoy ran the original cartridge header with a cycle-based RTC. A 34-turn duel rolled into the next day and returned to the club with the deck intact. |

The four button replays used the integrated CardDuel special and a fresh game.
The player selected an Active Pokémon, skipped the initial Bench, opened the
play area with Select and pressed Down+A. The reference received Down alone
to avoid its menu bug. Gene's reference instance also had the prize exclusion
comparison corrected in memory to align his opening hand. The other three used
the original AI. The comparison waited for prompts to settle and aligned cursor
blinks. It sampled the screens at input points, so transient frames between
inputs remain outside this check.

This follow-up covered part of the long two-seed staged run and part of the AI
campaign. The tables below describing the initial port are historical.

Additional checks to run after building the ROM and its graphics in the same tree

    python3 tools/tcg/test/card_logic.py ORIGINAL.gbc ORIGINAL.sym
    python3 tools/tcg/test/ai_logic.py
    python3 tools/tcg/test/card_effects.py          # after make tcg-standalone
    python3 tools/tcg/test/ai_duels.py              # likewise, and the next six
    python3 tools/tcg/test/trainer_checks.py
    python3 tools/tcg/test/power_checks.py
    python3 tools/tcg/test/defence_checks.py        # takes an hour. --only CASE
    python3 tools/tcg/test/turn_checks.py
    python3 tools/tcg/test/odd_cases.py
    python3 tools/tcg/test/monkey.py
    python3 tools/tcg/test/staged.py ORIGINAL.gbc ORIGINAL.sym --pages --exact
    python3 tools/tcg/test/staged.py ORIGINAL.gbc ORIGINAL.sym --turn   # the AI's turn differs now
    python3 tools/tcg/test/swap_checks.py opponents
    python3 tools/tcg/test/room_checks.py
    python3 tools/tcg/test/town_checks.py
    python3 tools/tcg/test/mbc30.py /path/to/SameBoy/build

The SameBoy test uses the Linux shared library and CGB boot ROM from
[SameBoy](https://github.com/LIJI32/SameBoy/tree/ea667ad79aa28409f034b1fd6da7304e1844750d).
With the GCC release build on this machine, `LD_PRELOAD=libmvec.so.1` was needed
for the library's vector math symbols.

## The towns

`tools/tcg/towns.py` put the buildings in (`--check` lists the doors). The owner approved the
previews on 2026-12-22. What differs from them:

- **Violet**: the Rock Club stands two blocks further left. The way north passes through
  what looked like trees in the preview.
  The trees cleared for its door shared a block with the roof of the house below, which
  lost its corner. Block $c7 (blank before) is grass above that roof now.
- **Cianwood**: the Fighting Club is above the Pokémon Center. The weather man lives where the
  preview had it.
- **Olivine**: the fence below the Water Club has a gap, and trees close off the empty
  strip behind it.
- **Mahogany**: one block of snow instead of ice, or everybody would slide past the door.
- **Indigo Plateau**: the way to the Dome is a doorway in the League building's lobby.

`TILESET_JOHTO` had no free tile. The sign took the place of three mirror images, which are
drawn with the flip attribute now; one brick of block $94 changed by a pixel. The set is
**full** now: with the shore blocks that `tools/ocean_water/build.py` adds it has 256 blocks.
Nine more tiles could be found the same way if need be. No block can be added, but $c8, $c9
and $ca are still blank.

## Not done or not known

- Physical cartridge hardware has not been tested. PyBoy still uses a temporary
  MBC5 header for its runs. Only the SameBoy test checks the real-time clock.
- The play time does not advance during a duel.
- Manual deck naming and every possible recipe have not been compared step by step.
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

- **Saving.** What the card game works on is the live card block, `sCardBlock` ($B800-$BCFF,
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
| Free ROM banks | 68 ($BC-$FF) | 1 ($FF). The card game has 60, $C0-$FB, with 3981 bytes free in them. Crimson's own share $FC-$FE, with 8.5 KB free |
| ROM0 free | 69 bytes | 72 bytes (`AskTimer`, which nothing called, went) |
| HRAM free | 8 bytes | 8 bytes |
| SRAM bank 2 free | 4490 bytes | 1920 bytes |
| SRAM and RAM labels moved | | none |

## Original port test results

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
| `town_checks.py`: on foot from each town's Pokémon Center to the club's door, in, and out again; and everything that could be reached in the towns before still can | 11 of 11 |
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
| GR's Mewtwo, Lugia (the same in the second game) | fifth and sixth Challenge Cup |
| the second game's other promotional cards | the first win over an opponent, `data/tcg/rewards.asm`, or a later Challenge Cup |
| Mewtwo Lv60 (other picture) | old man in the Psychic Club, for beating Murray |
| Jigglypuff Lv12, Super Energy Retrieval | Ronald, with 2 and 5 medals |
| Imakuni? | Imakuni?, for the 1st, 3rd and 6th win |
| Surfing Pikachu, Flying Pikachu, Surfing Pikachu (other picture) | Mr. Ishihara in the Rock Club, for Clefable, Ditto and Chansey |
| Pikachu Lv16 | girl in the Grass Club, for a Clefairy |
| Pikachu Lv16 (other picture) | collector in the Fighting Club, for five cards |
| Electabuzz Lv20 | man in the Lightning Club, for Electabuzz Lv35 |
| Arcanine Lv34 | woman in the Water Club, for a Lapras |
| Slowpoke Lv9 | boy in the Fire Club, for all loose Energy cards (3 medals) |

Later cups give a promotional card of the second game that the player has never had, and once
there is none left, one of all of these at random. `card_sources.py --list` has every card.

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
