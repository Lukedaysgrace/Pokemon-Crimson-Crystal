	object_const_def ; object_event constants
	const GOLDENRODCITY_POKEFAN_M1
	const GOLDENRODCITY_YOUNGSTER1
	const GOLDENRODCITY_COOLTRAINER_F1
	const GOLDENRODCITY_COOLTRAINER_F2
	const GOLDENRODCITY_YOUNGSTER2
	const GOLDENRODCITY_LASS
	const GOLDENRODCITY_GRAMPS
	const GOLDENRODCITY_ROCKETSCOUT
	const GOLDENRODCITY_ROCKET1
	const GOLDENRODCITY_ROCKET2
	const GOLDENRODCITY_ROCKET3
	const GOLDENRODCITY_ROCKET4
	const GOLDENRODCITY_ROCKET5
	const GOLDENRODCITY_ROCKET6
	const GOLDENRODCITY_MOVETUTOR
	const GOLDENRODCITY_MUNCHLAX

DEF GOLDENROD_SHUCKS_CAN_OPEN_BLOCK EQU $b0
DEF GOLDENROD_FRIEND_BALL_CAN_OPEN_BLOCK EQU $b1
DEF GOLDENROD_HYPER_POTION_CAN_OPEN_BLOCK EQU $b2
DEF GOLDENROD_FUDGE_CAN_OPEN_BLOCK EQU $b3
DEF GOLDENROD_FUDGE_CAN_CLOSED_BLOCK EQU $ae
DEF EVENT_GOLDENROD_MUNCHLAX_HIDDEN EQU EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1

GoldenrodCity_MapScripts:
	db 0 ; scene scripts

	db 3 ; callbacks
	callback MAPCALLBACK_NEWMAP, .FlyPointAndFloria
	callback MAPCALLBACK_OBJECTS, .Objects
	callback MAPCALLBACK_TILES, .TrashCans

.FlyPointAndFloria:
	setflag ENGINE_FLYPOINT_GOLDENROD
	setflag ENGINE_REACHED_GOLDENROD
	checkevent EVENT_MET_FLORIA
	iftrue .FloriaDone
	clearevent EVENT_FLORIA_AT_SUDOWOODO
.FloriaDone:
	return

.Objects:
	clearevent EVENT_GOLDENROD_MUNCHLAX_HIDDEN
	checkflag ENGINE_GOLDENROD_CAUGHT_MUNCHLAX
	iftrue .HideMunchlax
	checkflag ENGINE_GOLDENROD_FOUGHT_MUNCHLAX_TONIGHT
	iffalse .MoveTutor
.HideMunchlax:
	setevent EVENT_GOLDENROD_MUNCHLAX_HIDDEN
.MoveTutor:
	checkevent EVENT_BEAT_PRYCE
	iffalse .MoveTutorDone
	checkitem COIN_CASE
	iffalse .MoveTutorDisappear
	readvar VAR_WEEKDAY
	ifequal WEDNESDAY, .MoveTutorAppear
	ifequal SATURDAY, .MoveTutorAppear
.MoveTutorDisappear:
	disappear GOLDENRODCITY_MOVETUTOR
	return

.MoveTutorAppear:
	checkflag ENGINE_DAILY_MOVE_TUTOR
	iftrue .MoveTutorDone
	appear GOLDENRODCITY_MOVETUTOR
.MoveTutorDone:
	return

.TrashCans:
	callasm GoldenrodCityInitTrashNight
	checkflag ENGINE_GOLDENROD_SHUCKS_CAN_OPEN
	iffalse .FriendBallCan
	changeblock 7, 22, GOLDENROD_SHUCKS_CAN_OPEN_BLOCK
.FriendBallCan:
	checkflag ENGINE_GOLDENROD_TRASH_FRIEND_BALL
	iffalse .HyperPotionCan
	changeblock 11, 31, GOLDENROD_FRIEND_BALL_CAN_OPEN_BLOCK
.HyperPotionCan:
	checkflag ENGINE_GOLDENROD_TRASH_HYPER_POTION
	iffalse .FudgeCan
	changeblock 6, 6, GOLDENROD_HYPER_POTION_CAN_OPEN_BLOCK
