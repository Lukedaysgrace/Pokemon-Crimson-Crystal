; OAM readers share the "Battle Anim Data" bank with the OAM table.
; Object/GFX readers live separately in object_readers.asm.

BattleAnimOAMUpdate:
	call InitBattleAnimBuffer
	farcall DB_AnimObjOffset ; doubles: move it onto the doubles pic spots
	farcall GetBattleAnimFrame
	ld a, h
	cp HIGH(OAMDOWAIT_COMMAND)
	jp z, .done
	cp HIGH(OAMDELANIM_COMMAND)
	jp z, .delete

	push hl
	ld hl, wBattleAnimTempOAMFlags
	ld a, [wBattleAnimTempFrameOAMFlags]
	xor [hl]
	and PRIORITY | Y_FLIP | X_FLIP
	ld [hl], a
	call .SetDynamicTileData
	pop hl

	push bc
	call GetBattleAnimOAMPointer
	ld a, [wBattleAnimTempTileID]
	add [hl] ; tile offset
	ld [wBattleAnimTempTileID], a
	inc hl
	ld a, [hli] ; oam data length
	ld c, a
	ld a, [hli] ; oam data pointer
	ld h, [hl]
	ld l, a
	ld a, [wBattleAnimOAMPointerLo]
	ld e, a
	ld d, HIGH(wVirtualOAM)

.loop
	; Y Coord
	ld a, [wBattleAnimTempYCoord]
	ld b, a
	ld a, [wBattleAnimTempYOffset]
	add b
	ld b, a
	push hl
	ld a, [hl]
	ld hl, wBattleAnimTempOAMFlags
	bit OAM_Y_FLIP, [hl]
	jr z, .no_yflip
	add $8
	xor $ff
	inc a
.no_yflip
	pop hl
	add b
	ld [de], a

	; X Coord
	inc hl
	inc de
	ld a, [wBattleAnimTempXCoord]
	ld b, a
	ld a, [wBattleAnimTempXOffset]
	add b
	ld b, a
	push hl
	ld a, [hl]
	ld hl, wBattleAnimTempOAMFlags
	bit OAM_X_FLIP, [hl]
	jr z, .no_xflip
	add $8
	xor $ff
	inc a
