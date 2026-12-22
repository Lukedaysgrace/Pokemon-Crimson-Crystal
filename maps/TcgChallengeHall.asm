; The Challenge Hall: three duels in a row for a card that no booster pack has.

	object_const_def
	const TCGCHALLENGEHALL_CLERK1
	const TCGCHALLENGEHALL_CLERK2
	const TCGCHALLENGEHALL_GUIDE
	const TCGCHALLENGEHALL_HOST
	const TCGCHALLENGEHALL_OPPONENT
	assert TCGCHALLENGEHALL_OPPONENT == CUP_OPPONENT_OBJECT

TcgChallengeHall_MapScripts:
	db 0 ; scene scripts

	db 1 ; callbacks
	callback MAPCALLBACK_OBJECTS, .HideOpponent

.HideOpponent:
	setevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	return

TcgHallClerk2Script:
	jumptextfaceplayer TcgHallClerk2Text

TcgHallClerk2Text:
	text "We do not accept"
	line "entrants at this"
	cont "reception area."

	para "Please go to the"
	line "reception area to"
	cont "the left."
	done


TcgHallGuideScript:
	callasm CheckCardCup
	iftrue .Active
	readcardcounter CARD_COUNTER_CUPS
	iftrue .Over
	jumptextfaceplayer TcgHallGuidePreparingText
.Over:
	jumptextfaceplayer TcgHallGuideOverText
.Active:
	jumptextfaceplayer TcgHallGuideActiveText

TcgHallGuidePreparingText:
	text "The Challenge Cup"
	line "is held here, at"
	cont "the CHALLENGE"
	cont "HALL. We're still"
	cont "preparing for the"
	cont "next one. Please"
	cont "come back when you"
	cont "have more MEDALS."
	done

TcgHallGuideOverText:
	text "The last Challenge"
	line "Cup was a blast!"

	para "The prize was"
	line "really cool too!"

	para "Challenge Cups are"
	line "the best! I wonder"
	cont "when the next one"
	cont "will be?"
	done

TcgHallGuideActiveText:
	text "The Challenge Cup"
	line "is now underway! 3"
	cont "duels in a row for"
	cont "a card you won't"
	cont "find in any"
	cont "Booster Pack!"
	done


TcgHallHostScript:
	jumptextfaceplayer TcgHallHostText

TcgHallHostText:
	text "Things are always"
	line "heating up here at"
	cont "the Challenge Cup!"
	done


TcgHallClerk1Script:
	faceplayer
	opentext
	callasm CheckCardCup
	iftrue .Open
	writetext TcgHallClosedText
	waitbutton
	closetext
	end

.Open:
	readcardcounter CARD_COUNTER_CUPS
	ifequal 0, .Cup1
	ifequal 1, .Cup2
	writetext TcgHallCupText
	sjump .Invite
.Cup1:
	writetext TcgHallCup1Text
	sjump .Invite
.Cup2:
	writetext TcgHallCup2Text
.Invite:
	buttonsound
	writetext TcgHallInviteText
	yesorno
	iffalse .No
	special CheckCardDeck
	ifnotequal CARD_DECK_OK, .NoDeck
	writetext TcgHallYesText
	waitbutton
	closetext
	; to the table, past the clerk
	readvar VAR_XCOORD
	ifequal 5, .InFront
	applymovement PLAYER, .ToFront
.InFront:
	applymovement TCGCHALLENGEHALL_CLERK1, .ClerkAside
	applymovement PLAYER, .ToTable
	applymovement TCGCHALLENGEHALL_CLERK1, .ClerkBack
	opentext
	writetext TcgHallIntroText
	waitbutton
	closetext

	card_cup_round 0, TcgHallRound1Text, TcgHallWon1Text, .Lost
	card_cup_round 1, TcgHallRound2Text, TcgHallWon2Text, .Lost
	card_cup_round 2, TcgHallRound3Text, TcgHallWon3Text, .Lost

	opentext
	writetext TcgHallWinnerText
	playsound SFX_LEVEL_UP
	waitsfx
	buttonsound
	writetext TcgHallPrizeText
	buttonsound
	callasm GetCupPrize
	special ReceiveCard
	addcardcounter CARD_COUNTER_CUPS
	writetext TcgHallCongratulationsText
	waitbutton
	closetext
	sjump .Leave

.Lost:
	writetext TcgHallLostText
	waitbutton
	closetext
	applymovement TCGCHALLENGEHALL_OPPONENT, .OpponentLeaves
	disappear TCGCHALLENGEHALL_OPPONENT
.Leave:
	applymovement TCGCHALLENGEHALL_CLERK1, .ClerkAside
	applymovement PLAYER, .FromTable
	applymovement TCGCHALLENGEHALL_CLERK1, .ClerkBack
	end

.No:
	writetext TcgHallNoText
	waitbutton
	closetext
	end

.NoDeck:
	farsjump CardClubNoDeckScript

.OpponentArrives:
	step UP
	step UP
	step UP
	step LEFT
	step_end

.OpponentLeaves:
	step RIGHT
	step DOWN
	step DOWN
	step DOWN
	step_end

