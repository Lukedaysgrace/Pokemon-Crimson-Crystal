; Through the always-open doorway at the back of the Goldenrod Game Corner.
; Friendly Beast Triad tables: standard decks on the left and at the small
; table, stronger (mid-tier) decks at the right-hand table. Art: tools/triad_club/rooms.py.

	object_const_def ; object_event constants
	const GOLDENRODTRIADLOUNGE_HOST
	const GOLDENRODTRIADLOUNGE_SUPER_NERD
	const GOLDENRODTRIADLOUNGE_LASS
	const GOLDENRODTRIADLOUNGE_YOUNGSTER
	const GOLDENRODTRIADLOUNGE_POKEFAN_M
	const GOLDENRODTRIADLOUNGE_COOLTRAINER_F

GoldenrodTriadLounge_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

GoldenrodTriadLoungeHostScript:
	faceplayer
	opentext
	checkitem CARD_CASE
	iftrue .Practice
	writetext .StarterCaseText
	verbosegiveitem CARD_CASE
	iffalse .Done
	special InitializeBeastTriadCase
	writetext .StarterCardsText
	buttonsound
	writetext GoldenrodTriadLoungeHostText
	buttonsound
.Practice:
	writetext .PracticeText
	yesorno
	iffalse .Done
	closetext
	refreshscreen
	special BeastTriad
.Done:
	closetext
	end

.StarterCaseText:
	text "You play BEAST"
	line "TRIAD? Here, I've"
	cont "got a spare deck."
	done

.StarterCardsText:
	text "Your five cards"
	line "are ready to play."
	para "Use the CARD CASE"
	line "to edit your deck."
	done

.PracticeText:
	text "Care for a game?"
	line "Your cards are on"
	cont "the line."
	done

GoldenrodTriadLoungeSuperNerdScript:
	faceplayer
	opentext
	writetext GoldenrodTriadLoungeSuperNerdText
	yesorno
	iffalse GoldenrodTriadLoungeDeclined
	checkitem CARD_CASE
	iffalse GoldenrodTriadLoungeNoCardCase
	setval BEAST_TRIAD_TIER_STANDARD
	scall GoldenrodTriadLoungeMatch
	jumptext GoldenrodTriadLoungeSuperNerdAfterText

GoldenrodTriadLoungeLassScript:
	faceplayer
	opentext
	writetext GoldenrodTriadLoungeLassText
	yesorno
	iffalse GoldenrodTriadLoungeDeclined
	checkitem CARD_CASE
	iffalse GoldenrodTriadLoungeNoCardCase
	setval BEAST_TRIAD_TIER_STANDARD
	scall GoldenrodTriadLoungeMatch
	jumptext GoldenrodTriadLoungeLassAfterText

GoldenrodTriadLoungeYoungsterScript:
	faceplayer
	opentext
	writetext GoldenrodTriadLoungeYoungsterText
	yesorno
	iffalse GoldenrodTriadLoungeDeclined
	checkitem CARD_CASE
	iffalse GoldenrodTriadLoungeNoCardCase
	setval BEAST_TRIAD_TIER_STANDARD
	scall GoldenrodTriadLoungeMatch
	jumptext GoldenrodTriadLoungeYoungsterAfterText

GoldenrodTriadLoungePokefanMScript:
	faceplayer
	opentext
	writetext GoldenrodTriadLoungePokefanMText
	yesorno
	iffalse GoldenrodTriadLoungeDeclined
	checkitem CARD_CASE
	iffalse GoldenrodTriadLoungeNoCardCase
	setval BEAST_TRIAD_TIER_MID
	scall GoldenrodTriadLoungeMatch
	jumptext GoldenrodTriadLoungePokefanMAfterText

GoldenrodTriadLoungeCooltrainerFScript:
	faceplayer
	opentext
	writetext GoldenrodTriadLoungeCooltrainerFText
	yesorno
	iffalse GoldenrodTriadLoungeDeclined
	checkitem CARD_CASE
	iffalse GoldenrodTriadLoungeNoCardCase
	setval BEAST_TRIAD_TIER_MID
	scall GoldenrodTriadLoungeMatch
	jumptext GoldenrodTriadLoungeCooltrainerFAfterText

GoldenrodTriadLoungeMatch:
; wScriptVar: BEAST_TRIAD_TIER_*
	closetext
	refreshscreen
	special BeastTriadTiered
	closetext
	end

GoldenrodTriadLoungeDeclined:
	writetext GoldenrodTriadLoungeDeclinedText
	waitbutton
	closetext
	end

GoldenrodTriadLoungeNoCardCase:
	writetext GoldenrodTriadLoungeNoCardCaseText
	waitbutton
	closetext
	end