.no_xflip
	pop hl
	add b
	ld [de], a

	; Tile ID
	inc hl
	inc de
	ld a, [wBattleAnimTempTileID]
	add BATTLEANIM_BASE_TILE
	add [hl]
	ld [de], a

	; Attributes
	inc hl
	inc de
	ld a, [wBattleAnimTempOAMFlags]
	ld b, a
	ld a, [hl]
	xor b
	and PRIORITY | Y_FLIP | X_FLIP
	ld b, a
	ld a, [hl]
	and OBP_NUM
	or b
	ld b, a
	ld a, [wBattleAnimTempPalette]
	; A sprite flagged BATTLEANIM_OAM_NEXT_PAL uses the following object
	; palette (e.g. the apple's green leaf over its red body).
	bit BATTLEANIM_OAM_NEXT_PAL_F, [hl]
	jr z, .same_palette
	inc a
.same_palette
	and PALETTE_MASK | VRAM_BANK_1
	or b
	ld [de], a

	inc hl
	inc de
	ld a, e
	ld [wBattleAnimOAMPointerLo], a
	cp LOW(wVirtualOAMEnd)
	jr nc, .exit_set_carry
	dec c
	jr nz, .loop
	pop bc
	jr .done

.delete
	call DeinitBattleAnimation_DataBank

.done
	and a
	ret

.exit_set_carry
	pop bc
	scf
	ret

.SetDynamicTileData:
; Ported from polishedcrystal (core.asm .SetDynamicTileData).
; A few framesets ("dynamic" framesets in PC) pick their orientation at
; runtime from BATTLEANIMSTRUCT_11 (PC's VAR3): bits 0-2 = direction octant,
; bit 3 = BG priority. Their GFX contain three base orientations ordered
; E (+$0 tiles), S (+$4), NE (+$8); the other five directions are produced
; by x/y-flipping one of those. STRUCT_11 is written by RadialInit,
; RadialMoveIn, DarkPulse and NightSlash. Without this hook Poison Jab /
; Dark Pulse needles all render as the unflipped E sprite and Bug Buzz's
; growing waves index the wrong tiles (offsets $fc/$f8 assume the NE +$8
; base), so the waves never appear.
; PC's dynamic framesets are a contiguous high range; CC's equivalents are
; scattered, so match them explicitly. All four are object-referenced and
; therefore < $100 (see POLISHED_ANIM_PORT_HANDOFF.md).
	ld hl, BATTLEANIMSTRUCT_FRAMESET_ID_HI
	add hl, bc
	ld a, [hl]
	and a
	ret nz
	ld hl, BATTLEANIMSTRUCT_FRAMESET_ID
	add hl, bc
	ld a, [hl]
	cp BATTLEANIMFRAMESET_PC_BUG_BUZZ
	jr z, .dynamic
	cp BATTLEANIMFRAMESET_PC_POISON_JAB
	jr z, .dynamic
	cp BATTLEANIMFRAMESET_PC_CUT_HORIZONTAL
	jr z, .dynamic
	cp BATTLEANIMFRAMESET_PC_SUCKER_PUNCH
	ret nz

.dynamic
	; Graphics are ordered in E S NE order.
	ld hl, BATTLEANIMSTRUCT_11
	add hl, bc
	ld a, [hl]

	; Perhaps set priority
	bit 3, a
	push af
	and $7
	add a
	add LOW(.dynamic_tile_data)
	ld l, a
	adc HIGH(.dynamic_tile_data)
	sub l
	ld h, a
	pop af

	; First, set XY flip.
	ld a, [hli]
	jr z, .no_priority
	or PRIORITY
.no_priority
	push hl
	ld hl, wBattleAnimTempOAMFlags
	xor [hl]
	ld [hl], a
	pop hl
	ld a, [hl]

	; Then, adjust tile ID
	ld hl, wBattleAnimTempTileID
	add [hl]
	ld [hl], a
	ret

.dynamic_tile_data
	db X_FLIP, $00 ; W
	db X_FLIP, $08 ; NW
	db Y_FLIP, $04 ; N
	db 0, $08 ; NE
	db Y_FLIP, $00 ; E
	db Y_FLIP, $08 ; SE
	db X_FLIP, $04 ; S
	db X_FLIP | Y_FLIP, $08 ; SW

InitBattleAnimBuffer:
	ld hl, BATTLEANIMSTRUCT_01
	add hl, bc
	ld a, [hl]

	and PRIORITY
	ld [wBattleAnimTempOAMFlags], a
	xor a
	ld [wBattleAnimTempFrameOAMFlags], a
	ld hl, BATTLEANIMSTRUCT_PALETTE
	add hl, bc
	ld a, [hl]
	ld [wBattleAnimTempPalette], a
	ld hl, BATTLEANIMSTRUCT_02
	add hl, bc
	ld a, [hl]
	ld [wBattleAnimTempField02], a
	ld hl, BATTLEANIMSTRUCT_TILEID
	add hl, bc
	ld a, [hli]
	ld [wBattleAnimTempTileID], a
	ld a, [hli]
	ld [wBattleAnimTempXCoord], a
	ld a, [hli]
	ld [wBattleAnimTempYCoord], a
	ld a, [hli]
	ld [wBattleAnimTempXOffset], a
	ld a, [hli]
	ld [wBattleAnimTempYOffset], a

	ldh a, [hBattleTurn]
	and a
	ret z

	ld hl, BATTLEANIMSTRUCT_01
	add hl, bc
	ld a, [hl]
	ld [wBattleAnimTempOAMFlags], a
	bit 0, [hl]
	ret z

	ld hl, BATTLEANIMSTRUCT_XCOORD
	add hl, bc
	ld a, [hli]
	ld d, a
	ld a, (-10 * 8) + 4
	sub d
	ld [wBattleAnimTempXCoord], a
	ld a, [hli]
	ld d, a
	ld a, [wBattleAnimTempField02]
	cp $ff
	jr nz, .vertical_flip
	ld a, 5 * 8
	jr .done

.vertical_flip
	sub d
	push af
	push hl
	push bc
	ld hl, wFXAnimID
	ld a, [hli]
	ld c, a
	ld b, [hl]
	ld de, 2
	ld hl, .extra_offset_moves
	call IsInHalfwordArray
	pop bc
	pop hl
	pop de
	sbc a
	and -(1 * 8)
.done
	add a, d
	ld [wBattleAnimTempYCoord], a
	ld a, [hli]
	xor $ff
	inc a
	ld [wBattleAnimTempXOffset], a
	ret

.extra_offset_moves
	dw KINESIS
	dw SOFTBOILED
	dw MILK_DRINK
	dw -1

DeinitBattleAnimation_DataBank:
	ld hl, BATTLEANIMSTRUCT_INDEX
	add hl, bc
	ld [hl], $0
	ret

GetBattleAnimOAMPointer:
; hl = 16-bit OAM set id
	ld de, BattleAnimOAMData
	add hl, hl
	add hl, hl
	add hl, de
	ret
