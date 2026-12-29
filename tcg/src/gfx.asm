INCLUDE "macros.asm"
INCLUDE "constants.asm"

; Graphics, animations and palettes reached through the tables in engine/gfx.
; Each label becomes a section of its own: they can go in any bank, and what
; the tables do not mention is dropped.

SECTION "Gfx 3", ROMX

ColosseumTilemap::
	INCBIN "data/maps/tiles/dimensions/colosseum.dimensions"
	dw NULL
	db FALSE ; cgb mode
	INCBIN "data/maps/tiles/gb/colosseum.bin.lz"

ColosseumCGBTilemap::
	INCBIN "data/maps/tiles/dimensions/colosseum.dimensions"
	dw NULL
	db TRUE ; cgb mode
	INCBIN "data/maps/tiles/cgb/colosseum.bgmap.lz"

EvolutionTilemap::
	INCBIN "data/maps/tiles/dimensions/evolution.dimensions"
	dw NULL
	db FALSE ; cgb mode
	INCBIN "data/maps/tiles/gb/evolution.bin.lz"

EvolutionCGBTilemap::
	INCBIN "data/maps/tiles/dimensions/evolution.dimensions"
	dw NULL
	db TRUE ; cgb mode
	INCBIN "data/maps/tiles/cgb/evolution.bgmap.lz"

MysteryTilemap::
	INCBIN "data/maps/tiles/dimensions/mystery.dimensions"
	dw NULL
	db FALSE ; cgb mode
	INCBIN "data/maps/tiles/gb/mystery.bin.lz"

MysteryCGBTilemap::
	INCBIN "data/maps/tiles/dimensions/mystery.dimensions"
	dw NULL
	db TRUE ; cgb mode
	INCBIN "data/maps/tiles/cgb/mystery.bgmap.lz"

LaboratoryTilemap::
	INCBIN "data/maps/tiles/dimensions/laboratory.dimensions"
	dw NULL
	db FALSE ; cgb mode
	INCBIN "data/maps/tiles/gb/laboratory.bin.lz"

LaboratoryCGBTilemap::
	INCBIN "data/maps/tiles/dimensions/laboratory.dimensions"
	dw NULL
	db TRUE ; cgb mode
	INCBIN "data/maps/tiles/cgb/laboratory.bgmap.lz"

DuelStarGfx::
	dw $2
	INCBIN "gfx/duel/anims/star.2bpp"

DuelPowderGfx::
	dw $1
	INCBIN "gfx/duel/anims/powder.2bpp"

SECTION "Gfx 4", ROMX

DuelPetalGfx::
	dw $1
	INCBIN "gfx/duel/anims/petal.2bpp"

SECTION "Gfx 5", ROMX

DuelPoisonGfx::
	dw $4
	INCBIN "gfx/duel/anims/poison.2bpp"

SECTION "Gfx 6", ROMX

Colosseum1Gfx::
	dw 96
	INCBIN "gfx/booster_packs/colosseum1.2bpp"

Colosseum2Gfx::
	dw 86
	INCBIN "gfx/booster_packs/colosseum2.2bpp"

Evolution1Gfx::
	dw 96
	INCBIN "gfx/booster_packs/evolution1.2bpp"

Evolution2Gfx::
	dw 86
	INCBIN "gfx/booster_packs/evolution2.2bpp"

Mystery1Gfx::
	dw 96
	INCBIN "gfx/booster_packs/mystery1.2bpp"

Mystery2Gfx::
	dw 86
	INCBIN "gfx/booster_packs/mystery2.2bpp"

DuelSparkGfx::
	dw $3
	INCBIN "gfx/duel/anims/spark.2bpp"

DuelHealGfx::
	dw $2
	INCBIN "gfx/duel/anims/heal.2bpp"

SECTION "Gfx 7", ROMX

Laboratory1Gfx::
	dw 96
	INCBIN "gfx/booster_packs/laboratory1.2bpp"

Laboratory2Gfx::
	dw 86
	INCBIN "gfx/booster_packs/laboratory2.2bpp"

SECTION "Gfx 8", ROMX

DuelWaterDropGfx::
	dw $3
	INCBIN "gfx/duel/anims/water_drop.2bpp"

DuelSnowGfx::
	dw $1
	INCBIN "gfx/duel/anims/snow.2bpp"

SECTION "Gfx 9", ROMX

DuelDrainGfx::
	dw $2
	INCBIN "gfx/duel/anims/drain.2bpp"

SECTION "Gfx 10", ROMX

DuelGlowGfx::
	dw $b
	INCBIN "gfx/duel/anims/glow.2bpp"

DuelSmallStarGfx::
	dw $4
	INCBIN "gfx/duel/anims/small_star.2bpp"

BoosterOAMPal::
	db 0
	db 1

	rgb 27, 27, 24
	rgb 31, 31,  0
	rgb 31,  0,  0
	rgb  0,  8, 19