.FudgeCan:
	callasm GoldenrodCitySetFudgeCanBlock
	return

GoldenrodCityInitTrashNight:
	call UpdateTime
GoldenrodCityUpdateTrashNight:
	call GoldenrodCityGetTrashNight
.update
	ld hl, wGoldenrodTrashFlags
	bit GOLDENROD_TRASH_INITIALIZED_F, [hl]
	jr nz, .check_night
	ld [hl], 1 << GOLDENROD_TRASH_INITIALIZED_F
.check_night
	cp -1
	jr z, .clear_night
	ld hl, wGoldenrodTrashNight
	cp [hl]
	ret z
	ld [hl], a
.clear_night
	ld hl, wGoldenrodTrashFlags
	ld a, [hl]
	and $ff ^ GOLDENROD_TRASH_NIGHT_MASK
	ld [hl], a
	ret

GoldenrodCityGetTrashNight:
	ld a, [wTimeOfDay]
	cp NITE_F
	ld a, -1
	ret nz
	; Early morning hours below 4 AM belong to the previous evening.
	; The RTC day wraps at 140 independently of the player's start day.
	ld a, [wStartDay]
	ld b, a
	ld a, [wCurDay]
	sub b
	ld b, a
	ldh a, [hHours]
	cp MORN_HOUR
	ld a, b
	jr nc, .normalize
	dec a
.normalize
	cp -1
	jr nz, .wrap
	ld a, 139
.wrap
	cp 140
	ret c
	sub 140
	ret

GoldenrodCitySetFudgeCanBlock:
	ld de, (36 + 4) * $100 + 26 + 4
	call GetBlockLocation
	ld a, [wGoldenrodTrashFlags]
	and (1 << GOLDENROD_TRASH_FUDGE_F) | (1 << GOLDENROD_TRASH_NIGHT_OPEN_F)
	ld a, GOLDENROD_FUDGE_CAN_CLOSED_BLOCK
	jr z, .write
	ld a, GOLDENROD_FUDGE_CAN_OPEN_BLOCK
.write
	cp [hl]
	ld [hl], a
	ret

GoldenrodCityRefreshTrashClock::
	; Keep the last sprite refresh separate from the night used by the tile
	; callback. Closing a menu can reload tiles and leave the object masks live.
	call GoldenrodCityGetTrashNight
	ld hl, wGoldenrodTrashObservedNight
	cp [hl]
	ret z
	ld b, a
	ld a, [wScriptRunning]
	and a
	ret nz
	; QueueMapTopLeftQuarter places the can from wXCoord and wBGMapAnchor,
	; which only agree once the camera has settled. Mid-step the anchor has
	; already moved, so the quarter would be drawn one tile off. Leave the
	; observed night alone and retry once the player is standing still.
	ld a, [wPlayerStepFlags]
	and a
	ret nz
	ld a, b
	ld [hl], a
	call GoldenrodCityUpdateTrashNight.update
	ld a, [wTimeOfDay]
	cp NITE_F
	jr nz, .hide_munchlax
	ld a, [wGoldenrodTrashFlags]
	and (1 << GOLDENROD_TRASH_CAUGHT_MUNCHLAX_F) | (1 << GOLDENROD_TRASH_FOUGHT_MUNCHLAX_F)
	jr nz, .hide_munchlax
	xor a
	ld [wObjectMasks + GOLDENRODCITY_MUNCHLAX - 1], a
	farcall InitializeVisibleSprites
	jr .can
.hide_munchlax
	ld a, GOLDENRODCITY_MUNCHLAX - 1
	call DeleteObjectStruct
.can
	call GoldenrodCitySetFudgeCanBlock
	ret z
	push af
	call BufferScreen
	; The changed quadrant contains the can at (36, 26). The viewport
	; starts four movement tiles before the player's current coordinates.
	ld a, [wXCoord]
	ld c, a
	ld a, 36 + 4
	sub c
	cp SCREEN_WIDTH / 2
	jr nc, .offscreen
	ld c, a
	ld a, [wYCoord]
	ld b, a
	ld a, 26 + 4
	sub b
	cp SCREEN_HEIGHT / 2
	jr nc, .offscreen
	ld b, a
	pop af
	farcall_a QueueMapTopLeftQuarter
	ret
