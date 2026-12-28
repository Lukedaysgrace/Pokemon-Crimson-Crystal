	object_const_def ; object_event constants
	const CIANWOODPHOTOSTUDIO_FISHING_GURU
	const CIANWOODPHOTOSTUDIO_MOVE_REMINDER

CianwoodPhotoStudio_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

CianwoodPhotoStudioFishingGuruScript:
	faceplayer
	opentext
	writetext CianwoodPhotoStudioFishingGuruText_Question
	yesorno
	iffalse .Refused
	writetext CianwoodPhotoStudioFishingGuruText_Yes
	waitbutton
	special PhotoStudio
	waitbutton
	closetext
	end

.Refused:
	writetext CianwoodPhotoStudioFishingGuruText_No
	waitbutton
	closetext
	end

CianwoodMoveReminderScript:
; Same service and fee as the one in Blackthorn City.
	faceplayer
	opentext
	checkmoney YOUR_MONEY, 1000
	ifequal HAVE_LESS, .NotEnoughMoney
	special MoveReminder
	ifequal FALSE, .TeachMove
	waitbutton
	closetext
	end

.TeachMove:
	takemoney YOUR_MONEY, 1000
	waitsfx
	playsound SFX_TRANSACTION
	writetext CianwoodMoveReminderDoneText
	waitbutton
	closetext
	end

.NotEnoughMoney:
	writetext CianwoodMoveReminderNotEnoughMoneyText
	waitbutton
	closetext
	end

CianwoodMoveReminderDoneText:
	text "There we go!"
	line "That's ¥1000."
	done

CianwoodMoveReminderNotEnoughMoneyText:
	text "Sorry, you don't"
	line "have enough money."
	done

CianwoodPhotoStudioFishingGuruText_Question:
	text "You have magnifi-"
	line "cent #MON with"
	cont "you."

	para "How about a photo"
	line "for a souvenir?"
	done

CianwoodPhotoStudioFishingGuruText_Yes:
	text "OK! Big smile now!"
	done

CianwoodPhotoStudioFishingGuruText_No:
	text "Oh, that's too"
	line "bad. I thought it"

	para "would be a great"
	line "memento…"
	done

CianwoodPhotoStudio_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  2,  7, CIANWOOD_CITY, 5
	warp_event  3,  7, CIANWOOD_CITY, 5

	db 0 ; coord events

	db 0 ; bg events

	db 2 ; object events
	object_event  2,  3, SPRITE_FISHING_GURU, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CianwoodPhotoStudioFishingGuruScript, -1
	object_event  5,  4, SPRITE_UNUSED_GUY, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, CianwoodMoveReminderScript, -1
