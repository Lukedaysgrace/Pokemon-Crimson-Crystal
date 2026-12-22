; The Pokemon Dome: the four Grand Masters one after the other, and Ronald.

	object_const_def
	const TCGPOKEMONDOME_COURTNEY
	const TCGPOKEMONDOME_STEVE
	const TCGPOKEMONDOME_JACK
	const TCGPOKEMONDOME_ROD
	const TCGPOKEMONDOME_RONALD

TcgPokemonDome_MapScripts:
	db 0 ; scene scripts

	db 1 ; callbacks
	callback MAPCALLBACK_OBJECTS, .HideRonald

.HideRonald:
; EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2 is set once the Grand Masters have been beaten
	setevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	return

TcgCourtneyScript:
	checkcardevent CARD_EVENT_LEGENDARY_CARDS
	iftrue .Champion
	checkevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	iftrue .Champion
	jumptextfaceplayer TcgGrandMasterText
.Champion:
	jumptextfaceplayer TcgCourtneyChampionText

TcgSteveScript:
	checkcardevent CARD_EVENT_LEGENDARY_CARDS
	iftrue .Champion
	checkevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	iftrue .Champion
	jumptextfaceplayer TcgGrandMasterText
.Champion:
	jumptextfaceplayer TcgSteveChampionText

TcgJackScript:
	checkcardevent CARD_EVENT_LEGENDARY_CARDS
	iftrue .Champion
	checkevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	iftrue .Champion
	jumptextfaceplayer TcgGrandMasterText
.Champion:
	jumptextfaceplayer TcgJackChampionText

TcgRodScript:
	checkcardevent CARD_EVENT_LEGENDARY_CARDS
	iftrue .Champion
	checkevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	iftrue .Champion
	jumptextfaceplayer TcgGrandMasterText
.Champion:
	jumptextfaceplayer TcgRodChampionText

TcgGrandMasterText:
	text "We are the 4 Grand"
	line "Masters. Take your"
	cont "place at the table"
	cont "if you want to"
	cont "challenge us."
	done

TcgCourtneyChampionText:
	text "You're very good,"
	line "<PLAYER>. Please"
	cont "take care of my"
	cont "card."
	done

TcgSteveChampionText:
	text "Congratulations!"
	line "You're the Champ!"

	para "Please treasure my"
	line "Zapdos card!"
	done

TcgJackChampionText:
	text "You've really"
	line "improved your"
	cont "game, <PLAYER>. Use"
	cont "my card to make it"
	cont "better!"
	done

TcgRodChampionText:
	text "You played a"
	line "wonderful match!"

	para "The Legendary"
	line "Cards seem pleased"
	cont "to be passed on to"
	cont "you."
	done


TcgDomeStageRight:
	checkevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	iftrue TcgDomeStageLeft.End
	scall TcgDomeAsk
	iffalse TcgDomeStageLeft.StepBack
	applymovement PLAYER, TcgDomeToTableRightMovement
	sjump TcgDomeDuels

TcgDomeStageLeft:
	checkevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	iftrue .End
	scall TcgDomeAsk
	iffalse .StepBack
	applymovement PLAYER, TcgDomeToTableLeftMovement
	sjump TcgDomeDuels

.StepBack:
	applymovement PLAYER, .StepBackMovement
.End:
	end

.StepBackMovement:
	step DOWN
	step_end

TcgDomeAsk:
; returns TRUE to go on
	opentext
	writetext TcgDomeAskText
	yesorno
	iffalse .No
	special CheckCardDeck
	ifnotequal CARD_DECK_OK, .NoDeck
	writetext TcgDomeEnterText
	waitbutton
	closetext
	setval TRUE
	end

.NoDeck:
	writetext TcgDomeNoDeckText
	waitbutton
.No:
	closetext
	setval FALSE
	end

TcgDomeAskText:
	text "Possessor of all 8"
	line "Master Medals…"

	para "Enter the dueling"
	line "Stage… However,"
	cont "you will be unable"
	cont "to turn back."

	para "Enter the dueling"
	line "Stage?"
	done

TcgDomeEnterText:
	text "In that case…"
	line "Enter the dueling"
	cont "Stage."
	done

