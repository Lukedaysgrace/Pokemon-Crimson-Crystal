; the original game had four SRAM banks. everything TCG keeps now fits in one,
; so the bank asked for in a only gets remembered
BankswitchSRAM::
	push af
	ldh [hBankSRAM], a
	ld a, TCG_SRAM_BANK
	ld [rRAMB], a
	ld a, RAMG_SRAM_ENABLE
	ld [rRAMG], a
	pop af
	ret

; enable external RAM (SRAM)
EnableSRAM::
	push af
	ld a, RAMG_SRAM_ENABLE
	ld [rRAMG], a
	pop af
	ret

; disable external RAM (SRAM)
DisableSRAM::
	push af
	xor a ; RAMG_SRAM_DISABLE
	ld [rRAMG], a
	pop af
	ret
