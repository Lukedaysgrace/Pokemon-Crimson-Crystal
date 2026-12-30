; The card counters in the prize corners: booster packs for coins. The player goes
; through the packs with left and right, each one shown with its picture.
;
; The top of the screen is the background, which scrolls the pack in and out. The text
; box is the window. All of a counter's packs are in VRAM from the start, so changing
; to another one only takes a new tilemap and new palettes, while none is in sight.

DEF CARD_COUNTER_MAX_PACKS EQU 3 ; the pictures that fit in VRAM

DEF PACK_WIDTH  EQU 8
DEF PACK_HEIGHT EQU 12
DEF PACK_TILES  EQU PACK_WIDTH * PACK_HEIGHT
DEF PACK_X      EQU (SCREEN_WIDTH - PACK_WIDTH) / 2
DEF PACK_MARGIN EQU 4 ; pixels above it
DEF PACK_LOGO_TILES EQU 23
DEF BOOSTER_PACK_DATA_LENGTH EQU 4 * 2

DEF CARD_COUNTER_FELT_TILE  EQU $60 ; to $63
DEF CARD_COUNTER_ARROW_TILE EQU PACK_LOGO_TILES
DEF CARD_COUNTER_BOX_Y      EQU 13 * TILE_WIDTH
DEF CARD_COUNTER_ARROW_Y    EQU 44

CardCounter::
; [wScriptVar] = CARD_COUNTER_*. Returns the number of packs bought in [wScriptVar].
	call FadeToMenu
	ldh a, [hInMenu]
	push af
	ldh a, [hWX]
	push af
	ldh a, [hWY]
	push af
	ldh a, [hSCX]
	push af
	ldh a, [hSCY]
	push af
	ldh a, [hBGMapAddress]
	push af
	ldh a, [hBGMapAddress + 1]
	push af

	ld a, TRUE
	ldh [hInMenu], a ; left and right repeat
	ld a, [wScriptVar]
	ld e, a
	ld d, 0
	ld hl, CardCounters
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, l
	ld [wCardCounter], a
	ld a, h
	ld [wCardCounter + 1], a
	xor a
	ld [wCardCounterPack], a
	ld [wCardCounterBought], a
.open
	call CardCounter_SetUpScreen
	call CardCounter_Browse
	push af
	farcall FadeOutMenuScreen
	call ClearSprites
	pop af
	jr nc, .leave
	ld hl, wCardCounterBought
	inc [hl]
	farcall OpenBoughtBooster
	jr .open

.leave
	pop af
	ldh [hBGMapAddress + 1], a
	pop af
	ldh [hBGMapAddress], a
	pop af
	ldh [hSCY], a
	pop af
	ldh [hSCX], a
	pop af
	ldh [hWY], a
	pop af
	ldh [hWX], a
	pop af
	ldh [hInMenu], a
	ld a, [wCardCounterBought]
	ld [wScriptVar], a
	jp ExitAllMenus

CardCounter_Browse:
; Return carry if a pack was paid for, with its TCG_BOOSTER_* in [wScriptVar].
	call CardCounter_PrintPack
.loop
	call CardCounter_Frame
	ldh a, [hJoyPressed]
	bit A_BUTTON_F, a
	jr nz, .buy
	bit B_BUTTON_F, a
	jp nz, .leave
	ldh a, [hJoyLast]
	bit D_RIGHT_F, a
	jr nz, .next
	bit D_LEFT_F, a
	jr z, .loop

; previous
	call CardCounter_NumPacks
	cp 2
	jr c, .loop
	ld b, a
	ld a, [wCardCounterPack]
	and a
	jr nz, .no_wrap
	ld a, b
.no_wrap
	dec a
	ld c, -1
	jr .change

.next
	call CardCounter_NumPacks
	cp 2
	jr c, .loop
	ld b, a
	ld a, [wCardCounterPack]
	inc a
	cp b
	jr c, .no_wrap_2
	xor a
.no_wrap_2
	ld c, 1
.change
	call CardCounter_ChangePack
	jr .loop