TcgDomeNoDeckText:
	text "But you have not"
	line "chosen a deck of"
	cont "60 cards! Look in"
	cont "your DUEL CASE."
	done


TcgDomeToTableRightMovement: ; from (8, 11)
	step UP
	step UP
	step LEFT
	step LEFT
	step UP
	step UP
	turn_head RIGHT
	step_end

TcgDomeToTableLeftMovement: ; from (7, 11)
	step UP
	step UP
	step LEFT
	step UP
	step UP
	turn_head RIGHT
	step_end

TcgDomeDuels:
	opentext
	checkcardevent CARD_EVENT_MET_GRAND_MASTERS
	iftrue .WelcomeBack
	writetext TcgDomeWelcomeText
	waitbutton
	setcardevent CARD_EVENT_MET_GRAND_MASTERS
	sjump .Courtney
.WelcomeBack:
	writetext TcgDomeWelcomeBackText
	waitbutton

.Courtney:
	writetext TcgRodCourtneyText
	waitbutton
	closetext
	card_dome_enter TCGPOKEMONDOME_COURTNEY
	opentext
	writetext TcgCourtneyYesText
	waitbutton
	setval TCG_LEGENDARY_MOLTRES_DECK
	special CardDuel
	iffalse .LostToCourtney
	writetext TcgCourtneyWonText
	waitbutton
	closetext
	applymovement TCGPOKEMONDOME_COURTNEY, .CourtneyBeaten

	opentext
	writetext TcgRodSteveText
	waitbutton
	closetext
	card_dome_enter TCGPOKEMONDOME_STEVE
	opentext
	writetext TcgSteveIntroText
	waitbutton
	scall TcgDomePrepare
	writetext TcgSteveYesText
	waitbutton
	setval TCG_LEGENDARY_ZAPDOS_DECK
	special CardDuel
	iffalse .LostToSteve
	writetext TcgSteveWonText
	waitbutton
	closetext
	applymovement TCGPOKEMONDOME_STEVE, .SteveBeaten

	opentext
	writetext TcgRodJackText
	waitbutton
	closetext
	card_dome_enter TCGPOKEMONDOME_JACK
	opentext
	writetext TcgJackIntroText
	waitbutton
	scall TcgDomePrepare
	writetext TcgJackYesText
	waitbutton
	setval TCG_LEGENDARY_ARTICUNO_DECK
	special CardDuel
	iffalse .LostToJack
	writetext TcgJackWonText
	waitbutton
	closetext
	applymovement TCGPOKEMONDOME_JACK, .JackBeaten

	opentext
	writetext TcgRodIntroText
	waitbutton
	closetext
	card_dome_enter TCGPOKEMONDOME_ROD
	opentext
	scall TcgDomePrepare
	writetext TcgRodYesText
	waitbutton
	setval TCG_LEGENDARY_DRAGONITE_DECK
	special CardDuel
	iffalse .LostToRod
	checkcardevent CARD_EVENT_LEGENDARY_CARDS
	iftrue .Again
	writetext TcgRodWonText
	waitbutton
	closetext
	applymovement TCGPOKEMONDOME_ROD, .RodBeaten

	; Ronald got here first
	playmusic MUSIC_RIVAL_ENCOUNTER
	playsound SFX_ENTER_DOOR
	moveobject TCGPOKEMONDOME_RONALD, 8, 3
	appear TCGPOKEMONDOME_RONALD
	applymovement TCGPOKEMONDOME_RONALD, .RonaldArrives
	opentext
	writetext TcgDomeRonaldText
	waitbutton
	writetext TcgRodRulesText
	waitbutton
	closetext
	applymovement TCGPOKEMONDOME_RONALD, .RonaldToTable
	opentext
	scall TcgDomePrepare
	writetext TcgDomeRonaldYesText
	waitbutton
	setval TCG_LEGENDARY_RONALD_DECK
	special CardDuel
	iffalse .LostToRonald
	writetext TcgDomeRonaldWonText
	waitbutton
	writetext TcgRodRonaldText
	waitbutton
	writetext TcgCardsVanishedText
	waitbutton
	writetext TcgDomeRonaldAfterText
	waitbutton
	closetext
	applymovement TCGPOKEMONDOME_RONALD, .RonaldLeaves
	playsound SFX_EXIT_BUILDING
	disappear TCGPOKEMONDOME_RONALD
	waitsfx
	special RestartMapMusic
	setevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	opentext
	writetext TcgRodCongratulationsText
	waitbutton
	closetext
	end

