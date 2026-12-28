DEF FarCall    EQU $08
DEF Bankswitch EQU $10
DEF JumpTable  EQU $28

MACRO farcall ; bank, address
	ld a, BANK(\1)
	ld hl, \1
	rst FarCall
ENDM

MACRO callfar ; address, bank
	ld hl, \1
	ld a, BANK(\1)
	rst FarCall
ENDM

MACRO homecall
	ldh a, [hROMBank]
	push af
	ld a, BANK(\1)
	rst Bankswitch
	call \1
	pop af
	rst Bankswitch
ENDM

MACRO farcall_a ; address
; farcall that passes a through to the callee (see FarCall_hl / hFarCallReturnA)
	ldh [hFarCallReturnA], a
	farcall \1
ENDM
