MAHOGANYTOWN_RAGECANDYBAR_PRICE EQU 300
MAHOGANYTOWN_SNOW_BLOCK EQU $89

EVENT_MAHOGANY_SKIER_HIDDEN EQU EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
EVENT_MAHOGANY_SKIER_CRASH_POSE_HIDDEN EQU EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
EVENT_MAHOGANY_SKIER_WALK_POSE_HIDDEN EQU EVENT_TEMPORARY_UNTIL_MAP_RELOAD_3
EVENT_MAHOGANY_SNOW_BURST_HIDDEN EQU EVENT_TEMPORARY_UNTIL_MAP_RELOAD_4
EVENT_MAHOGANY_GOGGLES_HIDDEN EQU EVENT_TEMPORARY_UNTIL_MAP_RELOAD_5

	object_const_def ; object_event constants
	const MAHOGANYTOWN_POKEFAN_M
	const MAHOGANYTOWN_GRAMPS
	const MAHOGANYTOWN_FISHER
	const MAHOGANYTOWN_LASS
	const MAHOGANYTOWN_LANCE
	const MAHOGANYTOWN_DRAGON
	const MAHOGANYTOWN_SKIER
	const MAHOGANYTOWN_SKIER_CRASH
	const MAHOGANYTOWN_SKIER_WALK
	const MAHOGANYTOWN_SNOW_BURST
	const MAHOGANYTOWN_GOGGLES
	const MAHOGANYTOWN_SNOW_BURST_LEFT
	const MAHOGANYTOWN_SNOW_BURST_TOP
	const MAHOGANYTOWN_SNOW_BURST_RIGHT

MahoganyTown_MapScripts:
	db 2 ; scene scripts
	scene_script .DummyScene0 ; SCENE_DEFAULT
	scene_script .DummyScene1 ; SCENE_FINISHED

	db 3 ; callbacks
	callback MAPCALLBACK_NEWMAP, .FlyPoint
	callback MAPCALLBACK_TILES, .Snowman
	callback MAPCALLBACK_OBJECTS, .Objects

.DummyScene0:
	end

.DummyScene1:
	end

.FlyPoint:
	setflag ENGINE_FLYPOINT_MAHOGANY
	return

.Snowman:
	checkevent EVENT_MAHOGANY_SKIER_CRASHED
	iffalse .SnowmanDone
	changeblock 6, 4, MAHOGANYTOWN_SNOW_BLOCK
.SnowmanDone:
	return

.Objects:
	disappear MAHOGANYTOWN_SKIER
	disappear MAHOGANYTOWN_SKIER_CRASH
	disappear MAHOGANYTOWN_SKIER_WALK
	disappear MAHOGANYTOWN_SNOW_BURST
	disappear MAHOGANYTOWN_GOGGLES
	checkevent EVENT_MAHOGANY_SKIER_CRASHED
	iffalse .LanceAndDragon
	checkevent EVENT_MAHOGANY_SKIER_LEFT
	iftrue .CheckGoggles
	appear MAHOGANYTOWN_SKIER_CRASH
.CheckGoggles:
	checkevent EVENT_MAHOGANY_GOGGLES_PICKED_UP
	iftrue .LanceAndDragon
	appear MAHOGANYTOWN_GOGGLES

.LanceAndDragon:
	checkevent EVENT_CLEARED_ROCKET_HIDEOUT
	iftrue .HideLanceAndDragon
	checkevent EVENT_UNCOVERED_STAIRCASE_IN_MAHOGANY_MART
	iftrue .HideLanceAndDragon
	checkevent EVENT_DECIDED_TO_HELP_LANCE
	iffalse .HideLanceAndDragon
	checkevent EVENT_MAHOGANY_TOWN_LANCE_AND_DRAGONITE
	iftrue .HideLanceAndDragon
	appear MAHOGANYTOWN_LANCE
	appear MAHOGANYTOWN_DRAGON
	return

.HideLanceAndDragon:
	disappear MAHOGANYTOWN_LANCE
	disappear MAHOGANYTOWN_DRAGON
	return

