	object_const_def
	const ROCKETHIDEOUTB2F_ROCKET
	const ROCKETHIDEOUTB2F_LIFT_KEY
	const ROCKETHIDEOUTB2F_KEY_GRUNT

RocketHideoutB2F_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_OBJECTS, .KeyGrunt

.KeyGrunt:
	checkevent EVENT_GOT_LIFT_KEY
	iftrue .HideBoth
	checkevent EVENT_BEAT_ROCKET_HIDEOUT_KEY_GRUNT
	iftrue .HideGrunt
	setevent EVENT_ROCKET_HIDEOUT_B2F_LIFT_KEY_HIDDEN
	return

.HideBoth:
	setevent EVENT_ROCKET_HIDEOUT_B2F_LIFT_KEY_HIDDEN
.HideGrunt:
	setevent EVENT_ROCKET_HIDEOUT_B2F_KEY_GRUNT_HIDDEN
	return

TrainerRocketHideoutGruntB2F:
	trainer GRUNTM, GRUNTM_CELADON_HIDEOUT_B2F, EVENT_BEAT_ROCKET_HIDEOUT_GRUNT_B2F, RocketHideoutGruntB2FSeenText, RocketHideoutGruntB2FBeatenText, 0, .Script

.Script:
	jumptextfaceplayer RocketHideoutGruntB2FAfterText

; The grunt with the LIFT KEY runs from the player along the arrows. Each time she
; stops where the arrow she took puts down whoever follows her, until she runs into
; the bottom left corner of the room, (1, 26). None of her stops are on an arrow's
; route.

; From the first room to (3, 11), by the arrow at (17, 11).
RocketHideoutB2FKeyGruntSpots1:
	checkevent EVENT_ROCKET_HIDEOUT_B2F_KEY_GRUNT_HIDDEN
	iftrue RocketHideoutB2FNoKeyGrunt
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_1
	iftrue RocketHideoutB2FNoKeyGrunt
RocketHideoutB2FKeyGruntFlees1:
	faceobject ROCKETHIDEOUTB2F_KEY_GRUNT, PLAYER
	showemote EMOTE_SHOCK, ROCKETHIDEOUTB2F_KEY_GRUNT, 15
	opentext
	writetext RocketHideoutKeyGruntText1
	waitbutton
	closetext
	applymovement ROCKETHIDEOUTB2F_KEY_GRUNT, RocketHideoutKeyGruntRuns1
	playsound SFX_SQUEAK
	applymovement ROCKETHIDEOUTB2F_KEY_GRUNT, RocketHideoutKeyGruntSpins1
	disappear ROCKETHIDEOUTB2F_KEY_GRUNT
	moveobject ROCKETHIDEOUTB2F_KEY_GRUNT, 3, 11
	appear ROCKETHIDEOUTB2F_KEY_GRUNT
	setevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_1
RocketHideoutB2FNoKeyGrunt:
	end

; On to (9, 11), by the arrow at (4, 11).
RocketHideoutB2FKeyGruntSpots2:
	checkevent EVENT_ROCKET_HIDEOUT_B2F_KEY_GRUNT_HIDDEN
	iftrue RocketHideoutB2FNoKeyGrunt
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_1
	iffalse RocketHideoutB2FNoKeyGrunt
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_2
	iftrue RocketHideoutB2FNoKeyGrunt
	turnobject PLAYER, DOWN
RocketHideoutB2FKeyGruntFlees2:
	faceobject ROCKETHIDEOUTB2F_KEY_GRUNT, PLAYER
	showemote EMOTE_SHOCK, ROCKETHIDEOUTB2F_KEY_GRUNT, 15
	opentext
	writetext RocketHideoutKeyGruntText2
	waitbutton
	closetext
	applymovement ROCKETHIDEOUTB2F_KEY_GRUNT, RocketHideoutKeyGruntRuns2
	playsound SFX_SQUEAK
	applymovement ROCKETHIDEOUTB2F_KEY_GRUNT, RocketHideoutKeyGruntSpins2
	disappear ROCKETHIDEOUTB2F_KEY_GRUNT
	moveobject ROCKETHIDEOUTB2F_KEY_GRUNT, 9, 11
	appear ROCKETHIDEOUTB2F_KEY_GRUNT
	setevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_2
	end

