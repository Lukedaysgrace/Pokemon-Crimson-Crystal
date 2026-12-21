; Goldenrod uses the Johto Modern pavement for both orientations.
; The pools use WATER colors 1 and 3, which its ordinary
; water-palette tiles and the visible route connections do not use.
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

; The hood uses only the lens (1), pole pink (2), and black (3).
; Color 0 stays white for the textbox and map-name sign.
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

BeginGoldenrodStreetlightPalettes::
	ldh a, [hCGBPalUpdate]
	ld c, a
	xor a
	ldh [hCGBPalUpdate], a
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wGoldenrodStreetlightPaletteForSource)
	ldh [rSVBK], a
	ld a, c
	ld [wGoldenrodStreetlightPaletteUpload], a
	xor a
	ld [wGoldenrodStreetlightPalettesUsed], a
	ld a, b
	cp NITE_F
	jr nz, .done
	ld hl, wGoldenrodStreetlightPaletteForSource
	ld bc, 8
	ld a, -1
	call ByteFill
	pop af
	ldh [rSVBK], a

	; Weather and emotes use silver outside the ordinary object draw.
	ld e, 1 << PAL_OW_SILVER
	ldh a, [hCurWeather]
	cp OW_WEATHER_CHERRY_BLOSSOMS
	jr nz, .have_weather
	set PAL_OW_PINK, e
.have_weather
	ld bc, wObjectStructs
	ld d, NUM_OBJECT_STRUCTS
.objects
	call DoesObjectHaveASprite
	jr z, .next_object
	ld hl, OBJECT_PALETTE
	add hl, bc
	ld a, [hl]
	and PALETTE_MASK
	call GoldenrodStreetlightPaletteBit
	or e
	ld e, a
.next_object
	ld hl, OBJECT_STRUCT_LENGTH
	add hl, bc
	ld b, h
	ld c, l
	dec d
	jr nz, .objects

	ldh a, [rSVBK]
	push af
	ld a, BANK(wGoldenrodStreetlightPalettesReserved)
	ldh [rSVBK], a
	ld a, e
	ld [wGoldenrodStreetlightPalettesReserved], a
.done
	pop af
	ldh [rSVBK], a
	ret

GoldenrodStreetlightObjectPalette::
; a = the actor's original OAM palette, bc = object. On carry, a is lit.
; Characters are no longer lit under the streetlights (the lamps and the light
; on the street still are), so the party follower can keep a spare OBJ slot
; for its own colors.
	and a
	ret
	push af
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	cp NITE_F
	jr nz, .outside
	ld hl, OBJECT_FLAGS1
	add hl, bc
	bit EMOTE_OBJECT_F, [hl]
	jr nz, .outside
	ld hl, OBJECT_SPRITE
	add hl, bc
	ld a, [hl]
	cp SPRITE_SHUCKLE_SIGN
	jr z, .outside
	call ObjectInGoldenrodStreetlight
	jr nc, .outside

	pop af
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wGoldenrodStreetlightPaletteForSource)
	ldh [rSVBK], a
	ld a, b
	push af
	ld hl, wGoldenrodStreetlightPaletteForSource
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	cp -1
	jr z, .allocate
	pop bc
	ld e, a
	jr .show

.allocate
	ld a, [wGoldenrodStreetlightPalettesReserved]
	cpl
	and a
	jr z, .no_slot
	ld e, PAL_OW_TREE
	bit PAL_OW_TREE, a
	jr nz, .found
	ld e, 0
.first_free
	rrca
	jr c, .found
	inc e
	jr .first_free
.found
	ld [hl], e
	ld a, e
	call GoldenrodStreetlightPaletteBit
	ld b, a
	ld hl, wGoldenrodStreetlightPalettesReserved
	or [hl]
	ld [hl], a
	ld hl, wGoldenrodStreetlightPalettesUsed
	ld a, b
	or [hl]
	ld [hl], a
	pop af
	push de
	call LoadGoldenrodLitObjectColors
	pop de
.show
	pop af
	ldh [rSVBK], a
	ld a, e
	scf
	ret
.no_slot
	pop af
	pop af
	ldh [rSVBK], a
	and a
	ret
.outside
	pop af
	and a
	ret

LoadGoldenrodLitObjectColors:
; a = source slot, e = destination. Use the original data if the source
; was lent out last frame and became active as a normal palette now.
	push af
	call GoldenrodStreetlightPaletteBit
	ld hl, wGoldenrodStreetlightPreviousPalettes
	and [hl]
	ld hl, wOBPals2
	jr z, .source
	ld hl, wOBPals1
.source
	pop af
	call AddGoldenrodObjectPaletteOffset
	push hl
	ld a, e
	ld hl, wOBPals2
	call AddGoldenrodObjectPaletteOffset
	ld d, h
	ld e, l
	pop hl
	ld a, TRUE
	jp SetGoldenrodStreetlightObjectColors

AddGoldenrodObjectPaletteOffset:
	add a
	add a
	add a
	ld b, 0
	ld c, a
	add hl, bc
	ret

EndGoldenrodStreetlightPalettes::
; Return a pending palette upload to the sprite renderer.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wGoldenrodStreetlightPalettesUsed)
	ldh [rSVBK], a
	ld a, [wGoldenrodStreetlightPalettesUsed]
	ld hl, wGoldenrodStreetlightPreviousPalettes
	ld c, [hl]
	ld [hl], a
	cpl
	and c
	jr z, .queue
	ld e, 0
.restore
	srl a
	jr nc, .next_slot
	push af
	push de
	ld a, e
	ld hl, wOBPals1
	call AddGoldenrodObjectPaletteOffset
	push hl
	ld bc, wOBPals2 - wOBPals1
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	xor a
	call SetGoldenrodStreetlightObjectColors
	pop de
	pop af
.next_slot
	inc e
	and a
	jr nz, .restore
.queue
	ldh a, [hCGBPalUpdate]
	ld hl, wGoldenrodStreetlightPaletteUpload
	or [hl]
	ld e, a
	pop af
	ldh [rSVBK], a
	ld a, e
	ret

GoldenrodStreetlightPaletteBit:
	push hl
	push de
	ld l, a
	ld h, 0
	ld de, .bits
	add hl, de
	ld a, [hl]
	pop de
	pop hl
	ret
.bits
	db 1, 2, 4, 8, 16, 32, 64, 128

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

SetGoldenrodStreetlightObjectColors:
; hl = original palette, de = visible destination, a = brighten flag.
; The palette WRAM bank is already selected.
	push af
	call .copy_color
	pop af
	and a
	jr z, .normal
	call .warm_color
	call .warm_color
	jr .outline
.normal
	call .copy_color
	call .copy_color
.outline
.copy_color
	call .read_color
	jr .write_color
.warm_color
	call .read_color
	call BrightenGoldenrodStreetlightColor
	jr .write_color
.read_color
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	ret

.write_color
	ld a, [de]
	cp c
	jr nz, .changed
	inc de
	ld a, [de]
	cp b
	jr z, .next
	dec de
.changed
	ld a, c
	ld [de], a
	inc de
	ld a, b
	ld [de], a
	ld a, TRUE
	ld [wGoldenrodStreetlightPaletteUpload], a
.next
	inc de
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
; Every frame the map-name sign is up (PlaceMapNameSign): in Goldenrod, keep
; the sign in its own text colors with GoldenrodSignLCD, while the streetlight
; heads above it keep theirs.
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
; The sign is gone: if GoldenrodSignLCD was running, have the next VBlank
; re-upload every palette in case it stopped between its two lines.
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
