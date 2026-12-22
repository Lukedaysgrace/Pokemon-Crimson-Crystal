# The card game

Pokémon Trading Card Game (Game Boy) inside Crimson Crystal, as a side game. This file is
for changing it. What has been tested, what has not and why things are as they are is in
[tcg-port-progress.md](tcg-port-progress.md).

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
| SRAM bank 7 $B800-$BBFF | the cards, `sCardBlock` |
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
| `data/tcg/rewards.asm` | booster packs for each opponent |
| `data/tcg/characters.asm` | who looks like whom |
| `gfx/tcg/characters/`, `gfx/tilesets/tcg/`, `data/tilesets/tcg/` | the art |

All sprite IDs are taken, so in the clubs' map group some IDs show other people:
`GetCardClubSprite` (`engine/tcg/characters.asm`) looks up map and sprite ID in
`data/tcg/characters.asm`. Palette slot "rock" is skin and white there.

The art and the club members' maps were made from the original by scripts in `tools/tcg/`
(`clubs.py`, `characters.py`, `duelists.py`, and `medals.py` for the trainer card). They overwrite what they made, so change
either the script or the result, not both. `duelists.py --characters` leaves the maps alone.

### Add a duelist

1. In the map: `card_duelist MyName, TCG_SOMETHING_DECK` as the whole script, and the texts
   `MyNameAskText` (ends in a question), `MyNameNoText`, `MyNameYesText`, `MyNameWonText`,
   `MyNameAfterText`, `MyNameLostText` and `MyNameAgainText`.
2. An `object_event` for them. For a TCG character, also a line in `data/tcg/characters.asm`
   (or in the tables of `duelists.py`).
3. Their packs are those of the deck, in `data/tcg/rewards.asm`.

The opponent's name, picture, music and number of prizes belong to the deck: they are in
`tcg/src/data/duel/duel_configurations.asm`.

### Change a deck

Decks are in `tcg/src/data/decks.asm`, 60 cards each. Then `make tcg` and `make`. The AI has rules
for some decks by name (`tcg/src/engine/duel/ai/decks/`): cards to keep, what to evolve
first. A changed deck plays well without them, but check that the lists don't name cards
that are gone.

### Move a club

Where a club's exit leads is one line in `constants/tcg_constants.asm`:
`card_club_town ROCK_CLUB, VIOLET_CITY, 8` is warp 8 of Violet City. That town needs a
`warp_event` back to `TCG_ROCK_CLUB_ENTRANCE, 1`. The buildings were made by
`tools/tcg/towns.py`; blocks with the sign are $f8-$fb in `TILESET_JOHTO` and $b4-$b6 in
`TILESET_JOHTO_MODERN`. What the signs say is in `engine/tcg/town_signs.asm`. The town name shown for the club is its landmark in
`data/maps/maps.asm`.

### Special scenes

- `TcgChallengeHall`: three duels with random club members. `PickCupOpponent` chooses one
  and makes the map's fifth object look like them. Prizes: `GetCupPrize`.
- `TcgPokemonDome`: four Grand Masters and Ronald. Losing means starting over.

## Building

`make` builds Crimson with the banks as they are. After changing anything in `tcg/`:

    make tcg TCG_RGBDS=/path/to/rgbds-1.0.0/     # or put TCG_RGBDS in local.mk
    make

The linker drops whatever nothing reaches, and stops at a pointer that is used without
its bank. If that is on purpose, `far A -> B` in `tcg/layout.txt` says so. If a bank is
full, move a file to another bank there.

## Tests

In `tools/tcg/test/`, with PyBoy. Those marked * compare with the original ROM and need it.

| | |
|---|---|
| `swap_checks.py junk`, `duels`, `save` | does Crimson come back exactly as it was |
| `collection_checks.py` | cards, starter decks, saving, power loss |
| `club_checks.py` | every door, person, trade, the Cup and the Dome |
| `town_checks.py` | on foot to every club's door and back out |
| `playthrough.py` | from the starter deck to the Hall of Honor, really dueling |
| `card_logic.py` *, `ai_logic.py` | single routines: effects found, damage, the AI's decisions |
| `card_effects.py` | does every attack do what its card says |
| `trainer_checks.py`, `power_checks.py` | every Trainer and Power on random tables, against its text, and backing out |
| `defence_checks.py`, `turn_checks.py`, `odd_cases.py` | attacks against protections, what happens between turns, special cases |
| `monkey.py` | whole duels with random buttons |
| `ai_duels.py` | the AI against itself with every deck, with each action checked against the rules |
| `room_checks.py` | are the clubs' tiles and colours in video memory the ones in the files |
| `card_sources.py` | can every card be had (`--list` says where) |
| `lockstep.py` *, `staged.py` *, `practice.py` * | is the card game still the original |
