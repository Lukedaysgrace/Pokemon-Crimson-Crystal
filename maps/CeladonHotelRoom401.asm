
	object_const_def
	const CELADONHOTELROOM401_TEACHER

CeladonHotelRoom401_MapScripts:
	def_scene_scripts

	def_callbacks

CeladonHotelRoom401TeacherScript:
	jumptextfaceplayer CeladonHotelRoom401TeacherText

CeladonHotelRoom401HiddenMaxRevive:
	hiddenitem MAX_REVIVE, EVENT_CELADON_HOTEL_ROOM_401_HIDDEN_MAX_REVIVE

CeladonHotelRoom401TeacherText:
	text "The view of the"
	line "city from up here"
	cont "is lovely!"
	done

CeladonHotelRoom401_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  3,  7, CELADON_HOTEL_4F, 2
	warp_event  4,  7, CELADON_HOTEL_4F, 2

	def_coord_events

	def_bg_events
	bg_event 11,  1, BGEVENT_ITEM, CeladonHotelRoom401HiddenMaxRevive

	def_object_events
	object_event  4,  3, SPRITE_TEACHER, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CeladonHotelRoom401TeacherScript, -1
