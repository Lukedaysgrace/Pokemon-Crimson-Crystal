; The light pools use WATER colors 1 and 3, which nothing else here uses.
LoadGoldenrodStreetlightPalette:
	call CheckGoldenrodStreetlights
	ret nz
	ld de, .UnlitLens
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	cp NITE_F
	jr nz, .lens
	ld de, .LitLens
.lens
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a

	ld hl, wBGPals1 palette PAL_BG_RED color 1
	ld a, [hli]
	ld [wBGPals1 palette PAL_BG_WATER color 1], a
	ld a, [hl]
	ld [wBGPals1 palette PAL_BG_WATER color 1 + 1], a

	ld a, [de]
	ld [wBGPals1 palette PAL_BG_WATER color 3], a
	inc de
	ld a, [de]
	ld [wBGPals1 palette PAL_BG_WATER color 3 + 1], a
	pop af
	ldh [rSVBK], a
	jp LoadGoldenrodStreetlightHeadPalette

.UnlitLens:
	RGB 16,15,18
.LitLens:
	RGB 31,31,13

; The lamp uses lens (1), pink (2) and black (3). Color 0 stays white for
; text.
LoadGoldenrodStreetlightHeadPalette:
	call CheckGoldenrodStreetlights
	ret nz
	ld hl, wBGPals1 palette PAL_BG_TEXT
	ld de, wBGPals1 palette PAL_BG_WATER color 3
	ld bc, wBGPals1 palette PAL_BG_RED color 1
	jr CopyGoldenrodStreetlightHeadColors

ApplyGoldenrodStreetlightHeadPalette:
	call CheckGoldenrodStreetlights
	ret nz
	ld a, [wPortraitShown]
	and a
	ret nz
	ld hl, wBGPals2 palette PAL_BG_TEXT
	ld de, wBGPals2 palette PAL_BG_WATER color 3
	ld bc, wBGPals2 palette PAL_BG_RED color 1

CopyGoldenrodStreetlightHeadColors:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, LOW($7fff) ; white
	ld [hli], a
	ld a, HIGH($7fff)
	ld [hli], a
	ld a, [de]
	ld [hli], a
	inc de
	ld a, [de]
	ld [hli], a
	ld a, [bc]
	ld [hli], a
	inc bc
	ld a, [bc]
	ld [hl], a
	pop af
	ldh [rSVBK], a
	ret

DEF GOLDENROD_LIGHT_POOL_TILE EQU $30
DEF GOLDENROD_LIGHT_POOL_TILES EQU 12

RefreshGoldenrodStreetlightTiles:
	call CheckGoldenrodStreetlights
	ret nz
	ldh a, [rVBK]
	push af
	ld a, BANK(vTiles5)
	ldh [rVBK], a
	ld de, .Daytime
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	cp NITE_F
	jr nz, .upload
	ld de, .Nighttime
.upload
	ld hl, vTiles5 tile GOLDENROD_LIGHT_POOL_TILE
	lb bc, BANK(RefreshGoldenrodStreetlightTiles), GOLDENROD_LIGHT_POOL_TILES
	call Get2bpp
	pop af
	ldh [rVBK], a
	ret

.Daytime:
rept GOLDENROD_LIGHT_POOL_TILES
	INCBIN "gfx/tilesets/johto_modern.2bpp", $2f tiles, 1 tiles
endr
.Nighttime:
	INCBIN "gfx/tilesets/johto_modern.2bpp", ($80 + GOLDENROD_LIGHT_POOL_TILE) tiles, GOLDENROD_LIGHT_POOL_TILES tiles
	assert @ - .Nighttime == GOLDENROD_LIGHT_POOL_TILES tiles

CheckGoldenrodStreetlights:
	ldh a, [rSVBK]
	and %110
	ret nz
	ld a, [wMapGroup]
	cp GROUP_GOLDENROD_CITY
	ret nz
	ld a, [wMapNumber]
	cp MAP_GOLDENROD_CITY
	ret

