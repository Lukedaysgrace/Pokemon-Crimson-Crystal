	object_const_def
	const ROCKETHIDEOUTB2F_ROCKET
	const ROCKETHIDEOUTB2F_LIFT_KEY

RocketHideoutB2F_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_OBJECTS, .LiftKey

.LiftKey:
	checkevent EVENT_GOT_LIFT_KEY
	iftrue .Hide
	checkevent EVENT_BEAT_ROCKET_HIDEOUT_GRUNT_B2F
	iftrue .Done
.Hide:
	setevent EVENT_ROCKET_HIDEOUT_B2F_LIFT_KEY_HIDDEN
.Done:
	return

TrainerRocketHideoutGruntB2F:
	trainer GRUNTM, GRUNTM_CELADON_HIDEOUT_B2F, EVENT_BEAT_ROCKET_HIDEOUT_GRUNT_B2F, RocketHideoutGruntB2FSeenText, RocketHideoutGruntB2FBeatenText, 0, .Script

.Script:
	checkjustbattled
	iftrue .DropsKey
	checkevent EVENT_GOT_LIFT_KEY
	iftrue .KeyGone
	jumptextfaceplayer RocketHideoutGruntB2FDroppedKeyText

.KeyGone:
	jumptextfaceplayer RocketHideoutGruntB2FAfterText

.DropsKey:
	playsound SFX_TACKLE
	appear ROCKETHIDEOUTB2F_LIFT_KEY
	waitsfx
	opentext
	writetext RocketHideoutGruntB2FDroppedKeyText
	waitbutton
	closetext
	end

RocketHideoutB2FLiftKey:
	opentext
	verbosegiveitem LIFT_KEY
	iffalse .NoRoom
	setevent EVENT_GOT_LIFT_KEY
	closetext
	disappear ROCKETHIDEOUTB2F_LIFT_KEY
	end

.NoRoom:
	closetext
	end

; Stepping on an arrow spins the player along Rage Blue's fixed route from that
; tile (RocketHideout2ArrowTilePlayerMovement).

RocketHideoutB2FArrow1Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow1Movement
	end

RocketHideoutB2FArrow2Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow2Movement
	end

RocketHideoutB2FArrow3Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow3Movement
	end

RocketHideoutB2FArrow4Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow4Movement
	end

RocketHideoutB2FArrow5Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow5Movement
	end

RocketHideoutB2FArrow6Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow6Movement
	end

RocketHideoutB2FArrow7Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow7Movement
	end

RocketHideoutB2FArrow8Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow8Movement
	end

RocketHideoutB2FArrow9Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow9Movement
	end

RocketHideoutB2FArrow10Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow10Movement
	end

RocketHideoutB2FArrow11Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow11Movement
	end

RocketHideoutB2FArrow12Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow12Movement
	end

RocketHideoutB2FArrow13Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow13Movement
	end

RocketHideoutB2FArrow14Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow14Movement
	end

RocketHideoutB2FArrow15Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow15Movement
	end

RocketHideoutB2FArrow16Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow16Movement
	end

RocketHideoutB2FArrow17Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow17Movement
	end

RocketHideoutB2FArrow18Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow18Movement
	end

RocketHideoutB2FArrow19Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow19Movement
	end

RocketHideoutB2FArrow20Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow20Movement
	end

RocketHideoutB2FArrow21Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow21Movement
	end

RocketHideoutB2FArrow22Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow22Movement
	end

RocketHideoutB2FArrow23Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow23Movement
	end

RocketHideoutB2FArrow24Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow24Movement
	end

RocketHideoutB2FArrow25Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow25Movement
	end

RocketHideoutB2FArrow26Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow26Movement
	end

RocketHideoutB2FArrow27Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow27Movement
	end

RocketHideoutB2FArrow28Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow28Movement
	end

RocketHideoutB2FArrow29Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow29Movement
	end

RocketHideoutB2FArrow30Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow30Movement
	end

RocketHideoutB2FArrow31Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow31Movement
	end

RocketHideoutB2FArrow32Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow32Movement
	end

RocketHideoutB2FArrow33Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow33Movement
	end

RocketHideoutB2FArrow34Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow34Movement
	end

RocketHideoutB2FArrow35Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow35Movement
	end

RocketHideoutB2FArrow36Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow36Movement
	end

RocketHideoutB2FArrow1Movement:
	spin_steps LEFT, 2
	step_end

RocketHideoutB2FArrow2Movement:
	spin_steps RIGHT, 4
	step_end

