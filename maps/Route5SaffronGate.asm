	object_const_def ; object_event constants
	const ROUTE5SAFFRONGATE_OFFICER

Route5SaffronGate_MapScripts:
	def_scene_scripts

	def_callbacks

Route5SaffronGateOfficerScript:
	faceplayer
	farscall SaffronGateGuardDrinkScript
	end

Route5SaffronGate_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  4,  0, ROUTE_5, 2
	warp_event  5,  0, ROUTE_5, 3
	warp_event  4,  7, SAFFRON_CITY, 9
	warp_event  5,  7, SAFFRON_CITY, 9

	def_coord_events
; Cover the full corridor: a player can approach the carpet from either side.
	coord_event 2, 5, -1, Route5SaffronGateDrinkCheck
	coord_event 3, 5, -1, Route5SaffronGateDrinkCheck
	coord_event 4, 5, -1, Route5SaffronGateDrinkCheck
	coord_event 5, 5, -1, Route5SaffronGateDrinkCheck
	coord_event 6, 5, -1, Route5SaffronGateDrinkCheck
	coord_event 7, 5, -1, Route5SaffronGateDrinkCheck

	def_bg_events

	def_object_events
	object_event  0,  4, SPRITE_OFFICER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, Route5SaffronGateOfficerScript, -1

Route5SaffronGateDrinkCheck:
	checkevent EVENT_GAVE_SAFFRON_GUARDS_DRINK
	iftrue .Ready
	turnobject PLAYER, LEFT
	farscall SaffronGateGuardDrinkScript
	iftrue .Ready
	applymovement PLAYER, Route5SaffronGateReturnMovement
.Ready:
	end

Route5SaffronGateReturnMovement:
	step UP
	step_end
