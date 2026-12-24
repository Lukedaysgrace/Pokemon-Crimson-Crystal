; The kernel: the only TCG code that runs from RAM.
;
; TCG's home bank used to be in ROM0, which it could rely on being mapped at all
; times. Here ROM0 belongs to Crimson Crystal, so TCG's home code lives in the
; "common block": the same bytes at the same address in every TCG code bank (see
; tools/tcg/link.py). Common code can therefore switch between code banks and
; keep running, just as it did in ROM0.
;
; What it cannot do is map a bank without the common block: card art, text,
; fonts, animations, audio. Everything that does so is here, and is copied to
; WRAM by EnterTCG. Interrupts can arrive while such a bank is mapped, so their
; first and last steps are here too.
;
; The kernel sits in 1764 bytes that the original game reserves after wd698 and
; never touches.

SECTION "Kernel image", ROMX

KernelImage::
LOAD "Kernel", WRAM0[$d700]
KernelStart::

; interrupt entry points. Crimson's vectors have already pushed af, bc, de, hl.

; Called through entry 7 of the VBlank table in Crimson's home/vblank.asm.
KernelVBlank::
	pop hl ; drop the return address: never go back into Crimson's VBlank
	call KernelPushBank
	call VBlankHandler
	jr KernelInterruptDone

; Jumped to from Crimson's Timer vector while hInterruptOwner is set.
KernelTimer::
	call KernelPushBank
	call TimerHandler
;	fallthrough
KernelInterruptDone:
	pop af
	ldh [hDataBank], a
	pop af
	rst Bankswitch
	pop hl
	pop de
	pop bc
	pop af
	reti

; Reached from Crimson's LCD vector through hLCDInterruptFunctionTarget,
; which has pushed only af and hl.
KernelLCD::
	call KernelPushBank
	call wLCDCFunctionTrampoline
	pop af
	ldh [hDataBank], a
	pop af
	rst Bankswitch
	pop hl
	pop af
	reti

; push the mapped bank and hDataBank under the return address, map common code.
; destroys af and hl
KernelPushBank:
	pop hl
	ldh a, [hBankROM]
	push af
	ldh a, [hDataBank]
	push af
	ld a, BANK("Common")
	rst Bankswitch
	jp hl

; rst FarCall: bank byte, then address, follow the rst.
; All registers and flags go through in both directions.
KernelFarCall::
	push hl
	push hl
	push hl
	push hl
	push de
	push af
	ld hl, sp+$d
	ld d, [hl]
	dec hl
	ld e, [hl]
	dec hl
	ld [hl], $0
	dec hl
	ldh a, [hBankROM]
	ld [hld], a
	ld [hl], HIGH(KernelSwitchToBankAtSP)
	dec hl
	ld [hl], LOW(KernelSwitchToBankAtSP)
	dec hl
	inc de
	inc de
	ld a, [de]
	ld [hld], a
	dec de
	ld a, [de]
	ld [hl], a
	dec de
	ld a, [de]
	inc de
	rst Bankswitch
	ld hl, sp+$d
	inc de
	inc de
	ld [hl], d
	dec hl
	ld [hl], e
	pop af
	pop de
	pop hl
	ret

; switch to the ROM bank at sp+4
KernelSwitchToBankAtSP:
	push af
	push hl
	ld hl, sp+$04
	ld a, [hl]
	rst Bankswitch
	pop hl
	pop af
	inc sp
	inc sp
	ret

; The routines below work on data in bank [hDataBank].
; Interrupt handlers use them as well, so the bank to go back to is kept on the
; stack, and hDataBank itself is preserved by the interrupt code above.

MACRO map_data_bank
	ldh a, [hBankROM]
	push af
	ldh a, [hDataBank]
	rst Bankswitch
ENDM

MACRO unmap_data_bank
	pop af
	rst Bankswitch
ENDM

; copy bc bytes from [hDataBank]:hl to de. leaves hl and de after the data
KernelCopyData::
	map_data_bank
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec bc
	ld a, c
	or b
	jr nz, .loop
	unmap_data_bank
	ret

; a = byte at [hDataBank]:hl. preserves everything else but flags
KernelReadByte::
	push bc
	map_data_bank
	ld c, [hl]
	unmap_data_bank
	ld a, c
	pop bc
	ret

