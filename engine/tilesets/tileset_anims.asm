_AnimateTileset::
; Iterate over a given pointer array of
; animation functions (one per frame).

; Typically in wra1, vra0

	; VBlank0_Graphics may have used up this VBlank, so skip the animation.
	ldh a, [hCGB]
	and a
	jr z, .animate
	ldh a, [rKEY1]
	bit 7, a
	jr z, .animate
	ldh a, [rLY]
	cp LY_VBLANK + 4
	ret nc
.animate
	ld a, [wTilesetAnim]
	ld e, a
	ld a, [wTilesetAnim + 1]
	ld d, a

	ldh a, [hTileAnimFrame]
	ld l, a
	inc a
	ldh [hTileAnimFrame], a

	ld h, 0
	add hl, hl
	add hl, hl
	add hl, de

; 2-byte parameter
; All functions take input de.
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc hl

; Function address
	ld a, [hli]
	ld h, [hl]
	ld l, a

	jp hl

Tileset0Anim:
TilesetJohtoModernAnim:
	dw vTiles2 tile $14, AnimateWaterTile
	dw NULL,  AnimateShucksNeonSign
	dw NULL,  AnimateGameCornerMarquee
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  AnimateFlowerTile
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  StandingTileFrame8
	dw NULL,  DoneTileAnimation

TilesetKantoAnim:
	dw vTiles2 tile $14, AnimatePondOrWaterTile
	dw ViridianForestTreeLeft, AnimateViridianForestTree
	dw ViridianForestTreeRight, AnimateViridianForestTree
	; Ocean rows still on screen after walking from Route 19 into Fuchsia
	; turn calm too (engine/tilesets/ocean_water.asm).
	dw OCEAN_ANIM_CALM, AnimatePondRipplesOrCalmSea
	dw NULL,  AnimateGameCornerMarquee
	dw ViridianForestTreeLeft2, AnimateViridianForestTree
	dw NULL,  AnimateFlowerTile
	dw ViridianForestTreeRight2, AnimateViridianForestTree
	; Celadon City fountain spray (bank-0 tile $5f, as in TILESET_PARK)
	dw vTiles2 tile $5f, AnimatePondRipplesOrFountain
	dw NULL,  StandingTileFrame8
	dw NULL,  DoneTileAnimation

; Open sea versions for the maps in OceanMaps. 21 VBlanks per step.
TilesetKantoOceanAnim::
; Cinnabar's lava. Each slot runs twice per cycle, so no frame is skipped.
	dw OCEAN_ANIM_SEA, OceanWaterAnimTrampoline
	dw vTiles2 tile $19, AnimateCinnabarLava0
	dw vTiles2 tile $1c, AnimateCinnabarLava1
	dw vTiles2 tile $1f, AnimateCinnabarLava2
	dw vTiles2 tile $23, AnimateCinnabarLava3
	dw NULL,  AnimateFlowerTile
	dw vTiles2 tile $32, AnimateCinnabarLava4
	dw vTiles2 tile $3c, AnimateCinnabarLava5
	dw vTiles2 tile $5d, AnimateCinnabarLava6
	dw vTiles2 tile $5e, AnimateCinnabarLava7
	dw vTiles2 tile $19, AnimateCinnabarLava0
	dw vTiles2 tile $1c, AnimateCinnabarLava1
	dw vTiles2 tile $1f, AnimateCinnabarLava2
	dw vTiles2 tile $23, AnimateCinnabarLava3
	dw vTiles2 tile $32, AnimateCinnabarLava4
	dw vTiles2 tile $3c, AnimateCinnabarLava5
	dw vTiles2 tile $5d, AnimateCinnabarLava6
	dw vTiles2 tile $5e, AnimateCinnabarLava7
	dw NULL,  WaitTileAnimation
	dw NULL,  StandingTileFrameOcean
	dw NULL,  DoneTileAnimation

TilesetJohtoOceanAnim::
	dw OCEAN_ANIM_SEA, OceanWaterAnimTrampoline
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  AnimateFlowerTile
	dw WhirlpoolFrames1, AnimateWhirlpoolTile
	dw WhirlpoolFrames2, AnimateWhirlpoolTile
	dw WhirlpoolFrames3, AnimateWhirlpoolTile
	dw WhirlpoolFrames4, AnimateWhirlpoolTile
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  StandingTileFrameOcean
	dw NULL,  DoneTileAnimation

TilesetJohtoModernOceanAnim::
	dw OCEAN_ANIM_SEA, OceanWaterAnimTrampoline
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  AnimateFlowerTile
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  StandingTileFrameOcean
	dw NULL,  DoneTileAnimation

TilesetParkAnim:
	dw vTiles2 tile $14, AnimateWaterTile
	dw NULL,  WaitTileAnimation
	dw vTiles2 tile $5f, AnimateFountain
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  AnimateFlowerTile
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  StandingTileFrame8
	dw NULL,  DoneTileAnimation

TilesetForestAnim:
	dw NULL,  ForestTreeLeftAnimation
	dw NULL,  ForestTreeRightAnimation
	dw NULL,  GlassyPondWaterTrampoline ; the sky in the water
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  ForestTreeLeftAnimation2
	dw NULL,  ForestTreeRightAnimation2
	dw NULL,  AnimateFlowerTile
	dw vTiles2 tile $14, AnimatePondOrWaterTile
	dw NULL,  GlassyPondWaterTrampoline
	dw NULL,  StandingTileFrame8
	dw NULL,  DoneTileAnimation

TilesetJohtoAnim:
	dw vTiles2 tile $14, AnimatePondOrWaterTile
	dw NULL,  AnimateSilentCryptLights
	; waits, to keep the cycle at 13 frames
	; Safari Zone fountain: bank 1 tile $58. Only for the two Safari Zone maps, as
	; the open sea also uses this tile.
	dw vTiles5 tile $58, AnimateSafariFountain
	dw NULL,  WaitTileAnimation
	dw NULL,  GlassyPondWaterTrampoline ; rings in the rain
	dw NULL,  AnimateFlowerTile
	dw WhirlpoolFrames1, AnimateWhirlpoolTile
	dw WhirlpoolFrames2, AnimateWhirlpoolTile
	dw WhirlpoolFrames3, AnimateWhirlpoolTile
	dw WhirlpoolFrames4, AnimateWhirlpoolTile
	dw NULL,  GlassyPondWaterTrampoline
	dw NULL,  StandingTileFrame8
	dw NULL,  DoneTileAnimation