MahoganyTownTryARageCandyBarScript:
	showemote EMOTE_SHOCK, MAHOGANYTOWN_POKEFAN_M, 15
	applymovement MAHOGANYTOWN_POKEFAN_M, MovementData_0x1900a9
	follow PLAYER, MAHOGANYTOWN_POKEFAN_M
	applymovement PLAYER, MovementData_0x1900a7
	stopfollow
	turnobject PLAYER, RIGHT
	scall RageCandyBarMerchantScript
	applymovement MAHOGANYTOWN_POKEFAN_M, MovementData_0x1900ad
	end

MahoganyTownPokefanMScript:
	faceplayer
RageCandyBarMerchantScript:
	checkevent EVENT_CLEARED_ROCKET_HIDEOUT
	iftrue .ClearedRocketHideout
	scall .SellRageCandyBars
	end

.ClearedRocketHideout:
	opentext
	writetext RageCandyBarMerchantSoldOutText
	waitbutton
	closetext
	end

.SellRageCandyBars:
	opentext
	writetext RageCandyBarMerchantTryOneText
	special PlaceMoneyTopRight
	yesorno
	iffalse .Refused
	checkmoney YOUR_MONEY, MAHOGANYTOWN_RAGECANDYBAR_PRICE
	ifequal HAVE_LESS, .NotEnoughMoney
	giveitem RAGECANDYBAR
	iffalse .NoRoom
	waitsfx
	playsound SFX_TRANSACTION
	takemoney YOUR_MONEY, MAHOGANYTOWN_RAGECANDYBAR_PRICE
	special PlaceMoneyTopRight
	writetext RageCandyBarMerchantSavorItText
	waitbutton
	closetext
	end

.NotEnoughMoney:
	writetext RageCandyBarMerchantNotEnoughMoneyText
	waitbutton
	closetext
	end

.Refused:
	writetext RageCandyBarMerchantRefusedText
	waitbutton
	closetext
	end

.NoRoom:
	writetext RageCandyBarMerchantNoRoomText
	waitbutton
	closetext
	end

MahoganyTownGrampsScript:
	faceplayer
	opentext
	checkevent EVENT_CLEARED_ROCKET_HIDEOUT
	iftrue .ClearedRocketHideout
	writetext MahoganyTownGrampsText
	waitbutton
	closetext
	end

.ClearedRocketHideout:
	writetext MahoganyTownGrampsText_ClearedRocketHideout
	waitbutton
	closetext
	end

MahoganyTownFisherScript:
	jumptextfaceplayer MahoganyTownFisherText

MahoganyTownLassScript:
	jumptextfaceplayer MahoganyTownLassText

MahoganyTownSkierScene:
	checkevent EVENT_MAHOGANY_SKIER_CRASHED
	iftrue .Done
	appear MAHOGANYTOWN_SKIER
	pause 12
	applymovement MAHOGANYTOWN_SKIER, MahoganySkierCrashMovement
	disappear MAHOGANYTOWN_SKIER
	changeblock 6, 4, MAHOGANYTOWN_SNOW_BLOCK
	callasm .RedrawSnowmanBlock
	appear MAHOGANYTOWN_SNOW_BURST
	playsound SFX_HEADBUTT
	earthquake $44 ; two pixels for four frames
	turnobject MAHOGANYTOWN_SNOW_BURST, UP
	appear MAHOGANYTOWN_SNOW_BURST_LEFT
	appear MAHOGANYTOWN_SNOW_BURST_TOP
	appear MAHOGANYTOWN_SNOW_BURST_RIGHT
	pause 2
	disappear MAHOGANYTOWN_SNOW_BURST
	turnobject MAHOGANYTOWN_SNOW_BURST_LEFT, LEFT
	turnobject MAHOGANYTOWN_SNOW_BURST_TOP, LEFT
	turnobject MAHOGANYTOWN_SNOW_BURST_RIGHT, RIGHT
	appear MAHOGANYTOWN_SKIER_CRASH
	special UpdateSprites
	pause 5
	disappear MAHOGANYTOWN_SNOW_BURST_LEFT
	disappear MAHOGANYTOWN_SNOW_BURST_TOP
	disappear MAHOGANYTOWN_SNOW_BURST_RIGHT
	moveobject MAHOGANYTOWN_GOGGLES, 7, 5
	appear MAHOGANYTOWN_GOGGLES
	playsound SFX_THROW_BALL
	applymovement MAHOGANYTOWN_GOGGLES, MahoganyGogglesBounceMovement
	writeobjectxy MAHOGANYTOWN_GOGGLES
	setevent EVENT_MAHOGANY_SKIER_CRASHED
