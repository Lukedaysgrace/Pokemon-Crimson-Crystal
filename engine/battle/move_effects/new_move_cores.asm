; Effects of new moves, called from the Effect Commands bank.

WeatherBallUpdateMoveStruct::
; Use the weather at the moment the move starts. Cloud Nine counts as none.
	push bc
	push de
	push hl
	call WeatherBallIsCurrentMove
	jr nz, .done

	; Clear weather: 50-power Normal, and animation parameter 0.
	xor a
	ld [wBattleAnimParam], a
	ld a, BATTLE_VARS_MOVE_POWER
	call GetBattleVarAddr
	ld [hl], 50
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVarAddr
	ld [hl], NORMAL

	call WeatherBallGetWeather
	jr z, .done

	ld [wBattleAnimParam], a
	ld a, BATTLE_VARS_MOVE_POWER
	call GetBattleVarAddr
	ld [hl], 100
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVarAddr
	ld [hl], c
.done
	pop hl
	pop de
	pop bc
	ret

WeatherBallRestoreAnimParam::
; BattleCommand_MoveAnimNoSub clears this byte (as wKickCounter), so set it
; again for Weather Ball.
	push bc
	push de
	push hl
	xor a
	ld [wBattleAnimParam], a
	call WeatherBallIsCurrentMove
	jr nz, .done
	call WeatherBallGetWeather
	jr z, .done
	ld [wBattleAnimParam], a
.done
	pop hl
	pop de
	pop bc
	ret

WeatherBallIsCurrentMove:
; Return z if the move being used right now is Weather Ball.
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	call GetMoveIndexFromID
	ld a, h
	cp HIGH(WEATHER_BALL)
	ret nz
	ld a, l
	cp LOW(WEATHER_BALL)
	ret

WeatherBallGetWeather:
; Return the weather in a (z if none) and Weather Ball's type in c.
	farcall GetUserMoveWeather_b
	ld a, b
	cp WEATHER_RAIN
	ld c, WATER
	jr z, .got_weather
	cp WEATHER_SUN
	ld c, FIRE
	jr z, .got_weather
	cp WEATHER_SANDSTORM
	ld c, ROCK
	jr z, .got_weather
	cp WEATHER_HAIL
	ld c, ICE
	jr z, .got_weather
	xor a
	ret
.got_weather
	and a
	ret

WeatherBallPatchEnemyMoveStruct::
; AIGetEnemyMove may run from either turn context. Temporarily select the
; enemy struct, then mirror the normal UpdateMoveData ability conversion.
	ldh a, [hBattleTurn]
	push af
	ld a, 1
	ldh [hBattleTurn], a
	call WeatherBallUpdateMoveStruct
	farcall AbilityConvertMoveType
	pop af
	ldh [hBattleTurn], a
	ret

AIPredictVariableMoveCategory_Core:
; Hidden Power's type, power and category.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_HIDDEN_POWER
	jr nz, .not_hidden_power
	farcall HiddenPowerUpdateMoveStruct
	ret
.not_hidden_power
; Shell Side Arm picks its category now. Save the AI's move scores, which it
; uses as scratch.
	cp EFFECT_SHELL_SIDE_ARM
	ret nz
	ld hl, wBuffer1
rept 6
	ld a, [hli]
	push af
endr
	call BattleShellSideArm_Core
	ld hl, wBuffer6
rept 5
	pop af
	ld [hld], a
endr
	pop af
	ld [hl], a
	ret

AIPredictVariableMovePower_Core:
; Called once b, c, d and e are loaded. Only changes the power (d).
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_RETURN
	jr z, .happiness
	cp EFFECT_FRUSTRATION
	jr z, .frustration
	cp EFFECT_GYRO_BALL
	jp z, BattleGyroBall_Core
	cp EFFECT_ELECTRO_BALL
	jp z, BattleElectroBallPower_Core
	cp EFFECT_RAGE_FIST
	jp z, BattleRageFistPower_Core
	cp EFFECT_HP_SCALED
	jp z, BattleHPScaledPower_Core
	cp EFFECT_LOW_KICK
	jp z, BattleLowKickPower_Core
	cp EFFECT_HEAVY_SLAM
	jp z, BattleHeavySlamPower_Core
	ret
.happiness
	callfar BattleCommand_HappinessPower
	ret
.frustration
	callfar BattleCommand_FrustrationPower
	ret

AIPredictVariableMoveDamage_Core:
; Damage modifiers the AI can predict. Random and multi-hit moves are left
; out, and so is Avalanche, as the turn order isn't known yet.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_ACROBATICS
	jr z, .conditional
	cp EFFECT_FACADE
	jr z, .conditional
	cp EFFECT_HEX
	jr z, .conditional
	cp EFFECT_KNOCK_OFF
	jr z, .conditional
	cp EFFECT_VENOSHOCK
	jr z, .poisoned
	cp EFFECT_BARB_BARRAGE
	jr z, .poisoned
	cp EFFECT_GUST
	jr z, .flying
	cp EFFECT_TWISTER
	jr z, .flying
	cp EFFECT_EARTHQUAKE
	jr z, .underground
	cp EFFECT_HEAVY_SLAM
	jp z, BattleDoubleMinimizeDamage_Core
	cp EFFECT_STOMP
	ret nz
	jp BattleDoubleMinimizeDamage_Core
.conditional
	jp BattleConditionalBoost_Core
.poisoned
	jp BattleVenoshockDouble_Core
.flying
	jp BattleDoubleFlyingDamage_Core
.underground
	jp BattleDoubleUndergroundDamage_Core

BattleConditionalBoost_Core:
; Damage modifiers by move effect:
; Acrobatics: x2 if the user holds no item
; Facade:     x2 if the user is burned, poisoned or paralyzed
; Hex:        x2 if the target has a status condition
; Avalanche:  x2 if the target moved first and hit the user this turn
; Knock Off:  x1.5 if the target holds a removable item
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_ACROBATICS
	jr z, .acrobatics
	cp EFFECT_FACADE
	jr z, .facade
	cp EFFECT_HEX
	jr z, .hex
	cp EFFECT_AVALANCHE
	jr z, .avalanche
	cp EFFECT_KNOCK_OFF
	ret nz

; Knock Off: x1.5 if the target has an item to lose
	push bc
	push de
	push hl
	callfar GetOpponentItem
	ld a, [hl]
	and a
	jr z, .no_knock_off_item
	ld d, a
	farcall ItemIsMail
	jr c, .no_knock_off_item
	; Sticky Hold prevents the removal, but not the power boost.
	ld a, 1
	jr .got_knock_off_item
.no_knock_off_item
	xor a
.got_knock_off_item
	pop hl
	pop de
	pop bc
	and a
	ret z
	; damage += damage / 2
	push bc
	ld a, [wCurDamage]
	ld b, a
	ld a, [wCurDamage + 1]
	ld c, a
	srl b
	rr c
	ld a, [wCurDamage + 1]
	add c
	ld [wCurDamage + 1], a
	ld a, [wCurDamage]
	adc b
	ld [wCurDamage], a
	pop bc
	ret nc
	ld a, $ff
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ret