; a = next character of the text at hl, which is in RAM, in the current bank
; if hTextBank is 0, or otherwise in bank [hTextBank].
; increments hl. preserves everything else but flags
KernelReadText::
	ldh a, [hTextBank]
	or a
	jr z, .current_bank
	push bc
	ld b, a
	ldh a, [hBankROM]
	ld c, a
	ld a, b
	rst Bankswitch
	ld b, [hl]
	ld a, c
	rst Bankswitch
	ld a, b
	pop bc
	inc hl
	ret
.current_bank
	ld a, [hli]
	ret

; CopyGfxData for graphics at [hDataBank]:hl
KernelCopyGfxData::
	map_data_bank
	call .copy
	unmap_data_bank
	ret

.copy
; same as CopyGfxData
	ld a, [wLCDC]
	rla
	jr nc, .next_tile
.hblank_copy
	push bc
	push hl
	push de
	ld b, c
	call HblankCopyDataHLtoDE
	ld b, $0
	pop hl
	add hl, bc
	ld e, l
	ld d, h
	pop hl
	add hl, bc
	pop bc
	dec b
	jr nz, .hblank_copy
	ret
.next_tile
	push bc
.copy_tile
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .copy_tile
	pop bc
	dec b
	jr nz, .next_tile
	ret

; unpack the picture of a card at [hDataBank]:hl to de in VRAM. returns hl after it.
; for the format see tools/tcg/card_art.py
KernelCopyCardGfx::
	map_data_bank
	call .unpack
	unmap_data_bank
	ret

.unpack
	xor a
	ld [wCardTileBuffer + TILE_SIZE], a
	ld [wCardTileBuffer + TILE_SIZE + 1], a
	ld b, CARD_GFX_TILES
.next_tile
	push bc
	push de
	; the last two bytes of the tile before
	ld de, wCardTileBuffer
	ld a, [wCardTileBuffer + TILE_SIZE]
	ld [de], a
	inc e
	ld a, [wCardTileBuffer + TILE_SIZE + 1]
	ld [de], a
	inc e
	ld b, 2
.next_half
	push bc
	ld a, [hli]
	ld c, a ; which bytes are the same as the one two before
	ld b, 8
.next_byte
	sla c
	jr c, .same
	ld a, [hli]
	jr .got_byte
.same
	dec e
	dec e
	ld a, [de]
	inc e
	inc e
.got_byte
	ld [de], a
	inc e
	dec b
	jr nz, .next_byte
	pop bc
	dec b
	jr nz, .next_half
	pop de
	push hl
	ld hl, wCardTileBuffer + 2
	lb bc, 1, TILE_SIZE
	call KernelCopyGfxData.copy
	pop hl
	pop bc
	dec b
	jr nz, .next_tile
	ret

; Copy1bppTiles for graphics at [hDataBank]:de
KernelCopy1bppTiles::
	map_data_bank
	ld b, $80
.tile_loop
	ld c, TILE_SIZE_1BPP
.pixel_loop
	ld a, [de]
	inc de
	ld [hli], a
	ld [hli], a
	dec c
	jr nz, .pixel_loop
	dec b
	jr nz, .tile_loop
	unmap_data_bank
	ret

; copy b bytes of data from hl to de, but only during hblank
HblankCopyDataHLtoDE::
	push bc
.loop
	ei
	di
	ldh a, [rSTAT]       ;
	and STAT_MODE        ;
	jr nz, .loop         ; assert hblank
	ld a, [hl]
	ld [de], a
	ldh a, [rSTAT]       ;
	and STAT_MODE        ;
	jr nz, .loop         ; assert still in hblank
	ei
	inc hl
	inc de
	dec b
	jr nz, .loop
	pop bc
	ret

; DecompressData for data in bank [hDataBank]
KernelDecompressData::
	map_data_bank
	call DecompressData
	unmap_data_bank
	ret

INCLUDE "crimson/decompress.asm"

; jumps to hl in the bank with the current sound effect ("Audio 3" or "Audio 4"), then switches back to "Audio 1"
Bankswitch3dTo3f::
	push af
	ld a, [wCurSfxBank]
	rst Bankswitch
	pop af
	ld bc, .return
	push bc
	jp hl
.return
	ld a, BANK("Audio 1")
	rst Bankswitch
	ret

; Leave for good: A + B + Start + Select, exactly as if the power was cycled.
; Crimson's Init clears RAM and sets up every register itself.
KernelReset::
	di
	xor a
	ld [rRAMG], a
	ldh [rIE], a
	ldh [rIF], a
	ldh [rTAC], a
	; Init waits for VBlank, which only comes with the LCD on
	ld a, LCDC_ON
	ldh [rLCDC], a
	ld a, BOOTUP_A_CGB
	jp $0100

KernelEnd::
ENDL
