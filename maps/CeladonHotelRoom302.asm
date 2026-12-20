; Guests are placeholders: swap any of them for trainers, and the trash cans,
; bins, bookshelves and dressers make good hidden item spots.

	object_const_def
	const CELADONHOTELROOM302_ROCKER
	const CELADONHOTELROOM302_ROCKER2

CeladonHotelRoom302_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

; Jett and Brody share this script: talking to either starts a tag battle.
CeladonHotelRoom302RockersScript:
	faceplayer
	checkevent EVENT_BEAT_ROCKER_JETT
	iftrue .AfterBattle
	playmusic MUSIC_HIKER_ENCOUNTER
	opentext
	writetext CeladonHotelRoom302RockersSeenText
	waitbutton
	closetext
	winlosstext CeladonHotelRoom302JettBeatenText, 0
	tagbattle ROCKER, ROCKER_BRODY
	tagwintext CeladonHotelRoom302BrodyBeatenText
	loadtrainer ROCKER, ROCKER_JETT
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_ROCKER_JETT
.AfterBattle:
	opentext
	writetext CeladonHotelRoom302RockersAfterText
	waitbutton
	closetext
	end

CeladonHotelRoom302RockersSeenText:
	text "JETT: Our drummer"
	line "lost his sticks at"
	cont "the GAME CORNER…"

	para "BRODY: So we need"
	line "a new rhythm"
	cont "section. You!"

	para "JETT: Let's see if"
	line "you can keep up"
	cont "with a duet!"
	done

CeladonHotelRoom302JettBeatenText:
	text "JETT: Whoa! You"
	line "stole the show!"
	done

CeladonHotelRoom302BrodyBeatenText:
	text "BRODY: Totally"
	line "out of tune…"
	prompt

CeladonHotelRoom302RockersAfterText:
	text "JETT: Our band's"
	line "on tour!"

	para "BRODY: The rest of"
	line "'em are at the"
	cont "GAME CORNER again…"
	done

CeladonHotelRoom302_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  3,  7, CELADON_HOTEL_3F, 4
	warp_event  4,  7, CELADON_HOTEL_3F, 4

	db 0 ; coord events

	db 0 ; bg events

	db 2 ; object events
	object_event 10,  3, SPRITE_ROCKER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, CeladonHotelRoom302RockersScript, -1
	object_event  9,  3, SPRITE_ROCKER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, CeladonHotelRoom302RockersScript, -1
