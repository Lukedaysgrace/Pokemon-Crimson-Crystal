	object_const_def ; object_event constants
	const ROUTE11_YOUNGSTER1
	const ROUTE11_YOUNGSTER2
	const ROUTE11_YOUNGSTER3
	const ROUTE11_YOUNGSTER4
	const ROUTE11_FRUIT_TREE
	const ROUTE11_ENGINEER

Route11_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TrainerYoungsterOwen:
	trainer YOUNGSTER, OWEN, EVENT_BEAT_YOUNGSTER_OWEN, YoungsterOwenSeenText, YoungsterOwenBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext YoungsterOwenAfterBattleText
	waitbutton
	closetext
	end

TrainerYoungsterJason:
	trainer YOUNGSTER, JASON, EVENT_BEAT_YOUNGSTER_JASON, YoungsterJasonSeenText, YoungsterJasonBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext YoungsterJasonAfterBattleText
	waitbutton
	closetext
	end

TrainerPsychicHerman:
	trainer PSYCHIC_T, HERMAN, EVENT_BEAT_PSYCHIC_HERMAN, PsychicHermanSeenText, PsychicHermanBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext PsychicHermanAfterBattleText
	waitbutton
	closetext
	end

TrainerPsychicFidel:
	trainer PSYCHIC_T, FIDEL, EVENT_BEAT_PSYCHIC_FIDEL, PsychicFidelSeenText, PsychicFidelBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext PsychicFidelAfterBattleText
	waitbutton
	closetext
	end

; Engineer Watts only notices you if you step right next to him.
Route11EngineerWattsProximityScript:
	checkevent EVENT_BEAT_ENGINEER_WATTS
	iftrue .Done
	playmusic MUSIC_OFFICER_ENCOUNTER
	showemote EMOTE_SHOCK, ROUTE11_ENGINEER, 30
	faceobject ROUTE11_ENGINEER, PLAYER
	faceobject PLAYER, ROUTE11_ENGINEER
	sjump Route11EngineerWattsBattle
.Done:
	end

Route11EngineerWattsTalkScript:
	faceplayer
	checkevent EVENT_BEAT_ENGINEER_WATTS
	iftrue .AfterBattle
	playmusic MUSIC_OFFICER_ENCOUNTER
	sjump Route11EngineerWattsBattle
.AfterBattle:
	jumptext EngineerWattsAfterBattleText

Route11EngineerWattsBattle:
	opentext
	writetext EngineerWattsSeenText
	waitbutton
	closetext
	winlosstext EngineerWattsBeatenText, 0
	setlasttalked ROUTE11_ENGINEER
	loadtrainer ENGINEER, ENGINEER_WATTS
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_ENGINEER_WATTS
	end

Route11Sign:
	jumptext Route11SignText

Route11FruitTree:
	fruittree FRUITTREE_ROUTE_11

Route11HiddenRevive:
	hiddenitem REVIVE, EVENT_ROUTE_11_HIDDEN_REVIVE

YoungsterOwenSeenText:
	text "There's no cheat-"
	line "ing in #MON."

	para "Let's keep it fair"
	line "and square!"
	done

YoungsterOwenBeatenText:
	text "Huh? How did this"
	line "happen?"
	done

YoungsterOwenAfterBattleText:
	text "I fought fair and"
	line "square with honor."

	para "I don't regret"
	line "this at all."
	done

YoungsterJasonSeenText:
	text "It itches and"
	line "tickles a bit when"

	para "I wear shorts in"
	line "the grass."
	done

YoungsterJasonBeatenText:
	text "Aiyaaah!"
	line "I got stomped!"
	done

YoungsterJasonAfterBattleText:
	text "I'm going to catch"
	line "more #MON in"
	cont "the grass."
	done

PsychicHermanSeenText:
	text "…"
	done

PsychicHermanBeatenText:
	text "…"
	done

PsychicHermanAfterBattleText:
	text "…"

	para "I lost while I had"
	line "my eyes closed…"
	done

PsychicFidelSeenText:
	text "I can see it…"

	para "Everything to see"
	line "about you…"
	done

PsychicFidelBeatenText:
	text "I couldn't foresee"
	line "your power…"
	done

PsychicFidelAfterBattleText:
	text "Strength in con-"
	line "viction…"

	para "You're strong be-"
	line "cause you believe"
	cont "in your #MON."
	done

Route11SignText:
	text "ROUTE 11"
	done

EngineerWattsSeenText:
	text "Watch it, kid!"
	line "Can't you see I'm"
	cont "messing with live"
	cont "wires?!"
	done

EngineerWattsBeatenText:
	text "Bzzzt! Now I'm the"
	line "one who got"
	cont "shocked!"
	done

EngineerWattsAfterBattleText:
	text "One wrong move"
	line "around here and"
	cont "ZAP! Your hair"
	cont "stands up for a"
	cont "week."

	para "Keep your distance"
	line "while I work."
	done

Route11_MapEvents:
	db 0, 0 ; filler

	db 0 ; warp events

	db 8 ; coord events
	coord_event 28, 10, -1, Route11EngineerWattsProximityScript
	coord_event 29, 10, -1, Route11EngineerWattsProximityScript
	coord_event 30, 10, -1, Route11EngineerWattsProximityScript
	coord_event 28, 11, -1, Route11EngineerWattsProximityScript
	coord_event 30, 11, -1, Route11EngineerWattsProximityScript
	coord_event 28, 12, -1, Route11EngineerWattsProximityScript
	coord_event 29, 12, -1, Route11EngineerWattsProximityScript
	coord_event 30, 12, -1, Route11EngineerWattsProximityScript

	db 2 ; bg events
	bg_event  3,  7, BGEVENT_READ, Route11Sign
	bg_event 32,  5, BGEVENT_ITEM, Route11HiddenRevive

	db 6 ; object events
	object_event 18,  9, SPRITE_YOUNGSTER, SPRITEMOVEDATA_SPINRANDOM_FAST, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerYoungsterOwen, -1
	object_event 20,  4, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerYoungsterJason, -1
	object_event 28,  7, SPRITE_PSYCHIC, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 1, TrainerPsychicHerman, -1
	object_event  8,  6, SPRITE_PSYCHIC, SPRITEMOVEDATA_SPINRANDOM_FAST, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerPsychicFidel, -1
	object_event 32,  2, SPRITE_FRUIT_TREE, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Route11FruitTree, -1
	object_event 29, 11, SPRITE_ENGINEER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, Route11EngineerWattsTalkScript, -1
