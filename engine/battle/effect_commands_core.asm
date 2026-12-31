; Effect Commands overflow (Battle Effect Overflow bank) — keeps Effect Commands bank under its limit.

INCLUDE "engine/battle/move_effects/magnitude.asm"

BattlePressureCost_Core::
; Return the extra PP cost in a, counting each targeted foe once.
	push bc
	push de
	call .count
	pop de
	pop bc
	ret
.count
	ld a, [wDoubleBattle]
	and a
	jr z, .single
	ld a, [wDBMirror]
	and a
	jr nz, .none
	ld a, [wDBSpread]
	and a
	jr nz, .both
	; Dragon Darts aims at both foes even when both darts end up in one.
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	ld bc, DRAGON_DARTS
	farcall_a CompareMove
	jr z, .both
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	farcall_a DB_GetMoveTarget
	cp TARGET_FIELD
	jr z, .both
	cp TARGET_FOE_SIDE
	jr z, .hazard
	cp TARGET_ALL
	jr z, .both
	cp TARGET_ALL_OTHERS
	jr z, .both
	cp TARGET_BOTH_FOES
	jr z, .both
.single
	farcall OpponentHasPressure
	jr nz, .none
	ld a, 1
	ret
.hazard
	; The two webs are exempt, like PressureExemptEffects in singles.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_STICKY_WEB
	jr z, .none
	cp EFFECT_SPIDER_WEB
	jr z, .none
.both
	ldh a, [hBattleTurn]
	xor 1
	ld c, a
	ld b, 0
	call .check_foe
	ld a, c
	xor 2
	call .check_foe
	ld a, b
	ret
.check_foe
	farcall_a DB_EffectiveAbilityAt
	cp PRESSURE
	ret nz
	inc b
	ret
.none
	xor a
	ret

BattleCurl_Core:
	ld a, BATTLE_VARS_SUBSTATUS2
	call GetBattleVarAddr
	set SUBSTATUS_CURLED, [hl]
	ret

BattleCheckRampage_Core:
	ld de, wPlayerRolloutCount
	ldh a, [hBattleTurn]
	and a
	jr z, .player
	ld de, wEnemyRolloutCount
.player
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVarAddr
	bit SUBSTATUS_RAMPAGE, [hl]
	ret z
	ld a, [de]
	dec a
	ld [de], a
	jr nz, .continue_rampage

	res SUBSTATUS_RAMPAGE, [hl]
	callfar BattleCommand_SwitchTurn
	callfar SafeCheckSafeguard
	push af
	callfar BattleCommand_SwitchTurn
	pop af
	jr nz, .continue_rampage

	; Own Tempo prevents fatigue confusion (silently, like Safeguard)
	farcall GetTrueUserAbility_b
	ld a, b
	cp OWN_TEMPO
	jr z, .continue_rampage
	; so does a held Stout Charm
	farcall ModernConfuseCharmUser_Core
	jr z, .continue_rampage

	; The calls above clobber hl, so fetch it again.
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVarAddr
	set SUBSTATUS_CONFUSED, [hl]
	call BattleRandom
	and %00000001
	inc a
	inc a
	inc de ; ConfuseCount
	ld [de], a
.continue_rampage
	ld b, rampage_command
	callfar SkipToBattleCommand
	ret

BattleRampage_Core:
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and SLP
	ret nz

	ld de, wPlayerRolloutCount
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld de, wEnemyRolloutCount
.ok
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVarAddr
	set SUBSTATUS_RAMPAGE, [hl]
	call BattleRandom
	and %00000001
	inc a
	ld [de], a
	ld a, 1
	ld [wSomeoneIsRampaging], a
	ret

BattleRechargeNextTurn_Core:
	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVarAddr
	set SUBSTATUS_RECHARGE, [hl]
	ret

BattleSkipSunCharge_Core:
	farcall GetUserMoveWeather_b
	ld a, b
	cp WEATHER_SUN
	ret nz
	ld b, charge_command
	callfar SkipToBattleCommand
	ret

BattleUserHasLoadedDice_Core:
; Return z if the user holds Loaded Dice.
	push bc
	callfar GetUserItem
	ld a, b
	pop bc
	cp HELD_LOADED_DICE
	ret

BattleCheckHitLoadedDiceTripleKick_Core:
; Return z if Triple Kick/Axel hit 2+ with Loaded Dice or Skill Link.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_TRIPLE_KICK
	ret nz
	ld a, [wKickCounter]
	and a
	jr z, .first_kick
	push bc
	farcall GetTrueUserAbility_b
	ld a, b
	pop bc
	cp SKILL_LINK
	ret z
	jp BattleUserHasLoadedDice_Core
.first_kick
	or 1
	ret

BattleMultiHitRoll_Core:
; Leave the final endloop count in wPredefTemp, as a is clobbered on return
; and wPredefTemp + 1 by BattleRandom. Preserve bc for EndLoop.
; Skill Link always hits 5 times.
	push bc
	farcall GetTrueUserAbility_b
	ld a, b
	pop bc
	cp SKILL_LINK
	ld a, 4 ; loop count 4 (5 hits total)
	jr z, .store
	call BattleUserHasLoadedDice_Core
	jr z, .loaded_dice
	call BattleRandom
	and $3
	cp 2
	jr c, .got_roll
	call BattleRandom
	and $3
.got_roll
	inc a ; loop count 1-4 (2-5 hits total)
	jr .store

.loaded_dice
	call BattleRandom
	and 1
	add 3 ; loop count 3-4 (4-5 hits total)
.store
	ld [wPredefTemp], a
	ret



; ==== Effects of added moves ====

BattleBanefulBunker_Core:
; Protect variant: also poisons attackers that make contact.
	farcall ClearUserKingsShield
	callfar ProtectChance
	ret c

	; mark this side's protect as a Baneful Bunker
	ld hl, wBunkerFlags
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy
	set 0, [hl]
	jr .protect
.enemy
	set 1, [hl]
.protect
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	set SUBSTATUS_PROTECT, [hl]

	callfar AnimateCurrentMove

	ld hl, ProtectedItselfText
	jp StdBattleTextbox

BanefulBunkerPunish_Core:
; The user's contact move was just blocked. Poison it if by Baneful Bunker.
	ld hl, wBunkerFlags
	ldh a, [hBattleTurn]
	and a
	jr z, .attacker_is_player
	bit 0, [hl] ; defender is the player
	ret z
	jr .bunkered
.attacker_is_player
	bit 1, [hl] ; defender is the enemy
	ret z
.bunkered
	farcall CheckContactMove
	ret nc

	; the victim here is the ATTACKER (the current turn holder)
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	ld a, [hl]
	and a
	ret nz ; already has a status

	ld de, wBattleMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .got_types
	ld de, wEnemyMonType1
.got_types
	ld a, [de]
	cp POISON
	jr z, .immune_type
	cp STEEL
	jr z, .immune_type
	inc de
	ld a, [de]
	cp POISON
	jr z, .immune_type
	cp STEEL
	jr nz, .ability_check
.immune_type
	; The Bunker user's Corrosion applies.
	push hl
	push de
	farcall GetOpponentAbility_b
	ld a, b
	pop de
	pop hl
	cp CORROSION
	ret nz

.ability_check
	push hl
	farcall GetUserPoisonGuard_b
	pop hl
	ld a, b
	cp IMMUNITY
	ret z
	cp PASTEL_VEIL
	ret z
	cp LEAF_GUARD
	jr nz, .ability_allows
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	ret z
.ability_allows

	; the attacker's own Safeguard protects it
	push hl
	ld hl, wPlayerScreens
	ldh a, [hBattleTurn]
	and a
	jr z, .got_safeguard
	ld hl, wEnemyScreens
.got_safeguard
	bit SCREENS_SAFEGUARD, [hl]
	pop hl
	ret nz

	set PSN, [hl]
	call UpdateUserInParty
	ld de, ANIM_PSN
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	xor a
	ld [wNumHits], a
	farcall PlayBattleAnim
	call RefreshBattleHuds
	ld hl, UserWasPoisonedText
	call StdBattleTextbox
	; Switch to the Bunker user's side for the item and ability reactions.
	farcall SwitchTurn
	farcall RunSynchronizePsn
	farcall UseHeldStatusHealingItem
	farcall SwitchTurn
	ret

