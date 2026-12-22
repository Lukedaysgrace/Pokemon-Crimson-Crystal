	object_const_def
	const CELADONHOTEL_RECEPTIONIST
	const CELADONHOTEL_BEAUTY
	const CELADONHOTEL_SUPER_NERD
	const CELADONHOTEL_BELLHOP

CeladonHotel_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CeladonHotelReceptionistScript:
	jumptextfaceplayer CeladonHotelReceptionistText

CeladonHotelBeautyScript:
	jumptextfaceplayer CeladonHotelBeautyText

CeladonHotelSuperNerdScript:
	jumptextfaceplayer CeladonHotelSuperNerdText

CeladonHotelBellhopScript:
	jumptextfaceplayer CeladonHotelBellhopText

CeladonHotelSign:
	jumptext CeladonHotelSignText

CeladonHotelPicture:
	jumptext CeladonHotelPictureText

CeladonHotelShelf:
	jumptext CeladonHotelShelfText

CeladonHotelKitchenSign:
	jumptext CeladonHotelKitchenSignText

CeladonHotelReceptionistText:
	text "Welcome to the"
	line "CELADON HOTEL!"

	para "I'm afraid every"
	line "room is taken."
	done

CeladonHotelBeautyText:
	text "My boyfriend and"
	line "I came here on"
	cont "vacation."

	para "I brought my"
	line "brother along,"
	cont "too!"
	done

CeladonHotelSuperNerdText:
	text "I thought it was"
	line "just the two of"
	cont "us…"
	done

CeladonHotelBellhopText:
	text "Welcome to the"
	line "CELADON HOTEL!"

	para "Oh, no luggage?"
	line "Then I'll just"
	cont "keep looking busy."
	done

CeladonHotelSignText:
	text "CELADON HOTEL"

	para "Guest rooms are"
	line "on floors 2F-4F."
	done

CeladonHotelPictureText:
	text "It's a painting of"
	line "CELADON CITY at"
	cont "sunset."
	done

CeladonHotelShelfText:
	text "Souvenir pennants"
	line "and post cards"
	cont "of CELADON CITY."
	done

CeladonHotelKitchenSignText:
	text "KITCHEN"
	line "STAFF ONLY"
	done

CeladonHotel_MapEvents:
	db 0, 0 ; filler

	db 4 ; warp events
	warp_event  9,  9, CELADON_CITY, 12
	warp_event 10,  9, CELADON_CITY, 13
	warp_event 18,  0, CELADON_HOTEL_2F, 1
	warp_event  4,  0, CELADON_HOTEL_KITCHEN, 1

	db 0 ; coord events

	db 5 ; bg events
	; These hang behind the front desk, so they are read across the counter.
	bg_event 10,  2, BGEVENT_READ, CeladonHotelSign
	bg_event  8,  2, BGEVENT_READ, CeladonHotelPicture
	bg_event  1,  0, BGEVENT_READ, CeladonHotelShelf
	bg_event  2,  0, BGEVENT_READ, CeladonHotelShelf
	bg_event  3,  0, BGEVENT_READ, CeladonHotelKitchenSign

	db 4 ; object events
	object_event  9,  1, SPRITE_RECEPTIONIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CeladonHotelReceptionistScript, -1
	object_event  3,  7, SPRITE_BUENA, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, CeladonHotelBeautyScript, -1
	object_event 15,  7, SPRITE_SUPER_NERD, SPRITEMOVEDATA_WALK_LEFT_RIGHT, 2, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, CeladonHotelSuperNerdScript, -1
	object_event 12,  6, SPRITE_BELLHOP, SPRITEMOVEDATA_WANDER, 2, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CeladonHotelBellhopScript, -1
