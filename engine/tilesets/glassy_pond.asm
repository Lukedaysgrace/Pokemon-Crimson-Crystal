; Glassy ponds: still water that reflects the sky (RenderPondReflections in
; engine/overworld/weather.asm): clouds by day, stars at night, and now and then
; a shooting star over Gramps' lake on Route 45.
; These maps load their own copy of their tileset's metatiles (GlassyPondMeta),
; so nothing changes in data/tilesets/ or on the map:
; - Water next to a bank gets a shadow. Blocks $f1-$f4 of TILESET_JOHTO have them
;   already, for ponds whose bank is in the next block.
; - Open water uses 16 different tiles instead of $14, for the rings that rain
;   makes all over it. The drops also make rings of their own (RenderRain).
; The water is color 0, so the reflections show on it.
; Art: gfx/tilesets/pond/shade.png and rain_ripples.png.
; gfx/tilesets/johto.png has the same shadows with color 1 for map editors, so
; edit both.
; Fishing here shows the line and a bobber (engine/overworld/fishing_line.asm).
; To add a pond, list its map below. Its tileset must be in PondTilesets, with GlassyPondWaterTrampoline
; in its animation table.

; Each tileset needs 20 free tiles in VRAM bank 1. If walking to another map
; doesn't load the tileset again, none of the maps in reach may use them.
; TILESET_JOHTO's are from the Safari Zone, which is only entered by a warp.
; Its shadows are also open-sea tiles, but the sea draws its own.
MACRO johto_pond_ripple_tiles
; run each time with \1 = number of tiles, \2 = first tile
	\1  4, $02
	\1  6, $0e
	\1  3, $1d
	\1  2, $3b
	\1  1, $43
ENDM
DEF JOHTO_POND_SHADES EQU $59 ; top, left, top-left ($59-$5b)
DEF JOHTO_POND_CORNER EQU $19 ; top-right corner

MACRO kanto_pond_ripple_tiles
	\1  8, $50
	\1  6, $20
	\1  2, $38
ENDM
DEF KANTO_POND_SHADES EQU $33
DEF KANTO_POND_CORNER EQU $43
DEF KANTO_POND_BANKS  EQU $70 ; see GlassyPondBankGFX ($70-$76)

MACRO forest_pond_ripple_tiles
	\1 16, $20
ENDM
DEF FOREST_POND_SHADES EQU $30
DEF FOREST_POND_CORNER EQU $33

DEF POND_RIPPLE_TILES EQU 16 ; the 4x4 tiles of a block
DEF POND_RIPPLE_STEPS EQU 32 ; pictures in rain_ripples.png
	assert POND_RIPPLE_STEPS & (POND_RIPPLE_STEPS - 1) == 0
	assert POND_RIPPLE_TILES tiles == $100

; Kanto has no blocks for a pond with Johto's banks, so Viridian Forest's pond has
; its own. They replace blocks that the forest
; doesn't use, with the same collision.
DEF KANTO_WATER_BLOCK EQU $43
MACRO viridian_pond_block
; x, y, block
	dw wOverworldMapBlocks + (\2 + 3) * (VIRIDIAN_FOREST_WIDTH + 6) + \1 + 3
	db \3
ENDM


SECTION "Glassy Pond Water Trampoline", ROM0

GlassyPondWaterTrampoline::
; Called in VBlank from TilesetJohtoAnim. On a pond map, copy the still water
; and shadow tiles and return carry. Otherwise preserves de.
; If de = 0, draw the next step of the rain's rings and the sky's tiles instead.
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
	map_id ROUTE_30
	map_id ROUTE_45
	map_id VIOLET_CITY
	map_id ECRUTEAK_CITY
	map_id ILEX_FOREST
	map_id VIRIDIAN_FOREST
	db -1

MACRO pond_tileset
; tileset, name, shadow tiles, corner tile
	db TILESET_\1
	dba \2PondMeta
	dba \2PondAttr
	dw \2PondTiles
	db \3, \4
ENDM
DEF POND_TILESET_LENGTH EQU 11

