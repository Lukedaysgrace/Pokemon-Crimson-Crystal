LoadShucksObjectPalette::
; Elektra uses the purple slot. Nami and Scarlet use the regular blue and red
; ones.
	ld a, [wMapGroup]
	cp GROUP_SHUCKS
	jr nz, LoadKarensRoomObjectPalette
	ld a, [wMapNumber]
	cp MAP_SHUCKS
	jr nz, LoadKarensRoomObjectPalette
	; The stools use the otherwise unused rock slot in Shucks.
	ld hl, .Cushion
	ld de, wOBPals1 palette PAL_OW_ROCK color 1
	ld bc, 3 * PAL_COLOR_SIZE
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	ld hl, ShucksElektraPalette
	ld de, wOBPals1 palette PAL_OW_PURPLE
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	jp FarCopyWRAM

.Cushion:
	RGB 21, 09, 13, 14, 04, 08, 09, 02, 05 ; highlight, chair red, shadow

ShucksElektraPalette:
	RGB 31,31,31, 31,19,10, 20,01,19, 00,00,00 ; Elektra: PAL_OW_PURPLE

LoadKarensRoomObjectPalette:
; Karen's own colors go in the rock slot.
	ld a, [wMapGroup]
	cp GROUP_KARENS_ROOM
	jr nz, LoadSaffronGymObjectPalette
	ld a, [wMapNumber]
	cp MAP_KARENS_ROOM
	jr nz, LoadSaffronGymObjectPalette
	ld hl, .KarenLightBlueHair
	ld de, wOBPals1 palette PAL_OW_ROCK
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	jp FarCopyWRAM

.KarenLightBlueHair:
	RGB 31,31,31, 23,24,31, 31,19,10, 00,00,00 ; light blue hair, skin

LoadSaffronGymObjectPalette:
; The psychics in Saffron Gym and on Route 6 use the rock slot.
	ld a, [wMapGroup]
	cp GROUP_SAFFRON_GYM
	jr nz, .check_route_6
	ld a, [wMapNumber]
	cp MAP_SAFFRON_GYM
	jr z, .load
.check_route_6
	ld a, [wMapGroup]
	cp GROUP_ROUTE_6
	ret nz
	ld a, [wMapNumber]
	cp MAP_ROUTE_6
	ret nz
.load
	ld hl, .PsychicFRaspberry
	ld de, wOBPals1 palette PAL_OW_ROCK
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	jp FarCopyWRAM

.PsychicFRaspberry:
	RGB 31,31,31, 31,19,10, 22,03,11, 00,00,00 ; skin, raspberry