.acrobatics
	push hl
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonItem
	jr z, .got_item
	ld hl, wEnemyMonItem
.got_item
	ld a, [hl]
	pop hl
	and a
	ret nz
	jr .double

.facade
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and 1 << BRN | 1 << PSN | 1 << PAR
	ret z
	jr .double

.hex
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and a
	ret z
	jr .double

.avalanche
	call AvalancheShouldDouble_Core
	ret z
.double
	push hl
	ld hl, wCurDamage + 1
	sla [hl]
	dec hl
	rl [hl]
	pop hl
	ret nc
	ld a, $ff
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ret

AvalancheShouldDouble_Core::
; Damage and Technician need the same test. Return nz for boosted power.
	; The target itself must have hit the user. After a pivot move, its
	; replacement hasn't moved yet.
	ld hl, wEnemyTurnsTaken
	ldh a, [hBattleTurn]
	and a
	jr z, .got_turns
	ld hl, wPlayerTurnsTaken
.got_turns
	ld a, [hl]
	and a
	ret z
	ld a, [wDoubleBattle]
	and a
	jr z, .singles
	farcall DB_TargetHitUser
	ret
.singles
	; Opponent must have gone first this turn...
	callfar CheckOpponentWentFirst
	ret z
	; Must have dealt direct damage this turn. Only read the category, as
	; LoadCounterHit_Core would overwrite the damage.
	ld hl, wPlayerCounterHitCategory
	ldh a, [hBattleTurn]
	and a
	jr z, .avalanche_hit
	ld hl, wEnemyCounterHitCategory
.avalanche_hit
	ld a, BANK(wPlayerCounterHitCategory)
	call GetFarWRAMByte
	and a
	ret

BattleGyroBall_Core:
; Set move power (d) = floor(25 * target speed / user speed) + 1,
; capped at 150. Preserves b, c and e.
	push bc
	push de
	callfar GetBattleEffectiveSpeeds ; hl = player, de = enemy
	ldh a, [hBattleTurn]
	and a
	jr z, .player_user
	ld b, d
	ld c, e
	ld d, h
	ld e, l
	jr .got_speeds
.player_user
	ld b, h
	ld c, l
.got_speeds
	; User speed in bc, target speed in de
	ld a, b
	or c
	ld a, 1
	jr z, .got_power

	; Exact division, as 8-bit speeds would lose precision.
	xor a
	ldh [hMultiplicand + 0], a
	ld a, d
	ldh [hMultiplicand + 1], a
	ld a, e
	ldh [hMultiplicand + 2], a
	ld a, 25
	ldh [hMultiplier], a
	call Multiply

	ldh a, [hProduct + 1]
	ld d, a
	ldh a, [hProduct + 2]
	ld h, a
	ldh a, [hProduct + 3]
	ld l, a
	ld e, 0
.divide
	ld a, d
	and a
	jr nz, .subtract
	ld a, h
	cp b
	jr c, .quotient
	jr nz, .subtract
	ld a, l
	cp c
	jr c, .quotient
.subtract
	ld a, l
	sub c
	ld l, a
	ld a, h
	sbc b
	ld h, a
	ld a, d
	sbc 0
	ld d, a
	inc e
	ld a, e
	cp 149
	jr c, .divide
	ld a, 150
	jr .got_power
.quotient
	ld a, e
	inc a
.got_power
	pop de
	ld d, a
	pop bc
	ret

BattleKnockOff_Core:
; Remove the target's held item.
	ld a, [wAttackMissed]
	and a
	ret nz
	; A user fainted by Rocky Helmet/Iron Barbs/contact damage removes nothing.
	farcall UserHasFainted
	ret z
	callfar CheckSubstituteOpp
	ret nz
	callfar GetOpponentItem
	ld a, [hl]
	and a
	ret z
	; Incinerate shares this command but only burns up a held Berry
	ld de, KnockedOffItemText
	push hl
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	pop hl
	cp EFFECT_INCINERATE
	jr nz, .got_kind
	ld b, [hl]
	push hl
	farcall IsBerryItem_Core
	pop hl
	ret nc
	ld de, IncineratedBerryText
.got_kind
	push de ; message to print once the item is gone
	; Sticky Hold keeps a surviving victim's item (Mold Breaker pierces).
	; A fainted holder cannot protect its Berry from Incinerate.
	push hl
	farcall OppHasFainted
	pop hl
	jr z, .take_item
	push hl
	farcall GetOppIgnorableAbility_b
	ld a, b
	cp STICKY_HOLD
	pop hl
	jr z, .sticky_hold
.take_item
	ld a, [hl]
	; Can't knock off mail
	; Keep the item on the stack, as wNamedObjectIndexBuffer is shared.
	push af
	push hl
	push de
	ld d, a
	farcall ItemIsMail
	pop de
	pop hl
	jr c, .mail
	xor a
	ld [hl], a
	; Remove it from the party struct too. The player gets knocked-off items back
	; after the battle, but not incinerated Berries.
	ldh a, [hBattleTurn]
	xor 1 ; the target's area
	push af
	farcall_a DB_AreaHoldsPlayerMon
	jr z, .not_players
	pop af
	push af
	call RecordKnockedOffItem
.not_players
	pop af
	and a
	ld a, MON_ITEM
	jr nz, .target_enemy_area
	call BattlePartyAttr
	jr .remove
.target_enemy_area
	call OTPartyAttr
.remove
	xor a
	ld [hl], a
	; the victim lost its item (for Unburden)
	ldh a, [hBattleTurn]
	and a
	ld c, 1
	jr z, .got_side
	dec c
.got_side
	farcall MarkSideLostItem_Core
	pop af
	ld b, a
	farcall AbilityBufferItemName_b
	pop hl ; message
	jp StdBattleTextbox

.mail
	pop af
	pop de
	ret

.sticky_hold
	pop de
	farcall StickyHoldAnnounce_Core
	ret

RecordKnockedOffItem:
; a = area with a player mon. Remembers its item before it is cleared.
	ld c, a
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_INCINERATE
	ret z
	ld a, c
	and a
	ld a, [wCurBattleMon]
	jr z, .got_index
	ld a, [wCurOTMon]
.got_index
	cp PARTY_LENGTH
	ret nc
	push af
	ld a, c
	and a
	ld a, MON_ITEM
	jr nz, .enemy_area
	call BattlePartyAttr
	jr .got_item
.enemy_area
	call OTPartyAttr
.got_item
	ld b, [hl]
	pop af
	ld e, a
	ld d, 0
	ld hl, wPlayerKnockedOffItems
	add hl, de
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlayerKnockedOffItems)
	ldh [rSVBK], a
	; Keep the first one: a second item was taken from the foe (Trick, Thief).
	ld a, [hl]
	and a
	jr nz, .recorded
	ld [hl], b
.recorded
	pop af
	ldh [rSVBK], a
	ret

RestoreKnockedOffItems_Core::
; Called from ExitBattle. Gives knocked-off items back to party members who
; don't hold something else by now.
	ldh a, [rSVBK]
	push af
	ld c, 0