GoldenrodTriadLoungePosterScript:
	jumptext GoldenrodTriadLoungePosterText

GoldenrodTriadLoungeBindersScript:
	jumptext GoldenrodTriadLoungeBindersText

GoldenrodTriadLoungeBoosterRackScript:
	jumptext GoldenrodTriadLoungeBoosterRackText

GoldenrodTriadLoungeHostText:
	text "I'd start at one"
	line "of the tables on"
	cont "the left."

	para "The folks on the"
	line "right play with"
	cont "stronger cards."

	para "Beat someone and"
	line "you get to pick"
	cont "one of their five."

	para "Lose, and they'll"
	line "take the strongest"
	cont "one you brought."
	done

GoldenrodTriadLoungeSuperNerdText:
	text "I've memorized the"
	line "ranks of every"
	cont "single card."

	para "Doesn't mean I win."
	line "Play a round?"
	done

GoldenrodTriadLoungeSuperNerdAfterText:
	text "Hmm… I should have"
	line "led with my left"
	cont "corner card."
	done

GoldenrodTriadLoungeLassText:
	text "See those binders?"
	line "I've got a whole"
	cont "page of BUG cards."

	para "Want to play? I'm"
	line "still looking for"
	cont "a SCYTHER."
	done

GoldenrodTriadLoungeLassAfterText:
	text "Dad still calls"
	line "them all CATERPIE."

	para "Even SCIZOR."
	done

GoldenrodTriadLoungeYoungsterText:
	text "I won a card off"
	line "my big brother!"

	para "Wanna play before"
	line "he asks for it"
	cont "back?"
	done

GoldenrodTriadLoungeYoungsterAfterText:
	text "If my brother asks"
	line "where I am, tell"
	cont "him I went home."
	done

GoldenrodTriadLoungePokefanMText:
	text "Used to bring five"
	line "big hitters and"
	cont "call it a deck."

	para "Then I lost all"
	line "five in one night."
	cont "Care for a game?"
	done

GoldenrodTriadLoungePokefanMAfterText:
	text "I got four of 'em"
	line "back the next day."

	para "The fifth one's"
	line "still out there."
	done

GoldenrodTriadLoungeCooltrainerFText:
	text "A GRASS card gets"
	line "an extra point"
	cont "when it attacks a"
	cont "WATER card."

	para "Want to see what"
	line "one point can do?"
	done

GoldenrodTriadLoungeCooltrainerFAfterText:
	text "A tie won't flip"
	line "a card. One point"
	cont "is all it takes."
	done

GoldenrodTriadLoungeDeclinedText:
	text "Maybe later."
	done

GoldenrodTriadLoungeNoCardCaseText:
	text "You'll need a CARD"
	line "CASE first."

	para "Talk to the host"
	line "by the door."
	done

GoldenrodTriadLoungePosterText:
	text "A framed pair of"
	line "first-print cards."

	para "BEAST TRIAD: open"
	line "tables nightly!"
	done

GoldenrodTriadLoungeBindersText:
	text "Binders full of"
	line "traded cards."

	para "Some pages are"
	line "worn soft."
	done

GoldenrodTriadLoungeBoosterRackText:
	text "An empty card box."
	line "Someone's written"
	cont "SPARE SLEEVES"
	cont "across the lid."
	done

GoldenrodTriadLounge_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  7, 11, GOLDENROD_GAME_CORNER, 3
	warp_event  8, 11, GOLDENROD_GAME_CORNER, 3

	db 0 ; coord events

	db 6 ; bg events
	bg_event  0,  2, BGEVENT_UP, GoldenrodTriadLoungeBindersScript
	bg_event  1,  2, BGEVENT_UP, GoldenrodTriadLoungeBindersScript
	bg_event 14,  2, BGEVENT_UP, GoldenrodTriadLoungeBoosterRackScript
	bg_event 15,  2, BGEVENT_UP, GoldenrodTriadLoungeBoosterRackScript
	bg_event  3,  1, BGEVENT_UP, GoldenrodTriadLoungePosterScript
	bg_event 12,  1, BGEVENT_UP, GoldenrodTriadLoungePosterScript

	db 6 ; object events
	object_event 10, 10, SPRITE_RECEPTIONIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, GoldenrodTriadLoungeHostScript, -1
	object_event  2,  4, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, GoldenrodTriadLoungeSuperNerdScript, -1
	object_event  4,  6, SPRITE_LASS, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, GoldenrodTriadLoungeLassScript, -1
	object_event  6,  8, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, GoldenrodTriadLoungeYoungsterScript, -1
	object_event 13,  4, SPRITE_POKEFAN_M, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, GoldenrodTriadLoungePokefanMScript, -1
	object_event 11,  6, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, GoldenrodTriadLoungeCooltrainerFScript, -1