IsObjectInStreetlight::
; Return carry if object bc, at screen position (hFFBF, hFFC0), stands in the
; light of a streetlight. UpdateObjectPalettes gives it brighter colors then.
; Preserves bc.
	call CheckGoldenrodStreetlights
	jr nz, .no
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	cp NITE_F
	jr nz, .no
	; not emotes, shadows, etc.
	ld hl, OBJECT_FLAGS1
	add hl, bc
	bit EMOTE_OBJECT_F, [hl]
	jr nz, .no
	ld hl, OBJECT_SPRITE
	add hl, bc
	ld a, [hl]
	cp SPRITE_SHUCKLE_SIGN
	jr z, .no
	push bc
	call ObjectInGoldenrodStreetlight
	pop bc
	ret
.no
	and a
	ret

ObjectInGoldenrodStreetlight:
	; The OAM base x includes a bias of 8. Sample at x + 6 and x + 9
	; relative to the actor's left side and to the camera's centered tile.
	ldh a, [hFFBF]
	sub SCREEN_WIDTH_PX / 2 - 2 * TILE_WIDTH + 2
	ld c, a
	call .sample_foot
	ret c
	ldh a, [hFFBF]
	sub SCREEN_WIDTH_PX / 2 - 2 * TILE_WIDTH - 1
	ld c, a
.sample_foot
	; Sample under either foot. OAM is prepared just before ScrollScreen,
	; so include the current step when resolving the world pixel.
	ld a, [wXCoord]
	add 4
	ld h, a
	ld a, [wPlayerStepVectorX]
	ld b, a
	ldh a, [hSCX]
	call .FootAxis
	ld d, h
	bit 0, d
	jr z, .save_x
	or 16
.save_x
	push af
	ld a, [wYCoord]
	add 4
	ld h, a
	ld a, [wPlayerStepVectorY]
	ld b, a
	; The OAM y base already includes the 12-pixel foot offset.
	ldh a, [hFFC0]
	sub SCREEN_HEIGHT_PX / 2 - TILE_WIDTH
	ld c, a
	ldh a, [hSCY]
	call .FootAxis
	ld e, h
	bit 0, e
	jr z, .save_y
	or 16
.save_y
	ld c, a
	pop af
	ld b, a
	; Reject clipped objects over the connected-map padding.
	ld a, [wMapWidth]
	add a
	add 4
	ld h, a
	ld a, d
	cp 4
	jp c, .unlit
	cp h
	jp nc, .unlit
	ld a, [wMapHeight]
	add a
	add 4
	ld h, a
	ld a, e
	cp 4
	jp c, .unlit
	cp h
	jp nc, .unlit
	push bc
	call GetBlockLocation
	ld a, [hl]
	pop bc
	and a
	jp z, .unlit

	; Resolve the background tile and attribute at the sampled position.
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld a, c
	and $18
	srl a
	ld e, a
	ld a, b
	and $18
	rrca
	rrca
	rrca
	or e
	ld e, a
	ld d, 0
	add hl, de
	push hl
	ld a, [wTilesetBlocksAddress]
	ld e, a
	ld a, [wTilesetBlocksAddress + 1]
	ld d, a
	add hl, de
	ld a, [wTilesetBlocksBank]
	call GetFarByte
	pop hl
	sub GOLDENROD_LIGHT_POOL_TILE
	cp GOLDENROD_LIGHT_POOL_TILES
	jr nc, .unlit

	push af
	ld a, [wTilesetAttributesAddress]
	ld e, a
	ld a, [wTilesetAttributesAddress + 1]
	ld d, a
	add hl, de
	ld a, [wTilesetAttributesBank]
	call GetFarByte
	ld d, a
	and VRAM_BANK_1 | PALETTE_MASK
	cp VRAM_BANK_1 | PAL_BG_WATER
	jr nz, .discard_tile
	ld a, b
	and 7
	bit OAM_X_FLIP, d
	jr z, .pixel_x
	xor 7