.offscreen
	pop af
	ret

GoldenrodCityShucksTrashCan:
	checkflag ENGINE_GOLDENROD_SHUCKS_CAN_OPEN
	iftrue .Read
	setflag ENGINE_GOLDENROD_SHUCKS_CAN_OPEN
	changeblock 7, 22, GOLDENROD_SHUCKS_CAN_OPEN_BLOCK
.Read:
	jumptext GoldenrodCityShucksTrashCanText

GoldenrodCityFriendBallTrashCan:
	checkflag ENGINE_GOLDENROD_TRASH_FRIEND_BALL
	iftrue GoldenrodCityEmptyTrashCan
	opentext
	verbosegiveitem FRIEND_BALL
	iffalse GoldenrodCityTrashCanCloseText
	setflag ENGINE_GOLDENROD_TRASH_FRIEND_BALL
	changeblock 11, 31, GOLDENROD_FRIEND_BALL_CAN_OPEN_BLOCK
	sjump GoldenrodCityTrashCanCloseText

GoldenrodCityHyperPotionTrashCan:
	checkflag ENGINE_GOLDENROD_TRASH_HYPER_POTION
	iftrue GoldenrodCityEmptyTrashCan
	opentext
	verbosegiveitem HYPER_POTION
	iffalse GoldenrodCityTrashCanCloseText
	setflag ENGINE_GOLDENROD_TRASH_HYPER_POTION
	changeblock 6, 6, GOLDENROD_HYPER_POTION_CAN_OPEN_BLOCK
	sjump GoldenrodCityTrashCanCloseText

GoldenrodCityFudgeTrashCan:
	callasm GoldenrodCityUpdateTrashNight
	checkflag ENGINE_GOLDENROD_TRASH_FUDGE
	iftrue GoldenrodCityEmptyTrashCan
	checktime NITE
	iftrue .AtNight
	opentext
	verbosegiveitem MOOMOO_FUDGE
	iffalse GoldenrodCityTrashCanCloseText
	setflag ENGINE_GOLDENROD_TRASH_FUDGE
	changeblock 36, 26, GOLDENROD_FUDGE_CAN_OPEN_BLOCK
	sjump GoldenrodCityTrashCanCloseText
.AtNight:
	checkflag ENGINE_GOLDENROD_TRASH_NIGHT_OPEN
	iftrue .Read
	setflag ENGINE_GOLDENROD_TRASH_NIGHT_OPEN
	changeblock 36, 26, GOLDENROD_FUDGE_CAN_OPEN_BLOCK
.Read:
	jumptext GoldenrodCityMunchlaxTrashCanText

GoldenrodCityTrashCanCloseText:
	closetext
	end

GoldenrodCityEmptyTrashCan:
	jumptext GoldenrodCityEmptyTrashCanText

GoldenrodCityMunchlax:
	callasm GoldenrodCityUpdateTrashNight
	checktime NITE
	iffalse .Leave
	checkflag ENGINE_GOLDENROD_CAUGHT_MUNCHLAX
	iftrue .Leave
	checkflag ENGINE_GOLDENROD_FOUGHT_MUNCHLAX_TONIGHT
	iftrue .Leave
	checkitem MOOMOO_FUDGE
	iftrue .Awake
	jumptext GoldenrodCityMunchlaxAsleepText
.Awake:
	turnobject GOLDENRODCITY_MUNCHLAX, LEFT
	pause 1
	opentext
	writetext GoldenrodCityMunchlaxAwakeText
	cry MUNCHLAX
	waitbutton
	closetext
	setflag ENGINE_GOLDENROD_FOUGHT_MUNCHLAX_TONIGHT
	loadvar VAR_BATTLETYPE, BATTLETYPE_FORCEITEM
	loadwildmon MUNCHLAX, 15
	startbattle
	special CheckCaughtWildMon
	iffalse .AfterBattle
	setflag ENGINE_GOLDENROD_CAUGHT_MUNCHLAX
.AfterBattle:
	disappear GOLDENRODCITY_MUNCHLAX
	reloadmapafterbattle
	end
