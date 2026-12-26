; Dr. Mason's laboratory: the first cards, and practice.

	object_const_def
	const TCGMASONLABORATORY_MASON
	const TCGMASONLABORATORY_SAM
	const TCGMASONLABORATORY_TECH1
	const TCGMASONLABORATORY_TECH2
	const TCGMASONLABORATORY_TECH3
	const TCGMASONLABORATORY_TECH4

TcgMasonLaboratory_MapScripts:
	db 0 ; scene scripts

	db 0 ; callbacks

TcgMasonScript:
	faceplayer
	opentext
	special CheckCardCollection
	iftrue .HasCards
	writetext TcgMasonAskText
	yesorno
	iffalse .No
	writetext TcgMasonCaseText
	buttonsound
	verbosegiveitem DUEL_CASE
	iffalse .NoRoom
	writetext TcgMasonChooseText
.Choose:
	loadmenu .StarterMenuHeader
	verticalmenu
	closewindow
	ifequal 1, .Charmander
	ifequal 2, .Squirtle
	ifequal 3, .Bulbasaur
	writetext TcgMasonMustChooseText
	sjump .Choose

.Charmander:
	writetext TcgMasonCharmanderText
	yesorno
	iffalse .ChooseAgain
	setval TCG_STARTER_CHARMANDER
	sjump .Give

.Squirtle:
	writetext TcgMasonSquirtleText
	yesorno
	iffalse .ChooseAgain
	setval TCG_STARTER_SQUIRTLE
	sjump .Give

.Bulbasaur:
	writetext TcgMasonBulbasaurText
	yesorno
	iffalse .ChooseAgain
	setval TCG_STARTER_BULBASAUR
.Give:
	special CardStarterDeck
	writetext TcgMasonGotDeckText
	playsound SFX_ITEM
	waitsfx
	buttonsound
	writetext TcgMasonPracticeText
	waitbutton
	closetext
	end

.ChooseAgain:
	writetext TcgMasonChooseText
	sjump .Choose

.No:
	writetext TcgMasonNoText
	waitbutton
	closetext
	end

.NoRoom:
	writetext TcgMasonNoRoomText
	waitbutton
	closetext
	end

.HasCards:
	; packs for the player's progress
	special CountCardMedals
	ifless 2, .Advice
	checkcardevent CARD_EVENT_MASON_PACKS_1
	iffalse .Packs1
	special CountCardMedals
	ifless 5, .Advice
	checkcardevent CARD_EVENT_MASON_PACKS_2
	iffalse .Packs2
	special CountCardMedals
	ifless NUM_CARD_MEDALS, .Advice
	checkcardevent CARD_EVENT_MASON_PACKS_3
	iffalse .Packs3
.Advice:
	checkcardevent CARD_EVENT_LEGENDARY_CARDS
	iftrue .Champion
	special CountCardMedals
	ifless 2, .Advice1
	ifless 7, .Advice2
	writetext TcgMasonAdvice3Text
	waitbutton
	closetext
	end

.Advice1:
	writetext TcgMasonAdvice1Text
	waitbutton
	closetext
	end

.Advice2:
	writetext TcgMasonAdvice2Text
	waitbutton
	closetext
	end

.Champion:
	writetext TcgMasonChampionText
	waitbutton
	closetext
	end

.Packs1:
	writetext TcgMasonPacksText
	buttonsound
	setcardevent CARD_EVENT_MASON_PACKS_1
	setval TCG_BOOSTER_LEGENDS_PACK
	special CardBooster
	setval TCG_BOOSTER_LOST_ISLE_PACK
	special CardBooster
	setval TCG_BOOSTER_PREMIER_PACK
	special CardBooster
	sjump .Advice