; The arrows that lead to (8, 11), right next to her.
RocketHideoutB2FArrow2ToKeyGruntScript:
	scall RocketHideoutB2FArrow2Script
	sjump RocketHideoutB2FKeyGruntSpots3

RocketHideoutB2FArrow3ToKeyGruntScript:
	scall RocketHideoutB2FArrow3Script
	sjump RocketHideoutB2FKeyGruntSpots3

RocketHideoutB2FArrow4ToKeyGruntScript:
	scall RocketHideoutB2FArrow4Script
	sjump RocketHideoutB2FKeyGruntSpots3

RocketHideoutB2FArrow8ToKeyGruntScript:
	scall RocketHideoutB2FArrow8Script
	sjump RocketHideoutB2FKeyGruntSpots3

RocketHideoutB2FArrow10ToKeyGruntScript:
	scall RocketHideoutB2FArrow10Script
	sjump RocketHideoutB2FKeyGruntSpots3

; Past the crates to (14, 18), by the arrow at (11, 14).
RocketHideoutB2FKeyGruntSpots3:
	checkevent EVENT_ROCKET_HIDEOUT_B2F_KEY_GRUNT_HIDDEN
	iftrue RocketHideoutB2FNoKeyGrunt
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_2
	iffalse RocketHideoutB2FNoKeyGrunt
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_3
	iftrue RocketHideoutB2FNoKeyGrunt
	turnobject PLAYER, RIGHT
RocketHideoutB2FKeyGruntFlees3:
	faceobject ROCKETHIDEOUTB2F_KEY_GRUNT, PLAYER
	showemote EMOTE_SHOCK, ROCKETHIDEOUTB2F_KEY_GRUNT, 15
	opentext
	writetext RocketHideoutKeyGruntText3
	waitbutton
	closetext
	applymovement ROCKETHIDEOUTB2F_KEY_GRUNT, RocketHideoutKeyGruntRuns3
	playsound SFX_SQUEAK
	applymovement ROCKETHIDEOUTB2F_KEY_GRUNT, RocketHideoutKeyGruntSpins3
	disappear ROCKETHIDEOUTB2F_KEY_GRUNT
	moveobject ROCKETHIDEOUTB2F_KEY_GRUNT, 14, 18
	appear ROCKETHIDEOUTB2F_KEY_GRUNT
	setevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_3
	end

; The arrows that lead to (15, 18), right next to her.
RocketHideoutB2FArrow12ToKeyGruntScript:
	scall RocketHideoutB2FArrow12Script
	sjump RocketHideoutB2FKeyGruntSpots4

RocketHideoutB2FArrow18ToKeyGruntScript:
	scall RocketHideoutB2FArrow18Script
	sjump RocketHideoutB2FKeyGruntSpots4

RocketHideoutB2FArrow19ToKeyGruntScript:
	scall RocketHideoutB2FArrow19Script
	sjump RocketHideoutB2FKeyGruntSpots4

RocketHideoutB2FArrow26ToKeyGruntScript:
	scall RocketHideoutB2FArrow26Script
	sjump RocketHideoutB2FKeyGruntSpots4

; On to (13, 20), by the arrow at (13, 18). She stays in view all the way.
RocketHideoutB2FKeyGruntSpots4:
	checkevent EVENT_ROCKET_HIDEOUT_B2F_KEY_GRUNT_HIDDEN
	iftrue RocketHideoutB2FNoKeyGrunt
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_3
	iffalse RocketHideoutB2FNoKeyGrunt
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_4
	iftrue RocketHideoutB2FNoKeyGrunt
	turnobject PLAYER, LEFT
