BattlePerishSong_Core::
; Affects every battler without Soundproof. Mold Breaker ignores the target's
; Soundproof, but not the user's.
	ld hl, wPlayerSubStatus1
	ld de, wEnemySubStatus1
	bit SUBSTATUS_PERISH, [hl]
	jr z, .ok

	ld a, [de]
	bit SUBSTATUS_PERISH, a
	jr nz, .failed

.ok
	ld c, 0 ; number of battlers newly affected
	bit SUBSTATUS_PERISH, [hl]
	jr nz, .enemy
	ldh a, [hBattleTurn]
	and a
	jr nz, .player_is_target
	farcall GetPlayerAbilityEffective_b
	jr .check_player_soundproof
.player_is_target
	farcall GetOpponentIgnorableAbility_b
.check_player_soundproof
	ld a, b
	cp SOUNDPROOF
	jr z, .enemy

	ld hl, wPlayerSubStatus1 ; the farcall above clobbered hl
	set SUBSTATUS_PERISH, [hl]
	ld a, 4
	ld [wPlayerPerishCount], a
	inc c

.enemy
	ld a, [de]
	bit SUBSTATUS_PERISH, a
	jr nz, .finish
	ldh a, [hBattleTurn]
	and a
	jr z, .enemy_is_target
	farcall GetEnemyAbilityEffective_b
	jr .check_enemy_soundproof
.enemy_is_target
	farcall GetOpponentIgnorableAbility_b
.check_enemy_soundproof
	ld a, b
	cp SOUNDPROOF
	jr z, .finish

	ld a, [de]
	set SUBSTATUS_PERISH, a
	ld [de], a
	ld a, 4
	ld [wEnemyPerishCount], a
	inc c

.finish
	ld a, c
	and a
	jr z, .failed
	; Doubles: announce success once and don't report later failures.
	ld a, [wDBSpread]
	and a
	jr z, .announce
	ld hl, wDBSpreadParam
	ld a, [hl]
	and a
	ret nz
	inc [hl]
.announce
	callfar AnimateCurrentMove
	ld a, [wDoubleBattle]
	and a
	jr z, .single
	ld hl, .HeardSongText
	jp BattleTextbox
.single
	ld hl, StartPerishText
	jp StdBattleTextbox

.failed
	ld a, [wDBSpread]
	and a
	jr z, .report_failure
	ld a, [wDBSpreadParam]
	and a
	ret nz
	ld a, [wDBSpreadHit]
	inc a
	ld hl, wDBNumTargets
	cp [hl]
	ret nz ; later pairs may still be affected
.report_failure
	callfar AnimateFailedMove
	farcall PrintButItFailed
	ret

.HeardSongText:
	text "All who heard it"
	line "will faint in"
	cont "3 turns!"
	prompt