.Packs2:
	writetext TcgMasonPacksText
	buttonsound
	setcardevent CARD_EVENT_MASON_PACKS_2
	setval TCG_BOOSTER_ASSAULT_PACK
	special CardBooster
	setval TCG_BOOSTER_FLIGHT_PACK
	special CardBooster
	setval TCG_BOOSTER_LEGENDS_PACK
	special CardBooster
	sjump .Advice

.Packs3:
	writetext TcgMasonPacksText
	buttonsound
	setcardevent CARD_EVENT_MASON_PACKS_3
	setval TCG_BOOSTER_PREMIER_PACK
	special CardBooster
	setval TCG_BOOSTER_LOST_ISLE_PACK
	special CardBooster
	setval TCG_BOOSTER_FLIGHT_PACK
	special CardBooster
	sjump .Advice

.StarterMenuHeader:
	db MENU_BACKUP_TILES
	menu_coords 0, 2, 13, 9
	dw .StarterMenuData
	db 1

.StarterMenuData:
	db STATICMENU_CURSOR
	db 3
	db "CHARMANDER@"
	db "SQUIRTLE@"
	db "BULBASAUR@"

TcgMasonAskText:
	text "Hello! I'm DR."
	line "MASON, and this is"
	cont "my card lab!"

	para "Everyone else"
	line "hunts #MON in"
	cont "tall grass. I hunt"
	cont "them in booster"
	cont "packs."

	para "It's a duel of wits"
	line "with 60 cards."
	cont "Care to learn?"
	done

TcgMasonNoText:
	text "Another time,"
	line "then. The cards"
	cont "aren't going"
	cont "anywhere!"
	done

TcgMasonCaseText:
	text "Splendid! You'll"
	line "need somewhere to"
	cont "keep them."
	done

TcgMasonNoRoomText:
	text "Your PACK is full!"
	line "Make some room,"
	cont "then come back."
	done

TcgMasonChooseText:
	text "Now, your first"
	line "deck. Which one"
	cont "suits you?"
	done

TcgMasonMustChooseText:
	text "No deck, no duel!"
	line "Which one will it"
	cont "be?"
	done

TcgMasonCharmanderText:
	text "CHARMANDER &"
	line "FRIENDS! Big hits,"
	cont "big Energy bills."
	cont "This one?"
	done

TcgMasonSquirtleText:
	text "SQUIRTLE &"
	line "FRIENDS! Steady,"
	cont "and hard to put"
	cont "down. This one?"
	done

TcgMasonBulbasaurText:
	text "BULBASAUR &"
	line "FRIENDS! Poison"
	cont "first, then"
	cont "patience. This"
	cont "one?"
	done

TcgMasonGotDeckText:
	text "<PLAYER> got a deck"
	line "and some spare"
	cont "cards!"
	done

TcgMasonPracticeText:
	text "Use the DUEL CASE"
	line "in your PACK to"
	cont "see your cards and"
	cont "build decks."

	para "Sam over there can"
	line "teach you the"
	cont "rules."

	para "8 CARD CLUBS"
	line "across JOHTO each"
	cont "have a MASTER with"
	cont "a MEDAL to win."

	para "No rush, though."
	line "Duel when you feel"
	cont "like it!"
	done

TcgMasonPacksText:
	text "You've been winning"
	line "MEDALS! Here, put"
	cont "these to good use."
	done

TcgMasonAdvice1Text:
	text "If a card never"
	line "helps you, swap it"
	cont "out. Decks are"
	cont "never finished!"

	para "The nearest club"
	line "is in VIOLET CITY."
	done

TcgMasonAdvice2Text:
	text "Find out what a"
	line "club plays, then"
	cont "bring its"
	cont "weakness."

	para "It isn't cheating."
	line "It's homework!"
	done

TcgMasonAdvice3Text:
	text "You're close to the"
	line "#MON DOME now."

	para "Bring your best"
	line "deck. They won't go"
	cont "easy on you there."
	done

TcgMasonChampionText:
	text "The Legendary"
	line "Cards! And it"
	cont "began with one"
	cont "deck in this very"
	cont "room…"

	para "Ahem. Something in"
	line "my eye."
	done


