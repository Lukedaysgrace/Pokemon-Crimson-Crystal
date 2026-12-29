	object_const_def ; object_event constants
	const ROUTE25_MISTY
	const ROUTE25_COOLTRAINER_M1
	const ROUTE25_PICNICKER
	const ROUTE25_HIKER
	const ROUTE25_COSPLAYER
	const ROUTE25_JUGGLER
	const ROUTE25_DUELIST
	const ROUTE25_SUPER_NERD
	const ROUTE25_COOLTRAINER_M2
	const ROUTE25_POKE_BALL
	const ROUTE25_CRYSTAL
	const ROUTE25_MEW

Route25_MapScripts:
	def_scene_scripts
	scene_script .DummyScene0 ; SCENE_ROUTE25_NOTHING
	scene_script .DummyScene1 ; SCENE_ROUTE25_MISTYS_DATE

	def_callbacks
	callback MAPCALLBACK_OBJECTS, .Objects

.DummyScene0:
	end

.DummyScene1:
	end

.Objects:
; Set both objects' visibility from the story events on every load.
; Older saves have a loss flag, so clear it to allow a retry.
	clearevent EVENT_CRYSTAL_CAUGHT_MEW
	checkevent EVENT_ROUTE_25_CAUGHT_MEW
	iftrue .MewIsGone
	checkevent EVENT_ROUTE_25_MEW_ESCAPED
	iftrue .MewIsGone
	checkevent EVENT_ROUTE_25_MEW_APPEARED
	iffalse .MewIsGone
	appear ROUTE25_MEW
	sjump .CheckCrystal

.MewIsGone:
	disappear ROUTE25_MEW

.CheckCrystal:
	checkevent EVENT_ROUTE_25_CRYSTAL_LEFT
	iftrue .NoCrystal
	checkevent EVENT_BEAT_CRYSTAL_CERULEAN_CAPE
	iffalse .NoCrystal
	appear ROUTE25_CRYSTAL
	return

.NoCrystal:
	disappear ROUTE25_CRYSTAL
	return

Route25MistyDate1Script:
	showemote EMOTE_HEART, ROUTE25_MISTY, 15
	pause 30
	showemote EMOTE_SHOCK, ROUTE25_COOLTRAINER_M1, 10
	turnobject ROUTE25_MISTY, DOWN
	applymovement ROUTE25_COOLTRAINER_M1, MovementData_0x19efe8
	disappear ROUTE25_COOLTRAINER_M1
	pause 15
	playmusic MUSIC_BEAUTY_ENCOUNTER
	turnobject ROUTE25_MISTY, UP
	pause 10
	applymovement ROUTE25_MISTY, MovementData_0x19efed
	opentext
	writetext Route25MistyDateText
	waitbutton
	closetext
	turnobject PLAYER, DOWN
	applymovement ROUTE25_MISTY, MovementData_0x19effa
	turnobject PLAYER, LEFT
	applymovement ROUTE25_MISTY, MovementData_0x19f000
	disappear ROUTE25_MISTY
	clearevent EVENT_TRAINERS_IN_CERULEAN_GYM
	setscene SCENE_ROUTE25_NOTHING
	special RestartMapMusic
	sjump Route25BillGSBallCallScript

Route25MistyDate2Script:
	showemote EMOTE_HEART, ROUTE25_MISTY, 15
	pause 30
	showemote EMOTE_SHOCK, ROUTE25_COOLTRAINER_M1, 10
	turnobject ROUTE25_MISTY, DOWN
	applymovement ROUTE25_COOLTRAINER_M1, MovementData_0x19efea
	disappear ROUTE25_COOLTRAINER_M1
	pause 15
	playmusic MUSIC_BEAUTY_ENCOUNTER
	turnobject ROUTE25_MISTY, UP
	pause 10
	applymovement ROUTE25_MISTY, MovementData_0x19eff4
	opentext
	writetext Route25MistyDateText
	waitbutton
	closetext
	turnobject PLAYER, UP
	applymovement ROUTE25_MISTY, MovementData_0x19effd
	turnobject PLAYER, LEFT
	applymovement ROUTE25_MISTY, MovementData_0x19f000
	disappear ROUTE25_MISTY
	clearevent EVENT_TRAINERS_IN_CERULEAN_GYM
	setscene SCENE_ROUTE25_NOTHING
	special RestartMapMusic
	sjump Route25BillGSBallCallScript