TilesetPortAnim:
	dw vTiles2 tile $14, AnimateWaterTile
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  StandingTileFrame8
	dw NULL,  DoneTileAnimation

TilesetEliteFourRoomAnim:
	dw NULL,  LavaBubbleAnim2
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  LavaBubbleAnim1
	dw NULL,  WaitTileAnimation
	dw NULL,  StandingTileFrame8
	dw NULL,  DoneTileAnimation

TilesetCaveAnim:
TilesetDarkCaveAnim:
TilesetSeafoamAnim:
	dw vTiles2 tile $14, WriteTileToBuffer
	dw NULL,  FlickeringCaveEntrancePalette
	dw wTileAnimBuffer, ScrollTileRightLeft
	dw NULL,  FlickeringCaveEntrancePalette
	dw vTiles2 tile $14, WriteTileFromBuffer
	dw vTiles2 tile $41, AnimateCaveLavaTile
	dw vTiles2 tile $42, AnimateCaveLavaTileOffset
	dw NULL,  FlickeringCaveEntrancePalette
	dw vTiles2 tile $40, WriteTileToBuffer
	dw NULL,  FlickeringCaveEntrancePalette
	dw wTileAnimBuffer, ScrollTileDown
	dw NULL,  FlickeringCaveEntrancePalette
	dw wTileAnimBuffer, ScrollTileDown
	dw NULL,  FlickeringCaveEntrancePalette
	dw wTileAnimBuffer, ScrollTileDown
	dw NULL,  FlickeringCaveEntrancePalette
	dw vTiles2 tile $40, WriteTileFromBuffer
	dw vTiles2 tile $41, AnimateCaveLavaTile
	dw vTiles2 tile $42, AnimateCaveLavaTileOffset
	dw NULL,  DoneTileAnimation

TilesetTcgGrassClubAnim:
TilesetAzaleaGymAnim:
; Bugsy's flowers sway like the ones outdoors (tile $03).
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  AnimateFlowerTile
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  StandingTileFrame8
	dw NULL,  DoneTileAnimation

TilesetCeladonGymAnim:
; Erika's flower beds sway like the ones outdoors (the flower is tile $0d here).
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw vTiles2 tile $0d, AnimateFlowerTileAt
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  StandingTileFrame8
	dw NULL,  DoneTileAnimation

TilesetEcruteakGymAnim:
; The candles by Morty flicker (flame tiles $5e/$5f).
	dw vTiles2 tile $5e, AnimateCandleFlames
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  DoneTileAnimation

TilesetTcgFireClubAnim:
; Update the four quadrants of the braziers before the shared lava cycle.
	dw FireClubFlameTL, LeagueRoomAnimTrampoline
	dw FireClubFlameTR, LeagueRoomAnimTrampoline
	dw FireClubFlameBL, LeagueRoomAnimTrampoline
	dw FireClubFlameBR, LeagueRoomAnimTrampoline
TilesetBlackthornGymAnim:
TilesetVolcanoGymAnim:
; The Fire Club and both gyms use the same eight lava slots ($41-$48).
	dw vTiles2 tile $41, AnimateDragonLava0
	dw vTiles2 tile $42, AnimateDragonLava1
	dw vTiles2 tile $43, AnimateDragonLava2
	dw vTiles2 tile $44, AnimateDragonLava3
	dw vTiles2 tile $45, AnimateDragonLava4
	dw vTiles2 tile $46, AnimateDragonLava5
	dw vTiles2 tile $47, AnimateDragonLava6
	dw vTiles2 tile $48, AnimateDragonLava7
	dw NULL,  DoneTileAnimation

TilesetIcePathAnim:
	dw vTiles2 tile $35, WriteTileToBuffer
	dw NULL,  FlickeringCaveEntrancePalette
	dw wTileAnimBuffer, ScrollTileRightLeft
	dw NULL,  FlickeringCaveEntrancePalette
	dw vTiles2 tile $35, WriteTileFromBuffer
	dw NULL,  FlickeringCaveEntrancePalette
	dw NULL,  WaitTileAnimation
	dw NULL,  FlickeringCaveEntrancePalette
	dw vTiles2 tile $31, WriteTileToBuffer
	dw NULL,  FlickeringCaveEntrancePalette
	dw wTileAnimBuffer, ScrollTileDown
	dw NULL,  FlickeringCaveEntrancePalette
	dw wTileAnimBuffer, ScrollTileDown
	dw NULL,  FlickeringCaveEntrancePalette
	dw wTileAnimBuffer, ScrollTileDown
	dw NULL,  FlickeringCaveEntrancePalette
	dw vTiles2 tile $31, WriteTileFromBuffer
	dw NULL,  FlickeringCaveEntrancePalette
	dw NULL,  DoneTileAnimation

TilesetTowerAnim:
	dw TowerPillarTilePointer9,  AnimateTowerPillarTile
	dw TowerPillarTilePointer10, AnimateTowerPillarTile
	dw TowerPillarTilePointer7,  AnimateTowerPillarTile
	dw TowerPillarTilePointer8,  AnimateTowerPillarTile
	dw TowerPillarTilePointer5,  AnimateTowerPillarTile
	dw TowerPillarTilePointer6,  AnimateTowerPillarTile
	dw TowerPillarTilePointer3,  AnimateTowerPillarTile
	dw TowerPillarTilePointer4,  AnimateTowerPillarTile
	dw TowerPillarTilePointer1,  AnimateTowerPillarTile
	dw TowerPillarTilePointer2,  AnimateTowerPillarTile
	dw NULL,  StandingTileFrame
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  DoneTileAnimation