SECTION "Gfx 11", ROMX

DuelParalysisGfx::
	dw $06
	INCBIN "gfx/duel/anims/paralysis.2bpp"

DuelSleepGfx::
	dw $08
	INCBIN "gfx/duel/anims/sleep.2bpp"

DuelHitGfx::
	dw $09
	INCBIN "gfx/duel/anims/hit.2bpp"

DuelDamageGfx::
	dw $12
	INCBIN "gfx/duel/anims/damage.2bpp"

DuelThunderGfx::
	dw $09
	INCBIN "gfx/duel/anims/thunder.2bpp"

DuelLightningGfx::
	dw $11
	INCBIN "gfx/duel/anims/lightning.2bpp"

DuelBigLightningGfx::
	dw $2d
	INCBIN "gfx/duel/anims/big_lightning.2bpp"

DuelFlameGfx::
	dw $0d
	INCBIN "gfx/duel/anims/flame.2bpp"

DuelFireSpinGfx::
	dw $1c
	INCBIN "gfx/duel/anims/fire_spin.2bpp"

DuelFireBirdGfx::
	dw $4c
	INCBIN "gfx/duel/anims/fire_bird.2bpp"

DuelWaterGunGfx::
	dw $1b
	INCBIN "gfx/duel/anims/water_gun.2bpp"

DuelWhirlpoolGfx::
	dw $07
	INCBIN "gfx/duel/anims/whirlpool.2bpp"

DuelHydroPumpGfx::
	dw $0c
	INCBIN "gfx/duel/anims/hydro_pump.2bpp"

DuelPsychicGfx::
	dw $22
	INCBIN "gfx/duel/anims/psychic.2bpp"

DuelLeerGfx::
	dw $20
	INCBIN "gfx/duel/anims/leer.2bpp"

DuelBeamGfx::
	dw $0a
	INCBIN "gfx/duel/anims/beam.2bpp"

DuelHyperBeamGfx::
	dw $25
	INCBIN "gfx/duel/anims/hyper_beam.2bpp"

DuelRockThrowGfx::
	dw $18
	INCBIN "gfx/duel/anims/rock_throw.2bpp"

DuelPunchGfx::
	dw $1b
	INCBIN "gfx/duel/anims/punch.2bpp"

DuelStretchKickGfx::
	dw $08
	INCBIN "gfx/duel/anims/stretch_kick.2bpp"

DuelSlashGfx::
	dw $0d
	INCBIN "gfx/duel/anims/slash.2bpp"

DuelWhipGfx::
	dw $22
	INCBIN "gfx/duel/anims/whip.2bpp"

DuelSonicboomGfx::
	dw $0c
	INCBIN "gfx/duel/anims/sonicboom.2bpp"

DuelDrillGfx::
	dw $25
	INCBIN "gfx/duel/anims/drill.2bpp"

DuelPotGfx::
	dw $22
	INCBIN "gfx/duel/anims/pot.2bpp"

DuelBoneGfx::
	dw $0c
	INCBIN "gfx/duel/anims/bone.2bpp"

DuelPlanetGfx::
	dw $4c
	INCBIN "gfx/duel/anims/planet.2bpp"

DuelNeedlesGfx::
	dw $08
	INCBIN "gfx/duel/anims/needles.2bpp"

DuelGasGfx::
	dw $07
	INCBIN "gfx/duel/anims/gas.2bpp"

DuelGooGfx::
	dw $1a
	INCBIN "gfx/duel/anims/goo.2bpp"

DuelBubbleGfx::
	dw $0a
	INCBIN "gfx/duel/anims/bubble.2bpp"

DuelStringGfx::
	dw $2e
	INCBIN "gfx/duel/anims/string.2bpp"

DuelHeartGfx::
	dw $08
	INCBIN "gfx/duel/anims/heart.2bpp"

DuelLureGfx::
	dw $07
	INCBIN "gfx/duel/anims/lure.2bpp"

DuelSkullGfx::
	dw $1c
	INCBIN "gfx/duel/anims/skull.2bpp"

DuelNoteGfx::
	dw $08
	INCBIN "gfx/duel/anims/note.2bpp"

DuelSoundGfx::
	dw $0b
	INCBIN "gfx/duel/anims/sound.2bpp"

DuelProtectGfx::
	dw $1c
	INCBIN "gfx/duel/anims/protect.2bpp"

DuelBarrierGfx::
	dw $16
	INCBIN "gfx/duel/anims/barrier.2bpp"

DuelSpeedGfx::
	dw $10
	INCBIN "gfx/duel/anims/speed.2bpp"

DuelWhirlwindGfx::
	dw $0f
	INCBIN "gfx/duel/anims/whirlwind.2bpp"

DuelCryGfx::
	dw $07
	INCBIN "gfx/duel/anims/cry.2bpp"

DuelQuestionMarkGfx::
	dw $0a
	INCBIN "gfx/duel/anims/question_mark.2bpp"

