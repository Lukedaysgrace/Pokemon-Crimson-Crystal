; Seafoam Islands, restored from Red/Blue (layout: tools/seafoam/).
; Push the two boulders into the holes; they land on B1F, and from there they
; can be pushed all the way down to dam the currents on B3F and B4F.
	object_const_def ; object_event constants
	const SEAFOAMISLANDS1F_BOULDER1
	const SEAFOAMISLANDS1F_BOULDER2

SeafoamIslands1F_MapScripts:
	db 0 ; scene scripts

	db 1 ; callbacks
	callback MAPCALLBACK_CMDQUEUE, .SetUpStoneTable

.SetUpStoneTable:
	writecmdqueue .CommandQueue
	return

.CommandQueue:
	cmdqueue CMDQUEUE_STONETABLE, .StoneTable ; check if any stones are sitting on a warp

.StoneTable:
	stonetable 8, SEAFOAMISLANDS1F_BOULDER1, .Boulder1
	stonetable 9, SEAFOAMISLANDS1F_BOULDER1, .Boulder1
	stonetable 8, SEAFOAMISLANDS1F_BOULDER2, .Boulder2
	stonetable 9, SEAFOAMISLANDS1F_BOULDER2, .Boulder2
	db -1 ; end

.Boulder1:
	disappear SEAFOAMISLANDS1F_BOULDER1
	sjump SeafoamIslandsBoulderFellScript

.Boulder2:
	disappear SEAFOAMISLANDS1F_BOULDER2
	sjump SeafoamIslandsBoulderFellScript

SeafoamIslandsBoulderFellScript:
	pause 30
	playsound SFX_STRENGTH
	earthquake 80
	opentext
	writetext SeafoamIslandsBoulderFellText
	waitbutton
	closetext
	end

SeafoamIslandsBoulder:
	jumpstd strengthboulder

SeafoamIslandsStuckBoulder:
	jumptext SeafoamIslandsStuckBoulderText

SeafoamIslands1FHiddenEscapeRope:
	hiddenitem ESCAPE_ROPE, EVENT_SEAFOAM_ISLANDS_1F_HIDDEN_ESCAPE_ROPE

SeafoamIslandsBoulderFellText:
	text "The boulder fell"
	line "through!"
	done

SeafoamIslandsStuckBoulderText:
	text "It's wedged tight"
	line "in the water."
	done

SeafoamIslands1F_MapEvents:
	db 0, 0 ; filler

	db 9 ; warp events
	warp_event  4, 17, ROUTE_20, 1
	warp_event  5, 17, ROUTE_20, 1
	warp_event 26, 17, ROUTE_20, 2
	warp_event 27, 17, ROUTE_20, 2
	warp_event  7,  5, SEAFOAM_ISLANDS_B1F, 2
	warp_event 25,  3, SEAFOAM_ISLANDS_B1F, 7
	warp_event 23, 15, SEAFOAM_ISLANDS_B1F, 5
	warp_event 17,  6, SEAFOAM_ISLANDS_B1F, 8 ; hole
	warp_event 24,  6, SEAFOAM_ISLANDS_B1F, 9 ; hole

	db 0 ; coord events

	db 1 ; bg events
	bg_event 13, 13, BGEVENT_ITEM, SeafoamIslands1FHiddenEscapeRope

	db 2 ; object events
	object_event 18, 10, SPRITE_BOULDER, SPRITEMOVEDATA_STRENGTH_BOULDER, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SeafoamIslandsBoulder, EVENT_SEAFOAM_1F_BOULDER_1_FELL
	object_event 26,  7, SPRITE_BOULDER, SPRITEMOVEDATA_STRENGTH_BOULDER, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, SeafoamIslandsBoulder, EVENT_SEAFOAM_1F_BOULDER_2_FELL
