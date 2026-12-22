	object_const_def ; object_event constants
	const CINNABARGYM_BLAINE
	const CINNABARGYM_GYM_GUY
	const CINNABARGYM_BURGLAR1
	const CINNABARGYM_BURGLAR2
	const CINNABARGYM_FIREBREATHER1
	const CINNABARGYM_FIREBREATHER2

CinnabarGym_MapScripts:
	db 1 ; scene scripts
	scene_script .DummyScene

	db 0 ; callbacks

.DummyScene:
	end

CinnabarGymBlaineScript:
	faceplayer
	opentext
	checkflag ENGINE_VOLCANOBADGE
	iftrue .FightDone
	writetext BlaineIntroText
	waitbutton
	closetext
	winlosstext BlaineWinLossText, 0
	loadtrainer BLAINE, BLAINE1
	startbattle
	iftrue .ReturnAfterBattle
	appear CINNABARGYM_GYM_GUY
.ReturnAfterBattle:
	reloadmapafterbattle
	setevent EVENT_BEAT_BLAINE
	setevent EVENT_BEAT_BURGLAR_MORTON
	setevent EVENT_BEAT_BURGLAR_VANCE
	setevent EVENT_BEAT_FIREBREATHER_SCORCH
	setevent EVENT_BEAT_FIREBREATHER_TORCH
	opentext
	writetext ReceivedVolcanoBadgeText
	playsound SFX_GET_BADGE
	waitsfx
	setflag ENGINE_VOLCANOBADGE
	writetext BlaineAfterBattleText
	waitbutton
	closetext
	end

.FightDone:
	writetext BlaineFightDoneText
	waitbutton
	closetext
	end

CinnabarGymGuyScript:
	faceplayer
	opentext
	checkevent EVENT_TALKED_TO_CINNABAR_GYM_GUY_ONCE
	iftrue .TalkedToCinnabarGymGuyScript
	writetext CinnabarGymGuyWinText
	waitbutton
	closetext
	setevent EVENT_TALKED_TO_CINNABAR_GYM_GUY_ONCE
	end

.TalkedToCinnabarGymGuyScript:
	writetext CinnabarGymGuyWinText2
	waitbutton
	closetext
	end

TrainerBurglarMorton:
	trainer BURGLAR, MORTON, EVENT_BEAT_BURGLAR_MORTON, BurglarMortonSeenText, BurglarMortonBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext BurglarMortonAfterBattleText
	waitbutton
	closetext
	end

TrainerBurglarVance:
	trainer BURGLAR, VANCE, EVENT_BEAT_BURGLAR_VANCE, BurglarVanceSeenText, BurglarVanceBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext BurglarVanceAfterBattleText
	waitbutton
	closetext
	end

TrainerFirebreatherScorch:
	trainer FIREBREATHER, SCORCH, EVENT_BEAT_FIREBREATHER_SCORCH, FirebreatherScorchSeenText, FirebreatherScorchBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext FirebreatherScorchAfterBattleText
	waitbutton
	closetext
	end

TrainerFirebreatherBlaze:
	trainer FIREBREATHER, TORCH, EVENT_BEAT_FIREBREATHER_TORCH, FirebreatherBlazeSeenText, FirebreatherBlazeBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext FirebreatherBlazeAfterBattleText
	waitbutton
	closetext
	end

BlaineIntroText:
	text "BLAINE: Waaah!"

	para "My GYM in CINNABAR"
	line "burned down."

	para "My fire-breathing"
	line "#MON and I are"

	para "homeless because"
	line "of the volcano."

	para "Waaah!"

	para "But a fire never"
	line "goes out for good!"

	para "I dug my new GYM"
	line "right down into"
	cont "the volcano!"

	para "If you can beat"
	line "me, I'll give you"
	cont "a BADGE."

	para "Ha! You'd better"
	line "have BURN HEAL!"
	done

BlaineWinLossText:
	text "BLAINE: Awesome."
	line "I've burned out…"

	para "You've earned"
	line "VOLCANOBADGE!"
	done

