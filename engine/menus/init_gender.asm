InitCrystalData:
	ld a, $1
	ld [wd474], a
	xor a
	ld [wd473], a
	ld [wPlayerGender], a
	ld [wd475], a
	ld [wd476], a
	ld [wd477], a
	ld [wd478], a
	ld [wd002], a
	ld [wd003], a
	; could have done "ld a, [wd479] \ and %11111100", saved four operations
	ld a, [wd479]
	res 0, a
	ld [wd479], a
	ld a, [wd479]
	res 1, a
	ld [wd479], a
	ret


; Character select screen, in the style of Polished Crystal.
; Pick the boy or girl pair, then one of its two trainers. wBuffer1 = stage.
; Only the middle five columns of each pic are shown, and the fourth pic is in
; VRAM bank 1, so that all four fit.
; Each has its own palette. Unselected ones are blended with white.

DEF NUM_CHARSELECT_CHOICES     EQU 4
DEF CHARSELECT_PIC_WIDTH       EQU 5 ; tiles
DEF CHARSELECT_PIC_HEIGHT      EQU 7 ; tiles
DEF CHARSELECT_PIC_TILES       EQU CHARSELECT_PIC_WIDTH * CHARSELECT_PIC_HEIGHT
DEF CHARSELECT_PIC_LEFT_COLUMN EQU 7 ; tiles skipped: the pic's blank left column
DEF CHARSELECT_PIC_ROW         EQU 4
DEF CHARSELECT_ARROW_ROW       EQU CHARSELECT_PIC_ROW - 1

DEF CHARSELECT_TILE_0 EQU $01 ; tile $00 is used by other setup screens
DEF CHARSELECT_TILE_1 EQU CHARSELECT_TILE_0 + CHARSELECT_PIC_TILES
DEF CHARSELECT_TILE_2 EQU CHARSELECT_TILE_1 + CHARSELECT_PIC_TILES
DEF CHARSELECT_TILE_3 EQU $01 ; in VRAM bank 1

; Every palette has white as color 0, to match the background.
DEF CHARSELECT_BG_COLOR EQU palred 31 + palgreen 31 + palblue 31

InitGender:
; keep the current choice across a "no" at the confirmation prompt
	ld a, [wPlayerGender]
	push af
	call InitGenderScreen ; this zeroes wPlayerGender
	pop af
	cp NUM_CHARSELECT_CHOICES
	jr c, .valid
	xor a
.valid
	ld [wPlayerGender], a
	xor a
	ld [wBuffer1], a

	call LoadGenderScreenPal
	call CharSelect_LoadTextPalette
	call CharSelect_FillBackground
	call CharSelect_LoadPics
	call CharSelect_PlacePics
	hlcoord 3, 1
	ld de, .Boy
	call PlaceString
	hlcoord 13, 1
	ld de, .Girl
	call PlaceString
	call CharSelect_PlaceArrow
	call CharSelect_LoadCharPals
	; Keep the screen white while it's pushed to VRAM, then fade it in.
	call ClearPalettes
	call WaitBGMap2
	farcall MenuFadeInNow
	ld hl, TextJump_AreYouABoyOrAreYouAGirl
	call PrintText
	call CharSelect_Loop
	call CharSelect_ClearAttrMap
	ld c, 10
	call DelayFrames
	ret

.Boy: db "BOY@"
.Girl: db "GIRL@"

CharSelect_Loop:
	ld a, 1
	ldh [hBGMapMode], a
.loop
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyPressed]
	bit A_BUTTON_F, a
	jr nz, .accept
	bit B_BUTTON_F, a
	jr nz, .back
	bit D_RIGHT_F, a
	jr nz, .right
	bit D_LEFT_F, a
	jr z, .loop

; left
	ld a, [wPlayerGender]
	call CharSelectOrderLookup
	ld b, a
	ld a, [wBuffer1]
	and a
	ld a, b
	jr z, .pair_left
	bit 0, a
	jr z, .loop ; first trainer in the selected pair
	dec a
	jr .move
.pair_left
	bit 1, a
	jr z, .loop
	sub 2
	jr .move

.right
	ld a, [wPlayerGender]
	call CharSelectOrderLookup
	ld b, a
	ld a, [wBuffer1]
	and a
	ld a, b
	jr z, .pair_right
	bit 0, a
	jr nz, .loop ; second trainer in the selected pair
	inc a
	jr .move
.pair_right
	bit 1, a
	jr nz, .loop
	add 2

.move
	call CharSelectOrderLookup ; index back to a wPlayerGender value
	ld [wPlayerGender], a
.refresh
	call CharSelect_PlaceArrow
	call CharSelect_LoadCharPals
	ld a, %11100100
	call DmgToCgbBGPals
	jp .loop

.accept
	ld a, [wBuffer1]
	and a
	ret nz
	inc a
	ld [wBuffer1], a
	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	ld hl, .WhichBoy
	jr z, .prompt
	ld hl, .WhichGirl