TilesetBattleTowerOutsideAnim:
TilesetHouseAnim:
TilesetPlayersHouseAnim:
TilesetPokecenterAnim:
TilesetGateAnim:
TilesetLabAnim:
TilesetFacilityAnim:
TilesetMartAnim:
TilesetMansionAnim:
TilesetGameCornerAnim:
TilesetTraditionalHouseAnim:
TilesetTrainStationAnim:
TilesetChampionsRoomAnim:
TilesetLighthouseAnim:
TilesetPlayersRoomAnim:
TilesetBattleTowerAnim:
TilesetRuinsOfAlphAnim:
TilesetRadioTowerAnim:
TilesetUndergroundAnim:
TilesetBetaWordRoomAnim:
TilesetHoOhWordRoomAnim:
TilesetKabutoWordRoomAnim:
TilesetOmanyteWordRoomAnim:
TilesetAerodactylWordRoomAnim:
TilesetVioletGymAnim:
TilesetGoldenrodGymAnim:
TilesetMahoganyGymAnim:
TilesetOlivineGymAnim:
TilesetCianwoodGymAnim:
TilesetPewterGymAnim:
TilesetViridianGymAnim:
TilesetVermilionGymAnim:
TilesetSaffronGymAnim:
TilesetFuchsiaGymAnim:
TilesetHotelAnim:
TilesetRocketClubAnim:
TilesetTcgMasonLaboratoryAnim:
TilesetTcgRockClubAnim:
TilesetTcgLightningClubAnim:
TilesetTcgPsychicClubAnim:
TilesetTcgFightingClubAnim:
TilesetTcgScienceClubAnim:
TilesetTcgChallengeHallAnim:
TilesetTcgPokemonDomeEntranceAnim:
TilesetTcgPokemonDomeAnim:
TilesetTcgHallOfHonorAnim:
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  WaitTileAnimation
	dw NULL,  DoneTileAnimation

TilesetTcgEntranceAnim:
; Only the Fire and Water entrances use these slots in the shared tileset.
	dw vTiles2 tile $5f, AnimateWaterTile
	dw vTiles2 tile $48, AnimateDragonLava0
	dw vTiles2 tile $49, AnimateDragonLava1
	dw vTiles2 tile $4c, AnimateDragonLava2
	dw vTiles2 tile $4d, AnimateDragonLava3
	dw vTiles2 tile $5b, AnimateDragonLava4
	dw vTiles2 tile $5c, AnimateDragonLava5
	dw vTiles2 tile $5d, AnimateDragonLava6
	dw vTiles2 tile $5e, AnimateDragonLava7
	dw NULL, StandingTileFrame8
	dw NULL, DoneTileAnimation

; Rocket Hideout: the arrow tiles flash while the player spins on them.
TilesetRocketHideoutAnim:
	dw RocketHideoutArrow0, AnimateRocketHideoutArrow
	dw RocketHideoutArrow1, AnimateRocketHideoutArrow
	dw RocketHideoutArrow2, AnimateRocketHideoutArrow
	dw RocketHideoutArrow3, AnimateRocketHideoutArrow
	dw NULL,  DoneTileAnimation

; One tile per VBlank. Each mirrored panel uses a single animated quadrant.
TilesetShucksAnim:
	dw ShucksPanel0, LeagueRoomAnimTrampoline
	dw ShucksPanel1, LeagueRoomAnimTrampoline
	dw ShucksPanel2, LeagueRoomAnimTrampoline
	dw ShucksPanel3, LeagueRoomAnimTrampoline
	dw ShucksLight0, LeagueRoomAnimTrampoline
	dw ShucksLight1, LeagueRoomAnimTrampoline
	dw ShucksLight2, LeagueRoomAnimTrampoline
	dw ShucksLight3, LeagueRoomAnimTrampoline
	dw NULL, DoneTileAnimation

TilesetPokeComCenterAnim:
	dw ExpRelayAlternateStatic, AnimateExpRelayStatic
	rept RELAY_STATIC_FRAME_DELAY
		dw NULL, WaitTileAnimation
	endr
	dw ExpRelayOriginalStatic, AnimateExpRelayStatic
	rept RELAY_STATIC_FRAME_DELAY - 1
		dw NULL, WaitTileAnimation
	endr
	dw NULL, DoneTileAnimation

AnimateExpRelayStatic:
	ld a, [wExpRelayStaticActive]
	and a
	ret z
	ldh a, [rVBK]
	push af
	ld a, BANK(vTiles5)
	ldh [rVBK], a
	ld h, d
	ld l, e
	ld de, vTiles5 tile RELAY_STATIC_TILE
	ld bc, LEN_2BPP_TILE
	call CopyBytes
	pop af
	ldh [rVBK], a
	ret

ExpRelayAlternateStatic:
	db $cc, $03, $41, $b0, $8c, $33, $23, $dc
	db $94, $0b, $31, $48, $4c, $81, $61, $84
ExpRelayOriginalStatic:
	INCBIN "gfx/tilesets/pokecom_center.2bpp", ($80 + RELAY_STATIC_TILE) * LEN_2BPP_TILE, LEN_2BPP_TILE

; Elite Four rooms.
INCLUDE "data/tilesets/league_room_anim_tables.asm"

; The Water Club uses Cerulean's pool and ladder tiles. Reserve $07/$08
; for the gym's platform shadows even though the club has no platforms.
TilesetTcgWaterClubAnim:
INCLUDE "data/tilesets/cerulean_gym_anim_table.asm"

TilesetCeruleanCaveAnim:
; Red/Blue's water, which moves every 21 frames and reverses after four steps.
rept 19
	dw NULL, WaitTileAnimation
endr
	dw vTiles2 tile $14, ScrollTileRightLeft
	dw NULL, DoneTileAnimation

DoneTileAnimation:
; Reset the animation command loop.
	xor a
	ldh [hTileAnimFrame], a

WaitTileAnimation:
; Do nothing this frame.
	ret

StandingTileFrame8:
	ld a, [wTileAnimationTimer]
	inc a
	and %111
	ld [wTileAnimationTimer], a
	ret

StandingTileFrameOcean:
; Open sea: count to OCEAN_ANIM_STEPS. Flowers and whirlpools only use the low
; bits.
	ld a, [wTileAnimationTimer]
	inc a
	cp OCEAN_ANIM_STEPS
	jr c, .ok
	xor a
.ok
	ld [wTileAnimationTimer], a
	ret

ScrollTileRightLeft:
; Scroll right for 4 ticks, then left for 4 ticks.
	ld a, [wTileAnimationTimer]
	inc a
	and %111
	ld [wTileAnimationTimer], a
	and %100
	jr nz, ScrollTileLeft
	jr ScrollTileRight

ScrollTileLeft:
	ld h, d
	ld l, e
	ld c, 4
