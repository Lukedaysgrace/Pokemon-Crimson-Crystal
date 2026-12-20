; Guests are placeholders: swap any of them for trainers, and the trash cans,
; bins, bookshelves and dressers make good hidden item spots.

	object_const_def
	const CELADONHOTELROOM202_POKEFAN_M

CeladonHotelRoom202_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CeladonHotelRoom202PokefanMScript:
	jumptextfaceplayer CeladonHotelRoom202PokefanMText

CeladonHotelRoom202Bin:
	jumptext CeladonHotelRoom202BinText

CeladonHotelRoom202PokefanMText:
	text "Two beds, one"
	line "of me. My brother"
	cont "missed his train!"
	done

CeladonHotelRoom202BinText:
	text "A # BALL-shaped"
	line "bin. Nothing in"
	cont "this one."
	done

CeladonHotelRoom202_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  5,  7, CELADON_HOTEL_2F, 4
	warp_event  6,  7, CELADON_HOTEL_2F, 4

	db 0 ; coord events

	db 1 ; bg events
	bg_event 11,  1, BGEVENT_READ, CeladonHotelRoom202Bin

	db 1 ; object events
	object_event  9,  3, SPRITE_POKEFAN_M, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, CeladonHotelRoom202PokefanMScript, -1
