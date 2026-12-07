	object_const_def ; object_event constants
	const POKECOMCENTERADMINOFFICEMOBILE_SCIENTIST1
	const POKECOMCENTERADMINOFFICEMOBILE_SCIENTIST2
	const POKECOMCENTERADMINOFFICEMOBILE_SCIENTIST3

PokecomCenterAdminOfficeMobile_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

PokecomCenterAdminOfficeMobileScientist1Script:
	jumptextfaceplayer PokecomCenterAdminOfficeMobileScientist1Text

PokecomCenterAdminOfficeMobileScientist2Script:
	jumptextfaceplayer PokecomCenterAdminOfficeMobileScientist2Text

PokecomCenterAdminOfficeMobileScientist3Script:
	jumptextfaceplayer PokecomCenterAdminOfficeMobileScientist3Text

PokecomCenterAdminOfficeMobileComputer1:
	jumptext PokecomCenterAdminOfficeMobileTrainingNotes

PokecomCenterAdminOfficeMobileComputer2:
	jumptext PokecomCenterAdminOfficeMobileTypeNotes

PokecomCenterAdminOfficeMobileComputer3:
	jumptext PokecomCenterAdminOfficeMobileRelayNotes

PokecomCenterAdminOfficeMobileScientist1Text:
	text "Two #MON of the"
	line "same species and"
	cont "level can have"
	cont "different stats."

	para "They have natural"
	line "differences, and"
	cont "battles build Stat"
	cont "EXP over time."

	para "That's why I take"
	line "notes before and"
	cont "after training."
	done

PokecomCenterAdminOfficeMobileScientist2Text:
	text "High stats help,"
	line "but type matters."

	para "A sturdy ROCK type"
	line "can still take a"
	cont "big hit from a"
	cont "WATER move."

	para "I study how a team"
	line "can cover each"
	cont "other's weak side."
	done

PokecomCenterAdminOfficeMobileScientist3Text:
	text "I calibrate the"
	line "STAT RELAY. It's"
	cont "the big machine on"
	cont "the right in the"
	cont "main hall."

	para "It moves all the"
	line "donor's Stat EXP"
	cont "to a teammate."

	para "The donor gives up"
	line "that training."
	cont "Extra Stat EXP"
	cont "past the limit is"
	cont "lost in transfer."
	done

PokecomCenterAdminOfficeMobileTrainingNotes:
	text "Training notes"
	line "Battles build"
	cont "Stat EXP for HP,"
	cont "ATTACK, DEFENSE,"
	cont "SPEED and SPECIAL."

	para "SPECIAL training"
	line "raises SPCL.ATK"
	cont "and SPCL.DEF."
	done

PokecomCenterAdminOfficeMobileTypeNotes:
	text "Matchup notes"
	line "For two types,"
	cont "both affect how"
	cont "hard a move hits."

	para "One type can make"
	line "up for the other's"
	cont "weakness."
	done

PokecomCenterAdminOfficeMobileRelayNotes:
	text "STAT RELAY manual"
	line "Put two #MON in"
	cont "your party. Choose"
	cont "a donor and a"
	cont "recipient."

	para "Both keep their"
	line "level and regular"
	cont "EXP. The RELAY"
	cont "only moves Stat"
	cont "EXP."
	done

PokecomCenterAdminOfficeMobile_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  0, 31, GOLDENROD_POKECENTER_1F, 3
	warp_event  1, 31, GOLDENROD_POKECENTER_1F, 3

	db 0 ; coord events

	db 3 ; bg events
	bg_event  6, 26, BGEVENT_UP, PokecomCenterAdminOfficeMobileComputer1
	bg_event  6, 28, BGEVENT_UP, PokecomCenterAdminOfficeMobileComputer2
	bg_event  3, 26, BGEVENT_UP, PokecomCenterAdminOfficeMobileComputer3

	db 3 ; object events
	object_event  4, 28, SPRITE_SCIENTIST, SPRITEMOVEDATA_WALK_UP_DOWN, 0, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, PokecomCenterAdminOfficeMobileScientist1Script, -1
	object_event  7, 27, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, PokecomCenterAdminOfficeMobileScientist2Script, -1
	object_event  7, 29, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, PokecomCenterAdminOfficeMobileScientist3Script, -1
