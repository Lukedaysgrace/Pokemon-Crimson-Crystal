PrintLetterDelay::
; Wait before printing the next letter.

; The text speed setting in wOptions is actually a frame count:
; 	inst: 0 frames
; 	fast: 1 frame
; 	mid:  3 frames
; 	slow: 5 frames

; wTextboxFlags[!0] and A or B override text speed with a one-frame delay.
; wOptions[4] and wTextboxFlags[!1] disable the delay.

	ld a, [wOptions]
	bit NO_TEXT_SCROLL, a
	ret nz

; non-scrolling text?
	ld a, [wTextboxFlags]
	bit NO_TEXT_DELAY_F, a
	ret z

	push hl
; instant text?
	ld a, [wTextboxFlags]
	bit FAST_TEXT_DELAY_F, a
	jr z, .delay_letter
	ld a, [wOptions]
	and TEXT_DELAY_MASK
	assert TEXT_DELAY_INST == 0
	jr z, .instant

.delay_letter
	push de
	push bc

; Move the portrait's mouth, but only with the overworld's WRAM bank selected.
	ldh a, [rSVBK]
	and %110
	jr nz, .no_portrait
	ld a, PORTRAIT_TALK_FRAMES
	ld [wPortraitTalkTimer], a
.no_portrait

; force fast scroll?
	ld a, [wTextboxFlags]
	bit FAST_TEXT_DELAY_F, a
	jr z, .fast

; text speed
	ld a, [wOptions]
	and TEXT_DELAY_MASK
	jr .updatedelay

.fast
	ld a, TEXT_DELAY_FAST

.updatedelay
	ld [wTextDelayFrames], a

.checkjoypad
	call UpdateWeatherSprites
	call GetJoypad

; input override
	ld a, [wDisableTextAcceleration]
	and a
	jr nz, .wait

; Wait one frame if holding A or B.
	ldh a, [hJoyDown]
	bit A_BUTTON_F, a
	jr z, .checkb
	jr .delay
.checkb
	bit B_BUTTON_F, a
	jr z, .wait

.delay
	call DelayFrame
	jr .end

.wait
	ld a, [wTextDelayFrames]
	and a
	jr nz, .checkjoypad

.end
	pop bc
	pop de
	pop hl
	ret

.instant
; The portrait talks for one frame per letter.
	ldh a, [rSVBK]
	and %110
	jr nz, .no_instant_portrait
	ld hl, wPortraitTalkTimer
	ld a, [hl]
	cp PORTRAIT_MAX_INSTANT_TALK_FRAMES
	jr nc, .no_instant_portrait
	inc [hl]
.no_instant_portrait
	ld a, INSTANT_TEXT_FRAMES
	ld [wInstantTextTimer], a
	pop hl
	ret

WaitForInstantText::
; Give the last message time to be read if it was printed at once and didn't
; wait for a button. A or B skips this. Preserves all registers but af.
	ld a, [wInstantTextTimer]
	and a
	ret z
	push bc
	ld b, a
.loop
	call UpdateWeatherSprites
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyDown]
	and A_BUTTON | B_BUTTON
	jr nz, .done
	dec b
	jr nz, .loop
.done
	pop bc
	xor a
	ld [wInstantTextTimer], a
	ret

CopyDataUntil::
; Copy [hl .. bc) to de.

; In other words, the source data is
; from hl up to but not including bc,
; and the destination is de.

	ld a, [hli]
	ld [de], a
	inc de
	ld a, h
	cp b
	jr nz, CopyDataUntil
	ld a, l
	cp c
	jr nz, CopyDataUntil
	ret

PrintNum::
	homecall _PrintNum
	ret

FarPrintText::
	ldh [hBuffer], a
	ldh a, [hROMBank]
	push af
	ldh a, [hBuffer]
	rst Bankswitch

	call PrintText

	pop af
	rst Bankswitch
	ret
