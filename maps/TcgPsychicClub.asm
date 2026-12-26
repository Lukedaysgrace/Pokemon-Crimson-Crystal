; The Psychic Club.

	object_const_def
	const TCGPSYCHICCLUB_ROBERT
	const TCGPSYCHICCLUB_DANIEL
	const TCGPSYCHICCLUB_STEPHANIE
	const TCGPSYCHICCLUB_MURRAY

TcgPsychicClub_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TcgRobertScript:
	card_duelist TcgRobert, TCG_GHOST_DECK

TcgDanielScript:
	card_duelist TcgDaniel, TCG_NAP_TIME_DECK

TcgStephanieScript:
	card_duelist TcgStephanie, TCG_STRANGE_POWER_DECK

TcgMurrayScript:
	card_club_master TcgMurray, TCG_STRANGE_PSYSHOCK_DECK, TCG_GHOST_DECK, TCG_NAP_TIME_DECK, TCG_STRANGE_POWER_DECK

TcgRobertAskText:
	text "BOO! …Nothing? Not"
	line "even a flinch?"

	para "My ghosts will do"
	line "better. Duel me?"
	done

TcgRobertNoText:
	text "Now who's scared?"
	done

TcgRobertYesText:
	text "4 Prizes! Lights"
	line "off!"
	done

TcgRobertWonText:
	text "You saw right"
	line "through us!"
	done

TcgRobertAfterText:
	text "I'll get you next"
	line "time. From behind."
	done

TcgRobertLostText:
	text "BOO! Told you!"
	done

TcgRobertAgainText:
	text "B… You saw me"
	line "coming, didn't you?"

	para "Duel me?"
	done

TcgDanielAskText:
	text "Zz… Oh. A visitor."
	line "My deck puts"
	cont "everyone to sleep."
	cont "Even me."

	para "Duel?"
	done

TcgDanielNoText:
	text "Fine by me… zz…"
	done

TcgDanielYesText:
	text "4 Prizes… Wake me"
	line "if I win."
	done

TcgDanielWonText:
	text "Nnh? Is it over?"
	done

TcgDanielAfterText:
	text "I'll sleep on it."
	done

TcgDanielLostText:
	text "I won? In my"
	line "sleep?"
	done

TcgDanielAgainText:
	text "Five more min… Oh."
	line "It's you."

	para "Duel?"
	done

TcgStephanieAskText:
	text "You'll say yes. I"
	line "saw it in my tea"
	cont "this morning."

	para "Duel me?"
	done

TcgStephanieNoText:
	text "Hm. I must have"
	line "used the wrong"
	cont "cup."
	done

TcgStephanieYesText:
	text "As foretold. 4"
	line "Prizes."
	done

TcgStephanieWonText:
	text "The tea said"
	line "nothing about"
	cont "this!"
	done

TcgStephanieAfterText:
	text "You'll be back."
	line "That part is never"
	cont "wrong."
	done

TcgStephanieLostText:
	text "As foretold!"
	done

TcgStephanieAgainText:
	text "You're three"
	line "minutes late."

	para "Duel me?"
	done

TcgMurrayAskText:
	text "If you play that,"
	line "I do this, and…"
	cont "Oh! You're here"
	cont "already."

	para "I'm Murray. I've"
	line "planned 14 ways"
	cont "this ends."

	para "Duel me?"
	done

TcgMurrayNoText:
	text "That was number"
	line "nine."
	done

TcgMurrayYesText:
	text "6 Prizes. Don't"
	line "tell me your move."
	cont "I know it."
	done

TcgMurrayWonText:
	text "Number 15! There"
	line "was a number 15!"

	para "Take the PSYCHIC"
	line "MEDAL, before I"
	cont "plan for that,"
	cont "too."
	done

TcgMurrayAfterText:
	text "Now, if I'd played"
	line "it the other way…"
	done

TcgMurrayLostText:
	text "Number three. A"
	line "classic."
	done

TcgMurrayAgainText:
	text "I'm up to 30"
	line "endings now."

	para "Duel me?"
	done

TcgMurrayLockedText:
	text "…then this, so"
	line "that…"

	para "Beat any two of my"
	line "members. I need"
	cont "time to plan."
	done

TcgMurrayMedalText:
	text "<PLAYER> received"
	line "the PSYCHIC MEDAL!"
	done

TcgPsychicClub_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  6, 13, TCG_PSYCHIC_CLUB_ENTRANCE, 3
	warp_event  7, 13, TCG_PSYCHIC_CLUB_ENTRANCE, 4

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  9, 10, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, TcgRobertScript, -1
	object_event  4,  4, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, TcgDanielScript, -1
	object_event 11,  6, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgStephanieScript, -1
	object_event  6,  3, SPRITE_LASS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_PINK, OBJECTTYPE_SCRIPT, 0, TcgMurrayScript, -1