RocketHideoutB2FKeyGruntFlees4:
	faceobject ROCKETHIDEOUTB2F_KEY_GRUNT, PLAYER
	showemote EMOTE_SHOCK, ROCKETHIDEOUTB2F_KEY_GRUNT, 15
	applymovement ROCKETHIDEOUTB2F_KEY_GRUNT, RocketHideoutKeyGruntRuns4
	playsound SFX_SQUEAK
	applymovement ROCKETHIDEOUTB2F_KEY_GRUNT, RocketHideoutKeyGruntSpins4
	writeobjectxy ROCKETHIDEOUTB2F_KEY_GRUNT
	setevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_4
	end

; The arrow that leads to (11, 20), in the same row as her.
RocketHideoutB2FArrow27ToKeyGruntScript:
	scall RocketHideoutB2FArrow27Script
	; fallthrough

; Around the crates to (1, 21), by the arrow at (13, 23).
RocketHideoutB2FKeyGruntSpots5:
	checkevent EVENT_ROCKET_HIDEOUT_B2F_KEY_GRUNT_HIDDEN
	iftrue RocketHideoutB2FNoKeyGrunt
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_4
	iffalse RocketHideoutB2FNoKeyGrunt
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_5
	iftrue RocketHideoutB2FNoKeyGrunt
	turnobject PLAYER, RIGHT
RocketHideoutB2FKeyGruntFlees5:
	faceobject ROCKETHIDEOUTB2F_KEY_GRUNT, PLAYER
	showemote EMOTE_SHOCK, ROCKETHIDEOUTB2F_KEY_GRUNT, 15
	opentext
	writetext RocketHideoutKeyGruntText5
	waitbutton
	closetext
	applymovement ROCKETHIDEOUTB2F_KEY_GRUNT, RocketHideoutKeyGruntRuns5
	playsound SFX_SQUEAK
	applymovement ROCKETHIDEOUTB2F_KEY_GRUNT, RocketHideoutKeyGruntSpins5
	disappear ROCKETHIDEOUTB2F_KEY_GRUNT
	moveobject ROCKETHIDEOUTB2F_KEY_GRUNT, 1, 21
	appear ROCKETHIDEOUTB2F_KEY_GRUNT
	setevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_5
	end

; The arrows that lead to (2, 19), above her.
RocketHideoutB2FArrow11ToKeyGruntScript:
	scall RocketHideoutB2FArrow11Script
	sjump RocketHideoutB2FKeyGruntSpots6

RocketHideoutB2FArrow30ToKeyGruntScript:
	scall RocketHideoutB2FArrow30Script
	; fallthrough

; On foot into the bottom left corner of the room.
RocketHideoutB2FKeyGruntSpots6:
	checkevent EVENT_ROCKET_HIDEOUT_B2F_KEY_GRUNT_HIDDEN
	iftrue RocketHideoutB2FNoKeyGrunt
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_5
	iffalse RocketHideoutB2FNoKeyGrunt
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_6
	iftrue RocketHideoutB2FNoKeyGrunt
	turnobject PLAYER, DOWN
RocketHideoutB2FKeyGruntFlees6:
	faceobject ROCKETHIDEOUTB2F_KEY_GRUNT, PLAYER
	showemote EMOTE_SHOCK, ROCKETHIDEOUTB2F_KEY_GRUNT, 15
	opentext
	writetext RocketHideoutKeyGruntText6
	waitbutton
	closetext
	applymovement ROCKETHIDEOUTB2F_KEY_GRUNT, RocketHideoutKeyGruntRuns6
	disappear ROCKETHIDEOUTB2F_KEY_GRUNT
	moveobject ROCKETHIDEOUTB2F_KEY_GRUNT, 1, 26
	appear ROCKETHIDEOUTB2F_KEY_GRUNT
	setevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_6
	end

