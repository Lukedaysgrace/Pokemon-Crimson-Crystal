BattleGetMagnitude_Core::
; getmagnitude
	; The entire field experiences one roll and one announcement.
	ld a, [wDBSpreadHit]
	and a
	jr z, .roll
	ld a, [wDBSpreadParam]
	ld d, a
	ret
.roll
	push bc
	call BattleRandom
	ld b, a
	ld hl, MagnitudePower
.loop
	ld a, [hli]
	cp b
	jr nc, .ok
	inc hl
	inc hl
	jr .loop

.ok
	ld a, [hli]
	ld [wDBSpreadParam], a
	ld d, a
	push de
	ld a, [hl]
	ld [wDeciramBuffer], a
	callfar BattleCommand_MoveDelay
	ld hl, MagnitudeText
	call StdBattleTextbox
	pop de
	pop bc
	ret

INCLUDE "data/moves/magnitude_power.asm"
