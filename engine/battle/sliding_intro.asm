BattleIntroSlidingPics:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wLYOverrides)
	ldh [rSVBK], a
	call .subfunction1
	ld a, LOW(rSCX)
	ldh [hLCDCPointer], a
	call .subfunction2
	xor a
	ldh [hLCDCPointer], a
	pop af
	ldh [rSVBK], a
	ret

.subfunction1
	call .subfunction4
	ld a, d ; $90, or $a0 for a trainer pair
	ldh [hSCX], a
	ld a, %11100100
	call DmgToCgbBGPals
	lb de, %11100100, %11100100
	call DmgToCgbObjPals
	ret

.subfunction2
	call .GetStart
	ld a, d
	srl a
	inc a
.loop1
	push af
	call .PairColumns
.loop2
	ldh a, [rLY]
	cp $60
	jr c, .loop2
	ld a, d
	ldh [hSCX], a
	call .subfunction5
	inc e
	inc e
	dec d
	dec d
	pop af
	push af
	cp $1
	jr z, .skip1
	push de
	call .subfunction3
	pop de

.skip1
	call DelayFrame
	pop af
	dec a
	jr nz, .loop1
	ret

.subfunction3
	ld hl, wVirtualOAMSprite00XCoord
	ld c, $12 ; 18
	ld de, SPRITEOAMSTRUCT_LENGTH
.loop3
	dec [hl]
	dec [hl]
	add hl, de
	dec c
	jr nz, .loop3
	ret

.subfunction4
	; Prepare the split before the first visible frame, keeping the text box
	; still.
	call .GetStart

.subfunction5
	ld hl, wLYOverrides
	ld a, d
	ld c, $3e ; 62
.loop4
	ld [hli], a
	dec c
	jr nz, .loop4
	ld a, e
	; HBlank applies each entry to the next scanline, so entry 95 is already 0.
	ld c, $21 ; 33
.loop5
	ld [hli], a
	dec c
	jr nz, .loop5
	xor a
	ld c, $31 ; 49
.loop6
	ld [hli], a
	dec c
	jr nz, .loop6
	ret

.GetStart
; d, e = where the upper (foe) and lower (player) halves start. Two trainer
; pics need 16 more pixels to come in, and so does the player at column 0.
	lb de, $90, $72
	ld a, [wDBTrainerPair]
	and a
	ret z
	lb de, $a0, $62
	ret

.PairColumns
; a = steps left. The first pic's first two columns are blank until they are
; past the right edge; then send the finished map again.
	ld b, a
	ld a, [wDBTrainerPair]
	and a
	ret z
	ld a, b
	cp $48
	jr z, .place
	cp $48 - 12
	ret nz
	xor a
	ldh [hBGMapMode], a
	ret
.place
	push de
	farcall DB_PairColumnsBack
	pop de
	ld a, 1
	ldh [hBGMapMode], a
	ret
