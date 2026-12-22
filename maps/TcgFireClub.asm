; The Fire Club. Made by tools/tcg/duelists.py from the original game.

	object_const_def
	const TCGFIRECLUB_JOHN
	const TCGFIRECLUB_ADAM
	const TCGFIRECLUB_JONATHAN
	const TCGFIRECLUB_KEN

TcgFireClub_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TcgJohnScript:
	card_duelist TcgJohn, TCG_ANGER_DECK

TcgAdamScript:
	card_duelist TcgAdam, TCG_FLAMETHROWER_DECK

TcgJonathanScript:
	card_duelist TcgJonathan, TCG_RESHUFFLE_DECK

TcgKenScript:
	card_club_master TcgKen, TCG_FIRE_CHARGE_DECK, TCG_ANGER_DECK, TCG_FLAMETHROWER_DECK, TCG_RESHUFFLE_DECK

TcgJohnAskText:
	text "This is the Fire"
	line "Club, where guys"
	cont "with a burning"
	cont "passion for"
	cont "#MON Trading"
	cont "Cards get together"
	cont "for heated duels!"

	para "Join the fiery"
	line "fun!"

	para "Would you like to"
	line "duel John?"
	done

TcgJohnNoText:
	text "If you're a real"
	line "man, you gotta"
	cont "compete in a"
	cont "heated duel!"
	done

TcgJohnYesText:
	text "4 Prizes! Let's"
	line "heat it up!"
	done

TcgJohnWonText:
	text "Yeah! That was"
	line "really Hot! You're"
	cont "the greatest!"

	para "Here, let me give"
	line "you this! Let's"
	cont "heat it up again!"
	done

TcgJohnAfterText:
	text "Let's heat it up"
	line "again!!!"
	done

TcgJohnLostText:
	text "I guess my deck"
	line "was hotter than"
	cont "yours this time!"

	para "Let's heat it up"
	line "again!!!"
	done

TcgJohnAgainText:
	text "This is the Fire"
	line "Club, where guys"
	cont "with a burning"
	cont "passion for"
	cont "#MON Trading"
	cont "Cards get together"
	cont "for heated duels!"

	para "Join the fiery"
	line "fun!"

	para "Would you like to"
	line "duel John?"
	done

TcgAdamAskText:
	text "Hey! Does everyone"
	line "have the fever? Do"
	cont "you have the"
	cont "fever? If you have"
	cont "#MON fever,"
	cont "duel with me!!!"

	para "Would you like to"
	line "duel Adam?"
	done

TcgAdamNoText:
	text "Why are you being"
	line "so cold? Come on!"

	para "Catch the fever!"
	done

TcgAdamYesText:
	text "A single Match"
	line "with 4 Prizes!"

	para "Come on, duel me!"
	done

TcgAdamWonText:
	text "Whoa! I lost!!!"
	line "Here, this Booster"
	cont "Pack is yours!"
	done

TcgAdamAfterText:
	text "Let's duel again!"
	line "See ya!!!"
	done

TcgAdamLostText:
	text "Yeah! I won! Am I"
	line "Hot or what!?!"

	para "Let's duel again!"
	line "See ya!!"
	done

TcgAdamAgainText:
	text "Hey! Does everyone"
	line "have the fever? Do"
	cont "you have the"
	cont "fever? If you have"
	cont "#MON fever,"
	cont "duel with me!!!"

	para "Would you like to"
	line "duel Adam?"
	done

TcgJonathanAskText:
	text "Come on, people,"
	line "say Fire #MON!"

	para "You! Come on, say"
	line "Fire! Fire"
	cont "#MON! OK! Let's"
	cont "duel!!!"

	para "Would you like to"
	line "duel Jonathan?"
	done

TcgJonathanNoText:
	text "Dang! You're icy"
	line "cold! Come on! Say"
	cont "Fire #MON!"
	done

TcgJonathanYesText:
	text "A 4-prize match!"
	line "Here we go! Fire"
	cont "#MON!"
	done

TcgJonathanWonText:
	text "That was a great"
	line "duel! I want you"
	cont "to have this!"
	done

TcgJonathanAfterText:
	text "Let's duel again!"
	line "Come on, people,"
	cont "say Fire #MON!"
	done

TcgJonathanLostText:
	text "That was a great"
	line "duel! Let's duel"
	cont "again! Fire"
	cont "#MON!"
	done

TcgJonathanAgainText:
	text "Come on, people,"
	line "say Fire #MON!"

	para "You! Come on, say"
	line "Fire! Fire"
	cont "#MON! OK! Let's"
	cont "duel!!!"

	para "Would you like to"
	line "duel Jonathan?"
	done

TcgKenAskText:
	text "I am Ken, the Fire"
	line "Club Master! I see"
	cont "you have collected"
	cont "more cards! Then"
	cont "let's begin our"
	cont "duel!"

	para "Would you like to"
	line "duel Ken?"
	done

TcgKenNoText:
	text "Don't douse my"
	line "burning desire for"
	cont "competition!"
	done

TcgKenYesText:
	text "We'll play with 6"
	line "Prizes! If you"
	cont "win, I'll give you"
	cont "a Medal! Come on!"

	para "Let's start the"
	line "duel!"
	done

TcgKenWonText:
	text "That was a great"
	line "duel! Here, let me"
	cont "give you this!!!"
	done

TcgKenAfterText:
	text "Let's play a"
	line "heated duel again!"

	para "See you later!!!"
	done

TcgKenLostText:
	text "Hmmm… That was no"
	line "good. It sure"
	cont "wasn't a hot duel."

	para "I can't give you a"
	line "Medal for a"
	cont "lukewarm"
	cont "performance like"
	cont "that!!!"
	done

TcgKenAgainText:
	text "I am Ken, the Fire"
	line "Club Master! Let"
	cont "us play a heated"
	cont "duel!"

	para "Would you like to"
	line "duel Ken?"
	done

TcgKenLockedText:
	text "I only duel people"
	line "who are fired up!"

	para "Beat the members"
	line "of my club, then"
	cont "come back!"
	done

TcgKenMedalText:
	text "<PLAYER> received"
	line "the FIRE MEDAL!"
	done

TcgFireClub_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  6, 15, TCG_FIRE_CLUB_ENTRANCE, 3
	warp_event  7, 15, TCG_FIRE_CLUB_ENTRANCE, 4

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  6,  9, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, TcgJohnScript, -1
	object_event  4,  7, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_PINK, OBJECTTYPE_SCRIPT, 0, TcgAdamScript, -1
	object_event  9,  5, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, TcgJonathanScript, -1
	object_event  7,  2, SPRITE_LASS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, TcgKenScript, -1
