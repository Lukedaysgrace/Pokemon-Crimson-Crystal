MACRO? lb ; r, hi, lo
	ld \1, (\2) << 8 + ((\3) & $ff)
ENDM

MACRO? ldtx
	IF _NARG == 2
		ld \1, \2_
	ELSE
		ld \1, \2_ \3
	ENDC
ENDM

; the original had a shorter call for bank 1, but duel code is no longer all in
; one bank
MACRO? bank1call
	farcall \1
ENDM

MACRO? farcall
	rst FarCallVector
	IF _NARG == 1
		db BANK(\1)
		dw \1
	ELSE
		db \1
		dw \2
	ENDC
ENDM

; runs SetEventValue with the next byte as the event, c as the new value
MACRO? set_event_value
	call SetStackEventValue
	db \1
ENDM

; runs ZeroOutEventValue with the next byte as the event
; functionally identical to set_event_zero but intended for single-bit events
MACRO? set_event_false
	call SetStackEventFalse
	db \1
ENDM

; runs ZeroOutEventValue with the next byte as the event
; functionally identical to set_event_false but intended for multi-bit events
MACRO? set_event_zero
	call SetStackEventZero
	db \1
ENDM

; runs MaxOutEventValue with the next byte as the event
MACRO? max_event_value
	call MaxStackEventValue
	db \1
ENDM

; runs GetEventValue with the next byte as the event. returns value in a
MACRO? get_event_value
	call GetStackEventValue
	db \1
ENDM

; was rst $38, a single ret in the original and a crash handler in Crimson
MACRO? debug_nop
	nop
ENDM

; card IDs take two bytes: the ones from the second game are $100 and up.
; compare de to a constant. a is lost
MACRO? cp16
	ld a, d
	cp HIGH(\1)
	jr nz, :+
	ld a, e
	cp LOW(\1)
:
ENDM

; compare the word at hl to a constant. a is lost
MACRO? cphl
	inc hl
	ld a, [hld]
	cp HIGH(\1)
	jr nz, :+
	ld a, [hl]
	cp LOW(\1)
:
ENDM

; a = the card ID at \1 if it is of the first game, or else CARD_ID_OTHER.
; keeps the other registers
MACRO? lda_id
	push hl
	ld hl, \1
	call CardIDAtHLToByte
	pop hl
ENDM

MACRO? get_turn_duelist_var
	call GetTurnDuelistVariable
ENDM

; Returns to the pointer in bc instead of where the stack was.
MACRO? retbc
	push bc
	ret
ENDM

; loads into a register the GameBoy (DMG) palette given
; by the arguments as SHADE_* constants
MACRO? ldgbpal
	ld \1, (\2 << 0) | (\3 << 2) | (\4 << 4) | (\5 << 6)
ENDM

; for InitializeMenuParameters: cursor x and y, y displacement between items, number of
; items, cursor tile, tile behind the cursor, function to call or NULL
MACRO menu_params
	db \1, \2, \3, \4, \5, \6
	dw \7
ENDM
