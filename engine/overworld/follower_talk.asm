; Talking to the follower (Crystal Clear 7F:4BF9 onward).
; The selection order is the same as Crystal Clear's: status, then HP, then a
; recent terrain event, then a random topic that is not the same as the last
; one (wFollowerTalkLast). The lines themselves are placeholders written for
; Crimson Crystal; add more per topic in the text section below.

	const_def
	const FOLLOWER_TOPIC_GENERIC    ; 0
	const FOLLOWER_TOPIC_HAPPINESS  ; 1
	const FOLLOWER_TOPIC_TIME       ; 2
	const FOLLOWER_TOPIC_MAP        ; 3
	const FOLLOWER_TOPIC_HOMETOWN   ; 4
	const FOLLOWER_TOPIC_TILE       ; 5
	const FOLLOWER_TOPIC_TYPE       ; 6
DEF NUM_FOLLOWER_TOPICS EQU const_value

FollowerTalkScript::
; 7F:4BF9
	callasm FollowerTalkSetup
	faceplayer
	callasm FollowerTalkStatus
	ifequal 1, .status
	callasm FollowerTalkLowHP
	iftrue .low_hp
	callasm FollowerTalkRecentEvent
	iftrue .event
	callasm FollowerPickTopic
	ifequal FOLLOWER_TOPIC_HAPPINESS, .happiness
	ifequal FOLLOWER_TOPIC_TIME, .time
	ifequal FOLLOWER_TOPIC_MAP, .map
	ifequal FOLLOWER_TOPIC_HOMETOWN, .hometown
	ifequal FOLLOWER_TOPIC_TILE, .tile
	ifequal FOLLOWER_TOPIC_TYPE, .type
.generic
	callasm FollowerTalkGenericText
	sjump FollowerTalkLookAroundAndSpeak

.status
; 7F:4E97 - poisoned, burned, frostbitten or paralyzed: shake and cry weakly
	applymovement FOLLOWER, FollowerMovement_Wobble
	callasm FollowerCry
	sjump FollowerTalkSpeak

.low_hp
; 7F:4F7A
	applymovement FOLLOWER, FollowerMovement_Wobble
	callasm FollowerCry
	sjump FollowerTalkSpeak

.event
; 7F:649D
	sjump FollowerTalkLookAroundAndSpeak

.happiness
; 7F:5326
	callasm FollowerTalkHappinessText
	readmem wFollowerTalkHappy
	iftrue FollowerTalkHopAndSpeak
	sjump FollowerTalkLookAroundAndSpeak

.time
; 7F:5E81
	callasm FollowerTalkTimeText
	sjump FollowerTalkLookAroundAndSpeak

.map
; 7F:6000 - exact map line, if the map has one
	callasm FollowerTalkMapText
	iffalse .generic
	sjump FollowerTalkLookAroundAndSpeak

.hometown
; 7F:5020 - back where it was caught
	callasm FollowerTalkHometownText
	iffalse .generic
	sjump FollowerTalkHopAndSpeak

.tile
; 7F:4DCD
	callasm FollowerTalkTileText
	iffalse .generic
	sjump FollowerTalkLookAroundAndSpeak

.type
; 7F:547B
	callasm FollowerTalkTypeText
	sjump FollowerTalkLookAroundAndSpeak

FollowerTalkLookAroundAndSpeak:
; 7F:4CDF - normal reaction: look around ($6A), cry, then the line
	applymovement FOLLOWER, FollowerMovement_LookAround
	callasm FollowerCry
	sjump FollowerTalkSpeak

FollowerTalkHopAndSpeak:
; 7F:4D02 - happy reaction: two hops
	applymovement FOLLOWER, FollowerMovement_DoubleHop
	callasm FollowerCry
FollowerTalkSpeak:
; 7F:4CE7 - print the line stored by FollowerSetText
	opentext
	repeattext -1, -1
	waitbutton
	closetext
	end

FollowerMovement_Wobble:
	follower_wobble
	step_end

FollowerMovement_LookAround:
	follower_look_around
	step_end