.loop
	ld a, BANK(wPlayerKnockedOffItems)
	ldh [rSVBK], a
	ld hl, wPlayerKnockedOffItems
	ld b, 0
	add hl, bc
	ld d, [hl]
	ld [hl], b
	ld a, 1
	ldh [rSVBK], a
	ld a, d
	and a
	jr z, .next
	ld a, [wPartyCount]
	dec a
	cp c
	jr c, .next
	push bc
	ld hl, wPartyMon1Item
	ld a, c
	call GetPartyLocation
	pop bc
	ld a, [hl]
	and a
	jr nz, .next
	ld [hl], d
.next
	inc c
	ld a, c
	cp PARTY_LENGTH
	jr c, .loop
	pop af
	ldh [rSVBK], a
	ret

BattleRoost_Core:
; Removes the user's Flying type until end of turn.
; Type slot is marked with CURSE_T (???) and restored in HandleRoost.
; Does nothing at full HP.
	push hl
	push de
	push bc
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonHP
	jr z, .got_hp
	ld hl, wEnemyMonHP
.got_hp
	; carry on: compare current HP with max HP (hl -> HP, HP+1, MaxHP, MaxHP+1)
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	ld a, [hli]
	cp d
	jr nz, .not_full
	ld a, [hl]
	cp e
	jr z, .done ; full HP: nothing to do
.not_full
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonType1
	jr z, .got_types
	ld hl, wEnemyMonType1
.got_types
	ld a, [hli]
	cp FLYING
	jr nz, .check_second
	ld a, [hld]
	cp FLYING
	jr z, .pure_flying
	; Flying / other: mark the first slot
	ld [hl], CURSE_T
	jr .set_substatus
.check_second
	ld a, [hl]
	cp FLYING
	jr nz, .done ; no Flying type: types don't change
	ld [hl], CURSE_T
	jr .set_substatus
.pure_flying
	; Pure Flying becomes pure Normal
	ld a, NORMAL
	ld [hli], a
	ld [hl], a
.set_substatus
	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVarAddr
	set SUBSTATUS_ROOST, [hl]
.done
	pop bc
	pop de
	pop hl
	ret

BattleSkillSwap_Core:
; Swap abilities with the target.
	ld a, [wAttackMissed]
	and a
	jr nz, .failed
	; NO_SWAP abilities can't be exchanged. Identical ones can.
	ld a, [wPlayerAbility]
	ld b, a
	farcall GetAbilityFlags_b
	ld a, b
	and ABILFLAG_NO_SWAP
	jr nz, .failed
	ld a, [wEnemyAbility]
	ld b, a
	farcall GetAbilityFlags_b
	ld a, b
	and ABILFLAG_NO_SWAP
	jr nz, .failed
	callfar AnimateCurrentMove
	ld a, [wPlayerAbility]
	ld b, a
	ld a, [wEnemyAbility]
	ld [wPlayerAbility], a
	ld a, b
	ld [wEnemyAbility], a
	ld hl, SwappedAbilitiesText
	call StdBattleTextbox
	; Run both abilities before checking any Berries.
	farcall RunEntryAbilitiesInner
	farcall SwitchTurn
	farcall RunEntryAbilitiesInner
	farcall SwitchTurn
	farcall CheckNeutralizingGasEnded
	farcall RunHealingItemUpdatesBoth
	ret

.failed
	callfar AnimateFailedMove
	ld hl, ButItFailedText
	jp StdBattleTextbox

BattleTrick_Core:
; Swap held items with the target.
	ld a, [wAttackMissed]
	and a
	jp nz, .failed
	callfar CheckSubstituteOpp
	jp nz, .failed
	; Sticky Hold blocks the swap, unless Mold Breaker ignores it.
	farcall GetOppIgnorableAbility_b
	ld a, b
	cp STICKY_HOLD
	jp z, .failed

	; A wild enemy can't use Trick
	ldh a, [hBattleTurn]
	and a
	jr z, .user_is_player
	ld a, [wBattleMode]
	dec a ; WILDMON?
	jr z, .failed
.user_is_player

	; Neither item may be mail
	ld a, [wBattleMonItem]
	ld d, a
	and a
	jr z, .player_item_ok
	farcall ItemIsMail
	jr c, .failed
.player_item_ok
	ld a, [wEnemyMonItem]
	ld d, a
	and a
	jr z, .enemy_item_ok
	farcall ItemIsMail
	jr c, .failed
.enemy_item_ok

	; Fails if neither battler holds an item
	ld a, [wBattleMonItem]
	ld b, a
	ld a, [wEnemyMonItem]
	or b
	jr z, .failed

	callfar AnimateCurrentMove

	; Swap the battle copies
	ld a, [wBattleMonItem]
	ld b, a
	ld a, [wEnemyMonItem]
	ld [wBattleMonItem], a
	ld a, b
	ld [wEnemyMonItem], a

	; If Trick left either holder empty, arm that side's Unburden state.
	ld a, [wBattleMonItem]
	and a
	jr nz, .player_still_holds
	ld c, 0
	farcall MarkSideLostItem_Core
.player_still_holds
	ld a, [wEnemyMonItem]
	and a
	jr nz, .enemy_still_holds
	ld c, 1
	farcall MarkSideLostItem_Core
.enemy_still_holds

	; Update the party structs
	ld a, MON_ITEM
	call BattlePartyAttr
	ld a, [wBattleMonItem]
	ld [hl], a
	ld a, [wBattleMode]
	dec a ; WILDMON?
	jr z, .skip_ot_party
	ld a, MON_ITEM
	call OTPartyAttr
	ld a, [wEnemyMonItem]
	ld [hl], a
.skip_ot_party

	ld hl, SwappedItemsText
	jp StdBattleTextbox

.failed
	callfar AnimateFailedMove
	ld hl, ButItFailedText
	jp StdBattleTextbox

BattleToxicSpikes_Core:
; Lay a layer of toxic spikes on the opponent's side (max 2).
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemyScreens
	jr z, .got_screens
	ld hl, wPlayerScreens
.got_screens
	bit SCREENS_TOXIC_SPIKES_1, [hl]
	jr z, .first_layer
	bit SCREENS_TOXIC_SPIKES_2, [hl]
	jr nz, .failed
	set SCREENS_TOXIC_SPIKES_2, [hl]
	jr .done
.first_layer
	set SCREENS_TOXIC_SPIKES_1, [hl]
.done
	callfar AnimateCurrentMove
	ld hl, ToxicSpikesText
	jp StdBattleTextbox

.failed
	callfar AnimateFailedMove
	ld hl, ButItFailedText
	jp StdBattleTextbox

BattleTrickRoom_Core:
; Invert speed order for 5 turns; using it again ends it early.
	callfar AnimateCurrentMove
	ld hl, wTrickRoomTimer
	ld a, [hl]
	and a
	jr z, .start
	ld [hl], 0
	ld hl, TrickRoomEndedText
	jp StdBattleTextbox
.start
	ld [hl], 5
	ld hl, TrickRoomText
	jp StdBattleTextbox

