; Guests are placeholders: swap any of them for trainers, and the trash cans,
; bins, bookshelves and dressers make good hidden item spots.

	object_const_def
	const CELADONHOTELROOM201_LASS

CeladonHotelRoom201_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CeladonHotelRoom201LassScript:
	jumptextfaceplayer CeladonHotelRoom201LassText

CeladonHotelRoom201LassText:
	text "This is my first"
	line "trip away from"
	cont "home!"
	done

CeladonHotelRoom201_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  4,  7, CELADON_HOTEL_2F, 3
	warp_event  5,  7, CELADON_HOTEL_2F, 3

	db 0 ; coord events

	db 0 ; bg events

	db 1 ; object events
	object_event  6,  3, SPRITE_LASS, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CeladonHotelRoom201LassScript, -1