PondTilesets:
	pond_tileset JOHTO,  Johto,  JOHTO_POND_SHADES,  JOHTO_POND_CORNER
	pond_tileset KANTO,  Kanto,  KANTO_POND_SHADES,  KANTO_POND_CORNER
	pond_tileset FOREST, Forest, FOREST_POND_SHADES, FOREST_POND_CORNER
	db -1

GetPondTileset:
; hl = the current tileset's entry in PondTilesets (after its ID) with carry, if
; it has one
	ld a, [wMapTileset]
	ld c, a
	ld hl, PondTilesets
.loop
	ld a, [hli]
	cp -1
	ret z ; nc
	cp c
	scf
	ret z
	ld a, l
	add POND_TILESET_LENGTH - 1
	ld l, a
	jr nc, .loop
	inc h
	jr .loop

ApplyGlassyPondTileset::
; Called from LoadTileset. Pond maps use the metatiles below.
	call IsGlassyPondMap
	ret nc
	call GetPondTileset
	ret nc
	ld de, wTilesetBlocksBank
	ld c, 3
	call .copy
	ld de, wTilesetAttributesBank
	ld c, 3
.copy
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .copy
	ret
	assert wTilesetBlocksAddress == wTilesetBlocksBank + 1
	assert wTilesetAttributesAddress == wTilesetAttributesBank + 1

ApplyPondBlocks::
; Called once a map's blocks are loaded.
	ld a, [wMapGroup]
	cp GROUP_VIRIDIAN_FOREST
	ret nz
	ld a, [wMapNumber]
	cp MAP_VIRIDIAN_FOREST
	ret nz
	ld hl, ViridianPondBlocks
.loop
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	ret z
	ld a, [hli]
	ld b, a
	ld a, [de]
	cp KANTO_WATER_BLOCK
	jr nz, .loop ; the map was changed since
	ld a, b
	ld [de], a
	jr .loop

INCLUDE "data/maps/viridian_pond.asm"

_GlassyPondWater:
	call IsGlassyPondMap
	ret nc
	ld a, d
	or e
	ld hl, AnimatePondRipples
	jr z, .got_function
	ld hl, LoadPondShades
.got_function
	call _hl_
	scf
	ret

LoadGlassyPondTiles::
; Called with the LCD off, after the tileset's own tiles were loaded.
	call IsGlassyPondMap
	ret nc
	call LoadPondShades
	; fallthrough

AnimatePondRipples:
; Copy the next step of the rings while it rains, or else still water, and what
; the sky needs. Uses general-purpose DMA: in VBlank or with the LCD off only.
	call GetPondTileset
	ret nc
	call AnimatePondSky
	ld bc, 6
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl ; the tiles
	ld bc, GlassyPondStillWaterGFX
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
	ld b, a
	pop af
	ldh [rSVBK], a
	ld a, b
	add HIGH(PondRippleGFX) ; each step is $100 bytes long
	ld b, a
	ld c, LOW(PondRippleGFX)
.got_step
	pop hl
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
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

; number of tiles, destination (big endian)
JohtoPondTiles:
	johto_pond_ripple_tiles pond_ripple_segment
	db 0
KantoPondTiles:
	kanto_pond_ripple_tiles pond_ripple_segment
	db 0
ForestPondTiles:
	forest_pond_ripple_tiles pond_ripple_segment
	db 0

LoadPondShades:
; Uses general-purpose DMA: in VBlank or with the LCD off only.
	call GetPondTileset
	ret nc
	ld bc, 8
	add hl, bc
	ld a, [hli]
	ld b, a ; shadows
	ld c, [hl] ; corner
	ldh a, [rVBK]
	push af
	xor a
	ldh [rVBK], a
	push bc
	; tiles that weren't replaced, on maps in view
	ld hl, GlassyPondStillWaterGFX
	ld a, $14
	ld c, 1
	call .copy
	ld a, 1
	ldh [rVBK], a
	pop bc
	push bc
	ld hl, GlassyPondShadeGFX
	ld a, b
	ld c, 3
	call .copy
	pop bc
	ld hl, GlassyPondShadeGFX + 3 tiles
	ld a, c
	ld c, 1
	call .copy
	ld a, [wMapTileset]
	cp TILESET_KANTO
	jr nz, .no_banks
	ld hl, GlassyPondBankGFX
	ld a, KANTO_POND_BANKS
	ld c, (GlassyPondBankGFXEnd - GlassyPondBankGFX) / LEN_2BPP_TILE
	call .copy
