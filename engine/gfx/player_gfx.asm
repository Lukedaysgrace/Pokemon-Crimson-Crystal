DEF INTRO_PLAYER_PIC_X EQU 6
DEF INTRO_PLAYER_PIC_Y EQU 4
DEF INTRO_PLAYER_PIC_SIZE EQU 7 ; tiles
DEF INTRO_PLAYER_PIC_RIGHT_X EQU INTRO_PLAYER_PIC_X + INTRO_PLAYER_PIC_SIZE
DEF INTRO_PLAYER_SLIDE_STEP EQU 1 ; pixel per frame

MovePlayerPicRight:
	hlcoord INTRO_PLAYER_PIC_X, INTRO_PLAYER_PIC_Y
	decoord INTRO_PLAYER_PIC_RIGHT_X, INTRO_PLAYER_PIC_Y
	ld a, -INTRO_PLAYER_SLIDE_STEP
	jr MovePlayerPic

MovePlayerPicLeft:
	hlcoord INTRO_PLAYER_PIC_RIGHT_X, INTRO_PLAYER_PIC_Y
	decoord INTRO_PLAYER_PIC_X, INTRO_PLAYER_PIC_Y
	ld a, INTRO_PLAYER_SLIDE_STEP
	; fallthrough

MovePlayerPic:
; Stage the final position in wTileMap. Keep the original picture in VRAM,
; with blank tiles and attributes in the offscreen columns exposed by SCX.
	push af
	push hl
	push de
	farcall HDMATransferAttrMapAndTileMapToWRAMBank3
	xor a
	ldh [hBGMapMode], a
	pop de
	pop hl
	push de
	lb bc, INTRO_PLAYER_PIC_SIZE, INTRO_PLAYER_PIC_SIZE
	call ClearBox
	pop hl
	xor a
	ld [wBoxAlignment], a
	ldh [hGraphicStartTile], a
	lb bc, INTRO_PLAYER_PIC_SIZE, INTRO_PLAYER_PIC_SIZE
	predef PlaceGraphic
	pop af
	ld d, a
	ld e, 0

	ldh a, [rSVBK]
	push af
	ld a, BANK(wLYOverrides)
	ldh [rSVBK], a
	xor a
	ld hl, wLYOverrides
	ld bc, SCREEN_HEIGHT_PX
	call ByteFill
	ld a, LOW(rSCX)
	ldh [hLCDCPointer], a

; The STAT handler sets SCX in HBlank for the following line. Only the
; portrait rows scroll, so the dialogue stays fixed.
	ld c, INTRO_PLAYER_PIC_SIZE * TILE_WIDTH / INTRO_PLAYER_SLIDE_STEP - 1
.scroll
	push bc
	ld a, e
	add d
	ld e, a
	ld hl, wLYOverrides + INTRO_PLAYER_PIC_Y * TILE_WIDTH - 1
	ld bc, INTRO_PLAYER_PIC_SIZE * TILE_WIDTH
	call ByteFill
	pop bc
	dec c
	jr z, .finish
	call DelayFrame
	jr .scroll

.finish
; Let the last scrolled portrait finish drawing before releasing its WRAM
; bank. The next VBlank copies the destination tilemap for the final step.
.wait_visible
	ldh a, [rLY]
	cp LY_VBLANK
	jr nc, .wait_visible
.wait_below_pic
	ldh a, [rLY]
	cp (INTRO_PLAYER_PIC_Y + INTRO_PLAYER_PIC_SIZE) * TILE_WIDTH
	jr c, .wait_below_pic
	xor a
	ldh [hLCDCPointer], a
	pop af
	ldh [rSVBK], a
	farcall HDMATransferTileMapToWRAMBank3
	ld a, 1
	ldh [hBGMapMode], a
	ret

ShowPlayerNamingChoices:
	ld hl, GoldNameMenuHeader
	ld a, [wPlayerGender]
	cp PLAYERGENDER_MINT
	jr nz, .CheckMark
	ld hl, MintNameMenuHeader
	jr .GotGender
.CheckMark
	cp PLAYERGENDER_MARK
	jr nz, .CheckFemale
	ld hl, MarkNameMenuHeader
	jr .GotGender
.CheckFemale
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .GotGender
	ld hl, LyraNameMenuHeader
.GotGender:
	call LoadMenuHeader
	call VerticalMenu
	ld a, [wMenuCursorY]
	dec a
	call CopyNameFromMenu
	call CloseWindow
	ret

INCLUDE "data/player_names.asm"

GetPlayerIcon:
; Get the player icon corresponding to gender

; Male
	ld de, GoldSpriteGFX
	ld b, BANK(GoldSpriteGFX)

	ld a, [wPlayerGender]
	cp PLAYERGENDER_MINT
	jr nz, .CheckMark
	ld de, MintSpriteGFX
	ld b, BANK(MintSpriteGFX)
	jr .done
.CheckMark
	cp PLAYERGENDER_MARK
	jr nz, .CheckFemale
	ld de, MarkSpriteGFX
	ld b, BANK(MarkSpriteGFX)
	jr .done
.CheckFemale
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .done

; Female
	ld de, LyraSpriteGFX
	ld b, BANK(LyraSpriteGFX)

.done
	ret

