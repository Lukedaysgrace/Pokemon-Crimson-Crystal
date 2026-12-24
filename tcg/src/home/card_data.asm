; load data of card with text id of name at de to wLoadedCard1
LoadCardDataToBuffer1_FromName::
	push de
	ld de, 0
.find_card_loop
	call GetNextCardID
	pop bc
	ret c
	push bc
	push de
	call GetCardName
	ld a, b
	cp d
	jr nz, .no_match
	ld a, c
	cp e
.no_match
	pop de
	jr nz, .find_card_loop
	pop bc
	jp LoadCardDataToBuffer1_FromCardID

; the card ID after the one at de, in the order of the IDs. carry if there are no more
GetNextCardID::
	inc de
	ld a, e
	cp NUM_OLD_CARDS + 1
	jr nz, .not_last_old
	ld a, d
	or a
	jr nz, .not_last_old
	ld de, FIRST_NEW_CARD
.not_last_old
	ld a, d
	or a
	ret z
	ld a, e
	cp LOW(FIRST_NEW_CARD + NUM_NEW_CARDS)
	ccf
	ret

; load data of card with id at de to wLoadedCard2
LoadCardDataToBuffer2_FromCardID::
	push hl
	ld hl, wLoadedCard2
	jr LoadCardDataToHL_FromCardID

; load data of card with id at de to wLoadedCard1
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

; return in a the type (TYPE_* constant) of the card with id at de
GetCardType::
	push hl
	call GetCardPointer
	jr c, .done
	call KernelReadByte
	or a
.done
	pop hl
	ret

; return in de the 2-byte text id of the name of the card with id at de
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

; from the card id in de, returns type into a, rarity into b, and set into c
GetCardTypeRarityAndSet::
	push hl
	push de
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

; a = CARD_DATA_DARK of the card with id at de, nz if it's not 0. preserves de, hl
CheckIfCardIDIsDarkPokemon::
	push hl
	push de
	call GetCardPointer
	jr c, .done
	ld de, CARD_DATA_DARK
	add hl, de
	call KernelReadByte
	or a
.done
	pop de
	pop hl
	ret

; return at hl the pointer to the data of the card with id at de, to be read with
; the kernel's data routines (this sets hDataBank)
; return carry if de was out of bounds, so no pointer was returned
; cards from $100 up are those of the second game, with a table and a bank of their own
GetCardPointer::
	push de
	push bc
	ld l, e
	ld h, $0
	add hl, hl
	ld a, d
	or a
	jr nz, .new_card
	ld a, e
	cp NUM_OLD_CARDS + 1
	ccf
	jr c, .out_of_bounds
	ld bc, CardPointers
	ld a, BANK(CardPointers)
	jr .read_pointer
.new_card
	dec a ; is d HIGH(FIRST_NEW_CARD)?
	add $ff
	jr c, .out_of_bounds
	ld a, e
	cp NUM_NEW_CARDS
	ccf
	jr c, .out_of_bounds
	ld bc, NewCardPointers
	ld a, BANK(NewCardPointers)
.read_pointer
	add hl, bc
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
; card_gfx_index = (<Name>CardGfx - CardGraphics) / 8  (using absolute ROM addresses)
; also copies the card's three palettes to wCardPalettes, and which of them each
; tile uses to wCardAttributes. the first game's cards only have one palette
LoadCardGfx::
	ld a, h
	push af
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
	call KernelCopyCardGfx
	pop af ; high byte of card_gfx_index
	cp HIGH((BANK(NewCardGraphics) - BANK(CardGraphics)) * $4000 / 8)
	jr nc, .new_card
	ld bc, PAL_SIZE
	ld de, wCardPalettes
	call KernelCopyData
	xor a
	ld hl, wCardAttributes
	ld b, CARD_GFX_TILES
.clear_loop
	ld [hli], a
	dec b
	jr nz, .clear_loop
	ret
.new_card
	; the numbers of the palettes are packed, two bits each. load them at the end
	; of the unpacked ones
	ld bc, 3 palettes
	ld de, wCardPalettes
	call KernelCopyData
	ld bc, CARD_GFX_TILES / 4
	ld de, wCardAttributes + CARD_GFX_TILES * 3 / 4
	call KernelCopyData
	ld hl, wCardAttributes + CARD_GFX_TILES * 3 / 4
	ld de, wCardAttributes
	ld b, CARD_GFX_TILES / 4
.unpack_loop
	ld a, [hli]
	ld c, a
REPT 3
	ld a, c
	and %11
	ld [de], a
	inc de
	srl c
	srl c
ENDR
	ld a, c
	ld [de], a
	inc de
	dec b
	jr nz, .unpack_loop
	ret

; return in de the place of the card with id at de in lists of cards. preserves hl
GetCardSortOrder::
	push hl
	ld l, e
	ld h, 0
	add hl, hl
	ld a, d
	or a
	ld de, CardOrders - 2
	jr z, .got_table
	ld de, CardOrders.new_cards
.got_table
	add hl, de
	ld a, BANK(CardOrders)
	ldh [hDataBank], a
	call KernelReadByte
	ld e, a
	inc hl
	call KernelReadByte
	ld d, a
	pop hl
	ret

; the card ID that comes after the one at de in lists of cards, or the first one if it is 0.
; carry if there are no more. preserves hl and bc
GetNextCardIDInOrder::
	push hl
	push bc
	ld a, d
	or e
	call nz, GetCardSortOrder
	ld h, d
	ld l, e
	add hl, hl
	ld de, CardsInOrder
	add hl, de
	ld a, BANK(CardsInOrder)
	ldh [hDataBank], a
	call KernelReadByte
	ld e, a
	inc hl
	call KernelReadByte
	ld d, a
	pop bc
	pop hl
	or e
	ret nz
	scf
	ret