.prompt
	call PrintText
	jr .refresh

.back
	ld a, [wBuffer1]
	and a
	jp z, .loop
	xor a
	ld [wBuffer1], a
	ld hl, TextJump_AreYouABoyOrAreYouAGirl
	jr .prompt

.WhichBoy:
	text "Which boy"
	line "are you?"
	done

.WhichGirl:
	text "Which girl"
	line "are you?"
	done

CharSelect_LoadPics:
; Write to VRAM with the LCD off, as the fourth pic goes in bank 1.
	call DisableLCD

	ld c, 0
	ld hl, vTiles2 tile CHARSELECT_TILE_0
	call .LoadOne
	ld c, 1
	ld hl, vTiles2 tile CHARSELECT_TILE_1
	call .LoadOne
	ld c, 2
	ld hl, vTiles2 tile CHARSELECT_TILE_2
	call .LoadOne

	ld a, 1
	ldh [rVBK], a
	ld c, 3
	ld hl, vTiles2 tile CHARSELECT_TILE_3
	call .LoadOne
	xor a
	ldh [rVBK], a

	jp EnableLCD

.LoadOne:
; c = choice index, hl = destination in VRAM
	push hl
	ld a, c
	call CharSelectPicLookup ; de = pic data, b = its bank
	pop hl
	ld c, CHARSELECT_PIC_TILES
	jp Get2bpp

CharSelect_PlacePics:
	xor a
	ld [wBoxAlignment], a

	ld a, CHARSELECT_TILE_0
	hlcoord 0, CHARSELECT_PIC_ROW
	call .PlacePic
	ld a, CHARSELECT_TILE_1
	hlcoord 5, CHARSELECT_PIC_ROW
	call .PlacePic
	ld a, CHARSELECT_TILE_2
	hlcoord 10, CHARSELECT_PIC_ROW
	call .PlacePic
	ld a, CHARSELECT_TILE_3
	hlcoord 15, CHARSELECT_PIC_ROW
	call .PlacePic

; One palette per character. The fourth pic also needs the bank bit. The
; cursor row keeps palette 0.
	hlcoord 0, CHARSELECT_PIC_ROW, wAttrMap
	ld a, 1
	call CharSelect_FillPicAttrs
	hlcoord 5, CHARSELECT_PIC_ROW, wAttrMap
	ld a, 2
	call CharSelect_FillPicAttrs
	hlcoord 10, CHARSELECT_PIC_ROW, wAttrMap
	ld a, 3
	call CharSelect_FillPicAttrs
	hlcoord 15, CHARSELECT_PIC_ROW, wAttrMap
	ld a, 4 | (1 << 3) ; palette 4, VRAM bank 1
	jr CharSelect_FillPicAttrs

.PlacePic:
	ldh [hGraphicStartTile], a
	lb bc, CHARSELECT_PIC_WIDTH, CHARSELECT_PIC_HEIGHT
	predef_jump PlaceGraphic

CharSelect_FillPicAttrs:
; fill one pic-sized box of wAttrMap at hl with a
	ld b, CHARSELECT_PIC_HEIGHT
.row
	push hl
	ld c, CHARSELECT_PIC_WIDTH
.col
	ld [hli], a
	dec c
	jr nz, .col
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	dec b
	jr nz, .row
	ret

CharSelect_PlaceArrow:
; erase every cursor slot, then place one over the current choice
	hlcoord 0, CHARSELECT_ARROW_ROW
	ld bc, SCREEN_WIDTH
	ld a, ' '
	call ByteFill

	ld a, [wPlayerGender]
	call CharSelectOrderLookup
	ld b, a
	ld a, [wBuffer1]
	and a
	ld a, b
	jr nz, .trainer
	and 2
	ld e, a
	add a
	add a
	add e
	add 4
	jr .place
.trainer
	ld e, a
	add a
	add a
	add e ; index * 5, one pic width apart
	add 2 ; centred over the pic
.place
	ld e, a
	ld d, 0
	hlcoord 0, CHARSELECT_ARROW_ROW
	add hl, de
	ld [hl], '▼'
	ret

CharSelect_FillBackground:
; InitGenderScreen fills the screen with the light blue tile; this screen wants
; plain white instead.
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, ' ' ; the blank textbox tile: solid color 0, i.e. white
	jp ByteFill

CharSelect_ClearAttrMap:
	hlcoord 0, 0, wAttrMap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	xor a
	jp ByteFill

CharSelect_LoadTextPalette:
; The text box needs a readable palette.
	ld hl, .Palette
	ld de, wBGPals1 palette PAL_BG_TEXT
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	jp FarCopyWRAM

.Palette:
	RGB 31, 31, 31
	RGB 21, 21, 21
	RGB 13, 13, 13
	RGB 00, 00, 00

CharSelect_LoadCharPals:
; Rebuild palettes 1-4, highlighting the selection.
	ld a, [wPlayerGender]
	call CharSelectOrderLookup
	ld d, a
	ld a, [wBuffer1]
	and a
	ld a, d
	jr nz, .trainer
	and 2
	or $80 ; marks pair selection for the palette comparison
