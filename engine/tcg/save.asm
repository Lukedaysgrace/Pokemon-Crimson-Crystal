; The card collection in the save file.
;
; What the card game works on is the live block, sCardBlock, in an SRAM bank that is
; otherwise unused. It would survive turning the game off by itself, but then
; players could keep cards while going back to an earlier save, so it only counts
; once it has been copied here, along with everything else that is saved: the main
; copy with the main copy and the backup with the backup. Loading copies it back.
;
; Each copy has a magic number, a version and a checksum. A file saved before
; there were cards has something else there, which means: no cards.
;
; Version 1 is from before the cards of the second game: a collection of 256 and decks
; of one byte for each card. ConvertCardSave makes the present kind out of it.

CARD_SAVE_MAGIC   EQU $c4d5
CARD_SAVE_VERSION EQU 2
CARD_SAVE_DATA    EQU 5 ; bytes before the block itself

copy_card_block: MACRO
; Copy the card block from hl in SRAM bank \2 to de in bank \3, a byte at a time
; because there is nowhere to put it in between. \1 (h or d) is the high byte of
; the pointer to sCardBlock, whose end is at a page boundary.
.copy
	ld a, \2
	ld [MBC3SRamBank], a
	ld a, [hli]
	ld b, a
	ld a, \3
	ld [MBC3SRamBank], a
	ld a, b
	ld [de], a
	inc de
	ld a, \1
	cp HIGH(sCardBlockEnd)
	jr nz, .copy
ENDM
	assert LOW(sCardBlockEnd) == 0

SaveCardBlock::
	ld hl, sCardSave
	jr WriteCardSave

SaveBackupCardBlock::
	ld hl, sBackupCardSave
	; fallthrough

WriteCardSave:
	push hl
	; not a good copy until all of it is there
	ld a, BANK(sCardSave)
	call GetSRAMBank
	xor a
	ld [hli], a
	ld [hli], a
	ld bc, CARD_SAVE_DATA - 2
	add hl, bc
	ld d, h
	ld e, l
	ld hl, sCardBlock
	copy_card_block h, BANK(sCardBlock), BANK(sCardSave)

	ld a, BANK(sCardBlock)
	call GetSRAMBank
	ld hl, sCardBlock
	call SumCardBlock
	ld a, BANK(sCardSave)
	call GetSRAMBank
	pop hl
	inc hl
	inc hl
	ld a, CARD_SAVE_VERSION
	ld [hli], a
	ld a, e
	ld [hli], a
	ld [hl], d
	ld bc, -CARD_SAVE_DATA + 1
	add hl, bc
	ld a, LOW(CARD_SAVE_MAGIC)
	ld [hli], a
	ld [hl], HIGH(CARD_SAVE_MAGIC)
	jp CloseSRAM

LoadCardBlock::
	ld hl, sCardSave
	call ReadCardSave
	ret nc
	ld hl, sBackupCardSave
	call ReadCardSave
	ret nc
	jr LoadBackupCardBlock.try_old_backup

LoadBackupCardBlock::
	ld hl, sBackupCardSave
	call ReadCardSave
	ret nc
	ld hl, sOldBackupCardSave
	call ReadCardSave
	ret nc
	ld hl, sCardSave
	call ReadCardSave
	ret nc
.try_old_backup
	ld hl, sOldBackupCardSave
	call ReadCardSave
	ret nc
	; fallthrough

ClearCardBlock::
; No cards: a new game, or a save from before the card game.
	ld a, BANK(sCardBlock)
	call GetSRAMBank
	ld hl, sCardBlock
	ld bc, CARD_BLOCK_SIZE
	xor a
	call ByteFill
	jp CloseSRAM