ReceivedVolcanoBadgeText:
	text "<PLAYER> received"
	line "VOLCANOBADGE."
	done

BlaineAfterBattleText:
	text "BLAINE: I did lose"
	line "this time, but I'm"

	para "going to win the"
	line "next time."

	para "Come back when my"
	line "flames have grown,"

	para "and we'll have"
	line "a rematch."
	done

BlaineFightDoneText:
	text "BLAINE: My fire"
	line "#MON will be"

	para "even stronger."
	line "Just you watch!"
	done

CinnabarGymGuyWinText:
	text "Yo!"

	para "… Huh? It's over"
	line "already?"

	para "Sorry, sorry!"

	para "This volcano is so"
	line "hot, I couldn't"

	para "make it down the"
	line "rings in time."

	para "But, hey, you're"
	line "plenty strong even"

	para "without my advice."
	line "I knew you'd win!"
	done

CinnabarGymGuyWinText2:
	text "A #MON GYM can"
	line "be anywhere as"

	para "long as the GYM"
	line "LEADER is there."

	para "There's no need"
	line "for a building."
	done

BurglarMortonSeenText:
	text "Psst. I used to"
	line "sneak in here to"
	cont "stay warm."

	para "Now I train here!"
	done

BurglarMortonBeatenText:
	text "Should've stayed a"
	line "burglar…"
	done

BurglarMortonAfterBattleText:
	text "BLAINE caught me"
	line "trying to steal"
	cont "his FIRE STONES."

	para "Then he gave me a"
	line "job."
	done

BurglarVanceSeenText:
	text "Hand over your"
	line "BADGES!"

	para "…Kidding. Old"
	line "habits."
	done

BurglarVanceBeatenText:
	text "Busted again!"
	done

BurglarVanceAfterBattleText:
	text "I used to pick"
	line "locks. Now I pick"
	cont "fights with"
	cont "challengers."

	para "BLAINE pays"
	line "better."
	done

FirebreatherScorchSeenText:
	text "Stand back! I just"
	line "ate a spicy lunch!"
	done

FirebreatherScorchBeatenText:
	text "Ack! I swallowed"
	line "my own fire!"
	done

FirebreatherScorchAfterBattleText:
	text "I singed off my"
	line "eyebrows"
	cont "practicing that"
	cont "trick."

	para "Worth it."
	done

FirebreatherBlazeSeenText:
	text "BLAINE says I'm"
	line "too reckless."

	para "Let's prove him"
	line "right!"
	done

FirebreatherBlazeBeatenText:
	text "…Okay. He was"
	line "right."
	done

FirebreatherBlazeAfterBattleText:
	text "BLAINE quizzes us"
	line "between battles."

	para "I still can't"
	line "answer half his"
	cont "riddles."
	done

CinnabarGym_MapEvents:
	db 0, 0 ; filler

	db 1 ; warp events
	warp_event 12, 23, CINNABAR_ISLAND, 2

	db 0 ; coord events

	db 0 ; bg events

; The gym is a round bowl of rock rings around a lava lake (tools/volcano_gym/build.py).
; One trainer waits in a nook beside each ring; Blaine stands on the dais.
	db 6 ; object events
	object_event 13, 11, SPRITE_BLAINE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, CinnabarGymBlaineScript, -1
	object_event 11, 22, SPRITE_GYM_GUY, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, CinnabarGymGuyScript, EVENT_CINNABAR_GYM_GYM_GUY
	object_event 15,  1, SPRITE_BURGLAR, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_TRAINER, 1, TrainerBurglarMorton, -1
	object_event  2, 12, SPRITE_BURGLAR, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_TRAINER, 1, TrainerBurglarVance, -1
	object_event 21, 12, SPRITE_FIREBREATHER_NEW, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 1, TrainerFirebreatherScorch, -1
	object_event  7, 12, SPRITE_FIREBREATHER_NEW, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 1, TrainerFirebreatherBlaze, -1
