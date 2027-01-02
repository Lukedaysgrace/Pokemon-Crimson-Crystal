BattleCommand_MirrorCoat:
; mirrorcoat

	ld a, 1
	ld [wAttackMissed], a

	call BattleCommand_ResetTypeMatchup
	ld a, [wTypeMatchup]
	and a
	ret z

	call CheckOpponentWentFirst
	ret z

	; Use the last direct hit of this turn.
	farcall LoadCounterHit_Core
	ld a, b
	cp 2
	ret nz

	ld hl, wCurDamage
	ld a, [hli]
	or [hl]
	jr z, .failed

	; This script has no checkhit, so check Protect here. With nothing to return,
	; the move fails first: it can't touch a King's Shield.
	call BattleCommand_CheckHit.Protect
	jp nz, EndMoveEffect

	ld hl, wCurDamage + 1
	ld a, [hl]
	add a
	ld [hld], a
	ld a, [hl]
	adc a
	ld [hl], a
	jr nc, .capped
	ld a, $ff
	ld [hli], a
	ld [hl], a
.capped

	xor a
	ld [wAttackMissed], a
	ret

.failed
	ld a, 1
	ld [wEffectFailed], a
	and a
	ret