.Done:
	end

.RedrawSnowmanBlock:
	; Patch the metatile in the rolling BG map at its current scroll anchor.
	; The two player trigger tiles put (6, 4) at screen column 12 and row 4 or 2.
	call LoadMapPart
	call GetMovementPermissions
.WaitForScroll:
	ldh a, [hBGMapUpdate]
	and a
	jr z, .LocateBlock
	call DelayFrame
	jr .WaitForScroll
.LocateBlock:
	ld a, [wYCoord]
	cp 6
	ld de, 4 * SCREEN_WIDTH + 12
	ld bc, 4 * BG_MAP_WIDTH
	jr z, .LocateVRAM
	ld de, 2 * SCREEN_WIDTH + 12
	ld bc, 2 * BG_MAP_WIDTH
.LocateVRAM:
	ld hl, wBGMapAnchor
	ld a, [hli]
	ld h, [hl]
	ld l, a
	add hl, bc
	res 2, h
	ld a, l
	and $e0
	ld b, a
	ld a, l
	add 12
	and $1f
	or b
	ld l, a
	push hl
	push de
	ld hl, wTileMap
	add hl, de
	ld bc, wBGMapBuffer
	call .CopyBlock
	pop de
	ld hl, wAttrMap
	add hl, de
	ld bc, wBGMapPalBuffer
	call .CopyBlock
	pop de

	; VBlank copies two adjacent tiles per destination and wraps each row.
	ld hl, wBGMapBufferPtrs
	ld c, METATILE_WIDTH
.QueueRow:
	ld [hl], e
	inc hl
	ld [hl], d
	inc hl
	ld a, e
	and $e0
	ld b, a
	ld a, e
	add 2
	and $1f
	or b
	ld [hli], a
	ld [hl], d
	inc hl
	ld a, e
	add BG_MAP_WIDTH
	ld e, a
	jr nc, .NextRow
	inc d
	res 2, d
.NextRow:
	dec c
	jr nz, .QueueRow
	ld a, METATILE_WIDTH * METATILE_WIDTH / 2
	ldh [hBGMapTileCount], a
	ld a, 1
	ldh [hBGMapUpdate], a
	ret

.CopyBlock:
	ld e, METATILE_WIDTH
.CopyRow:
	rept METATILE_WIDTH
		ld a, [hli]
		ld [bc], a
		inc bc
	endr
	ld a, l
	add SCREEN_WIDTH - METATILE_WIDTH
	ld l, a
	jr nc, .NextSourceRow
	inc h
.NextSourceRow:
	dec e
	jr nz, .CopyRow
	ret

MahoganyTownSkierCrashScript:
	opentext
	writetext MahoganySkierOwwText
	waitbutton
	closetext
	scall MahoganySkierStandUp
	faceobject MAHOGANYTOWN_SKIER_WALK, PLAYER
	opentext
	writetext MahoganySkierThanksText
	waitbutton
	closetext
	sjump MahoganySkierExitFromCrash

MahoganyTownGogglesScript::
	opentext
	verbosegiveitem SAFETY_GOGGLES
	iffalse .Done
	disappear MAHOGANYTOWN_GOGGLES
	setevent EVENT_MAHOGANY_GOGGLES_PICKED_UP
	checkevent EVENT_MAHOGANY_SKIER_LEFT
	iftrue .Done
	writetext MahoganySkierHeyText
	waitbutton
	closetext
	scall MahoganySkierStandUp
	; The north side of the item is already adjacent to the skier.
	readvar VAR_YCOORD
	ifequal 6, .Confront
	applymovement MAHOGANYTOWN_SKIER_WALK, MahoganySkierApproachMovement