.Leave:
	disappear GOLDENRODCITY_MUNCHLAX
	end

GoldenrodCityShucksTrashCanText:
	text "YUCK! Shouldn't"
	line "have looked."
	done

GoldenrodCityEmptyTrashCanText:
	text "It's empty."
	done

GoldenrodCityMunchlaxTrashCanText:
	text "Looks like"
	line "Munchlax ate"
	cont "everything in"
	cont "here…"
	done

GoldenrodCityMunchlaxAsleepText:
	text "Munchlax must have"
	line "ate everything in"
	cont "the trashcan and"
	cont "passed out."
	done

GoldenrodCityMunchlaxAwakeText:
	text "Munchlax smells"
	line "the fudge in your"
	cont "PACK!"
	done

MoveTutorScript:
	faceplayer
	opentext
	writetext GoldenrodCityMoveTutorAskTeachAMoveText
	yesorno
	iffalse .Refused
	special DisplayCoinCaseBalance
	writetext GoldenrodCityMoveTutorAsk4000CoinsOkayText
	yesorno
	iffalse .Refused2
	checkcoins 4000
	ifequal HAVE_LESS, .NotEnoughMoney
	writetext GoldenrodCityMoveTutorWhichMoveShouldITeachText
	loadmenu .MoveMenuHeader
	verticalmenu
	closewindow
	ifequal MOVETUTOR_FLAMETHROWER, .Flamethrower
	ifequal MOVETUTOR_THUNDERBOLT, .Thunderbolt
	ifequal MOVETUTOR_ICE_BEAM, .IceBeam
	sjump .Incompatible

.Flamethrower:
	setval MOVETUTOR_FLAMETHROWER
	writetext UnknownText_0x1991cf
	special MoveTutor
	ifequal FALSE, .TeachMove
	sjump .Incompatible

.Thunderbolt:
	setval MOVETUTOR_THUNDERBOLT
	writetext UnknownText_0x1991cf
	special MoveTutor
	ifequal FALSE, .TeachMove
	sjump .Incompatible

.IceBeam:
	setval MOVETUTOR_ICE_BEAM
	writetext UnknownText_0x1991cf
	special MoveTutor
	ifequal FALSE, .TeachMove
	sjump .Incompatible

.MoveMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 2, 15, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR ; flags
	db 4 ; items
	db "FLAMETHROWER@"
	db "THUNDERBOLT@"
	db "ICE BEAM@"
	db "CANCEL@"

.Refused:
	writetext GoldenrodCityMoveTutorAwwButTheyreAmazingText
	waitbutton
	closetext
	end

.Refused2:
	writetext GoldenrodCityMoveTutorHmTooBadText
	waitbutton
	closetext
	end

.TeachMove:
	writetext GoldenrodCityMoveTutorIfYouUnderstandYouveMadeItText
	buttonsound
	takecoins 4000
	waitsfx
	playsound SFX_TRANSACTION
	special DisplayCoinCaseBalance
	writetext GoldenrodCityMoveTutorFarewellKidText
	waitbutton
	closetext
	readvar VAR_FACING
	ifequal RIGHT, .WalkAroundPlayer
	applymovement GOLDENRODCITY_MOVETUTOR, GoldenrodCityMoveTutorEnterGameCornerMovement
	sjump .GoInside

.WalkAroundPlayer:
	applymovement GOLDENRODCITY_MOVETUTOR, GoldenrodCityMoveTutorWalkAroundPlayerThenEnterGameCornerMovement
.GoInside:
	playsound SFX_ENTER_DOOR
	disappear GOLDENRODCITY_MOVETUTOR
	clearevent EVENT_GOLDENROD_GAME_CORNER_MOVE_TUTOR
	setflag ENGINE_DAILY_MOVE_TUTOR
	waitsfx
	end

.Incompatible:
	writetext GoldenrodCityMoveTutorBButText
	waitbutton
	closetext
	end

.NotEnoughMoney:
	writetext GoldenrodCityMoveTutorYouDontHaveEnoughCoinsText
	waitbutton
	closetext
	end

