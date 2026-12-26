; The Rock Club.

	object_const_def
	const TCGROCKCLUB_MATTHEW
	const TCGROCKCLUB_RYAN
	const TCGROCKCLUB_ANDREW
	const TCGROCKCLUB_GENE

TcgRockClub_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TcgMatthewScript:
	card_duelist TcgMatthew, TCG_HARD_POKEMON_DECK

TcgRyanScript:
	card_duelist TcgRyan, TCG_EXCAVATION_DECK

TcgAndrewScript:
	card_duelist TcgAndrew, TCG_BLISTERING_POKEMON_DECK

TcgGeneScript:
	card_club_master TcgGene, TCG_ROCK_CRUSHER_DECK, TCG_HARD_POKEMON_DECK, TCG_EXCAVATION_DECK, TCG_BLISTERING_POKEMON_DECK

TcgMatthewAskText:
	text "I'm Matthew. 41"
	line "wins, no losses!"

	para "OK, one loss. Want"
	line "to be win 42?"
	done

TcgMatthewNoText:
	text "That counts as a"
	line "win. 42!"
	done

TcgMatthewYesText:
	text "3 Prizes! Somebody"
	line "write this down!"
	done

TcgMatthewWonText:
	text "We don't have to"
	line "count that one."
	done

TcgMatthewAfterText:
	text "41 wins, 2 losses…"
	done

TcgMatthewLostText:
	text "42! Did you get"
	line "that?"
	done

TcgMatthewAgainText:
	text "I reset my score."
	line "Nobody saw."

	para "Duel me?"
	done

TcgRyanAskText:
	text "Shh! There's a"
	line "GEODUDE inside"
	cont "this rock. I just"
	cont "have to let it"
	cont "out."

	para "Duel me while the"
	line "dust settles?"
	done

TcgRyanNoText:
	text "Fine. Mind the"
	line "chips."
	done

TcgRyanYesText:
	text "3 Prizes. Quick,"
	line "before I get"
	cont "inspired!"
	done

TcgRyanWonText:
	text "A crack! Right"
	line "down the middle!"
	done

TcgRyanAfterText:
	text "Maybe it was a"
	line "KABUTO all along…"
	done

TcgRyanLostText:
	text "Carved you right"
	line "up!"
	done

TcgRyanAgainText:
	text "This one's going to"
	line "be an ONIX. I need"
	cont "a taller ceiling."

	para "Duel me?"
	done

TcgAndrewAskText:
	text "A-one, two, three,"
	line "four! I'm a rock"
	cont "band with no band."

	para "Want to jam? I"
	line "mean, duel?"
	done

TcgAndrewNoText:
	text "Solo it is, then."
	done

TcgAndrewYesText:
	text "3 Prizes! Turn it"
	line "up!"
	done

TcgAndrewWonText:
	text "That was off-key…"
	done

TcgAndrewAfterText:
	text "I'm putting that"
	line "loss in a song."
	done

TcgAndrewLostText:
	text "Thank you, VIOLET"
	line "CITY! Good night!"
	done

TcgAndrewAgainText:
	text "Encore! Encore!"

	para "One more duel?"
	done

TcgGeneAskText:
	text "I am Gene. I've sat"
	line "here since the"
	cont "snow melted."

	para "You moved my"
	line "members. Can you"
	cont "move me?"
	done

TcgGeneNoText:
	text "The mountain can"
	line "wait."
	done

TcgGeneYesText:
	text "4 Prizes. Take"
	line "your time. I will."
	done

TcgGeneWonText:
	text "So even I can roll"
	line "downhill."

	para "Take the ROCK"
	line "MEDAL. It's heavier"
	cont "than it looks."
	done

TcgGeneAfterText:
	text "A good loss"
	line "polishes the"
	cont "stone."
	done

TcgGeneLostText:
	text "Not a pebble out"
	line "of place. Come"
	cont "back."
	done

TcgGeneAgainText:
	text "The mountain"
	line "remembers you."

	para "Shall we duel?"
	done

TcgGeneLockedText:
	text "First the"
	line "foothills, then"
	cont "the mountain."

	para "Beat any two of my"
	line "members."
	done

TcgGeneMedalText:
	text "<PLAYER> received"
	line "the ROCK MEDAL!"
	done

TcgRockClub_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  6, 14, TCG_ROCK_CLUB_ENTRANCE, 3
	warp_event  7, 14, TCG_ROCK_CLUB_ENTRANCE, 4

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  9,  8, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, TcgMatthewScript, -1
	object_event 10,  7, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_ROCK, OBJECTTYPE_SCRIPT, 0, TcgRyanScript, -1
	object_event  3, 10, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, TcgAndrewScript, -1
	object_event  6,  3, SPRITE_LASS, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, TcgGeneScript, -1