.Confront:
	faceobject MAHOGANYTOWN_SKIER_WALK, PLAYER
	faceobject PLAYER, MAHOGANYTOWN_SKIER_WALK
	opentext
	writetext MahoganySkierAngryText
	waitbutton
	takeitem SAFETY_GOGGLES, 1
	writetext MahoganySkierTookGogglesText
	waitbutton
	writetext MahoganySkierGoodbyeText
	waitbutton
	closetext
	setevent EVENT_MAHOGANY_SKIER_TOOK_GOGGLES
	readvar VAR_YCOORD
	ifequal 6, MahoganySkierExitFromCrash
	disappear MAHOGANYTOWN_SKIER_WALK
	moveobject MAHOGANYTOWN_SKIER, 7, 7
	appear MAHOGANYTOWN_SKIER
	applymovement MAHOGANYTOWN_SKIER, MahoganySkierExitFromBallMovement
	sjump MahoganySkierExitWest
.Done:
	closetext
	end

MahoganySkierStandUp:
	disappear MAHOGANYTOWN_SKIER_CRASH
	appear MAHOGANYTOWN_SKIER_WALK
	return

MahoganySkierExitFromCrash:
	disappear MAHOGANYTOWN_SKIER_WALK
	moveobject MAHOGANYTOWN_SKIER, 7, 5
	appear MAHOGANYTOWN_SKIER
	readvar VAR_YCOORD
	ifequal 6, .GoAroundPlayer
	applymovement MAHOGANYTOWN_SKIER, MahoganySkierExitFromCrashMovement
	sjump MahoganySkierExitWest
.GoAroundPlayer:
	applymovement MAHOGANYTOWN_SKIER, MahoganySkierExitAroundPlayerMovement

MahoganySkierExitWest:
	applymovement MAHOGANYTOWN_SKIER, MahoganySkierExitWestMovement
	disappear MAHOGANYTOWN_SKIER
	setevent EVENT_MAHOGANY_SKIER_LEFT
	end

MahoganyTownLanceScript:
	faceplayer
	opentext
	writetext MahoganyTownLanceText
	waitbutton
	closetext
	turnobject MAHOGANYTOWN_LANCE, UP
	applymovement MAHOGANYTOWN_LANCE, MahoganyTownLanceEntersHideoutMovement
	playsound SFX_EXIT_BUILDING
	disappear MAHOGANYTOWN_LANCE
	waitsfx
	applymovement MAHOGANYTOWN_DRAGON, MahoganyTownDragonEntersHideoutMovement
	playsound SFX_EXIT_BUILDING
	disappear MAHOGANYTOWN_DRAGON
	setevent EVENT_MAHOGANY_TOWN_LANCE_AND_DRAGONITE
	setmapscene MAHOGANY_MART_1F, SCENE_MAHOGANYMART1F_LANCE_UNCOVERS_STAIRS
	waitsfx
	end

MahoganyTownDragonScript:
	faceplayer
	opentext
	writetext MahoganyTownDragonText
	cry DRAGONITE
	waitbutton
	closetext
	end

MahoganyTownSign:
	jumptext MahoganyTownSignText

MahoganyTownRagecandybarSign:
	jumptext MahoganyTownRagecandybarSignText

MahoganyGymSign:
	jumptext MahoganyGymSignText

MahoganyTownPokecenterSign:
	jumpstd pokecentersign

MovementData_0x1900a4:
	step DOWN
	big_step UP
	turn_head DOWN
MovementData_0x1900a7:
	step LEFT
	step_end

MovementData_0x1900a9:
	step RIGHT
	step DOWN
	turn_head LEFT
	step_end

MovementData_0x1900ad:
	step UP
	turn_head DOWN
	step_end

MahoganyTownLanceEntersHideoutMovement:
	slow_step UP
	step_end

MahoganyTownDragonEntersHideoutMovement:
	slow_step RIGHT
	slow_step UP
	step_end