BattleBurn_Core:
; Burn the target (Will-O-Wisp). Modeled on BattleParalyze_Core.
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	bit BRN, a
	jp nz, .burned
	ld a, [wTypeModifier]
	and $7f
	jp z, .didnt_affect
	; Fire-types can't be burned
	push hl
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemyMonType1
	jr z, .got_target_types
	ld hl, wBattleMonType1
.got_target_types
	ld a, [hli]
	cp FIRE
	jr z, .fire_type
	ld a, [hl]
	cp FIRE
	jr z, .fire_type
	pop hl
	callfar GetOpponentItem
	ld a, b
	cp HELD_PREVENT_BURN
	jr nz, .no_item_protection
	ld a, [hl]
	ld [wNamedObjectIndexBuffer], a
	call GetItemName
	callfar AnimateFailedMove
	ld hl, ProtectedByText
	jp StdBattleTextbox

.fire_type
	pop hl
	jp .didnt_affect

.no_item_protection
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	and a
	jp nz, .failed
	ld a, [wAttackMissed]
	and a
	jp nz, .failed
	callfar CheckSubstituteOpp
	jp nz, .failed
	farcall AbilityPreventsBurn
	jp c, .failed
	ld c, 30
	call DelayFrames
	callfar AnimateCurrentMove
	ld a, $1
	ldh [hBGMapMode], a
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	set BRN, [hl]
	call UpdateOpponentInParty
	farcall ApplyBrnEffectOnAttack
	call UpdateBattleHuds
	ld hl, WasBurnedText
	call StdBattleTextbox
	farcall RunSynchronizeBrn
	farcall UseHeldStatusHealingItem
	ret

.burned
	callfar AnimateFailedMove
	ld hl, AlreadyBurnedText
	jp StdBattleTextbox

.didnt_affect
	callfar AnimateFailedMove
	ld hl, DoesntAffectText
	jp StdBattleTextbox

.failed
	callfar AnimateFailedMove
	ld hl, ButItFailedText
	jp StdBattleTextbox

HandleTrickRoom:
; Tick down the Trick Room timer at the end of each turn.
	ld hl, wTrickRoomTimer
	ld a, [hl]
	and a
	ret z
	dec [hl]
	ret nz
	ld hl, TrickRoomEndedText
	jp StdBattleTextbox

HandleRoost:
; Restore the Flying type removed by Roost at the end of the turn.
	ld hl, wPlayerSubStatus4
	bit SUBSTATUS_ROOST, [hl]
	jr z, .enemy
	res SUBSTATUS_ROOST, [hl]
	ld hl, wBattleMonType1
	call .restore
.enemy
	ld hl, wEnemySubStatus4
	bit SUBSTATUS_ROOST, [hl]
	ret z
	res SUBSTATUS_ROOST, [hl]
	ld hl, wEnemyMonType1
.restore
	ld a, [hl]
	cp CURSE_T
	jr z, .set_flying
	inc hl
	ld a, [hl]
	cp CURSE_T
	jr z, .set_flying
	; No marker: the user was pure Flying and became pure Normal
	ld a, [hld]
	cp NORMAL
	ret nz
	ld a, [hl]
	cp NORMAL
	ret nz
	ld a, FLYING
	ld [hli], a
	ld [hl], a
	ret
.set_flying
	ld [hl], FLYING
	ret

ToxicSpikesPoison:
; Toxic Spikes for the mon switching in (the turn holder).
; Heavy-Duty Boots prevent the poison, but a Poison type still absorbs the
; spikes.
	callfar GetUserItem
	ld a, b
	cp HELD_HEAVY_DUTY_BOOTS
	jp z, .toxic_spikes
	; Stealth Rock and Sticky Web share this switch-in hook (same bank).
	call StealthRockEntryDamage
	; Stealth Rock may have knocked it out.
	farcall UserHasFainted
	ret z
	call .toxic_spikes
	; the poison cannot faint the switch-in, so Sticky Web can run directly
	call StickyWebEntry
	jp SpiderWebEntry

.toxic_spikes

	ld hl, wPlayerScreens
	ld de, wBattleMonType
	ldh a, [hBattleTurn]
	and a
	jr z, .got_side
	ld hl, wEnemyScreens
	ld de, wEnemyMonType
.got_side
	ld a, [hl]
	and SCREENS_TOXIC_SPIKES_MASK
	ret z

	; Flying-types aren't grounded
	ld a, [de]
	cp FLYING
	ret z
	ld b, a
	inc de
	ld a, [de]
	cp FLYING
	ret z

	; Levitate and Air Balloon keep it off the ground, so it can't absorb the
	; spikes either.
	; c = its ability, used below.
	push hl
	push de
	push bc
	farcall GetTrueUserAbility_b
	ld a, b
	pop bc
	pop de
	pop hl
	cp LEVITATE
	ret z
	ld c, a

	push hl
	push de
	push bc
	callfar GetUserItem
	ld a, b
	pop bc
	pop de
	pop hl
	cp HELD_AIR_BALLOON
	ret z
	cp HELD_HEAVY_DUTY_BOOTS
	jr nz, .no_boots
	; Boots: only Poison-type absorption below applies. IMMUNITY in c takes
	; the poison-prevention exit right after that check.
	ld c, IMMUNITY
.no_boots
	ld a, [de] ; restore type2 for the checks below

	; Grounded Poison-types absorb the toxic spikes (even Poison/Steel)
	cp POISON
	jp z, .absorb
	ld a, b
	cp POISON
	jp z, .absorb

	; Steel-types can't be poisoned
	ld a, [de]
	cp STEEL
	ret z
	ld a, b
	cp STEEL
	ret z

	; Boots or Immunity already protect the entrant. Check its partner too.
	ld a, c
	cp IMMUNITY
	ret z
	push hl
	farcall GetUserPoisonGuard_b
	pop hl
	ld a, b
	cp PASTEL_VEIL
	ret z
	cp LEAF_GUARD
	jr nz, .status_check
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	ret z

.status_check
	; Safeguard blocks the poison but leaves the spikes
	bit SCREENS_SAFEGUARD, [hl]
	ret nz
	; Can't poison a mon that already has a status
	push hl
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	ld a, [hl]
	pop hl
	and a
	ret nz

	; One layer poisons; two layers badly poison
	ld a, [hl]
	and SCREENS_TOXIC_SPIKES_MASK
	cp SCREENS_TOXIC_SPIKES_MASK
	push af
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	set PSN, [hl]
	pop af
	jr nz, .not_toxic
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVarAddr
	set SUBSTATUS_TOXIC, [hl]
	ld hl, wPlayerToxicCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_toxic_count
	ld hl, wEnemyToxicCount
.got_toxic_count
	xor a
	ld [hl], a
	call ToxicMarkUser_Core ; same bank (included from effect_commands_core)
	call UpdateUserInParty
	call .poison_anim
	call RefreshBattleHuds
	ld hl, UserBadlyPoisonedText
	call StdBattleTextbox
	jr .held_cure
