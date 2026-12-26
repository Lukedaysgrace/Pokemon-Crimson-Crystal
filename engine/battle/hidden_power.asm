; Hidden Power
; Each mon stores its own type in HiddenPowerType (0 = default), set by the
; Hidden Power guy. DVs aren't used.
; The power is fixed. It is physical if the user's current Attack is higher
; than its Sp. Atk, otherwise special.
; UpdateMoveData patches this into the move struct, and the AI does the same.

ResolveHiddenPowerType::
; a = stored HiddenPowerType byte -> a = type constant (0 -> default)
	and a
	ret nz
	ld a, HIDDEN_POWER_DEFAULT_TYPE
	ret

GetUserHiddenPowerType::
; Return the user's Hidden Power type in a. Transform doesn't change it.
	ldh a, [hBattleTurn]
	and a
	ld a, [wBattleMonHiddenPowerType]
	jr z, ResolveHiddenPowerType
	ld a, [wEnemyMonHiddenPowerType]
	jr ResolveHiddenPowerType

GetHiddenPowerCategory::
; bc = Attack in a stats block. Returns the category in a. Preserves bc, de
; and hl.
	push hl
	push de
	push bc
	ld h, b
	ld l, c
	ld a, [hli]
	ld d, a ; Attack (high)
	ld a, [hli]
	ld e, a ; Attack (low)
	ld bc, wPlayerSpAtk - wPlayerDefense
	add hl, bc
	ld a, [hli]
	ld b, a ; Sp.Atk (high)
	ld c, [hl] ; Sp.Atk (low)
	; physical iff de (Attack) > bc (Sp.Atk)
	ld a, d
	cp b
	jr c, .special
	jr nz, .physical
	ld a, e
	cp c
	jr c, .special
	jr z, .special
.physical
	ld a, CATEGORIZE_PHYSICAL
	jr .done
.special
	ld a, CATEGORIZE_SPECIAL
.done
	pop bc
	pop de
	pop hl
	ret

GetUserHiddenPowerCategory::
; Return the category in a, from the user's stage-modified stats.
	push bc
	ldh a, [hBattleTurn]
	and a
	ld bc, wBattleMonAttack
	jr z, .got_stats
	ld bc, wEnemyMonAttack
.got_stats
	call GetHiddenPowerCategory
	pop bc
	ret

HiddenPowerUpdateMoveStruct::
; If the move is Hidden Power, set its type, power and category.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_HIDDEN_POWER
	ret nz
	call GetUserHiddenPowerType
	ld b, a
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVarAddr
	ld [hl], b
	ld a, BATTLE_VARS_MOVE_POWER
	call GetBattleVarAddr
	ld [hl], HIDDEN_POWER_BASE_POWER
	; fallthrough

HiddenPowerUpdateCategory::
; Store the user's current Hidden Power category in its move struct.
	call GetUserHiddenPowerCategory
	ld hl, wPlayerMoveStructCategory
	ld b, a
	ldh a, [hBattleTurn]
	and a
	jr z, .got_struct
	ld hl, wEnemyMoveStructCategory
.got_struct
	ld [hl], b
	ret

HiddenPowerDamage::
; Pick the category again from the current stats, then run damagestats.
	call HiddenPowerUpdateCategory
	farcall BattleCommand_DamageStats ; damagestats
	ret

HiddenPowerPatchEnemyMoveStruct::
; For the AI: patch Hidden Power in wEnemyMoveStruct. Preserves bc, de and hl.
	push hl
	push de
	push bc
	ld a, [wEnemyMoveStructEffect]
	cp EFFECT_HIDDEN_POWER
	jr nz, .done
	ld a, [wEnemyMonHiddenPowerType]
	call ResolveHiddenPowerType
	ld [wEnemyMoveStructType], a
	ld a, HIDDEN_POWER_BASE_POWER
	ld [wEnemyMoveStructPower], a
	ld bc, wEnemyMonAttack ; stage-modified stats
	call GetHiddenPowerCategory
	ld [wEnemyMoveStructCategory], a
.done
	pop bc
	pop de
	pop hl
	ret

HiddenPowerPatchOTPartyMoveStruct::
; Same, for OT party mon b. Preserves bc, de and hl.
	push hl
	push de
	push bc
	ld a, [wEnemyMoveStructEffect]
	cp EFFECT_HIDDEN_POWER
	jr nz, .done
	push bc
	ld hl, wOTPartyMon1HiddenPowerType
	ld a, b
	call GetPartyLocation ; clobbers bc
	ld a, [hl]
	call ResolveHiddenPowerType
	ld [wEnemyMoveStructType], a
	ld a, HIDDEN_POWER_BASE_POWER
	ld [wEnemyMoveStructPower], a
	pop bc
	ld hl, wOTPartyMon1Attack
	ld a, b
	call GetPartyLocation
	ld b, h
	ld c, l
	call GetHiddenPowerCategory
	ld [wEnemyMoveStructCategory], a
.done
	pop bc
	pop de
	pop hl
	ret

HiddenPowerPatchPlayerLastMoveCategory::
; For Counter and Mirror Coat: if wEnemyMoveStruct holds the player's Hidden
; Power, use the player's category. Preserves bc, de and hl.
	ld a, [wEnemyMoveStructEffect]
	cp EFFECT_HIDDEN_POWER
	ret nz
	ld a, [wPlayerMoveStructCategory]
	ld [wEnemyMoveStructCategory], a
	ret

