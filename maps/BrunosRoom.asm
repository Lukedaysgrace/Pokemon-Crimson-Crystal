	object_const_def ; object_event constants
	const BRUNOSROOM_BRUNO
	const BRUNOSROOM_BOULDER1
	const BRUNOSROOM_BOULDER2
	const BRUNOSROOM_BOULDER3
	const BRUNOSROOM_BOULDER4

BrunosRoom_MapScripts:
	db 2 ; scene scripts
	scene_script .LockDoor ; SCENE_DEFAULT
	scene_script .DummyScene ; SCENE_FINISHED

	db 2 ; callbacks
	callback MAPCALLBACK_TILES, .BrunosRoomDoors
	callback MAPCALLBACK_OBJECTS, .BrunosRoomBoulders

.LockDoor:
	prioritysjump .BrunosDoorLocksBehindYou
	end

.DummyScene:
	end

.BrunosRoomDoors:
	checkevent EVENT_BRUNOS_ROOM_EXIT_OPEN
	iffalse .KeepExitClosed
	changeblock 4, 2, $1f ; stone seal opens
.KeepExitClosed:
	return

.BrunosRoomBoulders:
; The two boulders that seal the tunnel only exist once they've dropped.
	checkevent EVENT_BRUNOS_ROOM_ENTRANCE_CLOSED
	iftrue .BouldersDown
	setevent EVENT_BRUNOS_ROOM_BOULDER_1_HIDDEN
	setevent EVENT_BRUNOS_ROOM_BOULDER_2_HIDDEN
	setevent EVENT_BRUNOS_ROOM_BOULDER_3_HIDDEN
	setevent EVENT_BRUNOS_ROOM_BOULDER_4_HIDDEN
	return
.BouldersDown:
	clearevent EVENT_BRUNOS_ROOM_BOULDER_1_HIDDEN
	clearevent EVENT_BRUNOS_ROOM_BOULDER_2_HIDDEN
	clearevent EVENT_BRUNOS_ROOM_BOULDER_3_HIDDEN
	clearevent EVENT_BRUNOS_ROOM_BOULDER_4_HIDDEN
	return

.BrunosDoorLocksBehindYou:
	applymovement PLAYER, BrunosRoom_EnterMovement
; four boulders drop out of the overhang behind you: two to the floor, two more on top
	moveobject BRUNOSROOM_BOULDER1, 4, 15
	moveobject BRUNOSROOM_BOULDER2, 5, 15
	moveobject BRUNOSROOM_BOULDER3, 4, 14
	moveobject BRUNOSROOM_BOULDER4, 5, 14
	appear BRUNOSROOM_BOULDER1
	applymovement BRUNOSROOM_BOULDER1, BrunosRoom_BoulderDropMovement
	playsound SFX_STRENGTH
	appear BRUNOSROOM_BOULDER2
	applymovement BRUNOSROOM_BOULDER2, BrunosRoom_BoulderDropMovement
	playsound SFX_STRENGTH
	appear BRUNOSROOM_BOULDER3
	applymovement BRUNOSROOM_BOULDER3, BrunosRoom_BoulderDropMovement
	playsound SFX_STRENGTH
	appear BRUNOSROOM_BOULDER4
	applymovement BRUNOSROOM_BOULDER4, BrunosRoom_BoulderDropMovement
	playsound SFX_STRENGTH
	earthquake 80
	setscene SCENE_FINISHED
	setevent EVENT_BRUNOS_ROOM_ENTRANCE_CLOSED
	waitsfx
	end

BrunoScript_Battle:
	faceplayer
	opentext
	checkevent EVENT_BEAT_ELITE_4_BRUNO
	iftrue BrunoScript_AfterBattle
	writetext BrunoScript_BrunoBeforeText
	waitbutton
	closetext
	winlosstext BrunoScript_BrunoBeatenText, 0
	farscall CheckJohtoRematchesScript
	iftrue .LoadRematchTeam
	loadtrainer BRUNO, BRUNO1
	sjump .StartBattle
.LoadRematchTeam:
	loadtrainer BRUNO_REMATCH, BRUNO2
.StartBattle:
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_ELITE_4_BRUNO
	opentext
	writetext BrunoScript_BrunoDefeatText
	waitbutton
	closetext
	playsound SFX_ENTER_DOOR
	changeblock 4, 2, $1f ; stone seal opens
	reloadmappart
	closetext
	setevent EVENT_BRUNOS_ROOM_EXIT_OPEN
	waitsfx
	end

BrunoScript_AfterBattle:
	writetext BrunoScript_BrunoDefeatText
	waitbutton
	closetext
	end

BrunosRoom_EnterMovement:
	step UP
	step UP
	step UP
	step UP
	step_end

BrunosRoom_BoulderDropMovement:
	fast_slide_step DOWN
	step_end

BrunoScript_BrunoBeforeText:
	text "I am BRUNO of the"
	line "ELITE FOUR."

	para "I always train to"
	line "the extreme be-"
	cont "cause I believe in"
	cont "our potential."

	para "That is how we"
	line "became strong."

	para "Can you withstand"
	line "our power?"

	para "Hm? I see no fear"
	line "in you. You look"

	para "determined. Per-"
	line "fect for battle!"

	para "Ready, <PLAYER>?"
	line "You will bow down"

	para "to our overwhelm-"
	line "ing power!"

	para "Hoo hah!"
	done

BrunoScript_BrunoBeatenText:
	text "Why? How could we"
	line "lose?"
	done

BrunoScript_BrunoDefeatText:
	text "Having lost, I"
	line "have no right to"
	cont "say anything…"

	para "Go face your next"
	line "challenge!"
	done

BrunosRoom_MapEvents:
	db 0, 0 ; filler

	db 4 ; warp events
	warp_event  4, 17, KOGAS_ROOM, 3
	warp_event  5, 17, KOGAS_ROOM, 4
	warp_event  4,  3, KARENS_ROOM, 1
	warp_event  5,  3, KARENS_ROOM, 2

	db 0 ; coord events

	db 0 ; bg events

	db 5 ; object events
	object_event  5,  7, SPRITE_BRUNO, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, BrunoScript_Battle, -1
	object_event  4, 16, SPRITE_BOULDER, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_BRUNOS_ROOM_BOULDER_1_HIDDEN
	object_event  5, 16, SPRITE_BOULDER, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_BRUNOS_ROOM_BOULDER_2_HIDDEN
	object_event  4, 15, SPRITE_BOULDER, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_BRUNOS_ROOM_BOULDER_3_HIDDEN
	object_event  5, 15, SPRITE_BOULDER, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_BRUNOS_ROOM_BOULDER_4_HIDDEN
