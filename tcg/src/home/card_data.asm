; load data of card with text id of name at de to wLoadedCard1
LoadCardDataToBuffer1_FromName::
	ld a, BANK(CardPointers)
	ldh [hDataBank], a
	ld hl, CardPointers + 2 ; skip first NULL pointer
.find_card_loop
	call ReadCardWord
	ld a, b
	or c
	ret z
	push hl
	ld hl, CARD_DATA_NAME
	add hl, bc
	push bc
	call ReadCardWord
	ld a, c
	cp e
	jr nz, .no_match
	ld a, b
	cp d
.no_match
	pop bc
	pop hl
	jr nz, .find_card_loop
	ld h, b
	ld l, c
	ld de, wLoadedCard1
	ld bc, PKMN_CARD_DATA_LENGTH
	jp KernelCopyData

; read the word at [hDataBank]:hl into bc, and move hl past it
ReadCardWord:
	call KernelReadByte
	inc hl
	ld c, a
	call KernelReadByte
	inc hl
	ld b, a
	ret

; load data of card with id at e to wLoadedCard2
LoadCardDataToBuffer2_FromCardID::
	push hl
	ld hl, wLoadedCard2
	jr LoadCardDataToHL_FromCardID

; load data of card with id at e to wLoadedCard1
LoadCardDataToBuffer1_FromCardID::
	push hl
	ld hl, wLoadedCard1
;	fallthrough

LoadCardDataToHL_FromCardID::
	push de
	push bc
	push hl
	call GetCardPointer
	pop de
	jr c, .done
	ld bc, PKMN_CARD_DATA_LENGTH
	call KernelCopyData
	or a
.done
	pop bc
	pop de
	pop hl
	ret

; return in a the type (TYPE_* constant) of the card with id at e
GetCardType::
	push hl
	call GetCardPointer
	jr c, .done
	call KernelReadByte
	or a
.done
	pop hl
	ret

; return in de the 2-byte text id of the name of the card with id at e
GetCardName::
	push hl
	call GetCardPointer
	jr c, .done
	ld de, CARD_DATA_NAME
	add hl, de
	call KernelReadByte
	ld e, a
	inc hl
	call KernelReadByte
	ld d, a
	or a
.done
	pop hl
	ret

; from the card id in a, returns type into a, rarity into b, and set into c
GetCardTypeRarityAndSet::
	push hl
	push de
	ld d, 0
	ld e, a
	call GetCardPointer
	jr c, .done
	call KernelReadByte ; CARD_DATA_TYPE
	ld e, a
	ld bc, CARD_DATA_RARITY
	add hl, bc
	call KernelReadByte ; CARD_DATA_RARITY
	ld b, a
	inc hl
	call KernelReadByte ; CARD_DATA_SET
	ld c, a
	ld a, e
	or a
.done
	pop de
	pop hl
	ret

; return at hl the pointer to the data of the card with id at e, to be read with
; the kernel's data routines (this sets hDataBank)
; return carry if e was out of bounds, so no pointer was returned
GetCardPointer::
	push de
	push bc
	ld l, e
	ld h, $0
	add hl, hl
	ld bc, CardPointers
	add hl, bc
	ld a, h
	cp HIGH(CardPointers + 2 + (2 * NUM_CARDS))
	jr nz, .nz
	ld a, l
	cp LOW(CardPointers + 2 + (2 * NUM_CARDS))
.nz
	ccf
	jr c, .out_of_bounds
	ld a, BANK(CardPointers)
	ldh [hDataBank], a
	call KernelReadByte
	inc hl
	ld c, a
	call KernelReadByte
	ld h, a
	ld l, c
	or a
.out_of_bounds
	pop bc
	pop de
	ret

; input:
; hl = card_gfx_index
; de = where to load the card gfx to
; bc are supposed to be $30 (number of tiles of a card gfx) and TILE_SIZE respectively
; card_gfx_index = (<Name>CardGfx - CardGraphics) / 8  (using absolute ROM addresses)
; also copies the card's palette to wCardPalette
LoadCardGfx::
	push hl
	; first, get the bank with the card gfx is at
	srl h
	srl h
	srl h
	ld a, BANK(CardGraphics)
	add h
	ldh [hDataBank], a
	pop hl
	; once we have the bank, get the pointer: multiply by 8 and discard the bank offset
	add hl, hl
	add hl, hl
	add hl, hl
	res 7, h
	set 6, h ; $4000 ≤ hl ≤ $7fff
	call KernelCopyGfxData
	ld bc, PAL_SIZE
	ld de, wCardPalette
	jp KernelCopyData