.loop
rept 4
	ld a, [hl]
	rlca
	ld [hli], a
endr
	dec c
	jr nz, .loop
	ret

ScrollTileRight:
	ld h, d
	ld l, e
	ld c, 4
.loop
rept 4
	ld a, [hl]
	rrca
	ld [hli], a
endr
	dec c
	jr nz, .loop
	ret

ScrollTileDown:
	ld h, d
	ld l, e
	ld de, TILE_WIDTH * 2 - 2
	push hl
	add hl, de
	ld d, [hl]
	inc hl
	ld e, [hl]
	pop hl
	ld a, TILE_WIDTH / 2
.loop
	ld b, [hl]
	ld [hl], d
	inc hl
	ld c, [hl]
	ld [hl], e
	inc hl
	ld d, [hl]
	ld [hl], b
	inc hl
	ld e, [hl]
	ld [hl], c
	inc hl
	dec a
	jr nz, .loop
	ret

AnimateSafariFountain:
; AnimateFountain into VRAM bank 1, only in the SAFARI ZONE maps.
	assert GROUP_SAFARI_ZONE == GROUP_SAFARI_ZONE_NORTH
	ld a, [wMapGroup]
	cp GROUP_SAFARI_ZONE
	ret nz
	ld a, [wMapNumber]
	cp MAP_SAFARI_ZONE
	jr z, .animate
	cp MAP_SAFARI_ZONE_NORTH
	ret nz
.animate
	ldh a, [rVBK]
	push af
	ld a, BANK(vTiles5)
	ldh [rVBK], a
	call AnimateFountain
	pop af
	ldh [rVBK], a
	ret

AnimateFountain:
	ld hl, sp+0
	ld b, h
	ld c, l
	ld hl, .frames
	ld a, [wTileAnimationTimer]
	and %111
	add a
	add l
	ld l, a
	jr nc, .okay
	inc h
.okay
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld sp, hl
	ld l, e
	ld h, d
	jp WriteTile

.frames
	dw .frame1
	dw .frame2
	dw .frame3
	dw .frame4
	dw .frame3
	dw .frame4
	dw .frame5
	dw .frame1

.frame1 INCBIN "gfx/tilesets/fountain/1.2bpp"
.frame2 INCBIN "gfx/tilesets/fountain/2.2bpp"
.frame3 INCBIN "gfx/tilesets/fountain/3.2bpp"
.frame4 INCBIN "gfx/tilesets/fountain/4.2bpp"
.frame5 INCBIN "gfx/tilesets/fountain/5.2bpp"

AnimateWaterTile:
; Draw a water tile for the current frame in VRAM tile at de.

; Save sp in bc (see WriteTile).
	ld hl, sp+0
	ld b, h
	ld c, l

	ld a, [wTileAnimationTimer]

; 4 tile graphics, updated every other frame.
	and %110

; 2 x 8 = 16 bytes per tile
	add a
	add a
	add a

	add LOW(WaterTileFrames)
	ld l, a
	ld a, 0
	adc HIGH(WaterTileFrames)
	ld h, a

; The stack now points to the start of the tile for this frame.
	ld sp, hl

	ld l, e
	ld h, d

	jp WriteTile

WaterTileFrames:
	INCBIN "gfx/tilesets/water/water.2bpp"

AnimatePondOrWaterTile:
; Glassy ponds (engine/tilesets/glassy_pond.asm) keep their water still and
; draw the shadows of their banks instead.
	call GlassyPondWaterTrampoline
	ret c
	jr AnimateWaterTile

; TILESET_KANTO's table has no frames to spare, so its pond draws the rain's rings
; instead of what other maps need.
AnimatePondRipplesOrCalmSea:
	call AnimatePondRipplesIfPond
	ret c
	jp OceanWaterAnimTrampoline

AnimatePondRipplesOrFountain:
	call AnimatePondRipplesIfPond
	ret c
	jp AnimateFountain

AnimatePondRipplesIfPond:
; Return carry on a map with a glassy pond. Preserves de.
	push de
	ld de, NULL
	call GlassyPondWaterTrampoline
	pop de
	ret

; These corners use the same tiles as Ilex Forest's trees, but in bank 1 at
; $0a/$0d.
ViridianForestTreeLeft:
	dw vTiles2 tile $0a, ForestTreeLeftFrames
	db 0
ViridianForestTreeRight:
	dw vTiles2 tile $0d, ForestTreeRightFrames
	db 0
ViridianForestTreeLeft2:
	dw vTiles2 tile $0a, ForestTreeLeftFrames
	db 2
ViridianForestTreeRight2:
	dw vTiles2 tile $0d, ForestTreeRightFrames
	db 2

AnimateViridianForestTree:
	ld a, [wMapGroup]
	cp GROUP_VIRIDIAN_FOREST
	ret nz
	ld a, [wMapNumber]
	cp MAP_VIRIDIAN_FOREST
	ret nz
	; de points to destination, frames and alternating phase.
	ld h, d
	ld l, e
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc hl
	ld c, [hl]
	inc hl
	ld b, [hl]
	inc hl
	ldh a, [hCurWeather]
	cp OW_WEATHER_RAIN
	jr z, .rain
	cp OW_WEATHER_THUNDERSTORM
	jr z, .rain
	xor a ; restore the original, still tree when dry
	jr .frame
.rain
	ld a, [wTileAnimationTimer]
	call GetForestTreeFrame
	xor [hl]
.frame
	add a
	add a
	add a ; frame 0/2 -> byte offset 0/16
	add c
	ld l, a
	ld a, 0
	adc b
	ld h, a
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	call .write_tile
	pop af
	ldh [rVBK], a
	ret
.write_tile
	push hl
	ld hl, sp+2
	ld b, h
	ld c, l
	pop hl
	ld sp, hl
	ld h, d
	ld l, e
	jp WriteTile

DoForestTreesSway:
; nz during the Celebi event, or when it rains in Ilex Forest. Preserves bc.
	ld a, [wCelebiEvent]
	bit CELEBIEVENT_FOREST_IS_RESTLESS_F, a
	ret nz
	ldh a, [hCurWeather]
	cp OW_WEATHER_RAIN
	jr z, .rain
	xor a
	ret
.rain
	and a ; nz
	ret

