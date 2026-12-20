; Guests are placeholders: swap any of them for trainers, and the trash cans,
; bins, bookshelves and dressers make good hidden item spots.

	object_const_def
	const CELADONHOTELPENTHOUSE_GENTLEMAN

CeladonHotelPenthouse_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TrainerGentlemanWinston:
	trainer GENTLEMAN, GENTLEMAN_WINSTON, EVENT_BEAT_GENTLEMAN_WINSTON, GentlemanWinstonSeenText, GentlemanWinstonBeatenText, 0, .Script

.Script:
	endifjustbattled
	opentext
	writetext GentlemanWinstonAfterBattleText
	waitbutton
	closetext
	end

GentlemanWinstonSeenText:
	text "Hm? Who let you"
	line "into my suite?"

	para "Do you have any"
	line "idea who I am?"

	para "I paid for peace"
	line "and quiet, and I"
	cont "intend to get it!"

	para "I'll throw you out"
	line "myself!"
	done

GentlemanWinstonBeatenText:
	text "Preposterous!"
	line "Bested in my own"
	cont "suite!"
	done

GentlemanWinstonAfterBattleText:
	text "Hmph. I suppose"
	line "you may stay…"

	para "But do wipe your"
	line "shoes. That carpet"
	cont "costs more than"
	cont "your bicycle."
	done

CeladonHotelPenthouse_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  7,  9, CELADON_HOTEL_4F, 3
	warp_event  8,  9, CELADON_HOTEL_4F, 3

	db 0 ; coord events

	db 0 ; bg events

	db 1 ; object events
	object_event  7,  6, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_TRAINER, 3, TrainerGentlemanWinston, -1
