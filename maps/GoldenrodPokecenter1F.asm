GOLDENRODPOKECENTER1F_FEEBAS_PRICE EQU 2000
GOLDENRODPOKECENTER1F_FEEBAS_LEVEL EQU 10

	object_const_def ; object_event constants
	const GOLDENRODPOKECENTER1F_NURSE
	const GOLDENRODPOKECENTER1F_BILL
	const GOLDENRODPOKECENTER1F_GAMEBOY_KID
	const GOLDENRODPOKECENTER1F_LASS
	const GOLDENRODPOKECENTER1F_POKEFAN_F
	const GOLDENRODPOKECENTER1F_FEEBAS_SALESMAN

GoldenrodPokecenter1F_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

GoldenrodPokecenter1FNurseScript:
	jumpstd pokecenternurse

GoldenrodPokecenter1FChanseyScript:
	jumpstd pokecenterchansey

GoldenrodPokecenter1FRelayTerminal:
	opentext
	writetext .UseRelayText
	yesorno
	iffalse .close
	closetext
	playsound SFX_BOOT_PC
	callasm ExpRelayBootScreen
	opentext
	callasm ExpRelayCore
.close
	closetext
	end

.UseRelayText:
	text "Use the STAT"
	line "RELAY?"
	done

GoldenrodPokecenter1FOfficeVisitor:
	jumptextfaceplayer GoldenrodPokecenter1FOfficeVisitorText

GoldenrodPokecenter1FRockerScript:
	end

GoldenrodPokecenter1FWaitingTrainer:
	jumptextfaceplayer GoldenrodPokecenter1FWaitingTrainerText

GoldenrodPokecenter1FRelayAttendant:
	jumptextfaceplayer GoldenrodPokecenter1FRelayAttendantText

GoldenrodPokecenter1FRelayVisitor:
	jumptextfaceplayer GoldenrodPokecenter1FRelayVisitorText

GoldenrodPokecenter1F_GSBallSceneLeft:
	; Unlock immediately after the battle, before the Dragon's Den ceremony.
	checkevent EVENT_BEAT_CLAIR
	iffalse .cancel
	checkevent EVENT_GOT_GS_BALL_FROM_POKECOM_CENTER
	iftrue .cancel
	playsound SFX_EXIT_BUILDING
	moveobject GOLDENRODPOKECENTER1F_BILL, 0, 14
	disappear GOLDENRODPOKECENTER1F_BILL
	appear GOLDENRODPOKECENTER1F_BILL
	playmusic MUSIC_SHOW_ME_AROUND
	applymovement GOLDENRODPOKECENTER1F_BILL, GoldenrodPokeCenter1FBillApproachPlayerAtLeftDoorwayTileMovement
	turnobject PLAYER, UP
	opentext
	writetext GoldenrodPokeCenter1FBillPleaseAcceptGSBallText
	waitbutton
	verbosegiveitem GS_BALL
	iffalse .leave
	setevent EVENT_GOT_GS_BALL_FROM_POKECOM_CENTER
	setevent EVENT_CAN_GIVE_GS_BALL_TO_KURT
	writetext GoldenrodPokeCenter1FBillAfterGSBallText
	waitbutton
.leave
	closetext
	applymovement GOLDENRODPOKECENTER1F_BILL, GoldenrodPokeCenter1FBillWalkToStairsFromLeftDoorwayTileMovement
	special RestartMapMusic
	disappear GOLDENRODPOKECENTER1F_BILL
	playsound SFX_EXIT_BUILDING
.cancel
	end

GoldenrodPokecenter1F_GSBallSceneRight:
	checkevent EVENT_BEAT_CLAIR
	iffalse .cancel
	checkevent EVENT_GOT_GS_BALL_FROM_POKECOM_CENTER
	iftrue .cancel
	playsound SFX_EXIT_BUILDING
	moveobject GOLDENRODPOKECENTER1F_BILL, 0, 14
	disappear GOLDENRODPOKECENTER1F_BILL
	appear GOLDENRODPOKECENTER1F_BILL
	playmusic MUSIC_SHOW_ME_AROUND
	applymovement GOLDENRODPOKECENTER1F_BILL, GoldenrodPokeCenter1FBillApproachPlayerAtRightDoorwayTileMovement
	turnobject PLAYER, UP
	opentext
	writetext GoldenrodPokeCenter1FBillPleaseAcceptGSBallText
	waitbutton
	verbosegiveitem GS_BALL
	iffalse .leave
	setevent EVENT_GOT_GS_BALL_FROM_POKECOM_CENTER
	setevent EVENT_CAN_GIVE_GS_BALL_TO_KURT
	writetext GoldenrodPokeCenter1FBillAfterGSBallText
	waitbutton
