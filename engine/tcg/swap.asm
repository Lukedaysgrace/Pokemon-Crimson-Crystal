; The door between Crimson Crystal and the card game in tcg/.
;
; Two separate programs share the machine, one at a time. TCG was written to own
; all of C000-DFFF, most of HRAM and the interrupts, so to run it Crimson puts
; its own things aside, hands over, and picks up exactly where it was:
;
;   C000-CFFF (stack, audio, sprites, tilemap...)  -> WRAMX bank 3
;   HRAM and the display and interrupt registers   -> wTCGSwap*, WRAMX bank 4
;   D000-DFFF                                         TCG gets WRAMX bank 6
;   VRAM, OAM, palettes                               drawn again afterwards
;
; Banks 3 (Battle Tower RAM) and 6 (Scratch RAM) hold nothing across a map
; script outside the Battle Tower: bank 6 is a buffer for single operations.
;
; Interrupts keep going through Crimson's vectors. The HRAM bytes set up in
; .SetUpHRAM send them to TCG's own handlers; see tcg/src/hram.asm.
; docs/tcg-port.md has the whole picture.

TCG_STACK_TOP EQU $e000

_CardDuel::
; For the CardDuel special, with the screen faded out.
; [wScriptVar] = the opponent, a TCG_*_DECK (constants/tcg_constants.asm).
; Returns [wScriptVar] = TRUE if the player won, or FALSE.
	ld a, [wScriptVar]
	ld b, a
	ld c, TCG_MODE_DUEL
	call RunTCG
	and a ; 0 is a win over there
	ld a, TRUE
	jr z, .got_result
	xor a
.got_result
	ld [wScriptVar], a
	ret

TCG_PARAMETERS_SIZE EQU TCG_wTCGParametersEnd - TCG_wTCGParameters

RunTCG:
; Run the card game in mode c (TCG_MODE_*) with opponent b.
; The screen has to be faded out already. Returns TCG's answer in a.
	ldh a, [rSVBK]
	push af

; Parameters: put them together on the stack, since they come from different
; banks, and leave them where they can still be found after the swap.
	add sp, -TCG_PARAMETERS_SIZE
	ld hl, sp+0
	call BuildTCGParameters
	ld a, BANK(wTCGSwapParameters)
	ldh [rSVBK], a
	ld hl, sp+0
	ld de, wTCGSwapParameters
	ld bc, TCG_PARAMETERS_SIZE
	call CopyBytes
	add sp, TCG_PARAMETERS_SIZE
	ld a, 1
	ldh [rSVBK], a

; Let VBlank finish what it has been asked for, with the music stopped.
	ld de, MUSIC_NONE
	call PlayMusic
	call SFXChannelsOff
	xor a
	ldh [hBGMapMode], a
	call DelayFrame
	call DelayFrame
	call DisableLCD
	di

; Registers TCG changes and nothing here sets again by itself.
	ld a, BANK("TCG Swap")
	ldh [rSVBK], a
	ldh a, [rIE]
	ld [wTCGSwapIE], a
	ldh a, [rSTAT]
	ld [wTCGSwapSTAT], a
	ldh a, [rLYC]
	ld [wTCGSwapLYC], a
	ldh a, [rLCDC]
	ld [wTCGSwapLCDC], a
	ldh a, [rTAC]
	ld [wTCGSwapTAC], a
	xor a
	ldh [rIE], a
	ldh [rTAC], a
; Crimson leaves the HBlank interrupt selected here for its own LCD code. TCG
; only ever adds the LY=LYC one to what it finds, and its screen shaking lets
; interrupts nest: with HBlank there as well, they never stop nesting.
	ldh [rSTAT], a
	ldh [rLYC], a

; HRAM and the stack pointer
	ld hl, HRAM_Begin
	ld de, wTCGSwapHRAM
	ld bc, HRAM_End - HRAM_Begin
	call CopyBytes
	ld hl, sp+0
	ld a, l
	ld [wTCGSwapSP], a
	ld a, h
	ld [wTCGSwapSP + 1], a

; C000-CFFF. The stack goes too, so nothing may be called until sp has moved.
	ld a, BANK("Battle Tower RAM")
	ldh [rSVBK], a
	ld hl, WRAM0_Begin
	ld de, WRAM1_Begin
.stash
	rept 16
	ld a, [hli]
	ld [de], a
	inc e
	endr
	jr nz, .stash
	inc d
	ld a, d
	cp HIGH(WRAM1_End)
	jr nz, .stash

; From here on it is TCG's memory.
	ld a, BANK("Scratch RAM")
	ldh [rSVBK], a
	ld sp, TCG_STACK_TOP
	ld hl, WRAM0_Begin
	xor a
.clear
	rept 16
	ld [hli], a
	endr
	bit 5, h ; past DFFF
	jr z, .clear
	call SetUpTCGHRAM

	ld a, TCG_KernelImage_Bank
	ld hl, TCG_KernelImage
	ld de, TCG_KernelStart
	ld bc, TCG_KernelEnd - TCG_KernelStart
	call FarCopyBytes

	; both ends of this copy are in D000-DFFF, in different banks
	ld hl, wTCGSwapParameters
	ld de, TCG_wTCGParameters
	ld c, TCG_PARAMETERS_SIZE
.parameters
	ld a, BANK(wTCGSwapParameters)
	ldh [rSVBK], a
	ld b, [hl]
	inc hl
	ld a, BANK("Scratch RAM")
	ldh [rSVBK], a
	ld a, b
	ld [de], a
	inc de
	dec c
	jr nz, .parameters

	ld a, TCG_EnterTCG_Bank
	ld hl, TCG_EnterTCG
	rst FarCall
