; The Fighting Club.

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
	text "98… 99… Hey! You"
	line "made me lose"
	cont "count!"

	para "Make up for it."
	line "Duel me?"
	done

TcgChrisNoText:
	text "Then I start again"
	line "from one!"
	done

TcgChrisYesText:
	text "4 Prizes! I don't"
	line "skip reps, and I"
	cont "don't skip turns!"
	done

TcgChrisWonText:
	text "Flat on my back…"
	done

TcgChrisAfterText:
	text "100 push-ups, then"
	line "a rematch!"
	done

TcgChrisLostText:
	text "Ha! That's what"
	line "training does!"
	done

TcgChrisAgainText:
	text "You again? I've"
	line "added 50 reps"
	cont "since then!"

	para "Duel me?"
	done

TcgMichaelAskText:
	text "Oh, hello. I lift"
	line "boulders all day."
	cont "Cards are a nice"
	cont "rest."

	para "Would you duel me?"
	done

TcgMichaelNoText:
	text "That's all right."
	line "I'll go put the"
	cont "boulder back."
	done

TcgMichaelYesText:
	text "4 Prizes. I'll try"
	line "not to bend the"
	cont "cards."
	done

TcgMichaelWonText:
	text "You're stronger"
	line "than you look!"
	done

TcgMichaelAfterText:
	text "Drink some water,"
	line "OK?"
	done

TcgMichaelLostText:
	text "Are you hurt? No?"
	line "Good duel, then."
	done

TcgMichaelAgainText:
	text "I hoped you'd come"
	line "by."

	para "Duel me again?"
	done

TcgJessicaAskText:
	text "I skip practice,"
	line "and I still beat"
	cont "everyone here."

	para "Want to be next?"
	done

TcgJessicaNoText:
	text "Smart. Boring, but"
	line "smart."
	done

TcgJessicaYesText:
	text "4 Prizes. Try to"
	line "keep me awake."
	done

TcgJessicaWonText:
	text "I lost? Do I have"
	line "to train now?"
	done

TcgJessicaAfterText:
	text "Don't tell Mitch"
	line "about this."
	done

TcgJessicaLostText:
	text "And that's without"
	line "trying!"
	done

TcgJessicaAgainText:
	text "Fine, I practiced."
	line "Once."

	para "Duel me?"
	done

TcgMitchAskText:
	text "I'm Mitch! I get up"
	line "at dawn to punch"
	cont "the surf."

	para "My pupils say you"
	line "hit harder. Ready"
	cont "to duel?"
	done

TcgMitchNoText:
	text "Catch your breath."
	line "I'll hold this"
	cont "stance."
	done

TcgMitchYesText:
	text "6 Prizes! No"
	line "holding back!"
	done

TcgMitchWonText:
	text "Hah! Knocked me"
	line "off my feet!"

	para "Wear the FIGHTING"
	line "MEDAL with pride!"
	done

TcgMitchAfterText:
	text "The surf hits"
	line "softer than you"
	cont "do!"
	done

TcgMitchLostText:
	text "Chin up! Back"
	line "straight! And"
	cont "again, when you're"
	cont "ready!"
	done

TcgMitchAgainText:
	text "My fists are"
	line "itching for a"
	cont "rematch!"

	para "Duel me?"
	done

TcgMitchLockedText:
	text "Warm up first!"

	para "Beat any two of my"
	line "pupils, then face"
	cont "me."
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
