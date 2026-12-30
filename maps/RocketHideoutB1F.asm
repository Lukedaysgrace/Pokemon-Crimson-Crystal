RocketHideoutB1F_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_TILES, .LiftDoor

; As in Rage Blue, the door to the lift is shut until this floor's grunt is beaten.
.LiftDoor:
	checkevent EVENT_BEAT_ROCKET_HIDEOUT_GRUNT_B1F
	iftrue .Open
	changeblock 24, 16, $54 ; locked door
.Open:
	return

TrainerRocketHideoutGruntB1F:
	trainer GRUNTM, GRUNTM_CELADON_HIDEOUT_B1F, EVENT_BEAT_ROCKET_HIDEOUT_GRUNT_B1F, RocketHideoutGruntB1FSeenText, RocketHideoutGruntB1FBeatenText, 0, .Script

.Script:
	opentext
	writetext RocketHideoutGruntB1FAfterText
	waitbutton
	closetext
	checkjustbattled
	iffalse .Done
	playsound SFX_ENTER_DOOR
	changeblock 24, 16, $0e ; floor
	reloadmappart
	waitsfx
.Done:
	end

RocketHideoutB1FLiftDoor:
	checkevent EVENT_BEAT_ROCKET_HIDEOUT_GRUNT_B1F
	iftrue .Open
	jumptext RocketHideoutB1FLiftDoorText
.Open:
	end

RocketHideoutGruntB1FSeenText:
	text "Hold it! It's card"
	line "night downstairs."

	para "ROCKETS only, and"
	line "I'm on my way!"
	done

RocketHideoutGruntB1FBeatenText:
	text "There goes my"
	line "lucky streak…"
	done

RocketHideoutGruntB1FAfterText:
	text "Fine! I've opened"
	line "the lift's gate."

	para "It won't run with-"
	line "out the LIFT KEY,"

	para "and I'm not the"
	line "one who has it."
	done

RocketHideoutB1FLiftDoorText:
	text "It's locked tight."

	para "The GRUNT by the"
	line "stairs shut it."
	done

RocketHideoutB1F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 23,  2, ROCKET_HIDEOUT_B2F, 1
	warp_event 21,  2, CELADON_GAME_CORNER, 3
	warp_event 24, 19, ROCKET_HIDEOUT_ELEVATOR, 1
	warp_event 21, 24, ROCKET_HIDEOUT_B2F, 3
	warp_event 25, 19, ROCKET_HIDEOUT_ELEVATOR, 2

	def_coord_events

	def_bg_events
	bg_event 24, 16, BGEVENT_READ, RocketHideoutB1FLiftDoor
	bg_event 25, 16, BGEVENT_READ, RocketHideoutB1FLiftDoor

	def_object_events
	object_event 22,  3, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_TRAINER, 1, TrainerRocketHideoutGruntB1F, -1