.buy
	call CardCounter_LoadPrice
	farcall CheckCoins
	jr c, .not_enough
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	call CardCounter_Confirm
	jr nc, CardCounter_Browse
	call CardCounter_LoadPrice
	farcall TakeCoins
	ld de, SFX_TRANSACTION
	call PlaySFX
	call CardCounter_PrintPack ; with what is left
	ld c, 30
	call DelayFrames
	call WaitSFX
	call CardCounter_GetPack
	ld a, [hl]
	ld [wScriptVar], a
	scf
	ret

.not_enough
	ld de, SFX_WRONG
	call PlaySFX
	call CardCounter_ClearLines
	hlcoord 1, 2
	ld de, .NotEnoughText
	call PlaceString
.wait
	call CardCounter_Frame
	ldh a, [hJoyPressed]
	and A_BUTTON | B_BUTTON
	jr z, .wait
	jp CardCounter_Browse

.leave
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	and a
	ret

.NotEnoughText:
	db "You don't have<LF>enough coins!@"

CardCounter_Confirm:
; Return carry for yes.
	call CardCounter_ClearLines
	hlcoord 1, 2
	ld de, .TradeText
	call PlaceString
	hlcoord 7, 2
	call CardCounter_PrintPrice
	hlcoord 1, 3
	ld de, .YesNoText
	call PlaceString
	ld c, 0 ; yes
.draw
	hlcoord 3, 3
	ld a, '▶'
	ld b, ' '
	bit 0, c
	jr z, .got_cursor
	ld a, ' '
	ld b, '▶'
.got_cursor
	ld [hl], a
	hlcoord 11, 3
	ld [hl], b
.loop
	push bc
	call CardCounter_Frame
	pop bc
	ldh a, [hJoyPressed]
	bit B_BUTTON_F, a
	jr nz, .no
	bit A_BUTTON_F, a
	jr nz, .chosen
	and D_LEFT | D_RIGHT
	jr z, .loop
	ld a, c
	xor 1
	ld c, a
	jr .draw

.chosen
	bit 0, c
	jr nz, .no
	scf
	ret

.no
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	and a
	ret

.TradeText:
	db "Trade      COINS?@"
.YesNoText:
	db "   YES     NO@"

CardCounter_ChangePack:
; Slide out this pack and slide in pack a. c = 1: to the left, -1: to the right.
	push af
	push bc
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX
	pop bc

	ld hl, .Slide
	ld b, .SlideEnd - .Slide
.out
	ld a, [hli]
	call .MoveTo
	dec b
	jr nz, .out

	pop af
	ld [wCardCounterPack], a
	push hl
	push bc
	call CardCounter_ShowPack
	call CardCounter_LoadPackPalettes
	farcall ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	call CardCounter_PrintPack
	pop bc
	pop hl
	xor a ; and in again, from the other side
	sub c
	ld c, a
	ld b, .SlideEnd - .Slide
	dec hl
.in
	ld a, [hld]
	call .MoveTo
	dec b
	jr nz, .in
	xor a
	ldh [hSCX], a
	jp CardCounter_DrawSprites

.MoveTo:
; Scroll by a in direction c and wait a frame. Preserves bc and hl.
	bit 7, c
	jr z, .got_scroll
	cpl
	inc a
.got_scroll
	ldh [hSCX], a
	push hl
	push bc
	call CardCounter_DrawSprites
	call DelayFrame
	pop bc
	pop hl
	ret

.Slide:
; the last one is just out of sight
	db 3, 9, 19, 33, 51, 72, 94, (PACK_X + PACK_WIDTH) * TILE_WIDTH
.SlideEnd:

CardCounter_Frame:
; Wait a frame, with the arrows moving, and read the buttons.
	call DelayFrame
	ld hl, wCardCounterTimer
	inc [hl]
	call CardCounter_DrawSprites
	jp JoyTextDelay

CardCounter_DrawSprites:
; The logo on the pack, which moves with it, and the arrows.
	ld hl, wVirtualOAM
	ldh a, [hSCX]
	ld b, a
	ld c, 0 ; tile
