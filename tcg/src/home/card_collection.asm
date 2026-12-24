; reads the 60 cards of a deck in SRAM at de (sDeck*Cards), 9 bits each, to hl, where
; they are 2 bytes each and end with $0000. disables SRAM
CopyDeckFromSRAM::
	push bc
	call EnableSRAM
	push hl
	ld b, DECK_SIZE
.loop_low_bytes
	ld a, [de]
	inc de
	ld [hli], a
	inc hl
	dec b
	jr nz, .loop_low_bytes
	xor a
	ld [hli], a
	ld [hl], a
	pop hl
	inc hl
	ld b, DECK_SIZE
.next_byte
	ld a, [de]
	inc de
	ld c, a
.next_bit
	xor a
	srl c
	rla
	ld [hli], a
	inc hl
	dec b
	jr z, .done
	ld a, b
	and 7
	cp DECK_SIZE % 8
	jr nz, .next_bit
	jr .next_byte
.done
	call DisableSRAM
	pop bc
	ret

; the opposite: writes the 60 cards at hl to the deck in SRAM at de (sDeck*Cards).
; if there are fewer of them, the rest must be 0. disables SRAM
CopyDeckToSRAM::
	push bc
	call EnableSRAM
	push hl
	ld b, DECK_SIZE
.loop_low_bytes
	ld a, [hli]
	inc hl
	ld [de], a
	inc de
	dec b
	jr nz, .loop_low_bytes
	pop hl
	inc hl
	ld b, DECK_SIZE + 8 - DECK_SIZE % 8
.next_byte
	ld c, 0
.next_bit
	ld a, b
	cp 8 - DECK_SIZE % 8 + 1
	jr c, .no_card ; carry is set
	ld a, [hli]
	inc hl
	rra
	jr .got_bit
.no_card
	or a
.got_bit
	rr c
	dec b
	ld a, b
	and 7
	jr nz, .next_bit
	ld a, c
	ld [de], a
	inc de
	ld a, b
	or a
	jr nz, .next_byte
	call DisableSRAM
	pop bc
	ret

; return, in hl, the total amount of cards owned anywhere, including duplicates
GetAmountOfCardsOwned::
	push de
	push bc
	call CreateTempCardCollection
	ld hl, 0
	ld de, wTempCardCollection
.next_card
	ld a, [de]
	inc de
	and CARD_COUNT_MASK
	ld c, a
	ld b, 0
	add hl, bc
	ld a, d
	cp HIGH(wTempCardCollection + CARD_COLLECTION_SIZE)
	jr nz, .next_card
	pop bc
	pop de
	ret

; return carry if the count in sCardCollection plus the count in each deck (sDeck*)
; of the card with id given in de is 0 (if card not owned).
; also return the count (total owned amount) in a.
GetCardCountInCollectionAndDecks::
	push hl
	push de
	push bc
	push de
	call CreateTempCardCollection
	pop de
	ld hl, wTempCardCollection
	add hl, de
	ld a, [hl]
	pop bc
	pop de
	pop hl
	and CARD_COUNT_MASK
	ret nz
	scf
	ret

; return carry if the count in sCardCollection of the card with id given in de is 0.
; also return the count (amount owned outside of decks) in a.
GetCardCountInCollection::
	push hl
	call EnableSRAM
	ld hl, sCardCollection
	add hl, de
	ld a, [hl]
	call DisableSRAM
	pop hl
	and CARD_COUNT_MASK
	ret nz
	scf
	ret

; creates a list at wTempCardCollection of every card the player owns and how many
CreateTempCardCollection::
	call EnableSRAM
	ld hl, sCardCollection
	ld de, wTempCardCollection
	ld bc, CARD_COLLECTION_SIZE
	call CopyDataHLtoDE
	ld de, sDeck1Cards
	call .AddDeckCards
	ld de, sDeck2Cards
	call .AddDeckCards
	ld de, sDeck3Cards
	call .AddDeckCards
	ld de, sDeck4Cards

; adds the cards from a deck to wTempCardCollection given de = sDeck*Cards
.AddDeckCards:
	ld hl, wTempSavedDeckCards
	call CopyDeckFromSRAM
	ld hl, wTempSavedDeckCards
.next_card_loop
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	ret z
	push hl
	ld hl, wTempCardCollection
	add hl, de
	inc [hl] ; increment count
	pop hl
	jr .next_card_loop

; add card with id given in de to sCardCollection, provided that
; the player has less than MAX_AMOUNT_OF_CARD (99) of them
AddCardToCollection::
	push hl
	push de
	push bc
	push de
	call CreateTempCardCollection
	pop de
	call EnableSRAM
	ld hl, wTempCardCollection
	add hl, de
	ld a, [hl]
	and CARD_COUNT_MASK
	cp MAX_AMOUNT_OF_CARD
	jr nc, .already_max
	ld hl, sCardCollection
	add hl, de
	ld a, [hl]
	and CARD_COUNT_MASK
	inc a
	ld [hl], a
.already_max
	call DisableSRAM
	pop bc
	pop de
	pop hl
	ret

; remove a card with id given in de from sCardCollection (decrement its count if non-0)
RemoveCardFromCollection::
	push hl
	call EnableSRAM
	ld hl, sCardCollection
	add hl, de
	ld a, [hl]
	and CARD_COUNT_MASK
	jr z, .zero
	dec a
	ld [hl], a
.zero
	call DisableSRAM
	pop hl
	ret

; return the amount of different cards that the player has collected in de
; return NUM_CARDS in bc, minus 1 if VENUSAUR_LV64 or MEW_LV15 has not been collected (minus 2 if neither)
GetCardAlbumProgress::
	push hl
	call EnableSRAM
	ld bc, NUM_CARDS
	ld a, [sCardCollection + VENUSAUR_LV64]
	bit CARD_NOT_OWNED_F, a
	jr z, .next1
	dec bc ; if VENUSAUR_LV64 not owned
.next1
	ld a, [sCardCollection + MEW_LV15]
	bit CARD_NOT_OWNED_F, a
	jr z, .next2
	dec bc ; if MEW_LV15 not owned
.next2
	ld de, 0
	ld hl, sCardCollection
.next_card
	bit CARD_NOT_OWNED_F, [hl]
	jr nz, .skip
	inc de ; if this card owned
.skip
	inc hl
	ld a, h
	cp HIGH(sCardCollection + CARD_COLLECTION_SIZE)
	jr nz, .next_card
	call DisableSRAM
	pop hl
	ret
