; Double battles: boxes opened over the field (the level-up stats, YES/NO and
; the "which move should be forgotten?" list).
;
; The field's right-hand pics and HUD texts are drawn from VRAM bank 1, so a
; box cell changes its attribute (palette and VRAM bank) as well as its tile.
; Singles can send the tiles alone; here that showed the box's letters as
; pieces of a pic, and the pics as letters once the box closed.

SECTION "Double Battle Boxes", ROMX

DB_FieldIsUp:
; nz if the doubles field is on screen (not in a full-screen menu).
	ld a, [wBattleMode]
	and a
	ret z ; the variables below mean something else outside battles
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, [wDBFullMenu]
	and a
	jr nz, .no
	ld a, [wDBScreenActive]
	and a
	ret
.no
	xor a
	ret

DB_HoldTilemap::
; Before drawing a box: nothing of it is sent until DB_ApplyTilemap.
; Does nothing outside the doubles field. Preserves bc and de.
	call DB_FieldIsUp
	ret z
	xor a
	ldh [hBGMapMode], a
	ret

DB_ApplyTilemap::
; Send the tiles together with their attributes. Carry if this was the
; doubles field; otherwise nothing is done. Preserves bc and de.
	call DB_FieldIsUp
	ret z ; (nc)
	push bc
	push de
	xor a
	ldh [hBGMapMode], a
	farcall CommitTilemapAndAttrmap
	ld a, 1
	ldh [hBGMapMode], a
	pop de
	pop bc
	scf
	ret

DB_CloseBox::
; Call_LoadTempTileMapToTileMap for a box over the field. In doubles the
; field's attributes come back with its tiles.
	call DB_FieldIsUp
	jp z, Call_LoadTempTileMapToTileMap
	xor a
	ldh [hBGMapMode], a
	call LoadTempTileMapToTileMap
	farcall DB_BuildAttrMapNoApply
	; an empty right-hand spot's blanks changed bank: keep the snapshot that
	; the next box will restore up to date
	call LoadTileMapToTempTileMap
	jr DB_ApplyTilemap