; The only way down to her is past (1, 24) or (2, 24). From either one, the player
; closes in and ends up at (2, 26), right beside her.
RocketHideoutB2FKeyGruntTrappedLeft:
	checkevent EVENT_ROCKET_HIDEOUT_B2F_KEY_GRUNT_HIDDEN
	iftrue RocketHideoutB2FNoKeyGrunt
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_6
	iffalse RocketHideoutB2FNoKeyGrunt
	scall RocketHideoutB2FKeyGruntDeadEnd
	applymovement PLAYER, RocketHideoutPlayerClosesInLeft
	sjump RocketHideoutB2FKeyGruntBattle

RocketHideoutB2FKeyGruntTrappedRight:
	checkevent EVENT_ROCKET_HIDEOUT_B2F_KEY_GRUNT_HIDDEN
	iftrue RocketHideoutB2FNoKeyGrunt
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_6
	iffalse RocketHideoutB2FNoKeyGrunt
	scall RocketHideoutB2FKeyGruntDeadEnd
	applymovement PLAYER, RocketHideoutPlayerClosesInRight
RocketHideoutB2FKeyGruntBattle:
	turnobject ROCKETHIDEOUTB2F_KEY_GRUNT, RIGHT
	opentext
	writetext RocketHideoutKeyGruntTrappedText
	waitbutton
	closetext
	winlosstext RocketHideoutKeyGruntBeatenText, 0
	loadtrainer GRUNTF, GRUNTF_CELADON_HIDEOUT_KEY
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_ROCKET_HIDEOUT_KEY_GRUNT
	turnobject ROCKETHIDEOUTB2F_KEY_GRUNT, RIGHT
	showemote EMOTE_SHOCK, ROCKETHIDEOUTB2F_KEY_GRUNT, 15
	opentext
	writetext RocketHideoutKeyGruntPanicText
	waitbutton
	closetext
	playsound SFX_TACKLE
	applymovement PLAYER, RocketHideoutPlayerShovedAside
	applymovement ROCKETHIDEOUTB2F_KEY_GRUNT, RocketHideoutKeyGruntStepsOff
	playsound SFX_BALL_BOUNCE
	appear ROCKETHIDEOUTB2F_LIFT_KEY
	applymovement ROCKETHIDEOUTB2F_KEY_GRUNT, RocketHideoutKeyGruntRunsOff
	playsound SFX_SQUEAK
	applymovement ROCKETHIDEOUTB2F_KEY_GRUNT, RocketHideoutKeyGruntSpinsOff
	disappear ROCKETHIDEOUTB2F_KEY_GRUNT
	end

RocketHideoutB2FKeyGruntDeadEnd:
	turnobject PLAYER, DOWN
	turnobject ROCKETHIDEOUTB2F_KEY_GRUNT, LEFT
	pause 15
	turnobject ROCKETHIDEOUTB2F_KEY_GRUNT, RIGHT
	pause 15
	turnobject ROCKETHIDEOUTB2F_KEY_GRUNT, DOWN
	pause 15
	turnobject ROCKETHIDEOUTB2F_KEY_GRUNT, UP
	showemote EMOTE_SHOCK, ROCKETHIDEOUTB2F_KEY_GRUNT, 15
	playmusic MUSIC_ROCKET_ENCOUNTER
	opentext
	writetext RocketHideoutKeyGruntDeadEndText
	waitbutton
	closetext
	end

; Talking to her does the same as coming near.
RocketHideoutB2FKeyGruntScript:
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_5
	iftrue RocketHideoutB2FKeyGruntFlees6
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_4
	iftrue RocketHideoutB2FKeyGruntFlees5
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_3
	iftrue RocketHideoutB2FKeyGruntFlees4
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_2
	iftrue RocketHideoutB2FKeyGruntFlees3
	checkevent EVENT_ROCKET_HIDEOUT_B2F_CHASE_1
	iftrue RocketHideoutB2FKeyGruntFlees2
	sjump RocketHideoutB2FKeyGruntFlees1

RocketHideoutB2FLiftKey:
	opentext
	verbosegiveitem LIFT_KEY
	iffalse .NoRoom
	setevent EVENT_GOT_LIFT_KEY
	closetext
	disappear ROCKETHIDEOUTB2F_LIFT_KEY
	end

.NoRoom:
	closetext
	end

