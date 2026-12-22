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
	text "RONALD: Well,"
	line "getting my first"
	cont "MEDAL wasn't that"
	cont "hard!"

	para "What? It's you,"
	line "<PLAYER>! What are"
	cont "you doing? Huh?"

	para "That's a Deck! Are"
	line "you… trying to get"
	cont "the Legendary"
	cont "#MON Cards?"

	para "What!?! I can't"
	line "believe it! You?"

	para "The Legendary"
	line "#MON Cards? Ha"
	cont "ha ha ha ha! Don't"
	cont "make me laugh!!!"

	para "Alright! Listen"
	line "up! I'll teach you"
	cont "what it's about!"

	para "To inherit the"
	line "Legendary #MON"
	cont "Cards, you must"
	cont "defeat the 8 Club"
	cont "Masters and get"
	cont "the 8 Medals! Then"
	cont "you have to go to"
	cont "#MON Dome and"
	cont "defeat all 4 of"
	cont "the Grand Masters"
	cont "there!!! There's"
	cont "no way you can do"
	cont "it!!! You might as"
	cont "well just give up"
	cont "and go home!"

	para "'Cause the"
	line "Legendary #MON"
	cont "Cards are gonna be"
	cont "mine! I already"
	cont "won the first"
	cont "Medal! See ya,"
	cont "<PLAYER>! Ha ha ha"
	cont "ha ha!!!"
	done

RonaldDuel1AskText:
	text "Hi, <PLAYER>! How"
	line "ya doin'?"

	para "So you won the"
	line "second Medal? You"
	cont "must have been"
	cont "really lucky! I'll"
	cont "see how good you"
	cont "really are! Come"
	cont "on, let's duel!"

	para "We'll play with 6"
	line "Prizes! If you"
	cont "win, I'll give you"
	cont "a really rare"
	cont "card!"
	done

RonaldYesText:
	text "RONALD: Then let's"
	line "go!"
	done

RonaldNoText:
	text "RONALD: Scared? Ha"
	line "ha ha! I can wait!"
	done

RonaldDuel1WonText:
	text "I… I wasn't really"
	line "trying that hard!"

	para "Well, a loss is a"
	line "loss, so I'll have"
	cont "to give you this"
	cont "card."
	done

RonaldDuel1AfterText:
	text "It won't be so"
	line "easy next time!"

	para "See ya!"
	done

RonaldDuel1LostText:
	text "See! What did I"
	line "tell you? It was"
	cont "luck, wasn't it?"

	para "Now you know"
	line "better than to try"
	cont "and win the"
	cont "Medals! See ya! Ha"
	cont "ha ha ha ha ha!"
	done

RonaldDuel2AskText:
	text "Hi, <PLAYER>! Have"
	line "you gotten any"
	cont "better?"

	para "I already won the"
	line "sixth Medal! I'll"
	cont "see how much"
	cont "better you've"
	cont "gotten! If you"
	cont "win, I'll give you"
	cont "another rare card!"

	para "Come on!!! Let's"
	line "duel! We'll play"
	cont "with 6 Prizes!"
	done

RonaldDuel2WonText:
	text "Shoot! I let you"
	line "win! But a loss is"
	cont "a loss, so I'll"
	cont "give you this"
	cont "card."
	done

RonaldDuel2AfterText:
	text "Don't get so cocky"
	line "just because you"
	cont "won. The Legendary"
	cont "#MON Cards"
	cont "belong to Me!!!"
	done

RonaldDuel2LostText:
	text "Huh?!? You're not"
	line "even half as good"
	cont "as I am! There's"
	cont "no way you'll be"
	cont "able to inherit"
	cont "the Legendary"
	cont "#MON Cards! Why"
	cont "don't you just"
	cont "give up!?! See ya!"

	para "Ha ha ha ha ha ha!"
	done

RonaldAgainAskText:
	text "RONALD: Oh, hi,"
	line "<PLAYER>… I built a"
	cont "new deck. Do you"
	cont "want to duel?"
	done

RonaldAgainWonText:
	text "RONALD: Shoot! And"
	line "I thought this was"
	cont "the one! Here,"
	cont "take these cards."
	done

RonaldAgainAfterText:
	text "RONALD: I'm going"
	line "to build a better"
	cont "deck than yours!"

	para "We'll duel another"
	line "time!"
	done

RonaldAgainLostText:
	text "RONALD: Ha ha ha!"
	line "See? This deck is"
	cont "better than yours!"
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
	text "Huh? W..Who are"
	line "you? Who? Me? You"
	cont "don't know who I"
	cont "am? I am the super"
	cont "musical star,"
	cont "Imakuni?! I'll"
	cont "sing the PokéRap -"
	cont "You dance! La di"
	cont "da la di da La di"
	cont "da la di da… Hey!"

	para "Move those feet!"
	line "What? Cards? You"
	cont "want to duel me?"

	para "OK, but if I win,"
	line "you dance!"

	para "Would you like to"
	line "duel Imakuni??"
	done

ImakuniYesText:
	text "OK, a 1-match duel"
	line "with 6 Prizes! …"

	para "Whatever that"
	line "means…"
	done

ImakuniNoText:
	text "Come on, don't be"
	line "cruel! You're"
	cont "going to make me"
	cont "cry!"
	done

ImakuniWonText:
	text "Hey! You're pretty"
	line "good! I'll give"
	cont "you these Booster"
	cont "Packs, so don't"
	cont "tell anyone I"
	cont "lost, OK?"
	done

ImakuniCardText:
	text "Hey! You beat me!"
	line "Does that make you"
	cont "happy? Does it?"

	para "I don't really"
	line "want to give you"
	cont "this, but here."

	para "Take care of it."
	done

ImakuniAfterText:
	text "In both Cards and"
	line "Dance, soul and"
	cont "rhythm are the"
	cont "secret. Hey, that"
	cont "sounds pretty"
	cont "cool! Maybe I'll"
	cont "become a poet!"
	done

ImakuniLostText:
	text "Hmm… I win. You"
	line "weren't too bad,"
	cont "but since I won…"

	para "Let's see you"
	line "shake it! Come on,"
	cont "shake it!!! La di"
	cont "da la di da La di"
	cont "da la di da… You"
	cont "dance weird!"
	done
