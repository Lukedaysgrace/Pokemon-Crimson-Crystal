; The Water Club.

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
	text "Fifty laps done!"
	line "My fingers are too"
	cont "wrinkly to"
	cont "shuffle."

	para "Duel me anyway?"
	done

TcgSaraNoText:
	text "Then it's fifty"
	line "more laps!"
	done

TcgSaraYesText:
	text "4 Prizes! On your"
	line "marks!"
	done

TcgSaraWonText:
	text "Glub…"
	done

TcgSaraAfterText:
	text "You swim rings"
	line "around me!"
	done

TcgSaraLostText:
	text "First to the wall!"
	line "I win!"
	done

TcgSaraAgainText:
	text "I've dried off this"
	line "time."

	para "Duel me?"
	done

TcgAmandaAskText:
	text "Warm pool, comfy"
	line "chair, and a deck"
	cont "full of friends."

	para "Care for a slow"
	line "duel?"
	done

TcgAmandaNoText:
	text "Mind the towel on"
	line "your way."
	done

TcgAmandaYesText:
	text "4 Prizes. No"
	line "splashing!"
	done

TcgAmandaWonText:
	text "And just like"
	line "that, clouds."
	done

TcgAmandaAfterText:
	text "Still a lovely"
	line "day, isn't it?"
	done

TcgAmandaLostText:
	text "That calls for a"
	line "cold drink."
	done

TcgAmandaAgainText:
	text "I saved you the"
	line "chair with the"
	cont "good view."

	para "Duel me?"
	done

TcgJoshuaAskText:
	text "I'm the second best"
	line "here! Nobody else"
	cont "keeps a list, but"
	cont "I do."

	para "Duel me?"
	done

TcgJoshuaNoText:
	text "Noted. Under"
	line "“scared”."
	done

TcgJoshuaYesText:
	text "4 Prizes! This"
	line "goes on the list!"
	done

TcgJoshuaWonText:
	text "Third best…?"
	done

TcgJoshuaAfterText:
	text "I'm using a pencil"
	line "from now on."
	done

TcgJoshuaLostText:
	text "Still second! Ask"
	line "anybody! Ask me!"
	done

TcgJoshuaAgainText:
	text "I've redone the"
	line "list. Let's check"
	cont "it."

	para "Duel me?"
	done

TcgAmyAskText:
	text "Mmh… I'm Amy. I"
	line "just dreamed about"
	cont "you."

	para "You lost. Shall we"
	line "see?"
	done

TcgAmyNoText:
	text "Good. Ten more"
	line "minutes…"
	done

TcgAmyYesText:
	text "6 Prizes. I'm awake"
	line "now, so be"
	cont "careful!"
	done

TcgAmyWonText:
	text "I should've stayed"
	line "asleep!"

	para "Here's the WATER"
	line "MEDAL. It floats."
	cont "I checked."
	done

TcgAmyAfterText:
	text "Wake me for a"
	line "rematch. Gently."
	done

TcgAmyLostText:
	text "Just like the"
	line "dream! Good night!"
	done

TcgAmyAgainText:
	text "Yaaawn… Oh, it's"
	line "you."

	para "Duel me?"
	done

TcgAmyLockedText:
	text "Zzz… Any two of"
	line "them… then me…"
	cont "zzz…"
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