.pixel_x
	ld b, a
	ld a, c
	and 7
	bit OAM_Y_FLIP, d
	jr z, .pixel_y
	xor 7
.pixel_y
	add a
	ld e, a
	ld d, 0
	pop af
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, de
	ld de, RefreshGoldenrodStreetlightTiles.Nighttime
	add hl, de
	ld a, [hli]
	and [hl] ; Only color 3 is part of the yellow pool.
	inc b
.pixel_bit
	add a
	dec b
	jr nz, .pixel_bit
	ret

.discard_tile
	pop af
.unlit
	and a
	ret

.FootAxis
; h = collision coordinate, a = scroll, b = signed step, c = foot offset.
	add b
	and $f
	jr z, .add_foot
	bit 7, b
	jr z, .add_foot
	sub 16
.add_foot
	add c
	ld c, a
	sra a
	sra a
	sra a
	sra a
	add h
	ld h, a
	ld a, c
	and $f
	ret

BrightenGoldenrodStreetlightColor:
; RGB555 in bc. Lift the two visible midtones by (3, 3, 3).
; Clamp each channel before it can carry into the next one.
	ld a, c
	and $1f
	cp 31 - 3
	ld a, c
	jr c, .red
	or $1f
	jr .save_red
.red
	add 3
.save_red
	ld c, a

	ld a, b
	and 3
	cp 3
	jr nz, .green
	ld a, c
	and $e0
	cp (31 - 3 - 24) << 5
	jr c, .green
	ld a, c
	or $e0
	ld c, a
	jr .blue
.green
	ld a, c
	add 3 << 5
	ld c, a
	ld a, b
	adc 0
	ld b, a

.blue
	ld a, b
	and $7c
	cp (31 - 3) << 2
	ld a, b
	jr c, .lift_blue
	or $7c
	jr .save_blue
.lift_blue
	add 3 << 2
.save_blue
	ld b, a
	ret

UpdateGoldenrodSignRaster::
; In Goldenrod, keep the map name sign in its own colors with
; GoldenrodSignLCD.
	call CheckGoldenrodStreetlights
	ret nz
	ldh a, [hLCDCPointer]
	and a
	jr z, .take
	cp LCD_CUSTOM_HANDLER
	ret nz ; another effect owns the LCD interrupt
	call IsGoldenrodSignRaster
	ret nz
.take
	; the tileset's own text colors 1-2 for this time of day
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	ld hl, JohtoModernTilesetPalette + PAL_BG_TEXT palettes + 1 * 2
	ld bc, 8 palettes
	call AddNTimes
	ld de, wGoldenrodSignPals
	ld bc, 2 * 2
	ld a, BANK(JohtoModernTilesetPalette)
	call FarCopyBytes
	ld a, LOW(GoldenrodSignLCD)
	ldh [hLCDInterruptFunctionTargetLo], a
	ld a, HIGH(GoldenrodSignLCD)
	ldh [hLCDInterruptFunctionTargetHi], a
	ld a, LCD_CUSTOM_HANDLER
	ldh [hLCDCPointer], a
	; next VBlank restores the lamp colors for the top of the screen
	ld a, 1
	ldh [hCGBPalUpdate], a
	ret

StopGoldenrodSignRaster::
; The sign is gone, so reload all palettes in the next VBlank.
	ldh a, [hLCDCPointer]
	cp LCD_CUSTOM_HANDLER
	ret nz
	call IsGoldenrodSignRaster
	ret nz
	xor a
	ldh [hLCDCPointer], a
	inc a
	ldh [hCGBPalUpdate], a
	ret

IsGoldenrodSignRaster:
	ldh a, [hLCDInterruptFunctionTargetLo]
	cp LOW(GoldenrodSignLCD)
	ret nz
	ldh a, [hLCDInterruptFunctionTargetHi]
	cp HIGH(GoldenrodSignLCD)
	ret
