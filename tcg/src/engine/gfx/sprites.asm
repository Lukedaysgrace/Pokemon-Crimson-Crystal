; \1 = gfx pointer
; \2 = number of tiles
MACRO gfx_pointer
	dwb \1, BANK(\1) - BANK(Sprites)
	db \2
ENDM

Sprites:
	table_width 4
	removed_entry ; SPRITE_OW_PLAYER
	removed_entry ; SPRITE_OW_RONALD
	removed_entry ; SPRITE_OW_DRMASON
	removed_entry ; SPRITE_OW_ISHIHARA
	removed_entry ; SPRITE_OW_IMAKUNI
	removed_entry ; SPRITE_OW_NIKKI
	removed_entry ; SPRITE_OW_RICK
	removed_entry ; SPRITE_OW_KEN
	removed_entry ; SPRITE_OW_AMY
	removed_entry ; SPRITE_OW_ISAAC
	removed_entry ; SPRITE_OW_MITCH
	removed_entry ; SPRITE_OW_GENE
	removed_entry ; SPRITE_OW_MURRAY
	removed_entry ; SPRITE_OW_COURTNEY
	removed_entry ; SPRITE_OW_STEVE
	removed_entry ; SPRITE_OW_JACK
	removed_entry ; SPRITE_OW_ROD
	removed_entry ; SPRITE_OW_BOY
	removed_entry ; SPRITE_OW_LAD
	removed_entry ; SPRITE_OW_SPECS
	removed_entry ; SPRITE_OW_BUTCH
	removed_entry ; SPRITE_OW_MANIA
	removed_entry ; SPRITE_OW_JOSHUA
	removed_entry ; SPRITE_OW_HOOD
	removed_entry ; SPRITE_OW_TECH
	removed_entry ; SPRITE_OW_CHAP
	removed_entry ; SPRITE_OW_MAN
	removed_entry ; SPRITE_OW_PAPPY
	removed_entry ; SPRITE_OW_GIRL
	removed_entry ; SPRITE_OW_LASS1
	removed_entry ; SPRITE_OW_LASS2
	removed_entry ; SPRITE_OW_LASS3
	removed_entry ; SPRITE_OW_SWIMMER
	removed_entry ; SPRITE_OW_CLERK
	removed_entry ; SPRITE_OW_GAL
	removed_entry ; SPRITE_OW_WOMAN
	removed_entry ; SPRITE_OW_GRANNY
	removed_entry ; SPRITE_OW_MAP_OAM
	removed_entry ; SPRITE_OW_TORCH
	removed_entry ; SPRITE_OW_LEGENDARY_CARD
	gfx_pointer DuelGlowGfx,         $0b ; SPRITE_DUEL_GLOW
	gfx_pointer DuelParalysisGfx,    $06 ; SPRITE_DUEL_PARALYSIS
	gfx_pointer DuelSleepGfx,        $08 ; SPRITE_DUEL_SLEEP
	gfx_pointer DuelStarGfx,         $02 ; SPRITE_DUEL_STAR
	gfx_pointer DuelPoisonGfx,       $04 ; SPRITE_DUEL_POISON
	gfx_pointer DuelHitGfx,          $09 ; SPRITE_DUEL_HIT
	gfx_pointer DuelDamageGfx,       $12 ; SPRITE_DUEL_DAMAGE
	gfx_pointer DuelThunderGfx,      $09 ; SPRITE_DUEL_THUNDER
	gfx_pointer DuelLightningGfx,    $11 ; SPRITE_DUEL_LIGHTNING
	gfx_pointer DuelSparkGfx,        $03 ; SPRITE_DUEL_SPARK
	gfx_pointer DuelBigLightningGfx, $2d ; SPRITE_DUEL_BIG_LIGHTNING
	gfx_pointer DuelFlameGfx,        $0d ; SPRITE_DUEL_FLAME
	gfx_pointer DuelFireSpinGfx,     $1c ; SPRITE_DUEL_FIRE_SPIN
	gfx_pointer DuelFireBirdGfx,     $4c ; SPRITE_DUEL_FIRE_BIRD
	gfx_pointer DuelWaterDropGfx,    $03 ; SPRITE_DUEL_WATER_DROP
	gfx_pointer DuelWaterGunGfx,     $1b ; SPRITE_DUEL_WATER_GUN
	gfx_pointer DuelWhirlpoolGfx,    $07 ; SPRITE_DUEL_WHIRLPOOL
	gfx_pointer DuelHydroPumpGfx,    $0c ; SPRITE_DUEL_HYDRO_PUMP
	gfx_pointer DuelSnowGfx,         $01 ; SPRITE_DUEL_SNOW
	gfx_pointer DuelPsychicGfx,      $22 ; SPRITE_DUEL_PSYCHIC
	gfx_pointer DuelLeerGfx,         $20 ; SPRITE_DUEL_LEER
	gfx_pointer DuelBeamGfx,         $0a ; SPRITE_DUEL_BEAM
	gfx_pointer DuelHyperBeamGfx,    $25 ; SPRITE_DUEL_HYPER_BEAM
	gfx_pointer DuelRockThrowGfx,    $18 ; SPRITE_DUEL_ROCK_THROW
	gfx_pointer DuelPunchGfx,        $1b ; SPRITE_DUEL_PUNCH
	gfx_pointer DuelStretchKickGfx,  $08 ; SPRITE_DUEL_STRETCH_KICK
	gfx_pointer DuelSlashGfx,        $0d ; SPRITE_DUEL_SLASH
	gfx_pointer DuelWhipGfx,         $22 ; SPRITE_DUEL_WHIP
	gfx_pointer DuelSonicboomGfx,    $0c ; SPRITE_DUEL_SONICBOOM
	gfx_pointer DuelDrillGfx,        $25 ; SPRITE_DUEL_DRILL
	gfx_pointer DuelPotGfx,          $22 ; SPRITE_DUEL_POT
	gfx_pointer DuelBoneGfx,         $0c ; SPRITE_DUEL_BONE
	gfx_pointer DuelPlanetGfx,       $4c ; SPRITE_DUEL_PLANET
	gfx_pointer DuelNeedlesGfx,      $08 ; SPRITE_DUEL_NEEDLES
	gfx_pointer DuelGasGfx,          $07 ; SPRITE_DUEL_GAS
	gfx_pointer DuelPowderGfx,       $01 ; SPRITE_DUEL_POWDER
	gfx_pointer DuelGooGfx,          $1a ; SPRITE_DUEL_GOO
	gfx_pointer DuelBubbleGfx,       $0a ; SPRITE_DUEL_BUBBLE
	gfx_pointer DuelStringGfx,       $2e ; SPRITE_DUEL_STRING
	gfx_pointer DuelHeartGfx,        $08 ; SPRITE_DUEL_HEART
	gfx_pointer DuelLureGfx,         $07 ; SPRITE_DUEL_LURE
	gfx_pointer DuelSkullGfx,        $1c ; SPRITE_DUEL_SKULL
	gfx_pointer DuelSmallStarGfx,    $04 ; SPRITE_DUEL_SMALL_STAR
	gfx_pointer DuelNoteGfx,         $08 ; SPRITE_DUEL_NOTE
	gfx_pointer DuelSoundGfx,        $0b ; SPRITE_DUEL_SOUND
	gfx_pointer DuelPetalGfx,        $01 ; SPRITE_DUEL_PETAL
	gfx_pointer DuelProtectGfx,      $1c ; SPRITE_DUEL_PROTECT
	gfx_pointer DuelBarrierGfx,      $16 ; SPRITE_DUEL_BARRIER
	gfx_pointer DuelSpeedGfx,        $10 ; SPRITE_DUEL_SPEED
	gfx_pointer DuelWhirlwindGfx,    $0f ; SPRITE_DUEL_WHIRLWIND
	gfx_pointer DuelCryGfx,          $07 ; SPRITE_DUEL_CRY
	gfx_pointer DuelQuestionMarkGfx, $0a ; SPRITE_DUEL_QUESTION_MARK
	gfx_pointer DuelExplosionGfx,    $09 ; SPRITE_DUEL_EXPLOSION
	gfx_pointer DuelHealGfx,         $02 ; SPRITE_DUEL_HEAL
	gfx_pointer DuelDrainGfx,        $02 ; SPRITE_DUEL_DRAIN
	gfx_pointer DuelSmallGlowGfx,    $03 ; SPRITE_DUEL_SMALL_GLOW
	gfx_pointer DuelBallGfx,         $08 ; SPRITE_DUEL_BALL
	gfx_pointer DuelCatPawGfx,       $0f ; SPRITE_DUEL_CAT_PAW
	gfx_pointer DuelWaveGfx,         $03 ; SPRITE_DUEL_WAVE
	gfx_pointer DuelCardGfx,         $05 ; SPRITE_DUEL_CARD
	gfx_pointer DuelCoinGfx,         $17 ; SPRITE_DUEL_COIN
	gfx_pointer DuelResultGfx,       $36 ; SPRITE_DUEL_RESULT
	removed_entry ; SPRITE_LINK
	removed_entry ; SPRITE_PRINTER
	removed_entry ; SPRITE_CARD_POP
	gfx_pointer BoosterPackOAMGfx,   $20 ; SPRITE_BOOSTER_PACK_OAM
	removed_entry ; SPRITE_PRESS_START
	removed_entry ; SPRITE_GRASS
	removed_entry ; SPRITE_FIRE
	removed_entry ; SPRITE_WATER
	removed_entry ; SPRITE_COLORLESS
	removed_entry ; SPRITE_LIGHTNING
	removed_entry ; SPRITE_PSYCHIC
	removed_entry ; SPRITE_FIGHTING
	gfx_pointer DuelSmallGlow2Gfx, 3 ; SPRITE_DUEL_SMALL_GLOW_2
	gfx_pointer DuelFireballsGfx, 43 ; SPRITE_DUEL_FIREBALLS
	gfx_pointer DuelBenchManipulationGfx, 12 ; SPRITE_DUEL_BENCH_MANIPULATION
	gfx_pointer DuelPsychicBeamGfx, 49 ; SPRITE_DUEL_PSYCHIC_BEAM
	gfx_pointer DuelPsychicBeamBenchGfx, 34 ; SPRITE_DUEL_PSYCHIC_BEAM_BENCH
	gfx_pointer DuelRockThrow2Gfx, 67 ; SPRITE_DUEL_ROCK_THROW_2
	gfx_pointer DuelMegaPunchGfx, 45 ; SPRITE_DUEL_MEGA_PUNCH
	gfx_pointer DuelPsypunchGfx, 46 ; SPRITE_DUEL_PSYPUNCH
	gfx_pointer DuelSludgePunchGfx, 49 ; SPRITE_DUEL_SLUDGE_PUNCH
	gfx_pointer DuelIcePunchGfx, 15 ; SPRITE_DUEL_ICE_PUNCH
	gfx_pointer DuelKickGfx, 94 ; SPRITE_DUEL_KICK
	gfx_pointer DuelTailSlapGfx, 90 ; SPRITE_DUEL_TAIL_SLAP
	gfx_pointer DuelTailWhipGfx, 60 ; SPRITE_DUEL_TAIL_WHIP
	gfx_pointer DuelSlapGfx, 52 ; SPRITE_DUEL_SLAP
	gfx_pointer DuelQuestionMarkSmallGfx, 7 ; SPRITE_DUEL_QUESTION_MARK_SMALL
	gfx_pointer DuelSkullBashGfx, 63 ; SPRITE_DUEL_SKULL_BASH
	gfx_pointer DuelCoinHurlGfx, 18 ; SPRITE_DUEL_COIN_HURL
	gfx_pointer DuelTeleportGfx, 50 ; SPRITE_DUEL_TELEPORT
	gfx_pointer DuelFollowMeGfx, 38 ; SPRITE_DUEL_FOLLOW_ME
	gfx_pointer DuelSwiftGfx, 12 ; SPRITE_DUEL_SWIFT
	gfx_pointer Duel3dAttackGfx, 25 ; SPRITE_DUEL_3D_ATTACK
	gfx_pointer DuelWaterDrop2Gfx, 3 ; SPRITE_DUEL_WATER_DROP_2
	gfx_pointer DuelFocusBlastGfx, 23 ; SPRITE_DUEL_FOCUS_BLAST
	gfx_pointer DuelFocusBlastBenchGfx, 12 ; SPRITE_DUEL_FOCUS_BLAST_BENCH
	gfx_pointer DuelBone2Gfx, 12 ; SPRITE_DUEL_BONE2
	gfx_pointer DuelBigSnoreGfx, 70 ; SPRITE_DUEL_BIG_SNORE
	gfx_pointer DuelRazorLeafGfx, 12 ; SPRITE_DUEL_RAZOR_LEAF
	gfx_pointer DuelGuillotineGfx, 72 ; SPRITE_DUEL_GUILLOTINE
	gfx_pointer DuelVinePullGfx, 8 ; SPRITE_DUEL_VINE_PULL
	gfx_pointer DuelPerplexGfx, 23 ; SPRITE_DUEL_PERPLEX
	gfx_pointer DuelNineTailsGfx, 72 ; SPRITE_DUEL_NINE_TAILS
	gfx_pointer DuelBoneHeadbuttGfx, 22 ; SPRITE_DUEL_BONE_HEADBUTT
	gfx_pointer DuelDrillDiveGfx, 16 ; SPRITE_DUEL_DRILL_DIVE
	gfx_pointer DuelDarkSongGfx, 8 ; SPRITE_DUEL_DARK_SONG
	; the second game's booster packs
	gfx_pointer BoosterPackGROAMGfx, 23
	assert_table_length NUM_SPRITES