.not_toxic
	call UpdateUserInParty
	call .poison_anim
	call RefreshBattleHuds
	ld hl, UserWasPoisonedText
	call StdBattleTextbox
	; The item handler acts on the opponent, so switch turns.
.held_cure
	farcall SwitchTurn
	farcall UseHeldStatusHealingItem
	farcall SwitchTurn
	ret

.absorb
	ld a, [hl]
	and $ff ^ SCREENS_TOXIC_SPIKES_MASK
	ld [hl], a
	ret

.poison_anim
; The victim is the turn holder, so no SwitchTurn is needed.
	ld de, ANIM_PSN
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	xor a
	ld [wNumHits], a
	farcall PlayBattleAnim
	ret

; ==== Torment, Taunt, Yawn, Wish, Sticky Web, Spikes layers ====

MagicBounceSkipsPreExecutionBlock_Core::
; Let Magic Bounce reflect Mean Look before the priority check.
	ld a, [wDisguiseBusted + 1]
	bit 6, a
	jr nz, .no
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	jr nz, .no
	farcall GetOpponentIgnorableAbility_b
	ld a, b
	cp MAGIC_BOUNCE
	jr nz, .no
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	ld hl, .effects
	ld de, 1
	jp IsInArray
.no
	and a
	ret
.effects
	db EFFECT_MEAN_LOOK, -1

MagicBounceSkipActionCommand_Core::
; A reflected move doesn't spend PP, check obedience, or change the bouncer's
; last move and action.
	ld a, [wDisguiseBusted + 1]
	bit 6, a
	jr z, .no
	push bc
	ld a, b
	ld hl, .actions
	ld de, 1
	call IsInArray
	pop bc
	ret
.no
	and a
	ret
.actions
	db checkobedience_command, usedmovetext_command, doturn_command, -1

TryMagicBounceCommand_Core::
; b = next command. Magic Bounce reflects the move after the PP is spent,
; before any target checks.
	push bc
	ld a, b
	ld hl, MagicBounceSkipActionCommand_Core.actions
	ld de, 1
	call IsInArray
	pop bc
	jp c, .no
	; Only check right after doturn, as switchturn can point to the other mon's
	; move later on.
	ld a, [wBattleScriptBufferAddress]
	ld l, a
	ld a, [wBattleScriptBufferAddress + 1]
	ld h, a
	dec hl
	dec hl
	ld a, [hl]
	cp doturn_command
	jp nz, .no
	; Circle Throw shares forceswitch with Roar but is a damaging move.
	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerMoveStructCategory]
	jr z, .got_category
	ld a, [wEnemyMoveStructCategory]
.got_category
	cp CATEGORIZE_STATUS
	jp nz, .no
	ld a, [wDisguiseBusted + 1]
	bit 6, a
	jp nz, .no
	push bc
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	ld hl, .effects
	ld de, 1
	call IsInArray
	pop bc
	jp nc, .no
	; Protect comes before Magic Bounce, except for moves that bypass it.
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVar
	bit SUBSTATUS_PROTECT, a
	jr z, .protect_checked
	; King's Shield doesn't stop status moves.
	push bc
	farcall KingsShieldAllowsStatus
	ld a, b
	pop bc
	and a
	jr nz, .protect_checked
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	ld hl, .protect_bypass
	ld de, 1
	call IsInArray
	jp nc, .no
.protect_checked
	push bc
	farcall GetOpponentIgnorableAbility_b
	ld a, b
	cp MAGIC_BOUNCE
	pop bc
	jp nz, .no
	; Semi-invulnerability prevents reflection, including side-targeted moves.
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	jp nz, .no
	farcall ShowEnemyAbilityBannerBrief
	call .swap_move_data
	ldh a, [hBattleTurn]
	push af
	farcall SwitchTurn
	ld hl, wDisguiseBusted + 1
	set 6, [hl]
	; Reload the move for the bouncer and run it from the start.
	farcall UpdateMoveData
	xor a
	ld [wAttackMissed], a
	farcall DoMove
	; A reflected spread move also targets the attacker's partner.
	; Keep the anti-rebounce guard and the reflector's move in place.
	farcall DB_ReflectToPartner
	ld hl, wDisguiseBusted + 1
	res 6, [hl]
	pop af
	ldh [hBattleTurn], a
	call .swap_move_data
	scf
	ret
.no
	and a
	ret

.swap_move_data
	ld hl, wPlayerMoveStruct
	ld de, wEnemyMoveStruct
	ld b, MOVE_LENGTH
.swap_loop
	ld c, [hl]
	ld a, [de]
	ld [hli], a
	ld a, c
	ld [de], a
	inc de
	dec b
	jr nz, .swap_loop
	ld a, [wCurPlayerMove]
	ld b, a
	ld a, [wCurEnemyMove]
	ld [wCurPlayerMove], a
	ld a, b
	ld [wCurEnemyMove], a
	ret

.effects
	db EFFECT_SLEEP, EFFECT_POISON, EFFECT_PARALYZE, EFFECT_TOXIC, EFFECT_BURN
	db EFFECT_CONFUSE, EFFECT_ATTRACT, EFFECT_SWAGGER
	db EFFECT_ATTACK_DOWN, EFFECT_DEFENSE_DOWN, EFFECT_SPEED_DOWN
	db EFFECT_SP_ATK_DOWN, EFFECT_SP_DEF_DOWN, EFFECT_ACCURACY_DOWN, EFFECT_EVASION_DOWN
	db EFFECT_ATTACK_DOWN_2, EFFECT_DEFENSE_DOWN_2, EFFECT_SPEED_DOWN_2
	db EFFECT_SP_ATK_DOWN_2, EFFECT_SP_DEF_DOWN_2, EFFECT_ACCURACY_DOWN_2, EFFECT_EVASION_DOWN_2
	db EFFECT_LEECH_SEED, EFFECT_DISABLE, EFFECT_ENCORE, EFFECT_FORESIGHT, EFFECT_SPITE
	db EFFECT_TORMENT, EFFECT_TAUNT, EFFECT_YAWN, EFFECT_DEFOG
	db EFFECT_SPIKES, EFFECT_TOXIC_SPIKES, EFFECT_STEALTH_ROCK
	db EFFECT_STICKY_WEB, EFFECT_SPIDER_WEB, EFFECT_MEAN_LOOK, EFFECT_FORCE_SWITCH, -1

.protect_bypass
	db EFFECT_SPIKES, EFFECT_TOXIC_SPIKES, EFFECT_STEALTH_ROCK
	db EFFECT_STICKY_WEB, EFFECT_SPIDER_WEB, EFFECT_MEAN_LOOK, EFFECT_FORCE_SWITCH, -1


BattleTorment_Core:
; Target can't use the same move twice in a row until it leaves the field.
	ld a, [wAttackMissed]
	and a
	jr nz, .failed
	ld a, BATTLE_VARS_SUBSTATUS2_OPP
	call GetBattleVarAddr
	bit SUBSTATUS_TORMENTED, [hl]
	jr nz, .failed
	set SUBSTATUS_TORMENTED, [hl]
	callfar AnimateCurrentMove
	call SwitchTurnForOppText
	ld hl, BattleText_UserSubjectedToTorment
	call StdBattleTextbox
	jp SwitchTurnForOppText