BattleDireClaw_Core:
; 50% chance (the move's effect chance) of poison, paralysis or sleep.
	; Octazooka's DEFENSE + SPCL.DEF drop shares this command
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_DEF_SPDEF_DOWN_HIT
	jr nz, .dire_claw
	farcall BattleDefSpDefDownHit_Core
	ret
.dire_claw
	callfar BattleCommand_EffectChance
	ld a, [wEffectFailed]
	and a
	ret nz
.roll
	call BattleRandom
	swap a
	and %11
	jr z, .roll
	dec a
	jr z, .paralyze
	dec a
	jr z, .poison
	; sleep, applied silently on failure (unlike the sleeptarget command)
	ld a, [wAttackMissed]
	and a
	ret nz
	callfar CheckSubstituteOpp
	ret nz
	callfar SafeCheckSafeguard
	ret nz
	farcall AbilityPreventsSleep
	ret c
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	ld a, [hl]
	and a
	ret nz
.sleep_roll
	call BattleRandom
	swap a
	and %11
	jr z, .sleep_roll
	inc a ; 2-4 counter gives 1-3 sleeping turns (as SleepTarget)
	ld [hl], a
	call UpdateOpponentInParty
	ld de, ANIM_SLP
	farcall AbilityStatusAnim
	call RefreshBattleHuds
	ld hl, FellAsleepText
	call StdBattleTextbox
	farcall UseHeldStatusHealingItem
	ret

.paralyze
	callfar BattleCommand_ParalyzeTarget
	ret

.poison
	callfar BattleCommand_PoisonTarget
	ret

SetStealthRockSide:
; hl = the side's screens byte for the CURRENT TARGET
	ld hl, wEnemyScreens
	ldh a, [hBattleTurn]
	and a
	ret z
	ld hl, wPlayerScreens
	ret

BattleStealthRock_Core:
; Scatter pointed stones on the target's side. Fails if already set.
	call SetStealthRockSide
	bit SCREENS_STEALTH_ROCK, [hl]
	jr nz, .failed
	set SCREENS_STEALTH_ROCK, [hl]
	callfar AnimateCurrentMove
	ld hl, StealthRockText
	jp StdBattleTextbox
.failed
	callfar FailMove
	ret

BattleStealthRockHit_Core:
; Stone Axe sets rocks after a hit, even through a Substitute. Sheer Force
; removes this.
	farcall GetTrueUserAbility_b
	ld a, b
	cp SHEER_FORCE
	jr nz, .apply
	farcall CurrentMoveHasSheerForceEffect
	ret c
.apply
	; Not if Life Orb or contact damage knocked out the user.
	farcall UserHasFainted
	ret z
	ld a, [wAttackMissed]
	and a
	ret nz
	ld a, [wDBMirror]
	and a
	jr nz, .hit_partner
	call SetStealthRockSide
	bit SCREENS_STEALTH_ROCK, [hl]
	ret nz
	set SCREENS_STEALTH_ROCK, [hl]
	jr .text
.hit_partner
	; doubles: the stones surround the foes, whoever was hit
	farcall DB_ReadFoeScreens
	bit SCREENS_STEALTH_ROCK, b
	ret nz
	set SCREENS_STEALTH_ROCK, b
	farcall DB_WriteFoeScreens
.text
	ld hl, StealthRockText
	jp StdBattleTextbox

StealthRockEntryDamage:
; Stealth Rock damage to the mon switching in (the turn holder).
	ld hl, wPlayerScreens
	ldh a, [hBattleTurn]
	and a
	jr z, .got_side
	ld hl, wEnemyScreens
.got_side
	bit SCREENS_STEALTH_ROCK, [hl]
	ret z

	; Toxic Spikes still run after this returns.
	call UserHasMagicGuard_Core
	ret z

	; damage = 1/8 max HP scaled by ROCK's effectiveness on the victim
	ld hl, wBattleMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .got_types
	ld hl, wEnemyMonType1
.got_types
	; callfar clobbers a and hl, so use the entry that takes b.
	ld b, ROCK
	ld a, BANK(CheckTypeMatchupFar)
	ld de, CheckTypeMatchupFar
	call FarCall_de

	; Scale max HP once, as rounding an eighth first loses damage.
	callfar GetMaxHP
	ld a, [wTypeMatchup]
	cp 40
	jr z, .half
	cp 20
	jr z, .quarter
	cp 10
	jr z, .eighth
	cp 5
	jr z, .sixteenth
	srl b
	rr c
.sixteenth
	srl b
	rr c
.eighth
	srl b
	rr c
.quarter
	srl b
	rr c
.half
	srl b
	rr c
	ld a, b
	or c
	jr nz, .apply
	inc c
.apply
	push bc
	ld hl, StealthRockHurtText
	call StdBattleTextbox
	pop bc
	callfar SubtractHPFromTarget
	jp RefreshBattleHuds

BattleDefog_Core:
; Blow away hazards on both sides and screens on the target's side.
	ld a, [wAttackMissed]
	and a
	ret nz
	ld e, 0 ; "cleared anything" flag

	ld hl, wPlayerScreens
	call .clear_hazards
	ld hl, wEnemyScreens
	call .clear_hazards
	; Spider Web has its own hazard bytes because Screens has no free bit.
	ld a, [wPlayerSpiderWeb]
	ld hl, wEnemySpiderWeb
	or [hl]
	jr z, .no_spider_web
	ld e, 1
	xor a
	ld [hl], a
	ld [wPlayerSpiderWeb], a
.no_spider_web

	ld hl, wEnemyScreens
	ld bc, wEnemyLightScreenCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_screens
	ld hl, wPlayerScreens
	ld bc, wPlayerLightScreenCount
.got_screens
	ld a, [hl]
	and 1 << SCREENS_LIGHT_SCREEN | 1 << SCREENS_REFLECT
	jr z, .no_screens
	ld e, 1
	ld a, [hl]
	and (1 << SCREENS_LIGHT_SCREEN | 1 << SCREENS_REFLECT) ^ $ff
	ld [hl], a
	xor a
	ld [bc], a ; light screen count
	inc bc
	ld [bc], a ; reflect count
.no_screens
	ld a, e
	and a
	ret z
	ld hl, DefogClearedText
	jp StdBattleTextbox

.clear_hazards
	ld a, [hl]
	ld d, a
	and SCREENS_HAZARDS_MASK ; spikes, toxic spikes, stealth rock, sticky web
	ret z
	ld e, 1
	ld a, d
	and SCREENS_HAZARDS_MASK ^ $ff
	ld [hl], a
	; both sides' hazards are being cleared; drop the spikes layer counts
	xor a
	ld [wPlayerSpikesLayers], a
	ld [wEnemySpikesLayers], a
	ret

BattleGlaiveRush_Core:
; Glaive Rush: until its next turn, the user can't avoid attacks and takes
; double damage.
	ld a, [wAttackMissed]
	and a
	ret nz
	ld hl, wPlayerGlaiveRush
	ldh a, [hBattleTurn]
	and a
	jr z, .got_flag
	inc hl ; wEnemyGlaiveRush
.got_flag
	ld [hl], 1
	ret

ApplyBaseDamageModifiers_Core:
	ld a, [wIsConfusionDamage]
	and a
	ret nz
	; Spread rounding precedes weather, critical hits, STAB and type.
	ld a, [wDBSpread]
	cp DB_SPREAD_NORMAL ; split darts are individual full-power hits
	jr nz, .glaive_rush
	farcall DB_ApplySpreadReduction
.glaive_rush
	; Double the computed damage if the defender is in Glaive Rush recoil.
	ldh a, [hBattleTurn]
	and a
	jr z, .player_attacking
	ld a, [wPlayerGlaiveRush]
	jr .check
.player_attacking
	ld a, [wEnemyGlaiveRush]
.check
	and a
	ret z
	jp DoubleDamage_Core

BattleFickleBeam_Core:
; 30% chance for double power, unless the move missed.
	ld a, [wAttackMissed]
	and a
	ret nz
	call BattleRandom
	cp 30 percent
	ret nc
	call DoubleDamage_Core
	ld hl, FickleBeamAllOutText
	jp StdBattleTextbox

BattleRageFistPower_Core:
; d = move power. Add 50 per hit the user has taken (capped at 250).
	ldh a, [hBattleTurn]
	and a
	jr z, .player
	ld a, [wEnemyRageFistHits]
	jr .got_hits
.player
	ld a, [wPlayerRageFistHits]
.got_hits
	cp 5
	jr c, .capped
	ld a, 4
.capped
	and a
	ret z
.loop
	push af
	ld a, d
	add 50
	ld d, a
	pop af
	dec a
	jr nz, .loop
	ret

BattleShellSideArm_Core:
; Physical if Atk * target SpDef > SpAtk * target Def, else special.
; Compares exact products of the stage-modified stats.
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy_user
	ld a, [wBattleMonAttack]
	ld [wBuffer1], a
	ld a, [wBattleMonAttack + 1]
	ld [wBuffer2], a
	ld a, [wBattleMonSpclAtk]
	ld [wBuffer3], a
	ld a, [wBattleMonSpclAtk + 1]
	ld [wBuffer4], a
	ld a, [wEnemyMonDefense]
	ld [wBuffer5], a
	ld a, [wEnemyMonDefense + 1]
	ld [wBuffer6], a
	ld a, [wEnemyMonSpclDef]
	ld [wCurDamage], a
	ld a, [wEnemyMonSpclDef + 1]
	ld [wCurDamage + 1], a
	jr .products
.enemy_user
	ld a, [wEnemyMonAttack]
	ld [wBuffer1], a
	ld a, [wEnemyMonAttack + 1]
	ld [wBuffer2], a
	ld a, [wEnemyMonSpclAtk]
	ld [wBuffer3], a
	ld a, [wEnemyMonSpclAtk + 1]
	ld [wBuffer4], a
	ld a, [wBattleMonDefense]
	ld [wBuffer5], a
	ld a, [wBattleMonDefense + 1]
	ld [wBuffer6], a
	ld a, [wBattleMonSpclDef]
	ld [wCurDamage], a
	ld a, [wBattleMonSpclDef + 1]
	ld [wCurDamage + 1], a

.products
	ld a, [wBuffer1]
	ld b, a
	ld a, [wBuffer2]
	ld c, a
	ld a, [wCurDamage]
	ld d, a
	ld a, [wCurDamage + 1]
	ld e, a
	call .MultiplyStats ; Atk * target SpDef
	ldh a, [hProduct]
	ld b, a
	ldh a, [hProduct + 1]
	ld c, a
	push bc
	ldh a, [hProduct + 2]
	ld b, a
	ldh a, [hProduct + 3]
	ld c, a
	push bc

	ld a, [wBuffer3]
	ld b, a
	ld a, [wBuffer4]
	ld c, a
	ld a, [wBuffer5]
	ld d, a
	ld a, [wBuffer6]
	ld e, a
	call .MultiplyStats ; SpAtk * target Def
	pop de
	pop bc
	; Subtract the physical product from the special product. A borrow
	; means physical is strictly larger; equality stays special.
	ldh a, [hProduct + 3]
	sub e
	ldh a, [hProduct + 2]
	sbc d
	ldh a, [hProduct + 1]
	sbc c
	ldh a, [hProduct]
	sbc b
	jr nc, .special
.physical
	ld b, CATEGORIZE_PHYSICAL
	jr .store
.special
	ld b, CATEGORIZE_SPECIAL
.store
	ld hl, wPlayerMoveStructCategory
	ldh a, [hBattleTurn]
	and a
	jr z, .store_it
	ld hl, wEnemyMoveStructCategory
.store_it
	ld [hl], b
	; wCurDamage was used as scratch; damagestats resets it
	xor a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ret

.MultiplyStats:
; hProduct = bc * de (32-bit)
	xor a
	ldh [hMathBuffer], a
	ldh [hMathBuffer + 1], a
	ldh [hProduct], a
	ldh [hProduct + 1], a
	ldh [hProduct + 2], a
	ldh [hProduct + 3], a
	ld a, d
	ldh [hMathBuffer + 2], a
	ld a, e
	ldh [hMathBuffer + 3], a
	ld d, 16
.multiply_loop
	srl b
	rr c
	jr nc, .shift_product
	ldh a, [hMathBuffer + 3]
	ld e, a
	ldh a, [hProduct + 3]
	add e
	ldh [hProduct + 3], a
	ldh a, [hMathBuffer + 2]
	ld e, a
	ldh a, [hProduct + 2]
	adc e
	ldh [hProduct + 2], a
	ldh a, [hMathBuffer + 1]
	ld e, a
	ldh a, [hProduct + 1]
	adc e
	ldh [hProduct + 1], a
	ldh a, [hMathBuffer]
	ld e, a
	ldh a, [hProduct]
	adc e
	ldh [hProduct], a
.shift_product
	ld hl, hMathBuffer + 3
	sla [hl]
	dec hl
	rl [hl]
	dec hl
	rl [hl]
	dec hl
	rl [hl]
	dec d
	jr nz, .multiply_loop
	ret

BattleEerieSpell_Core:
; Sap 3 PP from the target's last used move (silent when impossible).
	ld a, [wAttackMissed]
	and a
	ret nz
	; Check secondary-effect immunities without a Substitute check.
	; Eerie Spell is a sound move and its PP drain is guaranteed.
	ld b, $ff
	farcall AbilityEffectChanceMods
	ret c
	ld hl, wEnemyMonMoves
	ldh a, [hBattleTurn]
	and a
	jr z, .got_moves
	ld hl, wBattleMonMoves
.got_moves
	ld a, BATTLE_VARS_LAST_COUNTER_MOVE_OPP
	call GetBattleVar
	and a
	ret z
	ld b, a
	push bc
	push hl
	ld bc, STRUGGLE
	farcall_a CompareMove
	pop hl
	pop bc
	ret z
	ld c, -1
.loop
	inc c
	ld a, c
	cp NUM_MOVES
	ret nc ; the move is gone
	ld a, [hli]
	cp b
	jr nz, .loop
	ld [wNamedObjectIndexBuffer], a
	dec hl
	ld b, 0
	push bc
	ld c, wBattleMonPP - wBattleMonMoves
	add hl, bc
	pop bc
	ld a, [hl]
	and PP_MASK
	ret z
	push bc
	call GetMoveName
	ld b, 3 ; always saps 3 PP
	ld a, [hl]
	and PP_MASK
	cp b
	jr nc, .deplete_pp
	ld b, a
.deplete_pp
	ld a, [hl]
	sub b
	ld [hl], a
	push af
	ld a, MON_PP
	call OpponentPartyAttr
	ld d, b
	pop af
	pop bc
	add hl, bc
	ld e, a
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVar
	bit SUBSTATUS_TRANSFORMED, a
	jr nz, .transformed
	ldh a, [hBattleTurn]
	and a
	jr nz, .not_wildmon
	ld a, [wBattleMode]
	dec a
	jr nz, .not_wildmon
	ld hl, wWildMonPP
	add hl, bc
.not_wildmon
	ld [hl], e
.transformed
	ld a, d
	ld [wDeciramBuffer], a
	ld hl, SpiteEffectText
	jp StdBattleTextbox

BattleTrapTarget_Core:
; traptarget
	ld a, [wAttackMissed]
	and a
	ret nz
	ld hl, wEnemyWrapCount
	ld de, wEnemyTrappingMove
	ldh a, [hBattleTurn]
	and a
	jr z, .got_trap
	ld hl, wPlayerWrapCount
	ld de, wPlayerTrappingMove

.got_trap
	ld a, [hl]
	and a
	ret nz
	; Infiltrator's binding hit reaches the holder through its Substitute.
	push hl
	push de
	farcall CheckSubstituteOpp
	pop de
	pop hl
	ret nz
	call BattleRandom
	; Lasts 4-5 turns. The first end-of-turn tick comes before any damage.
	and 1
	add 5
	ld [hl], a
	farcall DB_NoteWrapSrc ; doubles: binding lasts while its source stays
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld [de], a
	call GetMoveIndexFromID
	ld b, h
	ld c, l
	ld hl, .Traps

.find_trap_text
	ld a, [hli]
	cp c
	ld a, [hli]
	jr nz, .next_trap_text
	cp b
	jr z, .found_trap_text
.next_trap_text
	inc hl
	inc hl
	jr .find_trap_text

.found_trap_text
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp StdBattleTextbox

.Traps:
	dw BIND,      UsedBindText      ; 'used BIND on'
	dw WRAP,      WrappedByText     ; 'was WRAPPED by'
	dw FIRE_SPIN, FireSpinTrapText  ; 'was trapped!'
	dw CLAMP,     ClampedByText     ; 'was CLAMPED by'
	dw WHIRLPOOL, WhirlpoolTrapText ; 'was trapped!'

BattleScaleShotKO_Core:
; Scale Shot still changes the user's stats when it KOs the target.
	callfar BattleCommand_SaveMiss
	callfar BattleCommand_SwitchTurn
	callfar BattleCommand_DefenseDown
	callfar BattleCommand_SwitchTurn
	callfar BattleCommand_SwitchTurn
	callfar BattleCommand_StatDownMessage
	callfar BattleCommand_SwitchTurn
	callfar BattleCommand_ResetMiss
	callfar BattleCommand_SpeedUp
	callfar BattleCommand_StatUpMessage
	callfar BattleCommand_RestoreMiss
	ret

BattleSuckerPunch_CheckCore:
; Carry if the target already acted, is recharging, or chose a status move.
	ld a, [wEnemyGoesFirst] ; 0 if the player went first
	ld b, a
	ldh a, [hBattleTurn]    ; 0 if it's the player's turn
	xor b
	jr nz, .fail            ; target went first
	ld a, BATTLE_VARS_SUBSTATUS4_OPP
	call GetBattleVar
	bit SUBSTATUS_RECHARGE, a
	jr nz, .fail
	ld a, [wCurEnemyMove]
	ld b, a
	ldh a, [hBattleTurn]
	and a
	jr z, .got_move
	ld a, [wCurPlayerMove]
	ld b, a
.got_move
	ld a, b
	and a
	jr z, .fail
	ld l, a
	ld a, MOVE_CATEGORY
	call GetMoveAttribute
	cp CATEGORIZE_STATUS
	jr z, .fail
	and a
	ret
.fail
	scf
	ret

BattleBrickBreak_Core:
; Break the target's screens, but only if the move connected.
	ld a, [wAttackMissed]
	and a
	ret nz
	callfar BattleCheckTypeMatchup
	ld a, [wTypeMatchup]
	and a
	ret z

	ld hl, wEnemyScreens
	ld de, wEnemyLightScreenCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_screens
	ld hl, wPlayerScreens
	ld de, wPlayerLightScreenCount
.got_screens
	ld a, [hl]
	and 1 << SCREENS_LIGHT_SCREEN | 1 << SCREENS_REFLECT
	ret z

	ld a, [hl]
	and (1 << SCREENS_LIGHT_SCREEN | 1 << SCREENS_REFLECT) ^ $ff
	ld [hl], a
	xor a
	ld [de], a ; light screen count
	inc de
	ld [de], a ; reflect count
	ld hl, BrickBreakShatterText
	jp StdBattleTextbox

BattleCheckCharge_Core:
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVarAddr
	bit SUBSTATUS_CHARGED, [hl]
	ret z ; first turn: the charge command handles Power Herb
	res SUBSTATUS_CHARGED, [hl]
	res SUBSTATUS_UNDERGROUND, [hl]
	res SUBSTATUS_FLYING, [hl]
	ld b, charge_command
	callfar SkipToBattleCommand
	ret

BattleVenoshockDouble_Core:
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and 1 << PSN
	ret z
	jr DoubleDamage_Core

BattleDoubleFlyingDamage_Core:
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	bit SUBSTATUS_FLYING, a
	ret z
	jr DoubleDamage_Core

BattleDoubleUndergroundDamage_Core:
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	bit SUBSTATUS_UNDERGROUND, a
	ret z
	jr DoubleDamage_Core

BattleDoubleMinimizeDamage_Core:
; ParalyzeHit uses this for all its moves, so check which one it is.
	farcall CurrentMoveDoublesOnMinimize_Core
	ret nc
	; fallthrough

DoubleDamage_Core:
	ld hl, wCurDamage + 1
	sla [hl]
	dec hl
	rl [hl]
	jr nc, .quit

	ld a, $ff
	ld [hli], a
	ld [hl], a
.quit
	ret

MoveHitsDefense:
; z if this special move hits Defense: Psyshock always, Kinesis if Defense is
; lower. Preserves bc, de and hl.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_PSYSTRIKE
	ret z
	cp EFFECT_KINESIS
	ret nz
	push hl
	push de
	push bc
	; the battle mon structs hold the staged stats (wEnemyStats/wPlayerStats
	; keep the unmodified ones)
	ld hl, wEnemyMonDefense
	ld de, wEnemyMonSpclDef
	ldh a, [hBattleTurn]
	and a
	jr z, .got_target
	ld hl, wBattleMonDefense
	ld de, wBattleMonSpclDef
.got_target
	; bc = SPCL.DEF; carry below if Defense < SPCL.DEF (big-endian words)
	ld a, [de]
	ld b, a
	inc de
	ld a, [de]
	ld c, a
	ld a, [hli]
	cp b
	jr nz, .compared
	ld a, [hl]
	cp c
.compared
	pop bc
	pop de
	pop hl
	jr c, .defense
	or 1 ; nz: SPCL.DEF
	ret
.defense
	xor a ; z: Defense
	ret

DefendedStatCategory:
; a = CATEGORIZE_PHYSICAL or CATEGORIZE_SPECIAL, the defense this move hits.
; Preserves bc, de and hl.
	call MoveHitsDefense
	ld a, CATEGORIZE_PHYSICAL
	ret z
	push hl
	ld hl, wPlayerMoveStructCategory
	ldh a, [hBattleTurn]
	and a
	jr z, .got_category
	ld hl, wEnemyMoveStructCategory
.got_category
	ld a, [hl]
	pop hl
	ret

HeldDefenseBoost_Core:
; bc = defending stat. Returns boosted bc when applicable.
	push hl
	push de
	push bc
	callfar GetOpponentItem
	ld a, b
	cp HELD_ASSAULT_VEST
	jr z, .assault_vest
	cp HELD_EVIOLITE
	jr z, .eviolite
	pop bc
	jr .done
.assault_vest
	call .CurrentMoveCategory
	cp CATEGORIZE_SPECIAL
	pop bc
	jr nz, .done
	call .BoostBCx1_5
	jr .done
.eviolite
	call .OpponentCanEvolve
	pop bc
	jr nc, .done
	call .BoostBCx1_5
.done
	pop de
	pop hl
	ret

.CurrentMoveCategory
	jp DefendedStatCategory


.OpponentCanEvolve
	ld a, [wEnemyMonSpecies]
	ldh [hTemp], a
	ldh a, [hBattleTurn]
	and a
	jr z, .got_species
	ld a, [wBattleMonSpecies]
	ldh [hTemp], a
.got_species
	ldh a, [hTemp]
	call GetPokemonIndexFromID
	ld b, h
	ld c, l
	ld hl, EvosAttacksPointers
	ld a, BANK(EvosAttacksPointers)
	call LoadDoubleIndirectPointer
	call GetFarByte
	and a
	ret z
	scf
	ret

.BoostBCx1_5
	ld h, b
	ld l, c
	ld d, b
	ld e, c
	srl d
	rr e
	add hl, de
	jr nc, .store_boost
	ld hl, $ffff
.store_boost
	ld b, h
	ld c, l
	ret

DittoMetalPowder_Core::
; Apply Metal Powder before the stats are reduced to 8 bits.
	ld a, MON_SPECIES
	call BattlePartyAttr
	ldh a, [hBattleTurn]
	and a
	ld a, [hl]
	jr nz, .got_species
	ld a, [wTempEnemyMonSpecies]
.got_species
	push hl
	call GetPokemonIndexFromID
	ld a, l
	sub LOW(DITTO)
	if HIGH(DITTO) == 0
		or h
		pop hl
	else
		ld a, h
		pop hl
		ret nz
		if HIGH(DITTO) == 1
			dec a
		else
			cp HIGH(DITTO)
		endc
	endc
	ret nz

	push bc
	callfar GetOpponentItem
	; Read the active effect so a copied Klutz suppresses Metal Powder.
	ld a, b
	cp HELD_METAL_POWDER
	pop bc
	ret nz

	ld h, b
	ld l, c
	srl b
	rr c
	add hl, bc
	ld b, h
	ld c, l
	ld a, HIGH(MAX_STAT_VALUE)
	cp b
	jr c, .cap
	ret nz
	ld a, LOW(MAX_STAT_VALUE)
	cp c
	ret nc
.cap
	ld bc, MAX_STAT_VALUE
	ret

EndureFocusSashInEffect_Core:
; Carry if ApplyDamage should proceed to damage. b = survival message id.
	call DirectDamageDisguise_Core
	; A hit on a Substitute never triggers these.
	farcall CheckSubstituteOpp_Core
	jp nz, .no_trigger
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVar
	bit SUBSTATUS_ENDURE, a
	jr z, .sturdy
	farcall BattleCommand_FalseSwipe
	ld b, 0
	jp nc, .go_damage
	ld b, 1
	jp .go_damage
.sturdy
	; Sturdy (Gen 5): survives any hit taken at full HP
	farcall GetOppIgnorableAbility_b
	ld a, b
	cp STURDY
	jr nz, .focus_sash
	call .OppAtFullHP
	jr nz, .focus_sash
	farcall BattleCommand_FalseSwipe
	ld b, 0
	jr nc, .go_damage
	; it would have been KO'd: banner + "endured the hit"
	farcall ShowEnemyAbilityBannerBrief
	ld b, 1
	jr .go_damage
.focus_sash
	callfar GetOpponentItem
	ld a, b
	cp HELD_FOCUS_SASH
	jr nz, .not_sash
	call .OppAtFullHP
	jr nz, .no_trigger
	farcall BattleCommand_FalseSwipe
	ld b, 0
	jr nc, .go_damage
	; the item is gone by the time its text is shown
	callfar GetOpponentItem
	ld a, [hl]
	ld [wNamedObjectIndexBuffer], a
	call GetItemName
	callfar ConsumeHeldItem
	ld b, 3
.go_damage
	scf
	ret
.no_trigger
	ld b, 0
	scf
	ret
.not_sash
	and a
	ret

.OppAtFullHP:
; z if the opponent has full HP
	ld de, wEnemyMonHP
	ld hl, wEnemyMonMaxHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_hp
	ld de, wBattleMonHP
	ld hl, wBattleMonMaxHP
.got_hp
	ld a, [de]
	cp [hl]
	ret nz
	inc de
	inc hl
	ld a, [de]
	cp [hl]
	ret

DirectDamageDisguise_Core::
; Fixed, counter, stored and OHKO damage can skip Disguise's normal check, so
; check it here too. Future Sight is excluded.
	ld a, [wAttackMissed]
	and a
	ret nz
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_FUTURE_SIGHT
	ret z
	ld hl, wCurDamage
	ld a, [hli]
	or [hl]
	ret z
	farcall GetOppIgnorableAbility_b
	ld a, b
	cp DISGUISE
	ret nz
	farcall DisguiseBlock
	ret

BattleStartHail_Core:
	ld a, [wBattleWeather]
	and WEATHER_TYPE_MASK
	cp WEATHER_HAIL
	jr z, .failed

	ld b, WEATHER_HAIL
	farcall SetBattleWeatherFromB
	ld b, WEATHER_HAIL
	farcall SetWeatherDurationFromUserItem
	callfar AnimateCurrentMove
	ld hl, ItStartedToHailText
	jp StdBattleTextbox

.failed
	callfar AnimateFailedMove
	ld hl, ButItFailedText
	jp StdBattleTextbox

WeatherDefenseBoost_Core:
; Raise the defending Pokémon's defense stat in bc by 50%
; if its type benefits from the current weather:
; - Ice-types against physical moves in hail
; - Rock-types against special moves in a sandstorm
; Mega Sol attackers ignore this.
	push de
	push bc
	farcall GetUserMoveWeather_b
	ld a, b
	pop bc
	cp WEATHER_HAIL
	jr z, .hail
	cp WEATHER_SANDSTORM
	jr nz, .done
; sandstorm
	lb de, CATEGORIZE_SPECIAL, ROCK
	jr .got_weather
.hail
	lb de, CATEGORIZE_PHYSICAL, ICE
.got_weather
	call DefendedStatCategory
	cp d
	jr nz, .done
	ld hl, wEnemyMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .got_types
	ld hl, wBattleMonType1
.got_types
	ld a, [hli]
	cp e
	jr z, .boost
	ld a, [hl]
	cp e
	jr nz, .done
.boost
; bc = bc * 1.5
	ld h, b
	ld l, c
	srl h
	rr l
	add hl, bc
	ld b, h
	ld c, l
.done
	pop de
	ret

FinishPursuedPivot_Core::
; After the opponent's action (including a lost turn), complete the
; pending switch unless Pursuit knocked out the departing battler.
	ld hl, wEnemyIsSwitching
	ldh a, [hBattleTurn]
	and a
	jr z, .check
	ld hl, wPlayerIsSwitching
.check
	ld a, [hl]
	cp SWITCH_PIVOT_PENDING
	ret nz
	ld [hl], 0
	ldh a, [hBattleTurn]
	push af
	xor 1
	ldh [hBattleTurn], a
	call BattleUTurn_Core.SwitchUser
	pop af
	ldh [hBattleTurn], a
	ret

BattleUTurn_Core:
	farcall ModernReactiveSwitch_Core
	ld a, b
	and a
	ret nz
	ld a, [wAttackMissed]
	and a
	ret nz
	farcall DB_PivotHook ; doubles: the switch happens after the move
	ret c

	; Let a slower Pursuit's normal turn run before switching. Calling DoTurn
	; inside a move would overwrite the script buffer.
	farcall OppHasFainted
	jr z, .SwitchUser
	ld hl, wEnemyGoesFirst
	ldh a, [hBattleTurn]
	cp [hl]
	jr nz, .SwitchUser
	and a
	ld a, [wCurEnemyMove]
	jr z, .got_move
	ld a, [wCurPlayerMove]
.got_move
	ld l, a
	ld a, MOVE_EFFECT
	call GetMoveAttribute
	cp EFFECT_PURSUIT
	jr nz, .SwitchUser
	call .CanSwitch
	ret z
	ld hl, wPlayerIsSwitching
	ldh a, [hBattleTurn]
	and a
	jr z, .defer
	ld hl, wEnemyIsSwitching
.defer
	ld [hl], SWITCH_PIVOT_PENDING
	ret

.CanSwitch
	; The user may have fainted, or have no one to switch to.
	farcall UserHasFainted
	ret z
	ldh a, [hBattleTurn]
	and a
	jr nz, .check_enemy
	callfar CheckAnyOtherAlivePartyMons
	ret
.check_enemy
	ld a, [wBattleMode]
	dec a ; WILDMON
	ret z
	callfar CheckAnyOtherAliveEnemyMons
	ret

.SwitchUser
	call .CanSwitch
	ret z
	ldh a, [hBattleTurn]
	and a
	jp nz, .enemy

	; record the outgoing mon so switch-out abilities (Regenerator/
	; Natural Cure) heal the right party slot in BattleMonEntrance
	ld a, [wCurBattleMon]
	ld [wLastPlayerMon], a

	call UpdateBattleMonInParty
	call LoadStandardMenuHeader
	farcall SetUpBattlePartyMenu_NoLoop
	farcall ForcePickSwitchMonInBattle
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
	callfar BatonPass_LinkPlayerSwitch

	farcall CheckMobileBattleError
	ret c

	; BattleMonEntrance uses wCurBattleMon, but the menu sets wCurPartyMon.
	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a

	ld hl, BattleMonEntrance
	ld a, BANK("Battle Core")
	rst FarCall
	ret

.enemy
	call UpdateEnemyMonInParty
	; switch-out abilities for the outgoing enemy mon
	farcall RunEnemySwitchOutAbilities
	callfar BatonPass_LinkEnemySwitch

	farcall CheckMobileBattleError
	ret c

	; Do a full send-out: pick a new mon, clear statuses and stages, then run
	; hazards and entry abilities.
	callfar AIPickPostKOSwitchIn
	callfar NewEnemyMonStatus
	callfar ResetEnemyStatLevels
	callfar BreakAttraction
	ld hl, EnemySwitch_SetMode
	ld a, BANK("Battle Core")
	rst FarCall
	callfar ResetBattleParticipants
	call SetEnemyTurn
	callfar SpikesDamageAndEntryAbilities
	ret

BattleParalyze_Core:
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	bit PAR, a
	jp nz, .paralyzed
	ld a, [wTypeModifier]
	and $7f
	jp z, .didnt_affect
	farcall OpponentIsElectricType
	jp z, .didnt_affect
	callfar GetOpponentItem
	ld a, b
	cp HELD_PREVENT_PARALYZE
	jr nz, .no_item_protection
	ld a, [hl]
	ld [wNamedObjectIndexBuffer], a
	call GetItemName
	callfar AnimateFailedMove
	ld hl, ProtectedByText
	jp StdBattleTextbox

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
	; ability check (Limber)
	farcall AbilityPreventsParalysis
	jp c, .failed
	ld c, 30
	call DelayFrames
	callfar AnimateCurrentMove
	ld a, $1
	ldh [hBGMapMode], a
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	set PAR, [hl]
	call UpdateOpponentInParty
	; CallBattleCore only works from the Effect Commands bank.
	farcall ApplyPrzEffectOnSpeed
	call UpdateBattleHuds
	callfar PrintParalyze
	; Synchronize passes the paralysis back.
	farcall RunSynchronizePar
	farcall UseHeldStatusHealingItem
	ret

.paralyzed
	callfar AnimateFailedMove
	ld hl, AlreadyParalyzedText
	jp StdBattleTextbox

.failed
	callfar PrintDidntAffect2
	ret

.didnt_affect
	callfar AnimateFailedMove
	callfar PrintDoesntAffect
	ret


BattleParalyzeTarget_Core:
; Includes Limber and Synchronize.
	xor a
	ld [wNumHits], a
	callfar CheckSubstituteOpp
	ret nz
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	and a
	ret nz
	ld a, [wTypeModifier]
	and $7f
	ret z
	farcall OpponentIsElectricType
	ret z
	callfar GetOpponentItem
	ld a, b
	cp HELD_PREVENT_PARALYZE
	ret z
	ld a, [wEffectFailed]
	and a
	ret nz
	callfar SafeCheckSafeguard
	ret nz
	farcall AbilityPreventsParalysis
	ret c
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	set PAR, [hl]
	call UpdateOpponentInParty
	farcall ApplyPrzEffectOnSpeed
	ld de, ANIM_PAR
	farcall AbilityStatusAnim
	call UpdateBattleHuds
	callfar PrintParalyze
	farcall RunSynchronizePar
	farcall UseHeldStatusHealingItem
	ret

HandleStatusOrbs_Core:
; Flame Orb and Toxic Orb. Self-inflicted, so Safeguard doesn't block them.
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .DoEnemyFirst
	call SetPlayerTurn
	call .do_it
	call SetEnemyTurn
	jp .do_it

.DoEnemyFirst:
	call SetEnemyTurn
	call .do_it
	call SetPlayerTurn

.do_it
	callfar GetUserItem
	ld a, b
	cp HELD_FLAME_ORB
	jr z, .flame_orb
	cp HELD_TOXIC_ORB
	jr z, .toxic_orb
	ret

.flame_orb
	call .GetHolderState
	ret c ; fainted or already statused
	; Fire-types can't be burned
	ld a, [de]
	cp FIRE
	ret z
	inc de
	ld a, [de]
	cp FIRE
	ret z
	; nor can mons whose ability prevents burns
	farcall GetTrueUserAbility_b
	ld a, b
	cp WATER_VEIL
	ret z
	cp THERMAL_EXCHANGE
	ret z
	cp LEAF_GUARD
	jr nz, .flame_allowed
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	ret z
.flame_allowed
	call .GetOrbName
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	set BRN, [hl]
	call UpdateUserInParty
	; burn halves Attack; ApplyBrnEffectOnAttack works on the
	; opponent of the turn holder, so flip perspective around it
	callfar BattleCommand_SwitchTurn
	farcall ApplyBrnEffectOnAttack
	callfar BattleCommand_SwitchTurn
	ld de, ANIM_BRN
	call .OrbAnim
	call RefreshBattleHuds
	ld hl, BattleText_BurnedByItem
	jp StdBattleTextbox

.toxic_orb
	call .GetHolderState
	ret c ; fainted or already statused
	; Poison- and Steel-types can't be poisoned
	ld a, [de]
	cp POISON
	ret z
	cp STEEL
	ret z
	inc de
	ld a, [de]
	cp POISON
	ret z
	cp STEEL
	ret z
	; nor can mons whose ability prevents poison
	farcall GetUserPoisonGuard_b
	ld a, b
	cp IMMUNITY
	ret z
	cp PASTEL_VEIL
	ret z
	cp LEAF_GUARD
	jr nz, .poison_allowed
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	ret z
.poison_allowed
	call .GetOrbName
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	set PSN, [hl]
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
	call ToxicMarkUser_Core
	call UpdateUserInParty
	ld de, ANIM_PSN
	call .OrbAnim
	call RefreshBattleHuds
	ld hl, BattleText_BadlyPoisonedByItem
	jp StdBattleTextbox

.GetHolderState
; Carry if the holder can't take the orb's status
; (fainted or already statused). Returns de = holder's types.
	ld hl, wBattleMonHP
	ld de, wBattleMonType
	ldh a, [hBattleTurn]
	and a
	jr z, .got_hp
	ld hl, wEnemyMonHP
	ld de, wEnemyMonType
.got_hp
	ld a, [hli]
	or [hl]
	jr z, .cant
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and a
	jr nz, .cant
	and a ; clear carry
	ret
.cant
	scf
	ret

.GetOrbName
	push de
	callfar GetUserItem
	ld a, [hl]
	ld [wNamedObjectIndexBuffer], a
	call GetItemName
	pop de
	ret

.OrbAnim
; de = animation. The victim is the turn holder.
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	xor a
	ld [wNumHits], a
	farcall PlayBattleAnim
	ret

CheckSpikesUngrounded_Core:
; Carry if the turn holder avoids Spikes (Flying, Levitate, Air Balloon or
; Magic Guard). Clobbers b and hl.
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
	cp MAGIC_GUARD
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

UserHasMagicGuard_Core::
; Return z if the current turn holder's effective ability is Magic Guard.
	farcall GetTrueUserAbility_b
	ld a, b
	cp MAGIC_GUARD
	ret

; ==== Stat change messages ====
; Single-stat moves print each change. Multi-stat moves use deferstatmessages
; and flushstatmessages to record changes, then show one animation and message
; for the raises and one for the drops.

StatUpMessage_Core:
	ld a, [wFailedMessage]
	and a
	ret nz
	; bit 7 of wLoweredStat: Contrary already printed its own "fell"
	ld a, [wLoweredStat]
	bit 7, a
	jr z, .show
	and $7f
	ld [wLoweredStat], a
	ret
.show
	ld a, [wStatMsgDefer]
	and a
	jr nz, .defer
	call PlayStatUpAnim_Core
	ld a, [wLoweredStat]
	and $f
	ld b, a
	inc b
	callfar GetStatName
	ld hl, .stat
	jp BattleTextbox

.defer
	ld hl, wDeferredUps1
	ld de, wDeferredUpSide
	jp RecordDeferredStat

.stat
	text_far UnknownText_0x1c0cc6
	text_asm
	ld hl, .up
	ld a, [wLoweredStat]
	and $f0
	ret z
	bit 5, a
	ld hl, .drasticallyup
	ret nz
	ld hl, .wayup
	ret

.drasticallyup
	text_pause
	text "<SCROLL>rose drastically!"
	prompt

.wayup
	text_far UnknownText_0x1c0cd0
	text_end

.up
	text_far UnknownText_0x1c0ce0
	text_end

StatDownMessage_Core:
	ld a, [wFailedMessage]
	and a
	ret nz
	ld a, [wStatMsgDefer]
	and a
	jr nz, .defer
	call PlayStatDownAnim_Core
	ld a, [wLoweredStat]
	and $f
	ld b, a
	inc b
	callfar GetStatName
	ld hl, .stat
	call BattleTextbox
	; Defiant / Competitive react to the drop
	farcall RunStatDropReaction
	farcall ModernWhiteHerbOpp_Core
	ret

.defer
	ld hl, wDeferredDowns1
	ld de, wDeferredDownSide
	jp RecordDeferredStat

.stat
	text_far UnknownText_0x1c0ceb
	text_asm
	ld hl, .fell
	ld a, [wLoweredStat]
	and $f0
	ret z
	bit 5, a
	ld hl, .drasticallyfell
	ret nz
	ld hl, .sharplyfell
	ret

.drasticallyfell
	text_pause
	text "<SCROLL>severely fell!"
	prompt

.sharplyfell
	text_far UnknownText_0x1c0cf5
	text_end

.fell
	text_far UnknownText_0x1c0d06
	text_end

RecordDeferredStat:
; Record the change in wLoweredStat instead of printing it.
; hl = "+1" bitmask, followed by the "sharply" one. de = side byte.
	ldh a, [hBattleTurn]
	ld [de], a
	ld a, [wLoweredStat]
	and $f0
	jr z, .got_mask
	inc hl ; sharply mask
.got_mask
	ld a, [wLoweredStat]
	and $f
	inc a
	ld c, a
	xor a
	scf
.shift
	rla
	dec c
	jr nz, .shift
	or [hl]
	ld [hl], a
	ret

DeferStatMessages_Core::
	xor a
	ld [wDeferredUps1], a
	ld [wDeferredUps2], a
	ld [wDeferredDowns1], a
	ld [wDeferredDowns2], a
	ld a, 1
	ld [wStatMsgDefer], a
	ret

FlushStatMessages_Core::
	xor a
	ld [wStatMsgDefer], a
; Raises first, then drops.
	ld a, [wDeferredUps1]
	ld b, a
	ld a, [wDeferredUps2]
	or b
	call nz, .DoUps
	ld a, [wDeferredDowns1]
	ld b, a
	ld a, [wDeferredDowns2]
	or b
	call nz, .DoDowns
	xor a
	ld [wDeferredUps1], a
	ld [wDeferredUps2], a
	ld [wDeferredDowns1], a
	ld [wDeferredDowns2], a
	ret

.DoUps:
	ldh a, [hBattleTurn]
	push af
	ld a, [wDeferredUpSide]
	ldh [hBattleTurn], a
	call .UpsBody
	pop af
	ldh [hBattleTurn], a
	ret

.UpsBody:
	; loops twice if any stat changed "sharply"
	ld b, $00
	ld a, [wDeferredUps2]
	and a
	jr z, .up_anim
	ld b, $10
.up_anim
	ld a, b
	or $0f ; several stats at once: no single color, stay gray
	ld [wLoweredStat], a
	call PlayStatUpAnim_Core
	ld a, [wDeferredUps2]
	and a
	jr z, .up_plain
	ld b, a
	ld de, SharplyRoseVerb
	ld hl, DeferredUpListText
	call PrintStatList
.up_plain
	ld a, [wDeferredUps1]
	and a
	ret z
	ld b, a
	ld de, RoseVerb
	ld hl, DeferredUpListText
	jp PrintStatList

.DoDowns:
	ldh a, [hBattleTurn]
	push af
	ld a, [wDeferredDownSide]
	ldh [hBattleTurn], a
	call .DownsBody
	pop af
	ldh [hBattleTurn], a
	ret

.DownsBody:
	ld b, $00
	ld a, [wDeferredDowns2]
	and a
	jr z, .down_anim
	ld b, $10
.down_anim
	ld a, b
	or $0f ; several stats at once: no single color, stay gray
	ld [wLoweredStat], a
	call PlayStatDownAnim_Core
	ld a, [wDeferredDowns2]
	and a
	jr z, .down_plain
	ld b, a
	ld de, SharplyFellVerb
	ld hl, DeferredDownListText
	call PrintStatList
.down_plain
	ld a, [wDeferredDowns1]
	and a
	jr z, .reaction
	ld b, a
	ld de, FellVerb
	ld hl, DeferredDownListText
	call PrintStatList
.reaction
	; Defiant and Competitive react to each stat that dropped.
	ld a, [wDeferredDowns1]
	ld b, a
	ld a, [wDeferredDowns2]
	or b
	ld c, a
	xor a
	ld [wFailedMessage], a
.reaction_loop
	srl c
	jr nc, .next_reaction
	push bc
	farcall RunStatDropReaction
	pop bc
.next_reaction
	ld a, c
	and a
	jr nz, .reaction_loop
	farcall ModernWhiteHerbOpp_Core
	ret

PrintStatList:
; b = bitmask of stat ids, de = verb string ("@"-terminated),
; hl = wrapper text (DeferredUpListText / DeferredDownListText)
	push hl
	ld a, e
	ld [wDeferredVerb], a
	ld a, d
	ld [wDeferredVerb + 1], a
	call BuildStatListString
	pop hl
	jp BattleTextbox

BuildStatListString:
; Build "NAME1,<CONT>NAME2 and<CONT>NAME3 verb!<PROMPT>" in wStringBuffer2.
; b = stat bitmask (nonzero). At most 54 bytes of the 57 available.
; wDeferredCount = number of stats
	push bc
	ld c, 0
	ld a, b
.count
	srl a
	jr nc, .count_noinc
	inc c
.count_noinc
	and a
	jr nz, .count
	ld a, c
	ld [wDeferredCount], a
	pop bc

	ld hl, DeferredStatNames
	ld de, wStringBuffer2
.next_stat
	srl b
	jr c, .copy_name
.skip_name
	ld a, [hli]
	cp '@'
	jr nz, .skip_name
	jr .next_stat

.copy_name
	push bc
	ld c, 0
.copy_char
	ld a, [hli]
	cp '@'
	jr z, .copied
	ld [de], a
	inc de
	inc c
	jr .copy_char
.copied
	ld a, c
	ld [wDeferredLastLen], a
	pop bc
	ld a, [wDeferredCount]
	dec a
	ld [wDeferredCount], a
	jr z, .verb ; that was the last name
	cp 1
	jr z, .and_sep
	; "NAME,"
	ld a, ','
	ld [de], a
	inc de
	jr .newline
.and_sep
	; "NAME and"
	push hl
	ld hl, .AndSep
	call .Append
	pop hl
.newline
	ld a, '<CONT>'
	ld [de], a
	inc de
	jr .next_stat

.verb
	; measure the verb
	ld a, [wDeferredVerb]
	ld l, a
	ld a, [wDeferredVerb + 1]
	ld h, a
	push hl
	ld c, 0
.verb_len
	ld a, [hli]
	cp '@'
	jr z, .verb_measured
	inc c
	jr .verb_len
.verb_measured
	pop hl
	; last name + space + verb on one line if it fits (18 chars)
	ld a, [wDeferredLastLen]
	add c
	cp 18
	jr c, .use_space
	ld a, '<CONT>'
	jr .put_sep
.use_space
	ld a, ' '
.put_sep
	ld [de], a
	inc de
	call .Append
	ld a, '<PROMPT>'
	ld [de], a
	inc de
	ld a, '@'
	ld [de], a
	ret

.Append
; copy "@"-terminated string from hl to de (terminator not copied)
	ld a, [hli]
	cp '@'
	ret z
	ld [de], a
	inc de
	jr .Append

.AndSep
	db " and@"

RoseVerb:        db "rose!@"
SharplyRoseVerb: db "sharply rose!@"
FellVerb:        db "fell!@"
SharplyFellVerb: db "sharply fell!@"

DeferredStatNames:
; copy of data/battle/stat_names.asm (that copy must stay in the
; Effect Commands bank for GetStatName)
	db "ATTACK@"
	db "DEFENSE@"
	db "SPEED@"
	db "SPCL.ATK@"
	db "SPCL.DEF@"
	db "ACCURACY@"
	db "EVASION@"

DeferredUpListText:
; "<USER>'s" <line> [list from wStringBuffer2]
	text_far UnknownText_0x1c0cc6
	text_end

DeferredDownListText:
; "<TARGET>'s" <line> [list from wStringBuffer2]
	text_far UnknownText_0x1c0ceb
	text_end

PlayStatUpAnim_Core:
; Play the generic stat raise animation on the user's side.
	ld de, ANIM_STAT_UP
	jr PlayStatChangeAnim_Core

PlayStatDownAnim_Core:
; Play the generic stat drop animation on the opponent's side
; (the same side StatDownMessage's text refers to).
	call .SwitchTurn
	ld de, ANIM_STAT_DOWN
	call PlayStatChangeAnim_Core
	; fallthrough
.SwitchTurn:
	ldh a, [hBattleTurn]
	xor 1
	ldh [hBattleTurn], a
	ret

PlayStatChangeAnim_Core:
	push de
	push bc
	farcall CheckBattleScene
	pop bc
	pop de
	ret c
	; Pass the stat to the animation for its palette, saving the current
	; parameter.
	ld a, [wBattleAnimParam]
	push af
	xor a
	ld [wNumHits], a
	; wKickCounter is the same byte as wBattleAnimParam.
	ld a, [wLoweredStat]
	and $f
	ld [wBattleAnimParam], a
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	ld c, 3
	call DelayFrames
	callfar PlayBattleAnim
	pop af
	ld [wBattleAnimParam], a
	ret

INCLUDE "engine/battle/move_effects/triple_kick.asm"
INCLUDE "engine/battle/move_effects/new_move_cores.asm"
INCLUDE "engine/battle/move_effects/october_move_cores.asm"
INCLUDE "engine/battle/move_effects/weight_power.asm"
INCLUDE "engine/battle/move_effects/thief.asm"

CheckMetronomeException::
; bc = move index, carry if Metronome cannot call it.
	ld hl, MetronomeExcepts
	jr CheckMoveExceptionList

CheckRetiredMove::
; bc = move index, carry if the index is reserved for older saves.
	ld hl, RetiredMoves
CheckMoveExceptionList:
	ld de, 2
	jp IsInHalfwordArray

INCLUDE "data/moves/metronome_exception_moves.asm"

ApplyDefensiveScreen_Core::
; Screens modify rolled damage, independently of which defensive stat
; the move used. Psyshock, for example, is still special.
	ld a, [wCriticalHit]
	and a
	ret nz
	ld hl, wEnemyScreens
	ldh a, [hBattleTurn]
	and a
	jr z, .got_side
	ld hl, wPlayerScreens
.got_side
	ld a, [hl]
	and 1 << SCREENS_LIGHT_SCREEN | 1 << SCREENS_REFLECT
	ret z
	push af
	farcall GetMoveCategory_b
	ld a, b
	cp CATEGORIZE_SPECIAL
	ld b, 1 << SCREENS_LIGHT_SCREEN
	jr z, .category
	ld b, 1 << SCREENS_REFLECT
.category
	pop af
	and b
	ret z
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_BRICK_BREAK
	ret z
	farcall GetTrueUserAbility_b
	ld a, b
	cp INFILTRATOR
	ret z
	ld hl, wCurDamage
	ld a, [hli]
	ld d, a
	ld e, [hl]
	and a
	jr nz, .reduce
	ld a, e
	cp 2
	ret c ; preserve zero and minimum damage
.reduce
	ld a, [wDoubleBattle]
	and a
	jr nz, .doubles
	ld h, d
	ld l, e
	srl h
	rr l
	jr .store
.doubles
	; damage * 2732/4096, computed as (683 * damage + 511) >> 10.
	ld hl, 511
	ld bc, 683
.bit
	srl b
	rr c
	jr nc, .shift
	add hl, de
.shift
	rr h
	rr l
	ld a, b
	or c
	jr nz, .bit
.store
	ld a, h
	ld [wCurDamage], a
	ld a, l
	ld [wCurDamage + 1], a
	ret

UnawareStats:
; hl = attacking stat pointer, bc = defense, d = power.
; Unaware makes the other side use its unmodified stat.
	push de
	push bc
	push hl
	farcall GetOppIgnorableAbility_b
	ld a, b
	pop hl
	pop bc
	cp UNAWARE
	jr nz, .no_defender_unaware
	ld de, .UnboostedStats
	call UnawareSwapScan
.no_defender_unaware
	push bc
	push hl
	farcall GetTrueUserAbility_b
	ld a, b
	pop hl
	pop bc
	cp UNAWARE
	jr z, .ignore_def_stages
	; Sacred Sword ignores the target's defensive stat stages too
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_SACRED_SWORD
	jr nz, .done
.ignore_def_stages
	push hl
	ld hl, wEnemyDefense
	ld de, wEnemySpDef
	ldh a, [hBattleTurn]
	and a
	jr z, .got_target
	ld hl, wPlayerDefense
	ld de, wPlayerSpDef
.got_target
	call DefendedStatCategory
	cp CATEGORIZE_SPECIAL
	jr nz, .got_defense
	ld h, d
	ld l, e
.got_defense
	ld a, [hli]
	ld b, a
	ld c, [hl]
	pop hl
.done
	pop de
	ret

.UnboostedStats
	dw wBattleMonAttack,  wPlayerAttack
	dw wBattleMonSpclAtk, wPlayerSpAtk
	dw wBattleMonDefense, wPlayerDefense
	dw wEnemyMonAttack,   wEnemyAttack
	dw wEnemyMonSpclAtk,  wEnemySpAtk
	dw wEnemyMonDefense,  wEnemyDefense
	dw 0

UnawareSwapScan:
; de = table of (boosted, unboosted) pointers, 0-terminated. Swaps hl for its
; unboosted version.
	push bc
.loop
	ld a, [de]
	ld c, a
	inc de
	ld a, [de]
	ld b, a
	inc de
	or c
	jr z, .no_match
	ld a, h
	cp b
	jr nz, .next
	ld a, l
	cp c
	jr z, .match
.next
	inc de
	inc de
	jr .loop
.match
	ld a, [de]
	ld l, a
	inc de
	ld a, [de]
	ld h, a
.no_match
	pop bc
	ret

BattleDamageStats_Core:
; damagestats (body; see the stub in effect_commands.asm)

	ldh a, [hBattleTurn]
	and a
	jp nz, EnemyAttackDamage_Core

	; fallthrough

PlayerAttackDamage_Core:
; Return power d, level e, defense c and attack b.
; Critical hits ignore the attacker's drops and the defender's boosts.
	call ResetDamage
	ld a, [wPlayerMoveStructPower]
	ld d, a
	and a
	ret z
	ld a, [wPlayerMoveStructCategory]
	cp CATEGORIZE_SPECIAL
	jr z, .special
	call .physical_defense
	push de
	ld hl, wBattleMonAttack
	ld de, wPlayerAttack
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_BODY_PRESS
	jr z, .body_press
	cp EFFECT_FOUL_PLAY
	jr z, .foul_play
	ld a, [wPlayerAtkLevel]
	jr .physical_offense
.body_press
	ld hl, wBattleMonDefense
	ld de, wPlayerDefense
	ld a, [wPlayerDefLevel]
	jr .physical_offense
.foul_play
	ld hl, wEnemyMonAttack
	ld de, wEnemyAttack
	ld a, [wEnemyAtkLevel]
.physical_offense
	call CriticalOffensePointer_Core
	pop de
	call UnawareStats
	call ReadOffensiveStat_Core
	call ThickClubBoostValue_Core
	call LightBallBoostValue
	jr .done
.special
	call MoveHitsDefense
	jr z, .psystrike
	push de
	ld hl, wEnemyMonSpclDef
	ld de, wEnemySpDef
	ld a, [wEnemySDefLevel]
	call CriticalDefensePointer_Core
	pop de
	ld a, [hli]
	ld b, a
	ld c, [hl]
	jr .special_offense
.psystrike
	call .physical_defense
.special_offense
	push de
	ld hl, wBattleMonSpclAtk
	ld de, wPlayerSpAtk
	ld a, [wPlayerSAtkLevel]
	call CriticalOffensePointer_Core
	pop de
	call UnawareStats
	call ReadOffensiveStat_Core
	call LightBallBoostValue
.done
	push hl
	call WeatherDefenseBoost_Core
	pop hl
	push hl
	call HeldDefenseBoost_Core
	call DittoMetalPowder_Core
	pop hl
	call TruncateHLBC_Ovf
	ld a, [wBattleMonLevel]
	ld e, a
	ld a, 1
	and a
	ret
.physical_defense
	push de
	ld hl, wEnemyMonDefense
	ld de, wEnemyDefense
	ld a, [wEnemyDefLevel]
	call CriticalDefensePointer_Core
	pop de
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ret

CriticalOffensePointer_Core:
; a = offensive stage, hl = staged stat, de = raw stat.
	push bc
	ld b, a
	ld a, [wCriticalHit]
	and a
	jr z, .done
	ld a, b
	cp BASE_STAT_LEVEL
	jr nc, .done
	ld h, d
	ld l, e
.done
	pop bc
	ret

CriticalDefensePointer_Core:
; a = defensive stage, hl = staged stat, de = raw stat.
	push bc
	ld b, a
	ld a, [wCriticalHit]
	and a
	jr z, .done
	ld a, b
	cp BASE_STAT_LEVEL + 1
	jr c, .done
	ld h, d
	ld l, e
.done
	pop bc
	ret

ReadOffensiveStat_Core:
; hl = attacking stat pointer. Returns the stat in hl with the user's burn or
; frostbite applied. Foul Play uses the target's Attack, but not its burn.
	push bc
	push de
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_BODY_PRESS
	jr z, .read_other_stat
	cp EFFECT_FOUL_PLAY
	jr z, .foul_play
	; Facade and Guts ignore burn, so recover the full Attack.
	ld b, a
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	bit BRN, a
	jr z, .ordinary
	ld a, b
	cp EFFECT_FACADE
	jr z, .unburned
	call .has_guts
	jr nz, .ordinary
.unburned
	; Raw Attack and special attack pointers pass through unchanged.
	call RebuildUnburnedAttack_Core
	jr .done
.ordinary
	; A staged attack already contains its own status penalty. Raw stats
	; need that penalty applied explicitly after critical/Unaware selection.
	ld a, h
	cp HIGH(wPlayerAttack)
	jr nz, .check_enemy_raw
	ld a, l
	cp LOW(wPlayerAttack)
	jr z, .raw_physical
	cp LOW(wPlayerSpAtk)
	jr z, .raw_special
.check_enemy_raw
	ld a, h
	cp HIGH(wEnemyAttack)
	jr nz, .read_selected
	ld a, l
	cp LOW(wEnemyAttack)
	jr z, .raw_physical
	cp LOW(wEnemySpAtk)
	jr z, .raw_special
.read_selected
	call ReadStatValue_Core
	jr .done
.raw_physical
	call ReadStatValue_Core
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	bit BRN, a
	jr z, .done
	jr .halve
.raw_special
	call ReadStatValue_Core
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	bit FRZ, a
	jr z, .done
	jr .halve
.foul_play
	; Recalculate the target's Attack without its burn.
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	bit BRN, a
	jr z, .read_other_stat
	call RebuildUnburnedAttack_Core
	jr .user_burn
.read_other_stat
	call ReadStatValue_Core
.user_burn
	; Neither the target's Attack nor the user's Defense includes the
	; user's burn. Guts exempts both, but only boosts Attack.
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	bit BRN, a
	jr z, .done
	call .has_guts
	jr z, .done
.halve
	srl h
	rr l
	ld a, h
	or l
	jr nz, .done
	inc l
.done
	pop de
	pop bc
	ret
.has_guts
	push hl
	farcall GetTrueUserAbility_b
	pop hl
	ld a, b
	cp GUTS
	ret

ReadStatValue_Core:
; Read a big-endian stat at hl, returning its value in hl.
	ld a, [hli]
	ld l, [hl]
	ld h, a
	ret

RebuildUnburnedAttack_Core:
; hl = Attack pointer. Recalculate it without the burn, as doubling the halved
; stat would lose precision.
	ld a, h
	cp HIGH(wBattleMonAttack)
	jr nz, .check_enemy
	ld a, l
	cp LOW(wBattleMonAttack)
	jr nz, .check_enemy
	ld de, wPlayerAttack
	ld a, [wPlayerAtkLevel]
	jr .rebuild
.check_enemy
	ld a, h
	cp HIGH(wEnemyMonAttack)
	jr nz, ReadStatValue_Core
	ld a, l
	cp LOW(wEnemyMonAttack)
	jr nz, ReadStatValue_Core
	ld de, wEnemyAttack
	ld a, [wEnemyAtkLevel]
.rebuild
	dec a
	add a
	ld c, a
	ld b, 0
	ld hl, .stage_ratios
	add hl, bc
	xor a
	ldh [hMultiplicand + 0], a
	ld a, [de]
	ldh [hMultiplicand + 1], a
	inc de
	ld a, [de]
	ldh [hMultiplicand + 2], a
	ld a, [hli]
	ldh [hMultiplier], a
	call Multiply
	ld a, [hl]
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 2]
	ld h, a
	ldh a, [hQuotient + 3]
	ld l, a
	call .cap
	ld a, h
	or l
	ret nz
	inc l
	ret
.cap
	ld a, LOW(MAX_STAT_VALUE)
	cp l
	ld a, HIGH(MAX_STAT_VALUE)
	sbc h
	ret nc
	ld hl, MAX_STAT_VALUE
	ret
.stage_ratios
; Match ApplyStatLevelMultiplier's existing stat calculation exactly.
	db 25, 100, 28, 100, 33, 100, 40, 100, 50, 100, 66, 100
	db 1, 1, 15, 10, 2, 1, 25, 10, 3, 1, 35, 10, 4, 1

ThickClubBoostValue_Core:
; ReadOffensiveStat_Core already returned the value in hl.
	; Thick Club modifies Attack; Body Press's offense is Defense.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_BODY_PRESS
	ret z
	push bc
	push de
	ld bc, CUBONE
	ld d, THICK_CLUB
	call DoubleStatIfSpeciesHoldingItem
	ld bc, MAROWAK
	call DoubleStatIfSpeciesHoldingItem
	ld bc, MAROWAK_ALOLAN
	call DoubleStatIfSpeciesHoldingItem
	pop de
	pop bc
	ret
TruncateHLBC_Ovf:
.loop
; Truncate 16-bit values hl and bc to 8-bit values b and c respectively.
; b = hl, c = bc

	ld a, h
	or b
	jr z, .finish

	srl b
	rr c
	srl b
	rr c

	ld a, c
	or b
	jr nz, .done_bc
	inc c

.done_bc
	srl h
	rr l
	srl h
	rr l

	ld a, l
	or h
	jr nz, .finish
	inc l

.finish
; If we go back to the loop point,
; it's the same as doing this exact
; same check twice.
	ld a, h
	or b
	jr nz, .loop

	ld b, l
	ret

LightBallBoostValue:
; Double hl if the attacker is a Pikachu holding a Light Ball. Body Press uses
; Defense, so it's excluded.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_BODY_PRESS
	ret z
	push bc
	push de
	ld bc, PIKACHU
	ld d, LIGHT_BALL
	call DoubleStatIfSpeciesHoldingItem
	pop de
	pop bc
	ret

DoubleStatIfSpeciesHoldingItem:
; If the attacking monster is species bc and
; it's holding item d, double the stat in hl.

	push hl
	ld a, MON_SPECIES
	call BattlePartyAttr

	ldh a, [hBattleTurn]
	and a
	ld a, [hl]
	jr z, .CompareSpecies
	ld a, [wTempEnemyMonSpecies]
.CompareSpecies:

	call GetPokemonIndexFromID
	ld a, h
	cp b
	ld a, l
	pop hl
	ret nz
	cp c
	ret nz

	; Klutz still returns these items, so check for it first.
	push hl
	farcall GetTrueUserAbility_b
	ld a, b
	pop hl
	cp KLUTZ
	ret z

	push hl
	callfar GetUserItem
	ld a, [hl]
	pop hl
	cp d
	ret nz

; Double the stat
	sla l
	rl h
	ld a, HIGH(MAX_STAT_VALUE)
	cp h
	jr c, .cap_boost
	ret nz
	ld a, LOW(MAX_STAT_VALUE)
	cp l
	ret nc
.cap_boost
	ld hl, MAX_STAT_VALUE
	ret

EnemyAttackDamage_Core:
; Return power d, level e, defense c and attack b.
; Critical hits ignore the attacker's drops and the defender's boosts.
	call ResetDamage
	ld a, [wEnemyMoveStructPower]
	ld d, a
	and a
	ret z
	ld a, [wEnemyMoveStructCategory]
	cp CATEGORIZE_SPECIAL
	jr z, .special
	call .physical_defense
	push de
	ld hl, wEnemyMonAttack
	ld de, wEnemyAttack
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_BODY_PRESS
	jr z, .body_press
	cp EFFECT_FOUL_PLAY
	jr z, .foul_play
	ld a, [wEnemyAtkLevel]
	jr .physical_offense
.body_press
	ld hl, wEnemyMonDefense
	ld de, wEnemyDefense
	ld a, [wEnemyDefLevel]
	jr .physical_offense
.foul_play
	ld hl, wBattleMonAttack
	ld de, wPlayerAttack
	ld a, [wPlayerAtkLevel]
.physical_offense
	call CriticalOffensePointer_Core
	pop de
	call UnawareStats
	call ReadOffensiveStat_Core
	call ThickClubBoostValue_Core
	call LightBallBoostValue
	jr .done
.special
	call MoveHitsDefense
	jr z, .psystrike
	push de
	ld hl, wBattleMonSpclDef
	ld de, wPlayerSpDef
	ld a, [wPlayerSDefLevel]
	call CriticalDefensePointer_Core
	pop de
	ld a, [hli]
	ld b, a
	ld c, [hl]
	jr .special_offense
.psystrike
	call .physical_defense
.special_offense
	push de
	ld hl, wEnemyMonSpclAtk
	ld de, wEnemySpAtk
	ld a, [wEnemySAtkLevel]
	call CriticalOffensePointer_Core
	pop de
	call UnawareStats
	call ReadOffensiveStat_Core
	call LightBallBoostValue
.done
	push hl
	call WeatherDefenseBoost_Core
	pop hl
	push hl
	call HeldDefenseBoost_Core
	call DittoMetalPowder_Core
	pop hl
	call TruncateHLBC_Ovf
	ld a, [wEnemyMonLevel]
	ld e, a
	ld a, 1
	and a
	ret
.physical_defense
	push de
	ld hl, wBattleMonDefense
	ld de, wPlayerDefense
	ld a, [wPlayerDefLevel]
	call CriticalDefensePointer_Core
	pop de
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ret

; ==== Toxic slots ====
; Bad poison persists across switches: one bit per party slot in
; wPlayerToxicSlots and wEnemyToxicSlots.

ToxicMarkUser_Core::
; Set the toxic slot bit for the side currently taking its turn.
	ldh a, [hBattleTurn]
	and a
	jr z, ToxicMarkPlayer_Core
	jr ToxicMarkEnemy_Core

ToxicMarkOpp_Core::
; Set the toxic slot bit for the opponent of the side taking its turn.
	ldh a, [hBattleTurn]
	and a
	jr z, ToxicMarkEnemy_Core
	; fallthrough

ToxicMarkPlayer_Core::
	ld a, [wCurBattleMon]
	call ToxicSlotMask
	ld hl, wPlayerToxicSlots
	or [hl]
	ld [hl], a
	ret

ToxicMarkEnemy_Core::
	ld a, [wCurOTMon]
	call ToxicSlotMask
	ld hl, wEnemyToxicSlots
	or [hl]
	ld [hl], a
	ret

ToxicClearUser_Core::
; Clear the toxic slot bit for the side currently taking its turn.
	ldh a, [hBattleTurn]
	and a
	jr z, ToxicClearPlayer_Core
	jr ToxicClearEnemy_Core

ToxicClearOpp_Core::
; Clear the toxic slot bit for the opponent of the side taking its turn.
	ldh a, [hBattleTurn]
	and a
	jr z, ToxicClearEnemy_Core
	; fallthrough

ToxicClearPlayer_Core::
	ld a, [wCurBattleMon]
	call ToxicSlotMask
	cpl
	ld hl, wPlayerToxicSlots
	and [hl]
	ld [hl], a
	ret

ToxicClearEnemy_Core::
	ld a, [wCurOTMon]
	call ToxicSlotMask
	cpl
	ld hl, wEnemyToxicSlots
	and [hl]
	ld [hl], a
	ret

ToxicSlotMask:
; a = party slot (0-5) -> a = 1 << slot
	push bc
	ld b, a
	ld a, 1
	inc b
	jr .start
.shift
	add a
.start
	dec b
	jr nz, .shift
	pop bc
	ret

ToxicRestorePlayer_Core::
; Called from NewBattleMonStatus once the new mon is loaded.
; Also resets Taunt and Yawn. Wish belongs to the side, so keep it.
	xor a
	ld [wPlayerTauntCount], a
	ld [wPlayerYawnCount], a
; If still poisoned, restore bad poison and restart its counter. Otherwise
; clear the slot's bit.
	ld a, [wCurBattleMon]
	call ToxicSlotMask
	ld hl, wPlayerToxicSlots
	and [hl]
	ret z ; slot was never badly poisoned
	ld a, [wBattleMonStatus]
	bit PSN, a
	jr z, ToxicClearPlayer_Core
	ld hl, wPlayerSubStatus5
	set SUBSTATUS_TOXIC, [hl]
	xor a
	ld [wPlayerToxicCount], a
	ret

PassedBattleMonFixups_Core::
; Called after the player's Baton Pass. The stats were rebuilt, so apply the
; status penalties again.
	call ToxicRestorePlayer_Core
	callfar ApplyStatusEffectOnPlayerStats
	ret

ToxicRestoreEnemy_Core::
; Same as ToxicRestorePlayer_Core. The new mon must already be in wEnemyMon.
	xor a
	ld [wEnemyTauntCount], a
	ld [wEnemyYawnCount], a
	ld a, [wCurOTMon]
	call ToxicSlotMask
	ld hl, wEnemyToxicSlots
	and [hl]
	ret z
	ld a, [wEnemyMonStatus]
	bit PSN, a
	jr z, ToxicClearEnemy_Core
	ld hl, wEnemySubStatus5
	set SUBSTATUS_TOXIC, [hl]
	xor a
	ld [wEnemyToxicCount], a
	ret
