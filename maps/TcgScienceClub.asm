; The Science Club. Made by tools/tcg/duelists.py from the original game.

	object_const_def
	const TCGSCIENCECLUB_JOSEPH
	const TCGSCIENCECLUB_DAVID
	const TCGSCIENCECLUB_ERIK
	const TCGSCIENCECLUB_RICK

TcgScienceClub_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TcgJosephScript:
	card_duelist TcgJoseph, TCG_FLYIN_POKEMON_DECK

TcgDavidScript:
	card_duelist TcgDavid, TCG_LOVELY_NIDORAN_DECK

TcgErikScript:
	card_duelist TcgErik, TCG_POISON_DECK

TcgRickScript:
	card_club_master TcgRick, TCG_WONDERS_OF_SCIENCE_DECK, TCG_FLYIN_POKEMON_DECK, TCG_LOVELY_NIDORAN_DECK, TCG_POISON_DECK

TcgJosephAskText:
	text "What? You're here"
	line "again? You want to"
	cont "duel me?"

	para "Would you like to"
	line "duel Joseph?"
	done

TcgJosephNoText:
	text "Then get out of"
	line "here!"
	done

TcgJosephYesText:
	text "A single Match for"
	line "4 Prizes! Let's"
	cont "begin!"
	done

TcgJosephWonText:
	text "Shoot! I lost"
	line "again! Here, take"
	cont "this."
	done

TcgJosephAfterText:
	text "Everyone in our"
	line "Club is very busy,"
	cont "so don't get in"
	cont "anyone's way!"
	done

TcgJosephLostText:
	text "Hah! I won! Just"
	line "shows you who's"
	cont "better!"
	done

TcgJosephAgainText:
	text "What? You're here"
	line "again? You want to"
	cont "duel me?"

	para "Would you like to"
	line "duel Joseph?"
	done

TcgDavidAskText:
	text "Hmmm… The machine…"
	line "It's not quite"
	cont "working right."

	para "Huh? Oh, this?"
	line "This is a machine"
	cont "that makes Decks."

	para "It's much better"
	line "than Dr. Mason's."

	para "Hmmm… Let's see"
	line "here… Do you want"
	cont "to duel against"
	cont "me?"

	para "Would you like to"
	line "duel David?"
	done

TcgDavidNoText:
	text "OK, Then I guess"
	line "I'll fix the"
	cont "machine."
	done

TcgDavidYesText:
	text "Shall we begin the"
	line "Match? It will be"
	cont "a single Match for"
	cont "4 Prizes."
	done

TcgDavidWonText:
	text "My theory is that"
	line "the machine's"
	cont "malfunctioning"
	cont "caused it."
	done

TcgDavidAfterText:
	text "I've got to fix"
	line "this machine…"
	done

TcgDavidLostText:
	text "See! Isn't the"
	line "Deck built by this"
	cont "machine great?"
	done

TcgDavidAgainText:
	text "Hmmm… The machine…"
	line "It's not quite"
	cont "working right."

	para "Huh? Oh, this?"
	line "This is a machine"
	cont "that makes Decks."

	para "It's much better"
	line "than Dr. Mason's."

	para "Hmmm… Let's see"
	line "here… Do you want"
	cont "to duel against"
	cont "me?"

	para "Would you like to"
	line "duel David?"
	done

TcgErikAskText:
	text "We research"
	line "#MON cards here"
	cont "at the Science"
	cont "Club, especially"
	cont "Science #MON"
	cont "Cards! Science"
	cont "#MON are"
	cont "exceedingly"
	cont "strong. Would you"
	cont "like to duel"
	cont "against my Science"
	cont "#MON Deck?"

	para "Would you like to"
	line "duel Erik?"
	done

TcgErikNoText:
	text "That's too bad. I"
	line "hoped to show you"
	cont "the results of my"
	cont "research."
	done

TcgErikYesText:
	text "We'll play with 4"
	line "Prizes. Let's"
	cont "begin."
	done

TcgErikWonText:
	text "I can't believe my"
	line "Science #MON"
	cont "Deck could lose…"
	done

TcgErikAfterText:
	text "I must research"
	line "this further!"
	done

TcgErikLostText:
	text "So how do you like"
	line "the results of my"
	cont "research?"
	done

TcgErikAgainText:
	text "We research"
	line "#MON cards here"
	cont "at the Science"
	cont "Club, especially"
	cont "Science #MON"
	cont "Cards! Science"
	cont "#MON are"
	cont "exceedingly"
	cont "strong. Would you"
	cont "like to duel"
	cont "against my Science"
	cont "#MON Deck?"

	para "Would you like to"
	line "duel Erik?"
	done

TcgRickAskText:
	text "I am Rick, the"
	line "Master of the"
	cont "Science Club."

	para "Science rules"
	line "nature! That is"
	cont "why it is so"
	cont "strong. Do you"
	cont "wish to test the"
	cont "strengths of"
	cont "science by playing"
	cont "against me?"

	para "Would you like to"
	line "duel Rick?"
	done

TcgRickNoText:
	text "It is regrettable"
	line "that you do not"
	cont "understand the"
	cont "wonders of"
	cont "science."
	done

TcgRickYesText:
	text "Alright, 6 Prizes!"
	line "Let us begin!"
	done

TcgRickWonText:
	text "There are, at"
	line "times, problems"
	cont "even science"
	cont "cannot answer."

	para "Here, take this"
	line "Medal. It is the"
	cont "result of our"
	cont "research."
	done

TcgRickAfterText:
	text "I will keep"
	line "researching the"
	cont "Science #MON."
	done

TcgRickLostText:
	text "Ha ha ha! As"
	line "expected! Science"
	cont "is overpowering!"

	para "The outcome will"
	line "be the same! But I"
	cont "will duel you"
	cont "again, if you"
	cont "wish."
	done

TcgRickAgainText:
	text "Hello! It's you"
	line "again! Do you wish"
	cont "to duel me!"
	done

TcgRickLockedText:
	text "Science goes step"
	line "by step. First"
	cont "test your deck"
	cont "against the"
	cont "members of my"
	cont "club."
	done

TcgRickMedalText:
	text "<PLAYER> received"
	line "the SCIENCE MEDAL!"
	done

TcgScienceClub_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  6, 15, TCG_SCIENCE_CLUB_ENTRANCE, 3
	warp_event  7, 15, TCG_SCIENCE_CLUB_ENTRANCE, 4

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  5,  5, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgJosephScript, -1
	object_event 10,  2, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgDavidScript, -1
	object_event  3,  9, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgErikScript, -1
	object_event  2,  2, SPRITE_LASS, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgRickScript, -1
