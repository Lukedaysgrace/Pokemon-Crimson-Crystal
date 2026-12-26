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
	text "Four cards hang in"
	line "the air, glowing!"
	done

TcgLegendaryCardsSpeakText:
	text "A voice fills your"
	line "head…"

	para "“You learned. You"
	line "changed. You never"
	cont "quit."

	para "Win or lose, keep"
	line "playing.”"
	done

TcgLegendaryCardsAgainText:
	text "The air still"
	line "glows a little."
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
	line "Auto Deck Machine!"

	para "Build a deck?"
	done

TcgLegendaryDeckMachineOffText:
	text "It's an Auto Deck"
	line "Machine. The"
	cont "screen is dark."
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
