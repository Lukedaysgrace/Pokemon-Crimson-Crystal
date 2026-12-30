; The Rocket Hideout's bottom floor. With TEAM ROCKET gone, some of the grunts
; meet here to play cards. Card duels only: nobody here battles.
; The floor plan is Rage Blue's.

	object_const_def
	const ROCKETHIDEOUTB4F_VINCE
	const ROCKETHIDEOUTB4F_ROXY
	const ROCKETHIDEOUTB4F_MILO
	const ROCKETHIDEOUTB4F_TESS
	const ROCKETHIDEOUTB4F_RICO
	const ROCKETHIDEOUTB4F_JADE
	const ROCKETHIDEOUTB4F_DEX
	const ROCKETHIDEOUTB4F_NORA
	const ROCKETHIDEOUTB4F_POOL_PLAYER
	const ROCKETHIDEOUTB4F_POOL_PLAYER2
	const ROCKETHIDEOUTB4F_STALLER
	const ROCKETHIDEOUTB4F_SNACKS
	const ROCKETHIDEOUTB4F_LOOKOUT

RocketHideoutB4F_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_TILES, .BackRoomDoor

; The door Rage Blue puts here opens once the three grunts upstairs are beaten.
.BackRoomDoor:
	checkevent EVENT_BEAT_ROCKET_HIDEOUT_GRUNT_B1F
	iffalse .Locked
	checkevent EVENT_BEAT_ROCKET_HIDEOUT_GRUNT_B2F
	iffalse .Locked
	checkevent EVENT_BEAT_ROCKET_HIDEOUT_GRUNT_B3F
	iffalse .Locked
	return

.Locked:
	changeblock 24, 10, $01 ; locked door
	return

RocketClubBackRoomDoor:
	checkevent EVENT_BEAT_ROCKET_HIDEOUT_GRUNT_B1F
	iffalse .Locked
	checkevent EVENT_BEAT_ROCKET_HIDEOUT_GRUNT_B2F
	iffalse .Locked
	checkevent EVENT_BEAT_ROCKET_HIDEOUT_GRUNT_B3F
	iffalse .Locked
	end

.Locked:
	jumptext RocketClubBackRoomDoorText

; They turn back to the table afterwards.
RocketClubVinceScript:
	scall .Duel
	turnobject ROCKETHIDEOUTB4F_VINCE, RIGHT
	end

.Duel:
	card_duelist RocketClubVince, TCG_POISON_FANG_DECK

RocketClubRoxyScript:
	scall .Duel
	turnobject ROCKETHIDEOUTB4F_ROXY, LEFT
	end

.Duel:
	card_duelist RocketClubRoxy, TCG_BACKDRAFT_DECK

RocketClubMiloScript:
	scall .Duel
	turnobject ROCKETHIDEOUTB4F_MILO, RIGHT
	end

.Duel:
	card_duelist RocketClubMilo, TCG_UNDERTOW_DECK

RocketClubTessScript:
	scall .Duel
	turnobject ROCKETHIDEOUTB4F_TESS, RIGHT
	end

.Duel:
	card_duelist RocketClubTess, TCG_BLACKOUT_DECK

RocketClubRicoScript:
	scall .Duel
	turnobject ROCKETHIDEOUTB4F_RICO, LEFT
	end

.Duel:
	card_duelist RocketClubRico, TCG_ALLEY_BRAWL_DECK

RocketClubJadeScript:
	scall .Duel
	turnobject ROCKETHIDEOUTB4F_JADE, LEFT
	end

.Duel:
	card_duelist RocketClubJade, TCG_MIND_GAMES_DECK

RocketClubDexScript:
	scall .Duel
	turnobject ROCKETHIDEOUTB4F_DEX, RIGHT
	end

.Duel:
	card_duelist RocketClubDex, TCG_PETTY_THEFT_DECK

RocketClubNoraScript:
	scall .Duel
	turnobject ROCKETHIDEOUTB4F_NORA, LEFT
	end

.Duel:
	card_duelist RocketClubNora, TCG_GREAT_ROCKET_DECK

RocketClubPoolPlayerScript:
	faceplayer
	opentext
	writetext RocketClubPoolPlayerText
	waitbutton
	closetext
	turnobject ROCKETHIDEOUTB4F_POOL_PLAYER, RIGHT
	end

