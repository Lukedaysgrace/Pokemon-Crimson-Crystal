# The card game

Pokémon Trading Card Game (Game Boy) inside Crimson Crystal, as a side game. This file is
for changing it.

## Architecture

The card game is a second program. It has its own sources (`tcg/src/`, assembled with
rgbds 1.0.x), and our own linker turns it into finished 16 KB banks (`tcg/bin/`), which
Crimson only INCBINs (`tcg_banks.asm`). One of the two runs at a time:

1. A script calls a special (`engine/tcg/specials.asm`), after `opentext` or `refreshscreen`.
2. `RunTCG` (`engine/tcg/swap.asm`) puts Crimson's memory away and jumps to the card game.
3. The card game does one thing (`tcg/src/engine/modes.asm`: a duel, the deck builder,
   booster packs...) and returns a result.
4. The swap puts everything back, and the map is drawn again.

### Memory

| | While the card game runs |
|---|---|
| ROM | banks $C0 up. `tcg/bin/layout.txt` lists what is where |
| $4000 in every card game code bank | the *common block*, TCG's old home bank |
| WRAM $C000-$CFFF | the card game's. Crimson's is in WRAM bank 3 |
| WRAM $D000-$DFFF | bank 6, which is scratch in Crimson. Interrupts and calls between banks: $D700 |
| HRAM, registers | the card game's. Crimson's are in the section "TCG Swap", WRAM bank 4 |
| SRAM bank 7 $A000-$B7FF | scratch |
| SRAM bank 7 $B800-$BCFF | the cards, `sCardBlock` |
| SRAM bank 2 | the cards as saved: `sCardSave`, `sBackupCardSave` |

The Battle Tower uses WRAM bank 3, so there must be no duels in it.

The cards count once the player saves, like everything else (`engine/tcg/save.asm`). $100
bytes of the card block are Crimson's own notes: who has been beaten, trades made and so
on. `CARD_PROGRESS_*` in `constants/tcg_constants.asm` is their layout, and
`engine/tcg/progress.asm` reads and writes them. New `CARD_EVENT_*` go at the end.

## The clubs

| Files | |
|---|---|
| `maps/Tcg*.asm` | scripts and people |
| `macros/scripts/card_game.asm` | `card_duelist`, `card_club_master`, `card_trade` and others |
| `engine/tcg/visitors.asm` | Ronald and Imakuni? in the entrances |
| `data/tcg/rewards.asm` | booster packs and promotional card for each opponent |
| `data/tcg/characters.asm` | who looks like whom |
| `gfx/tcg/characters/`, `gfx/tilesets/tcg_*`, `data/tilesets/tcg_*` | the art |
| `maps/Tcg*.ablk`, `maps/Tcg*.pal` | blocks and colours of each room |

All sprite IDs are taken, so in the clubs' map group some IDs show other people:
`GetCardClubSprite` (`engine/tcg/characters.asm`) looks up map and sprite ID in
`data/tcg/characters.asm`. Palette slot "rock" is skin and white there.

To edit a room in Polished Map++, open its `maps/Tcg*.ablk`. It finds the tileset by the name of
its constant (`TILESET_TCG_ROCK_CLUB` is `tcg_rock_club`), so keep the files' names, and the room's
colours in the `.pal` beside the `.ablk`. Tiles $60-$7f belong to the text box: leave them empty.

### Add a duelist

1. In the map: `card_duelist MyName, TCG_SOMETHING_DECK` as the whole script, and the texts
   `MyNameAskText` (ends in a question), `MyNameNoText`, `MyNameYesText`, `MyNameWonText`,
   `MyNameAfterText`, `MyNameLostText` and `MyNameAgainText`.
2. An `object_event` for them. For a TCG character, also a line in `data/tcg/characters.asm`
   (or in the tables of `duelists.py`).
3. Their packs are those of the deck, in `data/tcg/rewards.asm`.

The opponent's name, picture, music and number of prizes belong to the deck: they are in
`tcg/src/data/duel/duel_configurations.asm`.

### Cards

There are 448 cards: the 228 of the first game ($01-$E4) and 220 of the second one ($100-$1DB,
`tcg/src/constants/card_constants.asm`). A card ID is a word everywhere in `tcg/src/`:
`cp16`, `cphl` and `dw`, never `cp BULBASAUR`. In Crimson's scripts a card is still a byte.
The few cards of the second game that somebody gives have a `TCG_NEW_CARD_*` in
`constants/tcg_constants.asm`, which is the ID less $100 (`TCG_MODE_NEW_CARDS`).

| | |
|---|---|
| `tcg/src/data/cards_gr.asm` | the second game's cards |
| `tcg/src/engine/duel/effect_commands_gr.asm`, `effect_functions_gr*.asm` | their attacks, Powers and Trainers |
| `tcg/src/text/text_gr*.asm` | their texts |
| `tcg/src/gfx/cards/gr/` | their pictures: the `.png` and a `.cardpal` with the palettes |
| `tcg/src/data/booster_packs.asm` | what is in which pack; which cards belong to a set is in the cards' own data, `; sets` |

Three cards have the name and level of another one but aren't the same: Moltres Lv37 (Dry Up),
Magnemite Lv15 (Magnet Move) and Meowth Lv14 (Clear Profit) are the second game's, `*_GB2_*`.

### Change a deck

