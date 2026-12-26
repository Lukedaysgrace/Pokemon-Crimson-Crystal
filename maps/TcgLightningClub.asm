; The Lightning Club.

	object_const_def
	const TCGLIGHTNINGCLUB_JENNIFER
	const TCGLIGHTNINGCLUB_NICHOLAS
	const TCGLIGHTNINGCLUB_BRANDON
	const TCGLIGHTNINGCLUB_ISAAC

TcgLightningClub_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TcgJenniferScript:
	card_duelist TcgJennifer, TCG_PIKACHU_DECK

TcgNicholasScript:
	card_duelist TcgNicholas, TCG_BOOM_BOOM_SELFDESTRUCT_DECK

TcgBrandonScript:
	card_duelist TcgBrandon, TCG_POWER_GENERATOR_DECK

TcgIsaacScript:
	card_club_master TcgIsaac, TCG_ZAPPING_SELFDESTRUCT_DECK, TCG_PIKACHU_DECK, TCG_BOOM_BOOM_SELFDESTRUCT_DECK, TCG_POWER_GENERATOR_DECK

TcgJenniferAskText:
	text "My deck is all"
	line "PIKACHU! Well, and"
	cont "cards to look"
	cont "after PIKACHU."

	para "Duel us?"
	done

TcgJenniferNoText:
	text "PIKACHU and I"
	line "aren't upset. Much."
	done

TcgJenniferYesText:
	text "4 Prizes! Go,"
	line "PIKACHU! And you,"
	cont "PIKACHU!"
	done

TcgJenniferWonText:
	text "PIKACHU! Are you"
	line "all right?!"
	done

TcgJenniferAfterText:
	text "It wants a"
	line "rematch. I can"
	cont "tell by the"
	cont "cheeks."
	done

TcgJenniferLostText:
	text "Cute AND strong!"
	done

TcgJenniferAgainText:
	text "PIKACHU remembers"
	line "you!"

	para "Duel us?"
	done

TcgNicholasAskText:
	text "My #MON go"
	line "BOOM. It isn't a"
	cont "mistake. It's the"
	cont "plan!"

	para "Want to see?"
	done

TcgNicholasNoText:
	text "Probably safest."
	done

TcgNicholasYesText:
	text "4 Prizes! Stand"
	line "back!"
	done

TcgNicholasWonText:
	text "Boom. But the"
	line "wrong way."
	done

TcgNicholasAfterText:
	text "I need a bigger"
	line "boom."
	done

TcgNicholasLostText:
	text "KABOOM! Worth it!"
	done

TcgNicholasAgainText:
	text "I've swept up since"
	line "last time."

	para "Ready to go BOOM"
	line "again?"
	done

TcgBrandonAskText:
	text "You there! Got a"
	line "minute? Got a"
	cont "deck?"

	para "Then you've got a"
	line "duel! Right?"
	done

TcgBrandonNoText:
	text "I'll pencil you in"
	line "for later!"
	done

TcgBrandonYesText:
	text "4 Prizes! Clock's"
	line "ticking!"
	done

TcgBrandonWonText:
	text "Power's out…"
	done

TcgBrandonAfterText:
	text "Give me ten"
	line "minutes to"
	cont "recharge!"
	done

TcgBrandonLostText:
	text "Ha! And I've got"
	line "another one at"
	cont "three!"
	done

TcgBrandonAgainText:
	text "Right on time!"

	para "Duel me?"
	done

TcgIsaacAskText:
	text "Lights! Music! I'm"
	line "Isaac, star of the"
	cont "LIGHTNING CLUB!"

	para "Care to share my"
	line "stage?"
	done

TcgIsaacNoText:
	text "The show can wait."
	line "The star, not so"
	cont "long."
	done

TcgIsaacYesText:
	text "4 Prizes! Roll the"
	line "thunder!"
	done

TcgIsaacWonText:
	text "They came to see"
	line "me, and you stole"
	cont "the show!"

	para "Take a bow. And"
	line "take the LIGHTNING"
	cont "MEDAL."
	done

TcgIsaacAfterText:
	text "Next time, I get"
	line "top billing."
	done

TcgIsaacLostText:
	text "Thank you! Thank"
	line "you! Same show"
	cont "tomorrow!"
	done

TcgIsaacAgainText:
	text "The crowd wants a"
	line "sequel!"

	para "Duel me?"
	done

TcgIsaacLockedText:
	text "No ticket, no"
	line "show!"

	para "Beat any two of my"
	line "members first."
	done

TcgIsaacMedalText:
	text "<PLAYER> received"
	line "the LIGHTNING"
	cont "MEDAL!"
	done

TcgLightningClub_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  6, 15, TCG_LIGHTNING_CLUB_ENTRANCE, 3
	warp_event  7, 15, TCG_LIGHTNING_CLUB_ENTRANCE, 4

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  7,  9, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgJenniferScript, -1
	object_event  3,  5, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, TcgNicholasScript, -1
	object_event 11,  6, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, TcgBrandonScript, -1
	object_event  6,  2, SPRITE_LASS, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, TcgIsaacScript, -1
