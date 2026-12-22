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
	line "CLUB. Rock decks"
	cont "are sturdy: hit"
	cont "them where it"
	cont "hurts!"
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
	text "Hello, nice to"
	line "meet you. I'm"
	cont "ISHIHARA. I'm a"
	cont "#MON Card"
	cont "collector."

	para "I'm looking for a"
	line "Clefable… I'm"
	cont "thinking about"
	cont "trading my Surfing"
	cont "Pikachu for it. Do"
	cont "you have a"
	cont "Clefable?"
	done

TcgIshiharaClefableNoText:
	text "Alright. I"
	line "understand… Please"
	cont "trade with me some"
	cont "other time…"
	done

TcgIshiharaClefableNoneText:
	text "I appreciate your"
	line "interest, but you"
	cont "don't own that"
	cont "card. Please trade"
	cont "with me some other"
	cont "time…"
	done

TcgIshiharaClefableInDeckText:
	text "Hmm, I see all the"
	line "Clefable cards you"
	cont "own are in your"
	cont "Deck. I can't very"
	cont "well take a card"
	cont "you are using in"
	cont "duels. Please"
	cont "trade with me some"
	cont "other time…"
	done

TcgIshiharaClefableYesText:
	text "Oh wonderful! Then"
	line "without delay…"
	done

TcgIshiharaClefableTradedText:
	text "<PLAYER> traded a"
	line "Clefable for a"
	cont "Surfing Pikachu!"
	done

TcgIshiharaClefableAfterText:
	text "Thank you for this"
	line "Clefable. You've"
	cont "been a great help!"
	done

TcgIshiharaDittoAskText:
	text "Hello, <PLAYER>."
	line "Are you enjoying"
	cont "the #MON"
	cont "Trading Card Game?"

	para "I'm looking for a"
	line "Ditto this time…"

	para "I'm thinking about"
	line "trading my Flying"
	cont "Pikachu for one."

	para "Do you have a"
	line "Ditto?"
	done

TcgIshiharaDittoNoText:
	text "Alright. I"
	line "understand… Please"
	cont "trade with me some"
	cont "other time…"
	done

TcgIshiharaDittoNoneText:
	text "Hmmm… I see you"
	line "don't have a Ditto"
	cont "card. I will only"
	cont "trade my Flying"
	cont "Pikachu for a"
	cont "Ditto. Please"
	cont "trade with me some"
	cont "other time…"
	done

TcgIshiharaDittoInDeckText:
	text "Hmmm… I see all"
	line "your Ditto cards"
	cont "are in your Deck."

	para "I can't very well"
	line "take a card you"
	cont "are using in"
	cont "duels. Please"
	cont "trade with me some"
	cont "other time…"
	done

TcgIshiharaDittoYesText:
	text "Oh wonderful! Then"
	line "without delay…"
	done

TcgIshiharaDittoTradedText:
	text "<PLAYER> traded a"
	line "Ditto for a Flying"
	cont "Pikachu!"
	done

TcgIshiharaDittoAfterText:
	text "Thank you for this"
	line "Ditto. You've been"
	cont "a great help!"
	done

TcgIshiharaChanseyAskText:
	text "Hello, <PLAYER>."
	line "Are you enjoying"
	cont "the #MON"
	cont "Trading Card Game?"

	para "I'm looking for a"
	line "Chansey this time!"

	para "I'm thinking about"
	line "trading my Surfing"
	cont "Pikachu for one."

	para "This one has a"
	line "different"
	cont "illustration than"
	cont "the last one. Do"
	cont "you have a Chansey"
	cont "to trade?"
	done

TcgIshiharaChanseyNoText:
	text "Alright. I"
	line "understand… Please"
	cont "trade with me some"
	cont "other time…"
	done

TcgIshiharaChanseyNoneText:
	text "Hmmm… I see you"
	line "don't have a"
	cont "Chansey. Please"
	cont "trade with me some"
	cont "other time…"
	done

TcgIshiharaChanseyInDeckText:
	text "Hmmm… I see all"
	line "your Chansey are"
	cont "in your Deck. I"
	cont "can't very well"
	cont "take a card you"
	cont "are using in"
	cont "duels. Please"
	cont "trade with me some"
	cont "other time…"
	done

TcgIshiharaChanseyYesText:
	text "Oh wonderful! Then"
	line "without delay…"
	done

TcgIshiharaChanseyTradedText:
	text "<PLAYER> traded a"
	line "Chansey for a"
	cont "Surfing Pikachu!"
	done

TcgIshiharaChanseyAfterText:
	text "Thank you for this"
	line "Chansey. You've"
	cont "been a great help!"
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
