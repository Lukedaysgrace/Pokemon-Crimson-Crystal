	object_const_def ; object_event constants
	const SEAFOAMISLANDSB2F_BOULDER1
	const SEAFOAMISLANDSB2F_BOULDER2
	const SEAFOAMISLANDSB2F_POKE_BALL

SeafoamIslandsB2F_MapScripts:
	db 0 ; scene scripts

	db 2 ; callbacks
	callback MAPCALLBACK_OBJECTS, .Boulders
	callback MAPCALLBACK_CMDQUEUE, .SetUpStoneTable

.Boulders:
; Each boulder shows up here once it has fallen from B1F, until it falls again.
	checkevent EVENT_SEAFOAM_B1F_BOULDER_1_FELL
	iffalse .Hide1
	checkevent EVENT_SEAFOAM_B2F_BOULDER_1_FELL
	iftrue .Hide1
	appear SEAFOAMISLANDSB2F_BOULDER1
	sjump .Check2
.Hide1:
	disappear SEAFOAMISLANDSB2F_BOULDER1
.Check2:
	checkevent EVENT_SEAFOAM_B1F_BOULDER_2_FELL
	iffalse .Hide2
	checkevent EVENT_SEAFOAM_B2F_BOULDER_2_FELL
	iftrue .Hide2
	appear SEAFOAMISLANDSB2F_BOULDER2
	return
.Hide2:
	disappear SEAFOAMISLANDSB2F_BOULDER2
	return

.SetUpStoneTable:
	writecmdqueue .CommandQueue
	return

.CommandQueue:
	cmdqueue CMDQUEUE_STONETABLE, .StoneTable ; check if any stones are sitting on a warp

.StoneTable:
	stonetable 10, SEAFOAMISLANDSB2F_BOULDER1, .Boulder1
	stonetable 11, SEAFOAMISLANDSB2F_BOULDER1, .Boulder1
	stonetable 10, SEAFOAMISLANDSB2F_BOULDER2, .Boulder2
	stonetable 11, SEAFOAMISLANDSB2F_BOULDER2, .Boulder2
	db -1 ; end

.Boulder1:
	disappear SEAFOAMISLANDSB2F_BOULDER1
	setevent EVENT_SEAFOAM_B2F_BOULDER_1_FELL
	sjump SeafoamIslandsBoulderFellScript

.Boulder2:
	disappear SEAFOAMISLANDSB2F_BOULDER2
	setevent EVENT_SEAFOAM_B2F_BOULDER_2_FELL
	sjump SeafoamIslandsBoulderFellScript

SeafoamIslandsB2FWaterStone:
	itemball WATER_STONE

SeafoamIslandsB2FHiddenPearl1:
	hiddenitem PEARL, EVENT_SEAFOAM_ISLANDS_B2F_HIDDEN_PEARL_1

SeafoamIslandsB2FHiddenPearl2:
	hiddenitem PEARL, EVENT_SEAFOAM_ISLANDS_B2F_HIDDEN_PEARL_2

SeafoamIslandsB2F_MapEvents:
	db 0, 0 ; filler

	db 11 ; warp events
	warp_event  5,  3, SEAFOAM_ISLANDS_B1F, 1
	warp_event  5, 13, SEAFOAM_ISLANDS_B3F, 1
	warp_event 13,  7, SEAFOAM_ISLANDS_B1F, 3
	warp_event 19, 15, SEAFOAM_ISLANDS_B1F, 4
	warp_event 25,  3, SEAFOAM_ISLANDS_B3F, 4
	warp_event 25, 11, SEAFOAM_ISLANDS_B1F, 6
	warp_event 25, 14, SEAFOAM_ISLANDS_B3F, 5
	warp_event 18,  7, SEAFOAM_ISLANDS_B1F, 10 ; landing from the B1F holes
	warp_event 23,  7, SEAFOAM_ISLANDS_B1F, 11 ; landing from the B1F holes
	warp_event 19,  6, SEAFOAM_ISLANDS_B3F, 6 ; hole
	warp_event 22,  6, SEAFOAM_ISLANDS_B3F, 7 ; hole

	db 0 ; coord events

	db 2 ; bg events
	bg_event  7,  9, BGEVENT_ITEM, SeafoamIslandsB2FHiddenPearl1
	bg_event 24,  9, BGEVENT_ITEM, SeafoamIslandsB2FHiddenPearl2

	db 3 ; object events
	object_event 18,  6, SPRITE_BOULDER, SPRITEMOVEDATA_STRENGTH_BOULDER, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SeafoamIslandsBoulder, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	object_event 23,  6, SPRITE_BOULDER, SPRITEMOVEDATA_STRENGTH_BOULDER, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SeafoamIslandsBoulder, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	object_event 23, 12, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SeafoamIslandsB2FWaterStone, EVENT_SEAFOAM_ISLANDS_B2F_WATER_STONE