.logo
	ld a, c
	and %11000 ; row
	add PACK_MARGIN + 2 * TILE_WIDTH
	ld [hli], a
	ld a, c
	and %111 ; column
	add a
	add a
	add a
	add (PACK_X + 1) * TILE_WIDTH
	sub b
	ld [hli], a
	ld a, c
	ld [hli], a
	xor a
	ld [hli], a
	inc c
	ld a, c
	cp PACK_LOGO_TILES
	jr nz, .logo

	call CardCounter_NumPacks
	cp 2
	ret c
	ld a, [wCardCounterTimer]
	bit 4, a
	ld b, 0
	jr z, .got_offset
	inc b
.got_offset
; left
	ld a, 3 * TILE_WIDTH + TILE_WIDTH
	sub b
	ld d, a
	ld e, 1 | X_FLIP
	call .Arrow
; right
	ld a, 16 * TILE_WIDTH + TILE_WIDTH
	add b
	ld d, a
	ld e, 1
	; fallthrough

.Arrow:
; at x = d with attributes e. Its lower half is the upper one, flipped.
	ld a, CARD_COUNTER_ARROW_Y + 2 * TILE_WIDTH
	call .Half
	set OAM_Y_FLIP, e
	ld a, CARD_COUNTER_ARROW_Y + 3 * TILE_WIDTH
.Half:
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, CARD_COUNTER_ARROW_TILE
	ld [hli], a
	ld a, e
	ld [hli], a
	ret

CardCounter_PrintPack:
; The pack's name, which one of them it is, its price and the player's coins.
	hlcoord 0, 0
	lb bc, 3, SCREEN_WIDTH - 2
	call Textbox
	call CardCounter_GetPackData
	ld de, 6
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	hlcoord 1, 1
	call PlaceString

	call CardCounter_NumPacks
	cp 2
	jr c, .only_one
	hlcoord 18, 1
	add '0'
	ld [hld], a
	ld a, '/'
	ld [hld], a
	ld a, [wCardCounterPack]
	add '1'
	ld [hl], a
.only_one

	hlcoord 1, 2
	ld de, .PriceText
	call PlaceString
	hlcoord 15, 2
	call CardCounter_PrintPrice
	hlcoord 15, 3
	ld de, wCoins
	lb bc, 2, 4
	jp PrintNum

.PriceText:
	db "PRICE<LF>YOUR COINS@"

CardCounter_ClearLines:
; the ones below the pack's name
	hlcoord 1, 2
	lb bc, 2, SCREEN_WIDTH - 2
	jp ClearBox

CardCounter_LoadPrice:
; bc = the price, for the coin routines
	ld a, HIGH(BOOSTER_PACK_COINS)
	ldh [hMoneyTemp], a
	ld a, LOW(BOOSTER_PACK_COINS)
	ldh [hMoneyTemp + 1], a
	ld bc, hMoneyTemp
	ret

CardCounter_PrintPrice:
; at hl
	call CardCounter_LoadPrice
	ld d, b
	ld e, c
	lb bc, 2, 4
	jp PrintNum

CardCounter_NumPacks:
; Preserves everything but a.
	push hl
	call CardCounter_GetCounter
	ld a, [hl]
	pop hl
	ret

CardCounter_GetCounter:
	ld a, [wCardCounter]
	ld l, a
	ld a, [wCardCounter + 1]
	ld h, a
	ret

CardCounter_GetPack:
; hl = where the counter's list has the pack in sight
	call CardCounter_GetCounter
	ld a, [wCardCounterPack]
	; fallthrough

CardCounter_GetPackA:
; the same for pack a of the counter at hl
	ld e, a
	ld d, 0
	ld bc, 1 + 1 palettes ; the number of packs and the felt's colors
	add hl, bc
	add hl, de
	ret

CardCounter_GetPackData:
; hl = its entry in BoosterPackData
	call CardCounter_GetPack
CardCounter_GetBoosterData:
	ld a, [hl]
	sub TCG_BOOSTER_PREMIER_PACK
	ld hl, BoosterPackData
	ld bc, BOOSTER_PACK_DATA_LENGTH
	jp AddNTimes

