; data/pokemon/original_stats.asm
	dw SEEDOT
	db 40, 40, 50, 30, 30, 30
	dw NUZLEAF
	db 70, 70, 40, 60, 60, 40
	dw SHIFTRY
	db 90, 100, 60, 80, 90, 60

; data/pokemon/evos_attacks_johto.asm
NuzleafEvosAttacks:
	dbbw EVOLVE_ITEM, LEAF_STONE, SHIFTRY
	db 0 ; no more evolutions
	dbw 1, ABSORB
	dbw 1, AIR_CUTTER
	dbw 1, ASTONISH
	dbw 1, FAKE_OUT
	dbw 1, GROWTH
	dbw 1, HARDEN
	dbw 1, POUND
	dbw 1, RAZOR_LEAF
	dbw 1, SYNTHESIS
	dbw 1, TACKLE
	dbw 12, ROLLOUT
	dbw 18, MEGA_DRAIN
	dbw 20, RAZOR_WIND
	dbw 20, TORMENT
	dbw 24, FAINT_ATTACK
	dbw 26, LEAF_BLADE
	dbw 32, SWAGGER
	dbw 35, EXTRASENSORY
	dbw 36, SUNNY_DAY
	dbw 50, SUCKER_PUNCH
	db 0 ; no more level-up moves
SeedotEvosAttacks:
	dbbw EVOLVE_LEVEL, 14, NUZLEAF
	db 0 ; no more evolutions
	dbw 1, GROWTH
	dbw 1, HARDEN
	dbw 1, TACKLE
	dbw 3, ABSORB
	dbw 6, ASTONISH
	dbw 12, ROLLOUT
	dbw 15, MEGA_DRAIN
	dbw 15, SYNTHESIS
	dbw 20, SEED_BOMB
	dbw 25, SUNNY_DAY
	dbw 30, SUCKER_PUNCH
	dbw 42, EXPLOSION
	db 0 ; no more level-up moves
ShiftryEvosAttacks:
	db 0 ; no more evolutions
	dbw 1, ABSORB
	dbw 1, AIR_CUTTER
	dbw 1, ASTONISH
	dbw 1, GROWTH
	dbw 1, HARDEN
	dbw 1, POUND
	dbw 1, RAZOR_LEAF
	dbw 1, TACKLE
	dbw 1, WEATHER_BALL
	dbw 15, ROLLOUT
	dbw 20, FAKE_OUT
	dbw 25, MEGA_DRAIN
	dbw 25, TORMENT
	dbw 30, RAZOR_WIND
	dbw 35, FAINT_ATTACK
	dbw 40, LEAF_BLADE
	dbw 45, SWAGGER
	dbw 50, EXTRASENSORY
	dbw 55, SUNNY_DAY
	dbw 60, HURRICANE
	dbw 65, LEAF_STORM
	dbw 70, SUCKER_PUNCH
	db 0 ; no more level-up moves

; data/pokemon/egg_moves_johto.asm
SeedotEggMoves:
	dw AMNESIA
	dw BEAT_UP
	dw BULLET_SEED
	dw DEFOG
	dw FALSE_SWIPE
	dw FOUL_PLAY
	dw LEECH_SEED
	dw NASTY_PLOT
	dw NIGHT_SLASH
	dw QUICK_ATTACK
	dw RAZOR_WIND
	dw TAKE_DOWN
	dw -1 ; end

; data/pokemon/technical_tutor.asm
TechnicalTutor_NUZLEAF:
	dw BIDE
	dw BODY_SLAM
	dw BRICK_BREAK
	dw DARK_PULSE
	dw DEFENSE_CURL
	dw DOUBLE_EDGE
	dw DOUBLE_TEAM
	dw ENDURE
	dw EXPLOSION
	dw FRUSTRATION
	dw GIGA_DRAIN
	dw GRASS_KNOT
	dw LEAF_STORM
	dw LOW_KICK
	dw LOW_SWEEP
	dw MAGICAL_LEAF
	dw MEGA_KICK
	dw MIMIC
	dw PSYCH_UP
	dw ROCK_SLIDE
	dw SCARY_FACE
	dw SEED_BOMB
	dw SELFDESTRUCT
	dw SNARL
	dw SNORE
	dw SOLAR_BLADE
	dw SPITE
	dw SWORDS_DANCE
	dw 0
