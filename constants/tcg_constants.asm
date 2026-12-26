; The card game (tcg/). Addresses in it come from the linker.
INCLUDE "tcg/bin/entry.asm"

; [hVBlank]: the last entry of the table in home/vblank.asm
VBLANK_TCG EQU 7

; [hMobile]: anything but this and 0 is for the mobile adapter
TCG_OWNS_TIMER EQU $80

; first character of a name in TCG's half-width font
TCG_TX_HALFWIDTH EQU $06

; What to run: the same as in tcg/src/crimson/constants.asm.
	const_def
	const TCG_MODE_DUEL
; for the CardGameScreen special
	const TCG_MODE_DECKS
	const TCG_MODE_ALBUM
	const TCG_MODE_GLOSSARY
	const TCG_MODE_SETTINGS
; these have specials of their own
	const TCG_MODE_BOOSTERS
	const TCG_MODE_CARDS
	const TCG_MODE_STARTER_DECK
	const TCG_MODE_DECK_MACHINE
	const TCG_MODE_NEW_CARDS ; the rewards are TCG_NEW_CARD_*

TCG_MAX_REWARDS EQU 4

; the card collection, live and in the save file: tcg/src/sram.asm
CARD_BLOCK_SIZE EQU TCG_sCardBlockEnd - TCG_sCardBlock

; wTCGPlayerDeck: the deck chosen in the deck builder
TCG_PLAYERS_OWN_DECK EQU $ff
; lent to a player without one: CHARMANDER_AND_FRIENDS_DECK
TCG_LOAN_DECK EQU 5

TCG_DECK_SIZE EQU 60
TCG_NUM_DECKS EQU 4

; for the CardStarterDeck special
	const_def
	const TCG_STARTER_CHARMANDER
	const TCG_STARTER_SQUIRTLE
	const TCG_STARTER_BULBASAUR

; for the CardDeckMachine special
	const_def
	const TCG_FIGHTING_MACHINE
	const TCG_ROCK_MACHINE
	const TCG_WATER_MACHINE
	const TCG_LIGHTNING_MACHINE
	const TCG_GRASS_MACHINE
	const TCG_PSYCHIC_MACHINE
	const TCG_SCIENCE_MACHINE
	const TCG_FIRE_MACHINE
	const TCG_AUTO_MACHINE
	const TCG_LEGENDARY_MACHINE

; booster packs: tcg/src/constants/booster_constants.asm
	const_def
	const TCG_BOOSTER_ENERGY_RANDOM
	const TCG_BOOSTER_PREMIER_PACK
	const TCG_BOOSTER_LEGENDS_PACK
	const TCG_BOOSTER_LOST_ISLE_PACK
	const TCG_BOOSTER_ASSAULT_PACK
	const TCG_BOOSTER_FLIGHT_PACK
	const TCG_BOOSTER_ROCKET_PACK
	const TCG_BOOSTER_AMBITION_PACK

; The opponents: what to put in wScriptVar for the CardDuel special.
; The same numbers as *_DECK_ID in tcg/src/constants/deck_constants.asm.
	const_def
	const TCG_SAMS_PRACTICE_DECK
	const TCG_PRACTICE_PLAYER_DECK
	const TCG_SAMS_NORMAL_DECK
	const TCG_CHARMANDER_AND_FRIENDS_DECK
	const TCG_CHARMANDER_EXTRA_DECK
	const TCG_SQUIRTLE_AND_FRIENDS_DECK
	const TCG_SQUIRTLE_EXTRA_DECK
	const TCG_BULBASAUR_AND_FRIENDS_DECK
	const TCG_BULBASAUR_EXTRA_DECK
	const TCG_LIGHTNING_AND_FIRE_DECK
	const TCG_WATER_AND_FIGHTING_DECK
	const TCG_GRASS_AND_PSYCHIC_DECK
	const TCG_LEGENDARY_MOLTRES_DECK
	const TCG_LEGENDARY_ZAPDOS_DECK
	const TCG_LEGENDARY_ARTICUNO_DECK
	const TCG_LEGENDARY_DRAGONITE_DECK
	const TCG_FIRST_STRIKE_DECK
	const TCG_ROCK_CRUSHER_DECK
	const TCG_GO_GO_RAIN_DANCE_DECK
	const TCG_ZAPPING_SELFDESTRUCT_DECK
	const TCG_FLOWER_POWER_DECK
	const TCG_STRANGE_PSYSHOCK_DECK
	const TCG_WONDERS_OF_SCIENCE_DECK
	const TCG_FIRE_CHARGE_DECK
	const TCG_IM_RONALD_DECK
	const TCG_POWERFUL_RONALD_DECK
	const TCG_INVINCIBLE_RONALD_DECK
	const TCG_LEGENDARY_RONALD_DECK
	const TCG_MUSCLES_FOR_BRAINS_DECK
	const TCG_HEATED_BATTLE_DECK
	const TCG_LOVE_TO_BATTLE_DECK
	const TCG_EXCAVATION_DECK
	const TCG_BLISTERING_POKEMON_DECK
	const TCG_HARD_POKEMON_DECK
	const TCG_WATERFRONT_POKEMON_DECK
	const TCG_LONELY_FRIENDS_DECK
	const TCG_SOUND_OF_THE_WAVES_DECK
	const TCG_PIKACHU_DECK
	const TCG_BOOM_BOOM_SELFDESTRUCT_DECK
	const TCG_POWER_GENERATOR_DECK
	const TCG_ETCETERA_DECK
	const TCG_FLOWER_GARDEN_DECK
	const TCG_KALEIDOSCOPE_DECK
	const TCG_GHOST_DECK
	const TCG_NAP_TIME_DECK
	const TCG_STRANGE_POWER_DECK
	const TCG_FLYIN_POKEMON_DECK
	const TCG_LOVELY_NIDORAN_DECK
	const TCG_POISON_DECK
	const TCG_ANGER_DECK
	const TCG_FLAMETHROWER_DECK
	const TCG_RESHUFFLE_DECK
	const TCG_IMAKUNI_DECK