ForestTreeLeftAnimation:
	ld hl, sp+0
	ld b, h
	ld c, l

	call DoForestTreesSway
	jr nz, .asm_fc46c
	ld hl, ForestTreeLeftFrames
	jr .asm_fc47d

.asm_fc46c
	ld a, [wTileAnimationTimer]
	call GetForestTreeFrame
	add a
	add a
	add a
	add LOW(ForestTreeLeftFrames)
	ld l, a
	ld a, 0
	adc HIGH(ForestTreeLeftFrames)
	ld h, a

.asm_fc47d
	ld sp, hl
	ld hl, vTiles2 tile $0c
	jp WriteTile

ForestTreeLeftFrames:
	INCBIN "gfx/tilesets/forest-tree/1.2bpp"
	INCBIN "gfx/tilesets/forest-tree/2.2bpp"

ForestTreeRightFrames:
	INCBIN "gfx/tilesets/forest-tree/3.2bpp"
	INCBIN "gfx/tilesets/forest-tree/4.2bpp"

ForestTreeRightAnimation:
	ld hl, sp+0
	ld b, h
	ld c, l

	call DoForestTreesSway
	jr nz, .asm_fc4d4
	ld hl, ForestTreeRightFrames
	jr .asm_fc4eb

.asm_fc4d4
	ld a, [wTileAnimationTimer]
	call GetForestTreeFrame
	add a
	add a
	add a
	add LOW(ForestTreeLeftFrames)
	ld l, a
	ld a, 0
	adc HIGH(ForestTreeLeftFrames)
	ld h, a
	push bc
	ld bc, ForestTreeRightFrames - ForestTreeLeftFrames
	add hl, bc
	pop bc

.asm_fc4eb
	ld sp, hl
	ld hl, vTiles2 tile $0f
	jp WriteTile

ForestTreeLeftAnimation2:
	ld hl, sp+0
	ld b, h
	ld c, l

	call DoForestTreesSway
	jr nz, .asm_fc502
	ld hl, ForestTreeLeftFrames
	jr .asm_fc515

.asm_fc502
	ld a, [wTileAnimationTimer]
	call GetForestTreeFrame
	xor 2
	add a
	add a
	add a
	add LOW(ForestTreeLeftFrames)
	ld l, a
	ld a, 0
	adc HIGH(ForestTreeLeftFrames)
	ld h, a

.asm_fc515
	ld sp, hl
	ld hl, vTiles2 tile $0c
	jp WriteTile

ForestTreeRightAnimation2:
	ld hl, sp+0
	ld b, h
	ld c, l

	call DoForestTreesSway
	jr nz, .asm_fc52c
	ld hl, ForestTreeRightFrames
	jr .asm_fc545

.asm_fc52c
	ld a, [wTileAnimationTimer]
	call GetForestTreeFrame
	xor 2
	add a
	add a
	add a
	add LOW(ForestTreeLeftFrames)
	ld l, a
	ld a, 0
	adc HIGH(ForestTreeLeftFrames)
	ld h, a
	push bc
	ld bc, ForestTreeRightFrames - ForestTreeLeftFrames
	add hl, bc
	pop bc

.asm_fc545
	ld sp, hl
	ld hl, vTiles2 tile $0f
	jp WriteTile

GetForestTreeFrame:
; Return 0 if a is even, or 2 if odd.
	and a
	jr z, .even
	cp 1
	jr z, .odd
	cp 2
	jr z, .even
	cp 3
	jr z, .odd
	cp 4
	jr z, .even
	cp 5
	jr z, .odd
	cp 6
	jr z, .even
.odd
	ld a, 2
	scf
	ret
.even
	xor a
	ret

AnimateShucksNeonSign:
; Goldenrod's Shuckle sign turns on and off every 128 frames at night.
	ld a, [wMapGroup]
	cp GROUP_GOLDENROD_CITY
	ret nz
	ld a, [wMapNumber]
	cp MAP_GOLDENROD_CITY
	ret nz
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	cp NITE_F
	ret nz ; Shucks only opens at night
; No palette changes on DMG.
	ldh a, [hCGB]
	and a
	ret z
; Leave fades and other non-standard object palettes alone.
	ldh a, [rOBP0]
	cp %11100100
	ret nz
	ld a, [wShuckleSignPalette]
	cp 8
	ret nc ; not on screen
	add a
	add a
	add a
	add (1 << rOBPI_AUTO_INCREMENT) | (1 * PAL_COLOR_SIZE)
	ld b, a
	ld hl, ShucksNeonSignOff
	ldh a, [hVBlankCounter]
	add a ; on for the upper half of each 256-frame cycle
	jr nc, .got_colours
	ld hl, ShucksNeonSignOff + 3 * PAL_COLOR_SIZE ; on
.got_colours
	ld a, b
	ldh [rOBPI], a
rept 3 * PAL_COLOR_SIZE
	ld a, [hli]
	ldh [rOBPD], a
endr
	ret

ShucksNeonSignOff:
INCLUDE "gfx/overworld/shuckle_sign_blink.pal"

AnimateRocketHideoutArrow:
; de = descriptor: VRAM address, still tile, flashing tile
	ld h, d
	ld l, e
	ld a, [hli]
	ld d, [hl]
	ld e, a
	inc hl
	ld a, [wPlayerStruct + OBJECT_ACTION]
	cp OBJECT_ACTION_SPIN
	jr nz, .got_tile
	ldh a, [hVBlankCounter]
	and %1000
	jr z, .got_tile
	ld bc, LEN_2BPP_TILE
	add hl, bc
.got_tile
	ld bc, LEN_2BPP_TILE
	jp CopyBytes

MACRO rocket_hideout_arrow
; tile, frame in rocket_hideout_spinners
	dw vTiles2 tile \1
	INCBIN "gfx/tilesets/rocket_hideout.2bpp", \1 * LEN_2BPP_TILE, LEN_2BPP_TILE
	INCBIN "gfx/tilesets/rocket_hideout_spinners.2bpp", \2 * LEN_2BPP_TILE, LEN_2BPP_TILE
ENDM

RocketHideoutArrow0: rocket_hideout_arrow $20, 0
RocketHideoutArrow1: rocket_hideout_arrow $21, 1
RocketHideoutArrow2: rocket_hideout_arrow $30, 2
RocketHideoutArrow3: rocket_hideout_arrow $31, 3

