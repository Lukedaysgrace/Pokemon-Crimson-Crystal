; The way into the Grass Club.

	object_const_def
	const TCGGRASSCLUBENTRANCE_CLERK
	const TCGGRASSCLUBENTRANCE_ODDISHLASS
	const TCGGRASSCLUBENTRANCE_RONALD
	const TCGGRASSCLUBENTRANCE_IMAKUNI

TcgGrassClubEntrance_MapScripts:
	db 0 ; scene scripts

	db 1 ; callbacks
	callback MAPCALLBACK_OBJECTS, .Visitor

.Visitor:
	card_club_visitor

TcgGrassClubEntranceClerkScript:
	jumptextfaceplayer TcgGrassClubEntranceClerkText

TcgGrassClubEntranceRonaldScript:
	farsjump CardClubRonaldScript

TcgGrassClubEntranceImakuniScript:
	farsjump CardClubImakuniScript

TcgGrassClubEntranceClerkText:
	text "This is the GRASS"
	line "CLUB. If you feel"
	cont "sleepy, that's the"
	cont "pollen."
	done

TcgOddishLassScript:
	checkcardevent CARD_EVENT_TRADED_ODDISH
	iftrue .Clefairy
	card_trade TcgOddishLassOddish, TCG_CARD_ODDISH, TCG_CARD_VILEPLUME, CARD_EVENT_TRADED_ODDISH

.Clefairy:
	checkcardevent CARD_EVENT_TRADED_CLEFAIRY
	iftrue .Charizard
	card_trade TcgOddishLassClefairy, TCG_CARD_CLEFAIRY, TCG_CARD_PIKACHU_LV16, CARD_EVENT_TRADED_CLEFAIRY

.Charizard:
	card_trade TcgOddishLassCharizard, TCG_CARD_CHARIZARD, TCG_CARD_BLASTOISE, CARD_EVENT_TRADED_CHARIZARD

TcgOddishLassOddishAskText:
	text "I drew an ODDISH,"
	line "but I want the"
	cont "card!"

	para "Trade one for my"
	line "VILEPLUME?"
	done

TcgOddishLassOddishNoText:
	text "But it's so round!"
	done

TcgOddishLassOddishNoneText:
	text "You don't have an"
	line "ODDISH. I'll draw"
	cont "you one!"
	done

TcgOddishLassOddishInDeckText:
	text "Your ODDISH is in"
	line "a deck!"

	para "Come back when you"
	line "have a spare!"
	done

TcgOddishLassOddishYesText:
	text "Yay! My round"
	line "little ODDISH!"
	done

TcgOddishLassOddishTradedText:
	text "<PLAYER> traded"
	line "ODDISH for"
	cont "VILEPLUME!"
	done

TcgOddishLassOddishAfterText:
	text "It's on my wall,"
	line "next to the"
	cont "drawing!"
	done

TcgOddishLassClefairyAskText:
	text "Now I'm drawing the"
	line "moon. It needs a"
	cont "CLEFAIRY!"

	para "Trade one for my"
	line "PIKACHU?"
	done

TcgOddishLassClefairyNoText:
	text "The moon looks"
	line "lonely."
	done

TcgOddishLassClefairyNoneText:
	text "No CLEFAIRY? Try"
	line "looking up at"
	cont "night!"
	done

TcgOddishLassClefairyInDeckText:
	text "Your CLEFAIRY is"
	line "in a deck!"

	para "Come back when you"
	line "have a spare!"
	done

TcgOddishLassClefairyYesText:
	text "Moon party!"
	done

TcgOddishLassClefairyTradedText:
	text "<PLAYER> traded"
	line "CLEFAIRY for"
	cont "PIKACHU!"
	done

TcgOddishLassClefairyAfterText:
	text "It dances when I'm"
	line "not looking."
	done

TcgOddishLassCharizardAskText:
	text "My next drawing is"
	line "HUGE. I need a"
	cont "CHARIZARD!"

	para "Trade one for my"
	line "BLASTOISE?"
	done

TcgOddishLassCharizardNoText:
	text "But I got a new"
	line "red crayon!"
	done

TcgOddishLassCharizardNoneText:
	text "No CHARIZARD? Me"
	line "neither. That's the"
	cont "problem."
	done

TcgOddishLassCharizardInDeckText:
	text "Your CHARIZARD is"
	line "in a deck!"

	para "Come back when you"
	line "have a spare!"
	done

TcgOddishLassCharizardYesText:
	text "It won't even fit"
	line "on the page!"
	done

TcgOddishLassCharizardTradedText:
	text "<PLAYER> traded"
	line "CHARIZARD for"
	cont "BLASTOISE!"
	done

TcgOddishLassCharizardAfterText:
	text "I had to use the"
	line "wall. Don't tell"
	cont "Nikki!"
	done


TcgGrassClubEntrance_MapEvents:
	db 0, 0 ; filler

	db 4 ; warp events
	warp_event  4,  8, TCG_GRASS_CLUB_TOWN, TCG_GRASS_CLUB_DOOR
	warp_event  5,  8, TCG_GRASS_CLUB_TOWN, TCG_GRASS_CLUB_DOOR
	warp_event  4,  0, TCG_GRASS_CLUB, 1
	warp_event  5,  0, TCG_GRASS_CLUB, 2

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  3,  2, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, TcgGrassClubEntranceClerkScript, -1
	object_event  7,  3, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, TcgOddishLassScript, -1
	object_event  2,  5, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgGrassClubEntranceRonaldScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	object_event  6,  5, SPRITE_ROCKER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgGrassClubEntranceImakuniScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