DuelExplosionGfx::
	dw $09
	INCBIN "gfx/duel/anims/explosion.2bpp"

DuelSmallGlowGfx::
	dw $03
	INCBIN "gfx/duel/anims/small_glow.2bpp"

SECTION "Gfx 12", ROMX

DuelBallGfx::
	dw $08
	INCBIN "gfx/duel/anims/ball.2bpp"

DuelCatPawGfx::
	dw $0f
	INCBIN "gfx/duel/anims/cat_paw.2bpp"

DuelWaveGfx::
	dw $03
	INCBIN "gfx/duel/anims/wave.2bpp"

DuelCardGfx::
	dw $05
	INCBIN "gfx/duel/anims/card.2bpp"

DuelCoinGfx::
	dw $17
	INCBIN "gfx/duel/anims/coin.2bpp"

DuelResultGfx::
	dw $36
	INCBIN "gfx/duel/anims/result.2bpp"

BoosterPackOAMGfx::
	dw $20
	INCBIN "gfx/booster_packs/oam.2bpp"

SECTION "Anims 1", ROMX
	INCLUDE "data/duel/animations/anims1.asm"

SECTION "Anims 2", ROMX
	INCLUDE "data/duel/animations/anims2.asm"

SECTION "Anims 3", ROMX
	INCLUDE "data/duel/animations/anims3.asm"

GlowPal::
	db 1, %11010010
	db 1

	rgb  0,  0,  0
	rgb 31, 31,  7
	rgb 31, 24,  6
	rgb 11,  3,  0

PlayerPicPal::
	db 0
	db 1

	rgb 28, 28, 24
	rgb 28, 16, 12
	rgb 28,  4,  8
	rgb  0,  0,  8

SECTION "Palettes1", ROMX
	INCLUDE "data/palettes1.asm"

SECTION "Palettes2", ROMX
	INCLUDE "data/palettes2.asm"

; duel animations of the second game
SECTION "Gfx Duel 2", ROMX

DuelSmallGlow2Gfx::
	dw 3 ; number of tiles
	INCBIN "gfx/duel/anims/gr/small_glow.2bpp"

DuelFireballsGfx::
	dw 43 ; number of tiles
	INCBIN "gfx/duel/anims/gr/fireballs.2bpp"

DuelBenchManipulationGfx::
	dw 12 ; number of tiles
	INCBIN "gfx/duel/anims/gr/bench_manipulation.2bpp"

DuelPsychicBeamGfx::
	dw 49 ; number of tiles
	INCBIN "gfx/duel/anims/gr/psychic_beam.2bpp"

DuelPsychicBeamBenchGfx::
	dw 34 ; number of tiles
	INCBIN "gfx/duel/anims/gr/psychic_beam_bench.2bpp"

DuelRockThrow2Gfx::
	dw 67 ; number of tiles
	INCBIN "gfx/duel/anims/gr/rock_throw.2bpp"

DuelMegaPunchGfx::
	dw 45 ; number of tiles
	INCBIN "gfx/duel/anims/gr/mega_punch.2bpp"

DuelPsypunchGfx::
	dw 46 ; number of tiles
	INCBIN "gfx/duel/anims/gr/psypunch.2bpp"

DuelSludgePunchGfx::
	dw 49 ; number of tiles
	INCBIN "gfx/duel/anims/gr/sludge_punch.2bpp"

DuelIcePunchGfx::
	dw 15 ; number of tiles
	INCBIN "gfx/duel/anims/gr/ice_punch.2bpp"

DuelKickGfx::
	dw 94 ; number of tiles
	INCBIN "gfx/duel/anims/gr/kick.2bpp"

DuelTailSlapGfx::
	dw 90 ; number of tiles
	INCBIN "gfx/duel/anims/gr/tail_slap.2bpp"

DuelTailWhipGfx::
	dw 60 ; number of tiles
	INCBIN "gfx/duel/anims/gr/tail_whip.2bpp"

DuelSlapGfx::
	dw 52 ; number of tiles
	INCBIN "gfx/duel/anims/gr/slap.2bpp"

DuelQuestionMarkSmallGfx::
	dw 7 ; number of tiles
	INCBIN "gfx/duel/anims/gr/question_mark_small.2bpp"

DuelSkullBashGfx::
	dw 63 ; number of tiles
	INCBIN "gfx/duel/anims/gr/skull_bash.2bpp"

DuelCoinHurlGfx::
	dw 18 ; number of tiles
	INCBIN "gfx/duel/anims/gr/coin_hurl.2bpp"

DuelTeleportGfx::
	dw 50 ; number of tiles
	INCBIN "gfx/duel/anims/gr/teleport.2bpp"

DuelFollowMeGfx::
	dw 38 ; number of tiles
	INCBIN "gfx/duel/anims/gr/follow_me.2bpp"