GoldenrodCityPokefanMScript:
	jumptextfaceplayer GoldenrodCityPokefanMText

GoldenrodCityCooltrainerF1Script:
	faceplayer
	opentext
	checkevent EVENT_CLEARED_RADIO_TOWER
	iftrue .ClearedRadioTower
	writetext GoldenrodCityCooltrainerF1Text
	waitbutton
	closetext
	end

.ClearedRadioTower:
	writetext GoldenrodCityCooltrainerF1Text_ClearedRadioTower
	waitbutton
	closetext
	end

GoldenrodCityCooltrainerF2Script:
	faceplayer
	opentext
	checkflag ENGINE_RADIO_CARD
	iftrue .GotRadioCard
	writetext GoldenrodCityCooltrainerF2Text
	waitbutton
	closetext
	end

.GotRadioCard:
	writetext GoldenrodCityCooltrainerF2Text_GotRadioCard
	waitbutton
	closetext
	end

GoldenrodCityYoungster2Script:
	jumptextfaceplayer GoldenrodCityYoungster2Text

GoldenrodCityLassScript:
	jumptextfaceplayer GoldenrodCityLassText

GoldenrodCityGrampsScript:
	jumptextfaceplayer GoldenrodCityGrampsText

GoldenrodCityRocketScoutScript:
	opentext
	writetext GoldenrodCityRocketScoutText1
	buttonsound
	faceplayer
	writetext GoldenrodCityRocketScoutText2
	waitbutton
	closetext
	turnobject GOLDENRODCITY_ROCKETSCOUT, UP
	end

GoldenrodCityRocket1Script:
	jumptextfaceplayer GoldenrodCityRocket1Text

GoldenrodCityRocket2Script:
	jumptextfaceplayer GoldenrodCityRocket2Text

GoldenrodCityRocket3Script:
	jumptextfaceplayer GoldenrodCityRocket3Text

GoldenrodCityRocket4Script:
	jumptextfaceplayer GoldenrodCityRocket4Text

GoldenrodCityRocket5Script:
	jumptextfaceplayer GoldenrodCityRocket5Text

GoldenrodCityRocket6Script:
	jumptextfaceplayer GoldenrodCityRocket6Text

GoldenrodCityStationSign:
	jumptext GoldenrodCityStationSignText

GoldenrodCityRadioTowerSign:
	jumptext GoldenrodCityRadioTowerSignText

GoldenrodDeptStoreSign:
	jumptext GoldenrodDeptStoreSignText

GoldenrodGymSign:
	jumptext GoldenrodGymSignText

GoldenrodCitySign:
	jumptext GoldenrodCitySignText

GoldenrodCityBikeShopSign:
	jumptext GoldenrodCityBikeShopSignText

GoldenrodCityGameCornerSign:
	jumptext GoldenrodCityGameCornerSignText

GoldenrodCityShucksSign:
	jumptext GoldenrodCityShucksSignText

GoldenrodCityShucksDoor:
	checktime NITE
	iftrue .Open
	jumptext GoldenrodCityShucksDoorText
.Open:
	end

GoldenrodCityNameRaterSign:
	jumptext GoldenrodCityNameRaterSignText

GoldenrodCityUndergroundSignNorth:
	jumptext GoldenrodCityUndergroundSignNorthText

GoldenrodCityUndergroundSignSouth:
	jumptext GoldenrodCityUndergroundSignSouthText

GoldenrodCityPokecenterSign:
	jumpstd pokecentersign

GoldenrodCityFlowerShopSign:
	jumptext GoldenrodCityFlowerShopSignText

GoldenrodCityMoveTutorEnterGameCornerMovement:
	step LEFT
	step LEFT
	step UP
	step_end

GoldenrodCityMoveTutorWalkAroundPlayerThenEnterGameCornerMovement:
	step DOWN
	step LEFT
	step LEFT
	step UP
	step UP
	step_end

GoldenrodCityPokefanMText:
	text "They built the new"
	line "RADIO TOWER to"

	para "replace the old,"
	line "creaky one."
	done

GoldenrodCityCooltrainerF1Text:
	text "Is that man in"
	line "black dressed up"

	para "like a TEAM ROCKET"
	line "member? How silly!"
	done

