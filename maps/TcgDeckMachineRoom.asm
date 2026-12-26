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
	text "Ho-ho! Let's see if"
	line "that deck holds"
	cont "up."

	para "Win, and I'll give"
	line "you a pack of"
	cont "Energy cards."

	para "Duel me?"
	done

TcgAaronNoText:
	text "Ho-ho! Another"
	line "day, then."
	done

TcgAaronChooseText:
	text "Which of my decks"
	line "do you fancy?"
	done

TcgAaronYesText:
	text "4 Prizes! Ho-ho,"
	line "here we go!"
	done

TcgAaronWonText:
	text "Ho-ho! It holds up"
	line "fine! Your Energy,"
	cont "as promised."
	done

TcgAaronAfterText:
	text "My door's always"
	line "open. The lock"
	cont "broke. Ho-ho!"
	done


TcgTech6Script:
	jumptextfaceplayer TcgTech6Text

TcgTech6Text:
	text "If you own the"
	line "cards, the machine"
	cont "builds the deck."

	para "Perfect for lazy"
	line "days!"
	done


TcgTech7Script:
	jumptextfaceplayer TcgTech7Text

TcgTech7Text:
	text "The DUEL CASE"
	line "holds 4 decks."

	para "That's one more"
	line "than I have ideas."
	done


TcgTech8Script:
	special CountCardMedals
	ifequal NUM_CARD_MEDALS, .All
	jumptextfaceplayer TcgTech8Text
.All:
	jumptextfaceplayer TcgTech8AllText

TcgTech8Text:
	text "Most of these"
	line "machines need a"
	cont "MEDAL from a CLUB"
	cont "MASTER."

	para "Each MEDAL you win"
	line "wakes one up!"
	done

TcgTech8AllText:
	text "Every machine is"
	line "running! Listen to"
	cont "that hum…"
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

	para "Build a deck?"
	done


TcgFightingDeckMachine:
	card_deck_machine TcgFightingDeckMachine, TCG_FIRST_STRIKE_DECK, TCG_FIGHTING_MACHINE

TcgFightingDeckMachineOffText:
	text "The screen is"
	line "dark. It needs the"
	cont "FIGHTING MEDAL."
	done

TcgFightingDeckMachineText:
	text "The FIGHTING MEDAL"
	line "lights up the"
	cont "screen!"

	para "Build a deck?"
	done


TcgRockDeckMachine:
	card_deck_machine TcgRockDeckMachine, TCG_ROCK_CRUSHER_DECK, TCG_ROCK_MACHINE

TcgRockDeckMachineOffText:
	text "The screen is"
	line "dark. It needs the"
	cont "ROCK MEDAL."
	done

TcgRockDeckMachineText:
	text "The ROCK MEDAL"
	line "lights up the"
	cont "screen!"

	para "Build a deck?"
	done


TcgWaterDeckMachine:
	card_deck_machine TcgWaterDeckMachine, TCG_GO_GO_RAIN_DANCE_DECK, TCG_WATER_MACHINE

TcgWaterDeckMachineOffText:
	text "The screen is"
	line "dark. It needs the"
	cont "WATER MEDAL."
	done

TcgWaterDeckMachineText:
	text "The WATER MEDAL"
	line "lights up the"
	cont "screen!"

	para "Build a deck?"
	done


TcgLightningDeckMachine:
	card_deck_machine TcgLightningDeckMachine, TCG_ZAPPING_SELFDESTRUCT_DECK, TCG_LIGHTNING_MACHINE

TcgLightningDeckMachineOffText:
	text "The screen is"
	line "dark. It needs the"
	cont "LIGHTNING MEDAL."
	done

TcgLightningDeckMachineText:
	text "The LIGHTNING"
	line "MEDAL lights up"
	cont "the screen!"

	para "Build a deck?"
	done


TcgGrassDeckMachine:
	card_deck_machine TcgGrassDeckMachine, TCG_FLOWER_POWER_DECK, TCG_GRASS_MACHINE

TcgGrassDeckMachineOffText:
	text "The screen is"
	line "dark. It needs the"
	cont "GRASS MEDAL."
	done

TcgGrassDeckMachineText:
	text "The GRASS MEDAL"
	line "lights up the"
	cont "screen!"

	para "Build a deck?"
	done


TcgPsychicDeckMachine:
	card_deck_machine TcgPsychicDeckMachine, TCG_STRANGE_PSYSHOCK_DECK, TCG_PSYCHIC_MACHINE

TcgPsychicDeckMachineOffText:
	text "The screen is"
	line "dark. It needs the"
	cont "PSYCHIC MEDAL."
	done

TcgPsychicDeckMachineText:
	text "The PSYCHIC MEDAL"
	line "lights up the"
	cont "screen!"

	para "Build a deck?"
	done


TcgScienceDeckMachine:
	card_deck_machine TcgScienceDeckMachine, TCG_WONDERS_OF_SCIENCE_DECK, TCG_SCIENCE_MACHINE

TcgScienceDeckMachineOffText:
	text "The screen is"
	line "dark. It needs the"
	cont "SCIENCE MEDAL."
	done

TcgScienceDeckMachineText:
	text "The SCIENCE MEDAL"
	line "lights up the"
	cont "screen!"

	para "Build a deck?"
	done


TcgFireDeckMachine:
	card_deck_machine TcgFireDeckMachine, TCG_FIRE_CHARGE_DECK, TCG_FIRE_MACHINE

TcgFireDeckMachineOffText:
	text "The screen is"
	line "dark. It needs the"
	cont "FIRE MEDAL."
	done

TcgFireDeckMachineText:
	text "The FIRE MEDAL"
	line "lights up the"
	cont "screen!"

	para "Build a deck?"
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
