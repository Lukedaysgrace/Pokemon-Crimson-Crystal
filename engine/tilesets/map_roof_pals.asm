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
	jr nz, .load_roof
	ld a, [wMapNumber]
	cp MAP_OLIVINE_FISHING_COVE
	ret z
.load_roof
; Each map group has 3 roof entries (morn/day, nite, dusk) of 4 bytes each.
	ld a, [wMapGroup]
	add a
	add a
	ld e, a
	ld d, 0
	ld hl, RoofPals
	add hl, de
	add hl, de
	add hl, de
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	cp NITE_F
	ld de, 4
	jr z, .nite
	jr c, .morn_day
; dusk
	add hl, de
.nite
	add hl, de
.morn_day
	ld de, wBGPals1 palette PAL_BG_ROOF color 1
	ld bc, 4
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ret

RoofPals:
; 3 entries per map group: morn/day, nite, dusk
INCLUDE "gfx/tilesets/roofs.pal"