GoldenrodCityCooltrainerF1Text_ClearedRadioTower:
	text "Was that man in"
	line "black really part"

	para "of TEAM ROCKET? I"
	line "can't believe it!"
	done

GoldenrodCityCooltrainerF2Text:
	text "The RADIO TOWER in"
	line "GOLDENROD CITY is"
	cont "a landmark."

	para "They're running a"
	line "promotional cam- "
	cont "paign right now."

	para "They'll modify"
	line "your #GEAR,"

	para "so it can also"
	line "serve as a radio."
	done

GoldenrodCityCooltrainerF2Text_GotRadioCard:
	text "Oh, your #GEAR"
	line "works as a radio!"
	done

GoldenrodCityYoungster2Text:
	text "E-he-he-he…"

	para "I got in trouble"
	line "for playing in the"

	para "basement of the"
	line "DEPT.STORE."
	done

GoldenrodCityLassText:
	text "The man at that"
	line "house rates your"
	cont "#MON names."

	para "He can even rename"
	line "your #MON."
	done

GoldenrodCityGrampsText:
	text "Whew! This is one"
	line "big town. I don't"

	para "know where any-"
	line "thing is."
	done

GoldenrodCityRocketScoutText1:
	text "So this is the"
	line "RADIO TOWER…"
	done

GoldenrodCityRocketScoutText2:
	text "What do you want,"
	line "you pest? Scram!"
	done

GoldenrodCityRocket1Text:
	text "Stay out of the"
	line "way! Beat it!"
	done

GoldenrodCityRocket2Text:
	text "Take over the"
	line "RADIO TOWER…"

	para "What? It's none of"
	line "your business!"
	done

GoldenrodCityRocket3Text:
	text "#MON? They're"
	line "nothing more than"

	para "tools for making"
	line "money!"
	done

GoldenrodCityRocket4Text:
	text "Our dream will"
	line "soon come true…"

	para "It was such a long"
	line "struggle…"
	done

GoldenrodCityRocket5Text:
	text "Hey, brat! You"
	line "don't belong here!"
	cont "Get lost!"
	done

GoldenrodCityRocket6Text:
	text "Come taste the"
	line "true terror of"
	cont "TEAM ROCKET!"
	done

GoldenrodCityStationSignText:
	text "GOLDENROD CITY"
	line "STATION"
	done

GoldenrodCityRadioTowerSignText:
	text "GOLDENROD CITY"
	line "RADIO TOWER"
	done

GoldenrodDeptStoreSignText:
	text "Full Selection of"
	line "#MON Goods!"

	para "GOLDENROD CITY"
	line "DEPT.STORE"
	done

GoldenrodGymSignText:
	text "GOLDENROD CITY"
	line "#MON GYM"
	cont "LEADER: WHITNEY"

	para "The Incredibly"
	line "Pretty Girl!"
	done

GoldenrodCitySignText:
	text "GOLDENROD CITY"

	para "The Festive City"
	line "of Opulent Charm"
	done

GoldenrodCityBikeShopSignText:
	text "The World is a"
	line "Cycle Path!"
	cont "BIKE SHOP"
	done

GoldenrodCityGameCornerSignText:
	text "Your Playground!"

	para "GOLDENROD CITY"
	line "GAME CORNER"
	done

GoldenrodCityShucksSignText:
	text "A place where you"
	line "can come out of"
	cont "your shell!"

	para "SHUCKS"
	done

GoldenrodCityShucksDoorText:
	text "The door is"
	line "locked. There's a"
	cont "sign that says"
	cont "“Only open at"
	cont "night.”"
	done

GoldenrodCityNameRaterSignText:
	text "NAME RATER"

	para "Get Your #MON"
	line "Nicknames Rated"
	done

GoldenrodCityUndergroundSignNorthText:
	text "UNDERGROUND"
	line "ENTRANCE"
	done

GoldenrodCityUndergroundSignSouthText:
	text "UNDERGROUND"
	line "ENTRANCE"
	done

GoldenrodCityFlowerShopSignText:
	text "Blooming Beautiful"
	line "FLOWER SHOP"
	done

