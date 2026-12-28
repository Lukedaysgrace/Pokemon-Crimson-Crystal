
	object_const_def
	const CELADONHOTELROOM201_LASS

CeladonHotelRoom201_MapScripts:
	def_scene_scripts

	def_callbacks

CeladonHotelRoom201LassScript:
	jumptextfaceplayer CeladonHotelRoom201LassText

CeladonHotelRoom201LassText:
	text "This is my first"
	line "trip away from"
	cont "home!"
	done

CeladonHotelRoom201_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  4,  7, CELADON_HOTEL_2F, 3
	warp_event  5,  7, CELADON_HOTEL_2F, 3

	def_coord_events

	def_bg_events

	def_object_events
	object_event  6,  3, SPRITE_LASS, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CeladonHotelRoom201LassScript, -1
