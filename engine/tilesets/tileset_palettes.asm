LoadSpecialMapPalette:
; Flash darkness: maps marked IN_DARKNESS are pitch black until Flash is used.
	call GetMapTimeOfDay
	bit IN_DARKNESS_F, a
	jr z, .not_dark
	ld a, [wStatusFlags]
	bit STATUSFLAGS_FLASH_F, a
	jr nz, .not_dark
	call LoadDarknessPalette
	scf
	ret

.not_dark
	ld a, [wMapTileset]
	cp TILESET_POKECOM_CENTER
	jp z, .pokecom_2f
	cp TILESET_BATTLE_TOWER
	jp z, .battle_tower
	cp TILESET_ICE_PATH
	jp z, .ice_path
	cp TILESET_HOUSE
	jp z, .house
	cp TILESET_RADIO_TOWER
	jp z, .radio_tower
	cp TILESET_MANSION
	jp z, .mansion_mobile
	cp TILESET_JOHTO
	jp z, .johto
	cp TILESET_JOHTO_MODERN
	jp z, .johto_modern
	cp TILESET_KANTO
	jp z, .kanto
	cp TILESET_SHUCKS
	jp z, .shucks
	cp TILESET_TRIAD_LOUNGE
	jp z, .triad_club
	cp TILESET_TRIAD_VAULT
	jp z, .triad_club
	cp TILESET_VOLCANO_GYM
	jp z, .volcano_gym
	cp TILESET_HOTEL
	jp z, .hotel
	cp FIRST_THEMED_GYM_TILESET
	jr c, .not_themed_gym
	cp LAST_THEMED_GYM_TILESET + 1
	jp c, .themed_gym
.not_themed_gym
	sub TILESET_KOGAS_ROOM
	cp NUM_LEAGUE_PALETTE_TILESETS ; Elite Four chambers and Cerulean Gym
	jp nc, .do_nothing
	farcall LoadLeagueRoomPalette
	scf
	ret

.johto
	ld hl, JohtoTilesetPalette
	ld a, [wMapGroup]
	cp GROUP_OLIVINE_FISHING_COVE
	jr nz, .load_outdoor_timeofday
	ld a, [wMapNumber]
	cp MAP_OLIVINE_FISHING_COVE
	jr nz, .load_outdoor_timeofday
	ld hl, OlivineFishingCovePalette
	jr .load_outdoor_timeofday

.johto_modern
	ld hl, JohtoModernTilesetPalette
	jr .load_outdoor_timeofday

.kanto
	ld a, [wMapGroup]
	cp GROUP_VIRIDIAN_FOREST
	jr nz, .ordinary_kanto
	ld a, [wMapNumber]
	cp MAP_VIRIDIAN_FOREST
	jr nz, .ordinary_kanto
	; Keep the map editor's custom forest colors at every time of day.
	ld hl, ViridianForestPalette
	jr .copy_outdoor_palette
.ordinary_kanto
	ld a, [wMapGroup]
	cp GROUP_CINNABAR_ISLAND
	jr nz, .plain_kanto
	ld a, [wMapNumber]
	cp MAP_CINNABAR_ISLAND
	jr nz, .plain_kanto
	; Blaine's gym gray in the roof slot (maps/CinnabarIsland.pal)
	ld hl, CinnabarIslandPalette
	jr .load_outdoor_timeofday
.plain_kanto
	ld hl, KantoTilesetPalette
.load_outdoor_timeofday
; Only override outdoor maps (TOWN / ROUTE); anything else uses the default.
	ld a, [wEnvironment]
	and 7
	cp TOWN
	jr z, .outdoor_ok
	cp ROUTE
	jr z, .outdoor_ok
	jp .do_nothing
.outdoor_ok
; hl = base palette; add (time of day) * 8 palettes.
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	swap a ; * 16
	add a  ; * 32
	add a  ; * 64 (8 palettes)
	add a, l
	ld l, a
	adc a, h
	sub l
	ld h, a