GoldenrodCityMoveTutorAskTeachAMoveText:
	text "I can teach your"
	line "#MON amazing"

	para "moves if you'd"
	line "like."

	para "Should I teach a"
	line "new move?"
	done

GoldenrodCityMoveTutorAsk4000CoinsOkayText:
	text "It will cost you"
	line "4000 coins. Okay?"
	done

GoldenrodCityMoveTutorAwwButTheyreAmazingText:
	text "Aww… But they're"
	line "amazing…"
	done

GoldenrodCityMoveTutorWhichMoveShouldITeachText:
	text "Wahahah! You won't"
	line "regret it!"

	para "Which move should"
	line "I teach?"
	done

GoldenrodCityMoveTutorHmTooBadText:
	text "Hm, too bad. I'll"
	line "have to get some"
	cont "cash from home…"
	done

GoldenrodCityMoveTutorIfYouUnderstandYouveMadeItText:
	text "If you understand"
	line "what's so amazing"

	para "about this move,"
	line "you've made it as"
	cont "a trainer."
	done

GoldenrodCityMoveTutorFarewellKidText:
	text "Wahahah!"
	line "Farewell, kid!"
	done

GoldenrodCityMoveTutorBButText:
	text "B-but…"
	done

GoldenrodCityMoveTutorYouDontHaveEnoughCoinsText:
	text "…You don't have"
	line "enough coins here…"
	done

UnknownText_0x1991cf:
	text_start
	done

GoldenrodCityTownSignChallengeHall:
	farsjump TcgTownSignChallengeHall

GoldenrodCityTownSignLightningClub:
	farsjump TcgTownSignLightningClub

