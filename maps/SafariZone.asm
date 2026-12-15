	object_const_def ; object_event constants
	const SAFARIZONE_POKE_BALL1
	const SAFARIZONE_POKE_BALL2
	const SAFARIZONE_POKE_BALL3

SafariZone_MapScripts:
	db 0 ; scene scripts

	db 1 ; callbacks
	callback MAPCALLBACK_NEWMAP, .StartGame

; Hands out the balls and the step allowance on the way in. Does nothing
; if a game is already running, so this is safe on a save-and-reload or
; on walking back down from the SAFARI ZONE NORTH.
.StartGame:
	special StartSafariGame
	return

; Layout: tools/safari_zone/build.py. Each biome has its own encounters
; (see GetSafariZoneArea in engine/overworld/wildmons.asm).

SafariZoneWaterStone:
	itemball WATER_STONE

SafariZoneMoonStone:
	itemball MOON_STONE

SafariZoneLeafStone:
	itemball LEAF_STONE

SafariZoneHiddenRareCandy:
	hiddenitem RARE_CANDY, EVENT_SAFARI_ZONE_HIDDEN_RARE_CANDY

SafariZoneHiddenNugget:
	hiddenitem NUGGET, EVENT_SAFARI_ZONE_HIDDEN_NUGGET

SafariZoneHiddenPPUp:
	hiddenitem PP_UP, EVENT_SAFARI_ZONE_HIDDEN_PP_UP

SafariZoneEntranceSign:
	jumptext SafariZoneEntranceSignText

SafariZoneLakeSign:
	jumptext SafariZoneLakeSignText

SafariZoneWoodsSign:
	jumptext SafariZoneWoodsSignText

SafariZoneRockyHillsSign:
	jumptext SafariZoneRockyHillsSignText

SafariZoneEntranceSignText:
	text "SAFARI ZONE"

	para "Every area is home"
	line "to different #-"
	cont "MON. Explore them"
	cont "all!"

	para "Cross the bridge"
	line "over the lake to"
	cont "reach the SAFARI"
	cont "ZONE NORTH."
	done

SafariZoneLakeSignText:
	text "LAKE AREA"

	para "Water-loving #-"
	line "MON splash around"
	cont "in the mud and the"
	cont "puddles."
	done

SafariZoneWoodsSignText:
	text "THE WOODS"

	para "Bug #MON hide in"
	line "the tall grass"
	cont "under the trees."
	done

SafariZoneRockyHillsSignText:
	text "ROCKY HILLS"

	para "#MON burrow in"
	line "the bare dirt."
	cont "Watch your step!"
	done

SafariZone_MapEvents:
	db 0, 0 ; filler

	db 3 ; warp events
	warp_event 27, 47, SAFARI_ZONE_LOBBY, 1
	warp_event 28,  0, SAFARI_ZONE_NORTH, 1
	warp_event 29,  0, SAFARI_ZONE_NORTH, 2

	db 0 ; coord events

	db 7 ; bg events
	bg_event 28, 45, BGEVENT_READ, SafariZoneEntranceSign
	bg_event 25,  5, BGEVENT_READ, SafariZoneLakeSign
	bg_event 43, 43, BGEVENT_READ, SafariZoneWoodsSign
	bg_event 17, 35, BGEVENT_READ, SafariZoneRockyHillsSign
	bg_event  8, 12, BGEVENT_ITEM, SafariZoneHiddenRareCandy
	bg_event 19, 25, BGEVENT_ITEM, SafariZoneHiddenNugget
	bg_event 31, 18, BGEVENT_ITEM, SafariZoneHiddenPPUp

	db 3 ; object events
	object_event 38, 16, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneWaterStone, EVENT_SAFARI_ZONE_WATER_STONE
	object_event 12, 26, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneMoonStone, EVENT_SAFARI_ZONE_MOON_STONE
	object_event 44, 10, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneLeafStone, EVENT_SAFARI_ZONE_LEAF_STONE
