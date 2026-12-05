; Behind the poster switch in the Celadon Game Corner. The Grand Masters
; play the strongest decks in the game (BEAST_TRIAD_TIER_GRAND_MASTER), and
; the room only ever plays the Grand Master duel theme. Art: tools/triad_club/rooms.py.

	object_const_def ; object_event constants
	const CELADONTRIADVAULT_DOORMAN
	const CELADONTRIADVAULT_DUELIST
	const CELADONTRIADVAULT_HEX_MANIAC
	const CELADONTRIADVAULT_MYSTICALMAN
	const CELADONTRIADVAULT_GRANNY

CeladonTriadVault_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CeladonTriadVaultDoormanScript:
	jumptextfaceplayer CeladonTriadVaultDoormanText

CeladonTriadVaultDuelistScript:
	faceplayer
	opentext
	writetext CeladonTriadVaultDuelistText
	yesorno
	iffalse CeladonTriadVaultDeclined
	checkitem CARD_CASE
	iffalse CeladonTriadVaultNoCardCase
	scall CeladonTriadVaultMatch
	jumptext CeladonTriadVaultDuelistAfterText

CeladonTriadVaultHexManiacScript:
	faceplayer
	opentext
	writetext CeladonTriadVaultHexManiacText
	yesorno
	iffalse CeladonTriadVaultDeclined
	checkitem CARD_CASE
	iffalse CeladonTriadVaultNoCardCase
	scall CeladonTriadVaultMatch
	jumptext CeladonTriadVaultHexManiacAfterText

CeladonTriadVaultMysticalmanScript:
	faceplayer
	opentext
	writetext CeladonTriadVaultMysticalmanText
	yesorno
	iffalse CeladonTriadVaultDeclined
	checkitem CARD_CASE
	iffalse CeladonTriadVaultNoCardCase
	scall CeladonTriadVaultMatch
	jumptext CeladonTriadVaultMysticalmanAfterText

CeladonTriadVaultGrannyScript:
	faceplayer
	opentext
	writetext CeladonTriadVaultGrannyText
	yesorno
	iffalse CeladonTriadVaultDeclined
	checkitem CARD_CASE
	iffalse CeladonTriadVaultNoCardCase
	scall CeladonTriadVaultMatch
	jumptext CeladonTriadVaultGrannyAfterText

CeladonTriadVaultMatch:
	closetext
	refreshscreen
	setval BEAST_TRIAD_TIER_GRAND_MASTER
	special BeastTriadTiered
	closetext
	end

CeladonTriadVaultDeclined:
	writetext CeladonTriadVaultDeclinedText
	waitbutton
	closetext
	end

CeladonTriadVaultNoCardCase:
	writetext CeladonTriadVaultNoCardCaseText
	waitbutton
	closetext
	end

CeladonTriadVaultTrophyScript:
	jumptext CeladonTriadVaultTrophyText

CeladonTriadVaultPortraitScript:
	jumptext CeladonTriadVaultPortraitText

CeladonTriadVaultDoormanText:
	text "You got the door"
	line "open. Good."

	para "Beat a GRAND"
	line "MASTER and you"
	cont "get first pick of"
	cont "their five cards."

	para "If they beat you,"
	line "they'll take the"
	cont "strongest card"
	cont "you brought."
	done

CeladonTriadVaultDuelistText:
	text "My favorite cards"
	line "all have one bad"
	cont "side."

	para "Care for a game?"
	line "See if I let you"
	cont "get at it."
	done

CeladonTriadVaultDuelistAfterText:
	text "Nobody can flip a"
	line "card from off the"
	cont "board."

	para "That's why I like"
	line "the corners."
	done

CeladonTriadVaultHexManiacText:
	text "Shh. My cards are"
	line "arguing over who"
	cont "gets to go first."

	para "Play me? One of"
	line "them's dying to"
	cont "see you lose."
	done

CeladonTriadVaultHexManiacAfterText:
	text "Fufu… The cards"
	line "are never wrong."
	cont "Only early."
	done

CeladonTriadVaultMysticalmanText:
	text "I've got a card"
	line "wedged under the"
	cont "table leg."

	para "That's the only"
	line "card here I won't"
	cont "risk. One game?"
	done

CeladonTriadVaultMysticalmanAfterText:
	text "That's my oldest"
	line "card under there."

	para "Still holds up"
	line "better than I do."
	done

CeladonTriadVaultGrannyText:
	text "I've been playing"
	line "since your folks"
	cont "were in diapers."

	para "One game, dearie?"
	done

CeladonTriadVaultGrannyAfterText:
	text "Come back and keep"
	line "an old lady sharp."
	done

CeladonTriadVaultDeclinedText:
	text "Suit yourself."
	done

CeladonTriadVaultNoCardCaseText:
	text "No CARD CASE?"

	para "Talk to the host"
	line "in GOLDENROD's"
	cont "TRIAD LOUNGE."
	done

CeladonTriadVaultTrophyText:
	text "Gold cups from"
	line "decades of GRAND"
	cont "MASTER finals."
	done

CeladonTriadVaultPortraitText:
	text "Portraits of past"
	line "GRAND MASTERS."

	para "One of them looks"
	line "like the doorman."
	done

CeladonTriadVault_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  7, 11, CELADON_GAME_CORNER, 3
	warp_event  8, 11, CELADON_GAME_CORNER, 3

	db 0 ; coord events

	db 6 ; bg events
	bg_event  0,  2, BGEVENT_UP, CeladonTriadVaultTrophyScript
	bg_event  1,  2, BGEVENT_UP, CeladonTriadVaultTrophyScript
	bg_event 14,  2, BGEVENT_UP, CeladonTriadVaultTrophyScript
	bg_event 15,  2, BGEVENT_UP, CeladonTriadVaultTrophyScript
	bg_event  5,  1, BGEVENT_UP, CeladonTriadVaultPortraitScript
	bg_event 10,  1, BGEVENT_UP, CeladonTriadVaultPortraitScript

	db 5 ; object events
	object_event  9, 10, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, CeladonTriadVaultDoormanScript, -1
	object_event  5,  4, SPRITE_DUELIST, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CeladonTriadVaultDuelistScript, -1
	object_event 10,  4, SPRITE_HEX_MANIAC, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_PURPLE, OBJECTTYPE_SCRIPT, 0, CeladonTriadVaultHexManiacScript, -1
	object_event  2,  6, SPRITE_MYSTICALMAN, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, CeladonTriadVaultMysticalmanScript, -1
	object_event 13,  6, SPRITE_GRANNY, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, CeladonTriadVaultGrannyScript, -1
