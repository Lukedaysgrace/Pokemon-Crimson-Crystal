; Who else may be in a club's entrance: Ronald, or Imakuni?. PickClubVisitor
; (engine/tcg/progress.asm) says who. Both leave after talking.

CardClubRonaldScript::
	faceplayer
	opentext
	playmusic MUSIC_RIVAL_ENCOUNTER
	checkcardevent CARD_EVENT_MET_RONALD
	iftrue .Met
	writetext RonaldFirstMeetingText
	waitbutton
	setcardevent CARD_EVENT_MET_RONALD
	sjump .Leave

.Met:
	setval TCG_IM_RONALD_DECK
	special CheckCardWin
	iftrue .Beaten1
	writetext RonaldDuel1AskText
	yesorno
	iffalse .No
	special CheckCardDeck
	ifnotequal CARD_DECK_OK, .NoDeck
	writetext RonaldYesText
	waitbutton
	setval TCG_IM_RONALD_DECK
	special CardDuel
	iffalse .Lost1
	writetext RonaldDuel1WonText
	buttonsound
	setval TCG_CARD_JIGGLYPUFF_LV12
	special ReceiveCard
	writetext RonaldDuel1AfterText
	waitbutton
	sjump .Leave

.Lost1:
	writetext RonaldDuel1LostText
	waitbutton
	sjump .Leave

.Beaten1:
	setval TCG_POWERFUL_RONALD_DECK
	special CheckCardWin
	iftrue .Beaten2
	writetext RonaldDuel2AskText
	yesorno
	iffalse .No
	special CheckCardDeck
	ifnotequal CARD_DECK_OK, .NoDeck
	writetext RonaldYesText
	waitbutton
	setval TCG_POWERFUL_RONALD_DECK
	special CardDuel
	iffalse .Lost2
	writetext RonaldDuel2WonText
	buttonsound
	setval TCG_CARD_SUPER_ENERGY_RETRIEVAL
	special ReceiveCard
	writetext RonaldDuel2AfterText
	waitbutton
	sjump .Leave

.Lost2:
	writetext RonaldDuel2LostText
	waitbutton
	sjump .Leave

.Beaten2:
	writetext RonaldAgainAskText
	yesorno
	iffalse .NotAgain
	special CheckCardDeck
	ifnotequal CARD_DECK_OK, .NoDeck
	writetext RonaldYesText
	waitbutton
	setval TCG_INVINCIBLE_RONALD_DECK
	special CardDuel
	iffalse .LostAgain
	writetext RonaldAgainWonText
	buttonsound
	setval TCG_INVINCIBLE_RONALD_DECK
	special CardBoosters
.NotAgain:
	writetext RonaldAgainAfterText
	waitbutton
	sjump .Leave

.LostAgain:
	writetext RonaldAgainLostText
	waitbutton
	sjump .Leave

.No:
	writetext RonaldNoText
	waitbutton
	closetext
	special RestartMapMusic
	end

.NoDeck:
	special RestartMapMusic
	special CheckCardDeck
	sjump CardClubNoDeckScript

.Leave:
	closetext
	special FadeOutPalettes
	disappear LAST_TALKED
	pause 10
	special FadeInPalettes
	special RestartMapMusic
	end

RonaldFirstMeetingText:
	text "RONALD: Hey, is"
	line "that a deck? YOU"
	cont "play?"

	para "I'm RONALD, and the"
	line "Legendary Cards"
	cont "are going to be"
	cont "mine!"

	para "8 MEDALS, then 4"
	line "GRAND MASTERS. I've"
	cont "got one MEDAL"
	cont "already!"

	para "<PLAYER>, huh? Try"
	line "to keep up!"
	done

RonaldDuel1AskText:
	text "RONALD: You've won"
	line "MEDALS? Cute. I"
	cont "won mine before"
	cont "lunch."

	para "4 Prizes. Beat me,"
	line "and you get a rare"
	cont "card."

	para "Duel me?"
	done

RonaldYesText:
	text "RONALD: Here we"
	line "go!"
	done

RonaldNoText:
	text "RONALD: Scared?"
	line "I'll wait. I"
	cont "brought a"
	cont "sandwich."
	done

RonaldDuel1WonText:
	text "RONALD: I was"
	line "still chewing!"

	para "Fine. A deal's a"
	line "deal."
	done

