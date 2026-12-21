; Guests are placeholders: swap any of them for trainers, and the trash cans,
; bins, bookshelves and dressers make good hidden item spots.

	object_const_def
	const CELADONHOTEL3F_FISHER
	const CELADONHOTEL3F_BELLHOP

CeladonHotel3F_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CeladonHotel3FPlaque1:
	jumptext CeladonHotel3FPlaque1Text

CeladonHotel3FPlaque2:
	jumptext CeladonHotel3FPlaque2Text

CeladonHotel3FPlaque3:
	jumptext CeladonHotel3FPlaque3Text

CeladonHotel3FFisherScript:
	jumptextfaceplayer CeladonHotel3FFisherText

CeladonHotel3FBellhopScript:
	jumptextfaceplayer CeladonHotel3FBellhopText

CeladonHotel3FPlaque1Text:
	text "ROOM 301"
	done

CeladonHotel3FPlaque2Text:
	text "ROOM 302"
	done

CeladonHotel3FPlaque3Text:
	text "ROOM 303"
	done

CeladonHotel3FFisherText:
	text "I'm waiting for"
	line "my wife. She's"
	cont "been shopping at"
	cont "the DEPT.STORE"
	cont "all day…"
	done

CeladonHotel3FBellhopText:
	text "Room service for"
	line "303! Or was it"
	cont "302…"

	para "I'd better knock"
	line "on both."
	done

CeladonHotel3F_MapEvents:
	db 0, 0 ; filler

	db 5 ; warp events
	warp_event 16,  0, CELADON_HOTEL_2F, 2
	warp_event 18,  0, CELADON_HOTEL_4F, 1
	warp_event  4,  0, CELADON_HOTEL_ROOM_301, 1
	warp_event  8,  0, CELADON_HOTEL_ROOM_302, 1
	warp_event 12,  0, CELADON_HOTEL_ROOM_303, 1

	db 0 ; coord events

	db 3 ; bg events
	bg_event  5,  0, BGEVENT_READ, CeladonHotel3FPlaque1
	bg_event  9,  0, BGEVENT_READ, CeladonHotel3FPlaque2
	bg_event 13,  0, BGEVENT_READ, CeladonHotel3FPlaque3

	db 2 ; object events
	object_event  3,  4, SPRITE_FISHER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, CeladonHotel3FFisherScript, -1
	object_event 13,  3, SPRITE_BELLHOP, SPRITEMOVEDATA_WANDER, 2, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CeladonHotel3FBellhopScript, -1
