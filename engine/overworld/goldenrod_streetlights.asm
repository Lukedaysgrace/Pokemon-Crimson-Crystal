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
