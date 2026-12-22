; The way into the Fire Club.

	object_const_def
	const TCGFIRECLUBENTRANCE_CLERK
	const TCGFIRECLUBENTRANCE_ENERGYLAD
	const TCGFIRECLUBENTRANCE_RONALD
	const TCGFIRECLUBENTRANCE_IMAKUNI

TcgFireClubEntrance_MapScripts:
	db 0 ; scene scripts

	db 1 ; callbacks
	callback MAPCALLBACK_OBJECTS, .Visitor

.Visitor:
	card_club_visitor

TcgFireClubEntranceClerkScript:
	jumptextfaceplayer TcgFireClubEntranceClerkText

TcgFireClubEntranceRonaldScript:
	farsjump CardClubRonaldScript

TcgFireClubEntranceImakuniScript:
	farsjump CardClubImakuniScript

TcgFireClubEntranceClerkText:
	text "This is the FIRE"
	line "CLUB. It gets hot"
	cont "in there!"
	done

TcgEnergyLadScript:
	faceplayer
	opentext
	checkcardevent CARD_EVENT_GAVE_ENERGY
	iftrue .Done
	special CountCardMedals
	ifless 3, .Later
	writetext TcgEnergyLadAskText
	yesorno
	iffalse .No
	callasm CountLooseEnergy
	iffalse .None
	callasm TakeLooseEnergy
	setcardevent CARD_EVENT_GAVE_ENERGY
	writetext TcgEnergyLadGaveText
	buttonsound
	writetext TcgEnergyLadSlowpokeText
	buttonsound
	setval TCG_CARD_SLOWPOKE_LV9
	special ReceiveCard
.Done:
	writetext TcgEnergyLadDoneText
	waitbutton
	closetext
	end

.Later:
	writetext TcgEnergyLadLaterText
	waitbutton
	closetext
	end

.No:
	writetext TcgEnergyLadNoText
	waitbutton
	closetext
	end

.None:
	writetext TcgEnergyLadNoneText
	waitbutton
	closetext
	end

TcgEnergyLadAskText:
	text "When you build a"
	line "lot of decks, you"
	cont "start to run out"
	cont "of Energy cards."

	para "Please give me"
	line "your Energy cards!"

	para "Give me all the"
	line "Energy cards that"
	cont "aren't in your"
	cont "Deck!!! Gimme,"
	cont "Gimme! Gimme all"
	cont "of 'em!!!"

	para "Give him all the"
	line "Energy cards that"
	cont "aren't in a deck?"
	done

TcgEnergyLadNoText:
	text "You're so mean!"
	line "It's OK! I'll wait"
	cont "here. Meanie!"
	done

TcgEnergyLadNoneText:
	text "All your Energy"
	line "cards are in your"
	cont "Deck… Then I can't"
	cont "ask for them. Bye!"
	done

TcgEnergyLadGaveText:
	text "<PLAYER> gave away"
	line "all the loose"
	cont "Energy cards!"
	done

TcgEnergyLadSlowpokeText:
	text "Wow! Thanks! Since"
	line "you were so nice,"
	cont "you can have this."

	para "I found it behind"
	line "the bookcase!"
	done

TcgEnergyLadDoneText:
	text "Energy! Energy! I"
	line "have so much"
	cont "Energy now!"
	done

TcgEnergyLadLaterText:
	text "Energy! Energy!"
	line "Energy cards are"
	cont "very important!"

	para "Come back and see"
	line "me when you've won"
	cont "3 MEDALS!"
	done


TcgFireClubEntrance_MapEvents:
	db 0, 0 ; filler

	db 4 ; warp events
	warp_event  4,  8, TCG_FIRE_CLUB_TOWN, TCG_FIRE_CLUB_DOOR
	warp_event  5,  8, TCG_FIRE_CLUB_TOWN, TCG_FIRE_CLUB_DOOR
	warp_event  4,  0, TCG_FIRE_CLUB, 1
	warp_event  5,  0, TCG_FIRE_CLUB, 2

	db 0 ; coord events

	db 0 ; bg events

	db 4 ; object events
	object_event  3,  2, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, TcgFireClubEntranceClerkScript, -1
	object_event  7,  3, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, TcgEnergyLadScript, -1
	object_event  2,  5, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgFireClubEntranceRonaldScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	object_event  6,  5, SPRITE_ROCKER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgFireClubEntranceImakuniScript, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
