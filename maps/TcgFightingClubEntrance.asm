; The way into the Fighting Club.

	object_const_def
	const TCGFIGHTINGCLUBENTRANCE_CLERK
	const TCGFIGHTINGCLUBENTRANCE_COLLECTOR
	const TCGFIGHTINGCLUBENTRANCE_RONALD
	const TCGFIGHTINGCLUBENTRANCE_IMAKUNI

TcgFightingClubEntrance_MapScripts:
	db 0 ; scene scripts

	db 1 ; callbacks
	callback MAPCALLBACK_OBJECTS, .Visitor

.Visitor:
	card_club_visitor

TcgFightingClubEntranceClerkScript:
	jumptextfaceplayer TcgFightingClubEntranceClerkText

TcgFightingClubEntranceRonaldScript:
	farsjump CardClubRonaldScript

TcgFightingClubEntranceImakuniScript:
	farsjump CardClubImakuniScript

TcgFightingClubEntranceClerkText:
	text "This is the"
	line "FIGHTING CLUB."
	cont "Towels to the"
	cont "left, duels"
	cont "inside!"
	done

TcgCollectorScript:
	faceplayer
	opentext
	checkcardevent CARD_EVENT_GOT_PIKACHU
	iftrue .Done
	callasm CollectorsNextCard
	writetext TcgCollectorAskText
	yesorno
	iffalse .No
	callasm CollectorsNextCard ; the TCG_CARD_*
	callasm CheckCardToTrade
	ifequal CARD_TO_TRADE_NONE, .None
	ifequal CARD_TO_TRADE_IN_DECK, .InDeck
	callasm CollectorsNextCard
	callasm TakeCard
	addcardcounter CARD_COUNTER_GIFTS
	writetext TcgCollectorYesText
	buttonsound
	callasm CollectorsNextCard
	iftrue .More
	writetext TcgCollectorPikachuText
	buttonsound
	setcardevent CARD_EVENT_GOT_PIKACHU
	setval TCG_CARD_PIKACHU_ALT_LV16
	special ReceiveCard
.Done:
	writetext TcgCollectorDoneText
	waitbutton
	closetext
	end

.More:
	writetext TcgCollectorMoreText
	waitbutton
	closetext
	end

.No:
	writetext TcgCollectorNoText
	waitbutton
	closetext
	end

.None:
	writetext TcgCollectorNoneText
	waitbutton
	closetext
	end

.InDeck:
	writetext TcgCollectorInDeckText
	waitbutton
	closetext
	end

TcgCollectorAskText:
	text "I don't duel. I"
	line "collect!"

	para "One page in my"
	line "binder is empty."
	cont "It's for"
	cont "@"
	text_ram wStringBuffer3
	text "."

	para "Would you part"
	line "with yours?"
	done

TcgCollectorNoText:
	text "I'll leave the page"
	line "open, just in"
	cont "case."
	done

TcgCollectorNoneText:
	text "You don't have one,"
	line "either? It's a"
	cont "tricky one!"
	done

TcgCollectorInDeckText:
	text "It's in your deck!"
	line "I'd never break up"
	cont "a team."

	para "Do you have a"
	line "spare?"
	done

TcgCollectorYesText:
	text "Really? In it"
	line "goes! A perfect"
	cont "fit!"
	done

TcgCollectorMoreText:
	text "There's one more"
	line "empty page,"
	cont "though."

	para "Come and see me"
	line "again!"
	done

TcgCollectorPikachuText:
	text "My binder's full,"
	line "thanks to you!"

	para "Please take my"
	line "spare <Lv>16"
	cont "PIKACHU!"
	done

TcgCollectorDoneText:
	text "I look through it"
	line "every night. Thank"
	cont "you!"
	done


TcgFightingClubEntrance_MapEvents:
	db 0, 0 ; filler

	db 4 ; warp events
	warp_event  4,  8, TCG_FIGHTING_CLUB_TOWN, TCG_FIGHTING_CLUB_DOOR
	warp_event  5,  8, TCG_FIGHTING_CLUB_TOWN, TCG_FIGHTING_CLUB_DOOR
	warp_event  4,  0, TCG_FIGHTING_CLUB, 1
	warp_event  5,  0, TCG_FIGHTING_CLUB, 2

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  3,  2, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, TcgFightingClubEntranceClerkScript, -1
	object_event  7,  3, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, TcgCollectorScript, -1
	object_event  2,  5, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgFightingClubEntranceRonaldScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	object_event  6,  5, SPRITE_ROCKER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgFightingClubEntranceImakuniScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