.failed
	callfar AnimateFailedMove
	ld hl, ButItFailedText
	jp StdBattleTextbox

BattleTaunt_Core:
; No status moves for three turns, including this one if the target hasn't
; moved yet.
	ld a, [wAttackMissed]
	and a
	jr nz, .failed
	; Oblivious blocks Taunt
	farcall GetOpponentIgnorableAbility_b
	ld a, b
	cp OBLIVIOUS
	jr z, .failed
	farcall GetMoveRestrictionDuration
	; One turn less if the target entered this turn, which is when its First
	; Impression window is still open.
	ld hl, wEnemyFirstImpressionFresh
	ldh a, [hBattleTurn]
	and a
	jr z, .got_freshness
	ld hl, wPlayerFirstImpressionFresh
.got_freshness
	ld a, [hl]
	and a
	jr z, .got_duration
	ld b, 3
.got_duration
	call GetOppTauntCountAddr
	ld a, [hl]
	and a
	jr nz, .failed
	ld [hl], b
	callfar AnimateCurrentMove
	call SwitchTurnForOppText
	ld hl, BattleText_UserFellForTaunt
	call StdBattleTextbox
	jp SwitchTurnForOppText
.failed
	callfar AnimateFailedMove
	ld hl, ButItFailedText
	jp StdBattleTextbox

GetOppTauntCountAddr:
; hl = opponent's taunt counter
	ld hl, wEnemyTauntCount
	ldh a, [hBattleTurn]
	and a
	ret z
	ld hl, wPlayerTauntCount
	ret

SwitchTurnForOppText:
; Flip the turn, so <USER> in the text means the target.
	ldh a, [hBattleTurn]
	xor 1
	ldh [hBattleTurn], a
	ret

BattleYawn_Core:
; The target falls asleep at the end of the next turn.
	ld a, [wAttackMissed]
	and a
	jr nz, .failed
	farcall CheckSubstituteOpp_Core
	jr nz, .failed
	; fails on a mon that already has a status
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and a
	jr nz, .failed
	; or is already drowsy
	call GetOppYawnCountAddr
	ld a, [hl]
	and a
	jr nz, .failed
	; Safeguard and sleep-preventing abilities stop the drowsiness up front
	farcall SafeCheckSafeguard_Core
	jr nz, .failed
	farcall AbilityPreventsSleep
	jr c, .failed
	call GetOppYawnCountAddr
	ld [hl], 2
	callfar AnimateCurrentMove
	call SwitchTurnForOppText
	ld hl, BattleText_UserGrewDrowsy
	call StdBattleTextbox
	jp SwitchTurnForOppText
.failed
	callfar AnimateFailedMove
	ld hl, ButItFailedText
	jp StdBattleTextbox

GetOppYawnCountAddr:
; hl = opponent's yawn countdown
	ld hl, wEnemyYawnCount
	ldh a, [hBattleTurn]
	and a
	ret z
	ld hl, wPlayerYawnCount
	ret

BattleWish_Core:
; At the end of the next turn, heal half of the user's max HP.
	ld hl, wPlayerWishCount
	ld de, wPlayerWishHP
	ld bc, wBattleMonMaxHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_side
	ld hl, wEnemyWishCount
	ld de, wEnemyWishHP
	ld bc, wEnemyMonMaxHP
.got_side
	ld a, [hl]
	and a
	jr nz, .failed ; a Wish is already pending on this side
	ld [hl], 2
	; store maxhp/2 (min 1)
	ld a, [bc]
	ld h, a
	inc bc
	ld a, [bc]
	ld l, a
	srl h
	rr l
	ld a, h
	or l
	jr nz, .nonzero
	inc l
.nonzero
	ld a, h
	ld [de], a
	inc de
	ld a, l
	ld [de], a
	callfar AnimateCurrentMove
	ld hl, BattleText_UserMadeAWish
	jp StdBattleTextbox
.failed
	callfar AnimateFailedMove
	ld hl, ButItFailedText
	jp StdBattleTextbox

BattleStickyWeb_Core:
; Both webs use the same move script, with independent single-layer state.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_SPIDER_WEB
	jr z, .spider_web
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemyScreens
	ld de, wEnemyStickyWebSource
	jr z, .got_screens
	ld hl, wPlayerScreens
	ld de, wPlayerStickyWebSource
.got_screens
	bit SCREENS_STICKY_WEB, [hl]
	jr nz, .failed
	set SCREENS_STICKY_WEB, [hl]
	call .record_source
	callfar AnimateCurrentMove
	ld hl, BattleText_StickyWebSpread
	jp StdBattleTextbox
.spider_web
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemySpiderWeb
	ld de, wEnemySpiderWebSource
	jr z, .got_spider_side
	ld hl, wPlayerSpiderWeb
	ld de, wPlayerSpiderWebSource
.got_spider_side
	ld a, [hl]
	and a
	jr nz, .failed
	ld [hl], 1
	call .record_source
	callfar AnimateCurrentMove
	ld hl, BattleText_SpiderWebSpread
	jp StdBattleTextbox
.record_source
	ldh a, [hBattleTurn]
	and a
	ld a, [wCurBattleMon]
	jr z, .got_source
	ld a, [wCurOTMon]
.got_source
	inc a
	ld [de], a
	ret
.failed
	callfar AnimateFailedMove
	ld hl, ButItFailedText
	jp StdBattleTextbox

StickyWebEntry:
; The web lowers the Speed of a grounded mon switching in (the turn holder).
	ld hl, wPlayerScreens
	ldh a, [hBattleTurn]
	and a
	jr z, .got_side
	ld hl, wEnemyScreens
.got_side
	bit SCREENS_STICKY_WEB, [hl]
	ret z
	farcall UserHasFainted
	ret z
	call .check_ungrounded
	ret c
	ld hl, BattleText_CaughtInStickyWeb
	call StdBattleTextbox
	ld hl, wPlayerStickyWebSource
	ldh a, [hBattleTurn]
	and a
	jr z, .got_source
	ld hl, wEnemyStickyWebSource
.got_source
	ld a, [hl]
	jp WebEntryLowerSpeed

.check_ungrounded
; Carry if not grounded. Magic Guard only prevents damage, so it doesn't
; matter here.
	ld hl, wBattleMonType
	ldh a, [hBattleTurn]
	and a
	jr z, .got_types
	ld hl, wEnemyMonType
.got_types
	ld a, [hli]
	cp FLYING
	jr z, .ungrounded
	ld a, [hl]
	cp FLYING
	jr z, .ungrounded
	farcall GetTrueUserAbility_b
	ld a, b
	cp LEVITATE
	jr z, .ungrounded
	callfar GetUserItem
	ld a, b
	cp HELD_AIR_BALLOON
	jr z, .ungrounded
	and a
	ret
.ungrounded
	scf
	ret

WebEntryLowerSpeed:
; a = setter's party slot + 1 (zero means unknown, e.g. a debug fixture).
	and a
	jr nz, .known_source
	dec a ; $ff: setter unknown, so don't reflect
