SECTION "Double Battle Font", ROMX
; The doubles HUD's 4x8 font and its renderer (DB_RenderNarrow's far half).

DB_RenderNarrowFar::
; Render the string at de (bank 5, "@" ends it) into c tiles at hl (bank 5),
; two 4-pixel glyphs per tile.
	ld a, [wDBRenderDest]
	ld l, a
	ld a, [wDBRenderDest + 1]
	ld h, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBString)
	ldh [rSVBK], a
.tile
	push bc
	ld a, [de]
	cp "@"
	jr z, .space1
	inc de
	jr .got1
.space1
	ld a, " "
.got1
	ld b, a
	ld a, [de]
	cp "@"
	jr z, .space2
	inc de
	jr .got2
.space2
	ld a, " "
.got2
	ld c, a
	; rows: (glyph b << 4) | glyph c
	push de
	push hl
	ld l, b
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, DBNarrowFont
	add hl, de
	ld d, h
	ld e, l ; de = left glyph
	ld l, c
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, DBNarrowFont
	add hl, bc ; hl = right glyph
	ld b, h
	ld c, l
	pop hl
	ld a, 8
.row
	push af
	ld a, [de]
	swap a
	push hl
	ld h, b
	ld l, c
	or [hl]
	pop hl
	ld [hli], a
	ld [hli], a
	inc de
	inc bc
	pop af
	dec a
	jr nz, .row
	pop de
	pop bc
	dec c
	jr nz, .tile
	pop af
	ldh [rSVBK], a
	ret

INCLUDE "data/battle/narrow_font.asm"