RonaldDuel1AfterText:
	text "RONALD: Next time,"
	line "I'm eating first!"
	done

RonaldDuel1LostText:
	text "RONALD: And I had"
	line "a sandwich in one"
	cont "hand!"

	para "Come back when"
	line "you're better."
	done

RonaldDuel2AskText:
	text "RONALD: That many"
	line "MEDALS… OK, that's"
	cont "not luck."

	para "But I'm still"
	line "ahead of you!"

	para "6 Prizes this"
	line "time, and another"
	cont "rare card."

	para "Duel me?"
	done

RonaldDuel2WonText:
	text "RONALD: No way! I"
	line "planned for"
	cont "everything!"

	para "…Here. Take it."
	done

RonaldDuel2AfterText:
	text "RONALD: I'm off to"
	line "the #MON DOME,"
	cont "and I'm getting"
	cont "there first!"
	done

RonaldDuel2LostText:
	text "RONALD: See? That's"
	line "how far ahead I"
	cont "am."

	para "Catch up, if you"
	line "can!"
	done

RonaldAgainAskText:
	text "RONALD: There you"
	line "are! New deck. No"
	cont "sandwich."

	para "Duel me?"
	done

RonaldAgainWonText:
	text "RONALD: Argh! Back"
	line "to the binder."
	cont "Here, these are"
	cont "yours."
	done

RonaldAgainAfterText:
	text "RONALD: I'm not"
	line "done with you,"
	cont "<PLAYER>!"
	done

RonaldAgainLostText:
	text "RONALD: YES!"
	line "Finally! Tell"
	cont "everyone!"
	done


CardClubImakuniScript::
	faceplayer
	opentext
	writetext ImakuniAskText
	yesorno
	iffalse .No
	special CheckCardDeck
	ifnotequal CARD_DECK_OK, .NoDeck
	writetext ImakuniYesText
	waitbutton
	setval TCG_IMAKUNI_DECK
	special CardDuel
	iffalse .Lost
	addcardcounter CARD_COUNTER_IMAKUNI
	readcardcounter CARD_COUNTER_IMAKUNI
	ifequal 1, .Card
	ifequal 3, .Card
	ifequal 6, .Card
	writetext ImakuniWonText
	buttonsound
	setval TCG_IMAKUNI_DECK
	special CardBoosters
	sjump .After

.Card:
	writetext ImakuniCardText
	buttonsound
	setval TCG_CARD_IMAKUNI
	special ReceiveCard
.After:
	writetext ImakuniAfterText
	waitbutton
	sjump .Leave

.Lost:
	writetext ImakuniLostText
	waitbutton
.Leave:
	closetext
	applymovement LAST_TALKED, .Dance
	special FadeOutPalettes
	disappear LAST_TALKED
	pause 10
	special FadeInPalettes
	end

.No:
	writetext ImakuniNoText
	waitbutton
	closetext
	end

.NoDeck:
	sjump CardClubNoDeckScript

.Dance:
	turn_head LEFT
	step_sleep 4
	turn_head UP
	step_sleep 4
	turn_head RIGHT
	step_sleep 4
	turn_head DOWN
	step_sleep 4
	turn_head LEFT
	step_sleep 4
	turn_head UP
	step_sleep 4
	turn_head RIGHT
	step_sleep 4
	turn_head DOWN
	step_sleep 8
	step_end

ImakuniAskText:
	text "La di da… Oh! A"
	line "fan!"

	para "I'm Imakuni?! Yes,"
	line "the question mark"
	cont "is part of it!"

	para "Duel Imakuni??"
	done

ImakuniYesText:
	text "6 Prizes! Is that"
	line "a lot? It sounds"
	cont "like a lot!"
	done

ImakuniNoText:
	text "Not even an"
	line "autograph?"
	done

ImakuniWonText:
	text "You win! Take"
	line "these, and say I"
	cont "let you!"
	done

ImakuniCardText:
	text "You win! Have a"
	line "card of my"
	cont "favorite person."
	cont "Me!"
	done

ImakuniAfterText:
	text "Time for my big"
	line "exit. Watch the"
	cont "feet!"
	done

ImakuniLostText:
	text "I won? I WON!"
	line "Quick, somebody"
	cont "clap!"
	done
