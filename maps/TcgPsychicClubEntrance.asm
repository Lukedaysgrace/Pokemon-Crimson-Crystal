; The way into the Psychic Club.

	object_const_def
	const TCGPSYCHICCLUBENTRANCE_CLERK
	const TCGPSYCHICCLUBENTRANCE_MEWTWOPAPPY
	const TCGPSYCHICCLUBENTRANCE_RONALD
	const TCGPSYCHICCLUBENTRANCE_IMAKUNI

TcgPsychicClubEntrance_MapScripts:
	db 0 ; scene scripts

	db 1 ; callbacks
	callback MAPCALLBACK_OBJECTS, .Visitor

.Visitor:
	card_club_visitor

TcgPsychicClubEntranceClerkScript:
	jumptextfaceplayer TcgPsychicClubEntranceClerkText

TcgPsychicClubEntranceRonaldScript:
	farsjump CardClubRonaldScript

TcgPsychicClubEntranceImakuniScript:
	farsjump CardClubImakuniScript

TcgPsychicClubEntranceClerkText:
	text "This is the"
	line "PSYCHIC CLUB."

	para "Please keep your"
	line "voice down."
	done

TcgMewtwoPappyScript:
	faceplayer
	opentext
	checkcardevent CARD_EVENT_GOT_MEWTWO
	iftrue .Done
	setval TCG_STRANGE_PSYSHOCK_DECK
	special CheckCardWin
	iftrue .Beaten
	writetext TcgMewtwoPappyText
	waitbutton
	closetext
	end

.Beaten:
	writetext TcgMewtwoPappyBeatenText
	buttonsound
	setcardevent CARD_EVENT_GOT_MEWTWO
	setval TCG_CARD_MEWTWO_ALT_LV60
	special ReceiveCard
.Done:
	writetext TcgMewtwoPappyDoneText
	waitbutton
	closetext
	end

TcgMewtwoPappyText:
	text "I don't like"
	line "people who think"
	cont "too highly of"
	cont "themselves. That's"
	cont "why I don't like"
	cont "the members of the"
	cont "Psychic Club."

	para "If you defeat"
	line "Murray, the"
	cont "Psychic Club"
	cont "Master, I'll give"
	cont "you something"
	cont "really valuable!"

	para "I'll be waiting"
	line "here for you!"
	done

TcgMewtwoPappyBeatenText:
	text "What? Is that the"
	line "Psychic Medal? Did"
	cont "you defeat"
	cont "Murray!?! I feel"
	cont "so much better!"

	para "Here, let me give"
	line "you this Mewtwo"
	cont "card."
	done

TcgMewtwoPappyDoneText:
	text "I feel so much"
	line "better since you"
	cont "defeated Murray!"

	para "Thank you for"
	line "defeating Murray!"
	done


TcgPsychicClubEntrance_MapEvents:
	db 0, 0 ; filler

	db 4 ; warp events
	warp_event  4,  8, TCG_PSYCHIC_CLUB_TOWN, TCG_PSYCHIC_CLUB_DOOR
	warp_event  5,  8, TCG_PSYCHIC_CLUB_TOWN, TCG_PSYCHIC_CLUB_DOOR
	warp_event  4,  0, TCG_PSYCHIC_CLUB, 1
	warp_event  5,  0, TCG_PSYCHIC_CLUB, 2

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  3,  2, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, TcgPsychicClubEntranceClerkScript, -1
	object_event  7,  3, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_PINK, OBJECTTYPE_SCRIPT, 0, TcgMewtwoPappyScript, -1
	object_event  2,  5, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgPsychicClubEntranceRonaldScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	object_event  6,  5, SPRITE_ROCKER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgPsychicClubEntranceImakuniScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