RocketHideoutB2FArrow3Movement:
	spin_steps RIGHT, 4
	spin_steps UP, 4
	step_end

RocketHideoutB2FArrow4Movement:
	spin_steps UP, 1
	spin_steps RIGHT, 4
	spin_steps UP, 4
	step_end

RocketHideoutB2FArrow5Movement:
	spin_steps UP, 3
	spin_steps LEFT, 2
	step_end

RocketHideoutB2FArrow6Movement:
	spin_steps RIGHT, 4
	spin_steps DOWN, 2
	step_end

RocketHideoutB2FArrow7Movement:
	spin_steps UP, 2
	step_end

RocketHideoutB2FArrow8Movement:
	spin_steps UP, 4
	step_end

RocketHideoutB2FArrow9Movement:
	spin_steps LEFT, 6
	step_end

RocketHideoutB2FArrow10Movement:
	spin_steps UP, 1
	step_end

RocketHideoutB2FArrow11Movement:
	spin_steps UP, 4
	spin_steps LEFT, 6
	step_end

RocketHideoutB2FArrow12Movement:
	spin_steps DOWN, 2
	step_end

RocketHideoutB2FArrow13Movement:
	spin_steps LEFT, 8
	step_end

RocketHideoutB2FArrow14Movement:
	spin_steps UP, 1
	spin_steps LEFT, 8
	step_end

RocketHideoutB2FArrow15Movement:
	spin_steps UP, 6
	spin_steps LEFT, 8
	step_end

RocketHideoutB2FArrow16Movement:
	spin_steps RIGHT, 4
	spin_steps UP, 2
	step_end

RocketHideoutB2FArrow17Movement:
	spin_steps UP, 2
	spin_steps RIGHT, 4
	spin_steps UP, 2
	step_end

RocketHideoutB2FArrow18Movement:
	spin_steps DOWN, 2
	spin_steps RIGHT, 4
	spin_steps DOWN, 2
	step_end

RocketHideoutB2FArrow19Movement:
	spin_steps RIGHT, 4
	spin_steps DOWN, 2
	step_end

RocketHideoutB2FArrow20Movement:
	spin_steps LEFT, 10
	step_end

RocketHideoutB2FArrow21Movement:
	spin_steps UP, 2
	spin_steps LEFT, 10
	step_end

RocketHideoutB2FArrow22Movement:
	spin_steps UP, 4
	spin_steps LEFT, 10
	step_end

RocketHideoutB2FArrow23Movement:
	spin_steps RIGHT, 2
	spin_steps UP, 2
	step_end

RocketHideoutB2FArrow24Movement:
	spin_steps DOWN, 2
	spin_steps RIGHT, 1
	step_end

RocketHideoutB2FArrow25Movement:
	spin_steps RIGHT, 1
	step_end

RocketHideoutB2FArrow26Movement:
	spin_steps RIGHT, 2
	spin_steps DOWN, 2
	step_end

RocketHideoutB2FArrow27Movement:
	spin_steps LEFT, 2
	spin_steps DOWN, 2
	step_end

RocketHideoutB2FArrow28Movement:
	spin_steps LEFT, 3
	spin_steps UP, 2
	spin_steps RIGHT, 4
	spin_steps UP, 2
	step_end

RocketHideoutB2FArrow29Movement:
	spin_steps LEFT, 4
	spin_steps DOWN, 2
	step_end

RocketHideoutB2FArrow30Movement:
	spin_steps LEFT, 5
	spin_steps UP, 4
	spin_steps LEFT, 6
	step_end

RocketHideoutB2FArrow31Movement:
	spin_steps UP, 2
	step_end

RocketHideoutB2FArrow32Movement:
	spin_steps UP, 1
	step_end

RocketHideoutB2FArrow33Movement:
	spin_steps UP, 3
	step_end

RocketHideoutB2FArrow34Movement:
	spin_steps UP, 5
	step_end

RocketHideoutB2FArrow35Movement:
	spin_steps LEFT, 4
	spin_steps DOWN, 2
	spin_steps RIGHT, 1
	step_end

RocketHideoutB2FArrow36Movement:
	spin_steps LEFT, 5
	spin_steps UP, 2
	spin_steps LEFT, 10
	step_end

RocketHideoutGruntB2FSeenText:
	text "I've got the LIFT"
	line "KEY, so I'm never"
	cont "late for cards."

	para "Until you showed"
	line "up, that is!"
	done

