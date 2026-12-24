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
	setval TCG_BOOSTER_COLOSSEUM_NEUTRAL
	special CardBooster
	setval TCG_BOOSTER_COLOSSEUM_TRAINER
	special CardBooster
	setval TCG_BOOSTER_PREMIER_PACK
	special CardBooster
	sjump .Advice

.Packs2:
	writetext TcgMasonPacksText
	buttonsound
	setcardevent CARD_EVENT_MASON_PACKS_2
	setval TCG_BOOSTER_EVOLUTION_NEUTRAL
	special CardBooster
	setval TCG_BOOSTER_EVOLUTION_TRAINER
	special CardBooster
	setval TCG_BOOSTER_LEGENDS_PACK
	special CardBooster
	sjump .Advice

.Packs3:
	writetext TcgMasonPacksText
	buttonsound
	setcardevent CARD_EVENT_MASON_PACKS_3
	setval TCG_BOOSTER_MYSTERY_NEUTRAL
	special CardBooster
	setval TCG_BOOSTER_LABORATORY_TRAINER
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
	text "Oh! Why the rush,"
	line "<PLAYER>? I'm DR."

	para "MASON, and this is"
	line "my #MON Card"
	cont "laboratory!"

	para "Trading cards are"
	line "a game of their"
	cont "own: you duel"
	cont "other people with"
	cont "a deck of 60"
	cont "cards."

	para "Would you like to"
	line "learn how to play"
	cont "the #MON"
	cont "Trading Card Game?"
	done

TcgMasonNoText:
	text "I see. Well, you"
	line "know where to find"
	cont "me if you change"
	cont "your mind!"
	done

TcgMasonCaseText:
	text "So you want to"
	line "start playing the"
	cont "card game! Then"
	cont "you'll need this."
	done

TcgMasonNoRoomText:
	text "Your PACK is full!"
	line "Come back when you"
	cont "have room for it."
	done

TcgMasonChooseText:
	text "Now, your first"
	line "deck! I have three"
	cont "of them here."

	para "Which one would"
	line "you like?"
	done

TcgMasonMustChooseText:
	text "You can't duel"
	line "without a deck!"

	para "Which one would"
	line "you like?"
	done

TcgMasonCharmanderText:
	text "Charmander and"
	line "Friends! Fire hits"
	cont "hard, but burns a"
	cont "lot of Energy. Is"
	cont "this the one?"
	done

TcgMasonSquirtleText:
	text "Squirtle and"
	line "Friends! Water has"
	cont "many ways to keep"
	cont "going. Is this the"
	cont "one?"
	done

TcgMasonBulbasaurText:
	text "Bulbasaur and"
	line "Friends! Grass"
	cont "likes poison and"
	cont "long duels. Is"
	cont "this the one?"
	done

TcgMasonGotDeckText:
	text "<PLAYER> received a"
	line "deck and some more"
	cont "cards!"
	done

TcgMasonPracticeText:
	text "It's all in the"
	line "DUEL CASE. Use it"
	cont "from the PACK to"
	cont "see your cards and"
	cont "build decks."

	para "Well, dueling is"
	line "more fun than just"
	cont "collecting cards!"

	para "First, you should"
	line "practice. Ask Sam"
	cont "over there. He'll"
	cont "teach you the"
	cont "basics!"

	para "And when you feel"
	line "ready, there are 8"
	cont "CARD CLUBS in"
	cont "JOHTO. Each of"
	cont "them has a CLUB"
	cont "MASTER with a"
	cont "MEDAL!"
	done

TcgMasonPacksText:
	text "Oh, <PLAYER>! I"
	line "heard about your"
	cont "MEDALS. Well done!"

	para "Here, these cards"
	line "are for you."
	done

TcgMasonAdvice1Text:
	text "First, learning"
	line "how to use your"
	cont "deck is very"
	cont "important. duel"
	cont "against many"
	cont "people to check"
	cont "your Deck's"
	cont "performance. The"
	cont "Auto Deck Machines"
	cont "are handy when you"
	cont "want to rebuild"
	cont "your deck. If you"
	cont "have the required"
	cont "cards, it will"
	cont "automatically"
	cont "build a Deck for"
	cont "you. Collect new"
	cont "cards to build new"
	cont "decks!"
	done

TcgMasonAdvice2Text:
	text "Are you getting"
	line "the hang of the"
	cont "#MON Trading"
	cont "Card Game? How"
	cont "about building a"
	cont "deck yourself?"

	para "It's a great"
	line "feeling to win"
	cont "with a deck you"
	cont "built on your own."
	done

TcgMasonAdvice3Text:
	text "So, did you build"
	line "your own Deck? The"
	cont "strength or"
	cont "weakness of your"
	cont "deck depends only"
	cont "on how you play!"

	para "In other words, it"
	line "all depends on the"
	cont "skill of the"
	cont "player! You must"
	cont "become a skilled"
	cont "Card Master!"
	done