; Stepping on an arrow spins the player along Rage Blue's fixed route from that
; tile (RocketHideout2ArrowTilePlayerMovement).

RocketHideoutB2FArrow1Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow1Movement
	end

RocketHideoutB2FArrow2Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow2Movement
	end

RocketHideoutB2FArrow3Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow3Movement
	end

RocketHideoutB2FArrow4Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow4Movement
	end

RocketHideoutB2FArrow5Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow5Movement
	end

RocketHideoutB2FArrow6Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow6Movement
	end

RocketHideoutB2FArrow7Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow7Movement
	end

RocketHideoutB2FArrow8Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow8Movement
	end

RocketHideoutB2FArrow9Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow9Movement
	end

RocketHideoutB2FArrow10Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow10Movement
	end

RocketHideoutB2FArrow11Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow11Movement
	end

RocketHideoutB2FArrow12Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow12Movement
	end

RocketHideoutB2FArrow13Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow13Movement
	end

RocketHideoutB2FArrow14Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow14Movement
	end

RocketHideoutB2FArrow15Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow15Movement
	end

RocketHideoutB2FArrow16Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow16Movement
	end

RocketHideoutB2FArrow17Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow17Movement
	end

RocketHideoutB2FArrow18Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow18Movement
	end

RocketHideoutB2FArrow19Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow19Movement
	end

RocketHideoutB2FArrow20Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow20Movement
	end

RocketHideoutB2FArrow21Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow21Movement
	end

RocketHideoutB2FArrow22Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow22Movement
	end

RocketHideoutB2FArrow23Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow23Movement
	end

RocketHideoutB2FArrow24Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow24Movement
	end

RocketHideoutB2FArrow25Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow25Movement
	end

RocketHideoutB2FArrow26Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow26Movement
	end

RocketHideoutB2FArrow27Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow27Movement
	end

RocketHideoutB2FArrow28Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow28Movement
	end

RocketHideoutB2FArrow29Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow29Movement
	end

RocketHideoutB2FArrow30Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow30Movement
	end

RocketHideoutB2FArrow31Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow31Movement
	end

RocketHideoutB2FArrow32Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow32Movement
	end

RocketHideoutB2FArrow33Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow33Movement
	end

RocketHideoutB2FArrow34Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow34Movement
	end

RocketHideoutB2FArrow35Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow35Movement
	end

RocketHideoutB2FArrow36Script:
	playsound SFX_SQUEAK
	applymovement PLAYER, RocketHideoutB2FArrow36Movement
	end

RocketHideoutB2FArrow1Movement:
	spin_steps LEFT, 2
	step_end

RocketHideoutB2FArrow2Movement:
	spin_steps RIGHT, 4
	step_end

RocketHideoutB2FArrow3Movement:
	spin_steps RIGHT, 4
	spin_steps UP, 4
	step_end

RocketHideoutB2FArrow4Movement:
	spin_steps UP, 1
	spin_steps RIGHT, 4
	spin_steps UP, 4
	step_end

RocketHideoutB2FArrow5Movement:
	spin_steps UP, 3
	spin_steps LEFT, 2
	step_end

RocketHideoutB2FArrow6Movement:
	spin_steps RIGHT, 4
	spin_steps DOWN, 2
	step_end

RocketHideoutB2FArrow7Movement:
	spin_steps UP, 2
	step_end

RocketHideoutB2FArrow8Movement:
	spin_steps UP, 4
	step_end

RocketHideoutB2FArrow9Movement:
	spin_steps LEFT, 6
	step_end

RocketHideoutB2FArrow10Movement:
	spin_steps UP, 1
	step_end

RocketHideoutB2FArrow11Movement:
	spin_steps UP, 4
	spin_steps LEFT, 6
	step_end

RocketHideoutB2FArrow12Movement:
	spin_steps DOWN, 2
	step_end

RocketHideoutB2FArrow13Movement:
	spin_steps LEFT, 8
	step_end