RocketClubPoolPlayer2Script:
	faceplayer
	opentext
	writetext RocketClubPoolPlayer2Text
	waitbutton
	closetext
	turnobject ROCKETHIDEOUTB4F_POOL_PLAYER2, LEFT
	end

RocketClubStallerScript:
	faceplayer
	opentext
	writetext RocketClubStallerText
	waitbutton
	closetext
	turnobject ROCKETHIDEOUTB4F_STALLER, RIGHT
	end

RocketClubSnacksScript:
	faceplayer
	opentext
	writetext RocketClubSnacksText
	waitbutton
	closetext
	turnobject ROCKETHIDEOUTB4F_SNACKS, LEFT
	end

RocketClubLookoutScript:
	jumptextfaceplayer RocketClubLookoutText

RocketClubPoster:
	jumptext RocketClubPosterText

RocketClubStatue:
	jumptext RocketClubStatueText

RocketClubShelf:
	jumptext RocketClubShelfText

RocketClubPoolTable:
	jumptext RocketClubPoolTableText

RocketClubCrates:
	jumptext RocketClubCratesText

RocketClubVinceAskText:
	text "Easy, kid. Nobody"
	line "battles down here."
	cont "TEAM ROCKET's done."

	para "ARCHER walked, and"
	line "we went home."

	para "Home gets dull. Up"
	line "for some cards?"
	done

RocketClubVinceNoText:
	text "Suit yourself. The"
	line "chair stays warm."
	done

RocketClubVinceYesText:
	text "6 Prizes. Mind the"
	line "fangs."
	done

RocketClubVinceWonText:
	text "Bitten by my own"
	line "snake…"
	done

RocketClubVinceAfterText:
	text "Good game. Beats"
	line "lifting wallets."
	done

RocketClubVinceLostText:
	text "Poison's slow, but"
	line "it gets there."
	done

RocketClubVinceAgainText:
	text "I milked a few"
	line "more snakes."

	para "Another hand?"
	done

RocketClubRoxyAskText:
	text "The uniform? It's"
	line "so we know who's"
	cont "who down here."

	para "No crimes in it"
	line "anymore. Just a"
	cont "lot of red cards."

	para "Want to get burnt?"
	done

RocketClubRoxyNoText:
	text "Too hot for you?"
	done

RocketClubRoxyYesText:
	text "6 Prizes! Light it"
	line "up!"
	done

RocketClubRoxyWonText:
	text "Snuffed out!"
	done

RocketClubRoxyAfterText:
	text "I used to run from"
	line "heat like that."
	done

RocketClubRoxyLostText:
	text "Extra crispy!"
	done

RocketClubRoxyAgainText:
	text "I found a longer"
	line "match."

	para "Round two?"
	done

RocketClubMiloAskText:
	text "I guarded SLOWPOKE"
	line "WELL once. Wet"
	cont "socks for a month."

	para "All I kept was a"
	line "taste for water"
	cont "Pokémon."

	para "Care for a dip?"
	done

RocketClubMiloNoText:
	text "Dry feet are nice"
	line "too."
	done

RocketClubMiloYesText:
	text "6 Prizes. Deep end"
	line "first."
	done

RocketClubMiloWonText:
	text "Out with the tide…"
	done

RocketClubMiloAfterText:
	text "Best day I've had"
	line "near water in"
	cont "years."
	done

RocketClubMiloLostText:
	text "Down the drain you"
	line "go!"
	done

RocketClubMiloAgainText:
	text "The tide's back in."

	para "Going under again?"
	done

RocketClubTessAskText:
	text "I ran the wiring"
	line "at the RADIO"
	cont "TOWER job."

	para "Now I just keep"
	line "these lamps lit."
	cont "Mostly."

	para "Cards while they"
	line "last?"
	done

RocketClubTessNoText:
	text "Watch the step if"
	line "they go out."
	done

RocketClubTessYesText:
	text "6 Prizes. Lights"
	line "out!"
	done

RocketClubTessWonText:
	text "Blown fuse. Ugh."
	done

RocketClubTessAfterText:
	text "You're brighter"
	line "than those lamps."
	done

RocketClubTessLostText:
	text "And that's a"
	line "blackout."
	done

RocketClubTessAgainText:
	text "I've changed the"
	line "fuse."

	para "Shall we?"
	done

RocketClubRicoAskText:
	text "I was the muscle."
	line "Then there was"
	cont "nothing to muscle."

	para "Turns out I like"
	line "shuffling. Keeps"
	cont "the hands honest."

	para "Wanna go? Cards, I"
	line "mean!"
	done

