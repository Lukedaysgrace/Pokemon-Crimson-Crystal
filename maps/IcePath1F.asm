	object_const_def ; object_event constants
	const ICEPATH1F_POKE_BALL1
	const ICEPATH1F_POKE_BALL2
	const ICEPATH1F_POKE_BALL3
	const ICEPATH1F_CRYSTAL

IcePath1F_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_OBJECTS, .InitializeCrystal

.InitializeCrystal:
	checkevent EVENT_CRYSTAL_ICE_PATH_INITIALIZED
	iftrue .Done
	setevent EVENT_ICE_PATH_CRYSTAL
	clearevent EVENT_BEAT_CRYSTAL_ICE_PATH
	setevent EVENT_CRYSTAL_ICE_PATH_INITIALIZED
.Done:
	return

IcePath1FHMWaterfall:
	itemball HM_WATERFALL

IcePath1FPPUp:
	itemball PP_UP

IcePath1FProtein:
	itemball PROTEIN

IcePath1FCrystalScene:
	checkevent EVENT_BEAT_CRYSTAL_ICE_PATH
	iftrue .Done
	clearevent EVENT_ICE_PATH_CRYSTAL
	appear ICEPATH1F_CRYSTAL
	special FadeOutMusic
	turnobject PLAYER, UP
	playmusic MUSIC_CRYSTAL_ENCOUNTER
	applymovement ICEPATH1F_CRYSTAL, IcePath1FCrystalApproachMovement
	opentext
	writetext IcePath1FCrystalBeforeText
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
	loadtrainer CRYSTAL2, CRYSTAL2_4_CHIKORITA
	sjump .StartBattle

.Cyndaquil:
	loadtrainer CRYSTAL2, CRYSTAL2_4_CYNDAQUIL
	sjump .StartBattle

.Totodile:
	loadtrainer CRYSTAL2, CRYSTAL2_4_TOTODILE

.StartBattle:
	winlosstext IcePath1FCrystalWinText, IcePath1FCrystalLossText
	setlasttalked ICEPATH1F_CRYSTAL
	startbattle
	dontrestartmapmusic
	reloadmapafterbattle
	playmusic MUSIC_CRYSTAL_ENCOUNTER
	opentext
	writetext IcePath1FCrystalAfterText
	waitbutton
	closetext
	setevent EVENT_BEAT_CRYSTAL_ICE_PATH
	applymovement ICEPATH1F_CRYSTAL, IcePath1FCrystalLeaveMovement
	disappear ICEPATH1F_CRYSTAL
	setevent EVENT_ICE_PATH_CRYSTAL
	playmapmusic
.Done:
	end

IcePath1FCrystalApproachMovement:
	set_sliding
	fast_slide_step DOWN
	fast_slide_step DOWN
	fast_slide_step DOWN
	remove_sliding
	step_end

IcePath1FCrystalLeaveMovement:
	step LEFT
	step LEFT
	step UP
	set_sliding
	fast_slide_step UP
	fast_slide_step UP
	remove_sliding
	step_end

IcePath1FCrystalBeforeText:
	text "CRYSTAL: Whoa!"

	para "…Hi, <PLAYER>."
	line "I meant to slide"
	cont "in like that."

	para "I can't feel my"
	line "fingers, and"
	cont "BLACKTHORN's right"
	cont "there."

	para "But I'm not done"
	line "in here yet."

	para "Come on, a battle"
	line "will warm us up!"
	done

IcePath1FCrystalWinText:
	text "Again?!"

	para "…Fine. I'm keeping"
	line "score, you know."
	done

IcePath1FCrystalLossText:
	text "I finally got"
	line "you!"
	done

IcePath1FCrystalAfterText:
	text "I had a whole page"
	line "of notes on your"
	cont "team."

	para "I'm going to need"
	line "a second page."

	para "I'm staying here"
	line "for a while. There"
	cont "are #MON in"
	cont "this cave I"
	cont "haven't studied"
	cont "yet."

	para "Take care,"
	line "<PLAYER>. Watch"
	cont "your step!"
	done

IcePath1F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  4, 19, ROUTE_44, 1
	warp_event 36, 27, BLACKTHORN_CITY, 7
	warp_event 37,  5, ICE_PATH_B1F, 1
	warp_event 37, 13, ICE_PATH_B1F, 7

	def_coord_events
	coord_event 36, 23, -1, IcePath1FCrystalScene

	def_bg_events

	def_object_events
	object_event 31,  7, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, IcePath1FHMWaterfall, EVENT_GOT_HM07_WATERFALL
	object_event 32, 23, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, IcePath1FPPUp, EVENT_ICE_PATH_1F_PP_UP
	object_event 35,  9, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, IcePath1FProtein, EVENT_ICE_PATH_1F_PROTEIN
	object_event 36, 19, SPRITE_CRYSTAL, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_ICE_PATH_CRYSTAL
