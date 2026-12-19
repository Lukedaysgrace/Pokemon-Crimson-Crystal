	object_const_def ; object_event constants
	const ROUTE6_POKEFAN_M1
	const ROUTE6_POKEFAN_M2
	const ROUTE6_POKEFAN_M3
	const ROUTE6_PSYCHIC_F

Route6_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TrainerPokefanmRex:
	trainer POKEFANS, REXANDANNA, EVENT_BEAT_POKEFANM_REX, PokefanmRexSeenText, PokefanmRexBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext PokefanmRexAfterBattleText
	waitbutton
	closetext
	end

TrainerPokefanfAnna:
	trainer POKEFANS, REXANDANNA, EVENT_BEAT_POKEFANM_REX, PokefanfAnnaSeenText, PokefanfAnnaBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext PokefanfAnnaAfterBattleText
	waitbutton
	closetext
	end

TrainerPsychicLotus:
	trainer PSYCHIC_F, LOTUS, EVENT_BEAT_PSYCHIC_LOTUS, PsychicLotusSeenText, PsychicLotusBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext PsychicLotusAfterBattleText
	waitbutton
	closetext
	end

Route6PokefanMScript:
	jumptextfaceplayer Route6PokefanMText

Route6UndergroundPathSign:
	jumptext Route6UndergroundPathSignText

Route6PokefanMText:
	text "The road is closed"
	line "until the problem"

	para "at the POWER PLANT"
	line "is solved."
	done

Route6UndergroundPathSignText:
	text "UNDERGROUND PATH"

	para "CERULEAN CITY -"
	line "VERMILION CITY"
	done

PokefanmRexSeenText:
	text "Everyone says"
	line "DONPHAN isn't"
	cont "cute. Everyone is"
	cont "wrong!"
	done

PokefanmRexBeatenText:
	text "My poor DONPHAN!"
	done

PokefanmRexAfterBattleText:
	text "Look at those"
	line "little ears flap"
	cont "when it charges!"

	para "How can anyone say"
	line "that isn't"
	cont "adorable?"
	done

PokefanfAnnaSeenText:
	text "SNORLAX is the"
	line "cutest #MON"
	cont "there is. Just"
	cont "look at that"
	cont "sleepy face!"
	done

PokefanfAnnaBeatenText:
	text "My SNORLAX!"
	done

PokefanfAnnaAfterBattleText:
	text "My SNORLAX naps on"
	line "my bed. Well, it"
	cont "naps on my whole"
	cont "room."

	para "I sleep on the"
	line "couch now. Worth"
	cont "it!"
	done

PsychicLotusSeenText:
	text "Shhhhh. Can't you"
	line "see I'm meditating?"
	done

PsychicLotusBeatenText:
	text "My inner peace…"
	line "Shattered…"
	done

PsychicLotusAfterBattleText:
	text "A calm mind sees"
	line "every move before"
	cont "it is made."

	para "Mine was clearly"
	line "not calm enough."
	cont "Now, please… shh."
	done

Route6_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event 17,  3, ROUTE_6_UNDERGROUND_PATH_ENTRANCE, 1
	warp_event  6,  1, ROUTE_6_SAFFRON_GATE, 3

	db 0 ; coord events

	db 1 ; bg events
	bg_event 19,  5, BGEVENT_READ, Route6UndergroundPathSign

	db 4 ; object events
	object_event 17,  4, SPRITE_POKEFAN_M, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 2, Route6PokefanMScript, EVENT_ROUTE_5_6_POKEFAN_M_BLOCKS_UNDERGROUND_PATH
	object_event  9, 12, SPRITE_POKEFAN_M, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 0, TrainerPokefanmRex, -1
	object_event 10, 12, SPRITE_POKEFAN_F, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_TRAINER, 0, TrainerPokefanfAnna, -1
	object_event 16, 10, SPRITE_PSYCHIC_F, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_PSYCHIC_F, OBJECTTYPE_TRAINER, 3, TrainerPsychicLotus, -1