TcgSamScript:
	faceplayer
	opentext
	special CheckCardCollection
	iffalse .NoCards
	writetext TcgSamText
.Menu:
	loadmenu .MenuHeader
	verticalmenu
	closewindow
	ifequal 1, .Practice
	ifequal 2, .Duel
	ifequal 3, .Rules
	writetext TcgSamNothingText
	waitbutton
	closetext
	end

.NoCards:
	writetext TcgSamNoCardsText
	waitbutton
	closetext
	end

.Practice:
	writetext TcgSamPracticeText
	yesorno
	iffalse .Nothing
	setval TCG_SAMS_PRACTICE_DECK ; both players get a deck for it
	special CardDuel
	writetext TcgSamPracticedText
	waitbutton
	closetext
	end

.Nothing:
	writetext TcgSamNothingText
	waitbutton
	closetext
	end

.Duel:
	writetext TcgSamDuelText
	yesorno
	iffalse .Nothing
	special CheckCardDeck
	ifnotequal CARD_DECK_OK, .NoDeck
	setval TCG_SAMS_NORMAL_DECK
	special CardDuel
	iffalse .Lost
	writetext TcgSamWonText
	buttonsound
	setval TCG_SAMS_NORMAL_DECK
	special CardBoosters
	writetext TcgSamAfterText
	waitbutton
	closetext
	end

.Lost:
	writetext TcgSamLostText
	waitbutton
	closetext
	end

.NoDeck:
	farsjump CardClubNoDeckScript

.Rules:
	writetext TcgSamRulesText
	loadmenu .RulesMenuHeader
	verticalmenu
	closewindow
	ifequal 1, .Energy
	ifequal 2, .Attacking
	ifequal 3, .Retreating
	ifequal 4, .Evolving
	ifequal 5, .Powers
	ifequal 6, .EndOfTurn
	ifequal 7, .Winning
	writetext TcgSamText
	sjump .Menu

.Energy:
	writetext TcgSamEnergyText
	buttonsound
	sjump .Rules
.Attacking:
	writetext TcgSamAttackingText
	buttonsound
	sjump .Rules
.Retreating:
	writetext TcgSamRetreatingText
	buttonsound
	sjump .Rules
.Evolving:
	writetext TcgSamEvolvingText
	buttonsound
	sjump .Rules
.Powers:
	writetext TcgSamPowersText
	buttonsound
	sjump .Rules
.EndOfTurn:
	writetext TcgSamEndOfTurnText
	buttonsound
	sjump .Rules
.Winning:
	writetext TcgSamWinningText
	buttonsound
	sjump .Rules

.MenuHeader:
	db MENU_BACKUP_TILES
	menu_coords 0, 2, 11, 11
	dw .MenuData
	db 1

.MenuData:
	db STATICMENU_CURSOR
	db 4
	db "PRACTICE@"
	db "DUEL@"
	db "RULES@"
	db "NOTHING@"

.RulesMenuHeader:
	db MENU_BACKUP_TILES
	menu_coords 0, 0, 14, 17
	dw .RulesMenuData
	db 1

.RulesMenuData:
	db STATICMENU_CURSOR
	db 8
	db "ENERGY@"
	db "ATTACKING@"
	db "RETREATING@"
	db "EVOLVING@"
	db "#MON POWER@"
	db "END OF TURN@"
	db "WIN OR LOSS@"
	db "NOTHING@"

TcgSamText:
	text "Hi, <PLAYER>!"
	line "What'll it be?"
	done

TcgSamNoCardsText:
	text "I'm Sam. Get a deck"
	line "from DR. MASON,"
	cont "and I'll show you"
	cont "how to use it."
	done

TcgSamPracticeText:
	text "We'll use my"
	line "practice decks."
	cont "DR. MASON will"
	cont "talk you through"
	cont "it."

	para "Ready to practice?"
	done

