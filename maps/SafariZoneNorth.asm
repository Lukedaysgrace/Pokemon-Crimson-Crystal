	object_const_def ; object_event constants
	const SAFARIZONENORTH_POKE_BALL1
	const SAFARIZONENORTH_POKE_BALL2
	const SAFARIZONENORTH_POKE_BALL3
	const SAFARIZONENORTH_TART_APPLE

SafariZoneNorth_MapScripts:
	db 0 ; scene scripts

	db 1 ; callbacks
	callback MAPCALLBACK_NEWMAP, .StartGame

; Only reachable through the warp at the top of the SAFARI ZONE, so a game
; is always running here;
; StartSafariGame leaves a running game alone (and turns away anyone who
; somehow got in without paying).
.StartGame:
	special StartSafariGame
	return

; Layout: tools/safari_zone/build.py

SafariZoneNorthIceStone:
	itemball ICE_STONE

SafariZoneNorthHPUp:
	itemball HP_UP

SafariZoneNorthRevive:
	itemball REVIVE

SafariZoneNorthTartApple:
	itemball TART_APPLE

SafariZoneNorthHiddenStarPiece:
	hiddenitem STAR_PIECE, EVENT_SAFARI_ZONE_NORTH_HIDDEN_STAR_PIECE

SafariZoneNorthHiddenRareCandy:
	hiddenitem RARE_CANDY, EVENT_SAFARI_ZONE_NORTH_HIDDEN_RARE_CANDY

SafariZoneNorthHiddenMaxEther:
	hiddenitem MAX_ETHER, EVENT_SAFARI_ZONE_NORTH_HIDDEN_MAX_ETHER

SafariZoneNorthSign:
	jumptext SafariZoneNorthSignText

SafariZoneNorthFrostedFieldSign:
	jumptext SafariZoneNorthFrostedFieldSignText

SafariZoneNorthForestSign:
	jumptext SafariZoneNorthForestSignText

SafariZoneNorthMountainSign:
	jumptext SafariZoneNorthMountainSignText

SafariZoneNorthSignText:
	text "SAFARI ZONE NORTH"

	para "Deep forest, open"
	line "meadow, mountains"
	cont "and a frosted"
	cont "field!"
	done

SafariZoneNorthFrostedFieldSignText:
	text "FROSTED FIELD"

	para "Icy #MON live"
	line "in the snowy grass."

	para "Careful, the ice"
	line "is slippery!"
	done

SafariZoneNorthForestSignText:
	text "DEEP FOREST"

	para "Don't get lost"
	line "among the trees!"
	done

SafariZoneNorthMountainSignText:
	text "MOUNTAIN PASS"

	para "#MON lurk on the"
	line "bare ground"
	cont "between the cliffs."
	done

SafariZoneNorth_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event 26, 43, SAFARI_ZONE, 2
	warp_event 27, 43, SAFARI_ZONE, 3

	db 0 ; coord events

	db 7 ; bg events
	bg_event 28, 41, BGEVENT_READ, SafariZoneNorthSign
	bg_event 25, 25, BGEVENT_READ, SafariZoneNorthFrostedFieldSign
	bg_event 17, 31, BGEVENT_READ, SafariZoneNorthForestSign
	bg_event 37, 27, BGEVENT_READ, SafariZoneNorthMountainSign
	bg_event 38, 36, BGEVENT_ITEM, SafariZoneNorthHiddenStarPiece
	bg_event 50, 18, BGEVENT_ITEM, SafariZoneNorthHiddenRareCandy
	bg_event  6, 30, BGEVENT_ITEM, SafariZoneNorthHiddenMaxEther

	db 4 ; object events
	object_event 48, 12, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneNorthIceStone, EVENT_SAFARI_ZONE_NORTH_ICE_STONE
	object_event  4, 18, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneNorthHPUp, EVENT_SAFARI_ZONE_NORTH_HP_UP
	object_event 22, 20, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneNorthRevive, EVENT_SAFARI_ZONE_NORTH_REVIVE
	object_event  6,  6, SPRITE_APPLE, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneNorthTartApple, EVENT_GOT_TART_APPLE
