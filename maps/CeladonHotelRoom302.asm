; Guests are placeholders: swap any of them for trainers, and the trash cans,
; bins, bookshelves and dressers make good hidden item spots.

	object_const_def
	const CELADONHOTELROOM302_ROCKER

CeladonHotelRoom302_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CeladonHotelRoom302RockerScript:
	jumptextfaceplayer CeladonHotelRoom302RockerText

CeladonHotelRoom302RockerText:
	text "Our band's on"
	line "tour!"

	para "The rest of 'em"
	line "are at the GAME"
	cont "CORNER again…"
	done

CeladonHotelRoom302_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  3,  7, CELADON_HOTEL_3F, 4
	warp_event  4,  7, CELADON_HOTEL_3F, 4

	db 0 ; coord events

	db 0 ; bg events

	db 1 ; object events
	object_event 10,  3, SPRITE_ROCKER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, CeladonHotelRoom302RockerScript, -1
