; palette data are read by LoadOBPalette, expected to be structured as so:
; the first byte has possible values of 0, 1 or 2
; - if 0, nothing is done;
; - if 1, then the next byte is written to OBP0 (or to OBP1 if wWhichOBP == $1);
; - if 2, then the next 2 bytes are written to OBP0 and OBP1 respectively
;   (or only the first written to OBP1 if wWhichOBP == $1, skipping the second byte)
; next there is a byte declaring the size of the palette data
; indicating the number of palettes

ParalysisPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 28, 28, 24
	rgb 28, 20, 12
	rgb  0,  0,  0

SleepPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 31
	rgb 28, 20, 12
	rgb  0,  0,  0

StarPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31,  0
	rgb 31, 13,  0
	rgb 11,  4,  0

PoisonPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 17, 17, 29
	rgb  8,  8, 24
	rgb  0,  0, 10

HitPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 23, 23
	rgb 31,  6,  7
	rgb  0,  0,  0

DamagePal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 31
	rgb 15, 15, 15
	rgb  0,  0,  0

ThunderPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_WHITE, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 31
	rgb 31, 26,  0
	rgb  0,  0,  0

LightningPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_WHITE, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 31
	rgb 31, 26,  0
	rgb  0,  0,  0

SparkPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 31
	rgb 31, 31,  0
	rgb  0,  0,  0

BigLightningPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_WHITE, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 31
	rgb 31, 26,  0
	rgb  0,  0,  0

FlamePal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 30, 28, 13
	rgb 31, 17,  8
	rgb 12,  0,  0

FireSpinPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 30, 28, 13
	rgb 31, 17,  8
	rgb 12,  0,  0

FireBirdPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 30, 28, 13
	rgb 31, 17,  8
	rgb 12,  0,  0

WaterDropPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_DARK, SHADE_BLACK ; OBP0

	db 1

	rgb 16, 23, 20
	rgb 20, 31, 31
	rgb  6, 14, 31
	rgb 14,  0, 31

WaterGunPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb  0, 31, 31
	rgb  0, 15, 31
	rgb  0,  0, 21

WhirlpoolPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_DARK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb  0, 31, 31
	rgb  0, 15, 31
	rgb  0,  0,  9

HydroPumpPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb  0, 31, 31
	rgb  0, 15, 31
	rgb  0,  0, 21

SnowPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 31
	rgb  0, 15, 31
	rgb  0, 15, 31

PsychicPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_DARK, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb  7, 20, 31
	rgb  5, 13, 27
	rgb  0,  1,  8

LeerPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb 28, 28, 24
	rgb 31, 31, 31
	rgb 31,  0,  8
	rgb  7,  0,  3

BeamPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 28, 20, 20
	rgb 28, 12, 12
	rgb 12,  4,  4

HyperBeamPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 22
	rgb 28, 20, 12
	rgb  0,  0,  0

RockThrowPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb 28, 28, 24
	rgb 31, 31, 31
	rgb 21, 13,  0
	rgb  0,  0,  0

PunchPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_DARK, SHADE_BLACK ; OBP0

	db 1

	rgb 28, 28, 24
	rgb 31, 12,  0
	rgb 28,  0,  0
	rgb  8,  0,  0

StretchKickPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 31
	rgb 28, 20, 12
	rgb  0,  0,  0

SlashPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 18
	rgb 18, 19,  4
	rgb  6,  7,  0

WhipPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_DARK, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 18
	rgb 31, 13,  0
	rgb  6,  7,  0

SonicboomPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 18
	rgb 18, 19,  4
	rgb  6,  7,  0

DrillPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 28, 28, 28
	rgb 20, 20, 20
	rgb  6,  7,  0

PotPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb 16, 23, 20
	rgb 31, 31,  0
	rgb 31, 20,  0
	rgb  7,  1,  0

BonePal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 31
	rgb 20, 20, 16
	rgb  6,  7,  0

PlanetPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb  1, 10, 23
	rgb 26, 31, 18
	rgb  6,  7,  0

NeedlesPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_DARK, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 28, 25, 31
	rgb 16, 14, 22
	rgb  0,  0, 13

WhiteGasPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb 30, 31, 29
	rgb 25, 25, 25
	rgb  1,  1,  1

PowderPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb 31, 31, 30
	rgb 31, 31, 24
	rgb 10,  9,  0

GooPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 26, 31, 18
	rgb 19, 23, 13
	rgb  6,  7,  0

BubblePal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 26, 29, 31
	rgb 13, 16, 28
	rgb  6,  7,  0

StringPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 27, 31, 27
	rgb 13, 16, 28
	rgb  6,  7,  0

HeartPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb 31, 26, 31
	rgb 31, 16, 27
	rgb 14,  0,  5