MahoganySkierCrashMovement:
	step LEFT
	step LEFT
	rept 4
		big_step UP
	endr
	step_end

MahoganyGogglesBounceMovement:
	jump_step DOWN
	step_end

MahoganySkierApproachMovement:
	step DOWN
	step DOWN
	step_end

; Bring the skier to (6, 6) without crossing the player or the item ball.
MahoganySkierExitFromCrashMovement:
	step DOWN
	step LEFT
	step_end

MahoganySkierExitAroundPlayerMovement:
	step LEFT
	step DOWN
	step_end

MahoganySkierExitFromBallMovement:
	step UP
	step LEFT
	step_end

MahoganySkierExitWestMovement:
	rept 7
		big_step LEFT
	endr
	step_end

RageCandyBarMerchantTryOneText:
	text "Hiya, kid!"

	para "I see you're new"
	line "in MAHOGANY TOWN."

	para "Since you're new,"
	line "you should try a"

	para "yummy RAGECANDY-"
	line "BAR!"

	para "Right now, it can"
	line "be yours for just"
	cont "¥300! Want one?"
	done

RageCandyBarMerchantSavorItText:
	text "Good! Savor it!"
	done

RageCandyBarMerchantNotEnoughMoneyText:
	text "You don't have"
	line "enough money."
	done

RageCandyBarMerchantRefusedText:
	text "Oh, fine then…"
	done

RageCandyBarMerchantNoRoomText:
	text "You don't have"
	line "room for this."
	done

RageCandyBarMerchantSoldOutText:
	text "RAGECANDYBAR's"
	line "sold out."

	para "I'm packing up."
	line "Don't bother me,"
	cont "kiddo."
	done

MahoganyTownGrampsText:
	text "Are you off to see"
	line "the GYARADOS ram-"
	cont "page at the LAKE?"
	done

MahoganyTownGrampsText_ClearedRocketHideout:
	text "MAGIKARP have"
	line "returned to LAKE"
	cont "OF RAGE."

	para "That should be"
	line "good news for the"
	cont "anglers there."
	done

MahoganyTownFisherText:
	text "Since you came"
	line "this far, take the"

	para "time to do some"
	line "sightseeing."

	para "You should head"
	line "north and check"

	para "out LAKE OF RAGE"
	line "right now."
	done

MahoganyTownLassText:
	text "Visit Grandma's"
	line "shop. She sells"

	para "stuff that nobody"
	line "else has."
	done

MahoganySkierOwwText:
	text "Owwww…"

	para "I really need to"
	line "work on my"
	cont "stopping."
	done

MahoganySkierThanksText:
	text "Thanks for"
	line "checking on me."

	para "That's awfully"
	line "sweet of you!"

	para "Oh! My SAFE"
	line "GOGGLES fell"
	cont "out of my bag."

	para "You can keep them."
	line "Clearly, seeing"
	cont "where I'm going"
	cont "isn't helping me"
	cont "much anyway!"
	done

MahoganySkierHeyText:
	text "HEY!"
	done

MahoganySkierAngryText:
	text "I crash and burn"
	line "and you just start"
	cont "looking through"
	cont "my stuff?!"

	para "Unbelievable!"
	line "Give me those!"
	done

MahoganySkierTookGogglesText:
	text "<PLAYER>'s SAFE"
	line "GOGGLES were"
	cont "taken away!"
	done

MahoganySkierGoodbyeText:
	text "I'm out of here,"
	line "jerk!"
	done

MahoganyTownLanceText:
	text "Good, you made"
	line "it."

	para "Let's go,"
	line "<PLAYER>."
	done

MahoganyTownDragonText:
	text "DRAGONITE:"
	line "Dragonite!"
	done

MahoganyTownSignText:
	text "MAHOGANY TOWN"

	para "Welcome to the"
	line "Home of the Ninja"
	done

MahoganyTownRagecandybarSignText:
	text "While visiting"
	line "MAHOGANY TOWN, try"
	cont "a RAGECANDYBAR!"
	done