.copy_outdoor_palette
	ld de, wBGPals1
	ld bc, 8 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	farcall ApplyOceanPalette ; open-sea maps: sand-coloured foam on the normal water palette
	farcall ApplyGlassyPondPalette ; glassy ponds: still water in colour 0, under the cloud reflections
	call ApplyPuddlePalettes
	call ApplySafariNorthPlantPalette
	farcall LoadGoldenrodStreetlightPalette
	scf
	ret

.pokecom_2f
	call LoadPokeComPalette
	scf
	ret

.battle_tower
	call LoadBattleTowerPalette
	scf
	ret

.ice_path
	ld a, [wEnvironment]
	and $7
	cp INDOOR ; Hall of Fame
	jr z, .do_nothing
	call LoadIcePathPalette
	scf
	ret

.house
	call LoadHousePalette
	scf
	ret

.radio_tower
	call LoadRadioTowerPalette
	scf
	ret

.mansion_mobile
	call LoadMansionPalette
	scf
	ret

.shucks
	farcall LoadShucksPalette
	scf
	ret

.triad_club
	farcall LoadTriadClubPalette
	scf
	ret

.volcano_gym
	farcall LoadVolcanoGymPalette
	scf
	ret

.hotel
	farcall LoadHotelPalette
	scf
	ret

.themed_gym
	farcall LoadThemedGymPalette
	scf
	ret

.do_nothing
	and a
	ret

; Puddle blocks draw the ground around the water in their own palette, so
; the ground at their edges matches the blocks around them. This sets that
; palette up on the maps that have puddles. Everything is copied from the
; palettes just loaded, so it follows johto.pal / johto_modern.pal /
; kanto.pal at every time of day, and the weather tint (which treats colours
; 1-3 alike) still keeps the edges matching.
;  - Path puddles use the water palette, with the grey dots of the dirt path
;    in colour 3. Water itself only uses colours 0-2 on these maps (and on the
;    edges of their neighbours that show on screen), so colour 3 is set to
;    the dot grey (gray colour 1).
;  - Grass puddles (Lake of Rage) use the red slot, unused there, set to the
;    three grass colours plus the puddle's water (water colour 1). Their rim
;    is drawn in the darkest grass colour.
;  - The SAFARI ZONE needs its red slot (entrance mat, pink trees), so its
;    grass puddles are block $F0, a copy of $D7 in the yellow slot, which gets
;    the same colours (PUDDLES_GRASS_YELLOW).
; A map listed here must not use the colour it gives up (see above), or show
; another map's edge that does; Route 43 is the one exception, handled by
; UpdateRoute43PuddlePalette.

DEF PUDDLES_PATH  EQU 0
DEF PUDDLES_GRASS EQU 1
DEF PUDDLES_GRASS_YELLOW EQU 2

puddle_map: MACRO
; map, PUDDLES_* type
	map_id \1
	db \2
ENDM

PuddlePaletteMaps:
	; Johto
	puddle_map ROUTE_43,      PUDDLES_PATH
	puddle_map ROUTE_33,      PUDDLES_PATH
	puddle_map AZALEA_TOWN,   PUDDLES_PATH
	puddle_map LAKE_OF_RAGE,  PUDDLES_GRASS
	puddle_map SAFARI_ZONE,       PUDDLES_GRASS_YELLOW
	puddle_map SAFARI_ZONE_NORTH, PUDDLES_GRASS_YELLOW
	; Kanto
	puddle_map PALLET_TOWN,   PUDDLES_PATH
	puddle_map VIRIDIAN_CITY, PUDDLES_PATH
	puddle_map PEWTER_CITY,   PUDDLES_PATH
	puddle_map CERULEAN_CITY, PUDDLES_PATH
	puddle_map FUCHSIA_CITY,  PUDDLES_PATH
	db -1

; Route 43 runs straight into Mahogany Town, whose snowy trees need water
; colour 3 to stay black. From this row down, Mahogany's top edge can be on
; screen, and the southern puddle (block row 22) no longer can.
DEF ROUTE_43_MAHOGANY_VIEW_Y EQU 50