.no_banks
	pop af
	ldh [rVBK], a
	ret

.copy
; c tiles from hl to tile a in vTiles2
	swap a
	ld e, a
	and $0f
	add HIGH(vTiles2)
	ldh [rHDMA3], a
	ld a, e
	and $f0
	ldh [rHDMA4], a
	; fallthrough
PondDMA:
; c tiles from hl to the DMA's destination
	ld a, h
	ldh [rHDMA1], a
	ld a, l
	ldh [rHDMA2], a
	ld a, c
	dec a
	ldh [rHDMA5], a
	ret

GetPondSky:
; a = POND_SKY_*, and hl = its tiles
	ldh a, [rSVBK]
	push af
	ld a, BANK(wShootingStarState)
	ldh [rSVBK], a
	ld a, [wShootingStarState]
	ld l, a
	pop af
	ldh [rSVBK], a
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	cp NITE_F
	ld a, POND_SKY_CLOUDS
	jr nz, .clouds
	ld a, l
	and a
	ld a, POND_SKY_STARS
	ld hl, PondStarGFX
	ret z
	ld a, POND_SKY_SHOOTING_STAR
	ld hl, PondShootingStarGFX
	ret
.clouds
	ld hl, PondCloudGFX
	ret

AnimatePondSky:
; Keep the tiles for the sky up to date. Preserves hl.
	ldh a, [hCurWeather]
	cp OW_WEATHER_OVERCAST
	ret nc ; the weather uses them
	push hl
	call GetPondSky
	call SetPondSky
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld a, HIGH(vTiles0 tile WEATHER_TILE)
	ldh [rHDMA3], a
	ld a, LOW(vTiles0 tile WEATHER_TILE)
	ldh [rHDMA4], a
	ld c, NUM_POND_SKY_TILES
	call PondDMA
	pop af
	ldh [rVBK], a
	pop hl
	ret

LoadPondSkyTiles::
; Called when the map's weather was set, with the LCD on or off. Unlike the
; animation, this may wait.
	call GetPondSky
	call SetPondSky
	ld d, h
	ld e, l
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles0 tile WEATHER_TILE
	lb bc, BANK(PondStarGFX), NUM_POND_SKY_TILES
	call Get2bpp
	pop af
	ldh [rVBK], a
	ret

SetPondSky:
; wPondSky = a. Once its tiles are there, a shooting star starts to move.
; Preserves hl.
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPondSky)
	ldh [rSVBK], a
	ld a, b
	ld [wPondSky], a
	cp POND_SKY_SHOOTING_STAR
	jr nz, .done
	ld a, [wShootingStarState]
	cp SHOOTING_STAR_WAITING
	jr nz, .done
	ld a, SHOOTING_STAR_FLYING
	ld [wShootingStarState], a
	ldh a, [hVBlankCounter]
	ld [wShootingStarStart], a
.done
	pop af
	ldh [rSVBK], a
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
	; fallthrough

ApplyRoute45LilyPalette:
; The lily pads on Gramps' lake use the red slot, which has no other tiles there.
	ld a, [wMapGroup]
	cp GROUP_ROUTE_45
	ret nz
	ld a, [wMapNumber]
	cp MAP_ROUTE_45
	ret nz
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	add a
	add a
	ld e, a
	ld d, 0
	ld hl, .Colors
	add hl, de
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld de, wBGPals1 palette PAL_BG_RED
	ld c, 2 * PAL_COLOR_SIZE
.copy
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .copy
	; color 2 is the water around them
	ld a, [wBGPals1 palette PAL_BG_WATER color 0]
	ld [de], a
	inc de
	ld a, [wBGPals1 palette PAL_BG_WATER color 0 + 1]
	ld [de], a
	pop af
	ldh [rSVBK], a
	ret