.trainer
	ld b, a
	ld c, 0
.loop
	push bc
	call CharSelect_LoadOneCharPal
	pop bc
	inc c
	ld a, c
	cp NUM_CHARSELECT_CHOICES
	jr nz, .loop
	ret

CharSelect_LoadOneCharPal:
; b = selected choice, or $80 | pair's first choice; c = choice being loaded
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a

; hl = wBGPals1 palette (c + 1)
	ld a, c
	inc a
	add a
	add a
	add a ; * PALETTE_SIZE
	ld l, a
	ld h, 0
	ld de, wBGPals1
	add hl, de

; color 0 is the screen background rather than white
	ld a, LOW(CHARSELECT_BG_COLOR)
	ld [hli], a
	ld a, HIGH(CHARSELECT_BG_COLOR)
	ld [hli], a

; colors 1 and 2 come from the character's own palette, in another bank
	push hl
	ld d, h
	ld e, l
	ld a, c
	push bc
	call CharSelectCharPaletteLookup
	ld bc, 2 * PAL_COLOR_SIZE
	ld a, BANK(TrainerPalettes)
	call FarCopyBytes
	pop bc
; color 3 is black
	xor a
	ld [de], a
	inc de
	ld [de], a
	pop hl ; back to color 1

	ld a, b
	bit 7, a
	jr z, .compare
	xor c
	and 2
	jr z, .selected
	jr .dim
.compare
	cp c
	jr z, .selected
.dim
	ld a, NUM_PAL_COLORS - 1
	call CharSelect_LightenColors
.selected
	pop af
	ldh [rSVBK], a
	ret

CharSelect_LightenColors:
; Blend a colors at hl halfway to white: each channel becomes c / 2 + 16.
	push bc
	ld b, a
.loop
	ld a, [hli]
	ld c, a
	ld a, [hl]
	srl a
	rr c
	and $3d
	or $42
	ld [hld], a
	ld a, c
	and $ef
	or $10
	ld [hli], a
	inc hl
	dec b
	jr nz, .loop
	pop bc
	ret

CharSelectOrderLookup:
; Convert between choices and wPlayerGender. The table is its own inverse.
	push hl
	push de
	ld l, a
	ld h, 0
	ld de, CharSelectOrder
	add hl, de
	ld a, [hl]
	pop de
	pop hl
	ret

CharSelectCharPaletteLookup:
; a = choice index; returns hl = that character's two middle colors
	push de
	ld l, a
	ld h, 0
	add hl, hl
	ld de, CharSelectPalettes
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop de
	ret

CharSelectPicLookup:
; a = choice index; returns de = pic data, b = its bank
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld de, CharSelectPicPointers
	add hl, de
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld b, [hl]
	ret

CharSelectOrder:
	db 0                          ; Gold
	db PLAYERGENDER_MARK          ; Mark
	db 1 << PLAYERGENDER_FEMALE_F ; Lyra
	db PLAYERGENDER_MINT          ; Mint

CharSelectPalettes:
	dw PlayerPalette       ; Gold
	dw MarkPlayerPalette   ; Mark
	dw PlayerPalette       ; Lyra, who shares Gold's colors everywhere else
	dw MintPlayerPalette   ; Mint

CharSelectPicPointers:
; pointer to the pic's second tile column, then the bank it lives in
	dw GoldPic tile CHARSELECT_PIC_LEFT_COLUMN
	db BANK(GoldPic)
	db 0
	dw MarkPic tile CHARSELECT_PIC_LEFT_COLUMN
	db BANK(MarkPic)
	db 0
	dw LyraPic tile CHARSELECT_PIC_LEFT_COLUMN
	db BANK(LyraPic)
	db 0
	dw MintPic tile CHARSELECT_PIC_LEFT_COLUMN
	db BANK(MintPic)
	db 0

TextJump_AreYouABoyOrAreYouAGirl:
	text_far Text_AreYouABoyOrAreYouAGirl
	text_end

INCLUDE "engine/menus/new_game_options.asm"

InitGenderScreen:
	ld a, $10
	ld [wMusicFade], a
	ld a, MUSIC_NONE
	ld [wMusicFadeID], a
	ld a, $0
	ld [wMusicFadeID + 1], a
	ld c, 8
	call DelayFrames
	call ClearBGPalettes
	call InitCrystalData
	call LoadFontsExtra
	hlcoord 0, 0
	ld bc, SCREEN_HEIGHT * SCREEN_WIDTH
	ld a, $0
	call ByteFill
	hlcoord 0, 0, wAttrMap
	ld bc, SCREEN_HEIGHT * SCREEN_WIDTH
	xor a
	call ByteFill
	ret

LoadGenderScreenPal:
	ld hl, .Palette
	ld de, wBGPals1
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	farcall ApplyPals
	ret

.Palette:
INCLUDE "gfx/new_game/gender_screen.pal"