.Again:
	writetext TcgRodAgainWonText
	buttonsound
	setval TCG_LEGENDARY_DRAGONITE_DECK
	special CardBoosters
	writetext TcgRodAgainAfterText
	waitbutton
	closetext
	applymovement TCGPOKEMONDOME_ROD, .RodBeaten
	setevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	end

.LostToCourtney:
	writetext TcgCourtneyLostText
	sjump .Lost
.LostToSteve:
	writetext TcgSteveLostText
	sjump .Lost
.LostToJack:
	writetext TcgJackLostText
	sjump .Lost
.LostToRod:
	writetext TcgRodLostText
	sjump .Lost
.LostToRonald:
	writetext TcgDomeRonaldLostText
.Lost:
	waitbutton
	writetext TcgRodGoodbyeText
	waitbutton
	closetext
	warpfacing DOWN, TCG_POKEMON_DOME_ENTRANCE, 11, 1
	end

.Enter: ; from the gate at (8, 3) to the seat at (9, 7)
	step DOWN
	step RIGHT
	step DOWN
	step DOWN
	step DOWN
	turn_head LEFT
	step_end

; the beaten ones watch the rest
.CourtneyBeaten:
	step UP
	step RIGHT
	step RIGHT
	turn_head LEFT
	step_end

.SteveBeaten:
	step RIGHT
	step RIGHT
	turn_head LEFT
	step_end

.JackBeaten:
	step UP
	step UP
	step RIGHT
	turn_head LEFT
	step_end

.RodBeaten:
	step UP
	step UP
	step LEFT
	turn_head DOWN
	step_end

.RonaldArrives:
	step DOWN
	step_end

.RonaldToTable:
	step RIGHT
	step DOWN
	step DOWN
	step DOWN
	turn_head LEFT
	step_end

.RonaldLeaves: ; as far as can be seen: (8, 11)
	step DOWN
	step DOWN
	step LEFT
	step DOWN
	step DOWN
	step_end

TcgDomePrepare:
	writetext TcgDomePrepareText
	yesorno
	iffalse .Ready
	setval TCG_MODE_DECKS
	special CardGameScreen
	sjump TcgDomePrepare
.Ready:
	special CheckCardDeck
	ifnotequal CARD_DECK_OK, .NoDeck
	end

.NoDeck:
	writetext TcgDomeNoDeckText
	buttonsound
	sjump TcgDomePrepare

TcgDomePrepareText:
	text "ROD: Would you"
	line "like to change"
	cont "your deck,"
	cont "<PLAYER>?"
	done

TcgDomeWelcomeText:
	text "ROD: Welcome to"
	line "the #MON DOME!"

	para "I am Rod, Leader"
	line "of the Grand"
	cont "Masters."

	para "This is Courtney,"
	line "the Fire Queen."

	para "Grand Master of"
	line "Lightning, Thunder"
	cont "Steve! And the"
	cont "Grand Master of"
	cont "Ice, Gentlemanly"
	cont "Jack."

	para "We are the 4 Grand"
	line "Masters who guard"
	cont "the Legendary"
	cont "#MON Cards. If"
	cont "you can defeat all"
	cont "of us, then you"
	cont "will have earned"
	cont "the right to"
	cont "inherit the"
	cont "Legendary #MON"
	cont "Cards!"
	done

TcgDomeWelcomeBackText:
	text "ROD: Welcome back,"
	line "brave challenger!"

	para "We will accept"
	line "your challenge as"
	cont "many times as you"
	cont "wish!"
	done

TcgRodCourtneyText:
	text "ROD: Your first"
	line "opponent shall be"
	cont "Courtney!"
	done