AnimateGameCornerMarquee:
; Chase lights on the Game Corner signs, in tile $6e.

; Save sp in bc (see WriteTile).
	ld hl, sp+0
	ld b, h
	ld c, l

	ld a, [wTileAnimationTimer]
	and %10 ; frame 0 or 1, alternating every other step
	add a
	add a
	add a ; 0 or 1 tiles
	ld e, a
	ld d, 0
	ld hl, GameCornerMarqueeFrames
	add hl, de
	ld sp, hl

	ld hl, vTiles2 tile $6e

	jp WriteTile

GameCornerMarqueeFrames:
	INCBIN "gfx/tilesets/game_corner_marquee/1.2bpp"
	INCBIN "gfx/tilesets/game_corner_marquee/2.2bpp"

AnimateFlowerTile:
; No parameters: sways the overworld flower in tile $03.
	ld de, vTiles2 tile $03
	; fallthrough

AnimateFlowerTileAt:
; Parameter: de = destination tile (for tilesets that keep the flower elsewhere).

; Save sp in bc (see WriteTile).
	ld hl, sp+0
	ld b, h
	ld c, l

; Alternate tile graphic every other frame
	ld a, [wTileAnimationTimer]
	and %10

; CGB has different color mappings for flowers.
	ld h, a
	ldh a, [hCGB]
	and 1
	add h

	swap a
	add LOW(FlowerTileFrames)
	ld l, a
	ld a, 0
	adc HIGH(FlowerTileFrames)
	ld h, a
	ld sp, hl

	ld h, d
	ld l, e

	jp WriteTile

FlowerTileFrames:
	INCBIN "gfx/tilesets/flower/dmg_1.2bpp"
	INCBIN "gfx/tilesets/flower/cgb_1.2bpp"
	INCBIN "gfx/tilesets/flower/dmg_2.2bpp"
	INCBIN "gfx/tilesets/flower/cgb_2.2bpp"

LavaBubbleAnim1:
; Splash in the bottom-right corner of the fountain.
	ld hl, sp+0
	ld b, h
	ld c, l
	ld a, [wTileAnimationTimer]
	and %110
	srl a
	inc a
	inc a
	and %011
	swap a
	ld e, a
	ld d, 0
	ld hl, LavaBubbleFrames
	add hl, de
	ld sp, hl
	ld hl, vTiles2 tile $5b
	jp WriteTile

LavaBubbleAnim2:
; Splash in the top-left corner of the fountain.
	ld hl, sp+0
	ld b, h
	ld c, l
	ld a, [wTileAnimationTimer]
	and %110
	add a
	add a
	add a
	ld e, a
	ld d, 0
	ld hl, LavaBubbleFrames
	add hl, de
	ld sp, hl
	ld hl, vTiles2 tile $38
	jp WriteTile

LavaBubbleFrames:
	INCBIN "gfx/tilesets/lava/1.2bpp"
	INCBIN "gfx/tilesets/lava/2.2bpp"
	INCBIN "gfx/tilesets/lava/3.2bpp"
	INCBIN "gfx/tilesets/lava/4.2bpp"
	INCBIN "gfx/tilesets/lava/calm.2bpp" ; frame 4: still lava (AnimateDragonLava only)

AnimateCaveLavaTile:
; Animate cave tile $41 with the existing lava frames.
	xor a
	jr AnimateCaveLavaTileWithPhase

AnimateCaveLavaTileOffset:
; Run cave tile $42 on a slower offset cycle for uneven bubbling.
	ld a, 1

AnimateCaveLavaTileWithPhase:
	ld [wTileAnimBuffer + 2], a
	ld a, e
	ld [wTileAnimBuffer], a
	ld a, d
	ld [wTileAnimBuffer + 1], a
	ld hl, sp+0
	ld b, h
	ld c, l
	ldh a, [hVBlankCounter]
	ld e, a
	ld a, [wTileAnimBuffer + 2]
	and a
	ld a, e
	jr nz, .offset
	and %11000
	add a
	jr .got_frame

.offset
	and %110000
	add $10
	and %110000

.got_frame
	ld e, a
	ld d, 0
	ld hl, LavaBubbleFrames
	add hl, de
	ld sp, hl
	ld a, [wTileAnimBuffer]
	ld l, a
	ld a, [wTileAnimBuffer + 1]
	ld h, a
	jp WriteTile

AnimateCandleFlames:
; Copy one of three flame shapes to de, with a new step every 16 VBlanks.
	ldh a, [hVBlankCounter]
	swap a ; / 16
	and %111
	ld hl, .flicker
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	swap a
	add a ; * 2 tiles
	ld hl, CandleFlameFrames
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld c, 2 tiles
.copy
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .copy
	ret

.flicker
	db 0, 0, 1, 0, 0, 2, 0, 1

CandleFlameFrames:
	INCBIN "gfx/tilesets/ecruteak_gym_flame.2bpp"

AnimateDragonLava0:
	xor a
	jr AnimateDragonLava
AnimateDragonLava1:
	ld a, 1
	jr AnimateDragonLava
AnimateDragonLava2:
	ld a, 2
	jr AnimateDragonLava
AnimateDragonLava3:
	ld a, 3
	jr AnimateDragonLava
AnimateDragonLava4:
	ld a, 4
	jr AnimateDragonLava
AnimateDragonLava5:
	ld a, 5
	jr AnimateDragonLava
AnimateDragonLava6:
	ld a, 6
	jr AnimateDragonLava
AnimateDragonLava7:
	ld a, 7
	; fallthrough

AnimateDragonLava:
; a = slot, de = tile. Each slot plays its own 16-step pattern, one step every
; 16 VBlanks.
	ld [wTileAnimBuffer + 2], a
	ld a, e
	ld [wTileAnimBuffer], a
	ld a, d
	ld [wTileAnimBuffer + 1], a
	ld hl, sp+0
	ld b, h
	ld c, l
	ldh a, [hVBlankCounter]
	swap a
	and $f ; step 0-15
	ld e, a
	ld a, [wTileAnimBuffer + 2]
	swap a ; slot * 16
	add e
	ld e, a
	ld d, 0
	ld hl, DragonLavaPatterns
	add hl, de
	ld a, [hl]
	swap a ; * 16 bytes per frame
	ld e, a
	ld d, 0
	ld hl, LavaBubbleFrames
	add hl, de
	ld sp, hl
	ld a, [wTileAnimBuffer]
	ld l, a
	ld a, [wTileAnimBuffer + 1]
	ld h, a
	jp WriteTile

