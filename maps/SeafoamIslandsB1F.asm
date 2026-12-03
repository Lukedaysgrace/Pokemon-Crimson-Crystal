	object_const_def ; object_event constants
	const SEAFOAMISLANDSB1F_BOULDER1
	const SEAFOAMISLANDSB1F_BOULDER2
	const SEAFOAMISLANDSB1F_POKE_BALL1
	const SEAFOAMISLANDSB1F_POKE_BALL2

SeafoamIslandsB1F_MapScripts:
	db 0 ; scene scripts

	db 2 ; callbacks
	callback MAPCALLBACK_OBJECTS, .Boulders
	callback MAPCALLBACK_CMDQUEUE, .SetUpStoneTable

.Boulders:
; Each boulder shows up here once it has fallen from 1F, until it falls again.
	checkevent EVENT_SEAFOAM_1F_BOULDER_1_FELL
	iffalse .Hide1
	checkevent EVENT_SEAFOAM_B1F_BOULDER_1_FELL
	iftrue .Hide1
	appear SEAFOAMISLANDSB1F_BOULDER1
	sjump .Check2
.Hide1:
	disappear SEAFOAMISLANDSB1F_BOULDER1
.Check2:
	checkevent EVENT_SEAFOAM_1F_BOULDER_2_FELL
	iffalse .Hide2
	checkevent EVENT_SEAFOAM_B1F_BOULDER_2_FELL
	iftrue .Hide2
	appear SEAFOAMISLANDSB1F_BOULDER2
	return
.Hide2:
	disappear SEAFOAMISLANDSB1F_BOULDER2
	return

.SetUpStoneTable:
	writecmdqueue .CommandQueue
	return

.CommandQueue:
	cmdqueue CMDQUEUE_STONETABLE, .StoneTable ; check if any stones are sitting on a warp

.StoneTable:
	stonetable 10, SEAFOAMISLANDSB1F_BOULDER1, .Boulder1
	stonetable 11, SEAFOAMISLANDSB1F_BOULDER1, .Boulder1
	stonetable 10, SEAFOAMISLANDSB1F_BOULDER2, .Boulder2
	stonetable 11, SEAFOAMISLANDSB1F_BOULDER2, .Boulder2
	db -1 ; end

.Boulder1:
	disappear SEAFOAMISLANDSB1F_BOULDER1
	setevent EVENT_SEAFOAM_B1F_BOULDER_1_FELL
	sjump SeafoamIslandsBoulderFellScript

.Boulder2:
	disappear SEAFOAMISLANDSB1F_BOULDER2
	setevent EVENT_SEAFOAM_B1F_BOULDER_2_FELL
	sjump SeafoamIslandsBoulderFellScript

SeafoamIslandsB1FLightClay:
	itemball LIGHT_CLAY

SeafoamIslandsB1FIceHeal:
	itemball ICE_HEAL

SeafoamIslandsB1FHiddenIceHeal:
	hiddenitem ICE_HEAL, EVENT_SEAFOAM_ISLANDS_B1F_HIDDEN_ICE_HEAL

SeafoamIslandsB1F_MapEvents:
	db 0, 0 ; filler

	db 11 ; warp events
	warp_event  4,  2, SEAFOAM_ISLANDS_B2F, 1
	warp_event  7,  5, SEAFOAM_ISLANDS_1F, 5
	warp_event 13,  7, SEAFOAM_ISLANDS_B2F, 3
	warp_event 19, 15, SEAFOAM_ISLANDS_B2F, 4
	warp_event 23, 15, SEAFOAM_ISLANDS_1F, 7
	warp_event 25, 11, SEAFOAM_ISLANDS_B2F, 6
	warp_event 25,  3, SEAFOAM_ISLANDS_1F, 6
	warp_event 17,  7, SEAFOAM_ISLANDS_1F, 8 ; landing from the 1F holes
	warp_event 24,  7, SEAFOAM_ISLANDS_1F, 9 ; landing from the 1F holes
	warp_event 18,  6, SEAFOAM_ISLANDS_B2F, 8 ; hole
	warp_event 23,  6, SEAFOAM_ISLANDS_B2F, 9 ; hole

	db 0 ; coord events

	db 1 ; bg events
	bg_event  6, 13, BGEVENT_ITEM, SeafoamIslandsB1FHiddenIceHeal

	db 4 ; object events
	object_event 17,  6, SPRITE_BOULDER, SPRITEMOVEDATA_STRENGTH_BOULDER, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SeafoamIslandsBoulder, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	object_event 22,  6, SPRITE_BOULDER, SPRITEMOVEDATA_STRENGTH_BOULDER, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SeafoamIslandsBoulder, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	object_event 12,  1, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SeafoamIslandsB1FLightClay, EVENT_SEAFOAM_ISLANDS_B1F_LIGHT_CLAY
	object_event 27, 14, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SeafoamIslandsB1FIceHeal, EVENT_SEAFOAM_ISLANDS_B1F_ICE_HEAL
