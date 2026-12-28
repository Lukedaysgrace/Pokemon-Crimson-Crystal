; Map-specific OBJ palettes, loaded after the time of day ones.

LoadDanceTheatreObjectPalette:
; The Dance Theatre has no rocks, so Yumi's pink kimono uses their palette.
; Zuki's charcoal kimono replaces brown, which nobody else there uses.
	call LoadHotelKitchenObjectPalette
	ld a, [wMapGroup]
	cp GROUP_DANCE_THEATRE
	ret nz
	ld a, [wMapNumber]
	cp MAP_DANCE_THEATRE
	ret nz
	ld hl, DanceTheatrePinkPalette
	ld de, wOBPals1 palette PAL_OW_ROCK
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	ld hl, DanceTheatreCharcoalPalette
	ld de, wOBPals1 palette PAL_OW_BROWN
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	jp FarCopyWRAM

DanceTheatrePinkPalette:
	RGB 31,31,31, 31,19,10, 24,04,15, 00,00,00

DanceTheatreCharcoalPalette:
	RGB 31,31,31, 31,19,10, 11,11,14, 00,00,00

LoadHotelKitchenObjectPalette:
; So do the Celadon Hotel's chefs.
	ld a, [wMapGroup]
	cp GROUP_CELADON_HOTEL_KITCHEN
	jr nz, LoadCardClubObjectPalette
	ld a, [wMapNumber]
	cp MAP_CELADON_HOTEL_KITCHEN
	ret nz
	ld hl, HotelKitchenChefPalette
	ld de, wOBPals1 palette PAL_OW_ROCK
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	jp FarCopyWRAM

LoadCardClubObjectPalette:
; Nor have the card clubs: TCG's characters in white (PAL_NPC_ROCK) get skin.
	ld a, [wMapGroup]
	cp GROUP_TCG_ROCK_CLUB
	ret nz
	ld hl, CardClubWhitePalette
	ld de, wOBPals1 palette PAL_OW_ROCK
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	jp FarCopyWRAM

CardClubWhitePalette:
	RGB 31,31,31, 31,19,10, 27,27,29, 00,00,00

HotelKitchenChefPalette:
	RGB 31,31,31, 31,19,10, 21,21,21, 00,00,00

LoadRoute4MewPalette:
; So does the party Mew on Route 4.
	ld a, [wMapGroup]
	cp GROUP_ROUTE_4
	ret nz
	ld a, [wMapNumber]
	cp MAP_ROUTE_4
	ret nz
	ld hl, .Pink
	ld de, wOBPals1 palette PAL_OW_ROCK
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	jp FarCopyWRAM
.Pink
	RGB 31,31,31, 31,26,30, 31,17,26, 18,4,13

LoadApricornTreeObjectPalette:
; Apricorns in colors that no OBJ palette has use the rock palette.
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	ld hl, ApricornTreeObjectPalettes
.loop
	ld a, [hli]
	cp -1
	ret z
	cp b
	jr nz, .next
	ld a, [hl]
	cp c
	jr z, .found
.next
	inc hl
	inc hl
	inc hl
	jr .loop

.found
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wOBPals1 palette PAL_OW_ROCK
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	jp FarCopyWRAM

ApricornTreeObjectPalettes:
	db GROUP_ROUTE_37, MAP_ROUTE_37
	dw .Black
	db GROUP_ROUTE_42, MAP_ROUTE_42
	dw .PinkYellow
	db GROUP_AZALEA_TOWN, MAP_AZALEA_TOWN
	dw .White
	db -1 ; end

; Colour 0 is transparent for sprites.
.Black: ; BLK APRICORN
	RGB 31,31,31, 23,23,23, 10,10,10, 00,00,00
.White: ; WHT APRICORN
	RGB 31,31,31, 31,31,31, 26,26,26, 00,00,00
.PinkYellow:
; Route 42 has one slot for two apricorns: pink uses color 2, yellow color 1.
	RGB 31,31,31, 30,27,08, 27,07,16, 00,00,00

LoadFlyLeafPalette::
; The follower may have borrowed PAL_OW_TREE, so restore it for the Fly
; leaves. RestoreFlyLeafSlot undoes this.
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	ld hl, MapObjectPals + PAL_OW_TREE palettes
	ld bc, 8 palettes
	call AddNTimes
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld de, wOBPals1 palette PAL_OW_TREE
	ld bc, 1 palettes
	ld a, BANK(MapObjectPals)
	call FarCopyBytes
	pop af
	ldh [rSVBK], a
	ret

RestoreFlyLeafSlot::
; The caller applies wOBPals1.
	call LoadFlyLeafPalette
	farcall FollowerApplyColors
	ret