.leave
	closetext
	applymovement GOLDENRODPOKECENTER1F_BILL, GoldenrodPokeCenter1FBillWalkToStairsFromRightDoorwayTileMovement
	special RestartMapMusic
	disappear GOLDENRODPOKECENTER1F_BILL
	playsound SFX_EXIT_BUILDING
.cancel
	end

GoldenrodPokecenter1FGameboyKidScript:
	jumptextfaceplayer GoldenrodPokecenter1FGameboyKidText

GoldenrodPokecenter1FLassScript:
	jumptextfaceplayer GoldenrodPokecenter1FLassText

GoldenrodPokecenter1FPokefanF:
	faceplayer
	opentext
	writetext GoldenrodPokecenter1FPokefanFDoYouHaveEonMailText
	waitbutton
	writetext GoldenrodPokecenter1FAskGiveAwayAnEonMailText
	yesorno
	iffalse .NoEonMail
	takeitem EON_MAIL
	iffalse .NoEonMail
	writetext GoldenrodPokecenter1FPlayerGaveAwayTheEonMailText
	waitbutton
	writetext GoldenrodPokecenter1FPokefanFThisIsForYouText
	waitbutton
	verbosegiveitem REVIVE
	iffalse .NoRoom
	writetext GoldenrodPokecenter1FPokefanFDaughterWillBeDelightedText
	waitbutton
	closetext
	end

.NoEonMail:
	writetext GoldenrodPokecenter1FPokefanFTooBadText
	waitbutton
	closetext
	end

.NoRoom:
	giveitem EON_MAIL
	writetext GoldenrodPokecenter1FPokefanFAnotherTimeThenText
	waitbutton
	closetext
	end

GoldenrodPokecenter1FFeebasSalesmanScript:
	faceplayer
	opentext
	writetext GoldenrodPokecenter1FFeebasSalesmanOfferText
	yesorno
	iffalse .Refused
	checkmoney YOUR_MONEY, GOLDENRODPOKECENTER1F_FEEBAS_PRICE
	ifequal HAVE_LESS, .NotEnoughMoney
	; don't take the money if the FEEBAS has nowhere to go
	readvar VAR_PARTYCOUNT
	ifless PARTY_LENGTH, .HaveRoom
	readvar VAR_BOXSPACE
	ifequal 0, .NoRoom
.HaveRoom:
	writetext GoldenrodPokecenter1FFeebasSalesmanSoldText
	buttonsound
	takemoney YOUR_MONEY, GOLDENRODPOKECENTER1F_FEEBAS_PRICE
	playsound SFX_TRANSACTION
	waitsfx
; same presentation as verbosegiveitem: the "received" line, then the
; item jingle, then the nickname prompt that givepoke raises
	writetext GoldenrodPokecenter1FFeebasSalesmanReceivedFeebasText
	playsound SFX_ITEM
	waitsfx
	waitbutton
	givepoke FEEBAS, GOLDENRODPOKECENTER1F_FEEBAS_LEVEL
	writetext GoldenrodPokecenter1FFeebasSalesmanSuckerText
	waitbutton
	closetext
; From (9, 9), take the left route to the door at (7, 15)
; if the player is standing directly below him.
	readvar VAR_YCOORD
	ifequal 10, .LeaveLeftFirst
	applymovement GOLDENRODPOKECENTER1F_FEEBAS_SALESMAN, GoldenrodPokecenter1FFeebasSalesmanLeavesDownFirstMovement
	sjump .LeaveDone

.LeaveLeftFirst:
	applymovement GOLDENRODPOKECENTER1F_FEEBAS_SALESMAN, GoldenrodPokecenter1FFeebasSalesmanLeavesLeftFirstMovement

.LeaveDone:
	playsound SFX_EXIT_BUILDING
	disappear GOLDENRODPOKECENTER1F_FEEBAS_SALESMAN
	setevent EVENT_GOLDENROD_POKECENTER_FEEBAS_SALESMAN_LEFT
	waitsfx
	end

.Refused:
	writetext GoldenrodPokecenter1FFeebasSalesmanRefusedText
	waitbutton
	closetext
	end

.NoRoom:
	writetext GoldenrodPokecenter1FFeebasSalesmanNoRoomText
	waitbutton
	closetext
	end

.NotEnoughMoney:
	writetext GoldenrodPokecenter1FFeebasSalesmanNoMoneyText
	waitbutton
	closetext
	end

