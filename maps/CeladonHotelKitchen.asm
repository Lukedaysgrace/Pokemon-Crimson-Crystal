; Celadon Hotel kitchen. Inside this map SPRITE_CLERK shows as a chef and
; SPRITE_LASS as a waitress (see GetNPCSpriteData). The trash cans are good
; spots for hidden items, S.S. Anne style.

	object_const_def
	const CELADONHOTELKITCHEN_HEAD_CHEF
	const CELADONHOTELKITCHEN_CHEF_STOVE
	const CELADONHOTELKITCHEN_CHEF_SINK
	const CELADONHOTELKITCHEN_CHEF_RUNNER
	const CELADONHOTELKITCHEN_CHEF_PLATING
	const CELADONHOTELKITCHEN_WAITRESS

CeladonHotelKitchen_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CeladonHotelKitchenHeadChefScript:
	jumptextfaceplayer CeladonHotelKitchenHeadChefText

CeladonHotelKitchenChefStoveScript:
	jumptextfaceplayer CeladonHotelKitchenChefStoveText

CeladonHotelKitchenChefSinkScript:
	jumptextfaceplayer CeladonHotelKitchenChefSinkText

CeladonHotelKitchenChefRunnerScript:
	jumptextfaceplayer CeladonHotelKitchenChefRunnerText

CeladonHotelKitchenChefPlatingScript:
	jumptextfaceplayer CeladonHotelKitchenChefPlatingText

CeladonHotelKitchenWaitressScript:
	jumptextfaceplayer CeladonHotelKitchenWaitressText

CeladonHotelKitchenMenu:
	jumptext CeladonHotelKitchenMenuText

CeladonHotelKitchenPicture:
	jumptext CeladonHotelKitchenPictureText

CeladonHotelKitchenHiddenFullRestore:
	hiddenitem FULL_RESTORE, EVENT_CELADON_HOTEL_KITCHEN_HIDDEN_FULL_RESTORE

CeladonHotelKitchenHeadChefText:
	text "Bonjour! I am the"
	line "head chef."

	para "Every meal for our"
	line "guests is made"
	cont "fresh, right here!"
	done

CeladonHotelKitchenChefStoveText:
	text "ROOM 302 wants"
	line "the steak well"
	cont "done…"

	para "Hmph! Such a waste"
	line "of good beef!"
	done

CeladonHotelKitchenChefSinkText:
	text "Wash, rinse, dry…"

	para "When do I get to"
	line "do some cooking?"
	done

CeladonHotelKitchenChefRunnerText:
	text "Out of the way!"
	line "Hot soup coming"
	cont "through!"
	done

CeladonHotelKitchenChefPlatingText:
	text "Lunch for the"
	line "PENTHOUSE suite."

	para "Only the finest"
	line "ingredients!"
	done

CeladonHotelKitchenWaitressText:
	text "I carry these"
	line "trays up to every"
	cont "floor."

	para "Those stairs are"
	line "killing my feet!"
	done

CeladonHotelKitchenMenuText:
	text "TODAY'S MENU"

	para "BERRY salad"
	line "grilled MAGIKARP"
	cont "MOOMOO cream pie"
	done

CeladonHotelKitchenPictureText:
	text "A framed review:"
	line "“Best kitchen in"
	cont "CELADON CITY!”"
	done

CeladonHotelKitchen_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  7,  9, CELADON_HOTEL, 4
	warp_event  8,  9, CELADON_HOTEL, 4

	db 0 ; coord events

	db 3 ; bg events
	bg_event  5,  0, BGEVENT_READ, CeladonHotelKitchenMenu
	bg_event 10,  1, BGEVENT_READ, CeladonHotelKitchenPicture
	bg_event  7,  1, BGEVENT_ITEM, CeladonHotelKitchenHiddenFullRestore

	db 6 ; object events
	object_event  6,  1, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_ROCK, OBJECTTYPE_SCRIPT, 0, CeladonHotelKitchenHeadChefScript, -1
	object_event  1,  2, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_ROCK, OBJECTTYPE_SCRIPT, 0, CeladonHotelKitchenChefStoveScript, -1
	object_event 11,  2, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_ROCK, OBJECTTYPE_SCRIPT, 0, CeladonHotelKitchenChefSinkScript, -1
	object_event  4,  4, SPRITE_CLERK, SPRITEMOVEDATA_WALK_LEFT_RIGHT, 2, 0, -1, -1, PAL_NPC_ROCK, OBJECTTYPE_SCRIPT, 0, CeladonHotelKitchenChefRunnerScript, -1
	object_event 13,  6, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_ROCK, OBJECTTYPE_SCRIPT, 0, CeladonHotelKitchenChefPlatingScript, -1
	object_event  8,  7, SPRITE_LASS, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CeladonHotelKitchenWaitressScript, -1
