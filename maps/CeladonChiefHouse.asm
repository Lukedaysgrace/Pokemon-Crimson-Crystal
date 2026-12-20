	object_const_def
	const CELADONCHIEFHOUSE_CHIEF
	const CELADONCHIEFHOUSE_ROCKET
	const CELADONCHIEFHOUSE_SAILOR

CeladonChiefHouse_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CeladonChiefHouseChiefScript:
	jumptextfaceplayer CeladonChiefHouseChiefText

CeladonChiefHouseRocketScript:
	jumptextfaceplayer CeladonChiefHouseRocketText

CeladonChiefHouseSailorScript:
	jumptextfaceplayer CeladonChiefHouseSailorText

CeladonChiefHouseChiefText:
	text "Heh heh! Every"
	line "spin of the slots"
	cont "puts a coin in"
	cont "my pocket!"
	done

CeladonChiefHouseRocketText:
	text "CHIEF! The prizes"
	line "just arrived!"
	done

CeladonChiefHouseSailorText:
	text "That poster in"
	line "the GAME CORNER?"

	para "There's nothing"
	line "behind it!"
	done

CeladonChiefHouse_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  2,  7, CELADON_CITY, 11
	warp_event  3,  7, CELADON_CITY, 11

	db 0 ; coord events

	db 0 ; bg events

	db 3 ; object events
	object_event  4,  2, SPRITE_GRAMPS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, CeladonChiefHouseChiefScript, -1
	object_event  1,  4, SPRITE_ROCKET, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, CeladonChiefHouseRocketScript, -1
	object_event  5,  6, SPRITE_SAILOR, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, CeladonChiefHouseSailorScript, -1