DuelSwiftGfx::
	dw 12 ; number of tiles
	INCBIN "gfx/duel/anims/gr/swift.2bpp"

Duel3dAttackGfx::
	dw 25 ; number of tiles
	INCBIN "gfx/duel/anims/gr/3D_attack.2bpp"

DuelWaterDrop2Gfx::
	dw 3 ; number of tiles
	INCBIN "gfx/duel/anims/gr/water_drop.2bpp"

DuelFocusBlastGfx::
	dw 23 ; number of tiles
	INCBIN "gfx/duel/anims/gr/focus_blast.2bpp"

DuelFocusBlastBenchGfx::
	dw 12 ; number of tiles
	INCBIN "gfx/duel/anims/gr/focus_blast_bench.2bpp"

DuelBone2Gfx::
	dw 12 ; number of tiles
	INCBIN "gfx/duel/anims/gr/bone2.2bpp"

DuelBigSnoreGfx::
	dw 70 ; number of tiles
	INCBIN "gfx/duel/anims/gr/big_snore.2bpp"

DuelRazorLeafGfx::
	dw 12 ; number of tiles
	INCBIN "gfx/duel/anims/gr/razor_leaf.2bpp"

DuelGuillotineGfx::
	dw 72 ; number of tiles
	INCBIN "gfx/duel/anims/gr/guillotine.2bpp"

DuelVinePullGfx::
	dw 8 ; number of tiles
	INCBIN "gfx/duel/anims/gr/vine_pull.2bpp"

DuelPerplexGfx::
	dw 23 ; number of tiles
	INCBIN "gfx/duel/anims/gr/perplex.2bpp"

DuelNineTailsGfx::
	dw 72 ; number of tiles
	INCBIN "gfx/duel/anims/gr/nine_tails.2bpp"

DuelBoneHeadbuttGfx::
	dw 22 ; number of tiles
	INCBIN "gfx/duel/anims/gr/bone_headbutt.2bpp"

DuelDrillDiveGfx::
	dw 16 ; number of tiles
	INCBIN "gfx/duel/anims/gr/drill_dive.2bpp"

DuelDarkSongGfx::
	dw 8 ; number of tiles
	INCBIN "gfx/duel/anims/gr/dark_song.2bpp"

SECTION "Anims GR 1", ROMX
	INCLUDE "data/duel/animations/anims_gr1.asm"

SECTION "Anims GR 2", ROMX
	INCLUDE "data/duel/animations/anims_gr2.asm"

SECTION "Palettes GR", ROMX
	INCLUDE "data/palettes_gr.asm"

; the booster packs of the second game

SECTION "Gfx GR Packs", ROMX

PremierPackGfx::
	dw 86
	INCBIN "gfx/booster_packs/gr/premier.2bpp"

LegendsPackGfx::
	dw 95
	INCBIN "gfx/booster_packs/gr/legends.2bpp"

LostIslePackGfx::
	dw 86
	INCBIN "gfx/booster_packs/gr/lost_isle.2bpp"

AssaultPackGfx::
	dw 95
	INCBIN "gfx/booster_packs/gr/assault.2bpp"

FlightPackGfx::
	dw 96
	INCBIN "gfx/booster_packs/gr/flight.2bpp"

RocketPackGfx::
	dw 68
	INCBIN "gfx/booster_packs/gr/rocket.2bpp"

AmbitionPackGfx::
	dw 86
	INCBIN "gfx/booster_packs/gr/ambition.2bpp"

BoosterPackGROAMGfx::
	dw 23
	INCBIN "gfx/booster_packs/gr/logo.2bpp"

PremierPackTilemap::
	INCBIN "data/maps/tiles/dimensions/premier_pack.dimensions"
	dw NULL
	db TRUE ; cgb mode
	INCBIN "data/maps/tiles/cgb/premier_pack.bgmap.lz"

LegendsPackTilemap::
	INCBIN "data/maps/tiles/dimensions/legends_pack.dimensions"
	dw NULL
	db TRUE ; cgb mode
	INCBIN "data/maps/tiles/cgb/legends_pack.bgmap.lz"

LostIslePackTilemap::
	INCBIN "data/maps/tiles/dimensions/lost_isle_pack.dimensions"
	dw NULL
	db TRUE ; cgb mode
	INCBIN "data/maps/tiles/cgb/lost_isle_pack.bgmap.lz"

AssaultPackTilemap::
	INCBIN "data/maps/tiles/dimensions/assault_pack.dimensions"
	dw NULL
	db TRUE ; cgb mode
	INCBIN "data/maps/tiles/cgb/assault_pack.bgmap.lz"

FlightPackTilemap::
	INCBIN "data/maps/tiles/dimensions/flight_pack.dimensions"
	dw NULL
	db TRUE ; cgb mode
	INCBIN "data/maps/tiles/cgb/flight_pack.bgmap.lz"

