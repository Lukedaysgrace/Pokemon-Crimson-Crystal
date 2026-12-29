RocketHideoutB1F_MapScripts:
	def_scene_scripts

	def_callbacks

; The door at 24, 16 is open (floor block $0e). Rage Blue keeps it shut with
; changeblock 24, 16, $54 until the grunt beside it is beaten.

RocketHideoutB1F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 23,  2, ROCKET_HIDEOUT_B2F, 1
	warp_event 21,  2, CELADON_GAME_CORNER, 3
	warp_event 24, 19, ROCKET_HIDEOUT_ELEVATOR, 1
	warp_event 21, 24, ROCKET_HIDEOUT_B2F, 4
	warp_event 25, 19, ROCKET_HIDEOUT_ELEVATOR, 2

	def_coord_events

	def_bg_events

	def_object_events
