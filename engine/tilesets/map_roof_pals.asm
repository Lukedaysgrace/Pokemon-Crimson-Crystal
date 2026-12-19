LoadMapRoofPalette:
; Outdoor (TOWN/ROUTE) maps use their map group's roof colors for the current
; time of day. Kept in its own section since bank2 (LoadMapPals) is full.
	ld a, [wEnvironment]
	cp TOWN
	jr z, .outside
	cp ROUTE
	ret nz
.outside
; Forest and cove map palettes own every slot, including the roof colors.
	ld a, [wMapGroup]
	cp GROUP_VIRIDIAN_FOREST
	jr nz, .check_cove_roof
	ld a, [wMapNumber]
	cp MAP_VIRIDIAN_FOREST
	ret z
.check_cove_roof
; The cove uses the roof slot for plants floating on water, so keep its
; map palette instead of replacing those colors with Olivine's roof colors.
	ld a, [wMapGroup]
	cp GROUP_OLIVINE_FISHING_COVE
	jr nz, .check_safari_roof
	ld a, [wMapNumber]
	cp MAP_OLIVINE_FISHING_COVE
	ret z
.check_safari_roof
; SAFARI ZONE NORTH gets the cove's floating plant colours in that slot for
; its lily pads (ApplySafariNorthPlantPalette).
	ld a, [wMapGroup]
	cp GROUP_SAFARI_ZONE_NORTH
	jr nz, .check_cinnabar_roof
	ld a, [wMapNumber]
	cp MAP_SAFARI_ZONE_NORTH
	ret z
.check_cinnabar_roof
; Cinnabar has no roofs in that slot: it holds the gray of Blaine's gym floor
; (maps/CinnabarIsland.pal), which the roof colors would turn red.
	ld a, [wMapGroup]
	cp GROUP_CINNABAR_ISLAND
	jr nz, .load_roof
	ld a, [wMapNumber]
	cp MAP_CINNABAR_ISLAND
	ret z
.load_roof
; roofs.pal keeps the standard 2 entries per map group (morn/day, nite) so
; map editors like Polished Map read it correctly; dusk is in roofs_dusk.pal.
	ld a, [wMapGroup]
	add a
	add a
	ld e, a
	ld d, 0 ; de = group * 4 (one entry)
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	cp NITE_F
	jr z, .nite
	jr c, .morn_day
; dusk
	ld hl, RoofDuskPals
	add hl, de
	jr .copy
.nite
	ld hl, RoofPals + 4
	jr .day_nite
.morn_day
	ld hl, RoofPals
.day_nite
	add hl, de
	add hl, de
.copy
	ld de, wBGPals1 palette PAL_BG_ROOF color 1
	ld bc, 4
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ret

RoofPals:
; 2 entries per map group: morn/day, nite
INCLUDE "gfx/tilesets/roofs.pal"

RoofDuskPals:
; 1 entry per map group: dusk
INCLUDE "gfx/tilesets/roofs_dusk.pal"