RocketHideoutGruntB2FBeatenText:
	text "I should've taken"
	line "the lift!"
	done

RocketHideoutGruntB2FDroppedKeyText:
	text "Oh no! I dropped"
	line "the LIFT KEY!"
	done

RocketHideoutGruntB2FAfterText:
	text "Now I have to walk"
	line "down like everyone"
	cont "else…"
	done

RocketHideoutB2F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 27,  8, ROCKET_HIDEOUT_B1F, 1
	warp_event 21,  8, ROCKET_HIDEOUT_B3F, 1
	warp_event 24, 19, ROCKET_HIDEOUT_ELEVATOR, 1
	warp_event 21, 22, ROCKET_HIDEOUT_B1F, 4
	warp_event 25, 19, ROCKET_HIDEOUT_ELEVATOR, 2

	def_coord_events
	coord_event  4,  9, -1, RocketHideoutB2FArrow1Script
	coord_event  4, 11, -1, RocketHideoutB2FArrow2Script
	coord_event  4, 15, -1, RocketHideoutB2FArrow3Script
	coord_event  4, 16, -1, RocketHideoutB2FArrow4Script
	coord_event  4, 19, -1, RocketHideoutB2FArrow1Script
	coord_event  4, 22, -1, RocketHideoutB2FArrow5Script
	coord_event  5, 14, -1, RocketHideoutB2FArrow6Script
	coord_event  6, 22, -1, RocketHideoutB2FArrow7Script
	coord_event  6, 24, -1, RocketHideoutB2FArrow8Script
	coord_event  8,  9, -1, RocketHideoutB2FArrow9Script
	coord_event  8, 12, -1, RocketHideoutB2FArrow10Script
	coord_event  8, 15, -1, RocketHideoutB2FArrow8Script
	coord_event  8, 19, -1, RocketHideoutB2FArrow9Script
	coord_event  8, 23, -1, RocketHideoutB2FArrow11Script
	coord_event  9, 14, -1, RocketHideoutB2FArrow12Script
	coord_event  9, 22, -1, RocketHideoutB2FArrow12Script
	coord_event 10,  9, -1, RocketHideoutB2FArrow13Script
	coord_event 10, 10, -1, RocketHideoutB2FArrow14Script
	coord_event 10, 15, -1, RocketHideoutB2FArrow15Script
	coord_event 10, 17, -1, RocketHideoutB2FArrow16Script
	coord_event 10, 19, -1, RocketHideoutB2FArrow17Script
	coord_event 10, 25, -1, RocketHideoutB2FArrow2Script
	coord_event 11, 14, -1, RocketHideoutB2FArrow18Script
	coord_event 11, 16, -1, RocketHideoutB2FArrow19Script
	coord_event 11, 18, -1, RocketHideoutB2FArrow12Script
	coord_event 12,  9, -1, RocketHideoutB2FArrow20Script
	coord_event 12, 11, -1, RocketHideoutB2FArrow21Script
	coord_event 12, 13, -1, RocketHideoutB2FArrow22Script
	coord_event 12, 17, -1, RocketHideoutB2FArrow23Script
	coord_event 13, 10, -1, RocketHideoutB2FArrow24Script
	coord_event 13, 12, -1, RocketHideoutB2FArrow25Script
	coord_event 13, 16, -1, RocketHideoutB2FArrow26Script
	coord_event 13, 18, -1, RocketHideoutB2FArrow27Script
	coord_event 13, 19, -1, RocketHideoutB2FArrow28Script
	coord_event 13, 22, -1, RocketHideoutB2FArrow29Script
	coord_event 13, 23, -1, RocketHideoutB2FArrow30Script
	coord_event 14, 17, -1, RocketHideoutB2FArrow31Script
	coord_event 15, 16, -1, RocketHideoutB2FArrow12Script
	coord_event 16, 14, -1, RocketHideoutB2FArrow32Script
	coord_event 16, 16, -1, RocketHideoutB2FArrow33Script
	coord_event 16, 18, -1, RocketHideoutB2FArrow34Script
	coord_event 17, 10, -1, RocketHideoutB2FArrow35Script
	coord_event 17, 11, -1, RocketHideoutB2FArrow36Script

	def_bg_events

	def_object_events
	object_event 24, 15, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, 0, OBJECTTYPE_TRAINER, 1, TrainerRocketHideoutGruntB2F, -1
	object_event 23, 15, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, RocketHideoutB2FLiftKey, EVENT_ROCKET_HIDEOUT_B2F_LIFT_KEY_HIDDEN
