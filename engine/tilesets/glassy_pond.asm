; Glassy ponds: still water that reflects the clouds (RenderPondReflections).
; These maps draw their ponds with blocks $f1-$f4. The water is color 0, so
; the reflections show on it, and the shadow tiles replace unused
; TILESET_JOHTO tiles.
; Art: gfx/tilesets/pond/shade.png. gfx/tilesets/johto.png has the same four
; tiles with color 1 for map editors, so edit both.
; To add a pond, list its map below, use blocks $f1-$f4 and add lanes to
; PondCloudLanes.
; Rain makes rings all over the water. For those, these maps load their own
; copy of the metatiles, where the open water uses 16 different tiles
; (POND_RIPPLE_TILES) instead of $14. The blocks in data/tilesets/ stay the same.
; Art: gfx/tilesets/pond/rain_ripples.png. The drops
; also make rings of their own (RenderRain in engine/overworld/weather.asm).
; Fishing here shows the line and a bobber (engine/overworld/fishing_line.asm).

DEF GLASSY_POND_SHADE_SLOT  EQU $59 ; top, left, top-left ($59-$5b)
DEF GLASSY_POND_CORNER_SLOT EQU $06 ; top-right corner

; TILESET_JOHTO tiles in VRAM bank 1 that only the Safari Zone's maps use. Those
; are entered by a warp, which loads the tileset again, so walking from a pond to
; the next map can't show the wrong tiles.
MACRO pond_ripple_tiles
; run each time with \1 = number of tiles, \2 = first tile
	\1  4, $02
	\1  6, $0e
	\1  3, $1d
	\1  2, $3b
	\1  1, $43
ENDM

DEF POND_RIPPLE_TILES EQU 16 ; the 4x4 tiles of a block
DEF POND_RIPPLE_STEPS EQU 32 ; pictures in rain_ripples.png
	assert POND_RIPPLE_STEPS & (POND_RIPPLE_STEPS - 1) == 0
	assert POND_RIPPLE_TILES tiles == $100


SECTION "Glassy Pond Water Trampoline", ROM0

GlassyPondWaterTrampoline::
; Called in VBlank from TilesetJohtoAnim. On a pond map, copy the still water
; and shadow tiles and return carry. Otherwise preserves de.
; If de = 0, draw the next step of the rain's rings instead.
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
	ld a, d
	or e
	jr z, AnimatePondRipples
	call _LoadGlassyPondTiles
	scf
	ret

LoadGlassyPondTiles::
; Called with the LCD off, after the tileset's own tiles were loaded.
	call IsGlassyPondMap
	ret nc
	call _LoadGlassyPondTiles
	; fallthrough

AnimatePondRipples:
; Copy the next step of the rings while it rains, or else still water. Uses
; general-purpose DMA: in VBlank or with the LCD off only.
	ld a, [wMapTileset]
	cp TILESET_JOHTO
	ret nz
	ld hl, GlassyPondStillWaterGFX
	ldh a, [hCurWeather]
	cp OW_WEATHER_RAIN
	jr z, .rain
	cp OW_WEATHER_THUNDERSTORM
	jr nz, .got_step
.rain
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPondRippleStep)
	ldh [rSVBK], a
	ld a, [wPondRippleStep]
	inc a
	and POND_RIPPLE_STEPS - 1
	ld [wPondRippleStep], a
	ld h, a
	pop af
	ldh [rSVBK], a
	ld a, h
	add HIGH(PondRippleGFX) ; each step is $100 bytes long
	ld h, a
	ld l, LOW(PondRippleGFX)
.got_step
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld b, h
	ld c, l
	ld hl, .Tiles
.segment
	ld a, [hli]
	and a
	jr z, .done
	ld e, a ; number of tiles
	ld a, b
	ldh [rHDMA1], a
	ld a, c
	ldh [rHDMA2], a
	ld a, [hli]
	ldh [rHDMA3], a
	ld a, [hli]
	ldh [rHDMA4], a
	ld a, e
	dec a
	ldh [rHDMA5], a
	; the next tiles
	ld a, e
	swap a
	add c
	ld c, a
	jr nc, .segment
	inc b
	jr .segment
.done
	pop af
	ldh [rVBK], a
	ret

MACRO pond_ripple_segment
	db \1
	bigdw vTiles2 tile \2
ENDM

.Tiles:
; number of tiles, destination (big endian)
	pond_ripple_tiles pond_ripple_segment
	db 0