RocketClubRicoNoText:
	text "No hard feelings."
	done

RocketClubRicoYesText:
	text "6 Prizes. No"
	line "biting!"
	done

RocketClubRicoWonText:
	text "Right on the chin!"
	done

RocketClubRicoAfterText:
	text "You hit hard for"
	line "someone holding"
	cont "paper."
	done

RocketClubRicoLostText:
	text "Still got it!"
	done

RocketClubRicoAgainText:
	text "My knuckles healed"
	line "up."

	para "One more round?"
	done

RocketClubJadeAskText:
	text "I know what you're"
	line "thinking."

	para "“Are they planning"
	line "something?”"

	para "Only my next turn."
	line "Shall we duel?"
	done

RocketClubJadeNoText:
	text "I knew you would"
	line "say that."
	done

RocketClubJadeYesText:
	text "6 Prizes. Think of"
	line "nothing."
	done

RocketClubJadeWonText:
	text "I didn't see that"
	line "coming."
	done

RocketClubJadeAfterText:
	text "Fine. You're worth"
	line "keeping an eye on."
	done

RocketClubJadeLostText:
	text "Just as I pictured"
	line "it."
	done

RocketClubJadeAgainText:
	text "I've pictured this"
	line "one ending better."

	para "Duel me?"
	done

RocketClubDexAskText:
	text "Your wallet's safe,"
	line "I swear! I only"
	cont "take Prizes now."

	para "Old habits, new"
	line "rules. Deal me in?"
	done

RocketClubDexNoText:
	text "Count your pockets"
	line "anyway. Joking!"
	done

RocketClubDexYesText:
	text "6 Prizes. Finders"
	line "keepers!"
	done

RocketClubDexWonText:
	text "I've been robbed!"
	done

RocketClubDexAfterText:
	text "Now I know how it"
	line "feels. Rude!"
	done

RocketClubDexLostText:
	text "Thank you, come"
	line "again!"
	done

RocketClubDexAgainText:
	text "I want my Prizes"
	line "back."

	para "Deal?"
	done

RocketClubNoraAskText:
	text "A GR man sold me"
	line "this deck. GREAT"
	cont "ROCKET, he said."

	para "They never made it"
	line "to KANTO. Their"
	cont "cards did."

	para "Want to see how"
	line "great?"
	done

RocketClubNoraNoText:
	text "Take your time. I"
	line "have all night."
	done

RocketClubNoraYesText:
	text "6 Prizes. I don't"
	line "go easy."
	done

RocketClubNoraWonText:
	text "Great, he said…"
	done

RocketClubNoraAfterText:
	text "You'd have made a"
	line "fine recruit."

	para "You didn't hear"
	line "that from me."
	done

RocketClubNoraLostText:
	text "That's what great"
	line "looks like."
	done

RocketClubNoraAgainText:
	text "I've had words with"
	line "the deck."

	para "Ready?"
	done

RocketClubPoolPlayerText:
	text "No cards for me."

	para "We hauled this"
	line "table down four"
	cont "flights of stairs."

	para "Then we found out"
	line "there's a lift."
	done

RocketClubPoolPlayer2Text:
	text "Loser buys dinner."

	para "I've bought dinner"
	line "all week."
	done

RocketClubStallerText:
	text "Shh! It's my turn."

	para "It's been my turn"
	line "for ten minutes."
	done

RocketClubSnacksText:
	text "She's stalling."

	para "We bet snacks, and"
	line "she's all out."
	done

RocketClubLookoutText:
	text "I used to keep"
	line "watch for cops."

	para "Now I keep watch"
	line "for the pizza."

	para "If you bump into"
	line "ARCHER, tell him"
	cont "there's a chair."
	done

RocketClubBackRoomDoorText:
	text "It's locked tight."

	para "“Beat all 3 GRUNTS"
	line "upstairs first.”"
	done

RocketClubPosterText:
	text "It's the old TEAM"
	line "ROCKET poster."

	para "Someone's written"
	line "on it in pen:"

	para "“Cards only.”"
	done

RocketClubStatueText:
	text "It's a dusty golden"
	line "PERSIAN."

	para "A party hat was"
	line "glued to it once."
	done

RocketClubShelfText:
	text "Rule books, card"
	line "sleeves and an"
	cont "unpaid pizza bill."
	done