ApplySafariNorthPlantPalette:
; SAFARI ZONE NORTH's lily pads ($BE-$C0) draw in the roof slot, like the
; OLIVINE FISHING COVE's, so that slot gets the cove's floating plant colours
; for the current time of day (LoadMapRoofPalette leaves it alone there).
; The flowers share the slot, so they look like the cove's flowers too.
	ld a, [wMapGroup]
	cp GROUP_SAFARI_ZONE_NORTH
	ret nz
	ld a, [wMapNumber]
	cp MAP_SAFARI_ZONE_NORTH
	ret nz
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	swap a ; * 16
	add a  ; * 32
	add a  ; * 64 (8 palettes)
	ld hl, OlivineFishingCovePalette + PAL_BG_ROOF palettes
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld de, wBGPals1 palette PAL_BG_ROOF
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	jp FarCopyWRAM

ApplyPuddlePalettes:
; (wMapGroup, wMapNumber and wYCoord are in another WRAM bank than wBGPals1,
; so everything that reads them happens before switching banks.)
	call GetPuddleMapType
	ret c
	cp PUDDLES_GRASS
	jr z, .grass
	cp PUDDLES_GRASS_YELLOW
	jr z, .grass_yellow
	call Route43ShowsMahogany
	ret c
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1 palette PAL_BG_GRAY color 1
	ld de, wBGPals1 palette PAL_BG_WATER color 3
	call .CopyColor
	jr .done

.grass_yellow
	ld de, wBGPals1 palette PAL_BG_YELLOW color 0
	jr .grass_slot
.grass
	ld de, wBGPals1 palette PAL_BG_RED color 0
.grass_slot
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1 palette PAL_BG_GREEN color 0
	call .CopyColor
	call .CopyColor
	call .CopyColor
	ld hl, wBGPals1 palette PAL_BG_WATER color 1
	call .CopyColor
.done
	pop af
	ldh [rSVBK], a
	ret

.CopyColor:
rept PAL_COLOR_SIZE
	ld a, [hli]
	ld [de], a
	inc de
endr
	ret

GetPuddleMapType:
; Return the current map's PUDDLES_* type in a, or carry if it has none.
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	ld hl, PuddlePaletteMaps
.loop
	ld a, [hli]
	cp -1
	jr z, .none
	cp b
	jr nz, .next
	ld a, [hl]
	cp c
	jr nz, .next
	inc hl
	ld a, [hl]
	and a
	ret

.next
	inc hl
	inc hl
	jr .loop

.none
	scf
	ret

Route43ShowsMahogany:
; Carry if this is Route 43 and Mahogany Town's edge can be on screen.
	ld a, [wMapGroup]
	cp GROUP_ROUTE_43
	jr nz, .no
	ld a, [wMapNumber]
	cp MAP_ROUTE_43
	jr nz, .no
	ld a, [wYCoord]
	cp ROUTE_43_MAHOGANY_VIEW_Y
	ccf
	ret

.no
	and a
	ret

UpdateRoute43PuddlePalette::
; Called every overworld frame on Route 43's map group. Gives water colour 3
; the path dots' grey while the puddles can be on screen and back its own
; black while Mahogany Town's edge can be, rebuilding the shown palettes
; only when that changes.
	ld a, [wMapNumber]
	cp MAP_ROUTE_43
	ret nz
	ld a, [wEnvironment]
	and 7
	cp ROUTE
	ret nz
	ld de, wBGPals1 palette PAL_BG_GRAY color 1
	call Route43ShowsMahogany
	jr nc, .got_color
	ld de, wBGPals1 palette PAL_BG_GRAY color 3 ; the same black as water's own
.got_color
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1 palette PAL_BG_WATER color 3
	ld a, [de]
	cp [hl]
	jr nz, .change
	inc de
	inc hl
	ld a, [de]
	cp [hl]
	jr z, .unchanged
	dec de
	dec hl
.change
	ld a, [de]
	ld [hli], a
	inc de
	ld a, [de]
	ld [hl], a
	pop af
	ldh [rSVBK], a
	farcall _RebuildTimePalBuffers
	ret

