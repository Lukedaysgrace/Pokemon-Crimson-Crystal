	object_const_def ; object_event constants
	const CHERRYGROVEPOKECENTER1F_NURSE
	const CHERRYGROVEPOKECENTER1F_FISHER
	const CHERRYGROVEPOKECENTER1F_GENTLEMAN
	const CHERRYGROVEPOKECENTER1F_TEACHER
	const CHERRYGROVEPOKECENTER1F_CHANSEY
	const CHERRYGROVEPOKECENTER1F_CARD_DUEL_TEST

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

; Temporary, for trying the card game (docs/tcg-port-progress.md)
CherrygrovePokecenter1FCardDuelTestScript:
	faceplayer
	opentext
	special CheckCardCollection
	iftrue .GotDeck
	writetext CherrygrovePokecenter1FCardDuelTestStarterText
	loadmenu .StarterMenuHeader
	verticalmenu
	closewindow
	ifequal 0, .No
	ifequal 4, .No
	addval -1 ; TCG_STARTER_*
	special CardStarterDeck
	verbosegiveitem DUEL_CASE
	writetext CherrygrovePokecenter1FCardDuelTestCaseText
	buttonsound
.GotDeck:
	writetext CherrygrovePokecenter1FCardDuelTestText
	loadmenu .MenuHeader
	verticalmenu
	closewindow
	ifequal 1, .Sam
	ifequal 2, .Aaron
	ifequal 3, .Matthew
	ifequal 4, .Gene
	ifequal 5, .Ronald
.No:
	writetext CherrygrovePokecenter1FCardDuelTestNoText
	waitbutton
	closetext
	end

card_duel_test: MACRO
	setval \1
	special CardDuel
	iffalse .Lost
	writetext CherrygrovePokecenter1FCardDuelTestWonText
	buttonsound
	setval \1
	special CardBoosters
	closetext
	end
ENDM

.Sam:
	setval TCG_SAMS_PRACTICE_DECK ; a guided duel, with decks of its own
	special CardDuel
	closetext
	end
.Aaron:
	card_duel_test TCG_LIGHTNING_AND_FIRE_DECK
.Matthew:
	card_duel_test TCG_HARD_POKEMON_DECK
.Gene:
	card_duel_test TCG_ROCK_CRUSHER_DECK
.Ronald:
	card_duel_test TCG_IM_RONALD_DECK

.Lost:
	writetext CherrygrovePokecenter1FCardDuelTestLostText
	waitbutton
	closetext
	end

.StarterMenuHeader:
	db MENU_BACKUP_TILES
	menu_coords 0, 2, 13, 11
	dw .StarterMenuData
	db 1

.StarterMenuData:
	db STATICMENU_CURSOR
	db 4
	db "CHARMANDER@"
	db "SQUIRTLE@"
	db "BULBASAUR@"
	db "CANCEL@"

.MenuHeader:
	db MENU_BACKUP_TILES
	menu_coords 0, 0, 11, 11
	dw .MenuData
	db 1

.MenuData:
	db STATICMENU_CURSOR
	db 5
	db "PRACTICE@"
	db "AARON@"
	db "MATTHEW@"
	db "GENE@"
	db "RONALD@"

CherrygrovePokecenter1FCardDuelTestStarterText:
	text "I'm testing the"
	line "card game."

	para "Which starter deck"
	line "would you like?"
	done

CherrygrovePokecenter1FCardDuelTestCaseText:
	text "Your decks and"
	line "your card album"
	cont "are in there."
	done

CherrygrovePokecenter1FCardDuelTestText:
	text "Who do you want"
	line "to duel?"
	done

CherrygrovePokecenter1FCardDuelTestNoText:
	text "Another time."
	done

CherrygrovePokecenter1FCardDuelTestWonText:
	text "You won the duel!"
	line "Here, some cards."
	done

CherrygrovePokecenter1FCardDuelTestLostText:
	text "You lost the duel."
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
	object_event  6,  2, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, CherrygrovePokecenter1FCardDuelTestScript, -1
