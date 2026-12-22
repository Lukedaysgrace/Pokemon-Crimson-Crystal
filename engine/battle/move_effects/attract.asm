BattleCommand_Attract:
; attract
	ld a, [wAttackMissed]
	and a
	jr nz, .failed
	call CheckOppositeGender
	jr c, .failed
	; checkhit already resolved Fly/Dig and consumed any Lock-On.
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVarAddr
	bit SUBSTATUS_IN_LOVE, [hl]
	jr nz, .failed
	farcall AbilityPreventsAttraction
	jr c, .failed

	farcall DB_InfatuateOpponent
	call AnimateCurrentMove

; 'fell in love!'
	ld hl, FellInLoveText
	jp StdBattleTextbox

.failed
	jp FailMove

CheckOppositeGender::
; Carry unless the two active battlers are of opposite genders.
	farcall CheckGenderMatchup ; 0 same, 1 opposite, 2 unknown
	cp 1
	ret z
	scf
	ret
