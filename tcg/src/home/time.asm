; timer interrupt handler. called by KernelTimer, which saves the registers
; and the ROM bank
TimerHandler::
	ei
	; only trigger every fourth interrupt ≈ 60.24 Hz
	ld hl, wTimerCounter
	ld a, [hl]
	inc [hl]
	and $3
	ret nz
	; increment the 60-60-60-255-255 counter
	call IncrementPlayTimeCounter
	; check in-timer flag
	ld hl, wReentrancyFlag
	bit IN_TIMER, [hl]
	ret nz
	set IN_TIMER, [hl]
	farcall SoundTimerHandler
	; clear in-timer flag
	ld hl, wReentrancyFlag
	res IN_TIMER, [hl]
	ret

; increment play time counter by a tick
IncrementPlayTimeCounter::
	ld a, [wPlayTimeCounterEnable]
	or a
	ret z
	ld hl, wPlayTimeCounter
	inc [hl]
	ld a, [hl]
	cp 60
	ret c
	ld [hl], $0
	inc hl
	inc [hl]
	ld a, [hl]
	cp 60
	ret c
	ld [hl], $0
	inc hl
	inc [hl]
	ld a, [hl]
	cp 60
	ret c
	ld [hl], $0
	inc hl
	inc [hl]
	ret nz
	inc hl
	inc [hl]
	ret

; setup timer to 32768/136 ≈ 240.94 Hz. Crimson always runs in double speed
SetupTimer::
	ld a, -68 * 2
	ldh [rTMA], a
	ld a, TAC_16KHZ
	ldh [rTAC], a
	ld a, TAC_START | TAC_16KHZ
	ldh [rTAC], a
	ret

; return carry if not CGB
CheckForCGB::
	ld a, [wConsole]
	cp CONSOLE_CGB
	ret z
	scf
	ret