NUM_TCG_OPPONENTS EQU const_value

; CheckCardDeck results
	const_def
	const CARD_DECK_OK
	const CARD_DECK_NO_CARDS ; no collection yet
	const CARD_DECK_NONE     ; no 60-card deck chosen

; What the player has done, at TCG_sCrimsonProgress (engine/tcg/progress.asm)
CARD_PROGRESS_WINS     EQU 0  ; one bit for each TCG_*_DECK beaten
CARD_PROGRESS_EVENTS   EQU 8  ; one bit for each CARD_EVENT_*
CARD_PROGRESS_COUNTERS EQU 16 ; one byte for each CARD_COUNTER_*
CARD_PROGRESS_CUP      EQU 24 ; the decks met in this Challenge Cup
CARD_CUP_ROUNDS        EQU 3

	const_def
	const CARD_EVENT_MET_RONALD
	const CARD_EVENT_LEGENDARY_CARDS ; been through the Hall of Honor
	const CARD_EVENT_MET_GRAND_MASTERS
	const CARD_EVENT_MASON_PACKS_1 ; Dr. Mason's packs for 2, 5 and 8 medals
	const CARD_EVENT_MASON_PACKS_2
	const CARD_EVENT_MASON_PACKS_3
	const CARD_EVENT_TRADED_CLEFABLE ; Mr. Ishihara
	const CARD_EVENT_TRADED_DITTO
	const CARD_EVENT_TRADED_CHANSEY
	const CARD_EVENT_TRADED_ODDISH ; Grass Club
	const CARD_EVENT_TRADED_CLEFAIRY
	const CARD_EVENT_TRADED_CHARIZARD
	const CARD_EVENT_TRADED_ELECTABUZZ ; Lightning Club
	const CARD_EVENT_TRADED_LAPRAS ; Water Club
	const CARD_EVENT_GAVE_ENERGY ; Fire Club
	const CARD_EVENT_GOT_PIKACHU ; Fighting Club
	const CARD_EVENT_GOT_MEWTWO ; Psychic Club
NUM_CARD_EVENTS EQU const_value
	assert NUM_CARD_EVENTS <= 8 * (CARD_PROGRESS_COUNTERS - CARD_PROGRESS_EVENTS)

	const_def
	const CARD_COUNTER_CUPS    ; Challenge Cups won
	const CARD_COUNTER_IMAKUNI ; duels won against him
	const CARD_COUNTER_GIFTS   ; cards given to the collector in the Fighting Club

; CheckCardToTrade results
	const_def
	const CARD_TO_TRADE_NONE
	const CARD_TO_TRADE_LOOSE
	const CARD_TO_TRADE_IN_DECK ; only in a deck

; PickClubVisitor results
	const_def
	const CLUB_VISITOR_NONE
	const CLUB_VISITOR_RONALD
	const CLUB_VISITOR_IMAKUNI

