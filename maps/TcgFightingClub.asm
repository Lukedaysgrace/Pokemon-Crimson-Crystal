; The Fighting Club. Made by tools/tcg/duelists.py from the original game.

	object_const_def
	const TCGFIGHTINGCLUB_CHRIS
	const TCGFIGHTINGCLUB_MICHAEL
	const TCGFIGHTINGCLUB_JESSICA
	const TCGFIGHTINGCLUB_MITCH

TcgFightingClub_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TcgChrisScript:
	card_duelist TcgChris, TCG_MUSCLES_FOR_BRAINS_DECK

TcgMichaelScript:
	card_duelist TcgMichael, TCG_HEATED_BATTLE_DECK

TcgJessicaScript:
	card_duelist TcgJessica, TCG_LOVE_TO_BATTLE_DECK

TcgMitchScript:
	card_club_master TcgMitch, TCG_FIRST_STRIKE_DECK, TCG_MUSCLES_FOR_BRAINS_DECK, TCG_HEATED_BATTLE_DECK, TCG_LOVE_TO_BATTLE_DECK

TcgChrisAskText:
	text "Would you like to"
	line "duel Chris?"
	done

TcgChrisNoText:
	text "Are you going to"
	line "run!?! C'mon!"

	para "Fight me!"
	done

TcgChrisYesText:
	text "OK! A single Match"
	line "with 4 Prizes! I'm"
	cont "going to defeat"
	cont "you!"
	done

TcgChrisWonText:
	text "No! I lost again!"
	line "I can't start"
	cont "training, yet!"
	done

TcgChrisAfterText:
	text "Shoot! I'm going"
	line "to become a better"
	cont "player!"
	done

TcgChrisLostText:
	text "Yeah! I won! I've"
	line "gotten pretty"
	cont "good, haven't I? I"
	cont "think I'll start"
	cont "training again."
	done

TcgChrisAgainText:
	text "Would you like to"
	line "duel Chris?"
	done

TcgMichaelAskText:
	text "Hi, <PLAYER>. Would"
	line "you duel me?"

	para "Would you like to"
	line "duel Michael?"
	done

TcgMichaelNoText:
	text "OK. But do duel me"
	line "again sometime."
	done

TcgMichaelYesText:
	text "OK, a 1-match duel"
	line "with 4 prizes!"

	para "Let's do it!"
	done

TcgMichaelWonText:
	text "I guess I need to"
	line "train more…"
	done

TcgMichaelAfterText:
	text "duel me again"
	line "another time. See"
	cont "ya!"
	done

TcgMichaelLostText:
	text "I guess my"
	line "training has paid"
	cont "off! duel me again"
	cont "sometime. See ya!"
	done

TcgMichaelAgainText:
	text "I've been training"
	line "since I lost to"
	cont "you at the Grass"
	cont "Club. How about a"
	cont "rematch?"

	para "Would you like to"
	line "duel Michael?"
	done

TcgJessicaAskText:
	text "Training's so"
	line "boring and out of"
	cont "date. Why do I"
	cont "have to do it? Why"
	cont "me? I'm Jessica of"
	cont "the Fighting Club."

	para "Oh! You must be"
	line "<PLAYER>. I heard"
	cont "about you from"
	cont "Mitch. Defeating"
	cont "you should be more"
	cont "fun than training!"

	para "Would you like to"
	line "duel Jessica?"
	done

TcgJessicaNoText:
	text "Oh, OK. Well, I'm"
	line "busy anyway. Bye!"

	para "Training's so"
	line "boring…"
	done

TcgJessicaYesText:
	text "OK! A single Match"
	line "with 4 Prizes."

	para "Let's go to it!"
	done

TcgJessicaWonText:
	text "Oops! I lost…"
	line "Here! You can have"
	cont "this!"
	done

TcgJessicaAfterText:
	text "Don't talk to me,"
	line "I'm busy!"
	done

TcgJessicaLostText:
	text "Hey, I won! Could"
	line "this also be due"
	cont "to my natural"
	cont "ability? Well, I"
	cont "hope I see you"
	cont "around!"
	done

TcgJessicaAgainText:
	text "Training's so"
	line "boring and out of"
	cont "date. Why do I"
	cont "have to do it? Why"
	cont "me? I'm Jessica of"
	cont "the Fighting Club."

	para "Oh! You must be"
	line "<PLAYER>. I heard"
	cont "about you from"
	cont "Mitch. Defeating"
	cont "you should be more"
	cont "fun than training!"

	para "Would you like to"
	line "duel Jessica?"
	done

TcgMitchAskText:
	text "So, you have"
	line "defeated all of my"
	cont "pupils! Let's see"
	cont "if you have what"
	cont "it takes to"
	cont "inherit the"
	cont "Legendary #MON"
	cont "Cards! OK! Are you"
	cont "ready?"

	para "Would you like to"
	line "duel Mitch?"
	done

TcgMitchNoText:
	text "What? Are you"
	line "getting cold feet?"

	para "Come see me again"
	line "when you finally"
	cont "work up enough"
	cont "nerves!"
	done

TcgMitchYesText:
	text "Come on! Show me"
	line "what you've got!"

	para "We'll play with 6"
	line "Prizes!"
	done

TcgMitchWonText:
	text "Wonderful! Great"
	line "Match! You're very"
	cont "good. Here, take"
	cont "this. It's the"
	cont "Fighting Medal!"

	para "You'll find the"
	line "secret to the"
	cont "Decks of this Club"
	cont "encrypted in it."
	done

TcgMitchAfterText:
	text "I hope to duel"
	line "someone like you"
	cont "again someday!"
	done

TcgMitchLostText:
	text "You must train"
	line "harder! I'll be"
	cont "waiting!"
	done

TcgMitchAgainText:
	text "You wish to duel"
	line "the Fighting Club"
	cont "Master again?"

	para "Would you like to"
	line "duel Mitch?"
	done

TcgMitchLockedText:
	text "If you wish to"
	line "duel me, you must"
	cont "defeat my pupils"
	cont "first! My pupils"
	cont "are training at"
	cont "the other Clubs!"

	para "Go and see if you"
	line "can defeat all 3"
	cont "of my pupils!"
	done

TcgMitchMedalText:
	text "<PLAYER> received"
	line "the FIGHTING"
	cont "MEDAL!"
	done

TcgFightingClub_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  5,  8, TCG_FIGHTING_CLUB_ENTRANCE, 3
	warp_event  6,  8, TCG_FIGHTING_CLUB_ENTRANCE, 4

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  2,  4, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_ROCK, OBJECTTYPE_SCRIPT, 0, TcgChrisScript, -1
	object_event  7,  5, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_ROCK, OBJECTTYPE_SCRIPT, 0, TcgMichaelScript, -1
	object_event  9,  3, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, TcgJessicaScript, -1
	object_event  5,  2, SPRITE_LASS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgMitchScript, -1