Route25BillGSBallCallScript:
; Bill rings about the GS BALL as soon as MISTY has stormed off.
	checkevent EVENT_GOT_GS_BALL_FROM_POKECOM_CENTER
	iftrue .Done
	pause 30
	specialphonecall SPECIALCALL_BILL_GS_BALL
	farsjump Script_SpecialBillCall
.Done:
	end

Route25MewAppearsScript:
; Mew appears once the player has beaten Erika.
	checkevent EVENT_ROUTE_25_MEW_APPEARED
	iftrue .Done
	checkflag ENGINE_RAINBOWBADGE
	iffalse .Done
.Appear:
	setevent EVENT_ROUTE_25_MEW_APPEARED
	special FadeOutMusic
	pause 20
	appear ROUTE25_MEW
	cry MEW
	pause 20
	showemote EMOTE_SHOCK, PLAYER, 20
	applymovement ROUTE25_MEW, Route25MewDriftMovement
	pause 15
	cry MEW
	pause 20
	special RestartMapMusic
.Done:
	end

; Crystal walks in from the west when the player steps onto the jetty. Each
; trigger places her 5 tiles west of the player.
; Don't place her further away: objects off screen get deleted, and
; applymovement would never end.

Route25CrystalApproachScript46:
	checkevent EVENT_BEAT_CRYSTAL_CERULEAN_CAPE
	iftrue .Done
	checkevent EVENT_ROUTE_25_MEW_APPEARED
	iffalse .Done
	moveobject ROUTE25_CRYSTAL, 41, 7
	sjump Route25CrystalMewApproachScene
.Done:
	end

Route25CrystalApproachScript47:
	checkevent EVENT_BEAT_CRYSTAL_CERULEAN_CAPE
	iftrue .Done
	checkevent EVENT_ROUTE_25_MEW_APPEARED
	iffalse .Done
	moveobject ROUTE25_CRYSTAL, 42, 7
	sjump Route25CrystalMewApproachScene
.Done:
	end

Route25CrystalApproachScript48:
	checkevent EVENT_BEAT_CRYSTAL_CERULEAN_CAPE
	iftrue .Done
	checkevent EVENT_ROUTE_25_MEW_APPEARED
	iffalse .Done
	moveobject ROUTE25_CRYSTAL, 43, 7
	sjump Route25CrystalMewApproachScene
.Done:
	end

Route25CrystalApproachScript49:
	checkevent EVENT_BEAT_CRYSTAL_CERULEAN_CAPE
	iftrue .Done
	checkevent EVENT_ROUTE_25_MEW_APPEARED
	iffalse .Done
	moveobject ROUTE25_CRYSTAL, 44, 7
	sjump Route25CrystalMewApproachScene
.Done:
	end

Route25CrystalMewApproachScene:
; She appears at the left edge and walks right until she is above the player.
	special FadeOutMusic
	pause 10
	cry MEW
	pause 20
	appear ROUTE25_CRYSTAL
	turnobject PLAYER, UP
	applymovement ROUTE25_CRYSTAL, Route25CrystalApproachMovement
	turnobject ROUTE25_CRYSTAL, DOWN
	sjump Route25CrystalMewSceneFinish

Route25CrystalMewScene:
; The player came from the shore and talked to Mew first, so she walks to (46,
; 7) instead.
	special FadeOutMusic
	pause 10
	cry MEW
	pause 20
	moveobject ROUTE25_CRYSTAL, 44, 7
	appear ROUTE25_CRYSTAL
	applymovement ROUTE25_CRYSTAL, Route25CrystalFallbackMovement
	faceobject ROUTE25_CRYSTAL, PLAYER
	faceobject PLAYER, ROUTE25_CRYSTAL
	sjump Route25CrystalMewSceneFinish

