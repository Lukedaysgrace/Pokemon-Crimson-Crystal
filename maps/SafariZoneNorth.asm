	object_const_def ; object_event constants
	const SAFARIZONENORTH_POKE_BALL1
	const SAFARIZONENORTH_POKE_BALL2
	const SAFARIZONENORTH_POKE_BALL3
	const SAFARIZONENORTH_TART_APPLE

SafariZoneNorth_MapScripts:
	db 0 ; scene scripts

	db 1 ; callbacks
	callback MAPCALLBACK_NEWMAP, .StartGame

; Does nothing if a game is already running, which it should be.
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
	; (Star Piece is a Key Item)
	hiddenitem STARDUST, EVENT_SAFARI_ZONE_NORTH_HIDDEN_STAR_PIECE

SafariZoneNorthHiddenRareCandy:
	hiddenitem RARE_CANDY, EVENT_SAFARI_ZONE_NORTH_HIDDEN_RARE_CANDY

SafariZoneNorthHiddenMaxEther:
	hiddenitem MAX_ETHER, EVENT_SAFARI_ZONE_NORTH_HIDDEN_MAX_ETHER

SafariZoneNorth_MapEvents:
	db 0, 0 ; filler

	db 2 ; warp events
	warp_event 26, 43, SAFARI_ZONE, 2
	warp_event 27, 43, SAFARI_ZONE, 3

	db 0 ; coord events

	db 3 ; bg events
	bg_event 38, 36, BGEVENT_ITEM, SafariZoneNorthHiddenStarPiece
	bg_event 50, 18, BGEVENT_ITEM, SafariZoneNorthHiddenRareCandy
	bg_event  6, 30, BGEVENT_ITEM, SafariZoneNorthHiddenMaxEther

	db 4 ; object events
	object_event 48, 12, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneNorthIceStone, EVENT_SAFARI_ZONE_NORTH_ICE_STONE
	object_event  4, 18, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneNorthHPUp, EVENT_SAFARI_ZONE_NORTH_HP_UP
	object_event 22, 20, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneNorthRevive, EVENT_SAFARI_ZONE_NORTH_REVIVE
	object_event  6,  6, SPRITE_APPLE, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneNorthTartApple, EVENT_GOT_TART_APPLE
