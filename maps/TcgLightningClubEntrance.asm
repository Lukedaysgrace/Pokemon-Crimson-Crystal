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

	para "Mind the stage"
	line "lights!"
	done

TcgElectabuzzChapScript:
	card_trade TcgElectabuzzChap, TCG_CARD_ELECTABUZZ_LV35, TCG_CARD_ELECTABUZZ_LV20, CARD_EVENT_TRADED_ELECTABUZZ

TcgElectabuzzChapAskText:
	text "Hey! Kid! I've got"
	line "a <Lv>20"
	cont "Electabuzz, but"
	cont "what I really want"
	cont "is a <Lv>35"
	cont "Electabuzz! Hey!"

	para "Kid! Do you have a"
	line "<Lv>35 Electabuzz?"
	done

TcgElectabuzzChapNoText:
	text "Whoa! Bummer! What"
	line "a drag! Really"
	cont "uncool, kid! See"
	cont "ya, kid!"
	done

TcgElectabuzzChapNoneText:
	text "Hey, kid! It's not"
	line "cool to lie! You"
	cont "don't own a <Lv>35"
	cont "Electabuzz! You"
	cont "could get hurt"
	cont "lying to me, kid!"
	done

TcgElectabuzzChapInDeckText:
	text "You're gonna trade"
	line "me your <Lv>35"
	cont "Electabuzz? Way"
	cont "cool!… Hey! Wait,"
	cont "kid! That card's"
	cont "in your Deck! It"
	cont "isn't cool to take"
	cont "that card! You"
	cont "take good care of"
	cont "that card! That's"
	cont "what's best for"
	cont "that Electabuzz!"
	done

TcgElectabuzzChapYesText:
	text "You're gonna trade"
	line "me your <Lv>35"
	cont "Electabuzz? Way"
	cont "cool, kid! OK,"
	cont "I'll trade you my"
	cont "<Lv>20 Electabuzz"
	cont "for it!"
	done

TcgElectabuzzChapTradedText:
	text "<PLAYER> traded a"
	line "Lv.35 Electabuzz"
	cont "for a Lv.20"
	cont "Electabuzz!"
	done

TcgElectabuzzChapAfterText:
	text "Whoa! Cool, kid!"
	line "Thanks for that"
	cont "<Lv>35 Electabuzz!"

	para "My <Lv>20"
	line "Electabuzz is a"
	cont "cool card! Charge"
	cont "it up with"
	cont "Electabuzz!"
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
