BattleCommand_Teleport:
; teleport

	ld a, [wBattleType]
	cp BATTLETYPE_SHINY
	jr z, .failed
	cp BATTLETYPE_TRAP
	jr z, .failed
	cp BATTLETYPE_FOREST_RIVALRY
	jr z, .failed
	cp BATTLETYPE_CELEBI
	jr z, .failed
	cp BATTLETYPE_SUICUNE
	jr z, .failed

; This version of Teleport escapes wild battles only.
	ld a, [wBattleMode]
	dec a
	jr nz, .failed

; Match the ordinary escape checks. Ghosts and Run Away ignore traps.
	farcall GetTrueUserAbility_b
	ld a, b
	cp RUN_AWAY
	jr z, .run_away
	ld hl, wBattleMonType1
	ld de, wPlayerWrapCount
	ldh a, [hBattleTurn]
	and a
	jr z, .check_traps
	ld hl, wEnemyMonType1
	ld de, wEnemyWrapCount
.check_traps
	ld a, [hli]
	cp GHOST
	jr z, .run_away
	ld a, [hl]
	cp GHOST
	jr z, .run_away
	ld a, [de]
	and a
	jr nz, .failed
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVar
	bit SUBSTATUS_CANT_RUN, a
	jr nz, .failed
	call GetUserItem
	ld a, b
	cp HELD_ESCAPE
	jr z, .run_away

	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy_turn
	farcall CheckOpponentTrapAbility
	jr c, .failed
	ld a, [wEnemyMonLevel]
	ld b, a
	ld a, [wBattleMonLevel]
	jr .check_level

.failed
	call AnimateFailedMove
	jp PrintButItFailed

.enemy_turn
	farcall CheckPlayerTrapsEnemy
	jr c, .failed
	ld a, [wBattleMonLevel]
	ld b, a
	ld a, [wEnemyMonLevel]
.check_level
; Lower-level users retain the normal Teleport escape roll.
	cp b
	jr nc, .run_away
	add b
	ld c, a
	inc c
.roll
	call BattleRandom
	cp c
	jr nc, .roll
	srl b
	srl b
	cp b
	jr c, .failed

.run_away
	call UpdateBattleMonInParty
	xor a
	ld [wNumHits], a
	inc a
	ld [wForcedSwitch], a
	ld [wKickCounter], a
	call SetBattleDraw
	call BattleCommand_LowerSub
	call LoadMoveAnim
	ld c, 20
	call DelayFrames
	call SetBattleDraw

	ld hl, FledFromBattleText
	jp StdBattleTextbox
