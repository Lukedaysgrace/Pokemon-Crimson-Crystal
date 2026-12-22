
HandleNewMap:
	call ClearUnusedMapBuffer
	call ResetMapBufferEventFlags
	call ResetFlashIfOutOfCave
	call GetCurrentMapSceneID
	call ResetBikeFlags
	call ResetMapLockedIDs
	ld a, MAPCALLBACK_NEWMAP
	call RunMapCallback
InitCommandQueue:
	farcall ClearCmdQueue
	ld a, MAPCALLBACK_CMDQUEUE
	call RunMapCallback
	call GetMapTimeOfDay
	ld [wMapTimeOfDay], a
	ret

ResetMapLockedIDs:
	ld e, NUM_MAP_LOCKED_MON_IDS
.mon_loop
	ld a, LOCKED_MON_ID_MAP_1 - 1
	add a, e
	ld l, a
	xor a
	call LockPokemonID
	dec e
	jr nz, .mon_loop
	ret

EnterMapConnection:
; Return carry if a connection has been entered.
	call GetConnectionGraphicsID
	ld [wConnectionSourceTileset], a
	call ResolveSavedScreenBorder
	ld a, [wPlayerStepDirection]
	and a ; DOWN
	jp z, .south
	cp UP
	jp z, .north
	cp LEFT
	jp z, .west
	cp RIGHT
	jp z, .east
	ret

.west
	ld a, [wWestConnectedMapGroup]
	ld [wMapGroup], a
	ld a, [wWestConnectedMapNumber]
	ld [wMapNumber], a
	ld a, [wWestConnectionStripXOffset]
	ld [wXCoord], a
	ld a, [wWestConnectionStripYOffset]
	ld hl, wYCoord
	add [hl]
	ld [hl], a
	ld c, a
	ld hl, wWestConnectionWindow
	ld a, [hli]
	ld h, [hl]
	ld l, a
	srl c
	jr z, .skip_to_load
	ld a, [wWestConnectedMapWidth]
	add 6
	ld e, a
	ld d, 0

.loop
	add hl, de
	dec c
	jr nz, .loop

.skip_to_load
	ld a, l
	ld [wOverworldMapAnchor], a
	ld a, h
	ld [wOverworldMapAnchor + 1], a
	jp .done

.east
	ld a, [wEastConnectedMapGroup]
	ld [wMapGroup], a
	ld a, [wEastConnectedMapNumber]
	ld [wMapNumber], a
	ld a, [wEastConnectionStripXOffset]
	ld [wXCoord], a
	ld a, [wEastConnectionStripYOffset]
	ld hl, wYCoord
	add [hl]
	ld [hl], a
	ld c, a
	ld hl, wEastConnectionWindow
	ld a, [hli]
	ld h, [hl]
	ld l, a
	srl c
	jr z, .skip_to_load2
	ld a, [wEastConnectedMapWidth]
	add 6
	ld e, a
	ld d, 0

.loop2
	add hl, de
	dec c
	jr nz, .loop2

.skip_to_load2
	ld a, l
	ld [wOverworldMapAnchor], a
	ld a, h
	ld [wOverworldMapAnchor + 1], a
	jp .done

.north
	ld a, [wNorthConnectedMapGroup]
	ld [wMapGroup], a
	ld a, [wNorthConnectedMapNumber]
	ld [wMapNumber], a
	ld a, [wNorthConnectionStripYOffset]
	ld [wYCoord], a
	ld a, [wNorthConnectionStripXOffset]
	ld hl, wXCoord
	add [hl]
	ld [hl], a
	ld c, a
	ld hl, wNorthConnectionWindow
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld b, 0
	srl c
	add hl, bc
	ld a, l
	ld [wOverworldMapAnchor], a
	ld a, h
	ld [wOverworldMapAnchor + 1], a
	jp .done

