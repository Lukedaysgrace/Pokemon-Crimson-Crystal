; Open sea water.
; Art: gfx/tilesets/ocean/, from Polished Coral's Sunset Bay.
; tools/ocean_water/build.py generates data/ocean/ from it, along with the
; shorelines.
; The maps listed below keep their normal tileset, but load their own blocks,
; metatiles and animation table. The original maps and tilesets aren't
; changed.
; To add a map, edit the ocean_map list and the matching Ocean<Map>Blocks
; INCBIN. It must use the Kanto, Johto or Johto Modern tileset.


SECTION "Ocean Water Trampoline", ROM0

OceanWaterAnimTrampoline::
; e = OCEAN_ANIM_*. Called from _AnimateTileset in VBlank.
	ldh a, [hROMBank]
	push af
	ld a, BANK(_AnimateOceanWater)
	rst Bankswitch
	call _AnimateOceanWater
	pop af
	rst Bankswitch
	ret


SECTION "Ocean Water", ROMX

MACRO ocean_map
; map constant, map name (its blocks come from data/ocean/<name>.ablk)
	map_id \1
	dba Ocean\2Blocks
	dba \2_Blocks       ; the original blocks, to find connection strips
	dw Ocean\2Fixes     ; where they differ (data/ocean/<name>.fix)
ENDM
DEF OCEAN_MAP_ENTRY_LENGTH EQU 10

OceanMaps:
	ocean_map PALLET_TOWN,     PalletTown
	ocean_map ROUTE_21,        Route21
	ocean_map CINNABAR_ISLAND, CinnabarIsland
	ocean_map ROUTE_20,        Route20
	ocean_map ROUTE_19,        Route19
	ocean_map OLIVINE_CITY,    OlivineCity
	ocean_map ROUTE_40,        Route40
	ocean_map ROUTE_41,        Route41
	ocean_map CIANWOOD_CITY,   CianwoodCity
	db -1

IsOceanMap:
; Return carry and hl = the map's ocean block pointer if it is open sea.
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
IsOceanMapBC:
; b, c = map group and number. Returns hl = its ocean blocks (dba), original
; blocks (dba) and fix list (dw).
	ld hl, OceanMaps
.loop
	ld a, [hli]
	cp -1
	ret z ; nc
	cp b
	ld a, [hli]
	jr nz, .next
	cp c
	jr z, .found
.next
rept OCEAN_MAP_ENTRY_LENGTH - 2
	inc hl
endr
	jr .loop
.found
	scf
	ret

; Scratch for OceanMapBlocks (the math registers; nothing here multiplies).
DEF hOceanBank      EQUS "hProduct"
DEF hOceanRows      EQUS "hProduct + 1"
DEF hOceanCols      EQUS "hProduct + 2"
DEF hOceanSrcStride EQUS "hProduct + 3"
DEF hOceanDir       EQUS "hProduct + 4"

OceanMapBlocks::
; Called once a map's blocks are loaded. Fixes two places the map loader
; misses:
; - Strips of neighbors with the same tileset should use their ocean blocks.
; - SaveScreen restores the original blocks after a map connection.
	farcall ApplyPondBlocks
	call IsOceanMap
	ret nc
	push hl
	ld hl, wNorthMapConnection
	ld c, 0
.connections
	push hl
	push bc
	call OceanConnectionStrip
	pop bc
	pop hl
	ld de, wSouthMapConnection - wNorthMapConnection
	add hl, de
	inc c
	ld a, c
	cp 4
	jr c, .connections
	pop hl

; fix list: dw block offset in wOverworldMapBlocks, db original, db open sea
	ld de, 6
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
.fix
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	cp $ff
	ret z
	push hl
	ld hl, wOverworldMapBlocks
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld a, [de]
	cp [hl] ; still the original block?
	inc hl
	ld a, [hli] ; (neither touches the flags)
	jr nz, .fix
	ld [de], a
	jr .fix