GetMoveTypeForOwner:
; e = move, d = owner (0 player, else enemy). Returns its type in a, including
; Hidden Power's. Preserves bc and de.
	ld l, e
	ld a, MOVE_EFFECT
	call GetMoveAttribute
	cp EFFECT_HIDDEN_POWER
	ld l, e
	ld a, MOVE_TYPE
	jp nz, GetMoveAttribute
	ld a, d
	and a
	ld a, [wBattleMonHiddenPowerType]
	jp z, ResolveHiddenPowerType
	ld a, [wEnemyMonHiddenPowerType]
	jp ResolveHiddenPowerType

CaptureBattleActionContext::
; Save each action's original move and ability, as they may change before it
; runs.
	push af
	push bc
	push de
	push hl
	farcall GetPlayerAbilityEffective_b
	push bc
	farcall GetEnemyAbilityEffective_b
	ld c, b
	pop de
	ld b, d
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlayerActionMove)
	ldh [rSVBK], a
	ld a, [wCurPlayerMove]
	ld [wPlayerActionMove], a
	ld a, [wCurEnemyMove]
	ld [wEnemyActionMove], a
	ld a, b
	ld [wPlayerActionAbility], a
	ld a, c
	ld [wEnemyActionAbility], a
	pop af
	ldh [rSVBK], a
	pop hl
	pop de
	pop bc
	pop af
	ret

ClearPlayerActionContext::
	xor a
	jr ClearActionContext
ClearEnemyActionContext::
	ld a, 1
ClearActionContext:
; Entry abilities aren't move actions, so clear this side's context.
	push bc
	push hl
	ld c, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlayerActionMove)
	ldh [rSVBK], a
	ld hl, wPlayerActionMove
	ld a, c
	and a
	jr z, .got_side
	inc hl
.got_side
	ld [hl], 0
	inc hl
	inc hl
	ld [hl], 0
	pop af
	ldh [rSVBK], a
	pop hl
	pop bc
	ret

GetUserActionMoveContext::
; b = originally selected move, c = the ability it was ordered with. Preserves
; de.
	push de
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlayerActionMove)
	ldh [rSVBK], a
	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerActionMove]
	ld b, a
	ld a, [wPlayerActionAbility]
	jr z, .got_side
	ld a, [wEnemyActionMove]
	ld b, a
	ld a, [wEnemyActionAbility]
.got_side
	ld c, a
	pop af
	ldh [rSVBK], a
	pop de
	ret

UserActionHasPranksterBoost::
; z if Prankster boosted the original action. Called status moves don't count.
	push bc
	push de
	push hl
	call GetUserActionMoveContext
	ld a, c
	cp PRANKSTER
	jr nz, .done
	ld l, b
	ld a, MOVE_CATEGORY
	call GetMoveAttribute
	cp CATEGORIZE_STATUS
.done
	pop hl
	pop de
	pop bc
	ret

GaleWingsMoveIsFlying::
; b = move, e = side. Returns z if it is Flying-type. Preserves bc and de.
	push de
	ld d, e
	ld e, b
	call GetMoveTypeForOwner
	pop de
	cp FLYING
	ret

HiddenPowerOpponentMoveType::
; Return the type the opponent's last move had when it was used.
	push hl
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlayerLastMoveType)
	ldh [rSVBK], a
	ld hl, wEnemyLastMoveType
	ldh a, [hBattleTurn]
	and a
	jr z, .got_side
	ld hl, wPlayerLastMoveType
.got_side
	ld d, [hl]
	pop af
	ldh [rSVBK], a
	pop hl
	ret

AIConversion2LoadPlayerMoveType::
; AI scoring uses the same recorded historical type as the executed move.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlayerLastMoveType)
	ldh [rSVBK], a
	ld a, [wPlayerLastMoveType]
	ld d, a
	pop af
	ldh [rSVBK], a
	ld a, d
	ld [wPlayerMoveStruct + MOVE_TYPE], a
	xor a
	ldh [hBattleTurn], a
	ret

RecordUsedMoveType::
; Record the type along with the last move. Preserves all registers.
	push af
	push bc
	push de
	push hl
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlayerLastMoveType)
	ldh [rSVBK], a
	ld hl, wPlayerLastMoveType
	ldh a, [hBattleTurn]
	and a
	jr z, .got_side
	inc hl
.got_side
	ld [hl], b
	pop af
	ldh [rSVBK], a
	pop hl
	pop de
	pop bc
	pop af
	ret

GetHiddenPowerDisplayStats::
; de = HiddenPowerType pointer, bc = Attack in a stats block.
; Returns b = category, c = type, d = power for the move info box.
	ld a, [de]
	call ResolveHiddenPowerType
	ld e, a
	call GetHiddenPowerCategory
	ld b, a
	ld c, e
	ld d, HIDDEN_POWER_BASE_POWER
	ret

PrintMoveAccuracyPercent::
; Print the accuracy at 6, 10, converted to a percentage.
	xor a
	ldh [hMultiplicand + 0], a
	ldh [hMultiplicand + 1], a
	ld a, [wPlayerMoveStructAccuracy]
	ldh [hMultiplicand + 2], a
	ld a, 100
	ldh [hMultiplier], a
	call Multiply
	ldh a, [hProduct + 3]
	add 128 ; round to nearest
	ld d, a
	ldh a, [hProduct + 2]
	adc 0
	ldh [hDividend + 0], a
	ld a, d
	ldh [hDividend + 1], a
	ld a, 255
	ldh [hDivisor], a
	ld b, 2
	call Divide
	ldh a, [hQuotient + 3]
	ld [wStringBuffer1], a
	hlcoord 6, 10
	ld de, wStringBuffer1
	lb bc, 1, 3
	jp PrintNum
