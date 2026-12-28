
	object_const_def
	const CELADONHOTELROOM303_SCIENTIST

CeladonHotelRoom303_MapScripts:
	def_scene_scripts

	def_callbacks

TrainerScientistHollis:
	trainer SCIENTIST, SCIENTIST_HOLLIS, EVENT_BEAT_SCIENTIST_HOLLIS, ScientistHollisSeenText, ScientistHollisBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext ScientistHollisAfterBattleText
	waitbutton
	closetext
	end

ScientistHollisSeenText:
	text "I'm presenting a"
	line "paper at a"
	cont "conference here"
	cont "tomorrow!"

	para "All that stomping"
	line "around… I'll just"
	cont "have to make you"
	cont "be quiet!"
	done

ScientistHollisBeatenText:
	text "My hypothesis…"
	line "disproven!"
	done

ScientistHollisAfterBattleText:
	text "I suppose I can"
	line "use this battle as"
	cont "data for my talk."

	para "Now please keep it"
	line "down!"
	done

CeladonHotelRoom303_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  6,  7, CELADON_HOTEL_3F, 5
	warp_event  7,  7, CELADON_HOTEL_3F, 5

	def_coord_events

	def_bg_events

	def_object_events
	object_event  7,  3, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerScientistHollis, -1
