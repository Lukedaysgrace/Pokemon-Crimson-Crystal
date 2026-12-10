LoadShucksObjectPalette::
; Elektra wears the hair and outfit colours of her battle pic, with the
; standard skin tone from gfx/overworld/npc_sprites.pal. She uses the purple
; slot, which the FAT_GUY dancer and a Friday COOLTRAINER_F also use.
; Nami and Scarlet use the regular blue and red palettes, leaving the tree
; and rock slots free for the party follower's colors.
	ld a, [wMapGroup]
	cp GROUP_SHUCKS
	jr nz, LoadKarensRoomObjectPalette
	ld a, [wMapNumber]
	cp MAP_SHUCKS
	jr nz, LoadKarensRoomObjectPalette
	ld hl, ShucksElektraPalette
	ld de, wOBPals1 palette PAL_OW_PURPLE
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	jp FarCopyWRAM

ShucksElektraPalette:
	RGB 31,31,31, 31,19,10, 20,01,19, 00,00,00 ; Elektra: PAL_OW_PURPLE

LoadKarensRoomObjectPalette:
; Karen's Room has no rock-paletted objects, so its OBJ rock slot holds
; Karen's own palette: light blue hair (color 1), skin (color 2), black.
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
; Saffron Gym has no rock-paletted objects, so its OBJ rock slot holds the
; female psychics' colours from psychic_f.png: standard skin, raspberry.
; Route 6 also has no other rock-paletted objects, so its meditating
; psychic (Lotus) gets the same raspberry there.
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
