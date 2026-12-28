
	object_const_def
	const CELADONHOTELROOM203_TWIN

CeladonHotelRoom203_MapScripts:
	def_scene_scripts

	def_callbacks

CeladonHotelRoom203TwinScript:
	jumptextfaceplayer CeladonHotelRoom203TwinText

CeladonHotelRoom203TwinText:
	text "Mom said I can"
	line "jump on the bed"
	cont "if nobody sees!"
	done

CeladonHotelRoom203_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  2,  7, CELADON_HOTEL_2F, 5
	warp_event  3,  7, CELADON_HOTEL_2F, 5

	def_coord_events

	def_bg_events

	def_object_events
	object_event  3,  3, SPRITE_TWIN, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CeladonHotelRoom203TwinScript, -1