TcgSamNothingText:
	text "I'm here all day if"
	line "you need me."
	done

TcgSamPracticedText:
	text "That was the"
	line "scripted version!"
	cont "Pick a normal duel"
	cont "to try your own"
	cont "moves."
	done

TcgSamDuelText:
	text "Your deck against"
	line "mine, for 2"
	cont "Prizes."

	para "Shall we?"
	done

TcgSamWonText:
	text "Hey, you've got it!"
	done

TcgSamAfterText:
	text "Keep that up, and"
	line "the clubs won't"
	cont "know what hit"
	cont "them."
	done

TcgSamLostText:
	text "Don't sweat it. I've"
	line "lost to DR. MASON"
	cont "for years."
	done

TcgSamRulesText:
	text "What should I"
	line "explain?"
	done

TcgSamEnergyText:
	text "Attacks and"
	line "retreats need"
	cont "Energy cards. You"
	cont "can attach one"
	cont "each turn."

	para "The symbols by an"
	line "attack show what"
	cont "it needs. For"
	cont "Colorless, any"
	cont "type will do."
	done

TcgSamAttackingText:
	text "An attack hits the"
	line "other side's Active"
	cont "#MON, and then"
	cont "your turn is over."

	para "So do everything"
	line "else first!"
	done

TcgSamRetreatingText:
	text "RETREAT swaps your"
	line "Active #MON"
	cont "with one on your"
	cont "Bench."

	para "It costs Energy,"
	line "so don't leave it"
	cont "too late."
	done

TcgSamEvolvingText:
	text "Basic #MON go"
	line "straight into"
	cont "play."

	para "A Stage 1 goes on"
	line "top of its Basic,"
	cont "and a Stage 2 on"
	cont "top of its Stage"
	cont "1."

	para "A #MON can't"
	line "evolve on the turn"
	cont "it was played."
	done

TcgSamPowersText:
	text "Some #MON have"
	line "a #MON Power."
	cont "It's not an attack,"
	cont "so it doesn't end"
	cont "your turn."

	para "Read the card!"
	line "They all work"
	cont "differently."
	done

TcgSamEndOfTurnText:
	text "Your turn ends"
	line "when you attack."

	para "Can't attack, or"
	line "don't want to?"
	cont "Choose DONE."
	done

TcgSamWinningText:
	text "Knock out a"
	line "#MON, take a"
	cont "Prize. Take them"
	cont "all, and you win!"

	para "You lose if you"
	line "can't draw a card,"
	cont "or if you have no"
	cont "#MON left in"
	cont "play."
	done


TcgTech1Script:
	faceplayer
	opentext
	special CheckCardCollection
	iffalse .Enough
	callasm CountLooseEnergy
	ifgreater 9, .Enough
	writetext TcgTech1FewText
	buttonsound
	setval TCG_BOOSTER_ENERGY_RANDOM
	special CardBooster
	writetext TcgTech1GoodbyeText
	waitbutton
	closetext
	end

.Enough:
	writetext TcgTech1EnoughText
	waitbutton
	closetext
	end

TcgTech1FewText:
	text "You're low on"
	line "Energy cards! We"
	cont "trip over them in"
	cont "here."

	para "Take some, please!"
	done

TcgTech1GoodbyeText:
	text "Come back if you"
	line "run low again!"
	done

TcgTech1EnoughText:
	text "Short on Energy"
	line "cards? Come see"
	cont "me. We have boxes"
	cont "of them."
	done


TcgTech2Script:
	checkcardevent CARD_EVENT_LEGENDARY_CARDS
	iftrue .Champion
	jumptextfaceplayer TcgTech2Text
.Champion:
	jumptextfaceplayer TcgTech2ChampionText