.Colors:
; as in Olivine's fishing cove
	RGB 22,31,10, 12,25,01 ; morn
	RGB 22,31,10, 12,25,01 ; day
	RGB 15,14,24, 08,13,19 ; nite
	RGB 19,23,08, 10,19,01 ; dusk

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

GlassyPondBankGFX: ; Johto's, for KANTO_POND_BANKS
	INCBIN "gfx/tilesets/johto.2bpp", $3d tiles, 1 tiles ; left
	INCBIN "gfx/tilesets/johto.2bpp", $3b tiles, 1 tiles ; right
	INCBIN "gfx/tilesets/johto.2bpp", $4c tiles, 1 tiles ; top
	INCBIN "gfx/tilesets/johto.2bpp", $5c tiles, 1 tiles ; top-left
	INCBIN "gfx/tilesets/johto.2bpp", $5d tiles, 1 tiles ; top-right
	INCBIN "gfx/tilesets/johto.2bpp", $4d tiles, 1 tiles ; land to the top-left only
	INCBIN "gfx/tilesets/johto.2bpp", $4b tiles, 1 tiles ; land to the top-right only
GlassyPondBankGFXEnd:

; The sky's tiles, WEATHER_TILE to WEATHER_TILE + 3
PondCloudGFX: ; 16x16, colored by PondSkyPals
	INCBIN "gfx/tilesets/pond/cloud.2bpp"
	assert @ - PondCloudGFX == NUM_POND_SKY_TILES tiles, "cloud.png must be 16x16"
PondStarGFX: ; dot, faint dot, small and large sparkle
	INCBIN "gfx/tilesets/pond/stars.2bpp"
	assert @ - PondStarGFX == NUM_POND_SKY_TILES tiles, "stars.png must be four 8x8 tiles"
PondShootingStarGFX: ; dot, head, two pieces of the tail
	INCBIN "gfx/tilesets/pond/shooting_star.2bpp"
	assert @ - PondShootingStarGFX == NUM_POND_SKY_TILES tiles, "shooting_star.png must be four 8x8 tiles"
	assert NUM_POND_SKY_TILES <= $f8 - WEATHER_TILE, "The pond sky overflows into the emote tiles at $f8"

PondRippleGFX: ; in the same bank as AnimatePondRipples, for the DMA
	INCBIN "gfx/tilesets/pond/rain_ripples.2bpp"
	assert @ - PondRippleGFX == POND_RIPPLE_STEPS * POND_RIPPLE_TILES tiles, "rain_ripples.png must be 32 pixels wide, with 32 rows for each step"


; Copies of the tilesets' blocks for the maps with a pond.

MACRO set_pond_tile
; \1 = number of tiles, \2 = first tile
	for t, \2, \2 + \1
		DEF pond_tile_{d:pond_tiles} = t
		DEF pond_tiles += 1
	endr
ENDM