Route25CrystalMewSceneFinish:
	showemote EMOTE_SHOCK, ROUTE25_CRYSTAL, 20
	pause 10
	playmusic MUSIC_CRYSTAL_ENCOUNTER
	sjump Route25CrystalBattle

Route25CrystalScript:
	faceplayer
	checkevent EVENT_BEAT_CRYSTAL_CERULEAN_CAPE
	iftrue .GoCatchIt
	special FadeOutMusic
	playmusic MUSIC_CRYSTAL_ENCOUNTER
	sjump Route25CrystalBattle

.GoCatchIt:
	checkevent EVENT_ROUTE_25_MEW_ESCAPED
	iftrue .MewEscaped
	opentext
	farwritetext Route25CrystalGoCatchItText
	waitbutton
	closetext
	end

.MewEscaped:
; Only after losing to Mew: the whiteout cuts Route25MewScript short, before she
; leaves. She may be boxed in by the player, so she's gone after a fade.
	opentext
	farwritetext Route25CrystalMewEscapedText
	waitbutton
	closetext
	special FadeBlackQuickly
	special ReloadSpritesNoPalettes
	setevent EVENT_ROUTE_25_CRYSTAL_LEFT
	disappear ROUTE25_CRYSTAL
	pause 15
	special FadeInQuickly
	end

Route25CrystalBattle:
	opentext
	farwritetext Route25CrystalBeforeText
	waitbutton
	closetext
	checkevent EVENT_GOT_TOTODILE_FROM_ELM
	iftrue .Cyndaquil
	checkevent EVENT_GOT_SQUIRTLE_FROM_ELM
	iftrue .Cyndaquil
	checkevent EVENT_GOT_CHIKORITA_FROM_ELM
	iftrue .Totodile
	checkevent EVENT_GOT_BULBASAUR_FROM_ELM
	iftrue .Totodile
	loadtrainer CRYSTAL3, CRYSTAL3_CHIKORITA
	sjump .StartBattle

.Cyndaquil:
	loadtrainer CRYSTAL3, CRYSTAL3_CYNDAQUIL
	sjump .StartBattle

.Totodile:
	loadtrainer CRYSTAL3, CRYSTAL3_TOTODILE

.StartBattle:
	winlosstext Route25CrystalWinText, Route25CrystalLossText
	setlasttalked ROUTE25_CRYSTAL
	startbattle
; After a loss, reloadmapafterbattle whites the player out and ends the script.
; The event stays unset, so the scene plays again when they come back.
	ifequal LOSE, .Lost
	setevent EVENT_BEAT_CRYSTAL_CERULEAN_CAPE
.Lost:
	dontrestartmapmusic
	reloadmapafterbattle
	playmusic MUSIC_CRYSTAL_ENCOUNTER
	opentext
	farwritetext Route25CrystalAfterText
	waitbutton
	closetext
	turnobject ROUTE25_CRYSTAL, DOWN
	playmapmusic
	end

Route25MewScript:
	faceplayer
	checkevent EVENT_BEAT_CRYSTAL_CERULEAN_CAPE
	iffalse Route25CrystalMewScene
	opentext
	writetext Route25MewText
	cry MEW
	pause 15
	closetext
	loadvar VAR_BATTLETYPE, BATTLETYPE_FORCEITEM
	loadwildmon MEW, 60
	startbattle
; Mew leaves in any case. Check for a catch before reloadmapafterbattle, which
; runs .Objects again.
	special CheckCaughtWildMon
	iffalse .GotAway
	setevent EVENT_ROUTE_25_CAUGHT_MEW
	sjump .MewIsGone

.GotAway:
	setevent EVENT_ROUTE_25_MEW_ESCAPED

.MewIsGone:
	disappear ROUTE25_MEW
	reloadmapafterbattle
	pause 20
	special FadeOutMusic
	playmusic MUSIC_CRYSTAL_ENCOUNTER

; Mew can be caught anywhere on the cape. Crystal starts at (48, 7) and walks
; down next to the player.
	readvar VAR_XCOORD
	ifequal 46, .ApproachLeft
	ifequal 48, .ApproachRight
	sjump .ApproachVertically

