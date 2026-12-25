; The way into the Pokemon Dome.

TcgPokemonDomeEntrance_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TcgPlateOfLegends:
	jumptext TcgPlateOfLegendsText

TcgPlateOfLegendsText:
	text "“Those in search"
	line "of the Legendary"
	cont "#MON Cards…"

	para "Defeat the Masters"
	line "of the 8 Clubs and"
	cont "attain the 8"
	cont "Medals. Once"
	cont "attained, defeat"
	cont "the Grand Master"
	cont "here at #MON"
	cont "Dome… Then you"
	cont "shall inherit the"
	cont "Legendary #MON"
	cont "Cards.”"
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
	writetext TcgDomeDoorOpenText
	waitbutton
	closetext
	playsound SFX_ENTER_DOOR
	warpfacing UP, TCG_POKEMON_DOME, 7, 13
	end

TcgDomeDoorClosedText:
	text "Only those who"
	line "have won all 8"
	cont "Master Medals may"
	cont "enter the Grand"
	cont "Hall. You have not"
	cont "won all the Master"
	cont "Medals. Leave this"
	cont "place!"
	done

TcgDomeDoorOpenText:
	text "Only those who"
	line "have won all 8"
	cont "Master Medals may"
	cont "enter the Grand"
	cont "Hall. You have won"
	cont "all 8 Master"
	cont "Medals! Enter the"
	cont "Grand Hall!"
	done


TcgDomeBookVol1:
	jumptext TcgDomeBookVol1Text

TcgDomeBookVol1Text:
	text "The first of the"
	line "Legendary #MON"
	cont "Cards is <Lv>37"
	cont "Moltres. With"
	cont "Firegiver, you can"
	cont "place Fire Energy"
	cont "cards in your"
	cont "hand! Also, Dive"
	cont "Bomb is a powerful"
	cont "attack! Grand"
	cont "Master Courtney,"
	cont "the Fire Queen,"
	cont "owns this card!"
	done


TcgDomeBookVol2:
	jumptext TcgDomeBookVol2Text

TcgDomeBookVol2Text:
	text "The second"
	line "Legendary #MON"
	cont "Card is <Lv>68"
	cont "Zapdos. With Peal"
	cont "of Thunder, just"
	cont "putting this card"
	cont "on the bench"
	cont "causes damage!"

	para "Also, Big Thunder"
	line "is a powerful"
	cont "attack! The"
	cont "Thunder Grand"
	cont "Master, Steve,"
	cont "owns this card!"
	done


TcgDomeBookVol3:
	jumptext TcgDomeBookVol3Text

TcgDomeBookVol3Text:
	text "The third"
	line "Legendary #MON"
	cont "Card is <Lv>37"
	cont "Articuno. Its"
	cont "Quickfreeze will"
	cont "paralyze"
	cont "opponents' #MON"
	cont "when the card is"
	cont "put in play! Also,"
	cont "Ice Breath is a"
	cont "powerful Attack!"

	para "Grand Master Jack,"
	line "the Ice-man, owns"
	cont "this card!"
	done


TcgDomeBookVol4:
	jumptext TcgDomeBookVol4Text

TcgDomeBookVol4Text:
	text "The fourth"
	line "Legendary #MON"
	cont "Card is <Lv>41"
	cont "Dragonite. Its"
	cont "Healing Wind will"
	cont "heal damage done"
	cont "to #MON when"
	cont "this card is"
	cont "played! Also, Slam"
	cont "is a powerful"
	cont "attack! Rod,"
	cont "Leader of the"
	cont "Grand Masters,"
	cont "owns this card!"
	done


TcgDomeBookMasters:
	jumptext TcgDomeBookMastersText

TcgDomeBookMastersText:
	text "Courtney, Steve,"
	line "Jack and Rod - the"
	cont "4 Grand Masters"
	cont "who defend the"
	cont "Legendary #MON"
	cont "Cards - are all"
	cont "master players of"
	cont "the #MON"
	cont "Trading Card Game!"
	done


TcgDomeBookMedals:
	jumptext TcgDomeBookMedalsText

TcgDomeBookMedalsText:
	text "There are a total"
	line "of 8 Master Medals"
	cont "owned by the Club"
	cont "Masters. It is"
	cont "said that the"
	cont "secret of their"
	cont "Club's deck is"
	cont "encrypted in the"
	cont "Master Medals."

	para "Some say the"
	line "medals were a gift"
	cont "from the Grand"
	cont "Masters."
	done


TcgPokemonDomeEntrance_MapEvents:
	db 0, 0 ; filler

	db 4 ; warp events
	warp_event  7,  8, TCG_POKEMON_DOME_TOWN, TCG_POKEMON_DOME_DOOR
	warp_event  8,  8, TCG_POKEMON_DOME_TOWN, TCG_POKEMON_DOME_DOOR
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
