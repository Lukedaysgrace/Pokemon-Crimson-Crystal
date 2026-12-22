; The Psychic Club. Made by tools/tcg/duelists.py from the original game.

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
	text "Hi, I'm Robert!"
	line "I'm a member of"
	cont "the Psychic Club."

	para "My Ghost Deck is"
	line "really strong! It"
	cont "doesn't have any"
	cont "weaknesses, and"
	cont "it's difficult for"
	cont "opponents' attacks"
	cont "to cause damage!"

	para "Would you like to"
	line "duel me?"

	para "Would you like to"
	line "duel Robert?"
	done

TcgRobertNoText:
	text "Oh, man! You're"
	line "boring! Won't"
	cont "anyone duel me?"
	done

TcgRobertYesText:
	text "A single match"
	line "with 4 prizes!"

	para "Come on, my"
	line "precious ghosts!"

	para "Let's make his"
	line "#MON disappear!"
	done

TcgRobertWonText:
	text "How could my Ghost"
	line "Deck lose!?!"
	done

TcgRobertAfterText:
	text "I won't lose next"
	line "time! Let's duel"
	cont "again!"
	done

TcgRobertLostText:
	text "I told you my"
	line "Ghost Deck was"
	cont "strong! Please"
	cont "duel me again"
	cont "sometime, OK? Bye!"
	done

TcgRobertAgainText:
	text "Hi, I'm Robert!"
	line "I'm a member of"
	cont "the Psychic Club."

	para "My Ghost Deck is"
	line "really strong! It"
	cont "doesn't have any"
	cont "weaknesses, and"
	cont "it's difficult for"
	cont "opponents' attacks"
	cont "to cause damage!"

	para "Would you like to"
	line "duel me?"

	para "Would you like to"
	line "duel Robert?"
	done

TcgDanielAskText:
	text "Murray finally"
	line "came up with a new"
	cont "strategy. He's in"
	cont "a very good mood,"
	cont "so he'll probably"
	cont "duel you now. By"
	cont "the way, Would you"
	cont "duel me?"

	para "Would you like to"
	line "duel Daniel?"
	done

TcgDanielNoText:
	text "Are you afraid to"
	line "duel? Well, not"
	cont "that I care!"
	done

TcgDanielYesText:
	text "Let's play with 4"
	line "Prizes. OK, here"
	cont "we go!"
	done

TcgDanielWonText:
	text "You're no ordinary"
	line "player if you can"
	cont "defeat me!"
	done

TcgDanielAfterText:
	text "Next time we play,"
	line "I'm going to win!"
	done

TcgDanielLostText:
	text "You're still not"
	line "good enough to"
	cont "defeat me! I'll"
	cont "duel you any time"
	cont "you want."
	done

TcgDanielAgainText:
	text "Murray finally"
	line "came up with a new"
	cont "strategy. He's in"
	cont "a very good mood,"
	cont "so he'll probably"
	cont "duel you now. By"
	cont "the way, Would you"
	cont "duel me?"

	para "Would you like to"
	line "duel Daniel?"
	done

TcgStephanieAskText:
	text "I can see the"
	line "future… You cannot"
	cont "defeat me. But if"
	cont "you win 2 Medals,"
	cont "maybe… Then… I"
	cont "would duel you…"

	para "Would you like to"
	line "duel Stephanie?"
	done

TcgStephanieNoText:
	text "Yes, I understand."
	line "Losing is scary,"
	cont "isn't it?"
	done

TcgStephanieYesText:
	text "OK, a single Match"
	line "with 4 Prizes!"

	para "Here we go!"
	done

TcgStephanieWonText:
	text "I can't believe my"
	line "prediction was"
	cont "wrong…"
	done

TcgStephanieAfterText:
	text "I see a vision…"
	line "You're dueling me"
	cont "again."
	done

TcgStephanieLostText:
	text "I told you that"
	line "you would lose… I"
	cont "have the ability"
	cont "to foretell the"
	cont "future! I see a"
	cont "vision… You're"
	cont "dueling me again!"
	done

TcgStephanieAgainText:
	text "I can see the"
	line "future… You cannot"
	cont "defeat me. But if"
	cont "you win 2 Medals,"
	cont "maybe… Then… I"
	cont "would duel you…"

	para "Would you like to"
	line "duel Stephanie?"
	done

TcgMurrayAskText:
	text "Hi, I'm Murray,"
	line "Master of the"
	cont "Psychic Club."

	para "You're the one"
	line "who's visiting the"
	cont "Clubs to win the"
	cont "Medals. How do I"
	cont "know this? Because"
	cont "I'm Psychic! OK,"
	cont "let me test my new"
	cont "card strategy…"

	para "against your deck!"
	line "Are you ready?"

	para "Would you like to"
	line "duel Murray?"
	done

TcgMurrayNoText:
	text "OK. Come back when"
	line "you're ready."
	done

TcgMurrayYesText:
	text "When you duel me,"
	line "it's for 6 Prizes."

	para "Shall we start"
	line "then!?!"
	done

TcgMurrayWonText:
	text "Huh!?! I lost!"
	line "Hmmmm… Well, you"
	cont "must be pretty"
	cont "good if you're"
	cont "trying to inherit"
	cont "the Legendary"
	cont "#MON Cards."

	para "Here, take this"
	line "Psychic Medal."
	done

TcgMurrayAfterText:
	text "I'll think of a"
	line "new strategy, so"
	cont "come see me again!"

	para "I'll be waiting!"
	line "Ha ha ha ha ha…"
	done

TcgMurrayLostText:
	text "It seems you"
	line "weren't really"
	cont "ready. If you keep"
	cont "playing like that,"
	cont "You'll only"
	cont "inherit the"
	cont "Legendary #MON"
	cont "Cards in your"
	cont "dreams!"
	done

TcgMurrayAgainText:
	text "Hi! It's you"
	line "again. Are you"
	cont "ready for a duel?"

	para "Would you like to"
	line "duel Murray?"
	done

TcgMurrayLockedText:
	text "Let me see… if"
	line "this happens… then"
	cont "that… so… ummm…"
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