OceanConnectionStrip:
; hl = connection struct (wNorth/South/West/EastMapConnection),
; c = 0 north, 1 south, 2 west, 3 east.
	ld a, c
	ldh [hOceanDir], a
	ld a, [hli]
	cp $ff
	ret z
	ld b, a
	ld a, [hli]
	ld c, a
	push hl ; strip pointer
	push bc
	call GetAnyMapTileset
	ld d, a
	pop bc
	ld a, [wMapTileset]
	cp d
	jr nz, .no
	call IsOceanMapBC
	jr nc, .no
	ld a, [hli]
	ldh [hOceanBank], a
	ld e, [hl]
	inc hl
	ld d, [hl] ; de = open-sea blocks
	inc hl
	inc hl
	ld a, [hli]
	ld c, a
	ld b, [hl] ; bc = original blocks
	pop hl
	ld a, [hli]
	sub c
	ld c, a
	ld a, [hli]
	sbc b
	ld b, a ; bc = strip pointer - original blocks
	push hl
	ld h, d
	ld l, e
	add hl, bc
	ld b, h
	ld c, l ; bc = the same place in the open-sea blocks
	pop hl
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a ; de = strip location
	ld a, [hli] ; strip length
	push af
	ld a, [hl] ; connected map width
	ldh [hOceanSrcStride], a
	pop af
	ld h, b
	ld l, c
	ld c, a
	ldh a, [hOceanDir]
	cp 2
	jr nc, .columns
; north/south: three rows of [length] blocks
	ld a, 3
	ldh [hOceanRows], a
	ld a, c
	ldh [hOceanCols], a
	jr CopyOceanBlockRect

.columns
; west/east: [length] rows of three blocks
	ld a, c
	ldh [hOceanRows], a
	ld a, 3
	ldh [hOceanCols], a
	jr CopyOceanBlockRect

.no
	pop hl
	ret

CopyOceanBlockRect:
; Copy [hOceanRows] rows of [hOceanCols] blocks from [hOceanBank]:hl (rows
; [hOceanSrcStride] apart) to de (rows wMapWidth + 6 apart).
	ldh a, [hOceanRows]
	and a
	ret z
	ldh a, [hOceanCols]
	and a
	ret z
.row
	push hl
	push de
	ldh a, [hOceanCols]
	ld b, a
.col
	ldh a, [hOceanBank]
	call GetFarByte
	ld [de], a
	inc hl
	inc de
	dec b
	jr nz, .col
	pop de
	pop hl
	ldh a, [hOceanSrcStride]
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [wMapWidth]
	add 6
	add e
	ld e, a
	adc d
	sub e
	ld d, a
	ldh a, [hOceanRows]
	dec a
	ldh [hOceanRows], a
	jr nz, .row
	ret

ApplyOceanBlocks::
; Called from CopyMapPartialAndAttributes, before the blocks are loaded.
	call IsOceanMap
	ret nc
	ld a, [hli]
	ld [wMapBlocksBank], a
	ld a, [hli]
	ld [wMapBlocksPointer], a
	ld a, [hl]
	ld [wMapBlocksPointer + 1], a
	ret

; tileset, ocean metatiles, collision, attributes, animation table
MACRO ocean_tileset
	db \1
	dba \2Meta, \2Coll, \2Attr
	dw \3
ENDM

OceanTilesets:
	ocean_tileset TILESET_KANTO,        TilesetKantoOcean,       TilesetKantoOceanAnim
	ocean_tileset TILESET_JOHTO,        TilesetJohtoOcean,       TilesetJohtoOceanAnim
	ocean_tileset TILESET_JOHTO_MODERN, TilesetJohtoModernOcean, TilesetJohtoModernOceanAnim
	db -1

	assert wTilesetCollisionBank == wTilesetBlocksBank + 3
	assert wTilesetAttributesBank == wTilesetBlocksBank + 6
	assert wTilesetAnim == wTilesetBlocksBank + 9

ApplyOceanTileset::
; Called from LoadTileset. The animation table may have another length, so
; restart it.
	xor a
	ldh [hTileAnimFrame], a
	farcall ApplyGlassyPondTileset
	call IsOceanMap
	ret nc
	ld a, [wMapTileset]
	ld c, a
	ld hl, OceanTilesets
.find
	ld a, [hli]
	cp -1
	ret z
	cp c
	jr z, .found
	ld de, 11
	add hl, de
	jr .find
