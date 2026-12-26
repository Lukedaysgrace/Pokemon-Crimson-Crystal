; The Grass Club.

	object_const_def
	const TCGGRASSCLUB_BRITTANY
	const TCGGRASSCLUB_KRISTIN
	const TCGGRASSCLUB_HEATHER
	const TCGGRASSCLUB_NIKKI

TcgGrassClub_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TcgBrittanyScript:
	card_duelist TcgBrittany, TCG_ETCETERA_DECK

TcgKristinScript:
	card_duelist TcgKristin, TCG_FLOWER_GARDEN_DECK

TcgHeatherScript:
	card_duelist TcgHeather, TCG_KALEIDOSCOPE_DECK

TcgNikkiScript:
	card_club_master TcgNikki, TCG_FLOWER_POWER_DECK, TCG_ETCETERA_DECK, TCG_FLOWER_GARDEN_DECK, TCG_KALEIDOSCOPE_DECK

TcgBrittanyAskText:
	text "I'm on my break. It"
	line "started this"
	cont "morning."

	para "A duel isn't work,"
	line "is it?"
	done

TcgBrittanyNoText:
	text "Good. More break"
	line "for me."
	done

TcgBrittanyYesText:
	text "3 Prizes. Don't"
	line "make me stand up."
	done

TcgBrittanyWonText:
	text "That was"
	line "exhausting…"
	done

TcgBrittanyAfterText:
	text "I need a break"
	line "from my break."
	done

TcgBrittanyLostText:
	text "See? Rest pays"
	line "off!"
	done

TcgBrittanyAgainText:
	text "Still on my break."

	para "Duel me?"
	done

TcgKristinAskText:
	text "Careful, that's a"
	line "seedling! I grew"
	cont "my deck from seed,"
	cont "too."

	para "Want to see it"
	line "bloom?"
	done

TcgKristinNoText:
	text "Then hold this"
	line "watering can."
	done

TcgKristinYesText:
	text "3 Prizes. Let's get"
	line "our hands dirty."
	done

TcgKristinWonText:
	text "Pulled up by the"
	line "roots!"
	done

TcgKristinAfterText:
	text "I'll prune it and"
	line "try again."
	done

TcgKristinLostText:
	text "In full bloom!"
	done

TcgKristinAgainText:
	text "It's grown since"
	line "you saw it."

	para "Duel me?"
	done

TcgHeatherAskText:
	text "I can never pick"
	line "one kind of"
	cont "#MON, so I"
	cont "picked them all!"

	para "Want to see what"
	line "turns up?"
	done

TcgHeatherNoText:
	text "I can't decide,"
	line "either. Later,"
	cont "maybe?"
	done

TcgHeatherYesText:
	text "3 Prizes! Or… no,"
	line "3!"
	done

TcgHeatherWonText:
	text "Maybe too many"
	line "kinds?"
	done

TcgHeatherAfterText:
	text "I'll change one"
	line "card. Or ten."
	done

TcgHeatherLostText:
	text "Surprised? So am"
	line "I!"
	done

TcgHeatherAgainText:
	text "I've changed"
	line "everything again!"

	para "Duel me?"
	done

TcgNikkiAskText:
	text "Welcome. I'm Nikki."
	line "You were kind to"
	cont "my flowers, if not"
	cont "to my members."

	para "Shall we duel?"
	done

TcgNikkiNoText:
	text "Do stay and enjoy"
	line "the garden."
	done

TcgNikkiYesText:
	text "4 Prizes. Please"
	line "don't go easy on"
	cont "me. I won't."
	done

TcgNikkiWonText:
	text "How lovely! I"
	line "haven't lost that"
	cont "well in ages."

	para "Please wear the"
	line "GRASS MEDAL."
	done

TcgNikkiAfterText:
	text "The garden is"
	line "always open to"
	cont "you."
	done

TcgNikkiLostText:
	text "Forgive me. I grow"
	line "thorns when I"
	cont "duel."
	done

TcgNikkiAgainText:
	text "The flowers opened"
	line "when you came in."

	para "Shall we duel?"
	done

TcgNikkiLockedText:
	text "Please meet my"
	line "members first."

	para "Beat any two, and"
	line "I'll pour the tea."
	done

TcgNikkiMedalText:
	text "<PLAYER> received"
	line "the GRASS MEDAL!"
	done

TcgGrassClub_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  6, 15, TCG_GRASS_CLUB_ENTRANCE, 3
	warp_event  7, 15, TCG_GRASS_CLUB_ENTRANCE, 4

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  8, 11, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgBrittanyScript, -1
	object_event  2,  5, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, TcgKristinScript, -1
	object_event  7,  8, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_PINK, OBJECTTYPE_SCRIPT, 0, TcgHeatherScript, -1
	object_event  6,  2, SPRITE_LASS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, TcgNikkiScript, -1
