	object_const_def ; object_event constants
	const CHERRYGROVEPOKECENTER1F_NURSE
	const CHERRYGROVEPOKECENTER1F_FISHER
	const CHERRYGROVEPOKECENTER1F_GENTLEMAN
	const CHERRYGROVEPOKECENTER1F_TEACHER
	const CHERRYGROVEPOKECENTER1F_CHANSEY
	const CHERRYGROVEPOKECENTER1F_CARD_GUIDE

CherrygrovePokecenter1F_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CherrygrovePokecenter1FNurseScript:
	jumpstd pokecenternurse

CherrygrovePokecenter1FChanseyScript:
	jumpstd pokecenterchansey

CherrygrovePokecenter1FFisherScript:
	jumptextfaceplayer CherrygrovePokecenter1FFisherText

CherrygrovePokecenter1FGentlemanScript:
	jumptextfaceplayer CherrygrovePokecenter1FGentlemanText

CherrygrovePokecenter1FTeacherScript:
	faceplayer
	opentext
	checkevent EVENT_GAVE_MYSTERY_EGG_TO_ELM
	iftrue .CommCenterOpen
	writetext CherrygrovePokecenter1FTeacherText
	waitbutton
	closetext
	end

.CommCenterOpen:
	writetext CherrygrovePokecenter1FTeacherText_CommCenterOpen
	waitbutton
	closetext
	end

; Temporary: the way to the card clubs, until the towns have doors for them
; (docs/tcg-port-progress.md)
CherrygrovePokecenter1FCardGuideScript:
	faceplayer
	opentext
	writetext CherrygrovePokecenter1FCardGuideText
	buttonsound
	writetext CherrygrovePokecenter1FCardGuideWhereText
	loadmenu .Menu1Header
	verticalmenu
	closewindow
	ifequal 1, .MasonLaboratory
	ifequal 2, .RockClubEntrance
	ifequal 3, .GrassClubEntrance
	ifequal 4, .LightningClubEntrance
	ifequal 5, .PsychicClubEntrance
	ifequal 6, .WaterClubEntrance
	ifequal 7, .More
.Cancel:
	closetext
	end

.More:
	loadmenu .Menu2Header
	verticalmenu
	closewindow
	ifequal 1, .FightingClubEntrance
	ifequal 2, .ScienceClubEntrance
	ifequal 3, .FireClubEntrance
	ifequal 4, .ChallengeHall
	ifequal 5, .PokemonDomeEntrance
	sjump .Cancel

.MasonLaboratory:
	closetext
	warpfacing UP, TCG_MASON_LABORATORY, 7, 13
	end
.RockClubEntrance:
	closetext
	warpfacing UP, TCG_ROCK_CLUB_ENTRANCE, 4, 7
	end
.GrassClubEntrance:
	closetext
	warpfacing UP, TCG_GRASS_CLUB_ENTRANCE, 4, 7
	end
.LightningClubEntrance:
	closetext
	warpfacing UP, TCG_LIGHTNING_CLUB_ENTRANCE, 4, 7
	end
.PsychicClubEntrance:
	closetext
	warpfacing UP, TCG_PSYCHIC_CLUB_ENTRANCE, 4, 7
	end
.WaterClubEntrance:
	closetext
	warpfacing UP, TCG_WATER_CLUB_ENTRANCE, 4, 7
	end
.FightingClubEntrance:
	closetext
	warpfacing UP, TCG_FIGHTING_CLUB_ENTRANCE, 4, 7
	end
.ScienceClubEntrance:
	closetext
	warpfacing UP, TCG_SCIENCE_CLUB_ENTRANCE, 4, 7
	end
.FireClubEntrance:
	closetext
	warpfacing UP, TCG_FIRE_CLUB_ENTRANCE, 4, 7
	end
.ChallengeHall:
	closetext
	warpfacing UP, TCG_CHALLENGE_HALL, 7, 14
	end
.PokemonDomeEntrance:
	closetext
	warpfacing UP, TCG_POKEMON_DOME_ENTRANCE, 7, 7
	end

.Menu1Header:
	db MENU_BACKUP_TILES
	menu_coords 0, 0, 17, 15
	dw .Menu1Data
	db 1

.Menu1Data:
	db STATICMENU_CURSOR
	db 7
	db "MASON'S LAB@"
	db "ROCK CLUB@"
	db "GRASS CLUB@"
	db "LIGHTNING CLUB@"
	db "PSYCHIC CLUB@"
	db "WATER CLUB@"
	db "MORE@"

.Menu2Header:
	db MENU_BACKUP_TILES
	menu_coords 0, 0, 17, 13
	dw .Menu2Data
	db 1

.Menu2Data:
	db STATICMENU_CURSOR
	db 6
	db "FIGHTING CLUB@"
	db "SCIENCE CLUB@"
	db "FIRE CLUB@"
	db "CHALLENGE HALL@"
	db "#MON DOME@"
	db "CANCEL@"

CherrygrovePokecenter1FCardGuideText:
	text "The CARD CLUBS"
	line "have no doors in"
	cont "town yet, but I"
	cont "can take you."

	para "Start with DR."
	line "MASON if you need"
	cont "a deck!"
	done

CherrygrovePokecenter1FCardGuideWhereText:
	text "Where to?"
	done

CherrygrovePokecenter1FFisherText:
	text "It's great. I can"
	line "store any number"

	para "of #MON, and"
	line "it's all free."
	done

CherrygrovePokecenter1FGentlemanText:
	text "That PC is free"
	line "for any trainer"
	cont "to use."
	done

CherrygrovePokecenter1FTeacherText:
	text "The COMMUNICATION"
	line "CENTER upstairs"
	cont "was just built."

	para "But they're still"
	line "finishing it up."
	done

CherrygrovePokecenter1FTeacherText_CommCenterOpen:
	text "The COMMUNICATION"
	line "CENTER upstairs"
	cont "was just built."

	para "I traded #MON"
	line "there already!"
	done

CherrygrovePokecenter1F_MapEvents:
	db 0, 0 ; filler

	db 3 ; warp events
	warp_event  3,  7, CHERRYGROVE_CITY, 2
	warp_event  4,  7, CHERRYGROVE_CITY, 2
	warp_event  0,  7, POKECENTER_2F, 1

	db 0 ; coord events

	db 0 ; bg events

	db 6 ; object events
	object_event  3,  1, SPRITE_NURSE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, CherrygrovePokecenter1FNurseScript, -1
	object_event  2,  3, SPRITE_FAT_GUY, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CherrygrovePokecenter1FFisherScript, -1
	object_event  8,  6, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, CherrygrovePokecenter1FGentlemanScript, -1
	object_event  1,  6, SPRITE_TEACHER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, CherrygrovePokecenter1FTeacherScript, -1
	object_event  4,  1, SPRITE_NURSE_CHANSEY, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CherrygrovePokecenter1FChanseyScript, -1
	object_event  6,  2, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, CherrygrovePokecenter1FCardGuideScript, -1
