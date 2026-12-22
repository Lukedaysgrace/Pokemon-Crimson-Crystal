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
	line "CLUB. Watch out"
	cont "for poison and"
	cont "sleep!"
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
	text "Oddish, Oddish,"
	line "Roly-Poly Oddish!"

	para "Oddish is so"
	line "Roly-Poly and so"
	cont "cute! I'll give"
	cont "you this Vileplume"
	cont "if you give me an"
	cont "Oddish!"
	done

TcgOddishLassOddishNoText:
	text "I want an Oddish!"
	line "A Roly-Poly"
	cont "Oddish!"
	done

TcgOddishLassOddishNoneText:
	text "Excuse me… Do you"
	line "have an Oddish…"
	done

TcgOddishLassOddishInDeckText:
	text "Then let's trade!"
	line "Vileplume for an"
	cont "Oddish! Oops! Your"
	cont "Oddish is in your"
	cont "Deck! I can't take"
	cont "that! Please trade"
	cont "me some other"
	cont "time."
	done

TcgOddishLassOddishYesText:
	text "OK then, let's"
	line "trade! Vileplume"
	cont "for an Oddish."
	done

TcgOddishLassOddishTradedText:
	text "<PLAYER> traded an"
	line "Oddish for a"
	cont "Vileplume!"
	done

TcgOddishLassOddishAfterText:
	text "Thanks for the"
	line "card! I'll take"
	cont "good care of it!"
	done

TcgOddishLassClefairyAskText:
	text "Pika Pika Pika"
	line "Pika Pikachu!"

	para "Pikachu's cute,"
	line "but I prefer"
	cont "Clefairy! I'll"
	cont "give you this"
	cont "Pikachu if you"
	cont "give me a"
	cont "Clefairy!"
	done

TcgOddishLassClefairyNoText:
	text "I want a Clefairy!"
	line "Fairy, fairy,"
	cont "fairy!"
	done

TcgOddishLassClefairyNoneText:
	text "Hi… Do you have a"
	line "Clefairy…"
	done

TcgOddishLassClefairyInDeckText:
	text "Then let's trade!"
	line "Pikachu for a"
	cont "Clefairy! Oops!"

	para "Your Clefairy is"
	line "in your deck! I"
	cont "can't take that!"

	para "Please trade me"
	line "another time!"
	done

TcgOddishLassClefairyYesText:
	text "OK then let's"
	line "trade! Pikachu for"
	cont "Clefairy."
	done

TcgOddishLassClefairyTradedText:
	text "<PLAYER> traded a"
	line "Clefairy for a"
	cont "Pikachu!"
	done

TcgOddishLassClefairyAfterText:
	text "Thanks for the"
	line "card! I'll take"
	cont "good care of it!"
	done

TcgOddishLassCharizardAskText:
	text "Charizard!"
	line "Charizard!"

	para "Charizard, light"
	line "my fire! Blastoise"
	cont "is cool, But I"
	cont "prefer Charizard!"

	para "I'll give you this"
	line "Blastoise if you"
	cont "give me a"
	cont "Charizard!"
	done

TcgOddishLassCharizardNoText:
	text "I want a"
	line "Charizard!"

	para "Charizard!"
	line "Charizard!"
	done

TcgOddishLassCharizardNoneText:
	text "Excuse me… Do you"
	line "have a Charizard…"
	done

TcgOddishLassCharizardInDeckText:
	text "Then let's trade!"
	line "Blastoise for a"
	cont "Charizard. Oops!"

	para "Your Charizard is"
	line "in your Deck! I"
	cont "can't take that."

	para "Please trade me"
	line "some other time!"
	done

TcgOddishLassCharizardYesText:
	text "OK then, let's"
	line "trade! Blastoise"
	cont "for a Charizard!"
	done

TcgOddishLassCharizardTradedText:
	text "<PLAYER> traded a"
	line "Charizard for a"
	cont "Blastoise!"
	done

TcgOddishLassCharizardAfterText:
	text "Thanks for the"
	line "card! I'll take"
	cont "good care of it!"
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