ReadCardSave:
; Load the copy at hl if it is a good one, or else return carry.
	ld a, BANK(sCardSave)
	call GetSRAMBank
	ld a, [hli]
	cp LOW(CARD_SAVE_MAGIC)
	jr nz, .bad
	ld a, [hli]
	cp HIGH(CARD_SAVE_MAGIC)
	jr nz, .bad
	ld a, [hli]
	dec a
	jr z, .version_1
	cp CARD_SAVE_VERSION - 1
	jr nz, .bad
	ld bc, CARD_BLOCK_SIZE
	call CheckCardSaveSum
	jr nz, .bad
	ld de, sCardBlock
	copy_card_block d, BANK(sCardSave), BANK(sCardBlock)
	call SyncLegendaryCardFlag
	call CloseSRAM
	and a
	ret

.version_1
	ld bc, OLD_CARD_BLOCK_SIZE
	call CheckCardSaveSum
	jr nz, .bad
	call ConvertCardSave
	ld a, BANK(sCardBlock)
	call GetSRAMBank
	call SyncLegendaryCardFlag
	call CloseSRAM
	and a
	ret

.bad
	call CloseSRAM
	scf
	ret

CheckCardSaveSum:
; hl = the sum that belongs to the bc bytes after it. Returns z if it is right, and hl
; at those bytes.
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	push hl
	push de
	call SumBytes
	pop bc
	pop hl
	ld a, d
	cp b
	ret nz
	ld a, e
	cp c
	ret

; where things were in the block of version 1
OLD_CARD_BLOCK_SIZE EQU $400
OLD_CARD_COLLECTION_SIZE EQU $100
OLD_CARD_DECK_SIZE EQU 24 + TCG_DECK_SIZE ; name and cards
OLD_CARD_REST_SIZE EQU TCG_sCrimsonProgress + $100 - TCG_sCurrentlySelectedDeck
CARD_NOT_OWNED EQU $80 ; as in tcg/src/constants

ConvertCardSave:
; hl = the block of version 1, in the bank of sCardSave. Fill sCardBlock from it.
	push hl
	call ClearCardBlock
	pop hl
	ld de, TCG_sCardCollection
	ld bc, OLD_CARD_COLLECTION_SIZE
	call CopyFromCardSave
	; the second game's cards: none yet
	push hl
	ld a, BANK(sCardBlock)
	call GetSRAMBank
	ld h, d
	ld l, e
	ld bc, TCG_sDeck1Cards - 24 - (TCG_sCardCollection + OLD_CARD_COLLECTION_SIZE)
	ld a, CARD_NOT_OWNED
	call ByteFill
	pop hl
	; the high bits of the cards in decks stay 0
	ld de, TCG_sDeck1Cards - 24
	ld a, TCG_NUM_DECKS
.deck
	push af
	push de
	ld bc, OLD_CARD_DECK_SIZE
	call CopyFromCardSave
	pop de
	push hl
	ld hl, TCG_sDeck2Cards - TCG_sDeck1Cards
	add hl, de
	ld d, h
	ld e, l
	pop hl
	pop af
	dec a
	jr nz, .deck
	assert TCG_sDeck1Cards - 24 + TCG_NUM_DECKS * (TCG_sDeck2Cards - TCG_sDeck1Cards) == TCG_sCurrentlySelectedDeck
	ld bc, OLD_CARD_REST_SIZE
	; fallthrough

CopyFromCardSave:
; Copy bc bytes from hl in the bank of sCardSave to de in that of sCardBlock.
.copy
	ld a, BANK(sCardSave)
	call GetSRAMBank
	ld a, [hli]
	push af
	ld a, BANK(sCardBlock)
	call GetSRAMBank
	pop af
	ld [de], a
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .copy
	ret

SumCardBlock:
; de = the sum of the bytes of the card block, or a copy of it, at hl
	ld bc, CARD_BLOCK_SIZE
	; fallthrough

SumBytes:
; de = the sum of the bc bytes at hl
	ld de, 0
.loop
	ld a, [hli]
	add e
	ld e, a
	adc d
	sub e
	ld d, a
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ret
