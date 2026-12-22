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

	para "Everybody in there"
	line "is training."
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
	text "I'm not into"
	line "dueling. I prefer"
	cont "collecting cards."

	para "I'm looking for"
	line "@"
	text_ram wStringBuffer3
	text "."

	para "If you have one,"
	line "would you give it"
	cont "to me?"
	done

TcgCollectorNoText:
	text "OK. I understand."
	line "But if you should"
	cont "change your mind,"
	cont "please come see"
	cont "me."
	done

TcgCollectorNoneText:
	text "But you don't have"
	line "one! Come see me"
	cont "again after you"
	cont "get it."
	done

TcgCollectorInDeckText:
	text "But yours is in"
	line "your deck. I can't"
	cont "take a card that"
	cont "you're playing"
	cont "with!"
	done

TcgCollectorYesText:
	text "You're going to"
	line "give it to me?"

	para "I'll put it in my"
	line "collection right"
	cont "away. I'll take"
	cont "good care of this"
	cont "card. Thank you!"

	para "Thank you!!!"
	done

TcgCollectorMoreText:
	text "There are some"
	line "more cards I'm"
	cont "looking for."

	para "Please come see me"
	line "again!"
	done

TcgCollectorPikachuText:
	text "Since you've been"
	line "so kind and given"
	cont "me so many cards,"
	cont "please accept this"
	cont "card as a gift"
	cont "from me to you."

	para "It's a <Lv>16"
	line "Pikachu. Please"
	cont "take good care of"
	cont "it!"
	done

TcgCollectorDoneText:
	text "Hi! Is the card I"
	line "gave you coming in"
	cont "handy? Thanks"
	cont "again for being so"
	cont "kind!"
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