FollowerMovement_DoubleHop:
	follower_hop
	follower_hop
	step_end

; ------------------------------------------------------------------

FollowerTalkSetup:
; 7F:4DB9 + 7F:4D60 - reset the idle counter, copy the nickname
	call FollowerGetObjectStruct
	jr c, .name
	ld hl, OBJECT_FOLLOWER_IDLE
	add hl, bc
	ld [hl], 0
.name
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	ld hl, wPartyMonNicknames
	ld bc, MON_NAME_LENGTH
	call AddNTimes
	ld de, wStringBuffer1
	ld bc, MON_NAME_LENGTH
	jp CopyBytes

FollowerCry:
; 7F:4E22
	call FollowerDecodeIndex
	call FollowerGetSpeciesID
	jp PlayMonCry

FollowerSetText:
; hl = text in this bank
	ld a, BANK(@)
	ld [wScriptTextBank], a
	ld a, l
	ld [wScriptTextAddr], a
	ld a, h
	ld [wScriptTextAddr + 1], a
	ld a, TRUE
	ld [wScriptVar], a
	ret

FollowerPickFromList:
; hl = list of text pointers, a = count; picks one at random
	push hl
	ld c, a
	call Random
	ldh a, [hRandomAdd]
.mod
	cp c
	jr c, .got
	sub c
	jr .mod
.got
	pop hl
	ld c, a
	ld b, 0
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jr FollowerSetText

FollowerTalkStatus:
; 7F:4F37 - wScriptVar = 1 for poison/burn/frostbite/paralysis with a line set
	xor a
	ld [wScriptVar], a
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	ld hl, wPartyMon1Status
	call GetPartyLocation
	ld a, [hl]
	ld hl, FollowerPoisonedText
	bit PSN, a
	jr nz, .set
	ld hl, FollowerBurnedText
	bit BRN, a
	jr nz, .set
	ld hl, FollowerFrostbiteText
	bit FRZ, a ; frostbite
	jr nz, .set
	ld hl, FollowerParalyzedText
	bit PAR, a
	jr nz, .set
	ret
.set
	call FollowerSetText
	ld a, 1
	ld [wScriptVar], a
	ret

FollowerTalkLowHP:
; 7F:4FDC - HP at or below a quarter of max
	xor a
	ld [wScriptVar], a
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	ld hl, wPartyMon1HP
	call GetPartyLocation
	ld a, [hli]
	ld d, a
	ld e, [hl]
	inc hl
	ld a, [hli] ; max HP
	ld b, a
	ld c, [hl]
	srl b
	rr c
	srl b
	rr c ; max / 4
	ld a, b
	cp d
	ret c
	jr nz, .low
	ld a, e
	cp c
	jr z, .low
	ret nc
.low
	ld hl, FollowerLowHPText
	jp FollowerSetText

FollowerTalkRecentEvent:
; 7F:69FB - read and clear the follower's last terrain reaction
	xor a
	ld [wScriptVar], a
	call FollowerGetObjectStruct
	ret c
	ld hl, OBJECT_FOLLOWER_REACTION
	add hl, bc
	ld a, [hl]
	ld [hl], 0
	ld hl, FollowerSlidIceText
	cp FOLLOWER_REACT_SLID_ON_ICE
	jr z, .set
	ld hl, FollowerWalkedIceText
	cp FOLLOWER_REACT_WALKED_ICE
	jr z, .set
	ld hl, FollowerFloatedIceText
	cp FOLLOWER_REACT_FLOATED_ICE
	jr z, .set
	ld hl, FollowerLedgeText
	cp FOLLOWER_REACT_LEDGE
	jr z, .set
	ret
.set
	jp FollowerSetText

FollowerPickTopic:
; 7F:4D48 - random topic other than the last one
	ld a, [wFollowerTalkLast]
	ld b, a
.loop
	call Random
	ldh a, [hRandomAdd]
	and 7
	cp NUM_FOLLOWER_TOPICS
	jr nc, .loop
	cp b
	jr z, .loop
	ld [wFollowerTalkLast], a
	ld [wScriptVar], a
	ret