.known_source
	farcall_a DB_FaceWebSetter
	ld [wEntryWebStatDrop], a
	; Don't inherit or leave behind a move's miss state.
	ld a, [wAttackMissed]
	push af
	ld a, [wEffectFailed]
	push af
	ld a, [wFailedMessage]
	push af
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ld [wFailedMessage], a
	; The stat code targets the opponent, so flip the turn. The ability wrapper
	; skips the AI miss roll and runs the reactions.
	call SwitchTurnForOppText
	ld b, SPEED
	farcall AbilityLowerOppStat
	call SwitchTurnForOppText
	xor a
	ld [wEntryWebStatDrop], a
	pop af
	ld [wFailedMessage], a
	pop af
	ld [wEffectFailed], a
	pop af
	ld [wAttackMissed], a
	ret

SpiderWebEntry:
; Independent from Sticky Web: one Speed stage and regular poison only.
	ld hl, wPlayerSpiderWeb
	ldh a, [hBattleTurn]
	and a
	jr z, .got_side
	ld hl, wEnemySpiderWeb
.got_side
	ld a, [hl]
	and a
	ret z
	farcall UserHasFainted
	ret z
	call StickyWebEntry.check_ungrounded
	ret c
	ld hl, BattleText_CaughtInSpiderWeb
	call StdBattleTextbox
	ld hl, wPlayerSpiderWebSource
	ldh a, [hBattleTurn]
	and a
	jr z, .got_source
	ld hl, wEnemySpiderWebSource
.got_source
	ld a, [hl]
	call WebEntryLowerSpeed
	; A blocked/reversed Speed drop does not prevent the poison component.
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and a
	ret nz
	ld hl, wBattleMonType
	ldh a, [hBattleTurn]
	and a
	jr z, .got_types
	ld hl, wEnemyMonType
.got_types
	ld a, [hli]
	cp POISON
	ret z
	cp STEEL
	ret z
	ld a, [hl]
	cp POISON
	ret z
	cp STEEL
	ret z
	; This is field poison: no Corrosion, Mold Breaker, Safeguard,
	; Substitute, Shield Dust or Synchronize. Gas still suppresses immunity.
	farcall GetUserPoisonGuard_b
	ld a, b
	cp IMMUNITY
	ret z
	cp PASTEL_VEIL
	ret z
	cp LEAF_GUARD
	jr nz, .poison
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	ret z
.poison
	call ToxicClearUser_Core
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVarAddr
	res SUBSTATUS_TOXIC, [hl]
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	set PSN, [hl]
	call UpdateUserInParty
	call ToxicSpikesPoison.poison_anim
	call RefreshBattleHuds
	ld hl, UserWasPoisonedText
	call StdBattleTextbox
	jp ToxicSpikesPoison.held_cure

SpikesLayerDamage_Core:
; bc = Spikes damage: 1/8, 1/6 or 1/4 of max HP for 1 to 3 layers.
	ld hl, wPlayerSpikesLayers
	ldh a, [hBattleTurn]
	and a
	jr z, .got_layers
	ld hl, wEnemySpikesLayers
.got_layers
	ld a, [hl]
	cp 2
	jr c, .one_layer
	jr z, .two_layers
	farcall GetQuarterMaxHP
	ret
.one_layer
	farcall GetEighthMaxHP
	ret
.two_layers
	; 1/6 = (max HP / 2) / 3
	farcall GetHalfMaxHP
	ld h, b
	ld l, c
	ld bc, 0
.div3
	ld a, h
	and a
	jr nz, .big
	ld a, l
	cp 3
	jr c, .done_div
.big
	ld de, 3
	ld a, l
	sub e
	ld l, a
	ld a, h
	sbc d
	ld h, a
	inc bc
	jr .div3
.done_div
	ld a, b
	or c
	ret nz
	inc c ; minimum 1
	ret

HandleWishBoth_Core::
; Handle both sides' Wish. Fainted mons aren't healed.
	ldh a, [hBattleTurn]
	push af
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .enemy_first
	call .wish_player
	call .wish_enemy
	jr .done
.enemy_first
	call .wish_enemy
	call .wish_player
.done
	pop af
	ldh [hBattleTurn], a
	ret
.wish_player
	ld hl, wPlayerWishCount
	ld a, [hl]
	and a
	ret z
	dec [hl]
	ret nz
	ld a, [wBattleMonHP]
	ld b, a
	ld a, [wBattleMonHP + 1]
	or b
	ret z ; an expired Wish cannot revive a fainted active mon
	; heal the player's active slot by the stored amount
	; (RestoreHP heals the PLAYER when hBattleTurn is nonzero)
	ld a, 1
	ldh [hBattleTurn], a
	ld a, [wPlayerWishHP]
	ld b, a
	ld a, [wPlayerWishHP + 1]
	ld c, a
	farcall RestoreHP
	xor a
	ldh [hBattleTurn], a
	ld hl, BattleText_WishCameTrue
	jp StdBattleTextbox

.wish_enemy
	ld hl, wEnemyWishCount
	ld a, [hl]
	and a
	ret z
	dec [hl]
	ret nz
	ld a, [wEnemyMonHP]
	ld b, a
	ld a, [wEnemyMonHP + 1]
	or b
	ret z
	xor a
	ldh [hBattleTurn], a
	ld a, [wEnemyWishHP]
	ld b, a
	ld a, [wEnemyWishHP + 1]
	ld c, a
	farcall RestoreHP
	ld a, 1
	ldh [hBattleTurn], a
	ld hl, BattleText_WishCameTrue
	call StdBattleTextbox
	xor a
	ldh [hBattleTurn], a
	ret


HandleNewEndTurnEffects_Core:
; Handle both sides' Taunt and Yawn. Link battles use the same order.
	ldh a, [hBattleTurn]
	push af
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .enemy_first
	call .taunt_player
	call .taunt_enemy
	call .yawn_player
	call .yawn_enemy
	jr .done
.enemy_first
	call .taunt_enemy
	call .taunt_player
	call .yawn_enemy
	call .yawn_player
.done
	pop af
	ldh [hBattleTurn], a
	ret
.taunt_player
	ld hl, wPlayerTauntCount
	ld a, [hl]
	and a
	ret z
	dec [hl]
	ret nz
	; A fainted mon's Taunt expires silently.
	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	ret z
	xor a
	ldh [hBattleTurn], a
	ld hl, BattleText_ShookOffTheTaunt
	jp StdBattleTextbox

.taunt_enemy
	ld hl, wEnemyTauntCount
	ld a, [hl]
	and a
	ret z
	dec [hl]
	ret nz
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	ret z
	ld a, 1
	ldh [hBattleTurn], a
	ld hl, BattleText_ShookOffTheTaunt
	call StdBattleTextbox
	xor a
	ldh [hBattleTurn], a
	ret