.ApproachLeft:
	applymovement ROUTE25_CRYSTAL, Route25CrystalCaughtApproachLeftMovement
	sjump .ApproachVertically

.ApproachRight:
	applymovement ROUTE25_CRYSTAL, Route25CrystalCaughtApproachRightMovement

.ApproachVertically:
	readvar VAR_YCOORD
	ifequal 8, .ApproachDown1
	ifequal 9, .ApproachDown2
	ifequal 10, .ApproachDown3
	ifequal 11, .ApproachDown4
	ifequal 12, .ApproachDown5
	sjump .CrystalApproached

.ApproachDown1:
	applymovement ROUTE25_CRYSTAL, Route25CrystalCaughtApproachDown1Movement
	sjump .CrystalApproached

.ApproachDown2:
	applymovement ROUTE25_CRYSTAL, Route25CrystalCaughtApproachDown2Movement
	sjump .CrystalApproached

.ApproachDown3:
	applymovement ROUTE25_CRYSTAL, Route25CrystalCaughtApproachDown3Movement
	sjump .CrystalApproached

.ApproachDown4:
	applymovement ROUTE25_CRYSTAL, Route25CrystalCaughtApproachDown4Movement
	sjump .CrystalApproached

.ApproachDown5:
	applymovement ROUTE25_CRYSTAL, Route25CrystalCaughtApproachDown5Movement

.CrystalApproached:
	faceobject ROUTE25_CRYSTAL, PLAYER
	faceobject PLAYER, ROUTE25_CRYSTAL
	checkevent EVENT_ROUTE_25_CAUGHT_MEW
	iftrue .CaughtItText
	opentext
	farwritetext Route25CrystalMewEscapedText
	waitbutton
	closetext
	sjump .CrystalLeaves

.CaughtItText:
	opentext
	farwritetext Route25CrystalMewCaughtText
	waitbutton
	closetext

.CrystalLeaves:

; Place her next to the player, so she isn't deleted while walking off.
	writeobjectxy ROUTE25_CRYSTAL
	disappear ROUTE25_CRYSTAL
	appear ROUTE25_CRYSTAL
	readvar VAR_YCOORD
	ifequal 8, .ReturnUp1
	ifequal 9, .ReturnUp2
	ifequal 10, .ReturnUp3
	ifequal 11, .ReturnUp4
	ifequal 12, .ReturnUp5
	sjump .Leave

.ReturnUp1:
	applymovement ROUTE25_CRYSTAL, Route25CrystalCaughtReturnUp1Movement
	sjump .Leave

.ReturnUp2:
	applymovement ROUTE25_CRYSTAL, Route25CrystalCaughtReturnUp2Movement
	sjump .Leave

.ReturnUp3:
	applymovement ROUTE25_CRYSTAL, Route25CrystalCaughtReturnUp3Movement
	sjump .Leave

.ReturnUp4:
	applymovement ROUTE25_CRYSTAL, Route25CrystalCaughtReturnUp4Movement
	sjump .Leave

.ReturnUp5:
	applymovement ROUTE25_CRYSTAL, Route25CrystalCaughtReturnUp5Movement

.Leave:
	applymovement ROUTE25_CRYSTAL, Route25CrystalLeavesMovement
	setevent EVENT_ROUTE_25_CRYSTAL_LEFT
	disappear ROUTE25_CRYSTAL
	special RestartMapMusic
	end

TrainerCosplayerNoelle:
	trainer COSPLAYER, COSPLAYER6, EVENT_BEAT_COSPLAYER_NOELLE, CosplayerNoelleSeenText, CosplayerNoelleBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext CosplayerNoelleAfterBattleText
	waitbutton
	closetext
	end

TrainerJugglerSilas:
	trainer JUGGLER, SILAS, EVENT_BEAT_JUGGLER_SILAS, JugglerSilasSeenText, JugglerSilasBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext JugglerSilasAfterBattleText
	waitbutton
	closetext
	end

TrainerSchoolGirlNadia:
	trainer SCHOOL_GIRL, NADIA, EVENT_BEAT_SCHOOL_GIRL_NADIA, SchoolGirlNadiaSeenText, SchoolGirlNadiaBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext SchoolGirlNadiaAfterBattleText
	waitbutton
	closetext
	end

