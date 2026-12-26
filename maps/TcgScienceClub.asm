; The Science Club.

	object_const_def
	const TCGSCIENCECLUB_JOSEPH
	const TCGSCIENCECLUB_DAVID
	const TCGSCIENCECLUB_ERIK
	const TCGSCIENCECLUB_RICK

TcgScienceClub_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TcgJosephScript:
	card_duelist TcgJoseph, TCG_FLYIN_POKEMON_DECK

TcgDavidScript:
	card_duelist TcgDavid, TCG_LOVELY_NIDORAN_DECK

TcgErikScript:
	card_duelist TcgErik, TCG_POISON_DECK

TcgRickScript:
	card_club_master TcgRick, TCG_WONDERS_OF_SCIENCE_DECK, TCG_FLYIN_POKEMON_DECK, TCG_LOVELY_NIDORAN_DECK, TCG_POISON_DECK

TcgJosephAskText:
	text "Lift, drag,"
	line "wingspan… You're on"
	cont "my runway!"

	para "Here to duel?"
	done

TcgJosephNoText:
	text "Then clear the"
	line "runway!"
	done

TcgJosephYesText:
	text "4 Prizes! Cleared"
	line "for takeoff!"
	done

TcgJosephWonText:
	text "Mayday! Mayday!"
	done

TcgJosephAfterText:
	text "Back to the wind"
	line "tunnel."
	done

TcgJosephLostText:
	text "A smooth landing!"
	done

TcgJosephAgainText:
	text "Runway's clear."

	para "Duel me?"
	done

TcgDavidAskText:
	text "This machine built"
	line "my perfect deck!"

	para "It also built a"
	line "toaster. Duel me?"
	done

TcgDavidNoText:
	text "Pass me that"
	line "wrench, then."
	done

TcgDavidYesText:
	text "4 Prizes."
	line "Switching on!"
	done

TcgDavidWonText:
	text "The screen says:"
	line "TOAST."
	done

TcgDavidAfterText:
	text "One screw left"
	line "over. That's"
	cont "normal, right?"
	done

TcgDavidLostText:
	text "It works! It"
	line "works!"
	done

TcgDavidAgainText:
	text "I found where the"
	line "screw goes."

	para "Duel me?"
	done

TcgErikAskText:
	text "Don't breathe in."
	line "I'm testing"
	cont "something."

	para "My deck works the"
	line "same way. Duel me?"
	done

TcgErikNoText:
	text "Wise. Wash your"
	line "hands, too."
	done

TcgErikYesText:
	text "4 Prizes. Watch"
	line "for symptoms!"
	done

TcgErikWonText:
	text "An antidote?!"
	line "Fascinating…"
	done

TcgErikAfterText:
	text "I'll need a"
	line "stronger sample."
	done

TcgErikLostText:
	text "Test result:"
	line "deadly."
	done

TcgErikAgainText:
	text "New formula! I"
	line "need a volunteer."

	para "Duel me?"
	done

TcgRickAskText:
	text "I am Rick. My"
	line "theory is that you"
	cont "can't beat me."

	para "A theory needs a"
	line "test. Shall we?"
	done

TcgRickNoText:
	text "Then the question"
	line "stays open."
	done

TcgRickYesText:
	text "6 Prizes. Let the"
	line "experiment begin!"
	done

TcgRickWonText:
	text "Theory disproved!"
	line "How wonderful!"

	para "Please accept the"
	line "SCIENCE MEDAL."
	done

TcgRickAfterText:
	text "One result proves"
	line "nothing. Come and"
	cont "repeat it!"
	done

TcgRickLostText:
	text "Just as predicted."
	line "I'd like more data,"
	cont "though."
	done

TcgRickAgainText:
	text "Ah, my best test"
	line "subject!"

	para "Shall we duel?"
	done

TcgRickLockedText:
	text "Proper order,"
	line "please."

	para "Beat any two of my"
	line "members. Then we'll"
	cont "experiment."
	done

TcgRickMedalText:
	text "<PLAYER> received"
	line "the SCIENCE MEDAL!"
	done

TcgScienceClub_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  6, 15, TCG_SCIENCE_CLUB_ENTRANCE, 3
	warp_event  7, 15, TCG_SCIENCE_CLUB_ENTRANCE, 4

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  5,  5, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgJosephScript, -1
	object_event 10,  2, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgDavidScript, -1
	object_event  3,  9, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgErikScript, -1
	object_event  2,  2, SPRITE_LASS, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgRickScript, -1
