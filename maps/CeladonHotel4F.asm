; Guests are placeholders: swap any of them for trainers, and the trash cans,
; bins, bookshelves and dressers make good hidden item spots.

	object_const_def
	const CELADONHOTEL4F_POKEFAN_F
	const CELADONHOTEL4F_BELLHOP

CeladonHotel4F_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CeladonHotel4FPlaque1:
	jumptext CeladonHotel4FPlaque1Text

CeladonHotel4FPlaque2:
	jumptext CeladonHotel4FPlaque2Text

CeladonHotel4FPokefanFScript:
	jumptextfaceplayer CeladonHotel4FPokefanFText

CeladonHotel4FBellhopScript:
	jumptextfaceplayer CeladonHotel4FBellhopText

CeladonHotel4FPlaque1Text:
	text "ROOM 401"
	done

CeladonHotel4FPlaque2Text:
	text "PENTHOUSE SUITE"
	done

CeladonHotel4FPokefanFText:
	text "The PENTHOUSE"
	line "guest is some"
	cont "big shot."

	para "Nobody gets in"
	line "without an invite!"
	done

CeladonHotel4FBellhopText:
	text "I'm the only one"
	line "allowed to bring"
	cont "the PENTHOUSE its"
	cont "breakfast."

	para "The tips up here"
	line "are amazing!"
	done

CeladonHotel4F_MapEvents:
	db 0, 0 ; filler

	db 3 ; warp events
	warp_event 18,  0, CELADON_HOTEL_3F, 2
	warp_event  4,  0, CELADON_HOTEL_ROOM_401, 1
	warp_event 14,  0, CELADON_HOTEL_PENTHOUSE, 1

	db 0 ; coord events

	db 2 ; bg events
	bg_event  5,  0, BGEVENT_READ, CeladonHotel4FPlaque1
	bg_event 13,  0, BGEVENT_READ, CeladonHotel4FPlaque2

	db 2 ; object events
	object_event 11,  5, SPRITE_POKEFAN_F, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CeladonHotel4FPokefanFScript, -1
	object_event 16,  4, SPRITE_BELLHOP, SPRITEMOVEDATA_WANDER, 2, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CeladonHotel4FBellhopScript, -1
