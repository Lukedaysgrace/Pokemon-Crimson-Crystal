DEF POKEPIC_LEFT   EQU 6
DEF POKEPIC_TOP    EQU 4
DEF POKEPIC_RIGHT  EQU 14
DEF POKEPIC_BOTTOM EQU 13

Pokepic::
	ld hl, PokepicMenuHeader
	call CopyMenuHeader
	call MenuBox
	call UpdateSprites
	; The picture isn't in yet, so Pokepic_ClipOAM can't recognize the box:
	; hide what overlaps it now, before the empty box reaches the screen.
	call Pokepic_HideOAM
	call ApplyTilemap
	ld b, SCGB_POKEPIC
	call GetSGBLayout
	xor a
	ldh [hBGMapMode], a
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	call GetBaseData
	xor a ; no individual mon: show the default appearance
	ldh [hMonPicFemaleForm], a
	ld de, vTiles1
	predef GetMonFrontpic
	ld a, [wMenuBorderTopCoord]
	inc a
	ld b, a
	ld a, [wMenuBorderLeftCoord]
	inc a
	ld c, a
	call Coord2Tile
	ld a, $80
	ldh [hGraphicStartTile], a
	lb bc, 7, 7
	predef PlaceGraphic
	call WaitBGMap
	ret

ClosePokepic::
	ld hl, PokepicMenuHeader
	call CopyMenuHeader
	call ClearMenuBoxInterior
	call WaitBGMap
	call GetMemSGBLayout
	; Pokepic borrowed the text palette for the mon's colors; put it back.
	ldh a, [hCGB]
	and a
	jr z, .no_cgb
	farcall LoadOW_BGPal7
	farcall ApplyPals
	farcall ApplyWeatherTint
	ld a, TRUE
	ldh [hCGBPalUpdate], a
.no_cgb
	xor a
	ldh [hBGMapMode], a
	call OverworldTextModeSwitch
	call ApplyTilemap
	call UpdateSprites
	call LoadStandardFont
	ret

PokepicMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords POKEPIC_LEFT, POKEPIC_TOP, POKEPIC_RIGHT, POKEPIC_BOTTOM
	dw NULL
	db 1 ; default option

Pokepic_ClipOAM::
; Farcalled at the end of _UpdateSprites. The player, NPCs, followers and
; weather are OAM, which draws over the background, so hide any that overlap
; an open Pokepic box: it shows only the Pokemon. The box is recognized from
; the tilemap (its frame corners and the picture's first tile), so nothing
; has to remember it is up: closepokepic, closetext or a new screen ends it.
	ld a, [wTileMap + POKEPIC_TOP * SCREEN_WIDTH + POKEPIC_LEFT]
	cp "┌"
	ret nz
	ld a, [wTileMap + POKEPIC_BOTTOM * SCREEN_WIDTH + POKEPIC_RIGHT]
	cp "┘"
	ret nz
	ld a, [wTileMap + (POKEPIC_TOP + 1) * SCREEN_WIDTH + POKEPIC_LEFT + 1]
	cp $80 ; hGraphicStartTile of the picture
	ret nz
	; fallthrough

Pokepic_HideOAM:
; Move every OAM entry that overlaps the box off screen. Preserves bc and de.
	push bc
	push de
	ld hl, wVirtualOAM
	ld b, NUM_SPRITE_OAM_STRUCTS
	ld de, SPRITEOAMSTRUCT_LENGTH
.loop
	ld a, [hl] ; y (screen y + 16)
	sub POKEPIC_TOP * TILE_WIDTH + 9
	cp (POKEPIC_BOTTOM - POKEPIC_TOP + 1) * TILE_WIDTH + 7
	jr nc, .next
	inc hl
	ld a, [hld] ; x (screen x + 8)
	sub POKEPIC_LEFT * TILE_WIDTH + 1
	cp (POKEPIC_RIGHT - POKEPIC_LEFT + 1) * TILE_WIDTH + 7
	jr nc, .next
	ld [hl], SCREEN_HEIGHT_PX + 2 * TILE_WIDTH ; off screen
.next
	add hl, de
	dec b
	jr nz, .loop
	pop de
	pop bc
	ret
