; Guests are placeholders: swap any of them for trainers, and the trash cans,
; bins, bookshelves and dressers make good hidden item spots.

	object_const_def
	const CELADONHOTELROOM303_SCIENTIST

CeladonHotelRoom303_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CeladonHotelRoom303ScientistScript:
	jumptextfaceplayer CeladonHotelRoom303ScientistText

CeladonHotelRoom303ScientistText:
	text "I'm presenting a"
	line "paper at a"
	cont "conference here"

	para "tomorrow. Please"
	line "keep it down!"
	done

CeladonHotelRoom303_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  6,  7, CELADON_HOTEL_3F, 5
	warp_event  7,  7, CELADON_HOTEL_3F, 5

	db 0 ; coord events

	db 0 ; bg events

	db 1 ; object events
	object_event  7,  3, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, CeladonHotelRoom303ScientistScript, -1
