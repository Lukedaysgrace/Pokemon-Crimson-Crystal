# Double Battles: architecture and authoring guide

This document is both the design record for Crimson Crystal's double battle
system and the guide for creating double battle encounters. The authoring
section is near the end ("Creating double battles").

## 1. Starting point

The Crystal battle engine (and every Crimson addition on top of it) is built
around exactly two battlers. There is no battler index anywhere: every piece of
per-battler state exists twice, once with a `Player` name and once with an
`Enemy` name (`wBattleMon`/`wEnemyMon`, `wPlayerSubStatus1`/`wEnemySubStatus1`,
`wPlayerAbility`/`wEnemyAbility`, ...), and `hBattleTurn` selects which of the
two is the *user* and which is the *target*. The move engine reaches both
through `GetBattleVar`/`BATTLE_VARS_*_OPP`, `GetUserItem`/`GetOpponentItem`,
`GetUserSide`, and hundreds of direct `[wPlayerX]`/`[wEnemyX]` reads.

Measured on the `double-battles` branch base (`dcdab891`):

| System | Size |
| --- | --- |
| `engine/battle/` (core, effect commands, abilities, items, AI) | ~57,000 lines |
| Paired `wPlayer*`/`wEnemy*` WRAM variables | 91 pairs (WRAM0 + WRAMX bank 2) |
| Unpaired per-side state (`wBattleMon`, `wEnemyMon`, nicknames, party index, bit-per-side flags) | ~15 more |
| Free ROM | banks `$C7`-`$FF` entirely empty (57 banks) plus ~14 KB scattered |
| Free WRAM | WRAMX bank 5: 1,974 bytes; bank 2: 1,361 bytes; HRAM: 8 bytes |

Rewriting 57,000 lines of player/enemy code into indexed code would mean
re-deriving every custom Crimson mechanic and is the most likely way to break
them. The design below keeps every existing routine working unchanged and
moves the "which battler is this" question one level up.

## 2. Core idea: battler slots and the working pair

### 2.1 Battler positions

```
position 0  PLAYER_LEFT    side 0 (player)
position 1  ENEMY_LEFT     side 1 (enemy)
position 2  PLAYER_RIGHT   side 0
position 3  ENEMY_RIGHT    side 1

side    = position & 1
partner = position ^ 2
```

Singles battles only ever use positions 0 and 1.

### 2.2 Battler blocks

Every per-battler variable is listed once, as a `Player`/`Enemy` pair, in a
single table (`data/battle/double_battler_vars.asm`). From that table the
assembler generates:

* `DB_BATTLER_BLOCK_SIZE` - the size of one battler's saved state;
* `DBB_*` offsets for the fields doubles code needs to read directly (HP,
  status, level, species, nickname, ...);
* the load/store routine that copies one battler between its block and either
  the *player working area* (the existing `wPlayer*`/`wBattleMon*` addresses)
  or the *enemy working area* (`wEnemy*`/`wEnemyMon*`).

Four blocks (`wDBBattlers`, WRAMX bank 5) hold the state of every battler that
is not currently loaded.

### 2.3 The working pair

At any moment one player-side battler is loaded into the player working area
and one enemy-side battler into the enemy working area. The existing engine
only ever sees that pair, so every move effect, ability, item and AI routine
runs exactly as it does in singles. Before an action runs, the doubles layer
calls `DB_LoadPair(user, target)`; afterwards it stores the pair back.

`wDBLoadedPlayer`/`wDBLoadedEnemy` track which positions are loaded so a
switch of pair only copies what changed. The table is the single source of
truth; adding a new per-battler variable to the engine means adding one line
to it (an assert fails the build if a block outgrows its reserved space).

### 2.4 Side state stays put

Screens, Safeguard, Spikes/Sticky Web/Spider Web, toxic-slot bits, Recycle,
Knock Off and Syrup party memories, Supreme Overlord counters and the
party-slot bits of `wDisguiseBusted` belong to a *side*, not a battler. They
live in the working area permanently and are never copied, so both battlers on
a side automatically share them. Field state (weather, Trick Room, terrain-like
counters) is global and also never copied.

### 2.5 Ally targets: mirrored pairs

