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
	RGB 30,30,11

; The opaque head uses the same indices as Luster: lens 1, fill 2,
; black outline 3. Goldenrod can share the two middle text colors because
; the font and frames use only colors 0 and 3.
LoadGoldenrodStreetlightHeadPalette:
	call CheckGoldenrodStreetlights
	ret nz
	ld hl, wBGPals1 palette PAL_BG_TEXT color 1
	ld de, wBGPals1 palette PAL_BG_WATER color 3
	ld bc, wBGPals1 palette PAL_BG_RED color 1
	jr CopyGoldenrodStreetlightHeadColors

ApplyGoldenrodStreetlightHeadPalette:
	call CheckGoldenrodStreetlights
	ret nz
	ld a, [wPortraitShown]
	and a
	ret nz
	ld hl, wBGPals2 palette PAL_BG_TEXT color 1
	ld de, wBGPals2 palette PAL_BG_WATER color 3
	ld bc, wBGPals2 palette PAL_BG_RED color 1
	; Use the displayed colors so the fill matches the pole in any weather.
CopyGoldenrodStreetlightHeadColors:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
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
	ld hl, vTiles5 tile $20
	ld b, BANK(RefreshGoldenrodStreetlightTiles)
	ld c, 4
	call Get2bpp
	pop af
	ldh [rVBK], a
	ret

.Daytime:
rept 4
	INCBIN "gfx/tilesets/johto_modern.2bpp", $2f tiles, 1 tiles
endr
.Nighttime:
	INCBIN "gfx/tilesets/johto_modern.2bpp", $a0 tiles, 4 tiles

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