GetCardPic:
	ld hl, GoldCardPic
	ld b, BANK(GoldCardPic)
	ld a, [wPlayerGender]
	cp PLAYERGENDER_MINT
	jr nz, .CheckMark
	ld hl, MintCardPic
	ld b, BANK(MintCardPic)
	jr .GotClass
.CheckMark
	cp PLAYERGENDER_MARK
	jr nz, .CheckFemale
	ld hl, MarkCardPic
	ld b, BANK(MarkCardPic)
	jr .GotClass
.CheckFemale
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .GotClass
	ld hl, LyraCardPic
	ld b, BANK(LyraCardPic)
.GotClass:
	ld a, b ; bank of the card pic (must be set before bc is clobbered)
	ld de, vTiles2 tile $00
	ld bc, $23 tiles
	call FarCopyBytes
	ld hl, CardGFX
	ld de, vTiles2 tile $23
	ld bc, 6 tiles
	ld a, BANK(CardGFX)
	call FarCopyBytes
	ret

GoldCardPic:
INCBIN "gfx/trainer_card/gold_card.2bpp"

LyraCardPic:
INCBIN "gfx/trainer_card/lyra_card.2bpp"

MarkCardPic:
INCBIN "gfx/trainer_card/mark_card.2bpp"

CardGFX:
INCBIN "gfx/trainer_card/trainer_card.2bpp"

GetPlayerBackpic:
	ld a, [wPlayerGender]
	cp PLAYERGENDER_MINT
	jp z, GetMintBackpic
	cp PLAYERGENDER_MARK
	jp z, GetMarkBackpic
	bit PLAYERGENDER_FEMALE_F, a
	jr z, GetGoldBackpic
	jp GetLyraBackpic

GetGoldBackpic:
	ld hl, GoldBackpic
	ld b, BANK(GoldBackpic)
	ld de, vTiles2 tile $31
	ld c, 7 * 7
	predef DecompressGet2bpp
	ret

HOF_LoadTrainerFrontpic:
	call WaitBGMap
	xor a
	ldh [hBGMapMode], a
	ld e, 0
	ld a, [wPlayerGender]
	cp PLAYERGENDER_MINT
	jr z, .GotClass
	cp PLAYERGENDER_MARK
	jr z, .GotClass
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .GotClass
	ld e, 1

.GotClass:
	ld a, e
	ld [wTrainerClass], a
	ld de, GoldPic
	ld b, BANK(GoldPic) ; aka BANK(LyraPic)
	ld a, [wPlayerGender]
	cp PLAYERGENDER_MINT
	jr nz, .CheckMarkPic
	ld de, MintPic
	ld b, BANK(MintPic)
	jr .GotPic
.CheckMarkPic
	cp PLAYERGENDER_MARK
	jr nz, .CheckFemalePic
	ld de, MarkPic
	jr .GotPic
.CheckFemalePic
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .GotPic
	ld de, LyraPic

.GotPic:
	ld hl, vTiles2
	ld c, 7 * 7
	call Get2bpp
	call WaitBGMap
	ld a, $1
	ldh [hBGMapMode], a
	ret

DrawIntroPlayerPic:
; Draw the player pic at its starting position.

; Get class
	ld e, GOLD
	ld a, [wPlayerGender]
	cp PLAYERGENDER_MINT
	jr z, .GotClass
	cp PLAYERGENDER_MARK
	jr z, .GotClass
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .GotClass
	ld e, LYRA
.GotClass:
	ld a, e
	ld [wTrainerClass], a

; Load pic
	ld de, GoldPic
	ld b, BANK(GoldPic) ; aka BANK(LyraPic)
	ld a, [wPlayerGender]
	cp PLAYERGENDER_MINT
	jr nz, .CheckMarkPic
	ld de, MintPic
	ld b, BANK(MintPic)
	jr .GotPic
.CheckMarkPic
	cp PLAYERGENDER_MARK
	jr nz, .CheckFemalePic
	ld de, MarkPic
	jr .GotPic
.CheckFemalePic
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .GotPic
	ld de, LyraPic
.GotPic:
	ld hl, vTiles2
	ld c, INTRO_PLAYER_PIC_SIZE * INTRO_PLAYER_PIC_SIZE
	call Get2bpp

; Draw
	xor a
	ldh [hGraphicStartTile], a
	hlcoord INTRO_PLAYER_PIC_X, INTRO_PLAYER_PIC_Y
	lb bc, INTRO_PLAYER_PIC_SIZE, INTRO_PLAYER_PIC_SIZE
	predef PlaceGraphic
	ret

GoldPic:
INCBIN "gfx/player/gold.2bpp"

LyraPic:
INCBIN "gfx/player/lyra.2bpp"

MarkPic:
INCBIN "gfx/player/mark.2bpp"

GetMintBackpic:
; Mint's backpic is uncompressed.
	ld de, MintBackpic
	lb bc, BANK(MintBackpic), 7 * 7 ; dimensions
	jr GetUncompressedPlayerBackpic

GetLyraBackpic:
; Lyra's backpic is uncompressed.
	ld de, LyraBackpic
	lb bc, BANK(LyraBackpic), 7 * 7 ; dimensions
	jr GetUncompressedPlayerBackpic

GetMarkBackpic:
; Mark's backpic is uncompressed.
	ld de, MarkBackpic
	lb bc, BANK(MarkBackpic), 7 * 7 ; dimensions

GetUncompressedPlayerBackpic:
	ld hl, vTiles2 tile $31
	call Get2bpp
	ret

