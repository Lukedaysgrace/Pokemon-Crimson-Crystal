BattleCommand_Transform::
; transform

	call ClearLastMove
	call CheckTransformFails
	jp nz, BattleEffect_ButItFailed
	xor a
	ld [wNumHits], a
	ld a, $1
	ld [wKickCounter], a
	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVarAddr
	bit SUBSTATUS_SUBSTITUTE, [hl]
	push af
	jr z, .mimic_substitute
	call CheckUserIsCharging
	jr nz, .mimic_substitute
	ld hl, SUBSTITUTE
	call GetMoveIDFromIndex
	call LoadAnim
.mimic_substitute
	call TransformMonData
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonSpecies
	jr z, .got_species
	ld hl, wEnemyMonSpecies
.got_species
	ld a, [hl]
	ld [wNamedObjectIndexBuffer], a
	call GetPokemonName
	call _CheckBattleScene
	jr c, .mimic_anims
	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerMinimized]
	jr z, .got_byte
	ld a, [wEnemyMinimized]
.got_byte
	and a
	jr nz, .mimic_anims
	; Play Transform "raw" so Imposter works without a move struct
	ld de, TRANSFORM
	call FarPlayBattleAnimation
	jr .after_anim

.mimic_anims
	call BattleCommand_MoveDelay
	call BattleCommand_RaiseSubNoAnim
	; No animation means no UpdateActorPic cue to refresh the slot.
	ld a, [wDBScreenActive]
	and a
	jr z, .after_anim
	farcall ReloadBattleAnimColors
.after_anim
	xor a
	ld [wNumHits], a
	ld a, $2
	ld [wKickCounter], a
	pop af
	jr z, .no_substitute
	ld hl, SUBSTITUTE
	call GetMoveIDFromIndex
	call LoadAnim
.no_substitute
	ld a, [wTempByteValue]
	inc a ; $ff = called by Imposter, which skips the text
	jr z, .start_copied_ability
	ld hl, TransformedText
	call StdBattleTextbox
.start_copied_ability
	; a newly copied ability starts as if it had just entered
	farcall TransformedAbilityStart
	ret

CheckTransformFails::
; nz if the user can't transform: either mon is transformed or has an
; Illusion, or the target is semi-invulnerable or behind a Substitute.
	farcall CheckIllusionTransformBlocked
	ld a, b
	and a
	ret nz
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVar
	bit SUBSTATUS_TRANSFORMED, a
	ret nz
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVar
	bit SUBSTATUS_TRANSFORMED, a
	ret nz
	ld a, BATTLE_VARS_SUBSTATUS4_OPP
	call GetBattleVar
	bit SUBSTATUS_SUBSTITUTE, a
	ret nz
	jp CheckHiddenOpponent

TransformMonData::
	farcall CopyOpponentStanceForTransform
; Copy the target's ability, moves, DVs, stats and stat stages.
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVarAddr
	set SUBSTATUS_TRANSFORMED, [hl]
	call ResetActorDisable
	; also copy the ability, unless it has ABILFLAG_NO_TRANSFORM
	farcall TransformCopyAbility
	ld hl, wBattleMonSpecies
	ld de, wEnemyMonSpecies
	ldh a, [hBattleTurn]
	and a
	jr nz, .got_mon_species
	ld hl, wEnemyMonSpecies
	ld de, wBattleMonSpecies
	xor a
	ld [wCurMoveNum], a
.got_mon_species
	push hl
	ld a, [hli]
	ld [de], a
	inc hl
	inc de
	inc de
	ld bc, NUM_MOVES
	call CopyBytes
	ldh a, [hBattleTurn]
	and a
	jr z, .mimic_enemy_backup
	ld a, [de]
	ld [wEnemyBackupDVs], a
	inc de
	ld a, [de]
	ld [wEnemyBackupDVs + 1], a
	dec de
.mimic_enemy_backup
; copy DVs
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	inc de
; move pointer to stats
	ld bc, wBattleMonStats - wBattleMonPP
	add hl, bc
	push hl
	ld h, d
	ld l, e
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	ld bc, wBattleMonStructEnd - wBattleMonStats
	call CopyBytes
; init the power points
	ld bc, wBattleMonMoves - wBattleMonStructEnd
	add hl, bc
	push de
	ld d, h
	ld e, l
	pop hl
	ld bc, wBattleMonPP - wBattleMonStructEnd
	add hl, bc
	ld b, NUM_MOVES
.pp_loop
	ld a, [de]
	inc de
	and a
	jr z, .done_move
	push bc
	ld bc, SKETCH
	call CompareMove
	pop bc
	ld a, 1
	jr z, .done_move
	ld a, 5
.done_move
	ld [hli], a
	dec b
	jr nz, .pp_loop
	pop hl
	ld hl, wEnemyStats
	ld de, wPlayerStats
	ld bc, 2 * 5
	call BattleSideCopy
	ld hl, wEnemyStatLevels
	ld de, wPlayerStatLevels
	ld bc, 8
	call BattleSideCopy
	; The copied stats include the target's status penalties, so rebuild them with
	; the user's own.
	ldh a, [hBattleTurn]
	and a
	jp nz, CalcEnemyStats
	jp CalcPlayerStats

BattleSideCopy:
; Copy bc bytes from hl to de if it's the player's turn.
; Copy bc bytes from de to hl if it's the enemy's turn.
	ldh a, [hBattleTurn]
	and a
	jr z, .copy

; Swap hl and de
	push hl
	ld h, d
	ld l, e
	pop de
.copy
	jp CopyBytes
