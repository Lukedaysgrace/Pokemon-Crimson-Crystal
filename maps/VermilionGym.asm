	object_const_def ; object_event constants
	const VERMILIONGYM_SURGE
	const VERMILIONGYM_ENGINEER_GREGORY
	const VERMILIONGYM_ROCKER
	const VERMILIONGYM_ENGINEER_HORTON
	const VERMILIONGYM_GYM_GUY
	const VERMILIONGYM_ROCKER_RIFF

VERMILION_GYM_DOORS_X EQU 4
VERMILION_GYM_DOORS_Y EQU 4
VERMILION_GYM_LOCKS_CLOSED EQU 0
VERMILION_GYM_FIRST_LOCK_OPEN EQU 1
VERMILION_GYM_LOCKS_OPEN EQU 2

VermilionGym_MapScripts:
	db 0 ; scene scripts

	db 2 ; callbacks
	callback MAPCALLBACK_NEWMAP, .ResetSwitches
	callback MAPCALLBACK_TILES, .Doors

.ResetSwitches:
	checkflag ENGINE_THUNDERBADGE
	iftrue .Done
	readmem VermilionGymLockStateSave
	ifequal VERMILION_GYM_LOCKS_OPEN, .Done
	callasm VermilionGymSampleSwitches
.Done:
	return

.Doors:
	checkflag ENGINE_THUNDERBADGE
	iftrue .OpenDoors
	readmem VermilionGymLockStateSave
	ifequal VERMILION_GYM_LOCKS_OPEN, .OpenDoors
	readmem VermilionGymFirstSwitchSave
	iftrue .CloseDoors
	; A save from before the doors were installed may be on Surge's side.
	readmem wYCoord
	ifgreater VERMILION_GYM_DOORS_Y, .InitSwitches
	loadmem VermilionGymLockStateSave, VERMILION_GYM_LOCKS_OPEN
.OpenDoors:
	changeblock VERMILION_GYM_DOORS_X, VERMILION_GYM_DOORS_Y, VERMILION_GYM_OPEN_DOORS_BLOCK
	return
.InitSwitches:
	callasm VermilionGymSampleSwitches
.CloseDoors:
	; Refresh the saved screen as well, including saves made before the doors.
	changeblock VERMILION_GYM_DOORS_X, VERMILION_GYM_DOORS_Y, VERMILION_GYM_CLOSED_DOORS_BLOCK
	return

VermilionGymSurgeScript::
	faceplayer
	opentext
	checkflag ENGINE_THUNDERBADGE
	iftrue .FightDone
	writetext LtSurgeIntroText
	waitbutton
	closetext
	winlosstext LtSurgeWinLossText, 0
	loadtrainer LT_SURGE, LT_SURGE1
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_LTSURGE
	setevent EVENT_BEAT_ENGINEER_GREGORY
	setevent EVENT_BEAT_GUITARIST_VINCENT
	setevent EVENT_BEAT_ENGINEER_HORTON
	setevent EVENT_BEAT_GUITARIST_RIFF
	opentext
	writetext ReceivedThunderBadgeText
	playsound SFX_GET_BADGE
	waitsfx
	setflag ENGINE_THUNDERBADGE
	writetext LtSurgeThunderBadgeText
	waitbutton
	closetext
	checkevent EVENT_GOT_SS_TICKET_FROM_ELM
	iftrue .NoTicketCall
	specialphonecall SPECIALCALL_SSTICKET
.NoTicketCall:
	end

.FightDone:
	writetext LtSurgeFightDoneText
	waitbutton
	closetext
	end

TrainerEngineerGregory:
	trainer ENGINEER, ENGINEER_GREGORY, EVENT_BEAT_ENGINEER_GREGORY, EngineerGregorySeenText, EngineerGregoryBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext EngineerGregoryAfterBattleText
	waitbutton
	closetext
	end

TrainerGuitaristVincent:
	trainer GUITARIST, VINCENT, EVENT_BEAT_GUITARIST_VINCENT, GuitaristVincentSeenText, GuitaristVincentBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext GuitaristVincentAfterBattleText
	waitbutton
	closetext
	end

TrainerEngineerHorton:
	trainer ENGINEER, ENGINEER_HORTON, EVENT_BEAT_ENGINEER_HORTON, EngineerHortonSeenText, EngineerHortonBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext EngineerHortonAfterBattleText
	waitbutton
	closetext
	end

TrainerGuitaristRiff:
	trainer GUITARIST, GUITARIST_RIFF, EVENT_BEAT_GUITARIST_RIFF, GuitaristRiffSeenText, GuitaristRiffBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext GuitaristRiffAfterBattleText
	waitbutton
	closetext
	end

VermilionGymGuyScript:
	faceplayer
	opentext
	checkevent EVENT_BEAT_LTSURGE
	iftrue .VermilionGymGuyWinScript
	writetext VermilionGymGuyText
	waitbutton
	closetext
	end

.VermilionGymGuyWinScript:
	writetext VermilionGymGuyWinText
	waitbutton
	closetext
	end