CardCounter_SetUpScreen:
	xor a
	ldh [hBGMapMode], a
	call ClearSprites
	call DisableLCD
	xor a
	ldh [hSCX], a
	ld [wCardCounterTimer], a
	ld a, -PACK_MARGIN
	ldh [hSCY], a
	ld a, CARD_COUNTER_BOX_Y
	ldh [hWY], a
	ld a, 7
	ldh [hWX], a
	xor a ; LOW(vBGMap1)
	ldh [hBGMapAddress], a
	ld a, HIGH(vBGMap1)
	ldh [hBGMapAddress + 1], a

; the packs
	ld c, 0
.load_pack
	call CardCounter_NumPacks
	cp c
	jr z, .loaded_packs
	push bc
	call CardCounter_GetPackPlace
	ldh [rVBK], a
	push de
	call CardCounter_GetCounter
	ld a, c
	call CardCounter_GetPackA
	call CardCounter_GetBoosterData
	pop de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, PACK_TILES tiles
	call CopyBytes
	pop bc
	inc c
	jr .load_pack
.loaded_packs

; everything around the pack, and the text box
	ld a, 1
	ldh [rVBK], a
	hlbgcoord 0, 0
	ld bc, BG_MAP_WIDTH * BG_MAP_HEIGHT
	ld a, 6
	call ByteFill
	hlbgcoord 0, 0, vBGMap1
	ld bc, BG_MAP_WIDTH * BG_MAP_HEIGHT
	ld a, 7
	call ByteFill
	xor a
	ldh [rVBK], a
	hlbgcoord 0, 0, vBGMap1
	ld bc, BG_MAP_WIDTH * BG_MAP_HEIGHT
	ld a, ' '
	call ByteFill
	hlbgcoord 0, 0
	ld b, BG_MAP_HEIGHT / 2
.felt_rows
	ld a, CARD_COUNTER_FELT_TILE
	call .FeltRow
	ld a, CARD_COUNTER_FELT_TILE + 2
	call .FeltRow
	dec b
	jr nz, .felt_rows

	ld hl, vTiles2 tile ' '
	ld bc, 1 tiles
	xor a
	call ByteFill
	ld hl, CardCounterFeltGFX
	ld de, vTiles2 tile CARD_COUNTER_FELT_TILE
	ld bc, 4 tiles
	call CopyBytes
	ld hl, PackLogoGFX
	ld de, vTiles0
	ld bc, PACK_LOGO_TILES tiles
	call CopyBytes
	ld hl, CardCounterArrowGFX
	ld de, vTiles0 tile CARD_COUNTER_ARROW_TILE
	ld bc, 1 tiles
	call CopyBytes
	call LoadStandardFont
	call LoadFontsExtra

	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, ' '
	call ByteFill
	call CardCounter_ShowPack
	call CardCounter_PrintPack

; colors
	call CardCounter_LoadPackPalettes
	call CardCounter_GetCounter
	inc hl
	ld de, wBGPals1 palette 6
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ld hl, .TextPalette
	ld de, wBGPals1 palette 7
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ld hl, .SpritePalettes
	ld de, wOBPals1
	ld bc, 2 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM

	call CardCounter_DrawSprites
	call EnableLCD
	ld a, 1
	ldh [hBGMapMode], a
	ld c, 4 ; for the text to get there
	call DelayFrames
	farcall MenuFadeInNow
	ret

.FeltRow:
	ld c, BG_MAP_WIDTH / 2
.felt_loop
	ld [hli], a
	inc a
	ld [hli], a
	dec a
	dec c
	jr nz, .felt_loop
	ret

.TextPalette:
	RGB 31, 31, 31,  21, 21, 21,  10, 10, 10,   0,  0,  0
.SpritePalettes:
	RGB  0, 21,  0,  31, 31, 31,  28,  0,  0,   4,  0,  0 ; the logo
	RGB  0, 21,  0,  31, 31, 20,  31, 21,  3,   4,  0,  0 ; the arrows

CardCounter_GetPackPlace:
; Where pack c's tiles go. a = VRAM bank, de = address, b = first tile
	ld a, c
	and a
	ld de, vTiles2
	ld b, $00
	ret z
	dec a
	ld a, 1
	ret z
	ld de, vTiles1
	ld b, $80
	ret