TcgMasonChampionText:
	text "Congratulations,"
	line "<PLAYER>! I hear"
	cont "you have inherited"
	cont "the Legendary"
	cont "#MON Cards! The"
	cont "strength of a Deck"
	cont "does not depend on"
	cont "any single card,"
	cont "But on how"
	cont "skillfully you are"
	cont "able to use that"
	cont "card. The power of"
	cont "the Legendary"
	cont "#MON Cards"
	cont "depends on you!"

	para "You must become a"
	line "skilled Card"
	cont "Master!"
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
	text "Hello, <PLAYER>."
	line "I'm Sam. What can"
	cont "I do for you?"
	done

TcgSamNoCardsText:
	text "Hello. I'm Sam,"
	line "Dr. Mason's"
	cont "assistant. Do you"
	cont "want to play the"
	cont "card game? Dr."

	para "Mason can give you"
	line "a deck."
	done

TcgSamPracticeText:
	text "OK, let's start"
	line "using the practice"
	cont "Deck. Listen and"
	cont "follow Dr. Mason's"
	cont "instructions."

	para "Practice with Sam?"
	done

TcgSamNothingText:
	text "Come see me any"
	line "time. The basics"
	cont "are very"
	cont "important!"
	done

TcgSamPracticedText:
	text "If you don't"
	line "understand"
	cont "something, talk to"
	cont "Sam. It might be"
	cont "helpful to"
	cont "Practice again,"
	cont "too. This time was"
	cont "just practice, so"
	cont "I had you follow"
	cont "everything I said,"
	cont "but there are"
	cont "other styles of"
	cont "play, so try them"
	cont "out by choosing"
	cont "Normal duel."
	done

TcgSamDuelText:
	text "OK, a 2-Prize"
	line "duel, with your"
	cont "own deck!"

	para "Would you like to"
	line "duel Sam?"
	done

TcgSamWonText:
	text "You're getting the"
	line "hang of it!"
	done

TcgSamAfterText:
	text "Keep this up, and"
	line "you should be able"
	cont "to win some duels!"
	done

TcgSamLostText:
	text "You need to"
	line "practice more. If"
	cont "you think things"
	cont "through, you"
	cont "should be able to"
	cont "win. Why don't you"
	cont "practice a little"
	cont "more?"
	done

TcgSamRulesText:
	text "What do you want"
	line "to ask about?"
	done

TcgSamEnergyText:
	text "In order to do"
	line "anything, #MON"
	cont "must have Energy"
	cont "cards. If no"
	cont "Energy cards are"
	cont "attached, the"
	cont "#MON will not"
	cont "be able to attack"
	cont "or retreat. There"
	cont "are 7 types of"
	cont "Energy cards:"
	cont "Grass, Fire,"
	cont "Water, Lightning,"
	cont "Psychic, Fighting"
	cont "and Colorless. The"
	cont "type of Energy"
	cont "required depends"
	cont "on the #MON. Be"
	cont "sure to learn"
	cont "which #MON"
	cont "require which type"
	cont "of Energy!"
	done

TcgSamAttackingText:
	text "#MON damage the"
	line "Defending #MON"
	cont "by attacking. They"
	cont "need Energy cards"
	cont "in order to"
	cont "attack."

	para "For example,"
	line "Seaking's"
	cont "Waterfall needs 1"
	cont "Water Energy card"
	cont "and 1 more Energy"
	cont "card of any type."

	para "The Energy"
	line "required differs"
	cont "according to the"
	cont "attack."
	done

TcgSamRetreatingText:
	text "To switch your"
	line "Active #MON"
	cont "with a Bench"
	cont "#MON, choose"
	cont "the Retreat"
	cont "command. If the"
	cont "Active #MON is"
	cont "in danger, move it"
	cont "back to your"
	cont "Bench. Energy is"
	cont "required in order"
	cont "to Retreat. The"
	cont "number of Energy"
	cont "cards required"
	cont "varies, depending"
	cont "on the #MON."
	done

TcgSamEvolvingText:
	text "There are 3 types"
	line "of #MON cards:"
	cont "Basic #MON,"
	cont "Stage 1 #MON"
	cont "and Stage 2"
	cont "#MON. Squirtle"
	cont "is a Basic,"
	cont "Wartortle a Stage"
	cont "1 and Blastoise a"
	cont "Stage 2 #MON."

	para "Basic #MON are"
	line "the only cards"
	cont "that can be put"
	cont "directly into"
	cont "play. A Basic"
	cont "#MON in play"
	cont "can be evolved to"
	cont "a Stage 1 #MON."

	para "A Stage 1 #MON"
	line "in the Play Area"
	cont "can then be"
	cont "evolved to a Stage"
	cont "2 #MON."

	para "Therefore,"
	line "Squirtle is needed"
	cont "in order to play"
	cont "Wartortle, and"
	cont "Wartortle is"
	cont "needed in order to"
	cont "play Blastoise."
	done

