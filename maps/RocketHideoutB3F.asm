RocketHideoutB3F_MapScripts:
	def_scene_scripts

	def_callbacks

TrainerRocketHideoutGruntB3F:
	trainer GRUNTF, GRUNTF_CELADON_HIDEOUT_B3F, EVENT_BEAT_ROCKET_HIDEOUT_GRUNT_B3F, RocketHideoutGruntB3FSeenText, RocketHideoutGruntB3FBeatenText, 0, .Script

.Script:
	jumptextfaceplayer RocketHideoutGruntB3FAfterText

; Stepping on an arrow spins the player along Rage Blue's fixed route from that
; tile (RocketHideout3ArrowTilePlayerMovement).

RocketHideoutB3FArrow1Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB3FArrow1Movement
	end

RocketHideoutB3FArrow2Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB3FArrow2Movement
	end

RocketHideoutB3FArrow3Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB3FArrow3Movement
	end

RocketHideoutB3FArrow4Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB3FArrow4Movement
	end

RocketHideoutB3FArrow5Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB3FArrow5Movement
	end

RocketHideoutB3FArrow6Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB3FArrow6Movement
	end

RocketHideoutB3FArrow7Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB3FArrow7Movement
	end

RocketHideoutB3FArrow8Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB3FArrow8Movement
	end

RocketHideoutB3FArrow9Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB3FArrow9Movement
	end

RocketHideoutB3FArrow10Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB3FArrow10Movement
	end

RocketHideoutB3FArrow11Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB3FArrow11Movement
	end

RocketHideoutB3FArrow12Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB3FArrow12Movement
	end

RocketHideoutB3FArrow1Movement:
	spin_steps RIGHT, 4
	spin_steps UP, 4
	spin_steps RIGHT, 4
	step_end

RocketHideoutB3FArrow2Movement:
	spin_steps RIGHT, 4
	spin_steps DOWN, 4
	step_end

RocketHideoutB3FArrow3Movement:
	spin_steps LEFT, 2
	step_end

RocketHideoutB3FArrow4Movement:
	spin_steps RIGHT, 2
	spin_steps UP, 2
	spin_steps RIGHT, 4
	step_end

RocketHideoutB3FArrow5Movement:
	spin_steps UP, 3
	spin_steps RIGHT, 2
	spin_steps UP, 2
	spin_steps RIGHT, 4
	step_end

RocketHideoutB3FArrow6Movement:
	spin_steps RIGHT, 4
	step_end

RocketHideoutB3FArrow7Movement:
	spin_steps RIGHT, 2
	step_end

RocketHideoutB3FArrow8Movement:
	spin_steps UP, 2
	spin_steps RIGHT, 4
	step_end

RocketHideoutB3FArrow9Movement:
	spin_steps UP, 4
	spin_steps RIGHT, 4
	step_end

RocketHideoutB3FArrow10Movement:
	spin_steps DOWN, 4
	step_end

RocketHideoutB3FArrow11Movement:
	spin_steps UP, 2
	step_end

RocketHideoutB3FArrow12Movement:
	spin_steps UP, 1
	step_end

RocketHideoutGruntB3FSeenText:
	text "One more floor and"
	line "I'm at the tables!"

	para "You're not getting"
	line "my seat, kid!"
	done

RocketHideoutGruntB3FBeatenText:
	text "I fold!"
	done

RocketHideoutGruntB3FAfterText:
	text "There's a room on"
	line "B4F with a gate."

	para "It only opens for"
	line "someone who beats"
	cont "all 3 of us."
	done

RocketHideoutB3F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 25,  6, ROCKET_HIDEOUT_B2F, 2
	warp_event 19, 18, ROCKET_HIDEOUT_B4F, 1

	def_coord_events
	coord_event 10, 13, -1, RocketHideoutB3FArrow6Script
	coord_event 10, 19, -1, RocketHideoutB3FArrow1Script
	coord_event 11, 18, -1, RocketHideoutB3FArrow2Script
	coord_event 12, 11, -1, RocketHideoutB3FArrow3Script
	coord_event 12, 17, -1, RocketHideoutB3FArrow4Script
	coord_event 12, 20, -1, RocketHideoutB3FArrow5Script
	coord_event 13, 16, -1, RocketHideoutB3FArrow6Script
	coord_event 14, 11, -1, RocketHideoutB3FArrow7Script
	coord_event 14, 15, -1, RocketHideoutB3FArrow6Script
	coord_event 14, 17, -1, RocketHideoutB3FArrow8Script
	coord_event 14, 19, -1, RocketHideoutB3FArrow9Script
	coord_event 15, 16, -1, RocketHideoutB3FArrow7Script
	coord_event 15, 18, -1, RocketHideoutB3FArrow10Script
	coord_event 16, 13, -1, RocketHideoutB3FArrow11Script
	coord_event 17, 12, -1, RocketHideoutB3FArrow10Script
	coord_event 18, 16, -1, RocketHideoutB3FArrow12Script

	def_bg_events

	def_object_events
	object_event 20, 10, SPRITE_ROCKET_GIRL, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 1, TrainerRocketHideoutGruntB3F, -1