MACRO is_pond_water
; \1 = TRUE if tile \2 of the blocks is water, or a lily pad
	DEF next_attr = STRBYTE(#pond_attributes, \2)
	DEF next_tile = STRBYTE(#pond_metatiles, \2)
	DEF \1 = (next_attr & PALETTE_MASK) == PAL_BG_WATER
	if IS_JOHTO
		if (next_attr & VRAM_BANK_1) && (next_tile == $70 || next_tile == $71)
			DEF \1 = TRUE
		endc
	endc
ENDM

MACRO pond_bank
; Set \1 if the tile \2 rows and \3 columns away is in the same block, and not water
	if row + (\2) >= 0 && column + (\3) >= 0 && column + (\3) < 4
		is_pond_water next_is_water, offset + (\2) * 4 + (\3)
		if !next_is_water
			DEF \1 = TRUE
		endc
	endc
ENDM

MACRO classify_pond_tile
; Set new_tile and new_attr for tile \1 of the blocks.
	DEF offset = \1
	DEF block = offset / 16
	DEF row = offset % 16 / 4
	DEF column = offset % 4
	DEF new_tile = STRBYTE(#pond_metatiles, offset)
	DEF new_attr = STRBYTE(#pond_attributes, offset)
	DEF bank_up = FALSE
	DEF bank_left = FALSE
	DEF bank_right = FALSE
	DEF bank_up_left = FALSE
	DEF bank_up_right = FALSE
	DEF replaced = FALSE
	if IS_KANTO
		if DEF(VIRIDIAN_POND_BLOCK_{02x:block})
			DEF replaced = TRUE
			DEF offset = VIRIDIAN_POND_BLOCK_{02x:block} * 16 + offset % 16
			DEF new_tile = STRBYTE(#viridian_pond_metatiles, offset)
			DEF new_attr = STRBYTE(#viridian_pond_attributes, offset)
		endc
	endc
	if replaced
		; done
	elif new_tile == $14 && (new_attr & (VRAM_BANK_1 | PALETTE_MASK)) == PAL_BG_WATER
		pond_bank bank_up, -1, 0
		pond_bank bank_left, 0, -1
		pond_bank bank_right, 0, 1
		pond_bank bank_up_left, -1, -1
		pond_bank bank_up_right, -1, 1
		DEF new_attr = VRAM_BANK_1 | PAL_BG_WATER
		if bank_up && bank_left
			DEF new_tile = POND_SHADES + 2
		elif bank_up && bank_right
			DEF new_tile = POND_SHADES + 2
			DEF new_attr |= X_FLIP
		elif bank_up
			DEF new_tile = POND_SHADES
		elif bank_left
			DEF new_tile = POND_SHADES + 1
		elif bank_right
			DEF new_tile = POND_SHADES + 1
			DEF new_attr |= X_FLIP
		elif bank_up_right
			DEF new_tile = POND_CORNER
		elif bank_up_left
			DEF new_tile = POND_CORNER
			DEF new_attr |= X_FLIP
		else
			; Every other row of blocks moves the picture by half a block, so that
			; it doesn't repeat right below.
			DEF place = offset % 16
			if IS_JOHTO && block >= $f4
				DEF place ^= 2
			endc
			DEF new_tile = pond_tile_{d:place}
		endc
	elif IS_JOHTO
		if (new_attr & VRAM_BANK_1) && (new_tile == $70 || new_tile == $71)
			; Route 45's lily pads (ApplyRoute45LilyPalette)
			DEF new_attr = (new_attr & ~PALETTE_MASK) | PAL_BG_RED
		endc
	endc
ENDM

MACRO pond_metatiles_of
; name, constant name, metatiles, attributes
	DEF IS_JOHTO = !STRCMP("\2", "JOHTO")
	DEF IS_KANTO = !STRCMP("\2", "KANTO")
	DEF POND_SHADES = \2_POND_SHADES
	DEF POND_CORNER = \2_POND_CORNER
	DEF pond_metatiles  EQUS READFILE("data/tilesets/\3_metatiles.bin")
	DEF pond_attributes EQUS READFILE("data/tilesets/\3_attributes.bin")
	assert BYTELEN(#pond_metatiles) == BYTELEN(#pond_attributes)
	DEF pond_tiles = 0
	\3_pond_ripple_tiles set_pond_tile
	assert pond_tiles == POND_RIPPLE_TILES

SECTION "Glassy Pond \1 Metatiles", ROMX
\1PondMeta:
	for i, BYTELEN(#pond_metatiles)
		classify_pond_tile i
		db new_tile
	endr

SECTION "Glassy Pond \1 Attributes", ROMX
\1PondAttr:
	for i, BYTELEN(#pond_attributes)
		classify_pond_tile i
		db new_attr
	endr

	PURGE pond_metatiles, pond_attributes
ENDM

	DEF viridian_pond_metatiles  EQUS READFILE("data/tilesets/viridian_pond_metatiles.bin")
	DEF viridian_pond_attributes EQUS READFILE("data/tilesets/viridian_pond_attributes.bin")
	assert KANTO_POND_SHADES == $33 && KANTO_POND_CORNER == $43 && KANTO_POND_BANKS == $70

	pond_metatiles_of Johto,  JOHTO,  johto
	pond_metatiles_of Kanto,  KANTO,  kanto
	pond_metatiles_of Forest, FOREST, forest