.ToFront: ; from (4, 9)
	step DOWN
	step RIGHT
	turn_head UP
	step_end

.ClerkAside:
	step LEFT
	turn_head RIGHT
	step_end

.ClerkBack:
	step RIGHT
	turn_head DOWN
	step_end

.ToTable: ; from (5, 10)
	step UP
	step UP
	step UP
	step UP
	step UP
	step UP
	step RIGHT
	step_end

.FromTable:
	step LEFT
	step DOWN
	step DOWN
	step DOWN
	step DOWN
	step DOWN
	step DOWN
	step_end

TcgHallPrepare:
; returns with a deck chosen
	writetext TcgHallDeckText
	yesorno
	iffalse .Ready
	setval TCG_MODE_DECKS
	special CardGameScreen
	sjump TcgHallPrepare
.Ready:
	special CheckCardDeck
	ifnotequal CARD_DECK_OK, .NoDeck
	end

.NoDeck:
	writetext TcgHallNoDeckText
	buttonsound
	sjump TcgHallPrepare

TcgHallNoDeckText:
	text "But you have not"
	line "chosen a deck of"
	cont "60 cards!"
	done

TcgHallClosedText:
	text "This is the"
	line "CHALLENGE HALL."

	para "There is no"
	line "Challenge Cup"
	cont "right now."

	para "Collect some more"
	line "MEDALS and visit"
	cont "us another time!"
	done

TcgHallCup1Text:
	text "The first"
	line "Challenge Cup is"
	cont "now underway!"

	para "Defeat 3 opponents"
	line "to win the"
	cont "wonderful prize of"
	cont "a Lv.60 Mewtwo!"
	done

TcgHallCup2Text:
	text "The second"
	line "Challenge Cup is"
	cont "now underway!"

	para "Defeat 3 opponents"
	line "to win the"
	cont "wonderful prize of"
	cont "a Lv.8 Mew!"
	done

TcgHallCupText:
	text "The Challenge Cup"
	line "is now underway!"

	para "Defeat 3 opponents"
	line "to win a fabulous"
	cont "prize!"
	done

TcgHallInviteText:
	text "Every opponent is"
	line "a 1-match duel! We"
	cont "are now accepting"
	cont "entrants here."

	para "Will you enter?"
	done

TcgHallNoText:
	text "Oh, that's too"
	line "bad. Please do"
	cont "visit us again."
	done

TcgHallYesText:
	text "Then please"
	line "proceed to the"
	cont "stage!"
	done

TcgHallIntroText:
	text "Well, things are"
	line "heating up here at"
	cont "the Challenge Cup!"

	para "<PLAYER> is the new"
	line "challenger!"
	done

TcgHallDeckText:
	text "Are your decks"
	line "ready?"

	para "Change your deck?"
	done


TcgHallRound1Text:
	text "The first opponent"
	line "is @"
	text_ram wStringBuffer3
	text "!"

	para "OK!! Let the duel"
	line "begin!"
	done

TcgHallRound2Text:
	text "Our new challenger"
	line "is @"
	text_ram wStringBuffer3
	text "!"

	para "Let the second"
	line "match begin!"
	done

TcgHallRound3Text:
	text "The last opponent"
	line "is @"
	text_ram wStringBuffer3
	text "!"

	para "Let the third, and"
	line "final, match"
	cont "begin!"
	done

TcgHallWon1Text:
	text "Congratulations!"
	line "The Winner is"
	cont "<PLAYER>! <PLAYER>"
	cont "has defeated 1"
	cont "opponent!!!"
	done

TcgHallWon2Text:
	text "Way to go,"
	line "<PLAYER>! That's 2"
	cont "wins!!! One more"
	cont "opponent to go"
	cont "before winning the"
	cont "Challenge Cup!"
	done

TcgHallWon3Text:
	text "Congratulations!"
	line "You've defeated 3"
	cont "opponents!"
	done

TcgHallWinnerText:
	text "The Winner of this"
	line "Challenge Cup is"
	cont "<PLAYER>!!!"
	done

TcgHallPrizeText:
	text "<PLAYER>, here is"
	line "your prize!"
	done

TcgHallCongratulationsText:
	text "Congratulations,"
	line "<PLAYER>!!!"
	done

TcgHallLostText:
	text "Too bad, <PLAYER>."
	line "Have a safe trip"
	cont "home!"

	para "You can enter"
	line "again any time."
	done


TcgChallengeHall_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  7, 15, TCG_CHALLENGE_HALL_TOWN, TCG_CHALLENGE_HALL_DOOR
	warp_event  8, 15, TCG_CHALLENGE_HALL_TOWN, TCG_CHALLENGE_HALL_DOOR

	db 0 ; coord events

	db 0 ; bg events

	db 5 ; object events
	object_event  5,  9, SPRITE_TEACHER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, TcgHallClerk1Script, -1
	object_event 10,  9, SPRITE_TEACHER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, TcgHallClerk2Script, -1
	object_event 12, 11, SPRITE_POKEFAN_M, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, TcgHallGuideScript, -1
	object_event  8,  2, SPRITE_TEACHER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, TcgHallHostScript, -1
	object_event 10,  7, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