VermilionGymTrashCan:
	checkflag ENGINE_THUNDERBADGE
	iftrue .Trash
	readmem VermilionGymLockStateSave
	ifequal VERMILION_GYM_LOCKS_OPEN, .Trash
	callasm VermilionGymCheckSwitch
	iftrue .FoundSwitch
	readmem VermilionGymLockStateSave
	ifequal VERMILION_GYM_FIRST_LOCK_OPEN, .Reset
.Trash:
	jumptext VermilionGymTrashCanText

.FoundSwitch:
	opentext
	playsound SFX_PUSH_BUTTON
	readmem VermilionGymLockStateSave
	ifequal VERMILION_GYM_FIRST_LOCK_OPEN, .SecondSwitch
	loadmem VermilionGymLockStateSave, VERMILION_GYM_FIRST_LOCK_OPEN
	writetext VermilionGymFirstSwitchText
	waitbutton
	closetext
	end

.SecondSwitch:
	loadmem VermilionGymLockStateSave, VERMILION_GYM_LOCKS_OPEN
	writetext VermilionGymSecondSwitchText
	waitbutton
	playsound SFX_ENTER_DOOR
	changeblock VERMILION_GYM_DOORS_X, VERMILION_GYM_DOORS_Y, VERMILION_GYM_OPEN_DOORS_BLOCK
	reloadmappart
	closetext
	end

.Reset:
	callasm VermilionGymSampleSwitches
	opentext
	playsound SFX_WRONG
	writetext VermilionGymResetSwitchesText
	waitbutton
	closetext
	end

VermilionGymSampleSwitches:
	ld a, 15
	call RandomRange
	inc a
	ld [VermilionGymFirstSwitchSave], a
	dec a
	add a
	add a
	ld c, a
	call Random
	and %11
	add c
	ld c, a
	ld b, 0
	ld hl, .AdjacentCans
	add hl, bc
	ld a, [hl]
	ld [VermilionGymSecondSwitchSave], a
	xor a ; VERMILION_GYM_LOCKS_CLOSED
	ld [VermilionGymLockStateSave], a
	ret

.AdjacentCans:
	; Can IDs are numbered 1–15, left to right across each of the three rows.
	db  2,  2,  6,  6 ;  1
	db  1,  3,  7,  7 ;  2
	db  2,  4,  8,  8 ;  3
	db  3,  5,  9,  9 ;  4
	db  4,  4, 10, 10 ;  5
	db  7,  7,  1, 11 ;  6
	db  6,  8,  2, 12 ;  7
	db  7,  9,  3, 13 ;  8
	db  8, 10,  4, 14 ;  9
	db  9,  9,  5, 15 ; 10
	db 12, 12,  6,  6 ; 11
	db 11, 13,  7,  7 ; 12
	db 12, 14,  8,  8 ; 13
	db 13, 15,  9,  9 ; 14
	db 14, 14, 10, 10 ; 15

VermilionGymCheckSwitch:
	call GetFacingTileCoord
	; The first can is at (1, 7), with a 4-tile border in engine coordinates.
	ld a, e
	sub 7 + 4
	srl a
	ld b, a
	add a
	add a
	add b
	ld b, a
	ld a, d
	sub 1 + 4
	srl a
	add b
	inc a
	ld b, a

	ld hl, VermilionGymFirstSwitchSave
	ld a, [VermilionGymLockStateSave]
	cp VERMILION_GYM_FIRST_LOCK_OPEN
	jr z, .CheckSecond
	ld a, [hli]
	cp b
	jr z, .Found
	ld a, [hl]
	cp b
	jr nz, .Miss
	; If the other switch was found first, the original one is now second.
	dec hl
	ld a, [hl]
	ld [VermilionGymSecondSwitchSave], a
	jr .Found

.CheckSecond:
	inc hl ; VermilionGymSecondSwitchSave
	ld a, [hl]
	cp b
	jr nz, .Miss
.Found:
	ld a, TRUE
	ld [wScriptVar], a
	ret
.Miss:
	xor a
	ld [wScriptVar], a
	ret

VermilionGymStatue:
	checkflag ENGINE_THUNDERBADGE
	iftrue .Beaten
	jumpstd gymstatue1
.Beaten:
	gettrainername STRING_BUFFER_4, LT_SURGE, LT_SURGE1
	jumpstd gymstatue2

LtSurgeIntroText:
	text "SURGE: Hey, you"
	line "little tyke!"

	para "I have to hand it"
	line "to you. It may not"

	para "be very smart to"
	line "challenge me, but"
	cont "it takes guts!"

	para "When it comes to"
	line "electric #MON,"
	cont "I'm number one!"

	para "I've never lost on"
	line "the battlefield."

	para "I'll zap you just"
	line "like I did my"
	cont "enemies in war!"
	done

LtSurgeWinLossText:
	text "SURGE: Arrrgh!"
	line "You are strong!"

	para "OK, kid. You get"
	line "THUNDERBADGE!"
	done

ReceivedThunderBadgeText:
	text "<PLAYER> received"
	line "THUNDERBADGE."
	done

LtSurgeThunderBadgeText:
	text "SURGE: Consider it"
	line "proof that you"
	cont "defeated me."

	para "You wear it"
	line "proudly, hear?"
	done

