BattleCommand_LockOn:
; lockon

	call CheckSubstituteOpp
	jr nz, .fail

	ld a, [wAttackMissed]
	and a
	jr nz, .fail

	farcall DB_AimAtOpponent
	call AnimateCurrentMove

	ld hl, TookAimText
	jp StdBattleTextbox

.fail
	call AnimateFailedMove
	jp PrintDidntAffect
