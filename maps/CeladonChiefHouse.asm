	object_const_def
	const CELADONCHIEFHOUSE_EGG_MOVE_TUTOR
	const CELADONCHIEFHOUSE_BLASTOISE

CeladonChiefHouse_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

EggMoveTutorScript:
	faceplayer
	opentext
	checkmoney YOUR_MONEY, 5000
	ifequal HAVE_LESS, .NotEnoughMoney
	special EggMoveTutor
	ifequal FALSE, .TeachMove
	waitbutton
	closetext
	end

.TeachMove:
	takemoney YOUR_MONEY, 5000
	waitsfx
	playsound SFX_TRANSACTION
	writetext EggMoveTutorDoneText
	waitbutton
	closetext
	end

.NotEnoughMoney:
	writetext EggMoveTutorNotEnoughMoneyText
	waitbutton
	closetext
	end

EggMoveTutorDoneText:
	text "There we go!"
	line "That's ¥5000."
	done

EggMoveTutorNotEnoughMoneyText:
	text "Sorry, you don't"
	line "have enough money."
	done

CeladonChiefHouseBlastoiseScript:
	opentext
	writetext CeladonChiefHouseBlastoiseText
	cry BLASTOISE
	waitbutton
	closetext
	end

CeladonChiefHouseBlastoiseText:
	text "BLASTOISE: Blast!"
	done

CeladonChiefHouse_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  2,  7, CELADON_CITY, 11
	warp_event  3,  7, CELADON_CITY, 11

	db 0 ; coord events

	db 0 ; bg events

	db 2 ; object events
	object_event  4,  2, SPRITE_MOVE_TUTOR, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_PURPLE, OBJECTTYPE_SCRIPT, 0, EggMoveTutorScript, -1
	object_event  3,  2, SPRITE_BLASTOISE, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, CeladonChiefHouseBlastoiseScript, -1