RocketClubPoolTableText:
	text "It's a pool table."

	para "A ball is missing."
	line "Nobody owns up."
	done

RocketClubCratesText:
	text "It's full of old"
	line "uniforms."

	para "“Spares”, says the"
	line "label."
	done

RocketHideoutB4F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 19, 10, ROCKET_HIDEOUT_B3F, 2
	warp_event 24, 15, ROCKET_HIDEOUT_ELEVATOR, 1
	warp_event 25, 15, ROCKET_HIDEOUT_ELEVATOR, 2

	def_coord_events

	def_bg_events
	bg_event 10, 19, BGEVENT_READ, RocketClubPoolTable
	bg_event 11, 19, BGEVENT_READ, RocketClubPoolTable
	bg_event 12, 19, BGEVENT_READ, RocketClubPoolTable
	bg_event 13, 19, BGEVENT_READ, RocketClubPoolTable
	bg_event 10, 21, BGEVENT_READ, RocketClubPoolTable
	bg_event 11, 21, BGEVENT_READ, RocketClubPoolTable
	bg_event 12, 21, BGEVENT_READ, RocketClubPoolTable
	bg_event 13, 21, BGEVENT_READ, RocketClubPoolTable
	bg_event 24, 11, BGEVENT_READ, RocketClubBackRoomDoor
	bg_event 25, 11, BGEVENT_READ, RocketClubBackRoomDoor
	bg_event 14,  0, BGEVENT_READ, RocketClubPoster
	bg_event 25,  0, BGEVENT_READ, RocketClubPoster
	bg_event 12,  7, BGEVENT_READ, RocketClubPoster
	bg_event 14, 16, BGEVENT_READ, RocketClubPoster
	bg_event 17,  1, BGEVENT_READ, RocketClubStatue
	bg_event 20,  1, BGEVENT_READ, RocketClubStatue
	bg_event 24,  1, BGEVENT_READ, RocketClubStatue
	bg_event 26,  1, BGEVENT_READ, RocketClubStatue
	bg_event 12,  1, BGEVENT_READ, RocketClubShelf
	bg_event 13,  1, BGEVENT_READ, RocketClubShelf
	bg_event 22,  1, BGEVENT_READ, RocketClubShelf
	bg_event 23,  1, BGEVENT_READ, RocketClubShelf
	bg_event 27,  1, BGEVENT_READ, RocketClubShelf
	bg_event 28,  1, BGEVENT_READ, RocketClubShelf
	bg_event 12, 17, BGEVENT_READ, RocketClubShelf
	bg_event 13, 17, BGEVENT_READ, RocketClubShelf
	bg_event 16, 17, BGEVENT_READ, RocketClubShelf
	bg_event 17, 17, BGEVENT_READ, RocketClubShelf
	bg_event 10,  1, BGEVENT_READ, RocketClubCrates
	bg_event  9,  2, BGEVENT_READ, RocketClubCrates
	bg_event  9, 17, BGEVENT_READ, RocketClubCrates
	bg_event 10, 17, BGEVENT_READ, RocketClubCrates
	bg_event 28,  9, BGEVENT_READ, RocketClubCrates
	bg_event 28, 10, BGEVENT_READ, RocketClubCrates

	def_object_events
	object_event 10,  5, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, RocketClubVinceScript, -1
	object_event 13,  5, SPRITE_ROCKET_GIRL, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, RocketClubRoxyScript, -1
	object_event  9, 11, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, RocketClubMiloScript, -1
	object_event  9, 14, SPRITE_ROCKET_GIRL, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, RocketClubTessScript, -1
	object_event 12, 11, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, RocketClubRicoScript, -1
	object_event 12, 14, SPRITE_ROCKET_GIRL, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, RocketClubJadeScript, -1
	object_event 24,  5, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, RocketClubDexScript, -1
	object_event 27,  5, SPRITE_ROCKET_GIRL, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, RocketClubNoraScript, -1
	object_event  9, 20, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, RocketClubPoolPlayerScript, -1
	object_event 14, 20, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, RocketClubPoolPlayer2Script, -1
	object_event 17, 21, SPRITE_ROCKET_GIRL, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, RocketClubStallerScript, -1
	object_event 20, 21, SPRITE_ROCKET_GIRL, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, RocketClubSnacksScript, -1
	object_event 20, 12, SPRITE_ROCKET, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, RocketClubLookoutScript, -1