Decks are in `tcg/src/data/decks.asm`, 60 cards each. Then `make tcg` and `make`. The AI has rules
for some decks by name (`tcg/src/engine/duel/ai/decks/`): cards to keep, what to evolve
first. A changed deck plays well without them, but check that the lists don't name cards
that are gone.

### Move a club

Where a club's exit leads is one line in `constants/tcg_constants.asm`:
`card_club_town ROCK_CLUB, VIOLET_CITY, 8` is warp 8 of Violet City. That town needs a
`warp_event` back to `TCG_ROCK_CLUB_ENTRANCE, 1`. Blocks with the sign are $f8-$fb in `TILESET_JOHTO` and $b4-$b6 in
`TILESET_JOHTO_MODERN`. What the signs say is in `engine/tcg/town_signs.asm`. The town name shown for the club is its landmark in
`data/maps/maps.asm`.

### Special scenes

- `TcgChallengeHall`: three duels with random club members. `PickCupOpponent` chooses one
  and makes the map's fifth object look like them. Prizes: `GetCupPrize`. The first four are
  fixed, then come the promotional cards that the player has never had, and then any of them.
- `TcgPokemonDome`: four Grand Masters and Ronald. Losing means starting over.
- `RocketHideoutB4F`: what is left of Team Rocket plays cards under the Celadon Game Corner.
  Eight ordinary `card_duelist`s with the Dark Pokémon and Great Rocket's cards, 6 Prizes and
  Rocket and Ambition packs. No medal, and they are in no Cup.

### The card counters

In the prize corners of Goldenrod's and Celadon's Game Corners, booster packs are sold for
`BOOSTER_PACK_COINS` (`constants/tcg_constants.asm`) each. `data/tcg/card_counters.asm` says which
ones are where: Lost Isle, Flight and Premier in Goldenrod, Legends and Assault in Celadon. Rocket
and Ambition have to be won, and aren't in `BoosterPackData` of `engine/tcg/card_counter.asm`, the
screen to choose one. A counter has up to three packs, as their pictures are all in VRAM. In a map:
`card_counter MyName, CARD_COUNTER_*` as the whole script, with the texts the macro lists.

The pictures in `gfx/tcg/packs/` are copies of `tcg/src/gfx/booster_packs/gr/`.

## Building

`make` builds Crimson with the banks as they are. After changing anything in `tcg/`:

    make tcg
    make

The linker drops whatever nothing reaches, and stops at a pointer that is used without
its bank. If that is on purpose, `far A -> B` in `tcg/layout.txt` says so. If a bank is
full, move a file to another bank there.

## Tests

In `tools/tcg/test/`, with PyBoy. Those marked * compare with the original ROM and need it.

| | |
|---|---|
| `swap_checks.py junk`, `duels`, `save` | does Crimson come back exactly as it was |
| `collection_checks.py` | cards, starter decks, saving, power loss, and with `--v1-rom` saves from before the second game's cards |
| `portrait_checks.py` | the duelists' portraits: every one with each expression against its .png, and what the opponent reacts to |
| `menu_checks.py` | the deck builder with all cards: every card's page, and a deck with cards of both games |
| `reward_checks.py` | what every opponent, pack and Challenge Cup gives |
| `new_cards.py` | the second game's cards one by one, against their texts (`new_cards.txt`) |
| `club_checks.py` | every door, person, trade, the Cup and the Dome |
| `rocket_checks.py` | the same for Team Rocket's room, the Rocket Hideout's B4F |
| `counter_checks.py` | the card counters: looking through the packs, and buying each one |
| `town_checks.py` | on foot to every club's door and back out |
| `playthrough.py` | from the starter deck to the Hall of Honor, really dueling |
| `card_logic.py` *, `ai_logic.py` | single routines: effects found, damage, the AI's decisions |
| `card_effects.py` | does every attack do what its card says |
| `trainer_checks.py`, `power_checks.py` | every Trainer and Power on random tables, against its text, and backing out |
| `defence_checks.py`, `turn_checks.py`, `odd_cases.py` | attacks against protections, what happens between turns, special cases |
| `monkey.py` | whole duels with random buttons |
| `screen_checks.py` | the same, with the duel's table compared each time with what drawing it anew makes of it |
| `ai_duels.py` | the AI against itself with every deck, with each action checked against the rules |
| `room_checks.py` | are the clubs' tiles and colours in video memory the ones in the files |
| `card_sources.py` | can every card be had (`--list` says where) |
| `lockstep.py` *, `staged.py` *, `practice.py` * | is the card game still the original. Since the second game's cards came in it isn't in every byte: its damage calculation, animations and AI are the second game's |

## The duelists' portraits

`tcg/src/gfx/duelists/NAME.png` is in color, 48x48 for each expression: normal, happy and sad, one
above the other. The player's and the link opponent's have only one. Each 8x8 block uses one of the
three palettes in `NAME.gbcpal` (12 colors, two bytes each as on the Game Boy Color), so a color in
the .png that isn't in one of them stops the build. The player's second
palette also colors the deck and hand icons between the portraits.

To add a duelist: the two files, a `NamePortrait` in `tcg/src/gfx.asm`, a `NAME_PIC` in
`npc_constants.asm`, and a line in `data/duel/portraits.asm` and in `DuelistPersonalities` in
`engine/duel/ai/expressions.asm`. The personality decides how much they show: `EMOTIONLESS` ones
only react to the result.