; Reuse Paige's existing defeat flag so completed battles stay completed.
TrainerDuelistPaige:
	trainer DUELIST, DUELIST_PAIGE, EVENT_BEAT_LASS_PAIGE, DuelistPaigeSeenText, DuelistPaigeBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext DuelistPaigeAfterBattleText
	waitbutton
	closetext
	end

TrainerHikerDustin:
	trainer HIKER, DUSTIN, EVENT_BEAT_HIKER_DUSTIN, HikerDustinSeenText, HikerDustinBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext HikerDustinAfterBattleText
	waitbutton
	closetext
	end

TrainerSupernerdPat:
	trainer SUPER_NERD, PAT, EVENT_BEAT_SUPER_NERD_PAT, SupernerdPatSeenText, SupernerdPatBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext SupernerdPatAfterBattleText
	waitbutton
	closetext
	end

TrainerCooltrainermKevin:
	faceplayer
	opentext
	checkevent EVENT_BEAT_COOLTRAINERM_KEVIN
	iftrue .AfterBattle
	checkevent EVENT_CLEARED_NUGGET_BRIDGE
	iftrue .AfterNuggetBridge
	writetext CooltrainermKevinRewardText
	buttonsound
	; give the prizes separately, in case only one fits
	checkevent EVENT_GOT_NUGGET_BRIDGE_SCOPE_LENS
	iftrue .GiveRareCandy
	verbosegiveitem SCOPE_LENS
	iffalse .NoRoomForPrize
	setevent EVENT_GOT_NUGGET_BRIDGE_SCOPE_LENS
.GiveRareCandy:
	verbosegiveitem RARE_CANDY
	iffalse .NoRoomForPrize
	setevent EVENT_CLEARED_NUGGET_BRIDGE
.AfterNuggetBridge:
	writetext CooltrainermKevinSeenText
	waitbutton
	closetext
	winlosstext CooltrainermKevinBeatenText, 0
	loadtrainer COOLTRAINERM, KEVIN
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_COOLTRAINERM_KEVIN
	opentext
.AfterBattle:
	writetext CooltrainermKevinAfterBattleText
	waitbutton
.NoRoomForPrize:
	closetext
	end

BillsHouseSign:
	jumptext BillsHouseSignText

Route25Protein:
	itemball PROTEIN

Route25HiddenPotion:
	hiddenitem POTION, EVENT_ROUTE_25_HIDDEN_POTION

Route25MewDriftMovement:
	slow_step RIGHT
	slow_step DOWN
	slow_step LEFT
	slow_step UP
	step_end

Route25CrystalLeavesMovement:
; She is back on the clearing's row, so she can leave to the west.
	step LEFT
	step LEFT
	step LEFT
	step LEFT
	step LEFT
	step LEFT
	step_end

Route25CrystalApproachMovement:
; From (player x - 5, 7) to right above the player.
	step RIGHT
	step RIGHT
	step RIGHT
	step RIGHT
	step RIGHT
	step_end

Route25CrystalFallbackMovement:
; (44, 7) -> (46, 7), overlooking the jetty steps
	step RIGHT
	step RIGHT
	step_end

Route25CrystalCaughtApproachLeftMovement:
; Player x=46: (48, 7) -> (47, 7), then approach down on their right.
	step LEFT
	step_end

Route25CrystalCaughtApproachRightMovement:
; Player x=48: (48, 7) -> (49, 7), then approach down on their right.
	step RIGHT
	step_end

Route25CrystalCaughtApproachDown1Movement:
	step DOWN
	step_end

Route25CrystalCaughtApproachDown2Movement:
	step DOWN
	step DOWN
	step_end

Route25CrystalCaughtApproachDown3Movement:
	step DOWN
	step DOWN
	step DOWN
	step_end

Route25CrystalCaughtApproachDown4Movement:
	step DOWN
	step DOWN
	step DOWN
	step DOWN
	step_end

Route25CrystalCaughtApproachDown5Movement:
	step DOWN
	step DOWN
	step DOWN
	step DOWN
	step DOWN
	step_end