RocketHideoutB2FArrow14Movement:
	spin_steps UP, 1
	spin_steps LEFT, 8
	step_end

RocketHideoutB2FArrow15Movement:
	spin_steps UP, 6
	spin_steps LEFT, 8
	step_end

RocketHideoutB2FArrow16Movement:
	spin_steps RIGHT, 4
	spin_steps UP, 2
	step_end

RocketHideoutB2FArrow17Movement:
	spin_steps UP, 2
	spin_steps RIGHT, 4
	spin_steps UP, 2
	step_end

RocketHideoutB2FArrow18Movement:
	spin_steps DOWN, 2
	spin_steps RIGHT, 4
	spin_steps DOWN, 2
	step_end

RocketHideoutB2FArrow19Movement:
	spin_steps RIGHT, 4
	spin_steps DOWN, 2
	step_end

RocketHideoutB2FArrow20Movement:
	spin_steps LEFT, 10
	step_end

RocketHideoutB2FArrow21Movement:
	spin_steps UP, 2
	spin_steps LEFT, 10
	step_end

RocketHideoutB2FArrow22Movement:
	spin_steps UP, 4
	spin_steps LEFT, 10
	step_end

RocketHideoutB2FArrow23Movement:
	spin_steps RIGHT, 2
	spin_steps UP, 2
	step_end

RocketHideoutB2FArrow24Movement:
	spin_steps DOWN, 2
	spin_steps RIGHT, 1
	step_end

RocketHideoutB2FArrow25Movement:
	spin_steps RIGHT, 1
	step_end

RocketHideoutB2FArrow26Movement:
	spin_steps RIGHT, 2
	spin_steps DOWN, 2
	step_end

RocketHideoutB2FArrow27Movement:
	spin_steps LEFT, 2
	spin_steps DOWN, 2
	step_end

RocketHideoutB2FArrow28Movement:
	spin_steps LEFT, 3
	spin_steps UP, 2
	spin_steps RIGHT, 4
	spin_steps UP, 2
	step_end

RocketHideoutB2FArrow29Movement:
	spin_steps LEFT, 4
	spin_steps DOWN, 2
	step_end

RocketHideoutB2FArrow30Movement:
	spin_steps LEFT, 5
	spin_steps UP, 4
	spin_steps LEFT, 6
	step_end

RocketHideoutB2FArrow31Movement:
	spin_steps UP, 2
	step_end

RocketHideoutB2FArrow32Movement:
	spin_steps UP, 1
	step_end

RocketHideoutB2FArrow33Movement:
	spin_steps UP, 3
	step_end

RocketHideoutB2FArrow34Movement:
	spin_steps UP, 5
	step_end

RocketHideoutB2FArrow35Movement:
	spin_steps LEFT, 4
	spin_steps DOWN, 2
	spin_steps RIGHT, 1
	step_end

RocketHideoutB2FArrow36Movement:
	spin_steps LEFT, 5
	spin_steps UP, 2
	spin_steps LEFT, 10
	step_end

RocketHideoutKeyGruntRuns1:
	big_step LEFT
	big_step LEFT
	big_step LEFT
	step_end

RocketHideoutKeyGruntSpins1:
	spin_steps LEFT, 5
	spin_steps UP, 2
	step_end

RocketHideoutKeyGruntRuns2:
	big_step RIGHT
	step_end

RocketHideoutKeyGruntSpins2:
	spin_steps RIGHT, 4
	big_step RIGHT
	step_end

RocketHideoutKeyGruntRuns3:
	big_step RIGHT
	big_step DOWN
	big_step DOWN
	big_step DOWN
	big_step RIGHT
	step_end

RocketHideoutKeyGruntSpins3:
	spin_steps DOWN, 2
	step_end

RocketHideoutKeyGruntRuns4:
	big_step LEFT
	step_end

RocketHideoutKeyGruntSpins4:
	spin_steps LEFT, 2
	spin_steps DOWN, 2
	big_step RIGHT
	big_step RIGHT
	step_end