RocketPackTilemap::
	INCBIN "data/maps/tiles/dimensions/rocket_pack.dimensions"
	dw NULL
	db TRUE ; cgb mode
	INCBIN "data/maps/tiles/cgb/rocket_pack.bgmap.lz"

AmbitionPackTilemap::
	INCBIN "data/maps/tiles/dimensions/ambition_pack.dimensions"
	dw NULL
	db TRUE ; cgb mode
	INCBIN "data/maps/tiles/cgb/ambition_pack.bgmap.lz"

PremierPackPal::
	db 0
	db 6

	rgb 28, 28, 28
	rgb 11, 19,  3
	rgb  5, 14,  3
	rgb  0,  0,  8

	rgb 28, 28, 28
	rgb 25,  5, 22
	rgb  5, 14,  3
	rgb  0,  0,  8

	rgb 28, 28, 28
	rgb 15, 24, 20
	rgb  5, 14,  3
	rgb  0,  0,  8

	rgb 28, 28, 28
	rgb 15, 24, 20
	rgb 14, 10,  3
	rgb  0,  0,  8

	rgb 28, 28, 28
	rgb 15, 24, 20
	rgb  9, 18, 12
	rgb  0,  0,  8

	rgb 31, 31, 31
	rgb 31, 23,  0
	rgb 24,  0,  0
	rgb  0,  0,  8

LegendsPackPal::
	db 0
	db 6

	rgb 31, 31, 31
	rgb 31, 20,  0
	rgb 31,  0,  0
	rgb  5,  0,  3

	rgb 31, 31, 13
	rgb 31, 20,  0
	rgb 31,  0,  0
	rgb  5,  0,  3

	rgb 31, 31, 31
	rgb 31, 12,  0
	rgb 31,  0,  0
	rgb  5,  0,  3

	rgb 31, 20,  0
	rgb 31, 12,  0
	rgb 31,  0,  0
	rgb  5,  0,  0

	rgb 28, 28, 28
	rgb  4, 12,  0
	rgb 31, 12,  0
	rgb  5,  0,  0

	rgb 31, 27,  8
	rgb  4, 12,  0
	rgb 31, 12,  0
	rgb  5,  0,  0

LostIslePackPal::
	db 0
	db 6

	rgb 22, 29, 26
	rgb 13, 24, 20
	rgb 10, 18, 16
	rgb  0,  0,  6

	rgb 22, 29, 26
	rgb 29, 10,  0
	rgb 12, 13,  6
	rgb  0,  0,  6

	rgb 22, 29, 26
	rgb 17, 18,  8
	rgb 12, 13,  6
	rgb  0,  0,  6

	rgb 22, 29, 26
	rgb 13, 24, 20
	rgb 12, 13,  6
	rgb  0,  0,  6

	rgb 22, 29, 26
	rgb 10, 18, 16
	rgb 12, 13,  6
	rgb  0,  0,  6

	rgb 31, 31, 31
	rgb 13,  0, 17
	rgb  0,  0,  3
	rgb  0,  0,  6

AssaultPackPal::
	db 0
	db 6

	rgb 31, 31, 31
	rgb 17, 31, 31
	rgb 13,  0, 25
	rgb  0,  0,  0

	rgb 31, 31, 31
	rgb 30, 12, 21
	rgb 24,  0, 10
	rgb  0,  0,  0

	rgb 31, 31, 31
	rgb 14,  0,  0
	rgb 24,  0, 10
	rgb  0,  0,  0

	rgb 14,  0,  0
	rgb 30, 12, 21
	rgb 24,  0, 10
	rgb  0,  0,  0

	rgb 31, 31, 31
	rgb 30, 12, 21
	rgb 10, 10, 10
	rgb  0,  0,  0

	rgb 31, 31, 31
	rgb 14,  0,  0
	rgb 30, 12, 21
	rgb  0,  0,  0

FlightPackPal::
	db 0
	db 6

	rgb 31, 31, 31
	rgb 31, 14, 29
	rgb  5,  0, 12
	rgb  0,  0,  0

	rgb 31, 31, 22
	rgb 27, 21,  3
	rgb 23,  8,  2
	rgb  0,  0,  8

	rgb 31, 31, 22
	rgb 27, 21,  3
	rgb 31,  4,  0
	rgb  0,  0,  8

	rgb 31, 31, 22
	rgb 27, 21,  3
	rgb  5, 12, 31
	rgb  0,  0,  8

	rgb 31, 31, 22
	rgb  5, 12, 31
	rgb 23,  8,  2
	rgb  0,  0,  8

	rgb  5, 12, 31
	rgb 31, 31, 22
	rgb 31,  4,  0
	rgb  0,  0,  8