; the cards that scripts name (tcg/src/constants/card_constants.asm has them all;
; tools/tcg/test/collection_checks.py makes sure that these agree)
TCG_CARD_GRASS_ENERGY              EQU 1
TCG_CARD_DOUBLE_COLORLESS_ENERGY   EQU 7
TCG_CARD_VENUSAUR_LV64             EQU 10
TCG_CARD_ODDISH                    EQU 28
TCG_CARD_VILEPLUME                 EQU 30
TCG_CARD_PARASECT                  EQU 32
TCG_CARD_WEEZING                   EQU 43
TCG_CARD_CHARIZARD                 EQU 50
TCG_CARD_ARCANINE_LV34             EQU 55
TCG_CARD_RAPIDASH                  EQU 58
TCG_CARD_MOLTRES_LV37              EQU 64
TCG_CARD_BLASTOISE                 EQU 67
TCG_CARD_LAPRAS                    EQU 89
TCG_CARD_OMASTAR                   EQU 93
TCG_CARD_ARTICUNO_LV37             EQU 95
TCG_CARD_PIKACHU_LV16              EQU 98
TCG_CARD_PIKACHU_ALT_LV16          EQU 99
TCG_CARD_FLYING_PIKACHU            EQU 100
TCG_CARD_SURFING_PIKACHU_LV13      EQU 101
TCG_CARD_SURFING_PIKACHU_ALT_LV13  EQU 102
TCG_CARD_ELECTABUZZ_LV20           EQU 112
TCG_CARD_ELECTABUZZ_LV35           EQU 113
TCG_CARD_ZAPDOS_LV68               EQU 118
TCG_CARD_GRAVELER                  EQU 129
TCG_CARD_SLOWPOKE_LV9              EQU 145
TCG_CARD_MEWTWO_LV60               EQU 158
TCG_CARD_MEWTWO_ALT_LV60           EQU 159
TCG_CARD_MEW_LV8                   EQU 160
TCG_CARD_MEW_LV15                  EQU 161
TCG_CARD_CLEFAIRY                  EQU 171
TCG_CARD_CLEFABLE                  EQU 172
TCG_CARD_JIGGLYPUFF_LV12           EQU 173
TCG_CARD_CHANSEY                   EQU 184
TCG_CARD_DITTO                     EQU 187
TCG_CARD_DRAGONITE_LV41            EQU 193
TCG_CARD_IMAKUNI                   EQU 200
TCG_CARD_SUPER_ENERGY_RETRIEVAL    EQU 206

; the same for the cards of the second game, less $100: for ReceiveCupPrize and rewards
TCG_NEW_CARD_VENUSAUR_ALT_LV67        EQU 8
TCG_NEW_CARD_CHARIZARD_ALT_LV76       EQU 44
TCG_NEW_CARD_MOLTRES_LV40             EQU 58
TCG_NEW_CARD_BLASTOISE_ALT_LV52       EQU 64
TCG_NEW_CARD_MAGIKARP_LV10            EQU 82
TCG_NEW_CARD_OMASTAR_LV36             EQU 88
TCG_NEW_CARD_MARILL                   EQU 90
TCG_NEW_CARD_PIKACHU_LV13             EQU 92
TCG_NEW_CARD_FLYING_PIKACHU_ALT_LV12  EQU 93
TCG_NEW_CARD_DIGLETT_LV16             EQU 110
TCG_NEW_CARD_DUGTRIO_LV40             EQU 111
TCG_NEW_CARD_MANKEY_ALT_LV7           EQU 113
TCG_NEW_CARD_MACHAMP_LV54             EQU 121
TCG_NEW_CARD_GOLEM_LV37               EQU 126
TCG_NEW_CARD_ALAKAZAM_LV45            EQU 139
TCG_NEW_CARD_GENGAR_LV40              EQU 148
TCG_NEW_CARD_MEWTWO_LV30              EQU 156
TCG_NEW_CARD_GRS_MEWTWO               EQU 159
TCG_NEW_CARD_DARK_PERSIAN_ALT_LV28    EQU 176
TCG_NEW_CARD_FARFETCHD_ALT_LV20       EQU 177
TCG_NEW_CARD_KANGASKHAN_LV38          EQU 183
TCG_NEW_CARD_COOL_PORYGON             EQU 189
TCG_NEW_CARD_HUNGRY_SNORLAX           EQU 191
TCG_NEW_CARD_DRAGONITE_LV43           EQU 194
TCG_NEW_CARD_TOGEPI                   EQU 196
TCG_NEW_CARD_LUGIA                    EQU 197
TCG_NEW_CARD_COMPUTER_ERROR           EQU 205
TCG_NEW_CARD_BILLS_COMPUTER           EQU 211
TCG_NEW_CARD_HERE_COMES_TEAM_ROCKET   EQU 215
TCG_NEW_CARD_MEOWTH_GB2_LV14          EQU 219

NUM_CARD_MEDALS EQU 8

; Where the way out of each club leads: a map and one of its warps.
card_club_town: MACRO
GROUP_TCG_\1_TOWN EQU GROUP_\2
MAP_TCG_\1_TOWN EQU MAP_\2
TCG_\1_DOOR EQU \3
ENDM
	card_club_town MASON_LABORATORY, CHERRYGROVE_CITY, 6
	card_club_town ROCK_CLUB, VIOLET_CITY, 10
	card_club_town GRASS_CLUB, AZALEA_TOWN, 9
	card_club_town LIGHTNING_CLUB, GOLDENROD_CITY, 19
	card_club_town PSYCHIC_CLUB, ECRUTEAK_CITY, 16
	card_club_town WATER_CLUB, OLIVINE_CITY, 13
	card_club_town FIGHTING_CLUB, CIANWOOD_CITY, 8
	card_club_town SCIENCE_CLUB, MAHOGANY_TOWN, 6
	card_club_town FIRE_CLUB, BLACKTHORN_CITY, 9
	card_club_town CHALLENGE_HALL, GOLDENROD_CITY, 18
	card_club_town POKEMON_DOME, INDIGO_PLATEAU_POKECENTER_1F, 5

; the object in TCG_CHALLENGE_HALL that can look like any club member
CUP_OPPONENT_OBJECT EQU 6
CUP_NAME_LENGTH     EQU 10
