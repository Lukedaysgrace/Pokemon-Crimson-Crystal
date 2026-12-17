BattleCommand_Selfdestruct:
	; The user explodes once. Destiny Bond is checked for each victim.
	ld a, [wDBSpreadHit]
	and a
	jr nz, .target
	; Damp (either side) stops the explosion; failuretext then ends the
	; script before any damage, and the user keeps its HP
	farcall AbilityPreventsSelfdestruct
	ret c
	; HP becomes zero below, before the hit and its defender reactions.
	; Keep Neutralizing Gas active until those reactions have completed.
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp NEUTRALIZING_GAS
	jr nz, .gas_checked
	ldh a, [hBattleTurn]
	inc a
	ld [wSelfdestructGasTurn], a
.gas_checked
	farcall StubbedTrainerRankings_Selfdestruct
	ld a, BATTLEANIM_PLAYER_DAMAGE
	ld [wNumHits], a
	ld c, 3
	call DelayFrames
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	xor a
	ld [hli], a
	inc hl
	ld [hli], a
	ld [hl], a
	ld a, $1
	ld [wKickCounter], a
	call BattleCommand_LowerSub
	call LoadMoveAnim
	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVarAddr
	res SUBSTATUS_LEECH_SEED, [hl]
.target
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVarAddr
	res SUBSTATUS_DESTINY_BOND, [hl]
	ld a, [wDBSpreadHit]
	and a
	ret nz
	call _CheckBattleScene
	ret nc
	farcall DrawPlayerHUD
	farcall DrawEnemyHUD
	call WaitBGMap
	jp RefreshBattleHuds
