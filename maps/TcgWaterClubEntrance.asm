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
	line "CLUB. No running"
	cont "by the pool!"
	done

TcgLaprasGalScript:
	card_trade TcgLaprasGal, TCG_CARD_LAPRAS, TCG_CARD_ARCANINE_LV34, CARD_EVENT_TRADED_LAPRAS

TcgLaprasGalAskText:
	text "We don't use Fire"
	line "#MON cards here"
	cont "at the Water Club."

	para "I have this rare"
	line "Arcanine, but I"
	cont "prefer Lapras. If"
	cont "you own a Lapras,"
	cont "would you mind"
	cont "trading it for my"
	cont "Arcanine?"
	done

TcgLaprasGalNoText:
	text "Aw, you're not"
	line "going to trade"
	cont "with me? Well,"
	cont "that's too bad…"

	para "But if you change"
	line "your mind, come"
	cont "look for me."
	done

TcgLaprasGalNoneText:
	text "Hey! What are you"
	line "trying to pull?"

	para "You don't have a"
	line "Lapras!?! Come see"
	cont "me when you get a"
	cont "Lapras."
	done

TcgLaprasGalInDeckText:
	text "OK! Let's trade"
	line "your Lapras for my"
	cont "Arcanine… Oh! I"
	cont "see your Lapras is"
	cont "included in your"
	cont "deck. I'd feel"
	cont "guilty taking a"
	cont "card from your"
	cont "deck. Maybe next"
	cont "time."
	done

TcgLaprasGalYesText:
	text "OK then, let's"
	line "trade your Lapras"
	cont "for my Arcanine."
	done

TcgLaprasGalTradedText:
	text "<PLAYER> traded a"
	line "Lapras for an"
	cont "Arcanine!"
	done

TcgLaprasGalAfterText:
	text "Thanks! I'm taking"
	line "good care of your"
	cont "Lapras."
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
