	object_const_def ; object_event constants
	const SEAFOAMISLANDSB4F_DAM1
	const SEAFOAMISLANDSB4F_DAM2
	const SEAFOAMISLANDSB4F_ARTICUNO
	const SEAFOAMISLANDSB4F_POKE_BALL1
	const SEAFOAMISLANDSB4F_POKE_BALL2

SeafoamIslandsB4F_MapScripts:
	db 0 ; scene scripts

	db 2 ; callbacks
	callback MAPCALLBACK_TILES, .Currents
	callback MAPCALLBACK_OBJECTS, .Dam

.Currents:
; The west channel keeps carrying surfers back to the stairs until both
; boulders from B3F have dammed it - only then can ARTICUNO be reached.
	checkevent EVENT_SEAFOAM_B3F_HOLE_1_FILLED
	iffalse .done
	checkevent EVENT_SEAFOAM_B3F_HOLE_2_FILLED
	iffalse .done
INCLUDE "maps/seafoam/B4F_calm_water.asm"
.done
	return

.Dam:
	checkevent EVENT_SEAFOAM_B3F_HOLE_1_FILLED
	iftrue .Show1
	disappear SEAFOAMISLANDSB4F_DAM1
	sjump .Check2
.Show1:
	appear SEAFOAMISLANDSB4F_DAM1
.Check2:
	checkevent EVENT_SEAFOAM_B3F_HOLE_2_FILLED
	iftrue .Show2
	disappear SEAFOAMISLANDSB4F_DAM2
	return
.Show2:
	appear SEAFOAMISLANDSB4F_DAM2
	return

SeafoamIslandsArticuno:
	faceplayer
	opentext
	writetext SeafoamIslandsArticunoText
	cry ARTICUNO
	pause 15
	closetext
	setevent EVENT_FOUGHT_ARTICUNO
	loadvar VAR_BATTLETYPE, BATTLETYPE_FORCEITEM
	loadwildmon ARTICUNO, 60
	startbattle
	disappear SEAFOAMISLANDSB4F_ARTICUNO
	reloadmapafterbattle
	end

SeafoamIslandsB4FBouldersRock:
	jumptext SeafoamIslandsB4FBouldersRockText

SeafoamIslandsB4FCurrentRock:
	jumptext SeafoamIslandsB4FCurrentRockText

SeafoamIslandsB4FNeverMeltIce:
	itemball NEVERMELTICE

SeafoamIslandsB4FUltraBall:
	itemball ULTRA_BALL

SeafoamIslandsArticunoText:
	text "Gyaoo!"
	done

SeafoamIslandsB4FBouldersRockText:
	text "Words are scratch-"
	line "ed into the rock…"

	para "“Boulders might"
	line "change the flow of"
	cont "SEAFOAM's waters.”"
	done

SeafoamIslandsB4FCurrentRockText:
	text "Words are scratch-"
	line "ed into the rock…"

	para "“DANGER!"
	line "Fast currents!”"
	done

SeafoamIslandsB4F_MapEvents:
	db 0, 0 ; filler

	db 3 ; warp events
	warp_event 11,  7, SEAFOAM_ISLANDS_B3F, 2
	warp_event 25,  4, SEAFOAM_ISLANDS_B3F, 3
	warp_event  3, 16, SEAFOAM_ISLANDS_B3F, 8 ; landing from the B3F holes

	db 0 ; coord events

	db 2 ; bg events
	bg_event  9, 15, BGEVENT_READ, SeafoamIslandsB4FBouldersRock
	bg_event 23,  1, BGEVENT_READ, SeafoamIslandsB4FCurrentRock

	db 5 ; object events
	object_event  4, 15, SPRITE_BOULDER, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SeafoamIslandsStuckBoulder, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	object_event  5, 15, SPRITE_BOULDER, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SeafoamIslandsStuckBoulder, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	object_event  6,  1, SPRITE_ARTICUNO, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, SeafoamIslandsArticuno, EVENT_FOUGHT_ARTICUNO
	object_event 10,  0, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SeafoamIslandsB4FNeverMeltIce, EVENT_SEAFOAM_ISLANDS_B4F_NEVERMELTICE
	object_event 26,  0, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SeafoamIslandsB4FUltraBall, EVENT_SEAFOAM_ISLANDS_B4F_ULTRA_BALL
