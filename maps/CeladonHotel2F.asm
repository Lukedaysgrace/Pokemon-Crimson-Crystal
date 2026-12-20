; Guests are placeholders: swap any of them for trainers, and the trash cans,
; bins, bookshelves and dressers make good hidden item spots.

	object_const_def
	const CELADONHOTEL2F_YOUNGSTER

CeladonHotel2F_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CeladonHotel2FPlaque1:
	jumptext CeladonHotel2FPlaque1Text

CeladonHotel2FPlaque2:
	jumptext CeladonHotel2FPlaque2Text

CeladonHotel2FPlaque3:
	jumptext CeladonHotel2FPlaque3Text

CeladonHotel2FYoungsterScript:
	jumptextfaceplayer CeladonHotel2FYoungsterText

CeladonHotel2FPlaque1Text:
	text "ROOM 201"
	done

CeladonHotel2FPlaque2Text:
	text "ROOM 202"
	done

CeladonHotel2FPlaque3Text:
	text "ROOM 203"
	done

CeladonHotel2FYoungsterText:
	text "I'm the bellhop!"
	line "Need a hand with"
	cont "your bags?"
	done

CeladonHotel2F_MapEvents:
	db 0, 0 ; filler

	db 5 ; warp events
	warp_event 18,  0, CELADON_HOTEL, 3
	warp_event 16,  0, CELADON_HOTEL_3F, 1
	warp_event  3,  0, CELADON_HOTEL_ROOM_201, 1
	warp_event  7,  0, CELADON_HOTEL_ROOM_202, 1
	warp_event 11,  0, CELADON_HOTEL_ROOM_203, 1

	db 0 ; coord events

	db 3 ; bg events
	bg_event  2,  0, BGEVENT_READ, CeladonHotel2FPlaque1
	bg_event  6,  0, BGEVENT_READ, CeladonHotel2FPlaque2
	bg_event 10,  0, BGEVENT_READ, CeladonHotel2FPlaque3

	db 1 ; object events
	object_event  8,  3, SPRITE_YOUNGSTER, SPRITEMOVEDATA_WALK_LEFT_RIGHT, 2, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CeladonHotel2FYoungsterScript, -1