.yawn_player
	ld hl, wPlayerYawnCount
	ld a, [hl]
	and a
	ret z
	dec [hl]
	ret nz
	; A fainted mon can't fall asleep.
	ld hl, wBattleMonHP
	ld a, [hli]
	or [hl]
	ret z
	; The sleep helpers act on the opponent, so use the enemy's turn.
	ld a, 1
	ldh [hBattleTurn], a
	call .yawn_apply
	xor a
	ldh [hBattleTurn], a
	ret

.yawn_enemy
	ld hl, wEnemyYawnCount
	ld a, [hl]
	and a
	ret z
	dec [hl]
	ret nz
	ld hl, wEnemyMonHP
	ld a, [hli]
	or [hl]
	ret z
	xor a
	ldh [hBattleTurn], a
	; fallthrough

.yawn_apply
; hBattleTurn holder = the awake side; its opponent falls asleep.
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	and a
	ret nz ; got a status in the meantime
	push hl
	; Yawn's sleep isn't reflected again or blocked by Safeguard.
	ld hl, wDisguiseBusted + 1
	set 6, [hl]
	farcall AbilityPreventsSleepResidual
	ld hl, wDisguiseBusted + 1
	res 6, [hl]
	pop hl
	ret c
.sleep_roll
	; 1-3 turns, rolled like the sleep move effect
	call BattleRandom
	swap a
	and %11
	jr z, .sleep_roll
	inc a ; 2-4: see BattleCommand_SleepTarget
	ld [hl], a
	call UpdateOpponentInParty
	ld de, ANIM_SLP
	farcall AbilityStatusAnim
	call RefreshBattleHuds
	; FellAsleepText already names <TARGET>. As with SleepTarget, let
	; the target eat its Berry immediately, before Bad Dreams can act.
	ld hl, FellAsleepText
	call StdBattleTextbox
	farcall UseHeldStatusHealingItem
	ret

CheckTauntTormentCantMove_Core:
; Turn holder = the acting mon. Carry and hl = text if Taunt or Torment
; forbids its move. Struggle is always allowed.
	ld hl, wCurPlayerMove
	ldh a, [hBattleTurn]
	and a
	jr z, .got_move
	ld hl, wCurEnemyMove
.got_move
	ld a, [hl]
	ld b, a
	push bc
	ld hl, STRUGGLE
	call GetMoveIDFromIndex
	pop bc
	cp b
	jr z, .allowed
	; Taunt: no status moves
	ld hl, wPlayerTauntCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_taunt
	ld hl, wEnemyTauntCount
.got_taunt
	ld a, [hl]
	and a
	jr z, .no_taunt
	push bc
	ld l, b
	ld a, MOVE_CATEGORY
	call GetMoveAttribute
	pop bc
	cp CATEGORIZE_STATUS
	jr z, .taunt_blocked
.no_taunt
	; Torment: not the same move twice in a row
	ld a, BATTLE_VARS_SUBSTATUS2
	call GetBattleVar
	bit SUBSTATUS_TORMENTED, a
	jr z, .allowed
	ld a, BATTLE_VARS_LAST_MOVE
	call GetBattleVar
	and a
	jr z, .allowed
	cp b
	jr nz, .allowed
	; Continuing a locked move isn't a new use.
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVar
	and 1 << SUBSTATUS_CHARGED | 1 << SUBSTATUS_RAMPAGE | 1 << SUBSTATUS_BIDE
	jr nz, .allowed
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVar
	bit SUBSTATUS_ROLLOUT, a
	jr nz, .allowed
	ld hl, BattleText_MoveCantBeUsedTwice
	scf
	ret
.taunt_blocked
	ld hl, BattleText_CantUseAfterTaunt
	scf
	ret
.allowed
	and a
	ret

BattleElectroBallPower_Core:
; Power tiers use floor(user effective Speed / target effective Speed).
; Preserve b, c and e for the damage formula.
	push bc
	push de
	callfar GetBattleEffectiveSpeeds ; hl = player, de = enemy
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy_user
	ld b, d
	ld c, e
	jr .divide
.enemy_user
	ld b, h
	ld c, l
	ld h, d
	ld l, e
.divide
	ld e, 0
.loop
	ld a, h
	cp b
	jr c, .power
	jr nz, .subtract
	ld a, l
	cp c
	jr c, .power
.subtract
	ld a, l
	sub c
	ld l, a
	ld a, h
	sbc b
	ld h, a
	inc e
	ld a, e
	cp 4
	jr c, .loop
.power
	ld d, 0
	ld hl, .powers
	add hl, de
	ld a, [hl]
	pop de
	ld d, a
	pop bc
	ret
.powers
	db 40, 60, 80, 120, 150

BattleClearSmogReset_Core:
	ld a, [wAttackMissed]
	and a
	ret nz
	ld a, [wHitSubstitute]
	and a
	ret nz
	; Runs before checkfaint, so check if the target was knocked out.
	ld hl, wEnemyMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_target_hp
	ld hl, wBattleMonHP
.got_target_hp
	ld a, [hli]
	or [hl]
	ret z
	ldh a, [hBattleTurn]
	push af
	and a
	ld a, 7 ; neutral
	jr nz, .player
	ld hl, wEnemyStatLevels
	ld bc, wPlayerStatLevelsEnd - wPlayerStatLevels
	call ByteFill
	call SetEnemyTurn
	farcall CalcEnemyStats
	jr .done
.player
	ld hl, wPlayerStatLevels
	ld bc, wPlayerStatLevelsEnd - wPlayerStatLevels
	call ByteFill
	call SetPlayerTurn
	farcall CalcPlayerStats
.done
	pop af
	ldh [hBattleTurn], a
	ld hl, FoeStatChangesResetText
	jp StdBattleTextbox

BattleJawLock_Core:
; Jaw Lock: neither battler can leave while the other stays. Ghosts are
; immune.
	ld a, [wAttackMissed]
	and a
	ret nz
	ld a, [wHitSubstitute]
	and a
	ret nz
	; A fainted target (or user) has nothing to trap.
	ld hl, wEnemyMonHP
	ld de, wBattleMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_hp
	ld hl, wBattleMonHP
	ld de, wEnemyMonHP
.got_hp
	ld a, [hli]
	or [hl]
	ret z
	ld a, [de]
	inc de
	ld b, a
	ld a, [de]
	or b
	ret z

; Trap the target: set the user's flag.
	call .TargetIsGhost
	jr z, .trap_user
	farcall DB_TrapOpponent
	jr c, .trap_user
	ld hl, JawLockTargetTrappedText
	call StdBattleTextbox

.trap_user
; Trap the user: set the target's flag.
	call .UserIsGhost
	ret z
	farcall SwitchTurn
	farcall DB_TrapOpponent
	farcall SwitchTurn ; (preserves the flags)
	ret c
	ld hl, JawLockUserTrappedText
	jp StdBattleTextbox

.TargetIsGhost:
; z if the target is part Ghost.
	ld hl, wEnemyMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .check_types
	ld hl, wBattleMonType1
	jr .check_types

.UserIsGhost:
; z if the user is part Ghost.
	ld hl, wBattleMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .check_types
	ld hl, wEnemyMonType1
.check_types
	ld a, [hli]
	cp GHOST
	ret z
	ld a, [hl]
	cp GHOST
	ret