GoldenrodCity_MapEvents:
	db 0, 0 ; filler

	db 19 ; warp events
	warp_event 24,  7, GOLDENROD_GYM, 1
	warp_event 29, 29, GOLDENROD_BIKE_SHOP, 1
	warp_event 31, 21, GOLDENROD_HAPPINESS_RATER, 1
	warp_event  5, 25, BILLS_FAMILYS_HOUSE, 1
	warp_event  9, 13, GOLDENROD_MAGNET_TRAIN_STATION, 2
	warp_event 29,  5, GOLDENROD_FLOWER_SHOP, 1
	warp_event 33,  9, GOLDENROD_PP_SPEECH_HOUSE, 1
	warp_event 15,  7, GOLDENROD_NAME_RATER, 1
	warp_event 24, 27, GOLDENROD_DEPT_STORE_1F, 1
	warp_event 14, 21, GOLDENROD_GAME_CORNER, 1
	warp_event  5, 15, RADIO_TOWER_1F, 1
	warp_event 19,  1, ROUTE_35_GOLDENROD_GATE, 3
	warp_event  9,  5, GOLDENROD_UNDERGROUND_SWITCH_ROOM_ENTRANCES, 8
	warp_event  9, 29, GOLDENROD_UNDERGROUND_SWITCH_ROOM_ENTRANCES, 5
	warp_event 15, 27, GOLDENROD_POKECENTER_1F, 1
	warp_event  8, 21, SHUCKS, 1
	warp_event 25, 27, GOLDENROD_DEPT_STORE_1F, 2
	warp_event 25, 15, TCG_CHALLENGE_HALL, 1
	warp_event 29, 15, TCG_LIGHTNING_CLUB_ENTRANCE, 1

	db 0 ; coord events

	db 21 ; bg events
	bg_event 10, 14, BGEVENT_READ, GoldenrodCityStationSign
	bg_event  4, 17, BGEVENT_READ, GoldenrodCityRadioTowerSign
	bg_event 26, 27, BGEVENT_READ, GoldenrodDeptStoreSign
	bg_event 26,  9, BGEVENT_READ, GoldenrodGymSign
	bg_event 22, 18, BGEVENT_READ, GoldenrodCitySign
	bg_event 28, 30, BGEVENT_READ, GoldenrodCityBikeShopSign
	bg_event 12, 22, BGEVENT_READ, GoldenrodCityGameCornerSign
	bg_event  6, 22, BGEVENT_READ, GoldenrodCityShucksSign
	bg_event  8, 21, BGEVENT_UP, GoldenrodCityShucksDoor
	bg_event 10, 21, BGEVENT_UP, GoldenrodCityShucksSign
	bg_event 12,  7, BGEVENT_READ, GoldenrodCityNameRaterSign
	bg_event  8,  6, BGEVENT_READ, GoldenrodCityUndergroundSignNorth
	bg_event  8, 30, BGEVENT_READ, GoldenrodCityUndergroundSignSouth
	bg_event 16, 27, BGEVENT_UP, GoldenrodCityPokecenterSign
	bg_event 30,  6, BGEVENT_READ, GoldenrodCityFlowerShopSign
	bg_event  7, 22, BGEVENT_READ, GoldenrodCityShucksTrashCan
	bg_event 11, 31, BGEVENT_READ, GoldenrodCityFriendBallTrashCan
	bg_event  6,  6, BGEVENT_READ, GoldenrodCityHyperPotionTrashCan
	bg_event 36, 26, BGEVENT_READ, GoldenrodCityFudgeTrashCan
	bg_event 26, 15, BGEVENT_READ, GoldenrodCityTownSignChallengeHall
	bg_event 30, 15, BGEVENT_READ, GoldenrodCityTownSignLightningClub

	db 16 ; object events
	object_event  8, 17, SPRITE_POKEFAN_M, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GoldenrodCityPokefanMScript, EVENT_GOLDENROD_CITY_CIVILIANS
	object_event 10, 20, SPRITE_SHUCKLE_SIGN, SPRITEMOVEDATA_STILL_BG_ALIGNED, 0, 0, -1, -1, PAL_NPC_ROCK, OBJECTTYPE_SCRIPT, 0, GoldenrodCityShucksSign, -1
	object_event 14, 16, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, GoldenrodCityCooltrainerF1Script, EVENT_GOLDENROD_CITY_CIVILIANS
	object_event 20, 26, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_WANDER, 1, 2, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GoldenrodCityCooltrainerF2Script, EVENT_GOLDENROD_CITY_CIVILIANS
	object_event 19, 17, SPRITE_YOUNGSTER, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, GoldenrodCityYoungster2Script, EVENT_GOLDENROD_CITY_CIVILIANS
	object_event 17, 10, SPRITE_LASS, SPRITEMOVEDATA_WALK_LEFT_RIGHT, 2, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, GoldenrodCityLassScript, EVENT_GOLDENROD_CITY_CIVILIANS
	object_event 11, 27, SPRITE_GRAMPS, SPRITEMOVEDATA_WALK_LEFT_RIGHT, 1, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GoldenrodCityGrampsScript, EVENT_GOLDENROD_CITY_CIVILIANS
	object_event  4, 16, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GoldenrodCityRocketScoutScript, EVENT_GOLDENROD_CITY_ROCKET_SCOUT
	object_event 28, 20, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GoldenrodCityRocket1Script, EVENT_GOLDENROD_CITY_ROCKET_TAKEOVER
	object_event  8, 15, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GoldenrodCityRocket2Script, EVENT_GOLDENROD_CITY_ROCKET_TAKEOVER
	object_event 12, 23, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GoldenrodCityRocket3Script, EVENT_RADIO_TOWER_ROCKET_TAKEOVER
	object_event 29, 20, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GoldenrodCityRocket4Script, EVENT_RADIO_TOWER_ROCKET_TAKEOVER
	object_event 29,  7, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GoldenrodCityRocket5Script, EVENT_RADIO_TOWER_ROCKET_TAKEOVER
	object_event 31, 10, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GoldenrodCityRocket6Script, EVENT_RADIO_TOWER_ROCKET_TAKEOVER
	object_event 16, 22, SPRITE_POKEFAN_M, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, MoveTutorScript, EVENT_GOLDENROD_CITY_MOVE_TUTOR
	object_event 37, 26, SPRITE_MUNCHLAX, SPRITEMOVEDATA_ANIMATED_DOWN, 0, 0, -1, NITE, 0, OBJECTTYPE_SCRIPT, 0, GoldenrodCityMunchlax, EVENT_GOLDENROD_MUNCHLAX_HIDDEN
