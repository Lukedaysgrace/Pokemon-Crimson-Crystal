; The Water Club. Made by tools/tcg/duelists.py from the original game.

	object_const_def
	const TCGWATERCLUB_SARA
	const TCGWATERCLUB_AMANDA
	const TCGWATERCLUB_JOSHUA
	const TCGWATERCLUB_AMY

TcgWaterClub_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TcgSaraScript:
	card_duelist TcgSara, TCG_WATERFRONT_POKEMON_DECK

TcgAmandaScript:
	card_duelist TcgAmanda, TCG_LONELY_FRIENDS_DECK

TcgJoshuaScript:
	card_duelist TcgJoshua, TCG_SOUND_OF_THE_WAVES_DECK

TcgAmyScript:
	card_club_master TcgAmy, TCG_GO_GO_RAIN_DANCE_DECK, TCG_WATERFRONT_POKEMON_DECK, TCG_LONELY_FRIENDS_DECK, TCG_SOUND_OF_THE_WAVES_DECK

TcgSaraAskText:
	text "It feels so good"
	line "to swim in the"
	cont "pool! Do you want"
	cont "to take a swim? Or"
	cont "would you rather"
	cont "duel?"

	para "Would you like to"
	line "duel Sara?"
	done

TcgSaraNoText:
	text "No? Then maybe"
	line "I'll go for a dip."
	done

TcgSaraYesText:
	text "There will be 2"
	line "Prizes. The duel"
	cont "will be 1 match."

	para "OK, let's start!"
	done

TcgSaraWonText:
	text "Uh-oh! I guess I"
	line "lost… Maybe I"
	cont "shouldn't have"
	cont "been swimming so"
	cont "much."
	done

TcgSaraAfterText:
	text "I guess I have to"
	line "practice more to"
	cont "improve my #MON"
	cont "card game."
	done

TcgSaraLostText:
	text "It might look like"
	line "all I can do is"
	cont "swim, but I play a"
	cont "pretty mean game"
	cont "of #MON Trading"
	cont "Cards! Do you want"
	cont "to join the Water"
	cont "Club?"
	done

TcgSaraAgainText:
	text "It feels so good"
	line "to swim in the"
	cont "pool! Do you want"
	cont "to take a swim? Or"
	cont "would you rather"
	cont "duel?"

	para "Would you like to"
	line "duel Sara?"
	done

TcgAmandaAskText:
	text "Doesn't it feel"
	line "good to relax by"
	cont "the pool? Isn't it"
	cont "wonderful to duel"
	cont "in a place like"
	cont "this?"

	para "Would you like to"
	line "duel Amanda?"
	done

TcgAmandaNoText:
	text "Why… How boring!"
	done

TcgAmandaYesText:
	text "OK, we'll play"
	line "with 3 Prizes."

	para "It'll be a 1-match"
	line "duel!"
	done

TcgAmandaWonText:
	text "Oops, I lost! Now"
	line "I'm in trouble!"
	done

TcgAmandaAfterText:
	text "Losing kind of"
	line "destroys the"
	cont "atmosphere of the"
	cont "place."
	done

TcgAmandaLostText:
	text "Winning in such"
	line "nice surroundings"
	cont "makes it all the"
	cont "more pleasurable!"
	done

TcgAmandaAgainText:
	text "Doesn't it feel"
	line "good to relax by"
	cont "the pool? Isn't it"
	cont "wonderful to duel"
	cont "in a place like"
	cont "this?"

	para "Would you like to"
	line "duel Amanda?"
	done

TcgJoshuaAskText:
	text "You wish to duel"
	line "against me?"

	para "Would you like to"
	line "duel Joshua?"
	done

TcgJoshuaNoText:
	text "You don't want to"
	line "duel? Are you"
	cont "afraid you won't"
	cont "be able to defeat"
	cont "me? That's"
	cont "understandable"
	cont "since I'm very"
	cont "good!"
	done

TcgJoshuaYesText:
	text "OK, this will be a"
	line "1-match duel with"
	cont "4 Prizes!"
	done

TcgJoshuaWonText:
	text "What!?! How could"
	line "I lose?"
	done

TcgJoshuaAfterText:
	text "How could this be?"
	line "It must be luck!"

	para "Yeah, that's what"
	line "it was!"
	done

TcgJoshuaLostText:
	text "How's that! I win!"
	line "Too bad for you,"
	cont "but I'm the second"
	cont "best player after"
	cont "Amy!"
	done

TcgJoshuaAgainText:
	text "You wish to duel"
	line "against me?"

	para "Would you like to"
	line "duel Joshua?"
	done

TcgAmyAskText:
	text "Aren't you"
	line "<PLAYER>? So you"
	cont "decided you want"
	cont "to duel me?"

	para "Would you like to"
	line "duel Amy?"
	done

TcgAmyNoText:
	text "No? How boring! I"
	line "was looking"
	cont "forward to a game"
	cont "of #MON Trading"
	cont "Cards. Well, come"
	cont "see me again!"
	done

TcgAmyYesText:
	text "OK! A 1-Match duel"
	line "with 6 Prizes!"

	para "Let's do it!"
	done

TcgAmyWonText:
	text "Oh, no! I lost!?!"
	done

TcgAmyAfterText:
	text "Come see me again!"
	line "I'd like to duel"
	cont "you again"
	cont "sometime!"
	done

TcgAmyLostText:
	text "Hah! I'm the best!"
	line "Come see me again"
	cont "sometime! I'd like"
	cont "another duel!"
	done

TcgAmyAgainText:
	text "Hi, <PLAYER>. Nice"
	line "to see you"
	cont "again!!! Did you"
	cont "come to play the"
	cont "#MON Trading"
	cont "Card Game?"

	para "Would you like to"
	line "duel Amy?"
	done

TcgAmyLockedText:
	text "Zzz… Beat"
	line "everybody by the"
	cont "pool, then wake me"
	cont "up…"
	done

TcgAmyMedalText:
	text "<PLAYER> received"
	line "the WATER MEDAL!"
	done

TcgWaterClub_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  6, 15, TCG_WATER_CLUB_ENTRANCE, 3
	warp_event  7, 15, TCG_WATER_CLUB_ENTRANCE, 4

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  3,  9, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgSaraScript, -1
	object_event 11, 10, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, TcgAmandaScript, -1
	object_event 11,  4, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_ROCK, OBJECTTYPE_SCRIPT, 0, TcgJoshuaScript, -1
	object_event 10,  3, SPRITE_LASS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgAmyScript, -1
