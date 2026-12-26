; The way into the Water Club.

	object_const_def
	const TCGWATERCLUBENTRANCE_CLERK
	const TCGWATERCLUBENTRANCE_LAPRASGAL
	const TCGWATERCLUBENTRANCE_RONALD
	const TCGWATERCLUBENTRANCE_IMAKUNI

TcgWaterClubEntrance_MapScripts:
	db 0 ; scene scripts

	db 1 ; callbacks
	callback MAPCALLBACK_OBJECTS, .Visitor

.Visitor:
	card_club_visitor

TcgWaterClubEntranceClerkScript:
	jumptextfaceplayer TcgWaterClubEntranceClerkText

TcgWaterClubEntranceRonaldScript:
	farsjump CardClubRonaldScript

TcgWaterClubEntranceImakuniScript:
	farsjump CardClubImakuniScript

TcgWaterClubEntranceClerkText:
	text "This is the WATER"
	line "CLUB. No running,"
	cont "no diving, no"
	cont "bluffing!"
	done

TcgLaprasGalScript:
	card_trade TcgLaprasGal, TCG_CARD_LAPRAS, TCG_CARD_ARCANINE_LV34, CARD_EVENT_TRADED_LAPRAS

TcgLaprasGalAskText:
	text "Someone gave me an"
	line "ARCANINE. At a"
	cont "WATER club!"

	para "Trade me a LAPRAS"
	line "for it?"
	done

TcgLaprasGalNoText:
	text "It keeps shedding"
	line "on the towels, you"
	cont "know."
	done

TcgLaprasGalNoneText:
	text "You don't have a"
	line "LAPRAS. I'd have"
	cont "noticed!"
	done

TcgLaprasGalInDeckText:
	text "Your LAPRAS is in"
	line "a deck! I'd feel"
	cont "awful."

	para "Come back when you"
	line "have a spare!"
	done

TcgLaprasGalYesText:
	text "Deal! One"
	line "ARCANINE, slightly"
	cont "damp."
	done

TcgLaprasGalTradedText:
	text "<PLAYER> traded"
	line "LAPRAS for"
	cont "ARCANINE!"
	done

TcgLaprasGalAfterText:
	text "LAPRAS loves the"
	line "pool!"
	done


TcgWaterClubEntrance_MapEvents:
	db 0, 0 ; filler

	db 4 ; warp events
	warp_event  4,  8, TCG_WATER_CLUB_TOWN, TCG_WATER_CLUB_DOOR
	warp_event  5,  8, TCG_WATER_CLUB_TOWN, TCG_WATER_CLUB_DOOR
	warp_event  4,  0, TCG_WATER_CLUB, 1
	warp_event  5,  0, TCG_WATER_CLUB, 2

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  3,  2, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, TcgWaterClubEntranceClerkScript, -1
	object_event  7,  3, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, TcgLaprasGalScript, -1
	object_event  2,  5, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgWaterClubEntranceRonaldScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	object_event  6,  5, SPRITE_ROCKER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgWaterClubEntranceImakuniScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