When a battler targets its ally (Earthquake and Surf hitting the partner, Heal
Pulse, Helping Hand-style moves), user and target are on the same side. The
doubles layer then loads the target into the *opposite* working area and
exchanges the two sides' side-state for the duration of the hit, so Reflect,
Light Screen, Safeguard and similar still protect the correct battler. The
flag `wDBMirror` records this; routines that write a working battler back into
a party struct (`UpdateBattleMonInParty`, `UpdateEnemyMonInParty`) skip the
write while mirrored, and the doubles layer resynchronises the party after the
pair is restored. Battle text omits the "Enemy" prefix for a mirrored
player-side mon.

### 2.6 Singles are unaffected

`wDoubleBattle` (WRAM0, cleared with the rest of the battle RAM) is zero in
singles. Every new code path is behind that flag and the singles turn loop
(`BattleTurn`) is untouched. The hooks added to shared routines are a flag
check or a `farcall` into the doubles bank that returns at once in singles.
The full singles regression suite (`tools/battletest/tests`, 430 tests) passes
unchanged.

### 2.7 Where the code lives

| File | Contents |
| --- | --- |
| `constants/double_battle_constants.asm` | positions, block size, action and target-category constants |
| `data/battle/double_battler_vars.asm` | the per-battler variable table and the side-state table |
| `data/moves/double_targets.asm` | target category of every move |
| `data/trainers/double_battles.asm` | trainers that always fight doubles |
| `data/trainers/tag_battle_pairs.asm` | trainers on the map who fight together as a tag battle |
| `engine/battle/double_battle.asm` | battle-start flags, script hooks, tag-team loading, block load/store, `DB_LoadPair` |
| `engine/battle/double_battle_turn.asm` | `DoDoubleBattle`: setup, action selection, ordering, execution, spread moves, faints, end of turn, replacements, experience |
| `engine/battle/double_battle_ui.asm` | target choice, doubles AI (targets, friendly fire, switching, items, replacements) |
| `engine/battle/double_battle_gfx.asm` | screen layout, pics, send-out ball throws, HUDs, HP bars, arrows/prompts, animation coordinate mapping |
| `engine/battle/double_battle_trainers.asm` | tag battles: both trainers' pics and names, and pairing trainers on the map |
| `engine/battle/double_battle_links.asm` | who caused an attraction, a Lock-On or a Mean Look (section 6); bench checks; moves learned by the battler outside the pair |
| `engine/battle/double_battle_boxes.asm` | boxes opened over the field: level-up stats, YES/NO, the list of moves to forget |
| `data/battle/narrow_font.asm` | 3x6 font used for HUD names |

`double_battle*.asm` without `links` and `boxes` are one ROM section ("Double Battle Engine"), so they
`call` each other directly and `farcall` everything else.

## 3. Turn structure in doubles

`DoBattle` hands over to `DoDoubleBattle` when `wDoubleBattle` is set:

1. **Setup**: the four blocks are built (first two healthy party Pokémon on
   each side), the field is drawn and entry abilities run for every battler
   in Speed order. Double battles are trainer battles only; wild Pokémon
   always come one at a time.
