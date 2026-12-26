LoadMapRoofPalette:
; Outdoor maps use their map group's roof colors for the time of day.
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
; The cove uses this palette for water plants.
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
; Cinnabar uses this palette for Blaine's gym floor.
	ld a, [wMapGroup]
	cp GROUP_CINNABAR_ISLAND
	jr nz, .load_roof
	ld a, [wMapNumber]
	cp MAP_CINNABAR_ISLAND
	ret z
.load_roof
; roofs.pal only has two entries per group, for map editors. Dusk is in
; roofs_dusk.pal.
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
	jp FarCopyWRAM

RoofPals:
; 2 entries per map group: morn/day, nite
INCLUDE "gfx/tilesets/roofs.pal"

RoofDuskPals:
; 1 entry per map group: dusk
INCLUDE "gfx/tilesets/roofs_dusk.pal"
