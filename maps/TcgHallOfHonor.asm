; The Hall of Honor: the four Legendary Cards.

TcgHallOfHonor_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TcgLegendaryCards:
	checkcardevent CARD_EVENT_LEGENDARY_CARDS
	iftrue .Again
	opentext
	writetext TcgLegendaryCardsText
	waitbutton
	setcardevent CARD_EVENT_LEGENDARY_CARDS
	setval TCG_CARD_ZAPDOS_LV68
	special ReceiveCard
	setval TCG_CARD_MOLTRES_LV37
	special ReceiveCard
	setval TCG_CARD_ARTICUNO_LV37
	special ReceiveCard
	setval TCG_CARD_DRAGONITE_LV41
	special ReceiveCard
	writetext TcgLegendaryCardsSpeakText
	waitbutton
	closetext
	end

.Again:
	jumptext TcgLegendaryCardsAgainText

TcgLegendaryCardsText:
	text "The 4 Legendary"
	line "#MON Cards"
	cont "float, glowing in"
	cont "the air!"
	done

TcgLegendaryCardsSpeakText:
	text "The Legendary"
	line "#MON Cards"
	cont "speak to you…”You"
	cont "who have inherited"
	cont "us… Great Card"
	cont "Master! Our Master"
	cont "must not forget:"
	cont "Inheriting us does"
	cont "not make you a"
	cont "#MON Card"
	cont "Master! A true"
	cont "#MON Card"
	cont "Master is one who"
	cont "has the skill to"
	cont "use the abilities"
	cont "of the different"
	cont "cards and the"
	cont "courage to duel"
	cont "powerful"
	cont "opponents. And"
	cont "most of all, the"
	cont "ability to love"
	cont "the #MON"
	cont "Trading Card Game"
	cont "no matter what -"
	cont "win or lose! A new"
	cont "journey has just"
	cont "begun…”"
	done

TcgLegendaryCardsAgainText:
	text "The place where"
	line "the Legendary"
	cont "#MON Cards"
	cont "were."
	done


TcgLegendaryDeckMachine:
	opentext
	checkcardevent CARD_EVENT_LEGENDARY_CARDS
	iffalse .Off
	writetext TcgLegendaryDeckMachineText
	yesorno
	iffalse .No
	setval TCG_LEGENDARY_MACHINE
	special CardDeckMachine
.No:
	closetext
	end

.Off:
	writetext TcgLegendaryDeckMachineOffText
	waitbutton
	closetext
	end

TcgLegendaryDeckMachineText:
	text "It's the Legendary"
	line "Auto Deck Machine."

	para "Would you like to"
	line "build a Deck?"
	done

TcgLegendaryDeckMachineOffText:
	text "It's an Auto Deck"
	line "Machine. It's"
	cont "turned off."
	done


TcgHallOfHonor_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  5, 12, TCG_POKEMON_DOME, 3
	warp_event  6, 12, TCG_POKEMON_DOME, 4

	db 0 ; coord events

	db 4 ; bg events
	bg_event  5,  5, BGEVENT_READ, TcgLegendaryCards
	bg_event  6,  5, BGEVENT_READ, TcgLegendaryCards
	bg_event  5,  1, BGEVENT_READ, TcgLegendaryDeckMachine
	bg_event  6,  1, BGEVENT_READ, TcgLegendaryDeckMachine

	db 0 ; object events
