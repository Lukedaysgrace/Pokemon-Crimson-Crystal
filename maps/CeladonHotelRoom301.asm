; Guests are placeholders: swap any of them for trainers, and the trash cans,
; bins, bookshelves and dressers make good hidden item spots.

	object_const_def
	const CELADONHOTELROOM301_COOLTRAINER_F

CeladonHotelRoom301_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CeladonHotelRoom301CooltrainerFScript:
	jumptextfaceplayer CeladonHotelRoom301CooltrainerFText

CeladonHotelRoom301CooltrainerFText:
	text "I'm in town to"
	line "challenge ERIKA."
	cont "I need my rest!"
	done

CeladonHotelRoom301_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  5,  7, CELADON_HOTEL_3F, 3
	warp_event  6,  7, CELADON_HOTEL_3F, 3

	db 0 ; coord events

	db 0 ; bg events

	db 1 ; object events
	object_event  8,  2, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, CeladonHotelRoom301CooltrainerFScript, -1