DragonLavaPatterns:
; Frame per step: 3 bump, 0 swelling, 1 popping, 2 settling, 4 still.
	db 3, 0, 1, 2, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4 ; slot 0
	db 4, 4, 4, 4, 4, 4, 4, 3, 0, 1, 2, 4, 4, 4, 4, 4 ; slot 1
	db 4, 4, 4, 3, 2, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4 ; slot 2 (just a ripple)
	db 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 3, 0, 1, 2, 4 ; slot 3
	db 4, 4, 4, 4, 4, 3, 0, 1, 2, 4, 4, 4, 4, 4, 4, 4 ; slot 4
	db 1, 2, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 3, 0 ; slot 5
	db 4, 4, 4, 4, 4, 4, 4, 4, 4, 3, 2, 4, 4, 4, 4, 4 ; slot 6 (just a ripple)
	db 4, 3, 0, 1, 2, 4, 4, 4, 4, 4, 4, 4, 3, 0, 1, 2 ; slot 7 (bubbles twice)

AnimateCinnabarLava0:
	xor a
	jr AnimateCinnabarLava
AnimateCinnabarLava1:
	ld a, 1
	jr AnimateCinnabarLava
AnimateCinnabarLava2:
	ld a, 2
	jr AnimateCinnabarLava
AnimateCinnabarLava3:
	ld a, 3
	jr AnimateCinnabarLava
AnimateCinnabarLava4:
	ld a, 4
	jr AnimateCinnabarLava
AnimateCinnabarLava5:
	ld a, 5
	jr AnimateCinnabarLava
AnimateCinnabarLava6:
	ld a, 6
	jr AnimateCinnabarLava
AnimateCinnabarLava7:
	ld a, 7
	; fallthrough

AnimateCinnabarLava:
; Like AnimateDragonLava, but with smaller and slower bubbles.
	ld [wTileAnimBuffer + 2], a
	ld a, e
	ld [wTileAnimBuffer], a
	ld a, d
	ld [wTileAnimBuffer + 1], a
	ld hl, sp+0
	ld b, h
	ld c, l
	ldh a, [hVBlankCounter]
	swap a
	and $f ; step 0-15
	ld e, a
	ld a, [wTileAnimBuffer + 2]
	swap a ; slot * 16
	add e
	ld e, a
	ld d, 0
	ld hl, CinnabarLavaPatterns
	add hl, de
	ld a, [hl]
	swap a ; * 16 bytes per frame
	ld e, a
	ld d, 0
	ld hl, CinnabarLavaFrames
	add hl, de
	ld sp, hl
	ld a, [wTileAnimBuffer]
	ld l, a
	ld a, [wTileAnimBuffer + 1]
	ld h, a
	jp WriteTile

CinnabarLavaPatterns:
; Frame per step: 0 still, 1 speck, 2 bead, 3 full bubble, 4 popping.
	db 0, 0, 1, 1, 2, 2, 3, 3, 4, 0, 0, 0, 0, 0, 0, 0 ; slot 0
	db 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 0 ; slot 1
	db 3, 3, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 2, 2 ; slot 2
	db 0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 0, 0, 0, 0, 0 ; slot 3
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 2, 4, 0 ; slot 4 (never gets big)
	db 0, 0, 0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 0, 0, 0 ; slot 5
	db 2, 2, 3, 3, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1 ; slot 6
	db 0, 0, 0, 1, 1, 2, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0 ; slot 7 (never gets big)

CinnabarLavaFrames:
	INCBIN "gfx/tilesets/lava/calm.2bpp"
	INCBIN "gfx/tilesets/lava/small1.2bpp"
	INCBIN "gfx/tilesets/lava/small2.2bpp"
	INCBIN "gfx/tilesets/lava/small3.2bpp"
	INCBIN "gfx/tilesets/lava/small4.2bpp"

AnimateTowerPillarTile:
; Read from struct at de:
; 	Destination (VRAM)
;	Address of the first tile in the frame array

	ld hl, sp+0
	ld b, h
	ld c, l

	ld a, [wTileAnimationTimer]
	and %111

; Get frame index a
	ld hl, .frames
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld a, [hl]

; Destination
	ld l, e
	ld h, d
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc hl

; Add the frame index to the starting address
	add [hl]
	inc hl
	ld h, [hl]
	ld l, a
	ld a, 0
	adc h
	ld h, a

	ld sp, hl
	ld l, e
	ld h, d
	jr WriteTile

.frames
	db $00, $10, $20, $30, $40, $30, $20, $10

StandingTileFrame:
	ld hl, wTileAnimationTimer
	inc [hl]
	ret

AnimateWhirlpoolTile:
; Update whirlpool tile using struct at de.

; Struct:
; 	VRAM address
;	Address of the first tile

; Only does one of 4 tiles at a time.

; Save sp in bc (see WriteTile).
	ld hl, sp+0
	ld b, h
	ld c, l

; de = VRAM address
	ld l, e
	ld h, d
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc hl
; Tile address is now at hl.

; Get the tile for this frame.
	ld a, [wTileAnimationTimer]
	and %11 ; 4 frames x2
	swap a  ; * 16 bytes per tile

	add [hl]
	inc hl
	ld h, [hl]
	ld l, a
	ld a, 0
	adc h
	ld h, a

; The stack now points to the desired frame.
	ld sp, hl

	ld l, e
	ld h, d

	jr WriteTile

WriteTileFromBuffer:
; Write tiledata at wTileAnimBuffer to de.
; wTileAnimBuffer is loaded to sp for WriteTile.

	ld hl, sp+0
	ld b, h
	ld c, l

	ld hl, wTileAnimBuffer
	ld sp, hl

	ld h, d
	ld l, e
	jr WriteTile

WriteTileToBuffer:
; Write tiledata de to wTileAnimBuffer.
; de is loaded to sp for WriteTile.

	ld hl, sp+0
	ld b, h
	ld c, l

	ld h, d
	ld l, e
	ld sp, hl

	ld hl, wTileAnimBuffer

	; fallthrough

WriteTile:
; Write one 8x8 tile ($10 bytes) from sp to hl.