TcgSamPowersText:
	text "Some #MON have"
	line "special abilities"
	cont "called #MON"
	cont "Powers. Some"
	cont "#MON Powers are"
	cont "used as soon as"
	cont "the #MON is"
	cont "played, while"
	cont "others must be"
	cont "used by choosing"
	cont "the PKMN Power"
	cont "command. There are"
	cont "many different"
	cont "#MON Powers, so"
	cont "read each card's"
	cont "text carefully."
	done

TcgSamEndOfTurnText:
	text "Your Turn ends"
	line "after you Attack."

	para "If you do not have"
	line "enough energy to"
	cont "attack, or if your"
	cont "Active #MON"
	cont "cannot move due to"
	cont "Paralysis or"
	cont "Sleep, you can end"
	cont "your turn by"
	cont "choosing the DONE"
	cont "command. This will"
	cont "cause your turn to"
	cont "end and your"
	cont "opponent's turn to"
	cont "begin. You should"
	cont "choose DONE if you"
	cont "are unable to do"
	cont "anything."
	done

TcgSamWinningText:
	text "Generally, the win"
	line "or loss of a duel"
	cont "is decided by"
	cont "prizes. Prizes are"
	cont "cards that you may"
	cont "draw when you"
	cont "knock out one of"
	cont "your opponent's"
	cont "#MON. You win"
	cont "if you Knock Out"
	cont "as many of your"
	cont "opponent's #MON"
	cont "as there are"
	cont "Prizes to be"
	cont "drawn. You will"
	cont "lose the duel if"
	cont "you have no cards"
	cont "in your deck at"
	cont "the start of your"
	cont "turn or if there"
	cont "are no #MON in"
	cont "your Play Area, so"
	cont "be careful!"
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
	text "Excuse me, but you"
	line "don't seem to have"
	cont "many Energy cards."

	para "Building a deck"
	line "must be difficult"
	cont "with so few Energy"
	cont "cards. Here, take"
	cont "these!"
	done

TcgTech1GoodbyeText:
	text "Goodbye! Take"
	line "care!"
	done

TcgTech1EnoughText:
	text "If you ever run"
	line "out of Energy"
	cont "cards, talk to me."

	para "We have plenty!"
	done


TcgTech2Script:
	checkcardevent CARD_EVENT_LEGENDARY_CARDS
	iftrue .Champion
	jumptextfaceplayer TcgTech2Text
.Champion:
	jumptextfaceplayer TcgTech2ChampionText

TcgTech2Text:
	text "Are you also"
	line "hoping to inherit"
	cont "the Legendary"
	cont "#MON Cards? If"
	cont "you want them, you"
	cont "must defeat the"
	cont "Grand Masters."

	para "To duel the Grand"
	line "Masters, you must"
	cont "first get the"
	cont "MEDALS of the 8"
	cont "CLUB MASTERS. Then"
	cont "go to the #MON"
	cont "DOME at INDIGO"
	cont "PLATEAU!"
	done

TcgTech2ChampionText:
	text "You finally"
	line "inherited the"
	cont "Legendary #MON"
	cont "Cards! Amazing!"

	para "Congratulations,"
	line "<PLAYER>!!!"
	done


TcgTech3Script:
	jumptextfaceplayer TcgTech3Text

TcgTech3Text:
	text "When you defeat a"
	line "Club Member,"
	cont "you'll receive a"
	cont "Booster Pack. Each"
	cont "Booster Pack has"
	cont "10 cards. The"
	cont "cards differ"
	cont "depending on the"
	cont "Booster Pack you"
	cont "receive. The type"
	cont "of Booster Pack"
	cont "differs depending"
	cont "on who you duel,"
	cont "so choose your"
	cont "opponents well."
	done


TcgTech4Script:
	checkcardevent CARD_EVENT_LEGENDARY_CARDS
	iftrue .Champion
	jumptextfaceplayer TcgTech4Text
.Champion:
	jumptextfaceplayer TcgTech4ChampionText

TcgTech4Text:
	text "There are 8 CLUBS:"
	line "Rock in VIOLET,"
	cont "Grass in AZALEA,"
	cont "Lightning in"
	cont "GOLDENROD, Psychic"
	cont "in ECRUTEAK,"

	para "Water in OLIVINE,"
	line "Fighting in"
	cont "CIANWOOD, Science"
	cont "in MAHOGANY and"
	cont "Fire in"
	cont "BLACKTHORN!"

	para "And there is a"
	line "CHALLENGE HALL in"
	cont "GOLDENROD, too."
	done

TcgTech4ChampionText:
	text "Amazing! You beat"
	line "the 8 Club"
	cont "Masters! And you"
	cont "even defeated the"
	cont "4 Grand Masters!"

	para "Amazing!"
	done


TcgMasonLaboratoryBookshelf:
	jumpstd picturebookshelf

TcgMasonLaboratoryPC:
	jumptext TcgMasonLaboratoryPCText

TcgMasonLaboratoryPCText:
	text "It's Dr. Mason's"
	line "research on what"
	cont "makes a good deck."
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
