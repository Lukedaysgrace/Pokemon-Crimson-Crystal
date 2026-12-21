; Glassy ponds: still, clear water that mirrors the sky.
;
; The maps in GlassyPondMaps keep TILESET_JOHTO, but their ponds are drawn
; with blocks $f1-$f4: still water, with a 4-pixel shadow cast by the bank
; along the top and both sides of the water (none along the bottom, the side
; the light comes from). Under a clear sky, the clouds drifting overhead show
; in it as reflections (RenderPondReflections, engine/overworld/weather.asm).
;
; - The still water is colour 0 of the water palette, set to that palette's
;   colour 1 on these maps (ApplyGlassyPondPalette). Colour 0 is the only BG
;   colour that objects with the BG-priority flag show through, so the cloud
;   reflections appear on open water and slip under the bank shadows, the
;   banks and everything else.
; - The still water tile replaces the calm water tile $14, which does not
;   animate on these maps. The shadow tiles are TILESET_JOHTO's own VRAM bank
;   1 tiles $59-$5b and $06 (GLASSY_POND_*_SLOT below); nothing else uses
;   them, though the open sea draws its rocks over $59-$5b on its own maps.
;
; Art: gfx/tilesets/pond/shade.png, four 8x8 tiles in colour 2 on colour 0:
; top, left, top-left (with its rounded inner corner) and top-right corner.
; The right side uses the left tiles flipped. gfx/tilesets/johto.png holds
; the same four tiles with the water in colour 1 instead, which is what map
; editors show (on a pond map colours 0 and 1 are the same blue); in game,
; these maps copy in the colour 0 versions so the clouds show on all of the
; open water. Edit both together.
;
; To add a pond: list the map below, draw its pond with blocks $f1-$f4 (or
; new blocks in the same style), and give it cloud lanes in PondCloudLanes
; (engine/overworld/weather.asm).

DEF GLASSY_POND_SHADE_SLOT  EQU $59 ; top, left, top-left ($59-$5b)
DEF GLASSY_POND_CORNER_SLOT EQU $06 ; top-right corner


SECTION "Glassy Pond Water Trampoline", ROM0

GlassyPondWaterTrampoline::
; From the water slot of TilesetJohtoAnim, in VBlank. On a glassy pond map,
; copy the still water and shadow tiles into VRAM instead of animating the
; water, and return carry. Otherwise return no carry with de untouched.
; Stack-based bank switch, as for OceanWaterAnimTrampoline; the bank comes
; back through bc so the carry survives.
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
; Carry if the current map is in GlassyPondMaps. Preserves bc, de and hl.
; From other banks, farcall it: farcall keeps the carry.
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

LoadGlassyPondTiles::
; Seed the pond tiles with the LCD off, before the map shows (from
; _CopyTilesetGFX, which has just put the tileset's own tiles back in the
; slots). The water animation keeps them there afterwards, also after
; walking in from a neighbouring map.
	call IsGlassyPondMap
	ret nc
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
; Called after an outdoor tileset palette is loaded into wBGPals1, like
; ApplyOceanPalette. Colour 0 of the water palette (the white sparkle on
; moving water) becomes the palette's own colour 1, the clear water colour,
; at every time of day. Colour 2 stays as it is for the bank shadows.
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