GoldenrodPokecenter1FFeebasSalesmanLeavesLeftFirstMovement:
	big_step LEFT
	big_step LEFT
	big_step DOWN
	big_step DOWN
	big_step DOWN
	big_step DOWN
	big_step DOWN
	big_step DOWN
	step_end

GoldenrodPokecenter1FFeebasSalesmanLeavesDownFirstMovement:
	big_step DOWN
	big_step DOWN
	big_step DOWN
	big_step DOWN
	big_step DOWN
	big_step LEFT
	big_step LEFT
	big_step DOWN
	step_end

GoldenrodPokeCenter1FBillApproachPlayerAtLeftDoorwayTileMovement:
	step UP
	step RIGHT
	step RIGHT
	step RIGHT
	step RIGHT
	step RIGHT
	step RIGHT
	turn_head DOWN
	step_end

GoldenrodPokeCenter1FBillWalkToStairsFromLeftDoorwayTileMovement:
	step LEFT
	step LEFT
	step LEFT
	step LEFT
	step LEFT
	step LEFT
	step DOWN
	step_end

GoldenrodPokeCenter1FBillApproachPlayerAtRightDoorwayTileMovement:
	step UP
	step RIGHT
	step RIGHT
	step RIGHT
	step RIGHT
	step RIGHT
	step RIGHT
	step RIGHT
	turn_head DOWN
	step_end

GoldenrodPokeCenter1FBillWalkToStairsFromRightDoorwayTileMovement:
	step LEFT
	step LEFT
	step LEFT
	step LEFT
	step LEFT
	step LEFT
	step LEFT
	step DOWN
	step_end

GoldenrodPokecenter1FGameboyKidText:
	text "I like checking"
	line "my team's stats"
	cont "after a big match."

	para "My #MON got"
	line "stronger without"
	cont "gaining a level!"
	done

GoldenrodPokecenter1FOfficeVisitorText:
	text "I came to see the"
	line "new equipment."

	para "The researchers"
	line "work up the"
	cont "left-hand stairs."
	done

GoldenrodPokecenter1FWaitingTrainerText:
	text "My team is resting"
	line "after the GYM."

	para "We can do another"
	line "round once they've"
	cont "had time to heal."
	done

GoldenrodPokecenter1FRelayAttendantText:
	text "The STAT RELAY is"
	line "in the back."

	para "Pick the #MON"
	line "giving its Stat"
	cont "EXP, then pick the"
	cont "one receiving it."
	done

GoldenrodPokecenter1FRelayVisitorText:
	text "I caught a #MON"
	line "to fill a gap in"
	cont "my team."

	para "With the RELAY, my"
	line "new partner can"
	cont "catch up on some"
	cont "of that training."
	done

GoldenrodPokecenter1FLassText:
	text "A higher level"
	line "#MON doesn't"
	cont "always win."

	para "After all, it may"
	line "have a type dis-"
	cont "advantage."

	para "I don't think"
	line "there is a single"

	para "#MON that is"
	line "the toughest."
	done

GoldenrodPokeCenter1FBillPleaseAcceptGSBallText:
	text "I recently got my"
	line "hands on a very"
	cont "unusual # BALL"
	cont "from an old"
	cont "collection."

	para "I've never seen"
	line "anything quite"
	cont "like it. I can't"
	cont "even figure out"
	cont "how to open it!"

	para "I was hoping KURT"
	line "in AZALEA TOWN"
	cont "might know"
	cont "something about"
	cont "it. Would you mind"
	cont "taking it to him?"
	done

GoldenrodPokeCenter1FBillAfterGSBallText:
	text "I knew I could"
	line "count on you,"
	cont "<PLAYER>!"

	para "KURT is the"
	line "absolute authority"
	cont "on # BALLS."
	cont "Surely he'll be"
	cont "able to figure it"
	cont "out."

	para "I have to get back"
	line "to work. See you"
	cont "later!"
	done

GoldenrodPokecenter1FPokefanFDoYouHaveEonMailText:
	text "Oh my, your pack"
	line "looks so heavy!"

	para "Oh! Do you happen"
	line "to have something"
	cont "named EON MAIL?"

	para "My daughter is"
	line "after one."

	para "You can part with"
	line "one, can't you?"
	done

GoldenrodPokecenter1FAskGiveAwayAnEonMailText:
	text "Give away an EON"
	line "MAIL?"
	done

GoldenrodPokecenter1FPokefanFThisIsForYouText:
	text "Oh, that's great!"
	line "Thank you, honey!"

	para "Here, this is for"
	line "you in return!"
	done

