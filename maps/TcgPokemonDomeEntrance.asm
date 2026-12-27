; The way into the Pokemon Dome.

TcgPokemonDomeEntrance_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TcgPlateOfLegends:
	jumptext TcgPlateOfLegendsText

TcgPlateOfLegendsText:
	text "“Defeat the"
	line "MASTERS of the 8"
	cont "CLUBS. Then defeat"
	cont "the GRAND MASTERS."

	para "The Legendary"
	line "Cards will choose"
	cont "their heir.”"
	done


TcgDomeDoor:
	opentext
	special CountCardMedals
	ifequal NUM_CARD_MEDALS, .Open
	writetext TcgDomeDoorClosedText
	waitbutton
	closetext
	end

.Open:
	checkcardevent CARD_EVENT_LEGENDARY_CARDS
	iftrue .Champion
	writetext TcgDomeDoorRonaldText ; he is inside already
	sjump .Enter
.Champion:
	writetext TcgDomeDoorOpenText
.Enter:
	waitbutton
	closetext
	playsound SFX_ENTER_DOOR
	warpfacing UP, TCG_POKEMON_DOME, 7, 13
	end

TcgDomeDoorClosedText:
	text "The door won't"
	line "move."

	para "“Only those with"
	line "all 8 MEDALS may"
	cont "enter.”"
	done

TcgDomeDoorRonaldText:
	text "The 8 MEDALS glow…"
	line "The door swings"
	cont "open!"

	para "The guest book"
	line "beside it has one"
	cont "new name today:"
	cont "RONALD."
	done

TcgDomeDoorOpenText:
	text "The 8 MEDALS glow…"
	line "The door swings"
	cont "open!"
	done


TcgDomeBookVol1:
	jumptext TcgDomeBookVol1Text

TcgDomeBookVol1Text:
	text "“The first"
	line "Legendary Card is"
	cont "<Lv>37 MOLTRES."

	para "Firegiver puts"
	line "Fire Energy in"
	cont "your hand."

	para "COURTNEY, the Fire"
	line "Queen, holds it.”"
	done


TcgDomeBookVol2:
	jumptext TcgDomeBookVol2Text

TcgDomeBookVol2Text:
	text "“The second is"
	line "<Lv>68 ZAPDOS."

	para "Peal of Thunder"
	line "strikes as soon as"
	cont "it's played."

	para "STEVE, the Thunder"
	line "Master, holds it.”"
	done


TcgDomeBookVol3:
	jumptext TcgDomeBookVol3Text

TcgDomeBookVol3Text:
	text "“The third is <Lv>37"
	line "ARTICUNO."

	para "Quickfreeze can"
	line "paralyze as soon"
	cont "as it's played."

	para "JACK, the Ice"
	line "Master, holds it.”"
	done


TcgDomeBookVol4:
	jumptext TcgDomeBookVol4Text

TcgDomeBookVol4Text:
	text "“The fourth is"
	line "<Lv>41 DRAGONITE."

	para "Healing Wind heals"
	line "your #MON as"
	cont "soon as it's"
	cont "played."

	para "ROD, their leader,"
	line "holds it.”"
	done


TcgDomeBookMasters:
	jumptext TcgDomeBookMastersText

TcgDomeBookMastersText:
	text "“COURTNEY, STEVE,"
	line "JACK and ROD duel"
	cont "one after another."

	para "Lose to any of"
	line "them, and you"
	cont "start over.”"
	done


TcgDomeBookMedals:
	jumptext TcgDomeBookMedalsText

TcgDomeBookMedalsText:
	text "“Each MEDAL holds"
	line "its club's deck"
	cont "secrets."

	para "Auto Deck Machines"
	line "can read them.”"
	done


TcgPokemonDomeEntrance_MapEvents:
	db 0, 0 ; filler

	db 4 ; warp events
	warp_event  7,  8, TCG_POKEMON_DOME_TOWN, TCG_POKEMON_DOME_DOOR
	warp_event  8,  8, TCG_POKEMON_DOME_TOWN, TCG_POKEMON_DOME_DOOR + 1
	warp_event 11,  1, TCG_POKEMON_DOME, 1
	warp_event 12,  1, TCG_POKEMON_DOME, 2

	db 0 ; coord events

	db 10 ; bg events
	bg_event  1,  1, BGEVENT_READ, TcgDomeBookVol1
	bg_event  2,  1, BGEVENT_READ, TcgDomeBookVol2
	bg_event  3,  1, BGEVENT_READ, TcgDomeBookVol3
	bg_event  1,  4, BGEVENT_READ, TcgDomeBookVol4
	bg_event  2,  4, BGEVENT_READ, TcgDomeBookMasters
	bg_event  3,  4, BGEVENT_READ, TcgDomeBookMedals
	bg_event  9,  0, BGEVENT_READ, TcgPlateOfLegends
	bg_event 10,  0, BGEVENT_READ, TcgPlateOfLegends
	bg_event 11,  0, BGEVENT_READ, TcgDomeDoor
	bg_event 12,  0, BGEVENT_READ, TcgDomeDoor

	db 0 ; object events
