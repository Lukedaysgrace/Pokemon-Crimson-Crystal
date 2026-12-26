; Glassy ponds: still water that reflects the clouds (RenderPondReflections).
; These maps draw their ponds with blocks $f1-$f4. The water is color 0, so
; the reflections show on it, and the shadow tiles replace unused
; TILESET_JOHTO tiles.
; Art: gfx/tilesets/pond/shade.png. gfx/tilesets/johto.png has the same four
; tiles with color 1 for map editors, so edit both.
; To add a pond, list its map below, use blocks $f1-$f4 and add lanes to
; PondCloudLanes.

DEF GLASSY_POND_SHADE_SLOT  EQU $59 ; top, left, top-left ($59-$5b)
DEF GLASSY_POND_CORNER_SLOT EQU $06 ; top-right corner


SECTION "Glassy Pond Water Trampoline", ROM0

GlassyPondWaterTrampoline::
; Called in VBlank from TilesetJohtoAnim. On a pond map, copy the still water
; tiles and return carry. Otherwise preserves de.
	ldh a, [hROMBank]
	push af
	ld a, BANK(_GlassyPondWater)
	rst Bankswitch
	call _GlassyPondWater
	pop bc
	ld a, b
	rst Bankswitch
	ret


SECTION "Glassy Pond", ROMX

IsGlassyPondMap::
; Carry if the current map has a glassy pond. Preserves bc, de and hl.
	push hl
	push bc
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	ld hl, GlassyPondMaps
.loop
	ld a, [hli]
	cp -1
	jr z, .done ; carry is clear
	cp b
	ld a, [hli]
	jr nz, .loop
	cp c
	jr nz, .loop
	scf
.done
	pop bc
	pop hl
	ret

GlassyPondMaps:
	map_id ROUTE_31
	db -1

_GlassyPondWater:
	call IsGlassyPondMap
	ret nc
	call _LoadGlassyPondTiles
	scf
	ret

	; fallthrough

_LoadGlassyPondTiles:
; Uses general-purpose DMA: in VBlank or with the LCD off only.
	ld a, [wMapTileset]
	cp TILESET_JOHTO
	ret nz ; the slots are TILESET_JOHTO's
	ldh a, [rVBK]
	push af
	xor a
	ldh [rVBK], a
	ld hl, GlassyPondStillWaterGFX
	ld de, vTiles2 tile $14
	ld c, 1
	call .copy
	ld a, 1
	ldh [rVBK], a
	ld hl, GlassyPondShadeGFX
	ld de, vTiles2 tile GLASSY_POND_SHADE_SLOT
	ld c, 3
	call .copy
	ld hl, GlassyPondShadeGFX + 3 tiles
	ld de, vTiles2 tile GLASSY_POND_CORNER_SLOT
	ld c, 1
	call .copy
	pop af
	ldh [rVBK], a
	ret

.copy
; c tiles from hl to de
	ld a, h
	ldh [rHDMA1], a
	ld a, l
	ldh [rHDMA2], a
	ld a, d
	ldh [rHDMA3], a
	ld a, e
	ldh [rHDMA4], a
	ld a, c
	dec a
	ldh [rHDMA5], a
	ret

ApplyGlassyPondPalette::
; Called after the outdoor palettes are loaded. Water color 0 becomes color 1.
	call IsGlassyPondMap
	ret nc
	ld a, [wTimeOfDayPalset]
	cp DARKNESS_PALSET
	ret z
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1 palette PAL_BG_WATER color 1
	ld de, wBGPals1 palette PAL_BG_WATER color 0
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	pop af
	ldh [rSVBK], a
	ret

	ALIGN 4 ; general-purpose DMA sources must be 16-byte aligned

GlassyPondStillWaterGFX:
	ds 1 tiles, 0 ; colour 0 all over

GlassyPondShadeGFX:
	INCBIN "gfx/tilesets/pond/shade.2bpp"
	assert @ - GlassyPondShadeGFX == 4 tiles, "gfx/tilesets/pond/shade.png must be four 8x8 tiles"
