; The Fire Club.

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
	text "WHO MOVED MY"
	line "CHAIR?! …Not you?"
	cont "Well, I'm still"
	cont "mad!"

	para "Duel me?!"
	done

TcgJohnNoText:
	text "NOW I'm mad at you!"
	done

TcgJohnYesText:
	text "4 Prizes! GRRR!"
	done

TcgJohnWonText:
	text "AAARGH! …I feel"
	line "better, actually."
	done

TcgJohnAfterText:
	text "Thanks. I needed"
	line "that."
	done

TcgJohnLostText:
	text "HA! Take THAT,"
	line "chair thief!"
	done

TcgJohnAgainText:
	text "They moved it"
	line "AGAIN!"

	para "Duel me?!"
	done

TcgAdamAskText:
	text "Is it hot in here,"
	line "or is it my deck?"
	cont "It's my deck."

	para "Care to get"
	line "singed?"
	done

TcgAdamNoText:
	text "Brr! Shut the door"
	line "on your way!"
	done

TcgAdamYesText:
	text "4 Prizes! Feel"
	line "that heat!"
	done

TcgAdamWonText:
	text "Doused!"
	done

TcgAdamAfterText:
	text "Got any ice?"
	done

TcgAdamLostText:
	text "Well done! Get it?"
	line "WELL done?"
	done

TcgAdamAgainText:
	text "You're back, and I'm"
	line "all warmed up!"

	para "Duel me?"
	done

TcgJonathanAskText:
	text "Gimme an F! Gimme"
	line "an I! Gimme… How"
	cont "do you spell fire?"

	para "Never mind! Duel"
	line "me?"
	done

TcgJonathanNoText:
	text "Gimme a B! For"
	line "BOO!"
	done

TcgJonathanYesText:
	text "4 Prizes! Gimme a"
	line "D, for DUEL!"
	done

TcgJonathanWonText:
	text "Gimme an L… for"
	line "lost."
	done

TcgJonathanAfterText:
	text "You were great!"
	line "Gimme five!"
	done

TcgJonathanLostText:
	text "What's that spell?"
	line "WINNER!"
	done

TcgJonathanAgainText:
	text "I learned to spell"
	line "it! F-I-R-E!"

	para "Duel me?"
	done

TcgKenAskText:
	text "I'm Ken. BLACKTHORN"
	line "gets cold, so I"
	cont "keep this club"
	cont "burning."

	para "Are you a spark,"
	line "or just smoke?"
	cont "Duel me?"
	done

TcgKenNoText:
	text "The fire will"
	line "keep."
	done

TcgKenYesText:
	text "6 Prizes! Burn"
	line "bright!"
	done

TcgKenWonText:
	text "A spark? No, a"
	line "blaze!"

	para "Take the FIRE"
	line "MEDAL. It's still"
	cont "warm."
	done

TcgKenAfterText:
	text "Keep that flame"
	line "lit, <PLAYER>."
	done

TcgKenLostText:
	text "Only smoke. But"
	line "smoke means there's"
	cont "a fire somewhere!"
	done

TcgKenAgainText:
	text "There's my blaze!"

	para "Shall we heat"
	line "things up?"
	done

TcgKenLockedText:
	text "Warm up by the"
	line "fire first!"

	para "Beat any two of my"
	line "members."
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
