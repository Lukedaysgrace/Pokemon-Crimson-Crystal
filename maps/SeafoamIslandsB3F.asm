	object_const_def ; object_event constants
	const SEAFOAMISLANDSB3F_BOULDER1
	const SEAFOAMISLANDSB3F_BOULDER2
	const SEAFOAMISLANDSB3F_BOULDER3
	const SEAFOAMISLANDSB3F_BOULDER4
	const SEAFOAMISLANDSB3F_DAM1
	const SEAFOAMISLANDSB3F_DAM2
	const SEAFOAMISLANDSB3F_POKE_BALL1
	const SEAFOAMISLANDSB3F_POKE_BALL2

SeafoamIslandsB3F_MapScripts:
	db 0 ; scene scripts

	db 3 ; callbacks
	callback MAPCALLBACK_TILES, .Currents
	callback MAPCALLBACK_OBJECTS, .Dam
	callback MAPCALLBACK_CMDQUEUE, .SetUpStoneTable

.Currents:
; The stream sweeps surfers down the falls to B4F until both boulders from
; B2F have landed in it.
	checkevent EVENT_SEAFOAM_B2F_BOULDER_1_FELL
	iffalse .done
	checkevent EVENT_SEAFOAM_B2F_BOULDER_2_FELL
	iffalse .done
INCLUDE "maps/seafoam/B3F_calm_water.asm"
.done
	return

.Dam:
	checkevent EVENT_SEAFOAM_B2F_BOULDER_1_FELL
	iftrue .Show1
	disappear SEAFOAMISLANDSB3F_DAM1
	sjump .Check2
.Show1:
	appear SEAFOAMISLANDSB3F_DAM1
.Check2:
	checkevent EVENT_SEAFOAM_B2F_BOULDER_2_FELL
	iftrue .Show2
	disappear SEAFOAMISLANDSB3F_DAM2
	return
.Show2:
	appear SEAFOAMISLANDSB3F_DAM2
	return

.SetUpStoneTable:
	writecmdqueue .CommandQueue
	return

.CommandQueue:
	cmdqueue CMDQUEUE_STONETABLE, .StoneTable ; check if any stones are sitting on a warp

.StoneTable:
	stonetable 8, SEAFOAMISLANDSB3F_BOULDER1, .Hole1Boulder1
	stonetable 8, SEAFOAMISLANDSB3F_BOULDER2, .Hole1Boulder2
	stonetable 8, SEAFOAMISLANDSB3F_BOULDER3, .Hole1Boulder3
	stonetable 8, SEAFOAMISLANDSB3F_BOULDER4, .Hole1Boulder4
	stonetable 9, SEAFOAMISLANDSB3F_BOULDER1, .Hole2Boulder1
	stonetable 9, SEAFOAMISLANDSB3F_BOULDER2, .Hole2Boulder2
	stonetable 9, SEAFOAMISLANDSB3F_BOULDER3, .Hole2Boulder3
	stonetable 9, SEAFOAMISLANDSB3F_BOULDER4, .Hole2Boulder4
	db -1 ; end

.Hole1Boulder1:
	disappear SEAFOAMISLANDSB3F_BOULDER1
	sjump .Hole1
.Hole1Boulder2:
	disappear SEAFOAMISLANDSB3F_BOULDER2
	sjump .Hole1
.Hole1Boulder3:
	disappear SEAFOAMISLANDSB3F_BOULDER3
	sjump .Hole1
.Hole1Boulder4:
	disappear SEAFOAMISLANDSB3F_BOULDER4
.Hole1:
	setevent EVENT_SEAFOAM_B3F_HOLE_1_FILLED
	sjump SeafoamIslandsBoulderFellScript

.Hole2Boulder1:
	disappear SEAFOAMISLANDSB3F_BOULDER1
	sjump .Hole2
.Hole2Boulder2:
	disappear SEAFOAMISLANDSB3F_BOULDER2
	sjump .Hole2
.Hole2Boulder3:
	disappear SEAFOAMISLANDSB3F_BOULDER3
	sjump .Hole2
