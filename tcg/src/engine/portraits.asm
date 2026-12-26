; The duelists' portraits. The pictures are the second game's: three palettes each, and
; for the opponents three expressions. They are in gfx/duelists, see gfx.asm.

DEF PORTRAIT_WIDTH  EQU 6 ; tiles
DEF PORTRAIT_HEIGHT EQU 6 ; tiles
DEF PORTRAIT_TILES  EQU PORTRAIT_WIDTH * PORTRAIT_HEIGHT

; draw the portrait in [wCurPortrait] at tile coordinates bc, in [wPortraitSlot]:
; - 0, the player's: palettes 2 to 4, tiles $d0 to $f3
; - 1, the opponent's: palettes 5 to 7, tiles $a0 to $c3, with [wOpponentExpression]
; preserves bc, de and hl
_DrawPortrait::
	push hl
	push de
	push bc
	call BCCoordToBGMap0Address
	push de

; hl = the picture
	ld a, [wCurPortrait]
	ld c, a
	ld b, $00
	ld hl, PortraitGfxData
	add hl, bc
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	ld a, [hl]
	ld [wTempPointerBank], a
	ld h, b
	ld l, c

; number of expressions and palettes
	ld bc, 1 + 3 palettes
	ld de, wDecompressionBuffer
	call .ReadBytes
	add hl, bc
	push hl
	ld a, [wPortraitSlot]
	or a
	ld b, 2
	jr z, .got_palette
	ld b, 5
.got_palette
	ld c, 3
	ld hl, wDecompressionBuffer + 1
	farcall LoadPaletteDataFromHL
	pop hl

	ld a, [wDecompressionBuffer]
	ld b, a ; number of expressions
	ld c, EXPRESSION_NORMAL
	ld a, [wPortraitSlot]
	or a
	jr z, .got_expression
	ld a, [wOpponentExpression]
	cp b
	jr nc, .got_expression ; this one always looks the same
	ld c, a
.got_expression

; the data for each expression is next to that of the others
	ld a, c
	ld de, wDecompressionBuffer
	call .ReadPart
	ld a, b
	add c
	ld de, wDecompressionBuffer + PORTRAIT_TILES
	call .ReadPart
	ld a, b
	add b
	call .GetPart ; the tiles are after both
	ld a, l
	ld [wTempPointer], a
	ld a, h
	ld [wTempPointer + 1], a
	call .LoadTiles

; palettes
	ld a, [wPortraitSlot]
	or a
	ld c, 2
	jr z, .got_first_palette
	ld c, 5
.got_first_palette
	ld hl, wDecompressionBuffer + PORTRAIT_TILES
	ld b, PORTRAIT_TILES
.loop_palettes
	ld a, [hl]
	add c
	ld [hli], a
	dec b
	jr nz, .loop_palettes
	pop de
	push de
	call BankswitchVRAM1
	ld hl, wDecompressionBuffer + PORTRAIT_TILES
	call .CopyRows
	call BankswitchVRAM0

; tile numbers
	ld hl, wDecompressionBuffer
	call .GetFirstTile
	ld b, PORTRAIT_TILES
.loop_tile_numbers
	ld [hli], a
	inc a
	dec b
	jr nz, .loop_tile_numbers
	pop de
	ld hl, wDecompressionBuffer
	call .CopyRows

	pop bc
	pop de
	pop hl
	ret

; read PORTRAIT_TILES bytes to de from hl + a * PORTRAIT_TILES
.ReadPart
	push hl
	push bc
	call .GetPart
	ld bc, PORTRAIT_TILES
	call .ReadBytes
	pop bc
	pop hl
	ret

; hl += a * PORTRAIT_TILES
.GetPart
	or a
	ret z
	push bc
	ld bc, PORTRAIT_TILES
.loop_parts
	add hl, bc
	dec a
	jr nz, .loop_parts
	pop bc
	ret

; read bc bytes to de from [wTempPointerBank]:hl
.ReadBytes
	ld a, l
	ld [wTempPointer], a
	ld a, h
	ld [wTempPointer + 1], a
	jp CopyBankedDataToDE

.GetFirstTile
	ld a, [wPortraitSlot]
	or a
	ld a, $d0
	ret z
	ld a, $a0
	ret

; copy the tiles at the positions in wDecompressionBuffer to the portrait's place
.LoadTiles
	call .GetFirstTile
	; a is between $80 and $ff
	ld l, a
	ld h, HIGH(v0Tiles0) >> 4 ; so that tile $80 is v0Tiles1
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld d, h
	ld e, l
	ld hl, wDecompressionBuffer
	ld c, PORTRAIT_TILES
.loop_tiles
	push bc
	ld a, [hli]
	push hl
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld a, [wTempPointer]
	ld c, a
	ld a, [wTempPointer + 1]
	ld b, a
	add hl, bc
	lb bc, 1, TILE_SIZE
	push de
	call CopyGfxDataFromTempBank
	pop de
	ld hl, TILE_SIZE
	add hl, de
	ld d, h
	ld e, l
	pop hl
	pop bc
	dec c
	jr nz, .loop_tiles
	ret

; copy a square from hl to the BG map at de
.CopyRows
	ld c, PORTRAIT_HEIGHT
.loop_rows
	push bc
	push de
	ld b, PORTRAIT_WIDTH
	call SafeCopyDataHLtoDE
	pop de
	ld a, TILEMAP_WIDTH
	add e
	ld e, a
	jr nc, .no_carry
	inc d
.no_carry
	pop bc
	dec c
	jr nz, .loop_rows
	ret

INCLUDE "data/duel/portraits.asm"
