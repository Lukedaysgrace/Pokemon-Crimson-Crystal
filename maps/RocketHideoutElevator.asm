RocketHideoutElevator_MapScripts:
	def_scene_scripts

	def_callbacks

; Rage Blue's lift needs the LIFT KEY; there is nobody here to drop it yet, so
; for now it runs without one. It never stops at B3F.
RocketHideoutElevatorScript:
	opentext
	elevator RocketHideoutElevatorData
	closetext
	iffalse .Done
	pause 5
	playsound SFX_ELEVATOR
	earthquake 60
	waitsfx
.Done:
	end

RocketHideoutElevatorData:
	db 3 ; floors
	elevfloor FLOOR_B1F, 3, ROCKET_HIDEOUT_B1F
	elevfloor FLOOR_B2F, 3, ROCKET_HIDEOUT_B2F
	elevfloor FLOOR_B4F, 2, ROCKET_HIDEOUT_B4F
	db -1 ; end

RocketHideoutElevator_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  2,  1, ROCKET_HIDEOUT_B1F, -1
	warp_event  3,  1, ROCKET_HIDEOUT_B1F, -1

	def_coord_events

	def_bg_events
	bg_event  1,  1, BGEVENT_READ, RocketHideoutElevatorScript

	def_object_events