; Back, with the answer in a, interrupts and the LCD off and the palettes white.

	ld b, a
	ld a, BANK("TCG Swap")
	ldh [rSVBK], a
	ld a, b
	ld [wTCGSwapResult], a
	xor a
	ldh [rIE], a
	ldh [rTAC], a
	ld [MBC3SRamEnable], a

	ld a, BANK("Battle Tower RAM")
	ldh [rSVBK], a
	ld hl, WRAM1_Begin
	ld de, WRAM0_Begin
.unstash
	rept 16
	ld a, [hli]
	ld [de], a
	inc e
	endr
	jr nz, .unstash
	inc d
	ld a, d
	cp HIGH(WRAM0_End)
	jr nz, .unstash

	ld a, BANK("TCG Swap")
	ldh [rSVBK], a
	ld a, [wTCGSwapSP]
	ld l, a
	ld a, [wTCGSwapSP + 1]
	ld h, a
	ld sp, hl
	; hROMBank is in there: it was this bank then and is this bank now
	ld hl, wTCGSwapHRAM
	ld de, HRAM_Begin
	ld bc, HRAM_End - HRAM_Begin
	call CopyBytes

	xor a
	ldh [rVBK], a
	ldh [rSCX], a
	ldh [rSCY], a
	call ClearVRAMForSwap
	call MapSetup_Sound_Off
	ld a, [wTCGSwapSTAT]
	ldh [rSTAT], a
	ld a, [wTCGSwapLYC]
	ldh [rLYC], a
	ld a, [wTCGSwapLCDC]
	set rLCDC_ENABLE, a
	ldh [rLCDC], a
	xor a
	ldh [rTMA], a
	ld a, [wTCGSwapTAC]
	ldh [rTAC], a
	xor a
	ldh [rIF], a
	ld a, [wTCGSwapIE]
	ldh [rIE], a
	ld a, [wTCGSwapResult]
	ld b, a
	pop af
	ldh [rSVBK], a
	ei
	ld a, b
	push af
	call RestartMapMusic
	pop af
	ret

SetUpTCGHRAM:
; Zero, except for what sends Crimson's interrupt vectors to TCG.
	ldh a, [hROMBank]
	ld b, a
	ld c, LOW(HRAM_Begin)
.loop
	xor a
	ldh [c], a
	inc c
	ld a, c
	cp LOW(HRAM_End)
	jr nz, .loop
	ld a, b
	ldh [hROMBank], a
	ld a, VBLANK_TCG
	ldh [hVBlank], a
	ld a, TCG_OWNS_TIMER
	ldh [hMobile], a
	ld a, LCD_CUSTOM_HANDLER
	ldh [hLCDCPointer], a
	ld a, LOW(TCG_KernelLCD)
	ldh [hLCDInterruptFunctionTargetLo], a
	ld a, HIGH(TCG_KernelLCD)
	ldh [hLCDInterruptFunctionTargetHi], a
	ret

ClearVRAMForSwap:
; Nothing of TCG's may show between turning the LCD on and drawing the map.
	ld a, 1
	ldh [rVBK], a
	call .clear
	xor a
	ldh [rVBK], a
.clear
	ld hl, VRAM_Begin
	ld bc, VRAM_End - VRAM_Begin
	xor a
	jp ByteFill

BuildTCGParameters:
; Write TCG_PARAMETERS_SIZE bytes to hl for mode c and opponent b, in the order
; of wTCGParameters in tcg/src/wram.asm.
	ld a, c
	ld [hli], a ; wTCGMode
	ld a, b
	ld [hli], a ; wTCGOpponentDeckID
	xor a
	ld [hli], a ; wTCGPrizes: what the opponent usually plays for
	ld [hli], a ; wTCGMatchStartTheme: the usual one
	ld a, TCG_TEST_DECK
	ld [hli], a ; wTCGPlayerDeck
	ld a, 1
	ld [hli], a ; wTCGTextSpeed
	xor a
	ld [hli], a ; wTCGAnimationsDisabled
	; wTCGSeed: three bytes
	call Random
	ld [hli], a
	ldh a, [hRandomSub]
	ld [hli], a
	ldh a, [rDIV]
	ld [hli], a

	; wTCGPlayerName
	ld a, TCG_TX_HALFWIDTH
	ld [hli], a
	ld de, wPlayerName
	ld b, NAME_LENGTH - 1
.name_loop
	ld a, [de]
	inc de
	cp "@"
	jr z, .name_done
	call .ToASCII
	ld [hli], a
	dec b
	jr nz, .name_loop
.name_done
	inc b ; at least one 0, TCG's terminator
	xor a
.fill
	ld [hli], a
	dec b
	jr nz, .fill
	ret

.ToASCII:
	cp "0"
	jr nc, .digit
	cp "A"
	jr c, .other
	cp "Z" + 1
	jr c, .upper
	cp "a"
	jr c, .other
	cp "z" + 1
	jr nc, .other
	sub "a" - $61
	ret
.upper
	sub "A" - $41
	ret
.digit ; these are the last characters
	sub "0" - $30
	ret
.other
	push hl
	ld hl, .Others
	ld c, a
.others_loop
	ld a, [hli]
	and a
	jr z, .unknown
	cp c
	ld a, [hli]
	jr nz, .others_loop
	pop hl
	ret
.unknown
	ld a, $3f ; ?
	pop hl
	ret

.Others:
	db " ", $20
	db "-", $2d
	db ".", $2e
	db ",", $2c
	db "!", $21
	db "&", $26
	db "'", $27
	db 0
