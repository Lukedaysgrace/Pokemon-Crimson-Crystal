MovePlayerPicRight:
	hlcoord 6, 4
	ld de, 1
	jr MovePlayerPic

MovePlayerPicLeft:
	hlcoord 13, 4
	ld de, -1
	; fallthrough

MovePlayerPic:
; Move player pic at hl by de * 7 tiles.
	ld c, $8
.loop
	push bc
	push hl
	push de
	xor a
	ldh [hBGMapMode], a
	lb bc, 7, 7
	predef PlaceGraphic
	xor a
	ldh [hBGMapThird], a
	call WaitBGMap
	call DelayFrame
	pop de
	pop hl
	add hl, de
	pop bc
	dec c
	ret z
	push hl
	push bc
	ld a, l
	sub e
	ld l, a
	ld a, h
	sbc d
	ld h, a
	lb bc, 7, 7
	call ClearBox
	pop bc
	pop hl
	jr .loop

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
; Draw the player pic at (6,4).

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
	ld c, 7 * 7 ; dimensions
	call Get2bpp

; Draw
	xor a
	ldh [hGraphicStartTile], a
	hlcoord 6, 4
	lb bc, 7, 7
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

