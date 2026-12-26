GiveBoosterPack:
	ld c, a
	ld a, [wd291]
	push af
	push bc
	call DisableLCD
	call InitMenuScreen
	xor a
	ld [wTextBoxFrameType], a
	pop bc
	push bc
	ld b, 0
	ld hl, BoosterTypes
	add hl, bc
	ld a, [hl]
	ld c, a
	add a
	add a
	ld c, a
	ld hl, BoosterScenesAndNameTexts
	add hl, bc
	ld a, [hli]
	push hl
	lb bc, 6, 0
	call LoadBoosterGfx
	pop hl
	ld a, [hli]
	ld [wTxRam3], a
	xor a
	ld [wTxRam3 + 1], a
	ld a, [hli]
	ld [wTxRam2], a
	ld a, [hl]
	ld [wTxRam2 + 1], a
	call FlashWhiteScreen
	call PauseSong
	ld a, MUSIC_BOOSTER_PACK
	call PlaySong
	pop bc
	ld a, c
	farcall GenerateBoosterPack
	ldtx hl, ReceivedBoosterPackText
	ld a, [wAnotherBoosterPack]
	cp TRUE
	jr nz, .first_booster
	ldtx hl, AndAnotherBoosterPackText
.first_booster
	call PrintScrollableText_NoTextBoxLabel
	call WaitForSongToFinish
	call ResumeSong
	ldtx hl, CheckedCardsInBoosterPackText
	call PrintScrollableText_NoTextBoxLabel
	call DisableLCD
	call SetDefaultPalettes
	call ZeroObjectPositions
	ld a, TRUE
	ld [wVBlankOAMCopyToggle], a
	ld a, $4
	ld [wTextBoxFrameType], a
	farcall OpenBoosterPack
	farcall WhiteOutDMGPals
	call DoFrameIfLCDEnabled
	pop af
	ld [wd291], a
	ret

BoosterTypes:
	table_width 1
	db BOOSTER_ENERGY     ; BOOSTER_ENERGY_RANDOM
	db BOOSTER_PREMIER    ; BOOSTER_PREMIER_PACK
	db BOOSTER_LEGENDS    ; BOOSTER_LEGENDS_PACK
	db BOOSTER_LOST_ISLE  ; BOOSTER_LOST_ISLE_PACK
	db BOOSTER_ASSAULT    ; BOOSTER_ASSAULT_PACK
	db BOOSTER_FLIGHT     ; BOOSTER_FLIGHT_PACK
	db BOOSTER_ROCKET     ; BOOSTER_ROCKET_PACK
	db BOOSTER_AMBITION   ; BOOSTER_AMBITION_PACK
	assert_table_length NUM_BOOSTERS

BoosterScenesAndNameTexts:
	db SCENE_COLOSSEUM_BOOSTER, SCENE_COLOSSEUM_BOOSTER
	tx EnergyBoosterText

	db SCENE_PREMIER_PACK, SCENE_PREMIER_PACK
	tx PremierBoosterText

	db SCENE_LEGENDS_PACK, SCENE_LEGENDS_PACK
	tx LegendsBoosterText

	db SCENE_LOST_ISLE_PACK, SCENE_LOST_ISLE_PACK
	tx LostIsleBoosterText

	db SCENE_ASSAULT_PACK, SCENE_ASSAULT_PACK
	tx AssaultBoosterText

	db SCENE_FLIGHT_PACK, SCENE_FLIGHT_PACK
	tx FlightBoosterText

	db SCENE_ROCKET_PACK, SCENE_ROCKET_PACK
	tx RocketBoosterText

	db SCENE_AMBITION_PACK, SCENE_AMBITION_PACK
	tx AmbitionBoosterText

_PauseMenu_Exit:
	ret
