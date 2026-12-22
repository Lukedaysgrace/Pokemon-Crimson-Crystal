BattleCommand_BatonPass:
; batonpass

	; doubles: nc = not a double battle; carry + z = nothing to pass to;
	; carry + nz = the pass happens after the move (DB_RunPendingSwitch)
	farcall DB_BatonPassHook
	jr nc, .singles
	jp z, FailedBatonPass
	call AnimateCurrentMove
	jp ResetBatonPassStatus
.singles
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
	res SUBSTATUS_IN_LOVE, [hl]
	ld a, BATTLE_VARS_SUBSTATUS2
	call GetBattleVarAddr
	res SUBSTATUS_CURLED, [hl]
	res SUBSTATUS_TORMENTED, [hl]
	call ResetActorDisable

	; Attraction, Mean Look and Lock-On end when either battler leaves.
	; In doubles the opponent's may come from the passer's partner:
	; DB_ValidateLinks ends those that came from the passer.
	ld a, [wDoubleBattle]
	and a
	jr nz, .links_done
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVarAddr
	res SUBSTATUS_IN_LOVE, [hl]
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVarAddr
	res SUBSTATUS_CANT_RUN, [hl]
	res SUBSTATUS_LOCK_ON, [hl]
.links_done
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
	ld a, [wDoubleBattle]
	and a
	ret nz ; DB_ValidateBinds releases only this passer's victims
	ld [wPlayerWrapCount], a
	ld [wEnemyWrapCount], a
	ret

CheckAnyOtherAlivePartyMons:
	ld e, 0
	farcall DB_BenchHook
	ret c
	ld a, [wCurBattleMon]
	ld e, a
CheckPlayerPartyExceptE:
	ld hl, wPartyCount
	jr CheckAnyOtherAliveMons

CheckAnyOtherAliveEnemyMons:
	ld e, 1
	farcall DB_BenchHook
	ret c
	ld a, [wCurOTMon]
	ld e, a
	ld hl, wOTPartyCount

CheckAnyOtherAliveMons:
; Return nz and the first usable slot in c, skipping slot e ($ff for none).
	ld d, [hl]
	inc hl ; species list follows the party count
	ld c, 0
.loop
	ld a, c
	cp d
	ret z
	cp e
	jr z, .next
	push hl
	call CheckPartySlotForBattle
	pop hl
	ret nz
.next
	inc c
	jr .loop

CheckPlayerPartySlotForBattle:
	ld hl, wPartySpecies
CheckPartySlotForBattle:
; hl = party species list, c = slot. A withdrawn Egg may have HP.
; Return nz if usable, otherwise z with a = EGG or 0. Preserve c, de.
	push hl
	ld b, 0
	add hl, bc
	ld a, [hl]
	pop hl
	cp EGG
	ret z
	assert wPartyMon1HP - wPartySpecies == wOTPartyMon1HP - wOTPartySpecies
	push bc
	ld a, c
	ld bc, wPartyMon1HP - wPartySpecies
	add hl, bc
	call GetPartyLocation
	pop bc
	ld a, [hli]
	or [hl]
	ret
