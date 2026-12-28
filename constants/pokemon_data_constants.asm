; base data struct members (see data/pokemon/base_stats/*.asm)
DEF BASE_SPECIES     EQUS "(wBaseSpecies - wCurBaseData)"
DEF BASE_STATS       EQUS "(wBaseStats - wCurBaseData)"
DEF BASE_HP          EQUS "(wBaseHP - wCurBaseData)"
DEF BASE_ATK         EQUS "(wBaseAttack - wCurBaseData)"
DEF BASE_SPD         EQUS "(wBaseSpeed - wCurBaseData)"
DEF BASE_SAT         EQUS "(wBaseSpecialAttack - wCurBaseData)"
DEF BASE_SDF         EQUS "(wBaseSpecialDefense - wCurBaseData)"
DEF BASE_TYPES       EQUS "(wBaseType - wCurBaseData)"
DEF BASE_TYPE_1      EQUS "(wBaseType1 - wCurBaseData)"
DEF BASE_TYPE_2      EQUS "(wBaseType2 - wCurBaseData)"
DEF BASE_CATCH_RATE  EQUS "(wBaseCatchRate - wCurBaseData)"
DEF BASE_EXP         EQUS "(wBaseExp - wCurBaseData)"
DEF BASE_ITEMS       EQUS "(wBaseItems - wCurBaseData)"
DEF BASE_ITEM_1      EQUS "(wBaseItem1 - wCurBaseData)"
DEF BASE_ITEM_2      EQUS "(wBaseItem2 - wCurBaseData)"
DEF BASE_GENDER      EQUS "(wBaseGender - wCurBaseData)"
DEF BASE_UNKNOWN_1   EQUS "(wBaseUnknown1 - wCurBaseData)"
DEF BASE_EGG_STEPS   EQUS "(wBaseEggSteps - wCurBaseData)"
DEF BASE_UNKNOWN_2   EQUS "(wBaseUnknown2 - wCurBaseData)"
DEF BASE_PIC_SIZE    EQUS "(wBasePicSize - wCurBaseData)"
DEF BASE_PADDING     EQUS "(wBasePadding - wCurBaseData)"
DEF BASE_GROWTH_RATE EQUS "(wBaseGrowthRate - wCurBaseData)"
DEF BASE_EGG_GROUPS  EQUS "(wBaseEggGroups - wCurBaseData)"
DEF BASE_TMHM        EQUS "(wBaseTMHM - wCurBaseData)"
DEF BASE_DATA_SIZE   EQUS "(wCurBaseDataEnd - wCurBaseData)"
DEF BASE_ABILITIES      EQUS "(wBaseAbility1 - wCurBaseData)"
DEF BASE_ABILITY_1      EQUS "(wBaseAbility1 - wCurBaseData)"
DEF BASE_ABILITY_2      EQUS "(wBaseAbility2 - wCurBaseData)"
DEF BASE_ABILITY_3 EQUS "(wBaseAbility3 - wCurBaseData)"

; AbilityFlags values (see data/abilities/flags.asm)
DEF ABILFLAG_NO_COPY       EQU %00000001
DEF ABILFLAG_NO_TRACE      EQU %00000010
DEF ABILFLAG_NO_SWAP       EQU %00000100
DEF ABILFLAG_NO_SUPPRESS   EQU %00001000
DEF ABILFLAG_IGNORABLE     EQU %00010000
DEF ABILFLAG_NO_TRANSFORM  EQU %00100000
DEF ABILFLAG_NO_INTIMIDATE EQU %01000000

; Personality byte bit masks (party/box/battle struct Personality)
; bits 5-6: ability slot; bits 0-4: caught ball; bit 7 reserved
DEF ABILITY_MASK   EQU %01100000
DEF ABILITY_1      EQU %00100000
DEF ABILITY_2      EQU %01000000
DEF ABILITY_3 EQU %01100000

; caught ball (Personality bits 0-4), indexes CaughtBallItems,
; PartyMenuBallGFX and CaughtBallPalMap. 0 is a Poke Ball. Only append new
; entries.
DEF CAUGHT_BALL_MASK EQU %00011111
	const_def
	const CAUGHTBALL_POKE_BALL   ; 0
	const CAUGHTBALL_GREAT_BALL  ; 1
	const CAUGHTBALL_ULTRA_BALL  ; 2
	const CAUGHTBALL_MASTER_BALL ; 3
	const CAUGHTBALL_HEAVY_BALL  ; 4
	const CAUGHTBALL_LEVEL_BALL  ; 5
	const CAUGHTBALL_LURE_BALL   ; 6
	const CAUGHTBALL_FAST_BALL   ; 7
	const CAUGHTBALL_FRIEND_BALL ; 8
	const CAUGHTBALL_MOON_BALL   ; 9
	const CAUGHTBALL_LOVE_BALL   ; a
	const CAUGHTBALL_PARK_BALL   ; b
	const CAUGHTBALL_SAFARI_BALL ; c
DEF NUM_CAUGHT_BALLS EQU const_value

; gender ratio constants
DEF GENDER_F0      EQU 0 percent
DEF GENDER_F12_5   EQU 12 percent + 1
DEF GENDER_F25     EQU 25 percent
DEF GENDER_F50     EQU 50 percent
DEF GENDER_F75     EQU 75 percent
DEF GENDER_F100    EQU 100 percent - 1
DEF GENDER_UNKNOWN EQU -1

; wBaseGrowthRate values
; GrowthRates indexes (see data/growth_rates.asm)
	const_def
	const GROWTH_MEDIUM_FAST
	const GROWTH_SLIGHTLY_FAST
	const GROWTH_SLIGHTLY_SLOW
	const GROWTH_MEDIUM_SLOW
	const GROWTH_FAST
	const GROWTH_SLOW

; wBaseEggGroups values
	const_def 1
	const EGG_MONSTER       ; 1
	const EGG_WATER_1       ; 2 (Amphibian)
	const EGG_BUG           ; 3
	const EGG_FLYING        ; 4
	const EGG_GROUND        ; 5 (Field)
	const EGG_FAIRY         ; 6
	const EGG_PLANT         ; 7 (Grass)
	const EGG_HUMANSHAPE    ; 8 (Human-Like)
	const EGG_WATER_3       ; 9 (Invertebrate)
	const EGG_MINERAL       ; a
	const EGG_INDETERMINATE ; b (Amorphous)
	const EGG_WATER_2       ; c (Fish)
	const EGG_DITTO         ; d
	const EGG_DRAGON        ; e
	const EGG_NONE          ; f (Undiscovered)

; party_struct members (see macros/wram.asm)
DEF MON_SPECIES            EQUS "(wPartyMon1Species - wPartyMon1)"
DEF MON_ITEM               EQUS "(wPartyMon1Item - wPartyMon1)"
DEF MON_MOVES              EQUS "(wPartyMon1Moves - wPartyMon1)"
DEF MON_ID                 EQUS "(wPartyMon1ID - wPartyMon1)"
DEF MON_EXP                EQUS "(wPartyMon1Exp - wPartyMon1)"
DEF MON_STAT_EXP           EQUS "(wPartyMon1StatExp - wPartyMon1)"
DEF MON_HP_EXP             EQUS "(wPartyMon1HPExp - wPartyMon1)"
DEF MON_ATK_EXP            EQUS "(wPartyMon1AtkExp - wPartyMon1)"
DEF MON_DEF_EXP            EQUS "(wPartyMon1DefExp - wPartyMon1)"
DEF MON_SPD_EXP            EQUS "(wPartyMon1SpdExp - wPartyMon1)"
DEF MON_SPC_EXP            EQUS "(wPartyMon1SpcExp - wPartyMon1)"
DEF MON_DVS                EQUS "(wPartyMon1DVs - wPartyMon1)"
DEF MON_PERSONALITY        EQUS "(wPartyMon1Personality - wPartyMon1)"
DEF MON_HIDDEN_POWER_TYPE  EQUS "(wPartyMon1HiddenPowerType - wPartyMon1)"

; perfect DVs (15 in every stat)
DEF PERFECT_ATKDEF_DV EQU $ff
DEF PERFECT_SPDSPC_DV EQU $ff

; shiny/gender flags (party: Unused byte; box: PokerusStatus bits 6-7)
DEF MON_SHINY_FLAG EQU %10000000
DEF MON_MALE_FLAG  EQU %01000000
DEF MON_SHINY_FLAG_F EQU 7
DEF MON_MALE_FLAG_F  EQU 6
; ~2% shiny (5 out of 256)
DEF SHINY_PROBABILITY EQU 2 percent
; ~0.5% Pokerus (328 out of 65536), checked as a 16-bit value
DEF POKERUS_PROBABILITY EQU 328
DEF PKRUS_OFFSET_FROM_DVS EQU 2 + NUM_MOVES + 1
DEF MON_DVs                          EQUS "(wPartyMon1DVs - wPartyMon1)"
DEF MON_SHINY_GENDER_OFFSET_FROM_DVS EQUS "(MON_UNUSED - MON_DVs)"
DEF MON_PP                 EQUS "(wPartyMon1PP - wPartyMon1)"
DEF MON_HAPPINESS          EQUS "(wPartyMon1Happiness - wPartyMon1)"
DEF MON_PKRUS              EQUS "(wPartyMon1PokerusStatus - wPartyMon1)"
DEF MON_CAUGHTDATA         EQUS "(wPartyMon1CaughtData - wPartyMon1)"
DEF MON_CAUGHTLEVEL        EQUS "(wPartyMon1CaughtLevel - wPartyMon1)"
DEF MON_CAUGHTTIME         EQUS "(wPartyMon1CaughtTime - wPartyMon1)"
DEF MON_CAUGHTGENDER       EQUS "(wPartyMon1CaughtGender - wPartyMon1)"
DEF MON_CAUGHTLOCATION     EQUS "(wPartyMon1CaughtLocation - wPartyMon1)"
DEF MON_LEVEL              EQUS "(wPartyMon1Level - wPartyMon1)"
DEF MON_STATUS             EQUS "(wPartyMon1Status - wPartyMon1)"
DEF MON_UNUSED             EQUS "(wPartyMon1Unused - wPartyMon1)"
DEF MON_HP                 EQUS "(wPartyMon1HP - wPartyMon1)"
DEF MON_MAXHP              EQUS "(wPartyMon1MaxHP - wPartyMon1)"
DEF MON_ATK                EQUS "(wPartyMon1Attack - wPartyMon1)"
DEF MON_DEF                EQUS "(wPartyMon1Defense - wPartyMon1)"
DEF MON_SPD                EQUS "(wPartyMon1Speed - wPartyMon1)"
DEF MON_SAT                EQUS "(wPartyMon1SpclAtk - wPartyMon1)"
DEF MON_SDF                EQUS "(wPartyMon1SpclDef - wPartyMon1)"
DEF BOXMON_STRUCT_LENGTH   EQUS "(wPartyMon1End - wPartyMon1)"
DEF PARTYMON_STRUCT_LENGTH EQUS "(wPartyMon1StatsEnd - wPartyMon1)"

DEF NICKNAMED_MON_STRUCT_LENGTH EQUS "(PARTYMON_STRUCT_LENGTH + MON_NAME_LENGTH)"
DEF REDMON_STRUCT_LENGTH EQU 44

; caught data

DEF CAUGHT_TIME_MASK  EQU %11000000
DEF CAUGHT_LEVEL_MASK EQU %00111111

DEF CAUGHT_GENDER_MASK   EQU %10000000
DEF CAUGHT_LOCATION_MASK EQU %01111111

DEF CAUGHT_BY_UNKNOWN EQU 0
DEF CAUGHT_BY_GIRL    EQU 1
DEF CAUGHT_BY_BOY     EQU 2

DEF CAUGHT_EGG_LEVEL EQU 1

; maximum number of party pokemon
DEF PARTY_LENGTH EQU 6

; Breeding QoL: compatible parents produce an egg after a short, fixed walk.
DEF DAYCARE_EGG_STEPS EQU 64
; Keep species-specific hatch cycles, but advance them 16 times as often.
DEF EGG_CYCLE_STEPS EQU 16
assert EGG_CYCLE_STEPS > 0 && (EGG_CYCLE_STEPS & (EGG_CYCLE_STEPS - 1)) == 0
assert EGG_CYCLE_STEPS <= 256
assert DAYCARE_EGG_STEPS > 0 && DAYCARE_EGG_STEPS < 256

; boxes (Polished-style pointer storage; see docs/pc_storage_design.md)
DEF MONS_PER_BOX EQU 20
DEF NUM_BOXES    EQU 25
; PokeDB records are addressed as (pool 1-2, entry 1-MONDB_ENTRIES). Sections
; A/B/C only split them across banks.
DEF MONDB_ENTRIES_A EQU 143 ; fills one SRAM bank (143 * 57 bytes)
DEF MONDB_ENTRIES_B EQU 111 ; 143 + 111 = 254, the most for a one-byte number
DEF MONDB_ENTRIES_C EQU 0
DEF MONDB_ENTRIES   EQU MONDB_ENTRIES_A + MONDB_ENTRIES_B + MONDB_ENTRIES_C
if MONDB_ENTRIES > 254
	fail "MONDB_ENTRIES must fit in a byte (0 = null, $ff reserved)"
endc
if MONDB_ENTRIES * 2 < NUM_BOXES * MONS_PER_BOX + 8
	fail "PokeDB needs spare records beyond the logical box slots (copy-on-write reserve)"
endc

; savemon_struct members (see macros/wram.asm)
DEF SAVEMON_SPECIES     EQU $00
DEF SAVEMON_ITEM        EQU $02
DEF SAVEMON_MOVES       EQU $03
DEF SAVEMON_ID          EQU $07
DEF SAVEMON_EXP         EQU $09
DEF SAVEMON_STAT_EXP    EQU $0c
DEF SAVEMON_DVS         EQU $16
DEF SAVEMON_MOVES_HI    EQU $18 ; bits 0-5: move index bits 8-13; bits 6-7: PP Ups
DEF SAVEMON_HAPPINESS   EQU $1c
DEF SAVEMON_PKRUS       EQU $1d ; bits 0-5 pokerus; bit 6 male flag; bit 7 shiny flag
DEF SAVEMON_CAUGHTDATA  EQU $1e
DEF SAVEMON_LEVEL       EQU $20
DEF SAVEMON_PERSONALITY EQU $21
DEF SAVEMON_FLAGS       EQU $22
DEF SAVEMON_NICKNAME    EQU $23
DEF SAVEMON_OT          EQU $2d
DEF SAVEMON_CHECKSUM    EQU $37
DEF SAVEMON_STRUCT_LENGTH EQU $39
DEF SAVEMON_NAME_LENGTH EQU 10 ; stored nickname/OT bytes (terminator implied)

; SAVEMON_FLAGS bits
DEF SAVEMON_IS_EGG_F EQU 0
; bits 1-5: Hidden Power type (0 = default)
DEF SAVEMON_HIDDEN_POWER_SHIFT EQU 1
DEF SAVEMON_HIDDEN_POWER_MASK  EQU %00111110

; hall of fame
DEF HOF_MON_LENGTH EQU 2 + 2 + 2 + 1 + (MON_NAME_LENGTH + -1) ; species, id, dvs, level, nick
DEF HOF_LENGTH EQU 1 + HOF_MON_LENGTH * PARTY_LENGTH + 2 ; win count, party, terminator
DEF NUM_HOF_TEAMS EQU 30

; evolution types (used in data/pokemon/evos_attacks.asm)
	const_def 1
	const EVOLVE_LEVEL
	const EVOLVE_LEVEL_MALE
	const EVOLVE_LEVEL_FEMALE
	const EVOLVE_ITEM
	const EVOLVE_TRADE
	const EVOLVE_HAPPINESS
	const EVOLVE_STAT
	const EVOLVE_MOVE
	const EVOLVE_HOLDING
	const EVOLVE_PARTY

; EVOLVE_ITEM uses one byte, so newer items need a marker.
DEF EVOITEM_DUBIOUS_DISC EQU $ff

; EVOLVE_HAPPINESS triggers
	const_def 1
	const TR_ANYTIME
	const TR_MORNDAY
	const TR_DUSKNITE

; EVOLVE_STAT triggers
	const_def 1
	const ATK_GT_DEF
	const ATK_LT_DEF
	const ATK_EQ_DEF

; wild data

DEF NUM_GRASSMON EQU 7 ; data/wild/*_grass.asm table size
DEF NUM_WATERMON EQU 3 ; data/wild/*_water.asm table size

DEF GRASS_WILDDATA_LENGTH EQU 2 + (1 + NUM_GRASSMON * 3) * 3

; Safari Zone blocks that pick the encounter table (GetSafariZoneArea). Other
; grass uses the map's own.
DEF SAFARI_FOREST_GRASS_BLOCK EQU $E4 ; looks exactly like tall grass ($03)
DEF SAFARI_DIRT_BLOCK         EQU $A9
; terrace tops: the JOHTO mountain blocks $68-$72 count as rocky ground too
DEF SAFARI_CLIFF_FIRST_BLOCK  EQU $68
DEF SAFARI_CLIFF_LAST_BLOCK   EQU $72
DEF SAFARI_MUD_BLOCK          EQU $A7
DEF SAFARI_PUDDLE_BLOCK       EQU $F0
DEF SAFARI_SNOW_GRASS_BLOCK   EQU $97
DEF WATER_WILDDATA_LENGTH EQU 2 + (1 + NUM_WATERMON * 3) * 1
DEF FISHGROUP_DATA_LENGTH EQU 1 + 2 * 3

DEF NUM_ROAMMON_MAPS EQU 16 ; RoamMaps table size (see data/wild/roammon_maps.asm)

; treemon sets
; TreeMons indexes (see data/wild/treemons.asm)
	const_def
	const TREEMON_SET_CITY
	const TREEMON_SET_CANYON
	const TREEMON_SET_TOWN
	const TREEMON_SET_ROUTE
	const TREEMON_SET_KANTO
	const TREEMON_SET_LAKE
	const TREEMON_SET_FOREST
	const TREEMON_SET_ROCK
	const TREEMON_SET_ROCK_CAVE
	const TREEMON_SET_CITY_MID
	const TREEMON_SET_CITY_LATE
	const TREEMON_SET_ROUTE_MID
	const TREEMON_SET_TOWN_MID
	const TREEMON_SET_CANYON_LATE
	const TREEMON_SET_KANTO_LATE
	const TREEMON_SET_ROCK_WELL
DEF NUM_TREEMON_SETS EQU const_value

; treemon scores
	const_def
	const TREEMON_SCORE_BAD  ; 0
	const TREEMON_SCORE_GOOD ; 1
	const TREEMON_SCORE_RARE ; 2

; ChangeHappiness arguments (see data/happiness_changes.asm)
DEF const_value = 1
	const HAPPINESS_GAINLEVEL         ; 01
	const HAPPINESS_USEDITEM          ; 02
	const HAPPINESS_USEDXITEM         ; 03
	const HAPPINESS_GYMBATTLE         ; 04
	const HAPPINESS_LEARNMOVE         ; 05
	const HAPPINESS_FAINTED           ; 06
	const HAPPINESS_POISONFAINT       ; 07
	const HAPPINESS_BEATENBYSTRONGFOE ; 08
	const HAPPINESS_OLDERCUT1         ; 09
	const HAPPINESS_OLDERCUT2         ; 0a
	const HAPPINESS_OLDERCUT3         ; 0b
	const HAPPINESS_YOUNGCUT1         ; 0c
	const HAPPINESS_YOUNGCUT2         ; 0d
	const HAPPINESS_YOUNGCUT3         ; 0e
	const HAPPINESS_BITTERPOWDER      ; 0f
	const HAPPINESS_ENERGYROOT        ; 10
	const HAPPINESS_REVIVALHERB       ; 11
	const HAPPINESS_GROOMING          ; 12
	const HAPPINESS_GAINLEVELATHOME   ; 13
	const HAPPINESS_SHUCKS_RESERVE    ; 14
DEF NUM_HAPPINESS_CHANGES EQU const_value - 1

; significant happiness values
DEF BASE_HAPPINESS        EQU 70
DEF FRIEND_BALL_HAPPINESS EQU 200
DEF HAPPINESS_TO_EVOLVE   EQU 220
DEF HAPPINESS_THRESHOLD_1 EQU 100
DEF HAPPINESS_THRESHOLD_2 EQU 200

; PP
DEF PP_UP_MASK EQU %11000000
DEF PP_UP_ONE  EQU %01000000
DEF PP_MASK    EQU %00111111
