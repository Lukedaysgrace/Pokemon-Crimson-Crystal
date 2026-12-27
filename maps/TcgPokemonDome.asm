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
	text "Take your seat at"
	line "the table when"
	cont "you're ready to"
	cont "face us."
	done

TcgCourtneyChampionText:
	text "COURTNEY: Look"
	line "after MOLTRES. It"
	cont "hates being kept"
	cont "in a box."
	done

TcgSteveChampionText:
	text "STEVE: ZAPDOS"
	line "picked you! I'm not"
	cont "jealous! Much!"
	done

TcgJackChampionText:
	text "JACK: ARTICUNO"
	line "always did have"
	cont "fine taste."
	done

TcgRodChampionText:
	text "ROD: I guarded"
	line "DRAGONITE for"
	cont "years. It never"
	cont "looked this happy."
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
	text "Once the duels"
	line "begin, there's no"
	cont "turning back."

	para "Step onto the"
	line "stage?"
	done

TcgDomeEnterText:
	text "The crowd goes"
	line "quiet…"
	done

TcgDomeNoDeckText:
	text "You haven't chosen"
	line "a deck of 60"
	cont "cards! Look in"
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
	scall TcgDomePrepare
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
	line "the #MON DOME,"
	cont "<PLAYER>!"

	para "COURTNEY brings"
	line "fire. STEVE brings"
	cont "thunder."

	para "JACK brings ice,"
	line "and I bring"
	cont "dragons."

	para "Beat all four of"
	line "us, and the"
	cont "Legendary Cards"
	cont "are yours!"
	done

TcgDomeWelcomeBackText:
	text "ROD: Back again!"
	line "Good. It was too"
	cont "quiet in here."
	done

TcgRodCourtneyText:
	text "ROD: First,"
	line "COURTNEY!"
	done

TcgCourtneyYesText:
	text "COURTNEY: Nine"
	line "challengers this"
	cont "week, and nine"
	cont "piles of ash."

	para "6 Prizes. Try not"
	line "to melt!"
	done

TcgCourtneyWonText:
	text "COURTNEY: Burned"
	line "at my own game! Go"
	cont "on. It gets louder"
	cont "from here."
	done

TcgCourtneyLostText:
	text "COURTNEY: That"
	line "makes ten."
	cont "Somebody fetch a"
	cont "broom."
	done

TcgRodSteveText:
	text "ROD: One down!"
	line "Next, STEVE!"
	done

TcgSteveIntroText:
	text "STEVE: Don't blink!"
	line "I win before the"
	cont "thunder catches"
	cont "up!"
	done

TcgSteveYesText:
	text "STEVE: 6 Prizes!"
	line "Go, go, go!"
	done

TcgSteveWonText:
	text "STEVE: Whoa! You're"
	line "faster than"
	cont "lightning!"
	done

TcgSteveLostText:
	text "STEVE: Flash!"
	line "Boom! Over! Come"
	cont "back for another!"
	done

TcgRodJackText:
	text "ROD: Two down!"
	line "Next, JACK!"
	done

TcgJackIntroText:
	text "JACK: Good"
	line "evening. Do sit."
	cont "People tend to"
	cont "freeze up around"
	cont "me."
	done

TcgJackYesText:
	text "JACK: 6 Prizes."
	line "Let's be civil"
	cont "about it."
	done

TcgJackWonText:
	text "JACK: How warm of"
	line "you. I believe I'm"
	cont "melting."

	para "Rod will see you"
	line "now."
	done

TcgJackLostText:
	text "JACK: Chilly, I"
	line "know. Do wear a"
	cont "coat next time."
	done

TcgRodIntroText:
	text "ROD: Three down."
	line "That leaves this"
	cont "old dragon keeper."
	done

TcgRodYesText:
	text "ROD: 6 Prizes!"
	line "Come and wake the"
	cont "dragon!"
	done

TcgRodWonText:
	text "ROD: Ha ha!"
	line "Beaten, and I"
	cont "loved every"
	cont "minute!"

	para "The Legendary"
	line "Cards are yours,"
	cont "<PLAYER>! Except…"

	para "Well. Someone else"
	line "beat us this"
	cont "morning."
	done

TcgRodLostText:
	text "ROD: So close! The"
	line "dragon yawns, and"
	cont "goes back to"
	cont "sleep."
	done

TcgRodAgainWonText:
	text "ROD: Beaten again!"
	line "You make it look"
	cont "easy."
	done

TcgRodAgainAfterText:
	text "ROD: Same time"
	line "next week? The"
	cont "Hall of Honor is"
	cont "open to you."
	done

TcgDomeRonaldText:
	text "RONALD: Surprise!"
	line "Did you miss me?"

	para "I've got the"
	line "Legendary Cards"
	cont "right here. You're"
	cont "too late, <PLAYER>!"
	done

TcgRodRulesText:
	text "ROD: Two winners,"
	line "but only one set"
	cont "of cards."

	para "The rules are"
	line "clear. You two"
	cont "will duel for"
	cont "them. Now."
	done

TcgDomeRonaldYesText:
	text "RONALD: Fine by"
	line "me! I've wanted"
	cont "this since the day"
	cont "I saw you with a"
	cont "deck."

	para "No excuses,"
	line "<PLAYER>. Let's go!"
	done

TcgDomeRonaldWonText:
	text "RONALD: No… I had"
	line "all four of them."
	cont "How did you…?"
	done

TcgRodRonaldText:
	text "ROD: The cards"
	line "don't just go to"
	cont "the strongest,"
	cont "RONALD. They"
	cont "choose."
	done

TcgCardsVanishedText:
	text "The Legendary"
	line "Cards slipped out"
	cont "of RONALD's deck!"
	done

TcgDomeRonaldAfterText:
	text "RONALD: …Take care"
	line "of them, <PLAYER>."

	para "I'm building a new"
	line "deck. You'd better"
	cont "be ready!"
	done

TcgDomeRonaldLostText:
	text "RONALD: Ha! Now"
	line "THAT was"
	cont "legendary!"

	para "Go beat those four"
	line "again, if you can."
	cont "I'll be right here."
	done

TcgRodCongratulationsText:
	text "ROD:"
	line "Congratulations,"
	cont "<PLAYER>!"

	para "The Hall of Honor"
	line "is open. Go and"
	cont "meet your cards!"
	done

TcgRodGoodbyeText:
	text "ROD: That's all for"
	line "today. Rest up,"
	cont "and come back"
	cont "swinging!"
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