ApplyGlassyPondTileset::
; Called from LoadTileset. Pond maps use the metatiles below.
	call IsGlassyPondMap
	ret nc
	ld a, [wMapTileset]
	cp TILESET_JOHTO
	ret nz
	ld a, BANK(GlassyPondMeta)
	ld [wTilesetBlocksBank], a
	ld a, LOW(GlassyPondMeta)
	ld [wTilesetBlocksAddress], a
	ld a, HIGH(GlassyPondMeta)
	ld [wTilesetBlocksAddress + 1], a
	ld a, BANK(GlassyPondAttr)
	ld [wTilesetAttributesBank], a
	ld a, LOW(GlassyPondAttr)
	ld [wTilesetAttributesAddress], a
	ld a, HIGH(GlassyPondAttr)
	ld [wTilesetAttributesAddress + 1], a
	ret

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
; Called after the outdoor palettes are loaded. Water color 0 becomes color 1,
; and color 1 is for the rings in the rain.
	call IsGlassyPondMap
	ret nc
	ld a, [wTimeOfDayPalset]
	cp DARKNESS_PALSET
	ret z
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	add a
	ld e, a
	ld d, 0
	ld hl, PondRingColors
	add hl, de
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1 palette PAL_BG_WATER color 1
	ld de, wBGPals1 palette PAL_BG_WATER color 0
	ld a, [hl]
	ld [de], a
	ld a, c
	ld [hli], a
	inc de
	ld a, [hl]
	ld [de], a
	ld [hl], b
	pop af
	ldh [rSVBK], a
	ret

PondRingColors:
	RGB 23, 28, 31 ; morn
	RGB 23, 28, 31 ; day
	RGB 15, 17, 28 ; nite
	RGB 25, 22, 28 ; dusk

	ALIGN 4 ; general-purpose DMA sources must be 16-byte aligned

GlassyPondStillWaterGFX:
	ds POND_RIPPLE_TILES tiles, 0 ; colour 0 all over

GlassyPondShadeGFX:
	INCBIN "gfx/tilesets/pond/shade.2bpp"
	assert @ - GlassyPondShadeGFX == 4 tiles, "gfx/tilesets/pond/shade.png must be four 8x8 tiles"

PondRippleGFX: ; in the same bank as AnimatePondRipples, for the DMA
	INCBIN "gfx/tilesets/pond/rain_ripples.2bpp"
	assert @ - PondRippleGFX == POND_RIPPLE_STEPS * POND_RIPPLE_TILES tiles, "rain_ripples.png must be 32 pixels wide, with 32 rows for each step"


SECTION "Glassy Pond Metatiles", ROMX

; TILESET_JOHTO's blocks, with a different tile for each of the 16 places where a
; block can have open water. From block $f4 on, the picture is moved by half a
; block, so that rows of blocks look different.
DEF FIRST_SHIFTED_POND_BLOCK EQU $f4
DEF pond_metatiles  EQUS READFILE("data/tilesets/johto_metatiles.bin")
DEF pond_attributes EQUS READFILE("data/tilesets/johto_attributes.bin")
	assert BYTELEN(#pond_metatiles) == BYTELEN(#pond_attributes)

DEF pond_tiles = 0
MACRO list_pond_ripple_tiles
	for t, \2, \2 + \1
		DEF pond_tile_{d:pond_tiles} EQU t
		DEF pond_tiles += 1
	endr
ENDM
	pond_ripple_tiles list_pond_ripple_tiles
	assert pond_tiles == POND_RIPPLE_TILES

MACRO check_open_water
; is_open_water = TRUE if tile \1 of the blocks is water (tile $14, bank 0)
	DEF block_tile = STRBYTE(#pond_metatiles, \1)
	DEF block_attr = STRBYTE(#pond_attributes, \1)
	DEF block_place = (\1) % POND_RIPPLE_TILES
	if (\1) / POND_RIPPLE_TILES >= FIRST_SHIFTED_POND_BLOCK
		DEF block_place ^= 2
	endc
	DEF is_open_water = block_tile == $14 && (block_attr & (VRAM_BANK_1 | PALETTE_MASK)) == PAL_BG_WATER
ENDM

GlassyPondMeta:
for i, BYTELEN(#pond_metatiles)
	check_open_water i
	if is_open_water
		db pond_tile_{d:block_place}
	else
		db block_tile
	endc
endr

GlassyPondAttr:
for i, BYTELEN(#pond_attributes)
	check_open_water i
	if is_open_water
		db VRAM_BANK_1 | PAL_BG_WATER
	else
		db block_attr
	endc
endr
	PURGE pond_metatiles, pond_attributes, block_tile, block_attr, block_place, is_open_water
