BattleCommand_BatonPass:
; batonpass

	ldh a, [hBattleTurn]
	and a
	jp nz, .Enemy

; Need something to switch to
	call CheckAnyOtherAlivePartyMons
	jp z, FailedBatonPass

	call UpdateBattleMonInParty
	call AnimateCurrentMove
	; Switch-out abilities (Natural Cure, Regenerator) act on the passer's
	; party data, as for every other switch-out (U-turn does the same).
	ld a, [wCurBattleMon]
	ld [wLastPlayerMon], a
	farcall RunPlayerSwitchOutAbilities

	ld c, 50
	call DelayFrames

; Transition into switchmon menu
	call LoadStandardMenuHeader
	farcall SetUpBattlePartyMenu_NoLoop

	farcall ForcePickSwitchMonInBattle

; Return to battle scene
	call ClearPalettes
	farcall _LoadBattleFontsHPBar
	call CloseWindow
	call ClearSprites
	hlcoord 1, 0
	lb bc, 4, 10
	call ClearBox
	ld b, SCGB_BATTLE_COLORS
	call GetSGBLayout
	call SetPalettes
	call BatonPass_LinkPlayerSwitch

; Mobile link battles handle entrances differently
	farcall CheckMobileBattleError
	jp c, EndMoveEffect

	call SetPlayerTurn
	call ResetBatonPassStatus
	ld hl, PassedBattleMonEntrance
	jp CallBattleCore

.Enemy:
; Wildmons don't have anything to switch to
	ld a, [wBattleMode]
	dec a ; WILDMON
	jp z, FailedBatonPass

	call CheckAnyOtherAliveEnemyMons
	jp z, FailedBatonPass

	call UpdateEnemyMonInParty
	call AnimateCurrentMove
	farcall RunEnemySwitchOutAbilities
	call BatonPass_LinkEnemySwitch

; Mobile link battles handle entrances differently
	farcall CheckMobileBattleError
	jp c, EndMoveEffect

; Passed enemy PartyMon entrance
	call SetEnemyTurn
	call ResetBatonPassStatus
	xor a
	ld [wEnemySwitchMonIndex], a
	ld hl, EnemySwitch_SetMode
	call CallBattleCore
	ld hl, ResetBattleParticipants
	call CallBattleCore
	ld a, TRUE
	ld [wApplyStatLevelMultipliersToEnemy], a
	ld hl, ApplyStatLevelMultiplierOnAllStats
	call CallBattleCore
	; the multipliers rebuild the stats from the unmodified ones: re-apply
	; the incoming mon's status penalties (this also sets hBattleTurn to
	; the player's, so restore the enemy's turn)
	ld hl, ApplyStatusEffectOnEnemyStats
	call CallBattleCore
	ld a, 1
	ldh [hBattleTurn], a

	; Entry abilities must run for the passed-in mon (Intimidate, weather,
	; Trace, ...) - the player path already does this via
	; PassedBattleMonEntrance -> SpikesDamageAndEntryAbilities.
	ld hl, SpikesDamageAndEntryAbilities
	jp CallBattleCore

BatonPass_LinkPlayerSwitch:
	ld a, [wLinkMode]
	and a
	ret z

	ld a, BATTLEPLAYERACTION_USEITEM
	ld [wBattlePlayerAction], a

	call LoadStandardMenuHeader
	ld hl, LinkBattleSendReceiveAction
	call CallBattleCore
	call CloseWindow

	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	ret

BatonPass_LinkEnemySwitch:
	ld a, [wLinkMode]
	and a
	ret z

	call LoadStandardMenuHeader
	ld hl, LinkBattleSendReceiveAction
	call CallBattleCore

	ld a, [wOTPartyCount]
	add BATTLEACTION_SWITCH1
	ld b, a
	ld a, [wBattleAction]
	cp BATTLEACTION_SWITCH1
	jr c, .baton_pass
	cp b
	jr c, .switch

.baton_pass
	ld a, [wCurOTMon]
	add BATTLEACTION_SWITCH1
	ld [wBattleAction], a
.switch
	jp CloseWindow

FailedBatonPass:
	call AnimateFailedMove
	jp PrintButItFailed

ResetBatonPassStatus:
; Clear the passer's state before loading the replacement. In particular,
; Imposter must enter untransformed and keep its own transformation flag
; so copied moves never use PP from the replacement's party moves.
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	res SUBSTATUS_NIGHTMARE, [hl]
	res SUBSTATUS_IDENTIFIED, [hl]
	ld a, BATTLE_VARS_SUBSTATUS2
	call GetBattleVarAddr
	res SUBSTATUS_CURLED, [hl]
	res SUBSTATUS_TORMENTED, [hl]
	call ResetActorDisable

	; Attraction, Mean Look and Lock-On end when either battler leaves.
	ld hl, wPlayerSubStatus1
	res SUBSTATUS_IN_LOVE, [hl]
	ld hl, wEnemySubStatus1
	res SUBSTATUS_IN_LOVE, [hl]
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVarAddr
	res SUBSTATUS_CANT_RUN, [hl]
	res SUBSTATUS_LOCK_ON, [hl]
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVarAddr
	res SUBSTATUS_CANT_RUN, [hl]
	res SUBSTATUS_LOCK_ON, [hl]
	res SUBSTATUS_TRANSFORMED, [hl]
	res SUBSTATUS_ENCORED, [hl]
	; Both entrance paths restore the new slot's own toxic and Rage Fist
	; history after the active flags and counters are cleared here.
	res SUBSTATUS_TOXIC, [hl]

	; As on a normal switch, the AI starts observing a fresh move history.
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy_vars
	xor a
	ld hl, wPlayerUsedMoves
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld [wPlayerTurnsTaken], a
	ld [wPlayerMinimized], a
	ld [wPlayerGlaiveRush], a
	ld [wPlayerRageFistHits], a
	ld a, 1
	ld [wPlayerFirstImpressionFresh], a
	jr .new_vars_done
.enemy_vars
	xor a
	ld [wEnemyTurnsTaken], a
	ld [wEnemyMinimized], a
	ld [wEnemyGlaiveRush], a
	ld [wEnemyRageFistHits], a
	ld a, 1
	ld [wEnemyFirstImpressionFresh], a
.new_vars_done
	xor a
	ld [wPlayerWrapCount], a
	ld [wEnemyWrapCount], a
	ret

CheckAnyOtherAlivePartyMons:
	ld hl, wPartyMon1HP
	ld a, [wPartyCount]
	ld d, a
	ld a, [wCurBattleMon]
	ld e, a
	jr CheckAnyOtherAliveMons

CheckAnyOtherAliveEnemyMons:
	ld hl, wOTPartyMon1HP
	ld a, [wOTPartyCount]
	ld d, a
	ld a, [wCurOTMon]
	ld e, a

	; fallthrough

CheckAnyOtherAliveMons:
; Check for nonzero HP starting from partymon
; HP at hl for d partymons, besides current mon e.

; Return nz if any are alive.

	xor a
	ld b, a
	ld c, a
.loop
	ld a, c
	cp d
	jr z, .done
	cp e
	jr z, .next

	ld a, [hli]
	or b
	ld b, a
	ld a, [hld]
	or b
	ld b, a

.next
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	inc c
	jr .loop

.done
	ld a, b
	and a
	ret
