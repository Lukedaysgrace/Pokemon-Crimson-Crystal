; Guests are placeholders: swap any of them for trainers, and the trash cans,
; bins, bookshelves and dressers make good hidden item spots.

	object_const_def
	const CELADONHOTELROOM303_SCIENTIST

CeladonHotelRoom303_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TrainerScientistHollis:
	trainer SCIENTIST, SCIENTIST_HOLLIS, EVENT_BEAT_SCIENTIST_HOLLIS, ScientistHollisSeenText, ScientistHollisBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext ScientistHollisAfterBattleText
	waitbutton
	closetext
	end

ScientistHollisSeenText:
	text "I'm presenting a"
	line "paper at a"
	cont "conference here"
	cont "tomorrow!"

	para "All that stomping"
	line "around… I'll just"
	cont "have to make you"
	cont "be quiet!"
	done

ScientistHollisBeatenText:
	text "My hypothesis…"
	line "disproven!"
	done

ScientistHollisAfterBattleText:
	text "I suppose I can"
	line "use this battle as"
	cont "data for my talk."

	para "Now please keep it"
	line "down!"
	done

CeladonHotelRoom303_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  6,  7, CELADON_HOTEL_3F, 5
	warp_event  7,  7, CELADON_HOTEL_3F, 5

	db 0 ; coord events

	db 0 ; bg events

	db 1 ; object events
	object_event  7,  3, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerScientistHollis, -1