.south
	ld a, [wSouthConnectedMapGroup]
	ld [wMapGroup], a
	ld a, [wSouthConnectedMapNumber]
	ld [wMapNumber], a
	ld a, [wSouthConnectionStripYOffset]
	ld [wYCoord], a
	ld a, [wSouthConnectionStripXOffset]
	ld hl, wXCoord
	add [hl]
	ld [hl], a
	ld c, a
	ld hl, wSouthConnectionWindow
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld b, 0
	srl c
	add hl, bc
	ld a, l
	ld [wOverworldMapAnchor], a
	ld a, h
	ld [wOverworldMapAnchor + 1], a
.done
	scf
	ret

LoadWarpData:
	call .SaveDigWarp
	call .SetSpawn
	ld a, [wNextWarp]
	ld [wWarpNumber], a
	ld a, [wNextMapGroup]
	ld [wMapGroup], a
	ld a, [wNextMapNumber]
	ld [wMapNumber], a
	ret

.SaveDigWarp:
	call GetMapEnvironment
	call CheckOutdoorMap
	ret nz
	ld a, [wNextMapGroup]
	ld b, a
	ld a, [wNextMapNumber]
	ld c, a
	call GetAnyMapEnvironment
	call CheckIndoorMap
	ret nz

; MOUNT_MOON_SQUARE and TIN_TOWER_ROOF are outdoor maps within indoor maps.
; Dig and Escape Rope should not take you to them.
	ld a, [wPrevMapGroup]
	cp GROUP_MOUNT_MOON_SQUARE ; aka GROUP_TIN_TOWER_ROOF
	jr nz, .not_mt_moon_or_tin_tower
	ld a, [wPrevMapNumber]
	cp MAP_MOUNT_MOON_SQUARE
	ret z
	cp MAP_TIN_TOWER_ROOF
	ret z
.not_mt_moon_or_tin_tower

	ld a, [wPrevWarp]
	ld [wDigWarpNumber], a
	ld a, [wPrevMapGroup]
	ld [wDigMapGroup], a
	ld a, [wPrevMapNumber]
	ld [wDigMapNumber], a
	ret

.SetSpawn:
	call GetMapEnvironment
	call CheckOutdoorMap
	ret nz
	ld a, [wNextMapGroup]
	ld b, a
	ld a, [wNextMapNumber]
	ld c, a
	call GetAnyMapEnvironment
	call CheckIndoorMap
	ret nz
	ld a, [wNextMapGroup]
	ld b, a
	ld a, [wNextMapNumber]
	ld c, a

; Respawn in Pokémon Centers.
	call GetAnyMapTileset
	ld a, c
	cp TILESET_POKECENTER
	jr z, .pokecenter_pokecom
	cp TILESET_POKECOM_CENTER
	jr z, .pokecenter_pokecom
	ret
.pokecenter_pokecom

	ld a, [wPrevMapGroup]
	ld [wLastSpawnMapGroup], a
	ld a, [wPrevMapNumber]
	ld [wLastSpawnMapNumber], a
	ret

LoadMapTimeOfDay:
	ld hl, wVramState
	res 6, [hl]
	res VRAMSTATE_SPEECH_TEXTBOX_F, [hl]
	res VRAMSTATE_TEXTBOX_DRAWN_F, [hl]
	ld a, $1
	ld [wSpriteUpdatesEnabled], a
	farcall ReplaceTimeOfDayPals
	farcall UpdateTimeOfDayPal
	farcall RefreshGoldenrodStreetlightTiles
	call OverworldTextModeSwitch
	call .ClearBGMap
	call .PushAttrMap
	ret

