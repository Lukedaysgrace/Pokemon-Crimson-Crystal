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

CARD_SAVE_MAGIC   EQU $c4d5
CARD_SAVE_VERSION EQU 1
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
	jr LoadBackupCardBlock.second_try

LoadBackupCardBlock::
	ld hl, sBackupCardSave
	call ReadCardSave
	ret nc
	ld hl, sCardSave
.second_try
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
	cp CARD_SAVE_VERSION
	jr nz, .bad
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	push hl
	push bc
	call SumCardBlock
	pop bc
	pop hl
	ld a, d
	cp b
	jr nz, .bad
	ld a, e
	cp c
	jr nz, .bad
	ld de, sCardBlock
	copy_card_block d, BANK(sCardSave), BANK(sCardBlock)
	call SyncLegendaryCardFlag
	call CloseSRAM
	and a
	ret
.bad
	call CloseSRAM
	scf
	ret

SumCardBlock:
; de = the sum of the bytes of the card block, or a copy of it, at hl
	ld bc, CARD_BLOCK_SIZE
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
