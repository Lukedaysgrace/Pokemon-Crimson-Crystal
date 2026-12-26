; The way into the Lightning Club.

	object_const_def
	const TCGLIGHTNINGCLUBENTRANCE_CLERK
	const TCGLIGHTNINGCLUBENTRANCE_ELECTABUZZCHAP
	const TCGLIGHTNINGCLUBENTRANCE_RONALD
	const TCGLIGHTNINGCLUBENTRANCE_IMAKUNI

TcgLightningClubEntrance_MapScripts:
	db 0 ; scene scripts

	db 1 ; callbacks
	callback MAPCALLBACK_OBJECTS, .Visitor

.Visitor:
	card_club_visitor

TcgLightningClubEntranceClerkScript:
	jumptextfaceplayer TcgLightningClubEntranceClerkText

TcgLightningClubEntranceRonaldScript:
	farsjump CardClubRonaldScript

TcgLightningClubEntranceImakuniScript:
	farsjump CardClubImakuniScript

TcgLightningClubEntranceClerkText:
	text "This is the"
	line "LIGHTNING CLUB."
	cont "Mind the cables!"
	done

TcgElectabuzzChapScript:
	card_trade TcgElectabuzzChap, TCG_CARD_ELECTABUZZ_LV35, TCG_CARD_ELECTABUZZ_LV20, CARD_EVENT_TRADED_ELECTABUZZ

TcgElectabuzzChapAskText:
	text "Psst, kid. I have"
	line "a <Lv>20 ELECTABUZZ."
	cont "My act needs a"
	cont "<Lv>35 one."

	para "Want to swap?"
	done

TcgElectabuzzChapNoText:
	text "The show must go"
	line "on, I guess."
	done

TcgElectabuzzChapNoneText:
	text "You don't have a"
	line "<Lv>35 one, kid. I"
	cont "know my"
	cont "ELECTABUZZ."
	done

TcgElectabuzzChapInDeckText:
	text "It's in your deck,"
	line "kid. Never break"
	cont "up an act!"

	para "Got a spare?"
	done

TcgElectabuzzChapYesText:
	text "That's show"
	line "business!"
	done

TcgElectabuzzChapTradedText:
	text "<PLAYER> traded"
	line "ELECTABUZZ for"
	cont "ELECTABUZZ!"
	done

TcgElectabuzzChapAfterText:
	text "We open tomorrow,"
	line "kid. Front row's"
	cont "yours."
	done


TcgLightningClubEntrance_MapEvents:
	db 0, 0 ; filler

	db 4 ; warp events
	warp_event  4,  8, TCG_LIGHTNING_CLUB_TOWN, TCG_LIGHTNING_CLUB_DOOR
	warp_event  5,  8, TCG_LIGHTNING_CLUB_TOWN, TCG_LIGHTNING_CLUB_DOOR
	warp_event  4,  0, TCG_LIGHTNING_CLUB, 1
	warp_event  5,  0, TCG_LIGHTNING_CLUB, 2

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  3,  2, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, TcgLightningClubEntranceClerkScript, -1
	object_event  7,  3, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, TcgElectabuzzChapScript, -1
	object_event  2,  5, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgLightningClubEntranceRonaldScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	object_event  6,  5, SPRITE_ROCKER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgLightningClubEntranceImakuniScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