.ClearBGMap:
	ld a, HIGH(vBGMap0)
	ld [wBGMapAnchor + 1], a
	xor a ; LOW(vBGMap0)
	ld [wBGMapAnchor], a
	ldh [hSCY], a
	ldh [hSCX], a
	farcall ApplyBGMapAnchorToObjects

	ldh a, [rVBK]
	push af
	ld a, $1
	ldh [rVBK], a

	xor a
	ld bc, vBGMap1 - vBGMap0
	hlbgcoord 0, 0
	call ByteFill

	pop af
	ldh [rVBK], a

	ld a, "■"
	ld bc, vBGMap1 - vBGMap0
	hlbgcoord 0, 0
	call ByteFill
	ret

.PushAttrMap:
	decoord 0, 0
	call .copy
	ldh a, [hCGB]
	and a
	ret z

	decoord 0, 0, wAttrMap
	ld a, $1
	ldh [rVBK], a
.copy
	hlbgcoord 0, 0
	ld c, SCREEN_WIDTH
	ld b, SCREEN_HEIGHT
.row
	push bc
.column
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .column
	ld bc, BG_MAP_WIDTH - SCREEN_WIDTH
	add hl, bc
	pop bc
	dec b
	jr nz, .row
	ld a, $0
	ldh [rVBK], a
	ret