2. **Action selection, player**: for each live player position (left, then
   right) the pair (position, a live foe) is loaded and the existing
   `BattleMenu` runs, after "What will X do?" in the text box and with an arrow over
   the Pokémon choosing. FIGHT opens the move list, then the target cursor if
   the move needs a target (D-pad moves it, A confirms, B goes back to the
   battle menu). PKMN switches that position (a Pokémon already on the field
   can't be chosen). PACK works as in singles.
3. **Action selection, AI**: for each live enemy position the AI picks a
   target and a move, then may switch or use an item instead (section 7).
   An item is used right away (items go before moves); a switch becomes that
   battler's action.
4. **Ordering**: switches first, then moves by priority bracket, then
   effective Speed. Comparisons reuse `AbilityCompareMovePriority` and
   `GetBattleEffectiveSpeeds` on the loaded pair, so Prankster, Gale Wings,
   Triage, Stall, Trick Room and Quick Claw behave as in singles. Quick Claw is
   rolled once per battler per turn; Speed ties are broken randomly.
   After each action, the engine updates effective Speed and reorders the
   remaining moves. Priority brackets and Quick Claw rolls stay fixed.
   Sucker Punch and flinching check whether the target has acted. Analytic
   and Protect check whether any other battler still has a move queued.
5. **Execution**: for each action in order, fainted or empty positions are
   skipped, targets are resolved (section 4) and for each target the pair is
   loaded and the existing `DoPlayerTurn`/`DoEnemyTurn` runs.
6. **Faints**: checked after every action. A fainted battler gets its cry,
   slide-out, text and experience share at once and its position becomes
   empty. Experience is split between the player Pokémon that faced it, as in
   singles. All battlers at 0 HP faint before the outcome is decided once
   (a loss wins over a win when both sides run out, as in singles).
7. **End of turn**: the singles end-of-turn routines run once per natural pair
   (left/left, then right/right). Weather, Trick Room, screens and Safeguard
   count down once, and their messages print once. Protect/Endure flags are
   cleared on all four battlers.
8. **Replacements**: empty positions are refilled at the end of the turn, the
   player choosing from the party and the AI choosing by matchup (section 7).
   Entry hazards and entry abilities run for each incoming battler; if one
   faints on entry (Spikes...), the refill runs again until no position can
   be filled.
9. **Victory/defeat**: a side loses when it has no battler on the field and no
   usable reserve. One Pokémon against two is supported throughout: the empty
   position is skipped everywhere. When the battle is decided the screen goes
   back to the singles layout for the trainer's slide-in and closing texts.

**Switching moves.** U-turn, Volt Switch and Flip Turn, Baton Pass, and the
phazing moves (Roar, Whirlwind, Dragon Tail, Circle Throw) only record the
switch while the move runs; it happens once the move is over, with the
doubles presentation (`DB_RunPendingSwitch`). The user (or, for phazing, the
target) switches in its own position: the player picks a reserve, the AI
picks one by matchup, a phazed side gets a random one, and a battler dragged
in doesn't act that turn. Baton Pass passes stat stages, the passable
substatus and the Substitute. Natural Cure and Regenerator apply on every
kind of switch-out.

**Pursuit.** When a battler switches out by choice, each foe that chose
Pursuit and hasn't moved yet hits it first, at double power and without an
accuracy roll, and that is its move for the turn. If the leaving Pokémon
faints, the switch is off and the position is refilled at the end of turn.

**Locked moves.** Rollout, and the second turn of Fly, Dig and the other
charging moves, keep the target chosen when they started (the target prompt
doesn't appear). If that foe is gone the move goes to the other foe; if no
foe is left, "<USER> has no target!" ends the move: a Fly or Dig user comes
back down and the lock ends. A freshly chosen move that finds no target
still spends its PP (Gen 5+); a later turn of a locked move doesn't.

**Residual and delayed effects** keep their real source and target: Leech
Seed heals the battler that planted it, Wrap/Bind damage stops when its user
leaves, Counter and Mirror Coat strike the foe that hit the user, and Future
Sight stores one strike per target position. A second cast can target a
different position while the first is pending. The strike can hit a replacement
even if the caster has left the battle. Only the caster can receive a Moxie
boost or take Life Orb recoil for that hit. Bide remembers the last direct
attacker across both storage turns, including a partner that hit the user.
Counter and Mirror Coat each remember their own last hit from a foe
(`wDBFoeHitSrc`), so the other foe's or the partner's hit in between doesn't
make them fail.

## 4. Move targeting

`data/moves/double_targets.asm` gives every move a target category. It is
generated from Generation 9 targets by move name, so a move that Crimson made
single-target in singles (Air Cutter, Razor Leaf, Twister, Bubble, Acid, Icy
Wind...) gets its spread behaviour back in doubles only; singles never read
this table.

| Category | Meaning | Moves |
| --- | --- | --- |
| `TARGET_SELECTED` | one battler, chosen (a foe by default; the ally can be chosen) | everything not listed below |
| `TARGET_FOE_ONLY` | one chosen foe | Curse from a Ghost type |
| `TARGET_BOTH_FOES` | every foe on the field | Razor Wind, Tail Whip, Leer, Growl, Acid, Blizzard, Razor Leaf, String Shot, Swift, Poison Gas, Bubble, Rock Slide, Cotton Spore, Powder Snow, Icy Wind, Sweet Scent, Twister, Dazzling Gleam, Disarming Voice, Struggle Bug, Hyper Voice, Mortal Spin, Heat Wave, Snarl, Air Cutter, Incinerate, Eruption, Water Spout |
| `TARGET_ALL_OTHERS` | every battler but the user | Surf, Earthquake, Selfdestruct, Explosion, Magnitude, Bulldoze, Discharge, Lava Plume, Petal Blizzard |
| `TARGET_ALL` | every battler | Haze, Perish Song |
| `TARGET_USER` | the user (no target prompt) | stat boosts, recovery, Protect/Detect/Endure, Substitute, Baton Pass, Wish, Rest... |
| `TARGET_USER_SIDE` | the user's side | Mist, Light Screen, Reflect, Heal Bell, Safeguard |
| `TARGET_FOE_SIDE` | the foes' side | Spikes, Toxic Spikes, Stealth Rock, Sticky Web, Spider Web |
| `TARGET_FIELD` | the whole field | Sandstorm, Rain Dance, Sunny Day, Hail, Trick Room |
| `TARGET_RANDOM_FOE` | a random foe, not chosen | Thrash, Petal Dance, Outrage, Raging Fury, Struggle |

Curse checks the user's type at selection and again at execution. A non-Ghost
uses it on itself. `TARGET_ALLY` and `TARGET_USER_OR_ALLY` are reserved for
moves such as Helping Hand and Acupressure.

Rules:

* Spread moves hit each target in turn with its own accuracy roll, critical
  hit, type effectiveness and secondary effect, at 0.75x damage (rounded as
  Gen 5+ does: `(3 × damage + 1) / 4`). Life Orb recoil is taken once per
  move, not once per target. The move text,
  PP use and the user's "charge" checks happen once; if the user can't move
  (sleep, paralysis, flinch, confusion) no target is hit.
* A single-target move whose foe has fainted or left goes to the other foe.
* Lightning Rod and Storm Drain draw single-target Electric and Water moves.
  The fastest eligible holder in the current Speed order draws the move.
  The intended target and the user's partner both qualify. The user cannot
  draw its own move. Mold Breaker bypasses redirection and Neutralizing Gas
  suppresses both abilities.
* Reflect reduces physical damage and Light Screen reduces special damage,
  including Psyshock. They multiply damage by 2732/4096 in doubles and by
  1/2 in singles, rounding to nearest with ties down. Critical hits,
  Infiltrator and screen-breaking moves bypass the reduction.
* Protect and Detect block every move aimed at the protected battler for the
  rest of the turn, spread moves included.
* Earthquake and the like hit the user's ally (friendly fire) unless it is
  immune (Flying, Levitate...).

To change a move's category, edit `data/moves/double_targets.asm`.

## 5. Battle screen layout

The doubles screen is a dedicated layout. The text box loses its top blank
row (rows 13-17, text lines at rows 14 and 16), which gives the field one
more row:

```
   col 0     6      13    19
row 0  [E-L HUD][ E-L pic ][ E-R pic ]
    2           (7x7)      (7x7)
    4  [E-R HUD]
    6
row 7  [P-L pic][ P-R pic ][ P-L HUD  ]
        (6x6)    (6x6)     [ (12,7)   ]
   10                      [ P-R HUD  ]
   12                      [ (12,10)  ]
row 13 [------------ text box ------------]
```

* Every Pokémon pic is drawn full size from its original artwork. Every
  Pokémon that comes out (at the start, as a replacement, by a switch,
  U-turn/Baton Pass or phazing, either side) gets the singles send-out: the
  ball is thrown at its spot (a player's Pokémon in the ball it was caught
  in), pops open and the Pokémon appears (`DB_SendOutBallAnim`, which plays
  `ANIM_SEND_OUT_MON` mapped onto that position), with the shiny sparkles
  when it is shiny; foes then play their front-pic animation.
* Foe HUDs: name and gender, level (or status), HP bar. Player HUDs: name and
  gender, level (or status), HP bar, and current/max HP. There is no EXP bar
  in doubles (experience is still awarded and shown in text).
* Names use a compact 3x6 font, two letters per tile, so ten-letter names fit.
* Gender symbols are coloured as in the PC: a blue ♂ (colour 2 of the EXP
  palette) and a red ♀ (colour 1 of the HP bar palette), from the font's
  glyphs recoloured into bank 1 tiles `$a7`/`$a8` with each HUD draw.
* HP bars are green/yellow/red per Pokémon, so four bars can show four colours.
* An arrow marks the Pokémon choosing an action, and the selected target
  during target selection. "What will X do?" is printed in the dialogue box
  in the regular battle font (like every other battle message) before the
  battle menu opens over the right of the box. Beside the menu there are
  only seven columns, too few for a ten-letter name at full size, so the
  box stays empty there (with the weather icon), as in singles.
  The arrow is OAM entry 4: the menu weather icon owns entries 0-3.
* The battle menu box and battle text boxes use rows 13-17 like the text box
  (`DB_MenuBoxFixup`, `DB_TextboxFixup`, also for text printed with plain
  `PrintText`), so row 12 (the pics' bottom row and the right-hand player's
  HP numbers) stays visible. The move list needs rows 12-17 and covers it
  while open, as in singles.
* The move info box (type and category icons, power/accuracy, PP) sits a
  row higher in doubles (rows 7-11, `DB_MoveInfoBoxTighten`) with row 12
  blank beside the move list's edge, so it covers the whole left-hand player
  pic and its icons borrow that pic's palette. Opening and closing the box
  commit the palette and maps in the same VBlank to avoid a flash of icon
  colours on the backpic. Scrolling loads the next icons into the other
  VRAM bank and updates the cursor, icons and stats in one frame.
  The HP bar palettes stay unchanged.
* Transform and Imposter reload the copied species' colours when the
  picture changes, including when battle animations are off.
* HP bar palettes are left out of whole-screen colour flashes (Hail, Flash,
  Psychic...): their colour 1 is the red fill, so a remap would turn every
  bar red.

VRAM and palettes:

| Item | Where |
| --- | --- |
| E-L pic | bank 0 BG tiles `$00-$30`, palette 1 (the singles enemy slot) |
| P-L pic | bank 0 BG tiles `$31-$54`, palette 0 (the singles player slot) |
| P-R pic | bank 1 BG tiles `$ab-$ce`, palette 6 |
| E-R pic | bank 1 BG tiles `$cf-$ff`, palette 5 |
| HUD names/levels | bank 1 tiles `$89-$a6` |
| coloured ♂ / ♀ | bank 1 tiles `$a7` / `$a8` |
| red HP fills | bank 1 tiles `$80-$88` |
| ability banner | bank 1 tiles `$00-$3f` in doubles |
| HP bar colours | palette 2 (green/red), 3 (yellow) |

Animations: moves are scripted for the singles pic spots. In doubles each
object's position is mapped onto the battlers actually involved (the foe spot
moves to the target or user on the far side, the player spot to the one on
the near side, and points between are blended), so projectiles travel from
the real user to the real target (positions are blended by horizontal position between
the two sides, so anything drawn on a pic stays on it). Substitute, Minimize,
Transform, Beat Up and Illusion's reveal draw into the right battler's pic
slot, including the VRAM bank 1 slots. The head/feet sprites some animations
lift out of a pic (Tackle, Body Slam, Growl...) are copied from the battler
involved, in its own VRAM bank and colours. Colour effects (flashes, fades,
tints of the user or target) use that battler's own palette. Effects that
slide a pic on or off its singles spot hide or show the battler's own pic.
Effects that bounce or shake a battler by moving whole screen lines move its
side's lines (rows 0-6 for the foes, 7-12 for the player), so the partner on
the same side moves with it.

`tools/battletest/anim_sweep.py` (debug ROM) plays every move's animation for
all 12 user/target pairs (including ally targets) and checks the screen,
VRAM pics and palettes are restored afterwards; with `--frames` it also checks
every frame while each animation plays (tiles from the wrong VRAM bank,
stray tiles, colour changes on a Pokémon not in the move).

VRAM bank rules the screen code keeps:

* Cells that change VRAM bank (a right-hand pic appearing, the text box
  over row 12) only reach the screen with tiles and attributes
  together (`DB_CommitScreen`); tiles-only transfers are paused meanwhile.
* The VBlank BG map transfer (`UpdateBGMap`) writes in the bank it needs and
  then restores the bank the interrupted code had selected, because loading
  a right-hand pic keeps VRAM bank 1 selected for several frames.
* A foe's front-pic animation plays from a copy in bank 1 and ends there
  (`PokeAnim_DeinitFrames`); the send-out code then puts the pic's own slot
  back in one commit.
* Every HUD stays up during move animations (singles hide the attacker's,
  as Gen 2 does). A HUD is rebuilt with the BG map transfer off
  (`DB_DrawHUDInternal`), so it never shows blank or half drawn after an HP
  change.
* Closing the party menu or the bag reloads every pic on the field (the
  singles code reloads only the two in the working pair). A Mimikyu whose
  disguise is already busted gets its busted pic back (singles too).
* A box opened over the field (level-up stats, YES/NO, the moves to forget)
  has to send its attributes together with its tiles, when it opens and when
  it closes: use `DB_HoldTilemap`, `DB_ApplyTilemap` and `DB_CloseBox`. They
  do what singles always did outside a double battle.

## 6. Abilities, items and end of turn

* **Intimidate** lowers every live foe's Attack: its banner shows once,
  then each foe gets its own drop (a foe whose ability blocks it still
  shows its own banner). Other foe-targeting entry abilities visit each foe
  (`RunForAllFoes`).
* **Ability banners** go on the side of the battler whose ability it is. An
  ally target sits in the other side's working area (section 2.5), so a
  banner such as Levitate against a partner's Earthquake is placed by
  `wDBMirror`, not by the area (`AbilityBannerSide`); when both battlers of
  a side show one, the first is taken down before the second.
  The player's side gets the blue banner and the foes' side the red one, as
  in singles. Palette 5 (the singles red banner palette) holds the
  right-hand foe's pic in doubles, so foe banners use the HP bar palette's
  red, their stripe recoloured to it (`RecolorDoublesFoeBannerTile`).
  Banners lie over Pokémon pics in doubles, so a panel's slanted end is two
  sprites (`DoublesBannerCapSprites`: bank 1 sprite tiles 0-3, OAM entries
  36-39, the blue or red object palette) whose colour 0 is see-through,
  instead of a background tile whose white corner would cover the pic.
* **Lightning Rod / Storm Drain** redirect (section 4).
* **Shadow Tag, Arena Trap and Magnet Pull** trap from either foe position;
  **Cloud Nine** and **Neutralizing Gas** cover the whole field.
* **Heal Bell / Aromatherapy** also cure the partner on the field, and
  **Mist** protects both battlers of the side.
* **Magic Bounce** on either foe can reflect a side hazard once. A holder
  in the middle of Fly or Dig leaves the check to its partner. For moves
  like Growl and Poison Gas, each holder reflects the move at both opponents.
  Each opponent's protection and immunities apply independently.
* **Defiant and Competitive** respond to drops caused by foes. A partner's
  Bulldoze can lower Speed without triggering either boost.
* **Amulet Coin** arms when its holder enters, from either position.
* Contact abilities, Rough Skin, Static and the like resolve against the
  battler actually hit, because each hit runs on its own loaded pair.
* **Attract, Lock-On and Mean Look/Jaw Lock** keep singles' substatus flags,
  plus the position and party slot of the battler responsible
  (`wDBLoveSrc`, `wDBAimSrc`, `wDBTrapSrc`). They apply to that battler only
  and end when it leaves or faints (`DB_ValidateLinks`).
* What a spread move triggers for its user (Life Orb recoil, Moxie, Throat
  Spray) waits in `wDBMoveEndPending` until every target has been hit.
* A **Wish** belongs to the position: a replacement inherits it, the partner
  doesn't.
* "Is there anyone else to send out?" (`CheckAnyOtherAlivePartyMons`,
  `CheckAnyOtherAliveEnemyMons`) doesn't count the partner on the field.
* The weather animation plays once per turn.
* Held items, residual damage, Leftovers and berries resolve per battler in
  the per-pair end-of-turn passes; side and field effects tick once.
* Crimson's custom abilities and items keep their singles implementation:
  they see the loaded pair, which is always the battler acting and the
  battler it is acting on.

## 7. AI

For trainers, each enemy battler runs the normal `AIChooseMove` (all its
layers and difficulty flags) once against each live foe and aims at the foe
its best move scores highest against, so it picks the foe it can hurt most.
Then a doubles check: if the chosen move would also hit its partner
(Earthquake, Surf, Explosion...) and the partner isn't immune by type or
ability (Levitate, Volt/Water Absorb, Lightning Rod, Storm Drain, Motor
Drive, Dry Skin, Flash Fire), it switches to its best move that doesn't,
unless that move scores clearly worse.

Trainers also switch and use items with their normal singles AI
(`AI_SwitchOrTryItem`, so the class's switch flags and items apply). For that
decision each battler only sees the Pokémon it may bring in: the ones on its
own trainer's team in a tag battle, minus its partner's and the one its
partner is already switching to. A switch it decides
on becomes its action for the turn. In a tag battle the right-hand battler
decides everything (target, move, switch, item, replacement) as its own
trainer: that trainer's class, AI flags and two items, with only its own
team counted for the "highest level" item check. Replacements after a faint and the
Pokémon brought in by U-turn or Baton Pass are chosen by matchup: elite
trainers with their full bench scoring, others with the type-matchup tiers
(a reserve that resists the foes and hits them super-effectively first).

## 8. Known limitations

* Effects that move whole screen lines (bounces, shakes, waves) move both
  battlers on that side (section 5).
* Moves with no doubles meaning yet: Crimson has no Helping Hand, Follow Me,
  Wide Guard and similar, so the categories for them are unused. Eject
  Button and Red Card are retired items and keep their singles behaviour.
* Link battles, the Battle Tower, Safari Zone, the Bug-Catching Contest and
  all wild battles are always singles.

## 9. Creating double battles

A trainer battle is a double battle when one of these is set up before it
starts. Each one applies to the next battle only and is cleared afterwards.
Wild, link, Battle Tower, Safari, Bug Contest and tutorial battles ignore
them.

### Classes that always battle in doubles

Every trainer of a class listed in `DoubleBattleClasses`
(`data/trainers/double_battles.asm`) fights a double battle: TWINS and the
duo classes ACE DUO (Cooltrainer M + F), #FANS (#fan M + F), STUDENTS
(Schoolboy + School Girl) and GAL PALS (Lass + Picnicker). Their pics are
in `gfx/trainers/doubles/`. On the overworld, place the pair as the two
single-class sprites side by side (for example `SPRITE_COOLTRAINER_M_NEW`
and `SPRITE_COOLTRAINER_F_NEW` for an Ace Duo) and give both objects the same
`trainer` line, as the Twins do. Add new duo trainers under the class in
`constants/trainer_constants.asm` and their parties to the "Duo Class Trainer
Parties" section of `data/trainers/parties.asm`.

There are 18 duo trainers: 7 Ace Duos, 5 #fans pairs, 4 Students pairs
and 2 Gal Pals pairs. Each one was made from two trainers who used to fight
alone. Each object keeps its own `trainer` header and texts, but both headers
name the duo class/ID and the first trainer's `EVENT_BEAT_*` flag. The old
single-trainer parties and constants are still in place, so phone contacts
and other references keep working.

`<ENEMY>` prints "CLASS NAME" when both fit on one text box line (18 tiles),
and otherwise only the name (`PlaceEnemyClassAndName`). The 8-tile STUDENTS
and GAL PALS titles leave 9 tiles for the pair's names, so "STUDENTS BILLY&JUN"
and "GAL PALS BRI&CARI" both show in full. Duo names are 10 characters at most.

### Trainers that always battle in doubles

Add the trainer to `data/trainers/double_battles.asm`:

```
DoubleBattleTrainers:
	db TWINS, AMYANDMAY1
	db COOLTRAINERM, NICK
	db -1
```

The trainer's normal party is used, lead two first. Nothing else changes for
the trainer (line of sight, texts, rematches, flags), and every other trainer
stays singles. Give them at least two Pokémon (one works, as one against two).

### From a script

```
	doublebattle                 ; the next battle is a double battle
	loadtrainer COOLTRAINERF, BETH1
	startbattle
	reloadmapafterbattle
```

Tag battle (two trainers, one team each):

```
	tagbattle YOUNGSTER, MIKEY   ; the partner (implies doublebattle)
	tagwintext MikeyBeatenText   ; optional: the partner's line when beaten
	winlosstext JackBeatenText, 0
	loadtrainer SCHOOLBOY, JACK1 ; the first trainer
	startbattle
	reloadmapafterbattle
```

In a tag battle the first trainer sends to the left and uses its first three
Pokémon at most; the partner sends to the right with the rest of the six
slots. Each trainer only replaces and switches within its own side. The
partner's class and name appear in its send-out and withdraw texts, and its
`tagwintext` line (text in the same bank as the script) follows the first
trainer's at the end. The prize money is both trainers' prizes added together.

Both trainers' pics are on screen, side by side in the two foes' Pokémon slots:
they slide in, leave together before the Pokémon come out and come back
together at the end (`engine/battle/double_battle_trainers.asm`). The player's
backpic stands two tiles further left and the foes' ball row takes the top left
corner. The texts name the pair (`PairNames`):

| Trainers | Text |
| --- | --- |
| Same class | BIKERS DWAYNE / and HARRIS / want to battle! |
| Two classes | EXECUTIVE PROTON / and ROCKET GRUNT / want to battle! |
| Same class and name | ROCKET GRUNTS / want to battle! |

A class is left out where it would make its line longer than 18 tiles. Twins and
the duo classes are one trainer with one shared pic, so they keep the usual
screen.

### Trainers on the map who fight as a pair

Add both trainers to `data/trainers/tag_battle_pairs.asm`:

```
TagBattlePairs:
	tag_pair FISHER, JUSTIN, FISHER, HENRY
	db -1 ; end
```

Nothing changes in the map script: each trainer keeps its own `trainer` line,
event flag, texts and party. When one of them spots the player (or is talked
to), the other joins in if either

* they stand right next to each other. The one who spotted the player walks up;
  the partner speaks from where it stands, so give such pairs a short sight
  range (1 or 2); or
* the partner has the player in its own line of sight and range too, from
  another side. Then it walks up as well, like Gen 3: first trainer "!", walk,
  text, then second trainer "!", walk, text. The second trainer's encounter
  theme starts from the beginning, even if both have the same one. For two trainers facing each other
  across a path, give both enough range to reach the tiles between them.

Otherwise the trainer battles alone, and so does its partner later. That also
happens if the partner is hidden by its event flag or was already beaten.
In the battle both say their beaten lines, and winning marks both as beaten.
Phone rematches are separate scripts and stay singles.

The macros are in `macros/scripts/events.asm` (`doublebattle`, `tagbattle`,
`tagwintext`); they set one-shot values in WRAMX bank 5 and save nothing.

### Testing

* Debug build (`make debug`): the battle tester's option page has a DOUBLE
  row. With it ON the tester builds a double battle from its four player and
  four enemy slots (empty second slots copy the first).
* Automated: `python3 tools/battletest/doubles.py tools/battletest/doubles_tests/*.yaml`
  runs the doubles tests in PyBoy (they use `player`..`player4`,
  `enemy`..`enemy4`, `move_script`/`move_script2`, `target_script`/
  `target_script2` with `el`/`er`/`pl`/`pr`, and `tag: [CLASS, id]` for a
  tag battle).
* `python3 tools/battletest/doubles_script_test.py` starts a New Game and
  runs `doublebattle` and `tagbattle`/`tagwintext` from an overworld script
  (`DebugDoublesScript`/`DebugTagScript`, debug ROM only).
* `python3 tools/battletest/anim_sweep.py [--frames]` checks every move
  animation in every position (section 5).
* `python3 tools/battletest/doubles_menu_check.py` compares the rendered
  field, palettes, maps and tile data after closing the party, summary
  and bag screens from either position. It also checks both move lists,
  the backpic, move icons and weather indicator for single-frame glitches.
* `python3 tools/battletest/doubles_redraw.py [--random N]` compares the field
  before every turn with what a full redraw makes of it, in the doubles tests
  or in random battles.
* `python3 tools/battletest/doubles_monkey.py [--grow] [--tag]` presses random
  buttons through the real menus (moves, targets, switches, summaries, the
  bag) and makes the same comparison, and checks the battlers against the
  parties.
* `python3 tools/battletest/singles_screens.py [--count N]` does the same for
  single battles: the field may not change when the party, summary or bag is
  opened and closed.
* `python3 tools/battletest/doubles_frames.py` replays the doubles tests at
  normal text speed and checks every frame of the screen: a cell showing a
  tile from the wrong VRAM bank (tile and attribute out of step), or a font
  or HUD tile inside a pic.
* `python3 tools/battletest/record_double.py out.mp4` records a six-against-six
  double battle with sound in auto mode (menus skipped);
  `python3 tools/battletest/record_double_menus.py out.mp4` records one played
  through the real menus ("What will X do?", the battle menu, the move list,
  the target cursor and the party menu for replacements).