RocketPackPal::
	db 0
	db 6

	rgb 31, 31, 31
	rgb 30, 30, 10
	rgb 12,  0,  0
	rgb  0,  0,  0

	rgb 31, 31, 31
	rgb 20,  0,  0
	rgb 31,  0,  0
	rgb  0,  0,  0

	rgb 16, 16, 16
	rgb 24, 24, 24
	rgb 31,  0,  0
	rgb  0,  0,  0

	rgb 16, 16, 16
	rgb 24, 24, 24
	rgb 31, 31, 31
	rgb  0,  0,  0

	rgb  0, 16, 31
	rgb  0,  0, 31
	rgb 16,  0, 31
	rgb 31,  0, 31

	rgb 31,  0, 16
	rgb 16, 16, 16
	rgb 24, 24, 24
	rgb 31, 31, 31

AmbitionPackPal::
	db 0
	db 6

	rgb 31, 29, 16
	rgb  9,  7, 11
	rgb  5,  6,  6
	rgb  2,  2,  2

	rgb 31, 29, 16
	rgb  9,  7, 11
	rgb 24,  0,  7
	rgb  2,  2,  2

	rgb 31, 29, 16
	rgb 31, 20,  4
	rgb  5,  6,  6
	rgb  2,  2,  2

	rgb 31, 29, 16
	rgb 17,  3, 11
	rgb  5,  6,  6
	rgb  2,  2,  2

	rgb 31, 29, 16
	rgb 24,  0,  7
	rgb  5,  6,  6
	rgb  2,  2,  2

	rgb 31, 31, 31
	rgb  0,  0, 31
	rgb  0,  0,  0
	rgb  2,  2,  2

BoosterGROAMPal::
	db 0
	db 1

	rgb  0, 21,  0
	rgb 31, 31, 31
	rgb 28,  0,  0
	rgb  4,  0,  0

; the duelists' portraits, from the second game. see engine/portraits.asm. each has:
; - the number of expressions: 1, or 3 (normal, happy and sad, one above the other in the .png)
; - three palettes
; - which tile goes where, 36 bytes for each expression
; - which of the palettes it has there, 36 bytes for each expression
; - the tiles, each different one only once
SECTION "Portraits", ROMX

PlayerPortrait::
	db 1
	INCBIN "gfx/duelists/player.gbcpal"
	INCBIN "gfx/duelists/player.tilemap"
	INCBIN "gfx/duelists/player.attrmap"
	INCBIN "gfx/duelists/player.2bpp"

RonaldPortrait::
	db 3
	INCBIN "gfx/duelists/ronald.gbcpal"
	INCBIN "gfx/duelists/ronald.tilemap"
	INCBIN "gfx/duelists/ronald.attrmap"
	INCBIN "gfx/duelists/ronald.2bpp"

SamPortrait::
	db 3
	INCBIN "gfx/duelists/sam.gbcpal"
	INCBIN "gfx/duelists/sam.tilemap"
	INCBIN "gfx/duelists/sam.attrmap"
	INCBIN "gfx/duelists/sam.2bpp"

ImakuniPortrait::
	db 3
	INCBIN "gfx/duelists/imakuni.gbcpal"
	INCBIN "gfx/duelists/imakuni.tilemap"
	INCBIN "gfx/duelists/imakuni.attrmap"
	INCBIN "gfx/duelists/imakuni.2bpp"

NikkiPortrait::
	db 3
	INCBIN "gfx/duelists/nikki.gbcpal"
	INCBIN "gfx/duelists/nikki.tilemap"
	INCBIN "gfx/duelists/nikki.attrmap"
	INCBIN "gfx/duelists/nikki.2bpp"

RickPortrait::
	db 3
	INCBIN "gfx/duelists/rick.gbcpal"
	INCBIN "gfx/duelists/rick.tilemap"
	INCBIN "gfx/duelists/rick.attrmap"
	INCBIN "gfx/duelists/rick.2bpp"

KenPortrait::
	db 3
	INCBIN "gfx/duelists/ken.gbcpal"
	INCBIN "gfx/duelists/ken.tilemap"
	INCBIN "gfx/duelists/ken.attrmap"
	INCBIN "gfx/duelists/ken.2bpp"

AmyPortrait::
	db 3
	INCBIN "gfx/duelists/amy.gbcpal"
	INCBIN "gfx/duelists/amy.tilemap"
	INCBIN "gfx/duelists/amy.attrmap"
	INCBIN "gfx/duelists/amy.2bpp"

IsaacPortrait::
	db 3
	INCBIN "gfx/duelists/isaac.gbcpal"
	INCBIN "gfx/duelists/isaac.tilemap"
	INCBIN "gfx/duelists/isaac.attrmap"
	INCBIN "gfx/duelists/isaac.2bpp"

MitchPortrait::
	db 3
	INCBIN "gfx/duelists/mitch.gbcpal"
	INCBIN "gfx/duelists/mitch.tilemap"
	INCBIN "gfx/duelists/mitch.attrmap"
	INCBIN "gfx/duelists/mitch.2bpp"

