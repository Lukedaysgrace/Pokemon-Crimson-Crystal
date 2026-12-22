; The Grass Club. Made by tools/tcg/duelists.py from the original game.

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
	text "Taking care of"
	line "plants is hard"
	cont "work. Let me rest"
	cont "for a while… Who?"

	para "The Master of the"
	line "Grass Club? Do you"
	cont "mean Nikki?"

	para "Nikki's out. I"
	line "need a break. Do"
	cont "you want to play"
	cont "the #MON"
	cont "Trading Card Game"
	cont "with me?"

	para "Would you like to"
	line "duel Brittany?"
	done

TcgBrittanyNoText:
	text "How boring…"
	done

TcgBrittanyYesText:
	text "OK! A single Match"
	line "with 4 Prizes."

	para "Let's start!"
	done

TcgBrittanyWonText:
	text "How could I lose?"
	line "How!?!"
	done

TcgBrittanyAfterText:
	text "Humph! It's not"
	line "much of a break if"
	cont "I lose."
	done

TcgBrittanyLostText:
	text "Thanks! That was a"
	line "nice little break!"
	done

TcgBrittanyAgainText:
	text "Caring for plants"
	line "is hard work. You"
	cont "think I'm slacking"
	cont "off? How rude! I'm"
	cont "only taking a"
	cont "short break! You"
	cont "need a gentle"
	cont "heart to take care"
	cont "of plants! Say,"
	cont "would you play the"
	cont "#MON Trading"
	cont "Card Game with me?"

	para "Would you like to"
	line "duel Brittany?"
	done

TcgKristinAskText:
	text "Hi, would you like"
	line "to take care of"
	cont "the plants with"
	cont "me? We could duel"
	cont "with cards if you"
	cont "prefer…"

	para "Would you like to"
	line "duel Kristin?"
	done

TcgKristinNoText:
	text "If you'll excuse"
	line "me, I have plants"
	cont "to look after!"
	done

TcgKristinYesText:
	text "We'll play a"
	line "single Match with"
	cont "4 Prizes. Don't"
	cont "take me lightly"
	cont "just because I'm a"
	cont "girl!"
	done

TcgKristinWonText:
	text "Oh! I lost. Well,"
	line "I guess this is"
	cont "for you…"
	done

TcgKristinAfterText:
	text "The #MON"
	line "Trading Card Game"
	cont "is fun, but so is"
	cont "taking care of"
	cont "trees!"
	done

TcgKristinLostText:
	text "Oh! I won. I told"
	line "you not to take me"
	cont "lightly. Now, if"
	cont "you'll excuse me,"
	cont "I have plants to"
	cont "look after!"
	done

TcgKristinAgainText:
	text "Hi, would you like"
	line "to take care of"
	cont "the plants with"
	cont "me? We could duel"
	cont "with cards if you"
	cont "prefer…"

	para "Would you like to"
	line "duel Kristin?"
	done

TcgHeatherAskText:
	text "Oh! It's you"
	line "again. If you"
	cont "don't mind, would"
	cont "you duel with me?"

	para "Would you like to"
	line "duel Heather?"
	done

TcgHeatherNoText:
	text "I'll be glad to"
	line "duel you any time"
	cont "you like."
	done

TcgHeatherYesText:
	text "Are 4 Prizes OK?"
	line "Let's begin!"
	done

TcgHeatherWonText:
	text "I can't believe I"
	line "could lose…"
	done

TcgHeatherAfterText:
	text "I need to practice"
	line "more…"
	done

TcgHeatherLostText:
	text "Well, that wasn't"
	line "much of a duel!"

	para "I'll be glad to"
	line "duel you any time"
	cont "you like."
	done

TcgHeatherAgainText:
	text "Oh! It's you"
	line "again. If you"
	cont "don't mind, would"
	cont "you duel with me?"

	para "Would you like to"
	line "duel Heather?"
	done

TcgNikkiAskText:
	text "I'm Nikki, the"
	line "Master of the"
	cont "Grass Club. I'm"
	cont "sorry I kept you"
	cont "waiting. Shall we"
	cont "duel?"

	para "Would you like to"
	line "duel Nikki?"
	done

TcgNikkiNoText:
	text "Oh… You do not"
	line "wish to duel? I'll"
	cont "be here at the"
	cont "Club for a while,"
	cont "so please come by"
	cont "any time you like."
	done

TcgNikkiYesText:
	text "Shall we play with"
	line "6 Prizes? Please"
	cont "go easy on me."
	done

TcgNikkiWonText:
	text "Oh, no! I lost!"
	line "Well, you truly"
	cont "are skilled. Maybe"
	cont "one day you will"
	cont "inherit the"
	cont "Legendary #MON"
	cont "Cards. Please"
	cont "allow me to give"
	cont "you this Grass"
	cont "Medal."
	done

TcgNikkiAfterText:
	text "Please take this,"
	line "too."
	done

TcgNikkiLostText:
	text "My duel with you"
	line "was… quite fun!"

	para "Please allow me to"
	line "duel you again!"
	done

TcgNikkiAgainText:
	text "Hello, <PLAYER>."
	line "Did you come for a"
	cont "duel?"

	para "Would you like to"
	line "duel Nikki?"
	done

TcgNikkiLockedText:
	text "Oh, hello! Please"
	line "duel the members"
	cont "of my club first."

	para "I'll be waiting"
	line "among the flowers."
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
