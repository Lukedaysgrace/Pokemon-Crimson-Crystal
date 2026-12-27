Timer::
	push af
	push bc
	push de
	push hl

	ldh a, [hMobile]
	and a
	jr z, .pop_ret

	cp TCG_OWNS_TIMER
	jp z, TCG_KernelTimer

	xor a
	ldh [rTAC], a

; Turn off timer interrupt
	ldh a, [rIF]
	and 1 << VBLANK | 1 << LCD_STAT | 1 << SERIAL | 1 << JOYPAD
	ldh [rIF], a

.pop_ret
	pop hl
	pop de
	pop bc
	pop af
	reti
