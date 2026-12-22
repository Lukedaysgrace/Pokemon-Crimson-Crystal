; The trainer card's page with the Club Masters' medals. Those that have not been won are
; not there. The picture is the card game's own (tools/tcg/medals.py).

NUM_MEDAL_TILES EQU 4 * 4 ; each
TCG_MEDALS_TITLE_TILE EQU $29 ; the badges' place

CheckCardMedalsPage::
; Return carry if there is such a page: from the first medal on, like the Kanto badges.
; Preserves wScriptVar.
	ld a, [wScriptVar]
	push af
	farcall CheckCardCollection
	ld a, [wScriptVar]
	and a
	jr z, .got_it ; nothing has been saved there yet
	farcall CountCardMedals
	ld a, [wScriptVar]
.got_it
	pop bc
	add -1 ; carry if not 0
	ld a, b
	ld [wScriptVar], a
	ret

LoadCardMedalsPage::
; Called with the lower half of the card empty.
	ld a, [wScriptVar]
	push af
	call WaitBGMap
	ld b, SCGB_TRAINER_CARD
	call GetSGBLayout
	call .LoadPalettes

	ld de, TcgMedalsTitleGFX
	ld hl, vTiles2 tile TCG_MEDALS_TITLE_TILE
	lb bc, BANK(TcgMedalsTitleGFX), 5
	call Request1bpp
; the medals don't fit next to the card's own tiles
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld de, TcgMedalsGFX
	ld hl, vTiles2 tile $00
	lb bc, BANK(TcgMedalsGFX), NUM_MEDAL_TILES * NUM_CARD_MEDALS
	call Request2bpp
	pop af
	ldh [rVBK], a

	hlcoord 2, 8
	ld a, TCG_MEDALS_TITLE_TILE
	ld c, 5
.title
	ld [hli], a
	inc a
	dec c
	jr nz, .title

	ld hl, .Medals
	ld c, 0 ; first tile
.loop
	ld a, [hli]
	cp -1
	jr z, .done
	push bc
	push hl
	ld [wScriptVar], a
	farcall CheckCardWin
	pop hl
	pop bc
	ld a, [hli]
	ld b, a ; palette
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [wScriptVar]
	and a
	push hl
	ld h, d
	ld l, e
	call nz, .PlaceMedal
	pop hl
	ld a, c
	add NUM_MEDAL_TILES
	ld c, a
	jr .loop

.done
	farcall ApplyAttrMap
	pop af
	ld [wScriptVar], a
	ret

.PlaceMedal:
; at hl, with the first tile c and palette b. Preserves c.
	push bc
	push hl
	ld a, c
	ld c, 4
.row
rept 4
	ld [hli], a
	inc a
endr
	ld de, SCREEN_WIDTH - 4
	add hl, de
	dec c
	jr nz, .row

	pop hl
	ld de, wAttrMap - wTileMap
	add hl, de
	ld a, b
	or VRAM_BANK_1
	ld c, 4
.attribute_row
rept 4
	ld [hli], a
endr
	ld de, SCREEN_WIDTH - 4
	add hl, de
	dec c
	jr nz, .attribute_row
	pop bc
	ret

.LoadPalettes:
	ld hl, .Palettes
	ld de, wBGPals1 palette 2
	ld bc, 6 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	farcall ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.Medals:
; in the order of the picture: who to beat, palette, place
medal_place: MACRO
	db TCG_\1_DECK, \2
	dwcoord \3, \4
ENDM
	medal_place FLOWER_POWER,         2,  2,  9 ; Grass
	medal_place WONDERS_OF_SCIENCE,   2,  6,  9
	medal_place FIRE_CHARGE,          3, 10,  9
	medal_place GO_GO_RAIN_DANCE,     4, 14,  9 ; Water
	medal_place ZAPPING_SELFDESTRUCT, 5,  2, 13 ; Lightning
	medal_place STRANGE_PSYSHOCK,     7,  6, 13 ; Psychic
	medal_place ROCK_CRUSHER,         6, 10, 13
	medal_place FIRST_STRIKE,         6, 14, 13 ; Fighting
	db -1

.Palettes:
; the medals', but on the card's white
	RGB 31, 31, 31,  4, 30, 20,  8, 16,  8,  0,  0,  0
	RGB 31, 31, 31, 31, 11, 10, 19,  9,  8,  0,  0,  0
	RGB 31, 31, 31,  6, 20, 28,  8,  8, 31,  0,  0,  0
	RGB 31, 31, 31, 31, 21,  0, 24, 13,  8,  0,  0,  0
	RGB 31, 31, 31, 23, 14,  6, 15, 15,  0,  0,  0,  0
	RGB 31, 31, 31, 29, 11, 30, 19,  0, 25,  0,  0,  0

TcgMedalsGFX:      INCBIN "gfx/trainer_card/tcg_medals.2bpp"
TcgMedalsTitleGFX: INCBIN "gfx/trainer_card/tcg_title.1bpp"