; Warning: sp is saved in bc so we can abuse pop.
; sp is restored to address bc. Save sp in bc before calling.

	pop de
	ld [hl], e
	inc hl
	ld [hl], d

rept 7
	pop de
	inc hl
	ld [hl], e
	inc hl
	ld [hl], d
endr

; restore sp
	ld h, b
	ld l, c
	ld sp, hl
	ret

; Animation frames per color step. Higher is slower.
DEF SILENT_CRYPT_PULSE_TICKS EQU 3

DEF SILENT_CRYPT_PULSE_PAL EQU PAL_BG_YELLOW

AnimateSilentCryptLights:
; Cycle the lamp palette's color 0 through its colors 0-1-2-1, only in Silent
; Crypt.
	ld a, [wMapGroup]
	cp GROUP_SILENT_CRYPT
	ret nz
	ld a, [wMapNumber]
	cp MAP_SILENT_CRYPT
	ret nz

; No palette changes on DMG.
	ldh a, [hCGB]
	and a
	ret z

; We don't want to mess with non-standard palettes.
	ldh a, [rBGP]
	cp %11100100
	ret nz

; Run our own timer rather than wTileAnimationTimer, so the step rate isn't
; locked to a power of two.
	ld hl, wSilentCryptPulseTimer
	ld a, [hl]
	inc a
	cp SILENT_CRYPT_PULSE_TICKS * 4
	jr c, .store
	xor a
.store
	ld [hl], a

; Ready for BGPD input...
	ld a, (1 << rBGPI_AUTO_INCREMENT) palette SILENT_CRYPT_PULSE_PAL
	ldh [rBGPI], a

	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a

; Update colour 0 in order 0 1 2 1
	ld a, [wSilentCryptPulseTimer]
	cp SILENT_CRYPT_PULSE_TICKS
	jr c, .color0
	cp SILENT_CRYPT_PULSE_TICKS * 2
	jr c, .color1
	cp SILENT_CRYPT_PULSE_TICKS * 3
	jr c, .color2

.color1
	ld hl, wBGPals1 palette SILENT_CRYPT_PULSE_PAL color 1
	jr .load

.color0
	ld hl, wBGPals1 palette SILENT_CRYPT_PULSE_PAL color 0
	jr .load

.color2
	ld hl, wBGPals1 palette SILENT_CRYPT_PULSE_PAL color 2

.load
	ld a, [hli]
	ldh [rBGPD], a
	ld a, [hli]
	ldh [rBGPD], a

	pop af
	ldh [rSVBK], a
	ret

FlickeringCaveEntrancePalette:
; No palette changes on DMG.
	ldh a, [hCGB]
	and a
	ret z
; We don't want to mess with non-standard palettes.
	ldh a, [rBGP]
	cp %11100100
	ret nz
; We only want to be here if we're in a dark cave.
	ld a, [wTimeOfDayPalset]
	cp DARKNESS_PALSET ; 3,3,3,3
	ret nz

	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
; Ready for BGPD input...
	ld a, (1 << rBGPI_AUTO_INCREMENT) palette PAL_BG_YELLOW
	ldh [rBGPI], a
	ldh a, [hVBlankCounter]
	and %10
	jr nz, .bit1set
	ld hl, wBGPals1 palette PAL_BG_YELLOW
	jr .okay

.bit1set
	ld hl, wBGPals1 palette PAL_BG_YELLOW color 1

.okay
	ld a, [hli]
	ldh [rBGPD], a
	ld a, [hli]
	ldh [rBGPD], a

	pop af
	ldh [rSVBK], a
	ret

TowerPillarTilePointer1:  dw vTiles2 tile $2d, TowerPillarTile1
TowerPillarTilePointer2:  dw vTiles2 tile $2f, TowerPillarTile2
TowerPillarTilePointer3:  dw vTiles2 tile $3d, TowerPillarTile3
TowerPillarTilePointer4:  dw vTiles2 tile $3f, TowerPillarTile4
TowerPillarTilePointer5:  dw vTiles2 tile $3c, TowerPillarTile5
TowerPillarTilePointer6:  dw vTiles2 tile $2c, TowerPillarTile6
TowerPillarTilePointer7:  dw vTiles2 tile $4d, TowerPillarTile7
TowerPillarTilePointer8:  dw vTiles2 tile $4f, TowerPillarTile8
TowerPillarTilePointer9:  dw vTiles2 tile $5d, TowerPillarTile9
TowerPillarTilePointer10: dw vTiles2 tile $5f, TowerPillarTile10

TowerPillarTile1:  INCBIN "gfx/tilesets/tower-pillar/1.2bpp"
TowerPillarTile2:  INCBIN "gfx/tilesets/tower-pillar/2.2bpp"
TowerPillarTile3:  INCBIN "gfx/tilesets/tower-pillar/3.2bpp"
TowerPillarTile4:  INCBIN "gfx/tilesets/tower-pillar/4.2bpp"
TowerPillarTile5:  INCBIN "gfx/tilesets/tower-pillar/5.2bpp"
TowerPillarTile6:  INCBIN "gfx/tilesets/tower-pillar/6.2bpp"
TowerPillarTile7:  INCBIN "gfx/tilesets/tower-pillar/7.2bpp"
TowerPillarTile8:  INCBIN "gfx/tilesets/tower-pillar/8.2bpp"
TowerPillarTile9:  INCBIN "gfx/tilesets/tower-pillar/9.2bpp"
TowerPillarTile10: INCBIN "gfx/tilesets/tower-pillar/10.2bpp"

WhirlpoolFrames1: dw vTiles2 tile $32, WhirlpoolTiles1
WhirlpoolFrames2: dw vTiles2 tile $33, WhirlpoolTiles2
WhirlpoolFrames3: dw vTiles2 tile $42, WhirlpoolTiles3
WhirlpoolFrames4: dw vTiles2 tile $43, WhirlpoolTiles4

WhirlpoolTiles1: INCBIN "gfx/tilesets/whirlpool/1.2bpp"
WhirlpoolTiles2: INCBIN "gfx/tilesets/whirlpool/2.2bpp"
WhirlpoolTiles3: INCBIN "gfx/tilesets/whirlpool/3.2bpp"
WhirlpoolTiles4: INCBIN "gfx/tilesets/whirlpool/4.2bpp"