ReapplyConnectionTileChanges:
; MAPCALLBACK_TILES already ran in map_load_blocks, but SaveScreen then pasted
; the previous screen over any of its changes in view (an open trash can, the
; Mahogany snowman, Route 19's rocks). Run it again; if that alters anything
; on screen, redraw the screen from the blocks so buffer and VRAM agree.
	call BufferScreen
	ld a, MAPCALLBACK_TILES
	call RunMapCallback
	ld hl, wOverworldMapAnchor
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wScreenSave
	ld a, [wMapWidth]
	add 6
	ld c, a
	ld b, SCREEN_META_HEIGHT
.row
	push hl
	push bc
	ld c, SCREEN_META_WIDTH
.col
	ld a, [de]
	inc de
	cp [hl]
	inc hl
	jr nz, .changed
	dec c
	jr nz, .col
	pop bc
	pop hl
	push bc
	ld b, 0
	add hl, bc
	pop bc
	dec b
	jr nz, .row
	ret

.changed
	pop bc
	pop hl
	call BufferScreen
	xor a
	ldh [hBGMapMode], a
	call OverworldTextModeSwitch
	farcall ReloadMapPart
	ret

ResolveSavedScreenBorder:
; Block 0 in the map buffer means "this map's border block". SaveScreen copies
; the old screen into the next map, where a 0 would mean that map's border
; instead: the screen kept showing the old border (Route 46's trees) while the
; new buffer said otherwise, so it popped once the area scrolled out and back.
; Pin the old map's real border block into the saved screen first.
	ld a, [wMapBorderBlock]
	and a
	ret z
	ld b, a
	ld hl, wScreenSave
	ld c, SCREEN_META_WIDTH * SCREEN_META_HEIGHT
.loop
	ld a, [hl]
	and a
	jr nz, .next
	ld [hl], b
.next
	inc hl
	dec c
	jr nz, .loop
	ret

DEF CONNECTION_GFX_ROOF_F EQU 6
DEF CONNECTION_GFX_TILESET_MASK EQU %11111000

; Cross-tileset connections fade through white (see LoadConnectionGraphics).
DEF CONNECTION_FADE_OUT_FRAMES EQU 6
DEF CONNECTION_FADE_IN_FRAMES EQU 8
DEF CONNECTION_FADE_IN_PENDING EQU $fe

LoadConnectionGraphics:
; The seamless path reuses the previous screen and expects its tileset in VRAM.
; If the graphics changed, decode a fresh viewport before showing the new map.
	call GetConnectionGraphicsID
	ld hl, wConnectionSourceTileset
	ld b, [hl] ; LoadTileset clears it but preserves bc
	cp b
	push af
	call LoadTileset
	pop af
	jr z, .seamless
	; Same tileset, different map-group roof: both IDs carry the roof flag
	; and the same tileset bits. Swap the nine roof tiles with the LCD on
	; instead of blanking the screen for a full reload.
	ld c, a
	cp -1
	jr z, .reload
	ld a, b
	cp -1
	jr z, .reload
	and c
	bit CONNECTION_GFX_ROOF_F, a
	jr z, .reload
	ld a, b
	xor c
	and CONNECTION_GFX_TILESET_MASK
	jr nz, .reload
	call .seamless
	farcall LoadMapGroupRoofLCDOn
	ret

.seamless
	call SaveScreen
	farcall OceanMapBlocks
	call ReapplyConnectionTileChanges
	; Route 34 shares Goldenrod's tileset but loads the stock light-pool
	; tiles, which are the lit night art. Swap in the current pool tiles.
	farcall RefreshGoldenrodStreetlightTiles
	ret

.reload
	; A different tileset (e.g. Route 45 -> Blackthorn) needs the screen off to
	; swap its graphics. Instead of cutting straight to white and back, fade
	; the old map out to white first, so the screen-off frames are invisible,
	; and fade the new map in once its palettes are ready
	; (FollowerMapSetupKeepPalettes, via CONNECTION_FADE_IN_PENDING).
	ldh a, [hCGB]
	and a
	jr z, .faded_out
	ld c, CONNECTION_FADE_OUT_FRAMES
	call FadeToWhitePals
.faded_out
	farcall OceanMapBlocks
	call GetCoordOfUpperLeftCorner
	farcall _DecompressTilesetGFX
	xor a
	ldh [hBGMapMode], a
	ldh [hBGMapUpdate], a
	call DisableLCD
	farcall _StartSoundKeepalive
	farcall _CopyTilesetGFX
	call LoadMapTimeOfDay
	xor a
	ldh [rSCX], a
	ldh [rSCY], a
	call BufferScreen
	farcall _StopSoundKeepalive
	ldh a, [hCGB]
	and a
	jp z, EnableLCD
	; LoadMapTimeOfDay rebuilt the active palettes in full color. Keep the
	; screen white until the fade-in. LoadTileset already cleared
	; wConnectionSourceTileset, so it is free to carry the fade-in request
	; (never a real graphics ID: those are below $80 or -1).
	call ConnectionWhitePals
	ld a, CONNECTION_FADE_IN_PENDING
	ld [wConnectionSourceTileset], a
	jp EnableLCD

ConnectionWhitePals::
; Paint the active palettes (wBGPals2/wOBPals2) white and request the upload.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals2)
	ldh [rSVBK], a
	ld hl, wBGPals2
	ld b, 2 * 8 palettes / 2 ; BG + OBJ, one color per iteration
.white
	ld a, LOW(PALRGB_WHITE)
	ld [hli], a
	ld a, HIGH(PALRGB_WHITE)
	ld [hli], a
	dec b
	jr nz, .white
	pop af
	ldh [rSVBK], a
	ld a, 1
	ldh [hCGBPalUpdate], a
	ret

GetConnectionGraphicsID:
; Return an ID that differs whenever two maps need different VRAM graphics.
; Route 42 replaces tiles in the base Johto graphics when the map loads (-1).
; Roof tilesets also swap in their map group's roof (see _CopyTilesetGFX):
; those return 1, tileset bit, roof index (01ttt rrr), above every plain
; tileset ID. A group without a roof keeps the plain tileset ID.
	assert TILESET_FUCHSIA_GYM < 1 << CONNECTION_GFX_ROOF_F ; those above are for indoor maps, without connections
	assert TILESET_JOHTO < 8 && TILESET_JOHTO_MODERN < 8 && TILESET_BATTLE_TOWER_OUTSIDE < 8
	farcall CheckRoute42TilesetVariant
	ld a, -1
	ret z
	ld a, [wMapTileset]
	cp TILESET_JOHTO
	jr z, .roof
	cp TILESET_JOHTO_MODERN
	jr z, .roof
	cp TILESET_BATTLE_TOWER_OUTSIDE
	ret nz
.roof
	push de
	push bc
	farcall GetMapGroupRoof
	pop bc
	pop de
	cp -1
	jr z, .no_roof
	push bc
	ld c, a
	ld a, [wMapTileset]
	add a
	add a
	add a
	or c
	or 1 << CONNECTION_GFX_ROOF_F
	pop bc
	ret

.no_roof
	ld a, [wMapTileset]
	ret

LoadGraphics:
	; The screen is off here, so no map-name sign can be showing. Clear its
	; timer so the bank-0 sprite facing copies below are not deferred.
	xor a
	ld [wLandmarkSignTimer], a
	call LoadTileset
	call LoadTilesetGFX ; (also seeds the open sea's tiles)
	xor a
	ldh [hMapAnims], a
	xor a
	ldh [hTileAnimFrame], a
	farcall RefreshSprites
	call LoadFontsExtra
	farcall LoadOverworldFont
	; The textbox frame ($ba-$c4) and map-name font ($dc-$ff) just overwrote
	; the step frames of any walker in VRAM bank 0. CloseText puts them back
	; after a textbox, but nothing did after a warp, battle or Continue, so
	; those NPCs walked around with textbox borders for legs.
	farcall ReloadBank0SpriteFacings
	ret

LoadMapPalettes:
	ld b, SCGB_MAPPALS
	jp GetSGBLayout

RefreshMapSprites:
	call ClearSprites
	farcall ReturnFromMapSetupScript
	call GetMovementPermissions
	farcall RefreshPlayerSprite
	farcall CheckReplacePlayerSprite
	ld hl, wPlayerSpriteSetupFlags
	bit PLAYERSPRITESETUP_SKIP_RELOAD_GFX_F, [hl]
	jr nz, .skip
	ld hl, wVramState
	set 0, [hl]
	call SafeUpdateSprites
.skip
	ld a, [wPlayerSpriteSetupFlags]
	and %00011100
	ld [wPlayerSpriteSetupFlags], a
	ret

CheckMovingOffEdgeOfMap::
	ld a, [wPlayerStepDirection]
	cp STANDING
	ret z
	and a ; DOWN
	jr z, .down
	cp UP
	jr z, .up
	cp LEFT
	jr z, .left
	cp RIGHT
	jr z, .right
	and a
	ret

.down
	ld a, [wPlayerStandingMapY]
	sub 4
	ld b, a
	ld a, [wMapHeight]
	add a
	cp b
	jr z, .ok
	and a
	ret

.up
	ld a, [wPlayerStandingMapY]
	sub 4
	cp -1
	jr z, .ok
	and a
	ret

.left
	ld a, [wPlayerStandingMapX]
	sub 4
	cp -1
	jr z, .ok
	and a
	ret

.right
	ld a, [wPlayerStandingMapX]
	sub 4
	ld b, a
	ld a, [wMapWidth]
	add a
	cp b
	jr z, .ok
	and a
	ret

.ok
	scf
	ret

GetCoordOfUpperLeftCorner::
	ld hl, wOverworldMapBlocks
	ld a, [wXCoord]
	bit 0, a
	jr nz, .increment_then_halve1
	srl a
	add $1
	jr .resume

.increment_then_halve1
	add $1
	srl a

.resume
	ld c, a
	ld b, $0
	add hl, bc
	ld a, [wMapWidth]
	add $6
	ld c, a
	ld b, $0
	ld a, [wYCoord]
	bit 0, a
	jr nz, .increment_then_halve2
	srl a
	add $1
	jr .resume2

.increment_then_halve2
	add $1
	srl a

.resume2
	call AddNTimes
	ld a, l
	ld [wOverworldMapAnchor], a
	ld a, h
	ld [wOverworldMapAnchor + 1], a
	ld a, [wYCoord]
	and $1
	ld [wMetatileStandingY], a
	ld a, [wXCoord]
	and $1
	ld [wMetatileStandingX], a
	ret
