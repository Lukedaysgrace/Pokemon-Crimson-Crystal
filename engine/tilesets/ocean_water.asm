; Open-sea water for the big stretches of ocean.
;
; Art: gfx/tilesets/ocean/water.png (open sea) and shore.png (the water
; creeping up the sand and back), both from Polished Coral's Sunset Bay and
; stepping together, plus rock.png (rocks in the sea, with the sea moving
; around them). tools/ocean_water/build.py turns them, plus the normal
; tilesets and maps, into data/ocean/ at build time. The shoreline goes on
; beach tiles with the sea directly below them (the Olivine coast, the south
; shores of islands), and, turned on its side so the water crashes in to the
; left, on beach tiles with the sea directly right of them on the maps in
; EAST_SHORE_MAPS in the build script (the Cianwood coast).
;
; Maps listed below keep their normal tileset (Kanto, Johto or Johto Modern)
; but swap in, when they load:
;   - their own block data with shoreline blocks wherever the sea runs into land
;   - metatiles/attributes/collision where calm water and rocks use the ocean
;     tiles (in VRAM, see OceanTileSlots), plus those shoreline blocks
;   - an animation table that plays the ocean frames
;   - colour 0 of the water palette set to the map's sand colour (the sea
;     otherwise uses the tileset's own water colours, like all other water)
; Neighbouring maps keep reading the original map files, and nothing in the
; normal tilesets or maps is modified, so edit those as usual.
;
; To add or remove a map: edit the ocean_map list and the matching
; Ocean<Map>Blocks INCBIN further down. The map must use one of the three
; tilesets.


SECTION "Ocean Water Trampoline", ROM0

OceanWaterAnimTrampoline::
; Jumped to from _AnimateTileset with e = OCEAN_ANIM_* (see the ocean
; animation tables in engine/tilesets/tileset_anims.asm). Stack-based bank
; switch, as for LeagueRoomAnimTrampoline: safe inside VBlank.
	ldh a, [hROMBank]
	push af
	ld a, BANK(_AnimateOceanWater)
	rst Bankswitch
	call _AnimateOceanWater
	pop af
	rst Bankswitch
	ret


SECTION "Ocean Water", ROMX

ocean_map: MACRO
; map constant, map name (its blocks come from data/ocean/<name>.ablk)
	map_id \1
	dba Ocean\2Blocks
	dba \2_Blocks       ; the original blocks, to find connection strips
	dw Ocean\2Fixes     ; where they differ (data/ocean/<name>.fix)
ENDM
OCEAN_MAP_ENTRY_LENGTH EQU 10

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
; Same for map group b, number c. hl points at the entry's ocean blocks
; (dba), followed by the original blocks (dba) and the fix list (dw).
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
hOceanBank      EQUS "hProduct"
hOceanRows      EQUS "hProduct + 1"
hOceanCols      EQUS "hProduct + 2"
hOceanSrcStride EQUS "hProduct + 3"
hOceanDir       EQUS "hProduct + 4"

OceanMapBlocks::
; Map setup (map_ocean_blocks), after the map's blocks are loaded and after
; any SaveScreen/LoadNeighboringBlockData. Makes the blocks in
; wOverworldMapBlocks match the open sea in two places the map loader
; doesn't know about:
; - Border strips: FillMapConnections reads each neighbour from its original
;   map file. When this map and an open-sea neighbour share a tileset, take
;   that strip from the neighbour's open-sea blocks instead, so its shoreline
;   shows across the edge. (Any other map can't: the extra shoreline block
;   ids only exist in the open-sea tables.)
; - After walking through a connection, SaveScreen puts back the blocks that
;   were on screen in the map you left, which held this map's original
;   blocks unless both maps are open sea. Put the open-sea ones back where
;   they differ, or those spots had no shoreline until the next full load.
;   (The same for a saved wScreenSave from before a block changed.)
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
ocean_tileset: MACRO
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
; Called from LoadTileset after the tileset header is copied.
; The animation table may change length here, so always restart it.
	xor a
	ldh [hTileAnimFrame], a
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
; Called after an outdoor tileset palette is loaded into wBGPals1.
; The sea is drawn with the tileset's normal water palette, so it has the
; same colours as every other body of water in the game, at every time of
; day. Only colour 0 (foam, and the beach the surf uncovers as it pulls back)
; is set to the map's own sand colour, so the uncovered sand matches the
; ground exactly.
	call IsOceanMap
	ret nc
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	cp DARKNESS_F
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

; Where each tileset keeps the 9 ocean tiles in VRAM. Each segment: number
; of tiles, VRAM bank, first VRAM tile, first tile of the step it starts at.
; Step order: sea left/right, shoreline left/right,
; rock top-left/top-right/bottom-left/bottom-right, shoreline facing east.
; These must match TILESETS in tools/ocean_water/build.py.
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
; e = OCEAN_ANIM_SEA:  copy this frame's ocean tiles into VRAM, and its sea
;                      tile to calm water tile $14 too (rows still on screen
;                      from a calm map you just walked from).
; e = OCEAN_ANIM_CALM: copy the calm water frame to the first four ocean
;                      tiles (rows still on screen from the sea you just left).
; Uses general-purpose DMA so each group of tiles changes in one go.

; This runs in VBlank (or with the LCD off), when no HBlank DMA can be in
; flight: the main-thread HDMA copies all start and finish (or stop) on
; visible lines. Don't test rHDMA5 for one here. Several emulators (mGBA
; among them) read bit 7 back as 0 after the overworld's HDMA copies stop a
; transfer early, which made this skip every frame - e.g. after the Fly
; landing - until the next map load ran a general DMA.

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
	xor a ; just arrived from a calm map: its timer may be past the end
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