RocketHideoutKeyGruntRuns5:
	big_step RIGHT
	big_step DOWN
	big_step DOWN
	big_step DOWN
	big_step LEFT
	step_end

RocketHideoutKeyGruntSpins5:
	spin_steps LEFT, 5
	spin_steps UP, 4
	spin_steps LEFT, 2
	step_end

RocketHideoutKeyGruntRuns6:
	big_step DOWN
	big_step DOWN
	big_step DOWN
	step_end

RocketHideoutPlayerClosesInLeft:
	step RIGHT
RocketHideoutPlayerClosesInRight:
	step DOWN
	step DOWN
	turn_head LEFT
	step_end

RocketHideoutPlayerShovedAside:
	fix_facing
	fast_slide_step RIGHT
	remove_fixed_facing
	step_end

RocketHideoutKeyGruntStepsOff:
	big_step UP
	step_end

RocketHideoutKeyGruntRunsOff:
	big_step RIGHT
	big_step RIGHT
	big_step RIGHT
	big_step RIGHT
	big_step RIGHT
	big_step UP
	step_end

RocketHideoutKeyGruntSpinsOff:
	spin_steps UP, 3
	step_end

RocketHideoutGruntB2FSeenText:
	text "Want the LIFT KEY?"
	line "My partner has it!"

	para "You'll never catch"
	line "her in that maze!"
	done

RocketHideoutGruntB2FBeatenText:
	text "I should've run"
	line "too!"
	done

RocketHideoutGruntB2FAfterText:
	text "She gets away on"
	line "the spin tiles."

	para "Just don't tell"
	line "her I told you."
	done

RocketHideoutKeyGruntText1:
	text "Eek! Who let you"
	line "down here?!"

	para "You're not getting"
	line "my LIFT KEY!"
	done

RocketHideoutKeyGruntText2:
	text "You're still after"
	line "me?! Go away!"
	done

RocketHideoutKeyGruntText3:
	text "Quit it! All this"
	line "spinning is making"
	cont "me sick!"
	done

RocketHideoutKeyGruntText5:
	text "Why won't you just"
	line "give up?!"
	done

RocketHideoutKeyGruntText6:
	text "Forget the arrows!"
	line "I'll just run!"
	done

RocketHideoutKeyGruntDeadEndText:
	text "Huh? A dead end?!"
	done

RocketHideoutKeyGruntTrappedText:
	text "Ugh! Fine! If I"
	line "can't lose you,"
	cont "I'll beat you!"
	done

RocketHideoutKeyGruntBeatenText:
	text "No, no, no!"
	done

RocketHideoutKeyGruntPanicText:
	text "Aaah! Stay away"
	line "from me!"
	done

