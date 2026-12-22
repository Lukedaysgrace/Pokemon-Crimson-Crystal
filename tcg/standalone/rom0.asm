; ROM0 for a ROM that holds nothing but the TCG banks, for testing them without
; the rest of Crimson Crystal and for comparing them with the original game.
; tools/tcg/standalone.py builds it. It does what engine/tcg/swap.asm and
; Crimson's interrupt vectors do, in the same way, and nothing else.
;
; The parameters come from RAM the test harness can write before boot code
; copies them: SRAM bank 0, a000 up, in the order of wTCGParameters.

INCLUDE "constants/hardware.inc"
INCLUDE "../bin/entry.asm"

DEF PARAMETERS_SIZE EQU 22

SECTION "rst10", ROM0[$10]
	ldh [$ff9d], a
	ld [$2000], a
	ret
SECTION "rst20", ROM0[$20]
	jp TCG_KernelFarCall
SECTION "rst38", ROM0[$38]
	rst $38

SECTION "vblank", ROM0[$40]
	jp VBlank
SECTION "lcd", ROM0[$48]
	jp LCD
SECTION "timer", ROM0[$50]
	jp Timer
SECTION "serial", ROM0[$58]
	reti
SECTION "joypad", ROM0[$60]
	reti

SECTION "header", ROM0[$100]
	nop
	jp Start
	ds $4c, 0

Start:
	di
	ld sp, $dfff
	; double speed, as Crimson leaves it
	xor a
	ldh [rIF], a
	ldh [rIE], a
	ld hl, rSPD
	bit 7, [hl]
	jr nz, .fast
	set 0, [hl]
	ld a, $30
	ldh [rJOYP], a
	stop
.fast
	ld a, 6 ; any bank but 1 shows up code that assumes a WRAM bank
	ldh [rWBK], a
	ld hl, $c000
	ld bc, $2000
.clear_wram
	xor a
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .clear_wram
	ld c, $80
	ld b, $7f
	xor a
.clear_hram
	ldh [c], a
	inc c
	dec b
	jr nz, .clear_hram
	; clean, uninitialized-looking values for the bytes Crimson owns
	ld a, 7
	ldh [$ff9e], a ; hVBlank
	ld a, 1
	ldh [$ffc6], a ; hLCDCPointer
	ldh [$ffe9], a ; hMobile
	ld a, LOW(TCG_KernelLCD)
	ldh [$fff2], a
	ld a, HIGH(TCG_KernelLCD)
	ldh [$fff3], a
	; the kernel
	ld a, TCG_KernelImage_Bank
	rst $10
	ld hl, TCG_KernelImage
	ld de, TCG_KernelStart
	ld bc, TCG_KernelEnd - TCG_KernelStart
	call Copy
	; parameters
	ld a, $a
	ld [$0000], a
	xor a
	ld [$4000], a
	ld hl, $a000
	ld de, TCG_wTCGMode
	ld bc, PARAMETERS_SIZE
	call Copy
	ld a, TCG_EnterTCG_Bank
	rst $10
	ld sp, $e000
	call TCG_EnterTCG
	; leave the result where a test can see it, and stop
	ld b, a
	ld a, $a
	ld [$0000], a
	xor a
	ld [$4000], a
	ld a, b
	ld [$a100], a
	ld a, $5a
	ld [$a101], a
Finished:
	jr Finished

Copy:
	ld a, [hli]
	ld [de], a
	inc de
	dec bc
	ld a, b
	or c
	jr nz, Copy
	ret

; the same instructions as VBlank in Crimson's home/vblank.asm
VBlank:
	push af
	push bc
	push de
	push hl
	ld a, [$cfb1]
	and a
	jr nz, .no_vblank_leak
	ld a, -1
	ldh [$ff92], a
.no_vblank_leak
	ldh a, [$ff9e]
	and 7
	ld e, a
	ld d, 0
	ld hl, .VBlanks
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call .hl
	rst $38 ; the kernel must not come back here
.hl
	jp hl
.VBlanks:
	dw $38, $38, $38, $38, $38, $38, $38, TCG_KernelVBlank

LCD:
	push af
	push hl
	ldh a, [$fff3]
	ld h, a
	ldh a, [$fff2]
	ld l, a
	jp hl

Timer:
	push af
	push bc
	push de
	push hl
	ldh a, [$ffe9]
	and a
	jp nz, TCG_KernelTimer
	rst $38
