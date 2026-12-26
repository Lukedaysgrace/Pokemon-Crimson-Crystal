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
	text "This desk is just"
	line "for show. Please"
	cont "sign up on the"
	cont "left!"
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
	text "The next CHALLENGE"
	line "CUP isn't open yet."

	para "Come back with"
	line "more MEDALS!"
	done

TcgHallGuideOverText:
	text "Everyone's still"
	line "talking about your"
	cont "last Cup!"

	para "The next one is on"
	line "its way."
	done

TcgHallGuideActiveText:
	text "The CHALLENGE CUP"
	line "is on!"

	para "Win 3 duels in a"
	line "row for a card"
	cont "that's in no"
	cont "booster pack!"
	done


TcgHallHostScript:
	jumptextfaceplayer TcgHallHostText

TcgHallHostText:
	text "Quiet, please!"
	line "Somebody's about to"
	cont "lose."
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
	callasm ReceiveCupPrize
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
	text "But you need a"
	line "deck of 60 cards!"
	done

TcgHallClosedText:
	text "There's no"
	line "CHALLENGE CUP"
	cont "right now."

	para "Win more MEDALS,"
	line "and we'll save you"
	cont "a seat!"
	done

TcgHallCup1Text:
	text "Welcome to the"
	line "first CHALLENGE"
	cont "CUP!"

	para "The prize is a"
	line "<Lv>60 MEWTWO!"
	done

TcgHallCup2Text:
	text "Welcome to the"
	line "second CHALLENGE"
	cont "CUP!"

	para "The prize is a <Lv>8"
	line "MEW!"
	done

TcgHallCupText:
	text "Welcome to the"
	line "CHALLENGE CUP!"

	para "The prize is a"
	line "secret. A good"
	cont "one!"
	done

TcgHallInviteText:
	text "It's 3 opponents,"
	line "one duel each."
	cont "Lose once, and"
	cont "you're out."

	para "Will you enter?"
	done

TcgHallNoText:
	text "We'll keep your"
	line "seat warm!"
	done

TcgHallYesText:
	text "Wonderful! Right"
	line "this way!"
	done

TcgHallIntroText:
	text "Ladies and"
	line "gentlemen! Today's"
	cont "challenger is"
	cont "<PLAYER>!"
	done

TcgHallDeckText:
	text "Are your decks"
	line "ready?"

	para "Change your deck?"
	done


TcgHallRound1Text:
	text "First up is"
	line "@"
	text_ram wStringBuffer3
	text "!"

	para "Let the duel"
	line "begin!"
	done

TcgHallRound2Text:
	text "Next up is"
	line "@"
	text_ram wStringBuffer3
	text "!"

	para "Let the duel"
	line "begin!"
	done

TcgHallRound3Text:
	text "And in the final…"
	line "@"
	text_ram wStringBuffer3
	text "!"

	para "Let the duel"
	line "begin!"
	done

TcgHallWon1Text:
	text "One down! <PLAYER>"
	line "stays in!"
	done

TcgHallWon2Text:
	text "Two down! Just one"
	line "more for the Cup!"
	done

TcgHallWon3Text:
	text "That's three!"
	line "Unbelievable!"
	done

TcgHallWinnerText:
	text "The CHALLENGE CUP"
	line "goes to <PLAYER>!"
	done

TcgHallPrizeText:
	text "And here is your"
	line "prize!"
	done

TcgHallCongratulationsText:
	text "Come back and"
	line "defend your title!"
	done

TcgHallLostText:
	text "And <PLAYER> is"
	line "out! What a shame."

	para "You can enter"
	line "again right away!"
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