GenePortrait::
	db 3
	INCBIN "gfx/duelists/gene.gbcpal"
	INCBIN "gfx/duelists/gene.tilemap"
	INCBIN "gfx/duelists/gene.attrmap"
	INCBIN "gfx/duelists/gene.2bpp"

MurrayPortrait::
	db 3
	INCBIN "gfx/duelists/murray.gbcpal"
	INCBIN "gfx/duelists/murray.tilemap"
	INCBIN "gfx/duelists/murray.attrmap"
	INCBIN "gfx/duelists/murray.2bpp"

CourtneyPortrait::
	db 3
	INCBIN "gfx/duelists/courtney.gbcpal"
	INCBIN "gfx/duelists/courtney.tilemap"
	INCBIN "gfx/duelists/courtney.attrmap"
	INCBIN "gfx/duelists/courtney.2bpp"

StevePortrait::
	db 3
	INCBIN "gfx/duelists/steve.gbcpal"
	INCBIN "gfx/duelists/steve.tilemap"
	INCBIN "gfx/duelists/steve.attrmap"
	INCBIN "gfx/duelists/steve.2bpp"

JackPortrait::
	db 3
	INCBIN "gfx/duelists/jack.gbcpal"
	INCBIN "gfx/duelists/jack.tilemap"
	INCBIN "gfx/duelists/jack.attrmap"
	INCBIN "gfx/duelists/jack.2bpp"

RodPortrait::
	db 3
	INCBIN "gfx/duelists/rod.gbcpal"
	INCBIN "gfx/duelists/rod.tilemap"
	INCBIN "gfx/duelists/rod.attrmap"
	INCBIN "gfx/duelists/rod.2bpp"

JosephPortrait::
	db 3
	INCBIN "gfx/duelists/joseph.gbcpal"
	INCBIN "gfx/duelists/joseph.tilemap"
	INCBIN "gfx/duelists/joseph.attrmap"
	INCBIN "gfx/duelists/joseph.2bpp"

DavidPortrait::
	db 3
	INCBIN "gfx/duelists/david.gbcpal"
	INCBIN "gfx/duelists/david.tilemap"
	INCBIN "gfx/duelists/david.attrmap"
	INCBIN "gfx/duelists/david.2bpp"

ErikPortrait::
	db 3
	INCBIN "gfx/duelists/erik.gbcpal"
	INCBIN "gfx/duelists/erik.tilemap"
	INCBIN "gfx/duelists/erik.attrmap"
	INCBIN "gfx/duelists/erik.2bpp"

JohnPortrait::
	db 3
	INCBIN "gfx/duelists/john.gbcpal"
	INCBIN "gfx/duelists/john.tilemap"
	INCBIN "gfx/duelists/john.attrmap"
	INCBIN "gfx/duelists/john.2bpp"

AdamPortrait::
	db 3
	INCBIN "gfx/duelists/adam.gbcpal"
	INCBIN "gfx/duelists/adam.tilemap"
	INCBIN "gfx/duelists/adam.attrmap"
	INCBIN "gfx/duelists/adam.2bpp"

JonathanPortrait::
	db 3
	INCBIN "gfx/duelists/jonathan.gbcpal"
	INCBIN "gfx/duelists/jonathan.tilemap"
	INCBIN "gfx/duelists/jonathan.attrmap"
	INCBIN "gfx/duelists/jonathan.2bpp"

JoshuaPortrait::
	db 3
	INCBIN "gfx/duelists/joshua.gbcpal"
	INCBIN "gfx/duelists/joshua.tilemap"
	INCBIN "gfx/duelists/joshua.attrmap"
	INCBIN "gfx/duelists/joshua.2bpp"

NicholasPortrait::
	db 3
	INCBIN "gfx/duelists/nicholas.gbcpal"
	INCBIN "gfx/duelists/nicholas.tilemap"
	INCBIN "gfx/duelists/nicholas.attrmap"
	INCBIN "gfx/duelists/nicholas.2bpp"

BrandonPortrait::
	db 3
	INCBIN "gfx/duelists/brandon.gbcpal"
	INCBIN "gfx/duelists/brandon.tilemap"
	INCBIN "gfx/duelists/brandon.attrmap"
	INCBIN "gfx/duelists/brandon.2bpp"

MatthewPortrait::
	db 3
	INCBIN "gfx/duelists/matthew.gbcpal"
	INCBIN "gfx/duelists/matthew.tilemap"
	INCBIN "gfx/duelists/matthew.attrmap"
	INCBIN "gfx/duelists/matthew.2bpp"

RyanPortrait::
	db 3
	INCBIN "gfx/duelists/ryan.gbcpal"
	INCBIN "gfx/duelists/ryan.tilemap"
	INCBIN "gfx/duelists/ryan.attrmap"
	INCBIN "gfx/duelists/ryan.2bpp"