.found
	ld de, wTilesetBlocksBank
	ld c, 11
.copy
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .copy
	ret

ApplyOceanPalette::
; Called after the outdoor palettes are loaded. Water color 0 (foam and wet
; sand) becomes the map's sand color.
	call IsOceanMap
	ret nc
	ld a, [wTimeOfDayPalset]
	cp DARKNESS_PALSET
	ret z
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1 palette PAL_BG_GRAY color 0
	ld de, wBGPals1 palette PAL_BG_WATER color 0
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	pop af
	ldh [rSVBK], a
	ret

; Where each tileset keeps the 9 ocean tiles: number of tiles, VRAM bank,
; first VRAM tile, first tile in the step.
; Order: sea (2), shoreline (2), rock (4), east shoreline.
; Must match TILESETS in tools/ocean_water/build.py.
OceanTileSlots:
	db TILESET_KANTO
	db 4, 1, $49, 0
	db 4, 1, $54, 4
	db 1, 1, $4d, 8
	db 0
	db TILESET_JOHTO
	db 4, 1, $49, 0
	db 4, 1, $58, 4
	db 1, 1, $26, 8
	db 0
	db TILESET_JOHTO_MODERN
	db 4, 1, $49, 0
	db 4, 1, $1c, 4
	db 1, 1, $4d, 8
	db 0
	db -1

LoadOceanTiles::
; Seed the ocean VRAM slots while the LCD is off, before the map fades in.
	call IsOceanMap
	ret nc
	ld e, OCEAN_ANIM_SEA
	; fallthrough

_AnimateOceanWater:
; e = OCEAN_ANIM_SEA:  copy this frame's ocean tiles, and its sea tile to $14
; for calm water still on screen.
; e = OCEAN_ANIM_CALM: copy the calm water to the ocean tiles, for sea still
; on screen.

; No HDMA can be running here. Don't check rHDMA5, as some emulators report it
; wrong after a cancelled transfer.

	ldh a, [rVBK]
	push af
	call .animate
	pop af
	ldh [rVBK], a
	ret

.animate
	ld a, e
	and a
	jr nz, .calm

; step = timer (0 to OCEAN_ANIM_STEPS - 1)
	ld a, [wTileAnimationTimer]
	cp OCEAN_ANIM_STEPS
	jr c, .got_step
	xor a ; the timer may be past the end after leaving a calm map
.got_step
	add a
	ld e, a
	ld d, 0
	ld hl, OceanFramePointers
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl

; sea tile -> bank 0 tile $14
	xor a
	ldh [rVBK], a
	ld a, h
	ldh [rHDMA1], a
	ld a, l
	ldh [rHDMA2], a
	ld a, HIGH(vTiles2 tile $14)
	ldh [rHDMA3], a
	ld a, LOW(vTiles2 tile $14)
	ldh [rHDMA4], a
	xor a ; 1 tile
	ldh [rHDMA5], a

; find this tileset's slots
	ld a, [wMapTileset]
	ld c, a
	ld hl, OceanTileSlots
.find
	ld a, [hli]
	cp -1
	jr z, .done
	cp c
	jr z, .segments
.skip
	ld a, [hli]
	and a
	jr z, .find
	inc hl
	inc hl
	inc hl
	jr .skip

.segments
.segment
	ld a, [hli]
	and a
	jr z, .done
	dec a
	ld b, a ; GDMA length - 1
	ld a, [hli]
	ldh [rVBK], a
	ld a, [hli]
	call .set_dest
	ld a, [hli]
	pop de ; frame
	push de
	push hl
	; source = frame + tile * 16
	swap a
	ld l, a
	and $0f
	ld h, a
	ld a, l
	and $f0
	ld l, a
	add hl, de
	ld a, h
	ldh [rHDMA1], a
	ld a, l
	ldh [rHDMA2], a
	ld a, b
	ldh [rHDMA5], a
	pop hl
	jr .segment

.done
	pop hl
	ret

