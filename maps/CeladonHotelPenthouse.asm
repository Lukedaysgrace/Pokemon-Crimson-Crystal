; Guests are placeholders: swap any of them for trainers, and the trash cans,
; bins, bookshelves and dressers make good hidden item spots.

	object_const_def
	const CELADONHOTELPENTHOUSE_GENTLEMAN

CeladonHotelPenthouse_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CeladonHotelPenthouseGentlemanScript:
	jumptextfaceplayer CeladonHotelPenthouseGentlemanText

CeladonHotelPenthouseGentlemanText:
	text "Hm? Who let you"
	line "into my suite?"
	done

CeladonHotelPenthouse_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  7,  9, CELADON_HOTEL_4F, 3
	warp_event  8,  9, CELADON_HOTEL_4F, 4

	db 0 ; coord events

	db 0 ; bg events

	db 1 ; object events
	object_event  9,  6, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, CeladonHotelPenthouseGentlemanScript, -1