.Hole2Boulder4:
	disappear SEAFOAMISLANDSB3F_BOULDER4
.Hole2:
	setevent EVENT_SEAFOAM_B3F_HOLE_2_FILLED
	sjump SeafoamIslandsBoulderFellScript

SeafoamIslandsB3FFallsLeftScript:
	warp SEAFOAM_ISLANDS_B4F, 20, 16
	end

SeafoamIslandsB3FFallsRightScript:
	warp SEAFOAM_ISLANDS_B4F, 21, 16
	end

SeafoamIslandsB3FRevive:
	itemball REVIVE

SeafoamIslandsB3FBigPearl:
	itemball BIG_PEARL

SeafoamIslandsB3FHiddenMaxRevive:
	hiddenitem MAX_REVIVE, EVENT_SEAFOAM_ISLANDS_B3F_HIDDEN_MAX_REVIVE

SeafoamIslandsB3FHiddenRareCandy:
	hiddenitem RARE_CANDY, EVENT_SEAFOAM_ISLANDS_B3F_HIDDEN_RARE_CANDY

SeafoamIslandsB3F_MapEvents:
	db 0, 0 ; filler

	db 9 ; warp events
	warp_event  5, 12, SEAFOAM_ISLANDS_B2F, 2
	warp_event  8,  6, SEAFOAM_ISLANDS_B4F, 1
	warp_event 25,  4, SEAFOAM_ISLANDS_B4F, 2
	warp_event 25,  3, SEAFOAM_ISLANDS_B2F, 5
	warp_event 25, 14, SEAFOAM_ISLANDS_B2F, 7
	warp_event 16,  6, SEAFOAM_ISLANDS_B2F, 10 ; landing from the B2F holes
	warp_event 22,  6, SEAFOAM_ISLANDS_B2F, 11 ; landing from the B2F holes
	warp_event  3, 16, SEAFOAM_ISLANDS_B4F, 3 ; hole
	warp_event  6, 16, SEAFOAM_ISLANDS_B4F, 3 ; hole

	db 2 ; coord events
	coord_event 20, 17, -1, SeafoamIslandsB3FFallsLeftScript
	coord_event 21, 17, -1, SeafoamIslandsB3FFallsRightScript

	db 2 ; bg events
	bg_event 26, 12, BGEVENT_ITEM, SeafoamIslandsB3FHiddenMaxRevive
	bg_event  7,  6, BGEVENT_ITEM, SeafoamIslandsB3FHiddenRareCandy

	db 8 ; object events
	object_event  5, 14, SPRITE_BOULDER, SPRITEMOVEDATA_STRENGTH_BOULDER, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SeafoamIslandsBoulder, EVENT_SEAFOAM_B3F_BOULDER_1_FELL
	object_event  3, 15, SPRITE_BOULDER, SPRITEMOVEDATA_STRENGTH_BOULDER, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SeafoamIslandsBoulder, EVENT_SEAFOAM_B3F_BOULDER_2_FELL
	object_event  8, 14, SPRITE_BOULDER, SPRITEMOVEDATA_STRENGTH_BOULDER, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SeafoamIslandsBoulder, EVENT_SEAFOAM_B3F_BOULDER_3_FELL
	object_event  9, 14, SPRITE_BOULDER, SPRITEMOVEDATA_STRENGTH_BOULDER, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SeafoamIslandsBoulder, EVENT_SEAFOAM_B3F_BOULDER_4_FELL
	object_event 18,  6, SPRITE_BOULDER, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SeafoamIslandsStuckBoulder, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	object_event 19,  6, SPRITE_BOULDER, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SeafoamIslandsStuckBoulder, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	object_event  2,  1, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SeafoamIslandsB3FRevive, EVENT_SEAFOAM_ISLANDS_B3F_REVIVE
	object_event 27,  7, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SeafoamIslandsB3FBigPearl, EVENT_SEAFOAM_ISLANDS_B3F_BIG_PEARL