.unchanged
	pop af
	ldh [rSVBK], a
	ret

LoadPokeComPalette:
	ld a, BANK(wBGPals1)
	ld de, wBGPals1
	ld hl, PokeComPalette
	ld bc, 8 palettes
	call FarCopyWRAM
	ret

PokeComPalette:
INCLUDE "gfx/tilesets/pokecom_center.pal"

LoadBattleTowerPalette:
	ld a, BANK(wBGPals1)
	ld de, wBGPals1
	ld hl, BattleTowerPalette
	ld bc, 8 palettes
	call FarCopyWRAM
	ret

BattleTowerPalette:
INCLUDE "gfx/tilesets/battle_tower.pal"

LoadIcePathPalette:
	ld a, BANK(wBGPals1)
	ld de, wBGPals1
	ld hl, IcePathPalette
	ld bc, 8 palettes
	call FarCopyWRAM
	ret

IcePathPalette:
INCLUDE "gfx/tilesets/ice_path.pal"

LoadHousePalette:
	ld a, BANK(wBGPals1)
	ld de, wBGPals1
	ld hl, HousePalette
	ld bc, 8 palettes
	call FarCopyWRAM
	ret

HousePalette:
INCLUDE "gfx/tilesets/house.pal"

LoadRadioTowerPalette:
	ld a, BANK(wBGPals1)
	ld de, wBGPals1
	ld hl, RadioTowerPalette
	ld bc, 8 palettes
	call FarCopyWRAM
	ret

RadioTowerPalette:
INCLUDE "gfx/tilesets/radio_tower.pal"

MansionPalette1:
INCLUDE "gfx/tilesets/mansion_1.pal"

LoadMansionPalette:
	ld a, BANK(wBGPals1)
	ld de, wBGPals1
	ld hl, MansionPalette1
	ld bc, 8 palettes
	call FarCopyWRAM
	ld a, BANK(wBGPals1)
	ld de, wBGPals1 palette PAL_BG_YELLOW
	ld hl, MansionPalette2
	ld bc, 1 palettes
	call FarCopyWRAM
	ld a, BANK(wBGPals1)
	ld de, wBGPals1 palette PAL_BG_WATER
	ld hl, MansionPalette1 palette 6
	ld bc, 1 palettes
	call FarCopyWRAM
	ld a, BANK(wBGPals1)
	ld de, wBGPals1 palette PAL_BG_ROOF
	ld hl, MansionPalette1 palette 8
	ld bc, 1 palettes
	call FarCopyWRAM
	ret

MansionPalette2:
INCLUDE "gfx/tilesets/mansion_2.pal"

JohtoTilesetPalette:
INCLUDE "gfx/tilesets/johto.pal"

OlivineFishingCovePalette:
INCLUDE "maps/OlivineFishingCove.pal"

JohtoModernTilesetPalette:
INCLUDE "gfx/tilesets/johto_modern.pal"

KantoTilesetPalette:
INCLUDE "gfx/tilesets/kanto.pal"

ViridianForestPalette:
INCLUDE "maps/ViridianForest.pal"

CinnabarIslandPalette:
INCLUDE "maps/CinnabarIsland.pal"

LoadDarknessPalette:
	ld a, BANK(wBGPals1)
	ld de, wBGPals1
	ld hl, DarknessPalette
	ld bc, 8 palettes
	jp FarCopyWRAM

DarknessPalette:
INCLUDE "gfx/tilesets/darkness.pal"

LoadSpecialNPCPalette:
; Flash darkness: load the pitch-black NPC palettes (from LoadMapPals).
	call GetMapTimeOfDay
	bit IN_DARKNESS_F, a
	ret z
	ld a, [wStatusFlags]
	bit STATUSFLAGS_FLASH_F, a
	ret nz
	ld a, BANK(wOBPals1)
	ld de, wOBPals1
	ld hl, NPCDarknessPalette
	ld bc, 8 palettes
	jp FarCopyWRAM

NPCDarknessPalette:
INCLUDE "gfx/overworld/npc_sprites_darkness.pal"