TechnicalTutor_SEEDOT:
	dw BIDE
	dw BODY_SLAM
	dw DEFENSE_CURL
	dw DOUBLE_EDGE
	dw DOUBLE_TEAM
	dw ENDURE
	dw FRUSTRATION
	dw GIGA_DRAIN
	dw GRASS_KNOT
	dw LEAF_STORM
	dw MAGICAL_LEAF
	dw MIMIC
	dw SELFDESTRUCT
	dw SNORE
	dw SPITE
	dw SWORDS_DANCE
	dw 0
TechnicalTutor_SHIFTRY:
	dw AERIAL_ACE
	dw AIR_SLASH
	dw BIDE
	dw BODY_SLAM
	dw BOUNCE
	dw BRICK_BREAK
	dw CONFUSE_RAY
	dw DARK_PULSE
	dw DEFENSE_CURL
	dw DOUBLE_EDGE
	dw DOUBLE_TEAM
	dw ENDURE
	dw EXPLOSION
	dw FOCUS_BLAST
	dw FRUSTRATION
	dw GIGA_DRAIN
	dw GIGA_IMPACT
	dw GRASS_KNOT
	dw HEAT_WAVE
	dw HEX
	dw ICY_WIND
	dw LOW_KICK
	dw LOW_SWEEP
	dw MAGICAL_LEAF
	dw MEGA_KICK
	dw MIMIC
	dw OMINOUS_WIND
	dw PETAL_BLIZZARD
	dw PSYCH_UP
	dw REVERSAL
	dw ROCK_SLIDE
	dw SCARY_FACE
	dw SCREECH
	dw SEED_BOMB
	dw SELFDESTRUCT
	dw SNARL
	dw SNORE
	dw SOLAR_BLADE
	dw SPITE
	dw SWORDS_DANCE
	dw SYNTHESIS
	dw TAUNT
	dw TOXIC_SPIKES
	dw TWISTER
	dw VACUUM_WAVE
	dw WHIRLWIND
	dw X_SCISSOR
	dw 0

; Former roster rows in encounters, Trainers, Battle Tower and graphics tables

; data/wild/johto_grass.asm
; 1223: dbw 4, SEEDOT
; 1237: dbw 3, SEEDOT
; 1284: dbw 6, SEEDOT

; data/wild/kanto_grass.asm
; 203: dbw 61, SEEDOT

; data/trainers/parties.asm
; 1912: dw NUZLEAF
; 1946: dw SHIFTRY
; 1976: dw SHIFTRY
; 1986: dw SHIFTRY
; 2525: dw NUZLEAF

; data/trainers/open_progression.asm
; 961: dw NUZLEAF
; 1108: dw NUZLEAF
; 1975: dw NUZLEAF
; 2122: dw NUZLEAF
; 3008: dw NUZLEAF
; 3155: dw NUZLEAF

; data/battle_tower/parties.asm
; 3786: btmon SHIFTRY, MIRACLE_SEED, LEAF_BLADE, KNOCK_OFF, SUCKER_PUNCH, SWORDS_DANCE, 60, 50000, ABILITY_1

; data/pokemon/cries.asm
; 383: mon_cry CRY_SUNFLORA,   -$010,  $0e0 ; SEEDOT
; 384: mon_cry CRY_SUNFLORA,   -$020,  $120 ; NUZLEAF
; 385: mon_cry CRY_SUNFLORA,   -$0c0,  $1e0 ; SHIFTRY

; data/pokemon/menu_icon_pals.asm
; 386: icon_pals BROWN , RED    ; SEEDOT
; 387: icon_pals BROWN , RED    ; NUZLEAF
; 388: icon_pals BROWN , RED    ; SHIFTRY

; data/pokemon/utility_tutor.asm
; 380: db %00000011 ; SEEDOT
; 381: db %00000011 ; NUZLEAF
; 382: db %00000011 ; SHIFTRY
