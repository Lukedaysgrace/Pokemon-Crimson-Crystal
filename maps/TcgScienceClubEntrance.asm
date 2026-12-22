; The way into the Science Club.

	object_const_def
	const TCGSCIENCECLUBENTRANCE_CLERK
	const TCGSCIENCECLUBENTRANCE_SCIENCESPECS
	const TCGSCIENCECLUBENTRANCE_RONALD
	const TCGSCIENCECLUBENTRANCE_IMAKUNI

TcgScienceClubEntrance_MapScripts:
	db 0 ; scene scripts

	db 1 ; callbacks
	callback MAPCALLBACK_OBJECTS, .Visitor

.Visitor:
	card_club_visitor

TcgScienceClubEntranceClerkScript:
	jumptextfaceplayer TcgScienceClubEntranceClerkText

TcgScienceClubEntranceRonaldScript:
	farsjump CardClubRonaldScript

TcgScienceClubEntranceImakuniScript:
	farsjump CardClubImakuniScript

TcgScienceClubEntranceClerkText:
	text "This is the"
	line "SCIENCE CLUB."

	para "Don't touch the"
	line "machines."
	done

TcgScienceSpecsScript:
	jumptextfaceplayer TcgScienceSpecsText

TcgScienceSpecsText:
	text "Which deck to use"
	line "depends on whom"
	cont "you duel. Grass is"
	cont "weak against Fire,"
	cont "Fire against"
	cont "Water, and Water"
	cont "against Lightning."

	para "A CLUB MASTER's"
	line "deck is easier"
	cont "with the right"
	cont "cards!"
	done


TcgScienceClubEntrance_MapEvents:
	db 0, 0 ; filler

	db 4 ; warp events
	warp_event  4,  8, TCG_SCIENCE_CLUB_TOWN, TCG_SCIENCE_CLUB_DOOR
	warp_event  5,  8, TCG_SCIENCE_CLUB_TOWN, TCG_SCIENCE_CLUB_DOOR
	warp_event  4,  0, TCG_SCIENCE_CLUB, 1
	warp_event  5,  0, TCG_SCIENCE_CLUB, 2

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  3,  2, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, TcgScienceClubEntranceClerkScript, -1
	object_event  7,  3, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgScienceSpecsScript, -1
	object_event  2,  5, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgScienceClubEntranceRonaldScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	object_event  6,  5, SPRITE_ROCKER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgScienceClubEntranceImakuniScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