TcgCourtneyYesText:
	text "Hm-hmmm… I,"
	line "Courtney, the Fire"
	cont "Queen, shall be"
	cont "your first"
	cont "opponent! We shall"
	cont "see if you can"
	cont "take the heat. A"
	cont "6-prizes match!"

	para "Hm-hmm-hmm… Let's"
	line "go to it!"
	done

TcgCourtneyWonText:
	text "Hmm-hmm-hmm… I"
	line "lose. But that's"
	cont "no surprise,"
	cont "seeing as how"
	cont "you've come this"
	cont "far. Your next"
	cont "opponent is"
	cont "waiting for you!"
	done

TcgCourtneyLostText:
	text "Hm-hmm-hmm… I W I"
	line "N ! Come back when"
	cont "you've gotten a"
	cont "little better. I"
	cont "can't give a"
	cont "Legendary #MON"
	cont "Card to someone"
	cont "who plays like"
	cont "that!"
	done

TcgRodSteveText:
	text "ROD: Very good,"
	line "<PLAYER>! Your"
	cont "second opponent is"
	cont "Steve!"
	done

TcgSteveIntroText:
	text "I, Thunder Steve,"
	line "am your next"
	cont "opponent. Hey! Do"
	cont "you want the"
	cont "Legendary #MON"
	cont "Cards!?! Then you"
	cont "must defeat me"
	cont "first!"
	done

TcgSteveYesText:
	text "6 Prizes! Ready?"
	line "Set! Go!"
	done

TcgSteveWonText:
	text "You're the Winner!"
	line "You're the"
	cont "Greatest! With"
	cont "that skill, I feel"
	cont "we can give you"
	cont "the Legendary"
	cont "#MON Cards!"
	done

TcgSteveLostText:
	text "You lose! You"
	line "still have a long"
	cont "way to go, but"
	cont "don't give up!"

	para "Challenge me"
	line "again!"
	done

TcgRodJackText:
	text "ROD: Very good,"
	line "<PLAYER>. Your next"
	cont "opponent is Jack!"
	done

TcgJackIntroText:
	text "I, Jack, am your"
	line "third opponent."

	para "You shall not be"
	line "able to defeat my"
	cont "splendid deck!"

	para "Come! I shall"
	line "prove it to you!"
	done

TcgJackYesText:
	text "Shall we start?"
	line "There will be 6"
	cont "Prizes!"
	done

TcgJackWonText:
	text "I simply can't"
	line "believe my"
	cont "splendid deck"
	cont "could lose… It is"
	cont "a mortifying"
	cont "thought, but it"
	cont "appears you are"
	cont "better than I."

	para "Very well! Now on"
	line "to your final"
	cont "test…"
	done

TcgJackLostText:
	text "What did I tell"
	line "you? There was"
	cont "absolutely no way"
	cont "you could have"
	cont "defeated my"
	cont "splendid deck!"
	done

TcgRodIntroText:
	text "Spectacular"
	line "dueling! I, Rod,"
	cont "will be your next"
	cont "opponent!"
	done

TcgRodYesText:
	text "This is your final"
	line "duel! Show me what"
	cont "you're made of! A"
	cont "1-match duel for 6"
	cont "Prizes!!!"
	done

TcgRodWonText:
	text "Wha-what on earth?"
	line "Even I, Rod, have"
	cont "been defeated?!?"

	para "Wonderful! This is"
	line "wonderful!!"

	para "Congratulations,"
	line "<PLAYER>. You have"
	cont "proven yourself"
	cont "worthy enough to"
	cont "inherit the"
	cont "Legendary #MON"
	cont "Cards!!! Except…"

	para "We have a problem…"
	line "There is another"
	cont "who has defeated"
	cont "us… You must duel"
	cont "him…"
	done

TcgRodLostText:
	text "That was close,"
	line "but you came up a"
	cont "little short."
	done

TcgRodAgainWonText:
	text "Congratulations,"
	line "<PLAYER>! You're a"
	cont "master duelist!"
	done

TcgRodAgainAfterText:
	text "Even I, Rod, am no"
	line "longer any match"
	cont "for you. Please,"
	cont "enter the Hall of"
	cont "Honor!"
	done