AndrewPortrait::
	db 3
	INCBIN "gfx/duelists/andrew.gbcpal"
	INCBIN "gfx/duelists/andrew.tilemap"
	INCBIN "gfx/duelists/andrew.attrmap"
	INCBIN "gfx/duelists/andrew.2bpp"

ChrisPortrait::
	db 3
	INCBIN "gfx/duelists/chris.gbcpal"
	INCBIN "gfx/duelists/chris.tilemap"
	INCBIN "gfx/duelists/chris.attrmap"
	INCBIN "gfx/duelists/chris.2bpp"

MichaelPortrait::
	db 3
	INCBIN "gfx/duelists/michael.gbcpal"
	INCBIN "gfx/duelists/michael.tilemap"
	INCBIN "gfx/duelists/michael.attrmap"
	INCBIN "gfx/duelists/michael.2bpp"

DanielPortrait::
	db 3
	INCBIN "gfx/duelists/daniel.gbcpal"
	INCBIN "gfx/duelists/daniel.tilemap"
	INCBIN "gfx/duelists/daniel.attrmap"
	INCBIN "gfx/duelists/daniel.2bpp"

RobertPortrait::
	db 3
	INCBIN "gfx/duelists/robert.gbcpal"
	INCBIN "gfx/duelists/robert.tilemap"
	INCBIN "gfx/duelists/robert.attrmap"
	INCBIN "gfx/duelists/robert.2bpp"

BrittanyPortrait::
	db 3
	INCBIN "gfx/duelists/brittany.gbcpal"
	INCBIN "gfx/duelists/brittany.tilemap"
	INCBIN "gfx/duelists/brittany.attrmap"
	INCBIN "gfx/duelists/brittany.2bpp"

KristinPortrait::
	db 3
	INCBIN "gfx/duelists/kristin.gbcpal"
	INCBIN "gfx/duelists/kristin.tilemap"
	INCBIN "gfx/duelists/kristin.attrmap"
	INCBIN "gfx/duelists/kristin.2bpp"

HeatherPortrait::
	db 3
	INCBIN "gfx/duelists/heather.gbcpal"
	INCBIN "gfx/duelists/heather.tilemap"
	INCBIN "gfx/duelists/heather.attrmap"
	INCBIN "gfx/duelists/heather.2bpp"

SaraPortrait::
	db 3
	INCBIN "gfx/duelists/sara.gbcpal"
	INCBIN "gfx/duelists/sara.tilemap"
	INCBIN "gfx/duelists/sara.attrmap"
	INCBIN "gfx/duelists/sara.2bpp"

AmandaPortrait::
	db 3
	INCBIN "gfx/duelists/amanda.gbcpal"
	INCBIN "gfx/duelists/amanda.tilemap"
	INCBIN "gfx/duelists/amanda.attrmap"
	INCBIN "gfx/duelists/amanda.2bpp"

JenniferPortrait::
	db 3
	INCBIN "gfx/duelists/jennifer.gbcpal"
	INCBIN "gfx/duelists/jennifer.tilemap"
	INCBIN "gfx/duelists/jennifer.attrmap"
	INCBIN "gfx/duelists/jennifer.2bpp"

JessicaPortrait::
	db 3
	INCBIN "gfx/duelists/jessica.gbcpal"
	INCBIN "gfx/duelists/jessica.tilemap"
	INCBIN "gfx/duelists/jessica.attrmap"
	INCBIN "gfx/duelists/jessica.2bpp"

StephaniePortrait::
	db 3
	INCBIN "gfx/duelists/stephanie.gbcpal"
	INCBIN "gfx/duelists/stephanie.tilemap"
	INCBIN "gfx/duelists/stephanie.attrmap"
	INCBIN "gfx/duelists/stephanie.2bpp"

AaronPortrait::
	db 3
	INCBIN "gfx/duelists/aaron.gbcpal"
	INCBIN "gfx/duelists/aaron.tilemap"
	INCBIN "gfx/duelists/aaron.attrmap"
	INCBIN "gfx/duelists/aaron.2bpp"

LinkOpponentPortrait::
	db 1
	INCBIN "gfx/duelists/link_opponent.gbcpal"
	INCBIN "gfx/duelists/link_opponent.tilemap"
	INCBIN "gfx/duelists/link_opponent.attrmap"
	INCBIN "gfx/duelists/link_opponent.2bpp"

RocketMPortrait::
	db 3
	INCBIN "gfx/duelists/rocket_m.gbcpal"
	INCBIN "gfx/duelists/rocket_m.tilemap"
	INCBIN "gfx/duelists/rocket_m.attrmap"
	INCBIN "gfx/duelists/rocket_m.2bpp"

RocketFPortrait::
	db 3
	INCBIN "gfx/duelists/rocket_f.gbcpal"
	INCBIN "gfx/duelists/rocket_f.tilemap"
	INCBIN "gfx/duelists/rocket_f.attrmap"
	INCBIN "gfx/duelists/rocket_f.2bpp"