CardCounter_LoadPackPalettes:
	call CardCounter_GetPackData
	ld de, 4
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wBGPals1
	ld bc, 6 palettes
	ld a, BANK(wBGPals1)
	jp FarCopyWRAM

CardCounter_ShowPack:
; Put the pack's tilemap in the background map. With the LCD on it has to be out of sight.
	ld a, [wCardCounterPack]
	ld c, a
	call CardCounter_GetPackPlace
	and a
	jr z, .bank_0
	ld a, VRAM_BANK_1
.bank_0
	ld c, a
	push bc
	call CardCounter_GetPackData
	inc hl
	inc hl
	ld a, [hli]
	ld d, [hl]
	ld e, a
	pop bc
	hlbgcoord PACK_X, 0
	ld a, PACK_HEIGHT
.row
	push af
	ld a, PACK_WIDTH
.column
	push af
	ld a, [de] ; from $80 up
	inc de
	sub $80
	add b
	call .Write
	ld a, 1
	ldh [rVBK], a
	ld a, [de] ; palette
	inc de
	or c
	call .Write
	xor a
	ldh [rVBK], a
	inc hl
	pop af
	dec a
	jr nz, .column
	push de
	ld de, BG_MAP_WIDTH - PACK_WIDTH
	add hl, de
	pop de
	pop af
	dec a
	jr nz, .row
	ret

.Write:
; [hl] = a, when the LCD lets us
	push af
	di
.wait
	ldh a, [rSTAT]
	and %10 ; busy
	jr nz, .wait
	pop af
	ld [hl], a
	ei
	ret

INCLUDE "data/tcg/card_counters.asm"

BoosterPackData:
; pictures and names, from TCG_BOOSTER_PREMIER_PACK on
	dw PremierPackGFX,  PremierPackTilemap,  PremierPackPalettes,  .Premier
	dw LegendsPackGFX,  LegendsPackTilemap,  LegendsPackPalettes,  .Legends
	dw LostIslePackGFX, LostIslePackTilemap, LostIslePackPalettes, .LostIsle
	dw AssaultPackGFX,  AssaultPackTilemap,  AssaultPackPalettes,  .Assault
	dw FlightPackGFX,   FlightPackTilemap,   FlightPackPalettes,   .Flight

.Premier:  db "PREMIER PACK@"
.Legends:  db "LEGENDS PACK@"
.LostIsle: db "LOST ISLE PACK@"
.Assault:  db "ASSAULT PACK@"
.Flight:   db "FLIGHT PACK@"

INCLUDE "gfx/tcg/packs/packs.pal"

; a tile from $80 up and a palette, for each place
PremierPackTilemap:  INCBIN "tcg/src/data/maps/tiles/cgb/premier_pack.bin"
LegendsPackTilemap:  INCBIN "tcg/src/data/maps/tiles/cgb/legends_pack.bin"
LostIslePackTilemap: INCBIN "tcg/src/data/maps/tiles/cgb/lost_isle_pack.bin"
AssaultPackTilemap:  INCBIN "tcg/src/data/maps/tiles/cgb/assault_pack.bin"
FlightPackTilemap:   INCBIN "tcg/src/data/maps/tiles/cgb/flight_pack.bin"

PremierPackGFX:  INCBIN "gfx/tcg/packs/premier.2bpp"
LegendsPackGFX:  INCBIN "gfx/tcg/packs/legends.2bpp"
LostIslePackGFX: INCBIN "gfx/tcg/packs/lost_isle.2bpp"
AssaultPackGFX:  INCBIN "gfx/tcg/packs/assault.2bpp"
FlightPackGFX:   INCBIN "gfx/tcg/packs/flight.2bpp"
PackLogoGFX:     INCBIN "gfx/tcg/packs/logo.2bpp", 0, PACK_LOGO_TILES tiles

CardCounterFeltGFX:  INCBIN "gfx/tcg/packs/felt.2bpp"
CardCounterArrowGFX: INCBIN "gfx/tcg/packs/arrow.2bpp"