FollowerTalkGenericText:
	ld hl, FollowerGenericTexts
	ld a, (FollowerGenericTexts.end - FollowerGenericTexts) / 2
	jp FollowerPickFromList

FollowerTalkHappinessText:
; 7F:5326 - thresholds 250/200/150/100/70/50/20
	xor a
	ld [wFollowerTalkHappy], a
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	ld hl, wPartyMon1Happiness
	call GetPartyLocation
	ld a, [hl]
	ld hl, FollowerHappinessTexts
.loop
	cp [hl]
	jr nc, .found
	inc hl
	inc hl
	inc hl
	jr .loop
.found
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wFollowerPartyIndex]
	push hl
	ld hl, wPartyMon1Happiness
	call GetPartyLocation
	ld a, [hl]
	pop hl
	cp 200
	jr c, .set
	ld a, TRUE
	ld [wFollowerTalkHappy], a
.set
	jp FollowerSetText

FollowerTalkTimeText:
; 7F:5E81
	ld a, [wTimeOfDay]
	ld hl, FollowerMorningText
	and a ; MORN_F
	jr z, .set
	ld hl, FollowerDayText
	dec a ; DAY_F
	jr z, .set
	ld hl, FollowerNightText
	dec a ; NITE_F
	jr z, .set
	ld hl, FollowerEveningText ; DUSK_F
.set
	jp FollowerSetText

FollowerTalkMapText:
; 7F:6020 - first exact match in FollowerMapTexts
	xor a
	ld [wScriptVar], a
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	ld hl, FollowerMapTexts
.loop
	ld a, [hli]
	cp -1
	ret z
	cp b
	jr nz, .next
	ld a, [hl]
	cp c
	jr z, .found
.next
	inc hl
	inc hl
	inc hl
	jr .loop
.found
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp FollowerSetText

FollowerTalkHometownText:
; 7F:5038 - the current landmark matches where the follower was caught
	xor a
	ld [wScriptVar], a
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	ld hl, wPartyMon1CaughtLocation
	call GetPartyLocation
	ld a, [hl]
	and CAUGHT_LOCATION_MASK
	ret z
	ld d, a
	push de
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	pop de
	cp d
	ret nz
	ld hl, FollowerHometownText
	jp FollowerSetText

FollowerTalkTileText:
; 7F:4DCD - grass, water edges and the like under or next to the follower
	xor a
	ld [wScriptVar], a
	call FollowerGetObjectStruct
	ret c
	ld hl, OBJECT_STANDING_TILE
	add hl, bc
	ld a, [hl]
	ld hl, FollowerGrassText
	cp COLL_TALL_GRASS
	jr z, .set
	cp COLL_LONG_GRASS
	jr z, .set
	ld hl, FollowerIceText
	cp COLL_ICE
	jr z, .set
	; water beside the player, who stands next to the follower to talk to
	; it (the player's own tile is never water while the follower is out,
	; and HI_NYBBLE_WATER would also match ice there)
	ld hl, FollowerWaterText
	ld de, wTileDown ; wTileDown, wTileUp, wTileLeft, wTileRight
	ld c, NUM_DIRECTIONS
.water
	ld a, [de]
	inc de
	call GetTileCollision ; preserves bc, de and hl
	cp WATERTILE
	jr z, .set
	dec c
	jr nz, .water
	ret
.set
	jp FollowerSetText

FollowerTalkTypeText:
; 7F:547B - a line for the follower's primary type
	call FollowerGetObjectStruct
	ld a, FIRE
	jr c, .got
	ld hl, OBJECT_FOLLOWER_TYPE1
	add hl, bc
	ld a, [hl]
.got
	ld hl, FollowerTypeTexts
	ld c, a
.loop
	ld a, [hli]
	cp -1
	jr z, .generic
	cp c
	jr z, .found
	inc hl
	inc hl
	jr .loop
.found
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp FollowerSetText
.generic
	jp FollowerTalkGenericText

INCLUDE "data/follower/talk_text.asm"