GoldenrodPokecenter1FPokefanFDaughterWillBeDelightedText:
	text "My daughter will"
	line "be delighted!"
	done

GoldenrodPokecenter1FPokefanFTooBadText:
	text "Oh? You don't have"
	line "one? Too bad."
	done

GoldenrodPokecenter1FPokefanFAnotherTimeThenText:
	text "Oh… Well, another"
	line "time, then."
	done

GoldenrodPokecenter1FPlayerGaveAwayTheEonMailText:
	text "<PLAYER> gave away"
	line "the EON MAIL."
	done

GoldenrodPokecenter1FFeebasSalesmanOfferText:
	text "Well hello there!"

	para "How would you like"
	line "to purchase this"
	cont "swell FEEBAS for"
	cont "¥2000?"

	para "This is a once-in-"
	line "a-lifetime kind of"
	cont "deal!"

	para "What do you say?"
	done

GoldenrodPokecenter1FFeebasSalesmanRefusedText:
	text "……Fine."
	done

GoldenrodPokecenter1FFeebasSalesmanNoRoomText:
	text "Hey now! You've"
	line "got no room for"
	cont "another #MON."

	para "Make some space"
	line "and come back!"
	done

GoldenrodPokecenter1FFeebasSalesmanNoMoneyText:
	text "Hey now! You don't"
	line "even have ¥2000."

	para "Come back when"
	line "you're loaded."
	done

GoldenrodPokecenter1FFeebasSalesmanSoldText:
	text "Wonderful!"
	line "You won't regret"
	cont "this!"
	done

GoldenrodPokecenter1FFeebasSalesmanReceivedFeebasText:
	text "<PLAYER> received"
	line "FEEBAS!"
	done

GoldenrodPokecenter1FFeebasSalesmanSuckerText:
	text "Heheh… Sucker!"

	para "That thing's"
	line "worthless. I'm off"
	cont "to the SLOTS!"
	done

GoldenrodPokecenter1F_MapEvents:
	db 0, 0 ; filler

	db 4 ; warp events
	warp_event  6, 15, GOLDENROD_CITY, 15
	warp_event  7, 15, GOLDENROD_CITY, 15
	warp_event  0,  6, POKECOM_CENTER_ADMIN_OFFICE_MOBILE, 1
	warp_event  0, 15, POKECENTER_2F, 1

	db 2 ; coord events
	; Keep these inside the doorway so the exit warp cannot take priority.
	coord_event  6, 14, SCENE_DEFAULT, GoldenrodPokecenter1F_GSBallSceneLeft
	coord_event  7, 14, SCENE_DEFAULT, GoldenrodPokecenter1F_GSBallSceneRight

	db 1 ; bg events
	bg_event 21,  3, BGEVENT_UP, GoldenrodPokecenter1FRelayTerminal

	db 12 ; object events
	object_event  7,  7, SPRITE_NURSE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GoldenrodPokecenter1FNurseScript, -1
	; Bill waits off the bottom of the map until the GS Ball scene moves him in.
	object_event  0, 24, SPRITE_BILL, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, -1
	object_event 11, 12, SPRITE_GAMEBOY_KID, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, GoldenrodPokecenter1FGameboyKidScript, -1
	object_event  4, 11, SPRITE_LASS, SPRITEMOVEDATA_WALK_LEFT_RIGHT, 1, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GoldenrodPokecenter1FLassScript, -1
	object_event 28, 14, SPRITE_POKEFAN_F, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, GoldenrodPokecenter1FPokefanF, -1
	object_event  9,  9, SPRITE_FAT_GUY, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_PURPLE, OBJECTTYPE_SCRIPT, 0, GoldenrodPokecenter1FFeebasSalesmanScript, EVENT_GOLDENROD_POKECENTER_FEEBAS_SALESMAN_LEFT
	object_event  8,  7, SPRITE_NURSE_CHANSEY, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, GoldenrodPokecenter1FChanseyScript, -1
	object_event  1,  8, SPRITE_GRAMPS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, GoldenrodPokecenter1FOfficeVisitor, -1
	object_event 15,  8, SPRITE_ROCKER, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_PURPLE, OBJECTTYPE_SCRIPT, 0, GoldenrodPokecenter1FRockerScript, -1
	object_event 15, 13, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, GoldenrodPokecenter1FWaitingTrainer, -1
	object_event 22, 13, SPRITE_TEACHER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, GoldenrodPokecenter1FRelayAttendant, -1
	object_event 28, 12, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, GoldenrodPokecenter1FRelayVisitor, -1
