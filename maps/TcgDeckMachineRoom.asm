; The room with the Auto Deck Machines, beside Dr. Mason's laboratory.

	object_const_def
	const TCGDECKMACHINEROOM_AARON
	const TCGDECKMACHINEROOM_TECH6
	const TCGDECKMACHINEROOM_TECH7
	const TCGDECKMACHINEROOM_TECH8

TcgDeckMachineRoom_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TcgAaronScript:
	faceplayer
	opentext
	writetext TcgAaronAskText
	yesorno
	iffalse .No
	special CheckCardDeck
	ifnotequal CARD_DECK_OK, .NoDeck
	writetext TcgAaronChooseText
	loadmenu .MenuHeader
	verticalmenu
	closewindow
	ifequal 1, .Deck1
	ifequal 2, .Deck2
	ifequal 3, .Deck3
.No:
	writetext TcgAaronNoText
	waitbutton
	closetext
	end

.NoDeck:
	farsjump CardClubNoDeckScript

.Deck1:
	card_duel_aaron TCG_LIGHTNING_AND_FIRE_DECK
.Deck2:
	card_duel_aaron TCG_WATER_AND_FIGHTING_DECK
.Deck3:
	card_duel_aaron TCG_GRASS_AND_PSYCHIC_DECK

.Won:
	writetext TcgAaronWonText
	buttonsound
	setval TCG_BOOSTER_ENERGY_RANDOM
	special CardBooster
.Lost:
	writetext TcgAaronAfterText
	waitbutton
	closetext
	end

.MenuHeader:
	db MENU_BACKUP_TILES
	menu_coords 0, 2, 19, 11
	dw .MenuData
	db 1

.MenuData:
	db STATICMENU_CURSOR
	db 4
	db "LIGHTNING & FIRE@"
	db "WATER & FIGHTING@"
	db "GRASS & PSYCHIC@"
	db "CANCEL@"

TcgAaronAskText:
	text "Ho-ho! Won't you"
	line "duel me to test"
	cont "your deck? If you"
	cont "win, I'll give you"
	cont "a Booster Pack -"
	cont "but it only"
	cont "contains Energy"
	cont "cards."

	para "Would you like to"
	line "duel Aaron?"
	done

TcgAaronNoText:
	text "It's important to"
	line "know how your Deck"
	cont "performs."
	done

TcgAaronChooseText:
	text "Ho-ho! Please"
	line "choose the deck"
	cont "you wish to duel"
	cont "against."
	done

TcgAaronYesText:
	text "Ho-ho! OK, let's"
	line "start a 4-prize"
	cont "match!"
	done

TcgAaronWonText:
	text "Ho-ho! You win!"
	line "Here you go, as"
	cont "promised!"
	done

TcgAaronAfterText:
	text "Ho-ho! How about"
	line "it? Did you get a"
	cont "feel for your"
	cont "Deck? Ho-ho! Come"
	cont "again. I'll be"
	cont "glad to duel you"
	cont "any time."
	done


TcgTech6Script:
	jumptextfaceplayer TcgTech6Text

TcgTech6Text:
	text "Isn't the Auto"
	line "Deck Machine"
	cont "great? As long as"
	cont "you have the"
	cont "necessary cards,"
	cont "this machine will"
	cont "automatically"
	cont "build a Deck for"
	cont "you!"
	done


TcgTech7Script:
	jumptextfaceplayer TcgTech7Text

TcgTech7Text:
	text "You can keep 4"
	line "decks in your DUEL"
	cont "CASE. When I have"
	cont "a new idea, I just"
	cont "change the deck I"
	cont "use the least."
	done


TcgTech8Script:
	special CountCardMedals
	ifequal NUM_CARD_MEDALS, .All
	jumptextfaceplayer TcgTech8Text
.All:
	jumptextfaceplayer TcgTech8AllText

TcgTech8Text:
	text "Most of the Auto"
	line "Deck Machines need"
	cont "a MEDAL to work -"
	cont "the MEDALS of the"
	cont "CLUB MASTERS! With"
	cont "each MEDAL you"
	cont "win, you'll be"
	cont "able to build new"
	cont "decks!"
	done

TcgTech8AllText:
	text "<PLAYER>, thanks to"
	line "you, all the Auto"
	cont "Deck Machines have"
	cont "been activated!"
	done


TcgSpareMachine:
	jumptext TcgSpareMachineText

TcgSpareMachineText:
	text "The screen says:"
	line "UNDER REPAIR."
	done


TcgAutoDeckMachine:
	opentext
	writetext TcgAutoDeckMachineText
	yesorno
	iffalse .No
	special CheckCardCollection
	iffalse .No
	setval TCG_AUTO_MACHINE
	special CardDeckMachine
.No:
	closetext
	end

TcgAutoDeckMachineText:
	text "It's an Auto Deck"
	line "Machine."

	para "Would you like to"
	line "build a Deck?"
	done


TcgFightingDeckMachine:
	card_deck_machine TcgFightingDeckMachine, TCG_FIRST_STRIKE_DECK, TCG_FIGHTING_MACHINE

TcgFightingDeckMachineOffText:
	text "It's the FIGHTING"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "It isn't working"
	line "without the"
	cont "FIGHTING MEDAL."
	done

TcgFightingDeckMachineText:
	text "It's the FIGHTING"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "Would you like to"
	line "build a Deck?"
	done