LtSurgeFightDoneText:
	text "SURGE: Hey, kid!"
	line "Still slugging and"
	cont "chugging away?"

	para "My #MON and I"
	line "are still at it!"
	done

EngineerGregorySeenText:
	text "I wired the GYM's"
	line "power supply."

	para "Let's see what"
	line "you can handle!"
	done

EngineerGregoryBeatenText:
	text "There goes the"
	line "breaker!"
	done

EngineerGregoryAfterBattleText:
	text "GOLEM helps lay"
	line "the heavy cables."

	para "MAGNEZONE keeps"
	line "a steady current."
	done

GuitaristVincentSeenText:
	text "LT.SURGE recog-"
	line "nized my potential"

	para "with electric"
	line "#MON."

	para "Think you can beat"
	line "me?"
	done

GuitaristVincentBeatenText:
	text "Ooh, how shocking!"
	done

GuitaristVincentAfterBattleText:
	text "I know how to work"
	line "an amp, but those"

	para "locks always give"
	line "me trouble."
	done

EngineerHortonSeenText:
	text "I test the GYM's"
	line "sensors."

	para "Let's see how fast"
	line "you can react!"
	done

EngineerHortonBeatenText:
	text "That went off"
	line "the scale!"
	done

EngineerHortonAfterBattleText:
	text "LANTURN lights up"
	line "the crawl spaces."

	para "I can check the"
	line "wiring down there."
	done

GuitaristRiffSeenText:
	text "My amp's plugged"
	line "in and ready!"

	para "Let's make some"
	line "noise!"
	done

GuitaristRiffBeatenText:
	text "Hey! Who pulled"
	line "the plug?"
	done

GuitaristRiffAfterBattleText:
	text "AMPHAROS sings"
	line "over my amp."

	para "I let it do the"
	line "encores."
	done

VermilionGymGuyText:
	text "Yo! CHAMP in"
	line "making!"

	para "LT.SURGE hid two"
	line "switches in the"
	cont "trash cans."

	para "Once you find one,"
	line "check the cans"
	cont "right beside it."

	para "A wrong can resets"
	line "both locks!"
	done

VermilionGymGuyWinText:
	text "Whew! That was an"
	line "electrifying bout!"

	para "It sure made me"
	line "nervous."
	done

VermilionGymTrashCanText:
	text "Nope! Nothing here"
	line "but trash."
	done

VermilionGymFirstSwitchText:
	text "There's a switch"
	line "under the trash!"

	para "The first lock"
	line "clicked open."
	done

VermilionGymSecondSwitchText:
	text "That's the second"
	line "switch!"

	para "Both doors slid"
	line "open!"
	done

VermilionGymResetSwitchesText:
	text "Just trash here."

	para "A buzzer went off!"
	line "Both locks reset."
	done

VermilionGym_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  4, 17, VERMILION_CITY, 7
	warp_event  5, 17, VERMILION_CITY, 7

	db 0 ; coord events

	db 17 ; bg events
	bg_event  1,  7, BGEVENT_READ, VermilionGymTrashCan
	bg_event  3,  7, BGEVENT_READ, VermilionGymTrashCan
	bg_event  5,  7, BGEVENT_READ, VermilionGymTrashCan
	bg_event  7,  7, BGEVENT_READ, VermilionGymTrashCan
	bg_event  9,  7, BGEVENT_READ, VermilionGymTrashCan
	bg_event  1,  9, BGEVENT_READ, VermilionGymTrashCan
	bg_event  3,  9, BGEVENT_READ, VermilionGymTrashCan
	bg_event  5,  9, BGEVENT_READ, VermilionGymTrashCan
	bg_event  7,  9, BGEVENT_READ, VermilionGymTrashCan
	bg_event  9,  9, BGEVENT_READ, VermilionGymTrashCan
	bg_event  1, 11, BGEVENT_READ, VermilionGymTrashCan
	bg_event  3, 11, BGEVENT_READ, VermilionGymTrashCan
	bg_event  5, 11, BGEVENT_READ, VermilionGymTrashCan
	bg_event  7, 11, BGEVENT_READ, VermilionGymTrashCan
	bg_event  9, 11, BGEVENT_READ, VermilionGymTrashCan
	bg_event  3, 15, BGEVENT_READ, VermilionGymStatue
	bg_event  6, 15, BGEVENT_READ, VermilionGymStatue

	db 6 ; object events
	object_event  5,  2, SPRITE_SURGE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, VermilionGymSurgeScript, -1
	object_event  8,  8, SPRITE_ENGINEER, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_TRAINER, 4, TrainerEngineerGregory, -1
	object_event  4,  7, SPRITE_ROCKER, SPRITEMOVEDATA_STANDING_DOWN, 3, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 3, TrainerGuitaristVincent, -1
	object_event  0, 10, SPRITE_ENGINEER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 4, TrainerEngineerHorton, -1
	object_event  7, 15, SPRITE_GYM_GUY, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 1, VermilionGymGuyScript, -1
	object_event  8, 13, SPRITE_ROCKER, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 3, TrainerGuitaristRiff, -1