TcgDomeRonaldText:
	text "Yeah! That's"
	line "right! It's me!!!"

	para "Ronald!!! I have"
	line "already inherited"
	cont "the Legendary"
	cont "#MON Cards!"
	done

TcgRodRulesText:
	text "ROD: No, Ronald!"
	line "That cannot be"
	cont "allowed! <PLAYER>,"
	cont "too, has earned"
	cont "the right to"
	cont "inherit the"
	cont "Legendary #MON"
	cont "Cards!"

	para "You two must duel"
	line "to determine who"
	cont "will inherit them."

	para "So say the Rules!"
	done

TcgDomeRonaldYesText:
	text "I was here first!"
	line "The Legendary"
	cont "#MON Cards"
	cont "belong to me! I'll"
	cont "make it all too"
	cont "clear to you,"
	cont "<PLAYER>!"
	done

TcgDomeRonaldWonText:
	text "No!!! How…? How"
	line "could I lose!?!"
	done

TcgRodRonaldText:
	text "ROD: I'm sorry,"
	line "but the Legendary"
	cont "#MON Cards have"
	cont "chosen <PLAYER>."
	done

TcgCardsVanishedText:
	text "The Legendary"
	line "#MON Cards"
	cont "vanished from"
	cont "Ronald's Deck!"
	done

TcgDomeRonaldAfterText:
	text "No! My… My"
	line "Legendary #MON"
	cont "Cards! No…!"

	para "Noooooo!!!"
	done

TcgDomeRonaldLostText:
	text "Now do you know"
	line "who the better"
	cont "player is!?! The"
	cont "Legendary #MON"
	cont "Cards belong to"
	cont "me! If you still"
	cont "won't give up,"
	cont "I'll take you on"
	cont "again… But first,"
	cont "you'll have to"
	cont "defeat all 4 of"
	cont "the Grand Masters"
	cont "again!"
	done

TcgRodCongratulationsText:
	text "ROD:"
	line "Congratulations,"
	cont "<PLAYER>! You are a"
	cont "Card Master worthy"
	cont "of inheriting the"
	cont "Legendary #MON"
	cont "Cards!"

	para "Now go through to"
	line "the Hall of Honor"
	cont "to receive the"
	cont "Legendary Cards!"
	done

TcgRodGoodbyeText:
	text "ROD: I'm sorry,"
	line "but you have to"
	cont "leave. Well, take"
	cont "care…"
	done


TcgDomeHallDoor:
	checkcardevent CARD_EVENT_LEGENDARY_CARDS
	iftrue .Open
	checkevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_2
	iftrue .Open
	jumptext TcgDomeHallDoorText
.Open:
	playsound SFX_ENTER_DOOR
	warpfacing UP, TCG_HALL_OF_HONOR, 5, 10
	end

TcgDomeHallDoorText:
	text "The door to the"
	line "HALL OF HONOR is"
	cont "locked."
	done


TcgPokemonDome_MapEvents:
	db 0, 0 ; filler

	db 4 ; warp events
	warp_event  7, 15, TCG_POKEMON_DOME_ENTRANCE, 3
	warp_event  8, 15, TCG_POKEMON_DOME_ENTRANCE, 4
	warp_event  7,  1, TCG_HALL_OF_HONOR, 1
	warp_event  8,  1, TCG_HALL_OF_HONOR, 2

	db 2 ; coord events
	coord_event  7, 11, -1, TcgDomeStageLeft
	coord_event  8, 11, -1, TcgDomeStageRight

	db 2 ; bg events
	bg_event  7,  0, BGEVENT_READ, TcgDomeHallDoor
	bg_event  8,  0, BGEVENT_READ, TcgDomeHallDoor

	db 5 ; object events
	object_event 11,  1, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_PINK, OBJECTTYPE_SCRIPT, 0, TcgCourtneyScript, -1
	object_event  9,  1, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgSteveScript, -1
	object_event  4,  1, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_ROCK, OBJECTTYPE_SCRIPT, 0, TcgJackScript, -1
	object_event  6,  1, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TcgRodScript, -1
	object_event  8,  1, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
