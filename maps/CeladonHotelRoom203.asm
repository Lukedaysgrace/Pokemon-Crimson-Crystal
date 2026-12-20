; Guests are placeholders: swap any of them for trainers, and the trash cans,
; bins, bookshelves and dressers make good hidden item spots.

	object_const_def
	const CELADONHOTELROOM203_TWIN

CeladonHotelRoom203_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CeladonHotelRoom203TwinScript:
	jumptextfaceplayer CeladonHotelRoom203TwinText

CeladonHotelRoom203TwinText:
	text "Mom said I can"
	line "jump on the bed"
	cont "if nobody sees!"
	done

CeladonHotelRoom203_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  2,  7, CELADON_HOTEL_2F, 5
	warp_event  3,  7, CELADON_HOTEL_2F, 5

	db 0 ; coord events

	db 0 ; bg events

	db 1 ; object events
	object_event  3,  3, SPRITE_TWIN, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CeladonHotelRoom203TwinScript, -1