MahoganyGymSignText:
	text "MAHOGANY TOWN"
	line "#MON GYM"
	cont "LEADER: PRYCE"

	para "The Teacher of"
	line "Winter's Harshness"
	done

MahoganyTownTownSignScienceClub:
	farsjump TcgTownSignScienceClub

MahoganyTown_MapEvents:
	db 0, 0 ; filler

	db 6 ; warp events
	warp_event 11,  7, MAHOGANY_MART_1F, 1
	warp_event 17,  7, MAHOGANY_RED_GYARADOS_SPEECH_HOUSE, 1
	warp_event  6, 13, MAHOGANY_GYM, 1
	warp_event 15, 13, MAHOGANY_POKECENTER_1F, 1
	warp_event  9,  1, ROUTE_43_MAHOGANY_GATE, 3
	warp_event  3,  5, TCG_SCIENCE_CLUB_ENTRANCE, 1

	db 4 ; coord events
	coord_event 19,  8, SCENE_DEFAULT, MahoganyTownTryARageCandyBarScript
	coord_event 19,  9, SCENE_DEFAULT, MahoganyTownTryARageCandyBarScript
	coord_event  4,  6, -1, MahoganyTownSkierScene
	coord_event  4,  7, -1, MahoganyTownSkierScene

	db 5 ; bg events
	bg_event  1,  5, BGEVENT_READ, MahoganyTownSign
	bg_event  9,  7, BGEVENT_READ, MahoganyTownRagecandybarSign
	bg_event  3, 13, BGEVENT_READ, MahoganyGymSign
	bg_event 16, 13, BGEVENT_READ, MahoganyTownPokecenterSign
	bg_event  4,  5, BGEVENT_READ, MahoganyTownTownSignScienceClub

	db 14 ; object events
	object_event 19,  8, SPRITE_POKEFAN_M, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MahoganyTownPokefanMScript, EVENT_MAHOGANY_TOWN_POKEFAN_M_BLOCKS_EAST
	; Gramps patrols west of the skier's turn at (7, 9).
	object_event  5,  9, SPRITE_GRAMPS, SPRITEMOVEDATA_WALK_LEFT_RIGHT, 1, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MahoganyTownGrampsScript, -1
	object_event  6, 14, SPRITE_FAT_GUY, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, MahoganyTownFisherScript, EVENT_MAHOGANY_TOWN_POKEFAN_M_BLOCKS_GYM
	object_event 12,  8, SPRITE_LASS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MahoganyTownLassScript, EVENT_MAHOGANY_MART_OWNERS
	object_event 11,  8, SPRITE_LANCE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MahoganyTownLanceScript, EVENT_MAHOGANY_TOWN_LANCE_AND_DRAGONITE
	object_event 10,  8, SPRITE_DRAGON, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MahoganyTownDragonScript, EVENT_MAHOGANY_TOWN_LANCE_AND_DRAGONITE
	object_event  9,  9, SPRITE_SKIER_NEW, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_PURPLE, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_MAHOGANY_SKIER_HIDDEN
	object_event  7,  5, SPRITE_SKIER_CRASH, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, PAL_NPC_PURPLE, OBJECTTYPE_SCRIPT, 0, MahoganyTownSkierCrashScript, EVENT_MAHOGANY_SKIER_CRASH_POSE_HIDDEN
	object_event  7,  5, SPRITE_SKIER_WALK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_PURPLE, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_MAHOGANY_SKIER_WALK_POSE_HIDDEN
	object_event  7,  5, SPRITE_SNOW_BURST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_MAHOGANY_SNOW_BURST_HIDDEN
	object_event  7,  7, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, MahoganyTownGogglesScript, EVENT_MAHOGANY_GOGGLES_HIDDEN
	object_event  6,  5, SPRITE_SNOW_BURST, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_MAHOGANY_SNOW_BURST_HIDDEN
	object_event  7,  4, SPRITE_SNOW_BURST, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_MAHOGANY_SNOW_BURST_HIDDEN
	object_event  8,  5, SPRITE_SNOW_BURST, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_MAHOGANY_SNOW_BURST_HIDDEN
