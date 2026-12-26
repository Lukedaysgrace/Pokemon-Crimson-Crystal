; The way into the Rock Club.

	object_const_def
	const TCGROCKCLUBENTRANCE_CLERK
	const TCGROCKCLUBENTRANCE_ISHIHARA
	const TCGROCKCLUBENTRANCE_RONALD
	const TCGROCKCLUBENTRANCE_IMAKUNI

TcgRockClubEntrance_MapScripts:
	db 0 ; scene scripts

	db 1 ; callbacks
	callback MAPCALLBACK_OBJECTS, .Visitor

.Visitor:
	card_club_visitor

TcgRockClubEntranceClerkScript:
	jumptextfaceplayer TcgRockClubEntranceClerkText

TcgRockClubEntranceRonaldScript:
	farsjump CardClubRonaldScript

TcgRockClubEntranceImakuniScript:
	farsjump CardClubImakuniScript

TcgRockClubEntranceClerkText:
	text "This is the ROCK"
	line "CLUB. Watch your"
	cont "toes!"
	done

TcgIshiharaScript:
	checkcardevent CARD_EVENT_TRADED_CLEFABLE
	iftrue .Ditto
	card_trade TcgIshiharaClefable, TCG_CARD_CLEFABLE, TCG_CARD_SURFING_PIKACHU_LV13, CARD_EVENT_TRADED_CLEFABLE

.Ditto:
	checkcardevent CARD_EVENT_TRADED_DITTO
	iftrue .Chansey
	card_trade TcgIshiharaDitto, TCG_CARD_DITTO, TCG_CARD_FLYING_PIKACHU, CARD_EVENT_TRADED_DITTO

.Chansey:
	card_trade TcgIshiharaChansey, TCG_CARD_CHANSEY, TCG_CARD_SURFING_PIKACHU_ALT_LV13, CARD_EVENT_TRADED_CHANSEY

TcgIshiharaClefableAskText:
	text "I'm ISHIHARA. I"
	line "collect rare"
	cont "cards."

	para "I'd trade my"
	line "Surfing PIKACHU"
	cont "for a CLEFABLE."

	para "Do we have a deal?"
	done

TcgIshiharaClefableNoText:
	text "I can wait."
	line "Collectors always"
	cont "do."
	done

TcgIshiharaClefableNoneText:
	text "I don't see a"
	line "CLEFABLE on you."
	cont "Keep looking!"
	done

TcgIshiharaClefableInDeckText:
	text "Your CLEFABLE is"
	line "in a deck. I"
	cont "couldn't take it."

	para "Do find a spare!"
	done

TcgIshiharaClefableYesText:
	text "Marvelous! Careful"
	line "with the corners…"
	done

TcgIshiharaClefableTradedText:
	text "<PLAYER> traded"
	line "CLEFABLE for"
	cont "Surfing PIKACHU!"
	done

TcgIshiharaClefableAfterText:
	text "What a fine"
	line "CLEFABLE!"

	para "Come again. I'll"
	line "have another"
	cont "offer."
	done

TcgIshiharaDittoAskText:
	text "Welcome back! Now"
	line "I'm after a DITTO."

	para "I'd trade my Flying"
	line "PIKACHU."

	para "Do we have a deal?"
	done

TcgIshiharaDittoNoText:
	text "I can wait."
	line "Collectors always"
	cont "do."
	done

TcgIshiharaDittoNoneText:
	text "No DITTO? Are you"
	line "sure none of those"
	cont "is one?"
	done

TcgIshiharaDittoInDeckText:
	text "Your DITTO is in a"
	line "deck. I couldn't"
	cont "take it."

	para "Do find a spare!"
	done

TcgIshiharaDittoYesText:
	text "Marvelous! It's"
	line "smiling at me!"
	done

TcgIshiharaDittoTradedText:
	text "<PLAYER> traded"
	line "DITTO for Flying"
	cont "PIKACHU!"
	done

TcgIshiharaDittoAfterText:
	text "For a moment it"
	line "looked just like"
	cont "me."

	para "Come again. There's"
	line "one more!"
	done

TcgIshiharaChanseyAskText:
	text "The last gap in my"
	line "collection: a"
	cont "CHANSEY!"

	para "I'd trade another"
	line "Surfing PIKACHU,"
	cont "with new art."

	para "Do we have a deal?"
	done

TcgIshiharaChanseyNoText:
	text "I can wait."
	line "Collectors always"
	cont "do."
	done

TcgIshiharaChanseyNoneText:
	text "No CHANSEY yet?"
	line "They never show up"
	cont "when you want one."
	done

TcgIshiharaChanseyInDeckText:
	text "Your CHANSEY is in"
	line "a deck. I couldn't"
	cont "take it."

	para "Do find a spare!"
	done

TcgIshiharaChanseyYesText:
	text "Marvelous! I'll get"
	line "my good gloves!"
	done

TcgIshiharaChanseyTradedText:
	text "<PLAYER> traded"
	line "CHANSEY for"
	cont "Surfing PIKACHU!"
	done

TcgIshiharaChanseyAfterText:
	text "My collection is"
	line "complete! …Until"
	cont "the next set comes"
	cont "out."
	done


TcgRockClubEntrance_MapEvents:
	db 0, 0 ; filler

	db 4 ; warp events
	warp_event  4,  8, TCG_ROCK_CLUB_TOWN, TCG_ROCK_CLUB_DOOR
	warp_event  5,  8, TCG_ROCK_CLUB_TOWN, TCG_ROCK_CLUB_DOOR
	warp_event  4,  0, TCG_ROCK_CLUB, 1
	warp_event  5,  0, TCG_ROCK_CLUB, 2

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  3,  2, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, TcgRockClubEntranceClerkScript, -1
	object_event  7,  3, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_PINK, OBJECTTYPE_SCRIPT, 0, TcgIshiharaScript, -1
	object_event  2,  5, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgRockClubEntranceRonaldScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	object_event  6,  5, SPRITE_ROCKER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgRockClubEntranceImakuniScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