.calm
; same frame order as AnimateWaterTile
	ld a, [wTileAnimationTimer]
	and %110
	swap a ; * 16
	add a ; * 32 -> frame * 64
	ld l, a
	ld h, 0
	ld de, OceanCalmFrames
	add hl, de
	ld a, 1
	ldh [rVBK], a
	ld a, h
	ldh [rHDMA1], a
	ld a, l
	ldh [rHDMA2], a
	ld a, $49
	call .set_dest
	ld a, 4 - 1 ; 4 tiles
	ldh [rHDMA5], a
	ret

.set_dest
; a = VRAM tile in vTiles2
	swap a
	ld c, a
	and $0f
	add HIGH(vTiles2)
	ldh [rHDMA3], a
	ld a, c
	and $f0
	ldh [rHDMA4], a
	ret

OceanFramePointers:
for f, OCEAN_ANIM_STEPS
	dw OceanWaterFrames + f * OCEAN_FRAME_TILES tiles
endr

	ALIGN 4 ; GDMA sources must be 16-byte aligned

OceanWaterFrames:
	INCBIN "data/ocean/frames.2bpp"
	assert @ - OceanWaterFrames == OCEAN_ANIM_STEPS * OCEAN_FRAME_TILES tiles

OceanCalmFrames:
; each calm water frame (gfx/tilesets/water/water.2bpp) four times over
for f, 4
rept 4
	INCBIN "gfx/tilesets/water/water.2bpp", f tiles, 1 tiles
endr
endr

OceanMapFixes:
; data/ocean/<name>.fix: see OceanMapBlocks
OceanPalletTownFixes:
	INCBIN "data/ocean/PalletTown.fix"
OceanRoute21Fixes:
	INCBIN "data/ocean/Route21.fix"
OceanCinnabarIslandFixes:
	INCBIN "data/ocean/CinnabarIsland.fix"
OceanRoute20Fixes:
	INCBIN "data/ocean/Route20.fix"
OceanRoute19Fixes:
	INCBIN "data/ocean/Route19.fix"
OceanOlivineCityFixes:
	INCBIN "data/ocean/OlivineCity.fix"
OceanRoute40Fixes:
	INCBIN "data/ocean/Route40.fix"
OceanRoute41Fixes:
	INCBIN "data/ocean/Route41.fix"
OceanCianwoodCityFixes:
	INCBIN "data/ocean/CianwoodCity.fix"


SECTION "Ocean Map Blocks", ROMX

OceanPalletTownBlocks:
	INCBIN "data/ocean/PalletTown.ablk"
OceanRoute21Blocks:
	INCBIN "data/ocean/Route21.ablk"
OceanCinnabarIslandBlocks:
	INCBIN "data/ocean/CinnabarIsland.ablk"
OceanRoute20Blocks:
	INCBIN "data/ocean/Route20.ablk"
OceanRoute19Blocks:
	INCBIN "data/ocean/Route19.ablk"
OceanOlivineCityBlocks:
	INCBIN "data/ocean/OlivineCity.ablk"
OceanRoute40Blocks:
	INCBIN "data/ocean/Route40.ablk"
OceanRoute41Blocks:
	INCBIN "data/ocean/Route41.ablk"
OceanCianwoodCityBlocks:
	INCBIN "data/ocean/CianwoodCity.ablk"


SECTION "Ocean Tileset Data 1", ROMX

TilesetKantoOceanMeta:
INCBIN "data/ocean/kanto_metatiles.bin"

TilesetKantoOceanAttr:
INCBIN "data/ocean/kanto_attributes.bin"

TilesetKantoOceanColl:
INCBIN "data/ocean/kanto_collision.bin"


SECTION "Ocean Tileset Data 2", ROMX

TilesetJohtoOceanMeta:
INCBIN "data/ocean/johto_metatiles.bin"

TilesetJohtoOceanAttr:
INCBIN "data/ocean/johto_attributes.bin"

TilesetJohtoOceanColl:
INCBIN "data/ocean/johto_collision.bin"


SECTION "Ocean Tileset Data 3", ROMX

TilesetJohtoModernOceanMeta:
INCBIN "data/ocean/johto_modern_metatiles.bin"

TilesetJohtoModernOceanAttr:
INCBIN "data/ocean/johto_modern_attributes.bin"

TilesetJohtoModernOceanColl:
INCBIN "data/ocean/johto_modern_collision.bin"
