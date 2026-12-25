; Guests are placeholders: swap any of them for trainers, and the trash cans,
; bins, bookshelves and dressers make good hidden item spots.

	object_const_def
	const CELADONHOTELROOM301_COOLTRAINER_F

CeladonHotelRoom301_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TrainerCooltrainerfMargo:
	trainer COOLTRAINERF, COOLTRAINERF_MARGO, EVENT_BEAT_COOLTRAINERF_MARGO, CooltrainerfMargoSeenText, CooltrainerfMargoBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext CooltrainerfMargoAfterBattleText
	waitbutton
	closetext
	end

CeladonHotelRoom301HiddenPPUp:
	hiddenitem PP_UP, EVENT_CELADON_HOTEL_ROOM_301_HIDDEN_PP_UP

CooltrainerfMargoSeenText:
	text "I'm in town to"
	line "challenge ERIKA."

	para "Fire and ice beat"
	line "grass, right? Let"
	cont "me warm up on you!"
	done

CooltrainerfMargoBeatenText:
	text "If I lose to you,"
	line "how will I beat"
	cont "ERIKA?"
	done

CooltrainerfMargoAfterBattleText:
	text "I'd better get"
	line "some rest before"
	cont "my GYM battle."

	para "Good night!"
	done

CeladonHotelRoom301_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  5,  7, CELADON_HOTEL_3F, 3
	warp_event  6,  7, CELADON_HOTEL_3F, 3

	db 0 ; coord events

	db 1 ; bg events
	bg_event  5,  1, BGEVENT_ITEM, CeladonHotelRoom301HiddenPPUp

	db 1 ; object events
	object_event  8,  2, SPRITE_COOLTRAINER_F_NEW, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerCooltrainerfMargo, -1