RocketHideoutB2F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 27,  8, ROCKET_HIDEOUT_B1F, 1
	warp_event 24, 19, ROCKET_HIDEOUT_ELEVATOR, 1
	warp_event 21, 22, ROCKET_HIDEOUT_B1F, 4
	warp_event 25, 19, ROCKET_HIDEOUT_ELEVATOR, 2

	def_coord_events
	coord_event  4,  9, -1, RocketHideoutB2FArrow1Script
	coord_event  4, 11, -1, RocketHideoutB2FArrow2ToKeyGruntScript
	coord_event  4, 15, -1, RocketHideoutB2FArrow3ToKeyGruntScript
	coord_event  4, 16, -1, RocketHideoutB2FArrow4ToKeyGruntScript
	coord_event  4, 19, -1, RocketHideoutB2FArrow1Script
	coord_event  4, 22, -1, RocketHideoutB2FArrow5Script
	coord_event  5, 14, -1, RocketHideoutB2FArrow6Script
	coord_event  6, 22, -1, RocketHideoutB2FArrow7Script
	coord_event  6, 24, -1, RocketHideoutB2FArrow8Script
	coord_event  8,  9, -1, RocketHideoutB2FArrow9Script
	coord_event  8, 12, -1, RocketHideoutB2FArrow10ToKeyGruntScript
	coord_event  8, 15, -1, RocketHideoutB2FArrow8ToKeyGruntScript
	coord_event  8, 19, -1, RocketHideoutB2FArrow9Script
	coord_event  8, 23, -1, RocketHideoutB2FArrow11ToKeyGruntScript
	coord_event  9, 14, -1, RocketHideoutB2FArrow12Script
	coord_event  9, 22, -1, RocketHideoutB2FArrow12Script
	coord_event 10,  9, -1, RocketHideoutB2FArrow13Script
	coord_event 10, 10, -1, RocketHideoutB2FArrow14Script
	coord_event 10, 15, -1, RocketHideoutB2FArrow15Script
	coord_event 10, 17, -1, RocketHideoutB2FArrow16Script
	coord_event 10, 19, -1, RocketHideoutB2FArrow17Script
	coord_event 10, 25, -1, RocketHideoutB2FArrow2Script
	coord_event 11, 14, -1, RocketHideoutB2FArrow18ToKeyGruntScript
	coord_event 11, 16, -1, RocketHideoutB2FArrow19ToKeyGruntScript
	coord_event 11, 18, -1, RocketHideoutB2FArrow12Script
	coord_event 12,  9, -1, RocketHideoutB2FArrow20Script
	coord_event 12, 11, -1, RocketHideoutB2FArrow21Script
	coord_event 12, 13, -1, RocketHideoutB2FArrow22Script
	coord_event 12, 17, -1, RocketHideoutB2FArrow23Script
	coord_event 13, 10, -1, RocketHideoutB2FArrow24Script
	coord_event 13, 12, -1, RocketHideoutB2FArrow25Script
	coord_event 13, 16, -1, RocketHideoutB2FArrow26ToKeyGruntScript
	coord_event 13, 18, -1, RocketHideoutB2FArrow27ToKeyGruntScript
	coord_event 13, 19, -1, RocketHideoutB2FArrow28Script
	coord_event 13, 22, -1, RocketHideoutB2FArrow29Script
	coord_event 13, 23, -1, RocketHideoutB2FArrow30ToKeyGruntScript
	coord_event 14, 17, -1, RocketHideoutB2FArrow31Script
	coord_event 15, 16, -1, RocketHideoutB2FArrow12ToKeyGruntScript
	coord_event 16, 14, -1, RocketHideoutB2FArrow32Script
	coord_event 16, 16, -1, RocketHideoutB2FArrow33Script
	coord_event 16, 18, -1, RocketHideoutB2FArrow34Script
	coord_event 17, 10, -1, RocketHideoutB2FArrow35Script
	coord_event 17, 11, -1, RocketHideoutB2FArrow36Script
	coord_event 17, 13, -1, RocketHideoutB2FKeyGruntSpots1
	coord_event 18, 13, -1, RocketHideoutB2FKeyGruntSpots1
	coord_event 19, 13, -1, RocketHideoutB2FKeyGruntSpots1
	coord_event 20, 13, -1, RocketHideoutB2FKeyGruntSpots1
	coord_event 21, 13, -1, RocketHideoutB2FKeyGruntSpots1
	coord_event 22, 13, -1, RocketHideoutB2FKeyGruntSpots1
	coord_event  3,  9, -1, RocketHideoutB2FKeyGruntSpots2
	coord_event  1, 24, -1, RocketHideoutB2FKeyGruntTrappedLeft
	coord_event  2, 24, -1, RocketHideoutB2FKeyGruntTrappedRight

	def_bg_events

	def_object_events
	object_event 24, 15, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, 0, OBJECTTYPE_TRAINER, 1, TrainerRocketHideoutGruntB2F, -1
	object_event  1, 26, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, RocketHideoutB2FLiftKey, EVENT_ROCKET_HIDEOUT_B2F_LIFT_KEY_HIDDEN
	object_event 20, 11, SPRITE_ROCKET_GIRL, SPRITEMOVEDATA_00, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, RocketHideoutB2FKeyGruntScript, EVENT_ROCKET_HIDEOUT_B2F_KEY_GRUNT_HIDDEN
