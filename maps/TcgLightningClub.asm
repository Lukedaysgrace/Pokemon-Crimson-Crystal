; The Lightning Club. Made by tools/tcg/duelists.py from the original game.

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
	text "Isn't Pikachu"
	line "totally cute? My"
	cont "heart skips a beat"
	cont "whenever I see"
	cont "those cute little"
	cont "eyes! Hey, do you"
	cont "want to duel my"
	cont "Pikachu Deck?"

	para "Would you like to"
	line "duel Jennifer?"
	done

TcgJenniferNoText:
	text "Awww! Doesn't"
	line "anyone want to"
	cont "play with my"
	cont "Pikachu Deck…?"
	done

TcgJenniferYesText:
	text "OK then! Let's"
	line "play with 4"
	cont "Prizes!"
	done

TcgJenniferWonText:
	text "Awww! My Pikachu"
	line "lost!"
	done

TcgJenniferAfterText:
	text "You have to take"
	line "care of your"
	cont "#MON cards!"
	done

TcgJenniferLostText:
	text "My Pikachu's not"
	line "only cute but"
	cont "strong, too!"
	done

TcgJenniferAgainText:
	text "Isn't Pikachu"
	line "totally cute? My"
	cont "heart skips a beat"
	cont "whenever I see"
	cont "those cute little"
	cont "eyes! Hey, do you"
	cont "want to duel my"
	cont "Pikachu Deck?"

	para "Would you like to"
	line "duel Jennifer?"
	done

TcgNicholasAskText:
	text "Lightning #MON"
	line "can attack the"
	cont "opponent's Bench!"

	para "Lightning #MON"
	line "are the toughest"
	cont "#MON! How about"
	cont "it? You want to"
	cont "duel me?"

	para "Would you like to"
	line "duel Nicholas?"
	done

TcgNicholasNoText:
	text "Tch! I was going"
	line "to shock you with"
	cont "my Lightning Deck!"
	done

TcgNicholasYesText:
	text "OK! Let's start! 1"
	line "Match with 4"
	cont "Prizes!"
	done

TcgNicholasWonText:
	text "My Lightning Deck"
	line "lost… I can't"
	cont "believe it…"
	done

TcgNicholasAfterText:
	text "I won't lose next"
	line "time! I'm gonna"
	cont "zap you!"
	done

TcgNicholasLostText:
	text "Did I shock you?"
	line "My Lightning Deck"
	cont "is pretty strong!"

	para "If you want to be"
	line "shocked again,"
	cont "come around… I'll"
	cont "be waiting!"
	done

TcgNicholasAgainText:
	text "Lightning #MON"
	line "can attack the"
	cont "opponent's Bench!"

	para "Lightning #MON"
	line "are the toughest"
	cont "#MON! How about"
	cont "it? You want to"
	cont "duel me?"

	para "Would you like to"
	line "duel Nicholas?"
	done

TcgBrandonAskText:
	text "What? a #MON"
	line "Trading Card duel?"

	para "I'll be glad to"
	line "duel any time!"

	para "Would you like to"
	line "duel Brandon?"
	done

TcgBrandonNoText:
	text "Oh, OK. I'll duel"
	line "you any time."
	done

TcgBrandonYesText:
	text "OK, 4 Prizes!"
	line "Ready? Let's do"
	cont "it!"
	done

TcgBrandonWonText:
	text "Shoot! I lost!"
	line "Well, no sense"
	cont "crying over"
	cont "spilled milk!"
	done

TcgBrandonAfterText:
	text "I'll duel you any"
	line "time! Come see me"
	cont "again!"
	done

TcgBrandonLostText:
	text "Hey, don't take it"
	line "so hard! I'm just"
	cont "too good! I'll"
	cont "duel you any time!"

	para "Come see me again!"
	done

TcgBrandonAgainText:
	text "What? a #MON"
	line "Trading Card duel?"

	para "I'll be glad to"
	line "duel any time!"

	para "Would you like to"
	line "duel Brandon?"
	done

TcgIsaacAskText:
	text "Well, that ought"
	line "to do it. It was"
	cont "hard work, but"
	cont "here's our stage!"

	para "Got to keep it"
	line "looking smart! I'm"
	cont "the Lightning Club"
	cont "Master! Sure! I'll"
	cont "duel you!"

	para "Would you like to"
	line "duel Isaac?"
	done

TcgIsaacNoText:
	text "I'm not busy any"
	line "more, so I'll take"
	cont "you on any time!"
	done

TcgIsaacYesText:
	text "The sparks will"
	line "fly with 6 Prizes!"

	para "I'll show you what"
	line "my Lightning"
	cont "#MON Deck can"
	cont "do!"
	done

TcgIsaacWonText:
	text "How could my"
	line "Lightning Deck"
	cont "lose!?! How"
	cont "shocking…! Here,"
	cont "take this"
	cont "Lightning Medal as"
	cont "proof of defeating"
	cont "me."
	done

TcgIsaacAfterText:
	text "I'm going to"
	line "polish my card"
	cont "skills, so come"
	cont "duel again."
	done

TcgIsaacLostText:
	text "So? How's my Deck?"
	line "Isn't it cool,"
	cont "just like this"
	cont "stage? Come"
	cont "challenge my Deck"
	cont "again!"
	done

TcgIsaacAgainText:
	text "My Lightning"
	line "#MON Deck is"
	cont "the greatest! How"
	cont "about it? You want"
	cont "to see how good it"
	cont "is?"

	para "Would you like to"
	line "duel Isaac?"
	done

TcgIsaacLockedText:
	text "I'm a little busy"
	line "at the moment!"

	para "duel someone else!"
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