TcgRockDeckMachine:
	card_deck_machine TcgRockDeckMachine, TCG_ROCK_CRUSHER_DECK, TCG_ROCK_MACHINE

TcgRockDeckMachineOffText:
	text "It's the ROCK"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "It isn't working"
	line "without the ROCK"
	cont "MEDAL."
	done

TcgRockDeckMachineText:
	text "It's the ROCK"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "Would you like to"
	line "build a Deck?"
	done


TcgWaterDeckMachine:
	card_deck_machine TcgWaterDeckMachine, TCG_GO_GO_RAIN_DANCE_DECK, TCG_WATER_MACHINE

TcgWaterDeckMachineOffText:
	text "It's the WATER"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "It isn't working"
	line "without the WATER"
	cont "MEDAL."
	done

TcgWaterDeckMachineText:
	text "It's the WATER"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "Would you like to"
	line "build a Deck?"
	done


TcgLightningDeckMachine:
	card_deck_machine TcgLightningDeckMachine, TCG_ZAPPING_SELFDESTRUCT_DECK, TCG_LIGHTNING_MACHINE

TcgLightningDeckMachineOffText:
	text "It's the LIGHTNING"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "It isn't working"
	line "without the"
	cont "LIGHTNING MEDAL."
	done

TcgLightningDeckMachineText:
	text "It's the LIGHTNING"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "Would you like to"
	line "build a Deck?"
	done


TcgGrassDeckMachine:
	card_deck_machine TcgGrassDeckMachine, TCG_FLOWER_POWER_DECK, TCG_GRASS_MACHINE

TcgGrassDeckMachineOffText:
	text "It's the GRASS"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "It isn't working"
	line "without the GRASS"
	cont "MEDAL."
	done

TcgGrassDeckMachineText:
	text "It's the GRASS"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "Would you like to"
	line "build a Deck?"
	done


TcgPsychicDeckMachine:
	card_deck_machine TcgPsychicDeckMachine, TCG_STRANGE_PSYSHOCK_DECK, TCG_PSYCHIC_MACHINE

TcgPsychicDeckMachineOffText:
	text "It's the PSYCHIC"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "It isn't working"
	line "without the"
	cont "PSYCHIC MEDAL."
	done

TcgPsychicDeckMachineText:
	text "It's the PSYCHIC"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "Would you like to"
	line "build a Deck?"
	done


TcgScienceDeckMachine:
	card_deck_machine TcgScienceDeckMachine, TCG_WONDERS_OF_SCIENCE_DECK, TCG_SCIENCE_MACHINE

TcgScienceDeckMachineOffText:
	text "It's the SCIENCE"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "It isn't working"
	line "without the"
	cont "SCIENCE MEDAL."
	done

TcgScienceDeckMachineText:
	text "It's the SCIENCE"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "Would you like to"
	line "build a Deck?"
	done


TcgFireDeckMachine:
	card_deck_machine TcgFireDeckMachine, TCG_FIRE_CHARGE_DECK, TCG_FIRE_MACHINE

TcgFireDeckMachineOffText:
	text "It's the FIRE"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "It isn't working"
	line "without the FIRE"
	cont "MEDAL."
	done

TcgFireDeckMachineText:
	text "It's the FIRE"
	line "MEDAL Auto Deck"
	cont "Machine."

	para "Would you like to"
	line "build a Deck?"
	done


TcgDeckMachineRoom_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event  0,  5, TCG_MASON_LABORATORY, 3
	warp_event  0,  6, TCG_MASON_LABORATORY, 4

	db 0 ; coord events

	db 20 ; bg events
	bg_event  1,  1, BGEVENT_READ, TcgAutoDeckMachine
	bg_event  2,  1, BGEVENT_READ, TcgAutoDeckMachine
	bg_event  3,  1, BGEVENT_READ, TcgFightingDeckMachine
	bg_event  4,  1, BGEVENT_READ, TcgFightingDeckMachine
	bg_event  5,  1, BGEVENT_READ, TcgRockDeckMachine
	bg_event  6,  1, BGEVENT_READ, TcgRockDeckMachine
	bg_event  7,  1, BGEVENT_READ, TcgWaterDeckMachine
	bg_event  8,  1, BGEVENT_READ, TcgWaterDeckMachine
	bg_event  9,  1, BGEVENT_READ, TcgLightningDeckMachine
	bg_event 10,  1, BGEVENT_READ, TcgLightningDeckMachine
	bg_event  7,  5, BGEVENT_READ, TcgGrassDeckMachine
	bg_event  8,  5, BGEVENT_READ, TcgGrassDeckMachine
	bg_event  9,  5, BGEVENT_READ, TcgPsychicDeckMachine
	bg_event 10,  5, BGEVENT_READ, TcgPsychicDeckMachine
	bg_event  7,  9, BGEVENT_READ, TcgScienceDeckMachine
	bg_event  8,  9, BGEVENT_READ, TcgScienceDeckMachine
	bg_event  9,  9, BGEVENT_READ, TcgFireDeckMachine
	bg_event 10,  9, BGEVENT_READ, TcgFireDeckMachine
	bg_event  1,  9, BGEVENT_READ, TcgSpareMachine
	bg_event  2,  9, BGEVENT_READ, TcgSpareMachine

	db 4 ; object events
	object_event  5,  7, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgAaronScript, -1
	object_event  3,  4, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgTech6Script, -1
	object_event  9,  7, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgTech7Script, -1
	object_event  4, 11, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgTech8Script, -1