LurePal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb 31, 31, 30
	rgb 27, 16, 23
	rgb  0,  0,  2

SkullPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_DARK, SHADE_BLACK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb 31, 31, 30
	rgb 11, 10, 10
	rgb  0,  0,  2

SmallStarPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb 31, 31, 24
	rgb 31, 28, 18
	rgb 13, 10,  0

NotePal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb 31, 31, 30
	rgb 31, 31, 30
	rgb  5,  2,  0

SoundPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 23
	rgb 26, 26,  4
	rgb 16,  3,  0

PetalPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb 31, 28, 31
	rgb 31, 22, 29
	rgb 19,  8, 12

ProtectPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 23
	rgb 26, 26,  4
	rgb  6,  7,  0

BarrierPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb 31, 31, 28
	rgb 13, 23, 30
	rgb  1, 11,  8

SpeedPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_DARK, SHADE_BLACK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb 30, 31, 31
	rgb  8,  8, 12
	rgb  0,  0,  5

WhirlwindPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb 27, 29, 31
	rgb 18, 20, 31
	rgb  8,  4, 10

CryPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_WHITE, SHADE_BLACK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb 31, 31, 30
	rgb 18, 26, 30
	rgb  0,  0,  3

QuestionMarkPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb 31, 31, 30
	rgb 31,  4,  4
	rgb 12,  2,  0

ExplosionPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb 31, 31, 26
	rgb 23, 21, 22
	rgb  3,  3,  3

HealPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 31
	rgb 26, 26,  4
	rgb  6,  7,  0

DrainPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_DARK, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 29, 24, 24
	rgb 17,  5,  5
	rgb  6,  7,  0

DarkGasPal::
	db 1
	gbpal SHADE_DARK, SHADE_LIGHT, SHADE_DARK, SHADE_BLACK ; OBP0

	db 1

	rgb 11, 11, 11
	rgb 25, 23, 23
	rgb 14, 13, 13
	rgb  3,  3,  3

SmallGlowPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31,  7
	rgb 31, 24,  6
	rgb 11,  3,  0

BallPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 31
	rgb 20, 20, 16
	rgb  6,  7,  0

CatPawPal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_DARK, SHADE_BLACK ; OBP0

	db 1

	rgb 28, 28, 24
	rgb 31, 31,  0
	rgb 31, 17,  0
	rgb  9,  3,  0

WavePal::
	db 1
	gbpal SHADE_DARK, SHADE_WHITE, SHADE_LIGHT, SHADE_BLACK ; OBP0

	db 1

	rgb  0,  0,  0
	rgb 31, 31, 31
	rgb 20, 20, 16
	rgb  6,  7,  0

DuelCardPal::
	db 1
	gbpal SHADE_DARK, SHADE_LIGHT, SHADE_DARK, SHADE_BLACK ; OBP0

	db 1

	rgb 16, 16, 20
	rgb 28, 28, 24
	rgb 12, 12, 20
	rgb  0,  0,  0

CoinPal::
	db 1
	gbpal SHADE_WHITE, SHADE_LIGHT, SHADE_DARK, SHADE_BLACK ; OBP0

	db 1

	rgb 28, 28, 24
	rgb 31, 19,  0
	rgb 23, 10,  0
	rgb  0,  0,  0

DuelResultPal::
	db 1
	gbpal SHADE_LIGHT, SHADE_DARK, SHADE_WHITE, SHADE_BLACK ; OBP0

	db 1

	rgb 20, 20, 16
	rgb 31,  0,  0
	rgb 31, 31,  0
	rgb  0,  0,  0

ColosseumBoosterPal::
	db 0
	db 7

	rgb 28, 28, 28
	rgb 28, 28,  0
	rgb 28, 16,  0
	rgb  4,  0,  0

	rgb 28, 28, 28
	rgb  0,  0, 28
	rgb  0,  0,  4
	rgb  4,  0,  0

	rgb 28, 28, 28
	rgb 24,  4,  0
	rgb 28, 16,  0
	rgb  4,  0,  0

	rgb 28, 28, 28
	rgb 28, 28,  0
	rgb 24,  4,  0
	rgb  4,  0,  0

	rgb 28, 28, 28
	rgb  4, 12,  0
	rgb 28, 16,  0
	rgb  4,  0,  0

	rgb  0,  0,  0
	rgb 28,  0,  0
	rgb 28, 12,  0
	rgb 28, 28,  0

	rgb  0,  0,  0
	rgb 28,  0,  0
	rgb 28, 12,  0
	rgb 28, 28,  0

DefaultDmgPal::
	db 1
	gbpal SHADE_WHITE, SHADE_LIGHT, SHADE_DARK, SHADE_BLACK ; OBP0

	db 0