Route25CrystalCaughtReturnUp1Movement:
	step UP
	step_end

Route25CrystalCaughtReturnUp2Movement:
	step UP
	step UP
	step_end

Route25CrystalCaughtReturnUp3Movement:
	step UP
	step UP
	step UP
	step_end

Route25CrystalCaughtReturnUp4Movement:
	step UP
	step UP
	step UP
	step UP
	step_end

Route25CrystalCaughtReturnUp5Movement:
	step UP
	step UP
	step UP
	step UP
	step UP
	step_end

MovementData_0x19efe8:
	big_step DOWN
	step_end

MovementData_0x19efea:
	big_step DOWN
	big_step DOWN
	step_end

MovementData_0x19efed:
	step UP
	step UP
	step UP
	step LEFT
	step LEFT
	step LEFT
	step_end

MovementData_0x19eff4:
	step UP
	step UP
	step LEFT
	step LEFT
	step LEFT
	step_end

MovementData_0x19effa:
	step DOWN
	step LEFT
	step_end

MovementData_0x19effd:
	step UP
	step LEFT
	step_end

MovementData_0x19f000:
	step LEFT
	step LEFT
	step LEFT
	step LEFT
	step LEFT
	step_end


Route25CrystalWinText:
	text "…That's it. I'm"
	line "done keeping"
	cont "score."
	done

Route25CrystalLossText:
	text "We'll settle this"
	line "another time."
	done




; Crystal's other text is in data/text/route25_cape.asm. The win and loss
; texts must be in this bank.

Route25MewText:
	text "Myuu?"
	done

Route25MistyDateText:
	text "MISTY: Aww! Why"
	line "did you have to"

	para "show up and bug us"
	line "now?"

	para "Do you know what"
	line "they call people"
	cont "like you?"

	para "Pests! You heard"
	line "me right, pest!"

	para "…"

	para "…Oh? Those BADGES"
	line "you have… Are they"
	cont "JOHTO GYM BADGES?"

	para "If you have eight,"
	line "you must be good."

	para "OK, then. Come to"
	line "CERULEAN GYM."

	para "I'll be happy to"
	line "take you on."

	para "I'm MISTY, the"
	line "GYM LEADER in"
	cont "CERULEAN."
	done

SchoolGirlNadiaSeenText:
	text "Beat the five of"
	line "us to win a"
	cont "fabulous prize!"

	para "I built my team to"
	line "surprise you."
	done

SchoolGirlNadiaBeatenText:
	text "Back to the"
	line "drawing board!"
	done

SchoolGirlNadiaAfterBattleText:
	text "A team is a group"
	line "project. Everyone"
	cont "needs a job."

	para "We need to work on"
	line "ours!"
	done

HikerDustinSeenText:
	text "I'm second!"
	line "Now it's serious!"
	done

HikerDustinBeatenText:
	text "How could I lose?"
	done

HikerDustinAfterBattleText:
	text "I still think my"
	line "#MON are the"
	cont "best!"

	para "All right… Yours"
	line "are pretty great,"
	cont "too."
	done

CosplayerNoelleSeenText:
	text "I'm No. 3!"

	para "My mascot costume"
	line "is ready for its"
	cont "big battle debut!"
	done

CosplayerNoelleBeatenText:
	text "Whoo! Good stuff."
	done

CosplayerNoelleAfterBattleText:
	text "It's really hot"
	line "inside this mascot"
	cont "head."

	para "I can barely see"
	line "out of it!"
	done

DuelistPaigeSeenText:
	text "So, you've bested"
	line "the other four"
	cont "challengers?"

	para "Impressive. But a"
	line "true duelist knows"
	cont "that victory"
	cont "requires more than"
	cont "strength."

	para "En garde! Let's"
	line "see if your skill"
	cont "matches your"
	cont "determination!"
	done

DuelistPaigeBeatenText:
	text "A flawless finish!"
	line "I concede!"
	done

DuelistPaigeAfterBattleText:
	text "Five victories"
	line "without a single"
	cont "defeat! You've"
	cont "certainly earned"
	cont "your prize."
	done

