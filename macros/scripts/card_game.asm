; Scripts of the card clubs' people. The specials are in engine/tcg/specials.asm, and
; what is called by callasm in engine/tcg/progress.asm: bank 3 has no room for more
; specials.

checkcardevent: MACRO
	setval \1 ; CARD_EVENT_*
	callasm CheckCardEvent
ENDM

setcardevent: MACRO
	setval \1
	callasm SetCardEvent
ENDM

readcardcounter: MACRO
	setval \1 ; CARD_COUNTER_*
	callasm ReadCardCounter
ENDM

addcardcounter: MACRO
	setval \1
	callasm AddCardCounter
ENDM

card_trade: MACRO
; Somebody who wants one card for another, once.
; \1: name, for \1AskText (which ends in a question), \1NoText, \1NoneText (the player
;     has none), \1InDeckText (only in a deck), \1YesText, \1TradedText and \1AfterText
; \2, \3: the card given and the one received, TCG_CARD_*
; \4: CARD_EVENT_*
	faceplayer
	opentext
	checkcardevent \4
	iftrue .done\@
	writetext \1AskText
	yesorno
	iffalse .no\@
	setval \2
	callasm CheckCardToTrade
	ifequal CARD_TO_TRADE_NONE, .none\@
	ifequal CARD_TO_TRADE_IN_DECK, .in_deck\@
	writetext \1YesText
	buttonsound
	setval \2
	callasm TakeCard
	setcardevent \4
	writetext \1TradedText
	buttonsound
	setval \3
	special ReceiveCard
.done\@
	writetext \1AfterText
	waitbutton
	closetext
	end

.no\@
	writetext \1NoText
	waitbutton
	closetext
	end

.none\@
	writetext \1NoneText
	waitbutton
	closetext
	end

.in_deck\@
	writetext \1InDeckText
	waitbutton
	closetext
	end
ENDM

card_duelist: MACRO
; \1: name, for \1AskText (which ends in a question), \1NoText, \1YesText, \1WonText,
;     \1AfterText (after the packs), \1LostText and \1AgainText (instead of Ask, once
;     they have been beaten)
; \2: deck, a TCG_*_DECK
	faceplayer
	opentext
	setval \2
	special CheckCardWin
	iffalse .first\@
	writetext \1AgainText
	sjump .asked\@
.first\@
	writetext \1AskText
.asked\@
	yesorno
	iffalse .no\@
	special CheckCardDeck
	ifnotequal CARD_DECK_OK, .no_deck\@
	writetext \1YesText
	waitbutton
	setval \2
	special CardDuel
	iffalse .lost\@
	writetext \1WonText
	buttonsound
	setval \2
	special CardBoosters
	writetext \1AfterText
	waitbutton
	closetext
	end

.no\@
	writetext \1NoText
	waitbutton
	closetext
	end

.lost\@
	writetext \1LostText
	waitbutton
	closetext
	end

.no_deck\@
	farsjump CardClubNoDeckScript
ENDM

card_club_master: MACRO
; the same, for a Club Master who first wants the members beaten, and gives a medal
; \3, \4, \5: the members' decks
; Also needs \1LockedText and \1MedalText.
	faceplayer
	opentext
	setval \2
	special CheckCardWin
	iftrue .again\@
	setval \3
	special CheckCardWin
	iffalse .locked\@
	setval \4
	special CheckCardWin
	iffalse .locked\@
	setval \5
	special CheckCardWin
	iffalse .locked\@
	writetext \1AskText
	yesorno
	iffalse .no\@
	special CheckCardDeck
	ifnotequal CARD_DECK_OK, .no_deck\@
	writetext \1YesText
	waitbutton
	setval \2
	special CardDuel
	iffalse .lost\@
	writetext \1WonText
	buttonsound
	writetext \1MedalText
	playsound SFX_GET_BADGE
	waitsfx
	buttonsound
	sjump .packs\@

.locked\@
	writetext \1LockedText
	waitbutton
	closetext
	end

.again\@
	writetext \1AgainText
	yesorno
	iffalse .no\@
	special CheckCardDeck
	ifnotequal CARD_DECK_OK, .no_deck\@
	writetext \1YesText
	waitbutton
	setval \2
	special CardDuel
	iffalse .lost\@
	writetext \1WonText
	buttonsound
.packs\@
	setval \2
	special CardBoosters
	writetext \1AfterText
	waitbutton
	closetext
	end

.no\@
	writetext \1NoText
	waitbutton
	closetext
	end

.lost\@
	writetext \1LostText
	waitbutton
	closetext
	end

.no_deck\@
	farsjump CardClubNoDeckScript
ENDM

card_club_visitor: MACRO
; the callback of an entrance: show Ronald, Imakuni? or neither of them. They are hidden
; by EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1 and _2.
	setevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	setevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	callasm PickClubVisitor
	ifequal CLUB_VISITOR_RONALD, .ronald\@
	ifequal CLUB_VISITOR_IMAKUNI, .imakuni\@
	return

.ronald\@
	clearevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	return

.imakuni\@
	clearevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	return
ENDM

card_deck_machine: MACRO
; an Auto Deck Machine that needs a medal
; \1: name, for \1Text (a question) and \1OffText; \2: the Master's deck
; \3: TCG_*_MACHINE
	opentext
	setval \2
	special CheckCardWin
	iffalse .off\@
	writetext \1Text
	yesorno
	iffalse .no\@
	setval \3
	special CardDeckMachine
.no\@
	closetext
	end

.off\@
	writetext \1OffText
	waitbutton
	closetext
	end
ENDM

card_duel_aaron: MACRO
; \1: TCG_*_DECK. For TcgAaronScript.
	writetext TcgAaronYesText
	waitbutton
	setval \1
	special CardDuel
	iffalse .Lost
	sjump .Won
ENDM

card_cup_round: MACRO
; A round of the Challenge Cup, for TcgHallClerk1Script. \1: the round, from 0
; \2: who is next (wStringBuffer3); \3: the player has won; \4: where to go if not
	setval \1
	callasm PickCupOpponent
	special LoadUsedSpritesGFX
	moveobject TCGCHALLENGEHALL_OPPONENT, 10, 7
	appear TCGCHALLENGEHALL_OPPONENT
	applymovement TCGCHALLENGEHALL_OPPONENT, .OpponentArrives
	opentext
	scall TcgHallPrepare
	setval \1
	callasm ShowCupOpponentName
	writetext \2
	waitbutton
	setval \1
	callasm SetCupDeck
	special CardDuel
	iffalse \4
	writetext \3
	waitbutton
	closetext
	applymovement TCGCHALLENGEHALL_OPPONENT, .OpponentLeaves
	disappear TCGCHALLENGEHALL_OPPONENT
ENDM

card_dome_enter: MACRO
; A Grand Master comes to the table. They stand too far up to be on the screen, and
; what is not on the screen can't walk, so start them at the gate.
	disappear \1
	moveobject \1, 8, 3
	appear \1
	applymovement \1, .Enter
ENDM