TcgTech2Text:
	text "All 8 MEDALS open"
	line "the #MON DOME"
	cont "at INDIGO PLATEAU."

	para "Four GRAND MASTERS"
	line "guard the"
	cont "Legendary Cards"
	cont "there."
	done

TcgTech2ChampionText:
	text "You beat the GRAND"
	line "MASTERS? Would you"
	cont "sign my lab coat?"
	done


TcgTech3Script:
	jumptextfaceplayer TcgTech3Text

TcgTech3Text:
	text "Beat somebody, and"
	line "you get booster"
	cont "packs, 10 cards"
	cont "each."

	para "What's inside"
	line "depends on who you"
	cont "beat. Rematches"
	cont "count, too!"
	done


TcgTech4Script:
	checkcardevent CARD_EVENT_LEGENDARY_CARDS
	iftrue .Champion
	jumptextfaceplayer TcgTech4Text
.Champion:
	jumptextfaceplayer TcgTech4ChampionText

TcgTech4Text:
	text "The 8 CLUBS? Rock's"
	line "in VIOLET. Grass"
	cont "is in AZALEA."

	para "Lightning's in"
	line "GOLDENROD, and"
	cont "Psychic's in"
	cont "ECRUTEAK."

	para "Water's in OLIVINE,"
	line "and Fighting's in"
	cont "CIANWOOD."

	para "Science is in"
	line "MAHOGANY, and"
	cont "Fire's in"
	cont "BLACKTHORN."

	para "GOLDENROD has the"
	line "CHALLENGE HALL,"
	cont "too."
	done

TcgTech4ChampionText:
	text "8 CLUBS and 4"
	line "GRAND MASTERS! I've"
	cont "run out of map"
	cont "pins!"
	done


TcgMasonLaboratoryBookshelf:
	jumpstd picturebookshelf

TcgMasonLaboratoryPC:
	jumptext TcgMasonLaboratoryPCText

TcgMasonLaboratoryPCText:
	text "DR. MASON's notes:"
	line "“How much Energy"
	cont "is enough? 20? 25?"
	cont "Ask Sam.”"
	done


TcgMasonLaboratory_MapEvents:
	db 0, 0 ; filler

	db 4 ; warp events
	warp_event  7, 14, TCG_MASON_LABORATORY_TOWN, TCG_MASON_LABORATORY_DOOR
	warp_event  8, 14, TCG_MASON_LABORATORY_TOWN, TCG_MASON_LABORATORY_DOOR
	warp_event 13,  5, TCG_DECK_MACHINE_ROOM, 1
	warp_event 13,  6, TCG_DECK_MACHINE_ROOM, 2

	db 0 ; coord events

	db 9 ; bg events
	bg_event  1,  1, BGEVENT_READ, TcgMasonLaboratoryPC
	bg_event  9,  1, BGEVENT_READ, TcgMasonLaboratoryBookshelf
	bg_event 10,  1, BGEVENT_READ, TcgMasonLaboratoryBookshelf
	bg_event 11,  1, BGEVENT_READ, TcgMasonLaboratoryBookshelf
	bg_event 12,  1, BGEVENT_READ, TcgMasonLaboratoryBookshelf
	bg_event 10,  7, BGEVENT_READ, TcgMasonLaboratoryBookshelf
	bg_event 11,  7, BGEVENT_READ, TcgMasonLaboratoryBookshelf
	bg_event 12,  7, BGEVENT_READ, TcgMasonLaboratoryBookshelf
	bg_event  2,  1, BGEVENT_READ, TcgMasonLaboratoryPC

	db 6 ; object events
	object_event  6,  3, SPRITE_GRAMPS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_ROCK, OBJECTTYPE_SCRIPT, 0, TcgMasonScript, -1
	object_event  2,  7, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgSamScript, -1
	object_event 10,  8, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgTech1Script, -1
	object_event 11, 11, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgTech2Script, -1
	object_event 10,  4, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgTech3Script, -1
	object_event  5, 11, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgTech4Script, -1