JugglerSilasSeenText:
	text "I'm No. 4!"
	line "Can you keep up"
	cont "with my juggling?"
	done

JugglerSilasBeatenText:
	text "Whoa! Everything's"
	line "falling!"
	done

JugglerSilasAfterBattleText:
	text "Four battles and"
	line "you haven't lost"
	cont "your rhythm!"

	para "That's a tough act"
	line "to follow."
	done

SupernerdPatSeenText:
	text "Mufufufu…"

	para "I have nothing to"
	line "do with the five"
	cont "other trainers."

	para "I waited here to"
	line "beat you when you"

	para "were tired out by"
	line "all the battles."
	done

SupernerdPatBeatenText:
	text "Aren't you tired"
	line "at all?"
	done

SupernerdPatAfterBattleText:
	text "I'm sorry… I won't"
	line "cheat anymore…"
	done

CooltrainermKevinRewardText:
	text "You took on one"
	line "more battle than"

	para "you expected, but"
	line "you won anyway."

	para "As promised, you"
	line "win a prize!"
	done

CooltrainermKevinSeenText:
	text "But after seeing"
	line "how you battle, I"

	para "want to see how"
	line "I'll fare."

	para "How about it? Let"
	line "me take you on."
	done

CooltrainermKevinBeatenText:
	text "I've never had a"
	line "battle this good!"
	done

CooltrainermKevinAfterBattleText:
	text "That was a great"
	line "battle!"

	para "You and your #-"
	line "MON are truly out-"
	cont "standing!"
	done

BillsHouseSignText:
	text "SEA COTTAGE"
	line "BILL'S HOUSE"
	done

; unused
	text "BILL'S HOUSE"
	done

Route25_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 47,  5, BILLS_HOUSE, 1

	def_coord_events
	coord_event 42,  6, SCENE_ROUTE25_MISTYS_DATE, Route25MistyDate1Script
	coord_event 42,  7, SCENE_ROUTE25_MISTYS_DATE, Route25MistyDate2Script
; The only way to the cape leads over one of these two tiles.
	coord_event 45,  6, -1, Route25MewAppearsScript
	coord_event 45,  7, -1, Route25MewAppearsScript
; Top row of the jetty. Route25MewScript covers players who come from the
; shore.
	coord_event 46,  8, -1, Route25CrystalApproachScript46
	coord_event 47,  8, -1, Route25CrystalApproachScript47
	coord_event 48,  8, -1, Route25CrystalApproachScript48
	coord_event 49,  8, -1, Route25CrystalApproachScript49

	def_bg_events
	bg_event 45,  5, BGEVENT_READ, BillsHouseSign
	bg_event  4,  5, BGEVENT_ITEM, Route25HiddenPotion

	def_object_events
	object_event 46,  9, SPRITE_MISTY, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_ROUTE_25_MISTY_BOYFRIEND
	object_event 46, 10, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_ROUTE_25_MISTY_BOYFRIEND
	object_event 12,  8, SPRITE_SCHOOL_GIRL, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerSchoolGirlNadia, -1
	object_event 16, 11, SPRITE_HIKER, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_TRAINER, 3, TrainerHikerDustin, -1
	object_event 21,  8, SPRITE_COSPLAYER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 3, TrainerCosplayerNoelle, -1
	object_event 26,  8, SPRITE_JUGGLER_NEW, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerJugglerSilas, -1
	object_event 28,  4, SPRITE_DUELIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 2, TrainerDuelistPaige, -1
	object_event 31,  7, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_TRAINER, 1, TrainerSupernerdPat, -1
	object_event 37,  8, SPRITE_COOLTRAINER_M_NEW, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, TrainerCooltrainermKevin, -1
	object_event 32,  4, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route25Protein, EVENT_ROUTE_25_PROTEIN
	object_event 48,  7, SPRITE_CRYSTAL, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, Route25CrystalScript, EVENT_ROUTE_25_CRYSTAL
	object_event 48, 10, SPRITE_MEW, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_PINK, OBJECTTYPE_SCRIPT, 0, Route25MewScript, EVENT_ROUTE_25_MEW
