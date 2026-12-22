; The Rock Club. Made by tools/tcg/duelists.py from the original game.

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
	text "Hi, I'm Matthew, a"
	line "member of the Rock"
	cont "Club. I just"
	cont "finished a duel! I"
	cont "won, of course!"

	para "The Legendary"
	line "Cards will belong"
	cont "to me! How about"
	cont "it? Would you like"
	cont "to duel me?"

	para "Would you like to"
	line "duel Matthew?"
	done

TcgMatthewNoText:
	text "What? Are you"
	line "afraid of me?"

	para "Well, come back"
	line "any time you want"
	cont "to duel with me."
	done

TcgMatthewYesText:
	text "OK, same as last"
	line "time! We'll play"
	cont "with 4 Prizes. Is"
	cont "that alright? OK"
	cont "then, let's begin!"
	done

TcgMatthewWonText:
	text "I'll never get the"
	line "Legendary Cards if"
	cont "I play like that…"
	done

TcgMatthewAfterText:
	text "I'm going to win"
	line "the next time we"
	cont "duel."
	done

TcgMatthewLostText:
	text "I guess I win"
	line "again!"
	done

TcgMatthewAgainText:
	text "Hi, <PLAYER>. Would"
	line "you like to duel?"
	done

TcgRyanAskText:
	text "I'm carving a"
	line "statue of a"
	cont "#MON out of"
	cont "this Rock! What?"

	para "You want to duel?"
	line "Alright. You want"
	cont "to duel now?"

	para "Would you like to"
	line "duel Ryan?"
	done

TcgRyanNoText:
	text "Get outta here if"
	line "you aren't serious"
	cont "- I'm really busy!"
	done

TcgRyanYesText:
	text "Let's make it a"
	line "quick single Match"
	cont "with 3 Prizes. OK,"
	cont "let's start!"
	done

TcgRyanWonText:
	text "Whoa! I lost!"
	line "Here! Take this!"
	done

TcgRyanAfterText:
	text "What's going on?"
	line "Must be my unlucky"
	cont "day…"
	done

TcgRyanLostText:
	text "Yeah! Must be my"
	line "lucky day! Come"
	cont "see me any time"
	cont "you want! I'll"
	cont "duel with you"
	cont "again!"
	done

TcgRyanAgainText:
	text "I'm carving a"
	line "statue of a"
	cont "#MON out of"
	cont "this Rock! What?"

	para "You want to duel?"
	line "Alright. You want"
	cont "to duel now?"

	para "Would you like to"
	line "duel Ryan?"
	done

TcgAndrewAskText:
	text "I've always wanted"
	line "to be a Hard"
	cont "Rocker! Rock"
	cont "#MON… Doesn't"
	cont "the name Rock?"

	para "Won't you duel"
	line "against my Rock"
	cont "#MON Deck?"

	para "Would you like to"
	line "duel Andrew?"
	done

TcgAndrewNoText:
	text "That's OK… I'll"
	line "Rock with someone"
	cont "else!"
	done

TcgAndrewYesText:
	text "Thanks! We'll Rock"
	line "this Match with 4"
	cont "Prizes!"
	done

TcgAndrewWonText:
	text "Whoa! I lost! A"
	line "Rockin' guy like"
	cont "me can't lose!"
	done

TcgAndrewAfterText:
	text "A Rockin' guy like"
	line "me should be hard"
	cont "to beat! I've got"
	cont "to Rock harder!"
	done

TcgAndrewLostText:
	text "Hah! I won! Am I"
	line "Rockin' or what!"
	done

TcgAndrewAgainText:
	text "I've always wanted"
	line "to be a Hard"
	cont "Rocker! Rock"
	cont "#MON… Doesn't"
	cont "the name Rock?"

	para "Won't you duel"
	line "against my Rock"
	cont "#MON Deck?"

	para "Would you like to"
	line "duel Andrew?"
	done

TcgGeneAskText:
	text "I am Gene, the"
	line "Master of the Rock"
	cont "Club! Rock is"
	cont "good… Isn't Rock"
	cont "good, <PLAYER>…?"

	para "Rock is hard and"
	line "strong! Doesn't"
	cont "crumble under"
	cont "pressure! After"
	cont "you duel me,"
	cont "you'll know I'm"
	cont "right! Come! Show"
	cont "me what you're"
	cont "made of!"

	para "Would you like to"
	line "duel Gene?"
	done

TcgGeneNoText:
	text "I have no time for"
	line "a softie like you!"

	para "Come back after"
	line "you've hardened"
	cont "your nerve!"
	done

TcgGeneYesText:
	text "Our duel will be"
	line "played with 6"
	cont "Prizes! You won't"
	cont "get the Rock Medal"
	cont "unless you defeat"
	cont "me!"
	done

TcgGeneWonText:
	text "Wonderful… Your"
	line "persistence -"
	cont "persistence that"
	cont "can even break"
	cont "Rock - has led you"
	cont "to defeat me! You"
	cont "are worthy of"
	cont "receiving this"
	cont "Rock Medal!"
	done

TcgGeneAfterText:
	text "I look forward to"
	line "the day We duel"
	cont "again!"
	done

TcgGeneLostText:
	text "It was a wonderful"
	line "duel! But better"
	cont "luck next time! I"
	cont "look forward to"
	cont "the day when we"
	cont "duel again!"
	done

TcgGeneAgainText:
	text "Yes! Our last duel"
	line "was wonderful! You"
	cont "wish to have"
	cont "another wonderful"
	cont "duel?"

	para "Would you like to"
	line "duel Gene?"
	done

TcgGeneLockedText:
	text "Rock doesn't move"
	line "for just anybody!"

	para "Show me you can"
	line "beat the members"
	cont "of my club first."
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
