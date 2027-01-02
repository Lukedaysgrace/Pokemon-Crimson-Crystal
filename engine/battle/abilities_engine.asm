; Ability battle engine, ported from Polished Crystal.

; ==== Turn and jumptable helpers =========================================

SwitchTurn::
; Preserves all registers.
	push af
	ldh a, [hBattleTurn]
	xor 1
	ldh [hBattleTurn], a
	pop af
	ret

StackCallOpponentTurn::
; Insert SwitchTurn into the call stack, so the function pointer after this is
; wrapped by SwitchTurns.
	add sp, -2
	push de
	push hl
	ld hl, sp + 7
	ld d, [hl]
	ld [hl], HIGH(SwitchTurn)
	dec hl
	ld e, [hl]
	ld [hl], LOW(SwitchTurn)
	dec hl
	ld [hl], d
	dec hl
	ld [hl], e
	pop hl
	pop de
	jr SwitchTurn

BattleJumptable::
; hl = jumptable of dbw entries, a = target.
; Returns z if no jump was made, nz otherwise.
	push bc
	ld b, a
.loop
	ld a, [hli]
	cp -1
	jr z, .end
	cp b
	jr z, .got_target
	inc hl
	inc hl
	jr .loop
.got_target
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call _hl_
	or 1
.end
	pop bc
	ret

BattleRandomRange::
; in: a = n. out: a = 0 to n-1 (link-safe random).
	push bc
	ld c, a
	call BattleRandom
	call SimpleDivide
	pop bc
	ret

UserHasFainted::
	push hl
	ld hl, wBattleMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_hp
	ld hl, wEnemyMonHP
.got_hp
	ld a, [hli]
	or [hl]
	pop hl
	ret

UserCantHitAgain::
; z if the user can't make the next hit of a multi-hit move: it fainted, or
; fell asleep (Effect Spore) and no berry woke it at once. Moves used through
; Sleep Talk go on. Preserves bc, de and hl.
	call UserHasFainted
	ret z
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and SLP
	jr z, .can_hit
	push hl
	push de
	push bc
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonMoves
	ld a, [wCurMoveNum]
	jr z, .got_move
	ld hl, wEnemyMonMoves
	ld a, [wCurEnemyMoveNum]
.got_move
	ld c, a
	ld b, 0
	add hl, bc
	ld b, [hl]
	callfar GetMoveEffect
	ld a, b
	cp EFFECT_SLEEP_TALK
	pop bc
	pop de
	pop hl
	jr z, .can_hit
	xor a
	ret
.can_hit
	or 1
	ret

OppHasFainted::
	call StackCallOpponentTurn
	jp UserHasFainted

; ==== Ability getters =====================================================

GetTrueUserAbility::
GetUserAbility::
; Current effective ability of the user, after Neutralizing Gas.
	call StackCallOpponentTurn
GetOpponentAbility::
; Current effective ability of the opponent, after Neutralizing Gas.
	push hl
	ld a, BATTLE_VARS_ABILITY_OPP
	call GetBattleVar
	ld l, a
	; check for the user's Neutralizing Gas
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp NEUTRALIZING_GAS
	ld a, l
	pop hl
	jr z, .user_gas
.check_field
	; double battles: any other battler's Neutralizing Gas covers the field
	push af
	ld a, [wDoubleBattle]
	and a
	jr z, .no_field_gas
	push bc
	push de
	push hl
	farcall DB_OtherGasOnField
	pop hl
	pop de
	pop bc
	jr c, .field_gas
.no_field_gas
	pop af
	ret
.field_gas
	pop af
	push bc
	ld b, a
	jr .gas_active
.user_gas
	; A fainted Neutralizing Gas holder only counts while its own Selfdestruct is
	; resolving.
	push bc
	ld b, a
	call UserHasFainted
	jr nz, .gas_active
	ldh a, [hBattleTurn]
	inc a
	ld c, a
	ld a, [wSelfdestructGasTurn]
	cp c
	jr z, .gas_active
	ld a, b
	pop bc
	jr .check_field ; a second Gas holder may still be alive
.gas_active
	; Neutralizing Gas suppresses unless the ability can't be suppressed.
	ld a, b
	call GetAbilityFlags
	and ABILFLAG_NO_SUPPRESS
	ld a, b
	pop bc
	ret nz
	xor a ; NO_ABILITY
	ret

GetPlayerAbilityEffective::
; Return the player's effective ability without changing hBattleTurn.
; Preserves bc so callers can use it in speed/priority calculations.
	push bc
	ldh a, [hBattleTurn]
	ld c, a
	call SetEnemyTurn ; the player is now the opponent
	call GetOpponentAbility
	ld b, a
	ld a, c
	ldh [hBattleTurn], a
	ld a, b
	pop bc
	ret

GetEnemyAbilityEffective::
; Return the enemy's effective ability without changing hBattleTurn.
; Preserves bc so callers can use it in speed/priority calculations.
	push bc
	ldh a, [hBattleTurn]
	ld c, a
	call SetPlayerTurn ; the enemy is now the opponent
	call GetOpponentAbility
	ld b, a
	ld a, c
	ldh [hBattleTurn], a
	ld a, b
	pop bc
	ret

GetTrueUserIgnorableAbility::
	call StackCallOpponentTurn
GetOpponentIgnorableAbility::
; Returns the opponent's ability, unless the user's Mold Breaker ignores it.
	call GetOpponentAbility
	push bc
	ld b, a
	call GetTrueUserAbility
	cp MOLD_BREAKER
	ld a, b
	jr nz, .done
	call GetAbilityFlags
	and ABILFLAG_IGNORABLE
	ld a, b
	jr z, .done
	xor a ; ignored
.done
	pop bc
	ret

GetAbilityFlags::
; return flags for ability in a. Preserves all but a.
	push hl
	push bc
	ld l, a
	ld h, 0
	ld bc, AbilityFlags
	add hl, bc
	ld a, [hl]
	pop bc
	pop hl
	ret

AbilityCanBeTraced::
; z if ability in a can be traced. Preserves a.
	push bc
	ld b, a
	call GetAbilityFlags
	and ABILFLAG_NO_TRACE
	ld a, b
	pop bc
	ret

; ==== Name buffering ====
; rSVBK may not be 1 when ability text prints, so names are copied from
; wStringBuffer1 to the unbanked wBattleDynamicNameBuffer.

AbilityCopyBufferedName:
; Expects WRAM bank 1. Preserves bc, de and hl.
	push hl
	push de
	ld hl, wStringBuffer1
	ld de, wBattleDynamicNameBuffer
.loop
	ld a, [hli]
	ld [de], a
	inc de
	cp '@'
	jr nz, .loop
	pop de
	pop hl
	ret

AbilityBufferItemName::
; a = item id. Its name -> wBattleDynamicNameBuffer.
; Preserves bc and hl, as GetItemName does.
	push bc
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStringBuffer1)
	ldh [rSVBK], a
	ld a, b
	ld [wNamedObjectIndexBuffer], a
	call GetItemName
	call AbilityCopyBufferedName
	pop af
	ldh [rSVBK], a
	pop bc
	ret

AbilityBufferItemName_b::
; b = item id. Far-callable form: the farcall macro uses a for the ROM bank.
	ld a, b
	jp AbilityBufferItemName

AbilityBufferMoveName::
; a = move id. Its name -> wBattleDynamicNameBuffer.
; Preserves bc and hl, as GetMoveName does.
	push bc
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStringBuffer1)
	ldh [rSVBK], a
	ld a, b
	ld [wNamedObjectIndexBuffer], a
	call GetMoveName
	call AbilityCopyBufferedName
	pop af
	ldh [rSVBK], a
	pop bc
	ret

AbilityBufferAbilityName::
; b = ability constant. Its name -> wBattleDynamicNameBuffer.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStringBuffer1)
	ldh [rSVBK], a
	farcall GetAbilityName
	call AbilityCopyBufferedName
	pop af
	ldh [rSVBK], a
	ret

; ==== Activation framework ================================================

ShowAbilityBannerBrief::
; Show the banner, then dismiss it. Use before HUD redraws or animations.
	call BeginAbility
	call ShowAbilityActivation
BannerHoldAndDismiss::
	ld c, 24
	call DelayFrames
	jp EndAbility

ShowEnemyAbilityBannerBrief::
; Like ShowAbilityBannerBrief, but presents the opponent's (defender's)
; banner. Held briefly, then dismissed before any text/effect runs.
	call BeginAbility
	call ShowEnemyAbilityActivation
	jr BannerHoldAndDismiss

ShowOffPairAbilityBanner:
; a = position of a living holder outside the loaded pair.
	ld c, a
	ldh a, [hBattleTurn]
	push af
	ld a, c
	and 1
	ldh [hBattleTurn], a
	ld a, c
	farcall_a DB_EffectiveAbilityAt
	ld b, a
	call BeginAbility
IF DEF(DEBUG_BATTLE)
	farcall DebugLogAbilityActivation
ENDC
	farcall PerformPositionAbilityGFX
	call BannerHoldAndDismiss
	pop af
	ldh [hBattleTurn], a
	ret

BeginAbility::
	ld a, [wInAbility]
	and a
	ret nz
	push hl
	push de
	push bc
	call LoadTileMapToTempTileMap
	pop bc
	pop de
	pop hl
	ld a, 1
	ld [wInAbility], a
	ret

EndAbility::
	ld a, [wInAbility]
	and a
	ret z
	farcall DismissAbilityOverlays
	xor a
	ld [wInAbility], a
	ret

AbilityRestoreUserHP::
; bc = amount. RestoreHP heals the opposite side, hence the turn switch.
	call SwitchTurn
	farcall RestoreHP
	jp SwitchTurn

ShowEnemyAbilityActivation::
	call StackCallOpponentTurn
ShowAbilityActivation::
; Unconditionally does the banner slideout for the user's current ability.
	push hl
	push de
	push bc
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	ld b, a
IF DEF(DEBUG_BATTLE)
	farcall DebugLogAbilityActivation
ENDC
	farcall PerformAbilityGFX
	pop bc
	pop de
	pop hl
	ret

ShowAbilityReplacement::
; Redraw the user's banner with ability a (for Trace).
	push hl
	push de
	push bc
	ld b, a
	farcall PerformAbilityReplacementGFX
	pop bc
	pop de
	pop hl
	ret

ShowPotentialAbilityActivation::
; Shows the banner once per ability execution.
	ld a, [wInAbility]
	and a
	ret z
	push hl
	ld h, a
	ldh a, [hBattleTurn]
	inc a
	rrca
	rrca
	and h
	pop hl
	ret nz
	call ShowAbilityActivation
	ldh a, [hBattleTurn]
	inc a
	rrca
	rrca
	push hl
	ld h, a
	ld a, [wInAbility]
	or h
	ld [wInAbility], a
	pop hl
	ret

; ==== Entry abilities =====================================================

RunBattleStartAbilities::
; Single battles: the leads' entry abilities activate in Speed order, so the
; slower of two weather abilities wins (doubles: double_battle_turn.asm).
	call SetPlayerTurn
IF DEF(DEBUG_BATTLE)
	; Honor the test request's ability before native entry effects.
	farcall DebugApplyBenchAbilityOverride
ENDC
	call ClearUserItemState
	call SetEnemyTurn
	call ClearUserItemState
	call GetResidualFirstSide
	ldh [hBattleTurn], a
	call RunEntryAbilities
	call SwitchTurn
	call RunEntryAbilities
	jp SetPlayerTurn

RunEntryAbilities::
; Run after entry effects, so Trace, Ripen and item suppression are settled.
	call RunEntryAbilitiesInner
	farcall CheckIllusionSuppression
	call CheckNeutralizingGasEnded
	call RunPendingTraceUpdatesBoth
	; Gas or Unnerve may have changed, so update the other battler's item too.
	ld a, [wBattleHasJustStarted]
	and a
	jp z, RunHealingItemUpdatesBoth
	call SwitchTurn
	farcall HandleOpponentHealingItems
	jp SwitchTurn

RunEntryAbilitiesInner::
; Runs the current turn holder's switch-in abilities.
	xor a
	ld [wSelfdestructGasTurn], a
	call EndAbility
	call RefreshWeatherSuppression
	call UserHasFainted
	ret z
	; a busted Mimikyu keeps its broken sprite when it re-enters
	farcall PrepareSupremeEntry_Core
	farcall LoadUserRageFistHistory_Core
	call ReapplyBrokenDisguise
	call CheckPartnerVeilHeal
	call OppHasFainted
	ld hl, BattleEntryAbilities
	jr z, .got_table
	ld hl, BattleEntryAbilitiesNonfainted
.got_table
	call GetTrueUserAbility
	jp BattleJumptable

CheckNeutralizingGasEnded:
; Once Neutralizing Gas is gone, the other battlers' entry abilities activate.
	ld a, [wNeutralizingGasActive]
	and a
	ret z
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp NEUTRALIZING_GAS
	jr nz, .check_opponent
	call UserHasFainted
	ret nz ; the entering mon has it
.check_opponent
	ld a, BATTLE_VARS_ABILITY_OPP
	call GetBattleVar
	cp NEUTRALIZING_GAS
	jr nz, .ended
	call OppHasFainted
	ret nz ; the mon already out still has it
.ended
	; double battles: a holder outside the loaded pair keeps it going
	push bc
	push de
	push hl
	farcall DB_OtherGasOnField
	pop hl
	pop de
	pop bc
	ret c
	xor a
	ld [wNeutralizingGasActive], a
	ld a, [wDoubleBattle]
	and a
	jr nz, ResumeFieldAbilities
	call OppHasFainted
	ret z
	ld hl, NeutralizingGasWoreOffText
	call StdBattleTextbox
	call SwitchTurn
	call ResumeSuppressedAbility
	jp SwitchTurn

ResumeSuppressedAbility:
	call EndAbility
	call RefreshWeatherSuppression
	call OppHasFainted
	ld hl, GasEndedAbilitiesNoTarget
	jr z, .got_gas_table
	ld hl, GasEndedAbilities
.got_gas_table
	call GetTrueUserAbility
	call BattleJumptable
	; Status immunities also return immediately when suppression ends.
	jp RunStatusHealAbilities

ResumeFieldAbilities:
; The entrant runs its own entry logic; visit every other living holder.
	ld hl, NeutralizingGasWoreOffText
	call StdBattleTextbox
	farcall DB_StoreLoaded
	farcall DB_UserPosition
	ld d, a
	ld b, 0
.loop
	push bc
	push de
	ld a, b
	cp d
	call nz, .try
	pop de
	pop bc
	inc b
	ld a, b
	cp NUM_DB_POSITIONS
	jr c, .loop
	ret
.try
	call .live
	ret z
	ld a, b
	xor 1
	ld c, a
	call .live
	jr nz, .run
	ld a, c
	xor 2
	ld c, a
.run
	ld hl, ResumeSuppressedAbility
	jp RunWithAbilityPair
.live
	push af
	farcall_a DB_IsActive
	jr z, .empty
	pop af
	farcall_a DB_GetHPNonzero
	ret
.empty
	pop af
	xor a
	ret

GasEndedAbilities:
	dbw TRACE, TraceAbility
	dbw INTIMIDATE, IntimidateAbility
	dbw FRISK, FriskAbility
	dbw UNNERVE, UnnerveAbility
	dbw DOWNLOAD, DownloadAbility
	dbw ANTICIPATION, AnticipationAbility
	dbw FOREWARN, ForewarnAbility
	dbw SUPERSWEET_SYRUP, SupersweetSyrupAbility
GasEndedAbilitiesNoTarget:
	dbw DRIZZLE, DrizzleAbility
	dbw DROUGHT, DroughtAbility
	dbw SAND_STREAM, SandStreamAbility
	dbw SNOW_WARNING, SnowWarningAbility
	dbw SCREEN_CLEANER, ScreenCleanerAbility
	dbw -1, -1

RunDelayedEntryAbilities::
; After a double KO the first replacement had no foe yet. Run its
; foe-targeting entry abilities now.
	call UserHasFainted
	ret z
	call OppHasFainted
	ret z
	ld hl, TargetedEntryAbilities
	call GetTrueUserAbility
	call BattleJumptable
	jp RunHealingItemUpdatesBoth

TargetedEntryAbilities:
	dbw TRACE, TraceAbility
	dbw IMPOSTER, ImposterAbility
	dbw INTIMIDATE, IntimidateAbility
	dbw FRISK, FriskAbility
	dbw UNNERVE, UnnerveAbility
	dbw DOWNLOAD, DownloadAbility
	dbw ANTICIPATION, AnticipationAbility
	dbw FOREWARN, ForewarnAbility
	dbw SUPERSWEET_SYRUP, SupersweetSyrupAbility
	dbw -1, -1

BattleEntryAbilitiesNonfainted:
	dbw TRACE, TraceAbility
	dbw IMPOSTER, ImposterAbility
	dbw INTIMIDATE, IntimidateAbility
	dbw FRISK, FriskAbility
	dbw UNNERVE, UnnerveAbility
	dbw DOWNLOAD, DownloadAbility
	dbw ANTICIPATION, AnticipationAbility
	dbw FOREWARN, ForewarnAbility
	dbw SUPERSWEET_SYRUP, SupersweetSyrupAbility
BattleEntryAbilities:
	dbw DRIZZLE, DrizzleAbility
	dbw DROUGHT, DroughtAbility
	dbw SAND_STREAM, SandStreamAbility
	dbw SNOW_WARNING, SnowWarningAbility
	dbw CLOUD_NINE, CloudNineAbility
	dbw PRESSURE, PressureAbility
	dbw MOLD_BREAKER, MoldBreakerAbility
	dbw NEUTRALIZING_GAS, NeutralizingGasAbility
	dbw SCREEN_CLEANER, ScreenCleanerAbility
	; fallthrough
StatusHealAbilities:
; Status immunity abilities that autoproc if the user has the status
	dbw LIMBER, LimberAbility
	dbw IMMUNITY, ImmunityAbility
	dbw PASTEL_VEIL, PastelVeilAbility
	dbw MAGMA_ARMOR, MagmaArmorAbility
	dbw WATER_VEIL, WaterVeilAbility
	dbw INSOMNIA, InsomniaAbility
	dbw VITAL_SPIRIT, VitalSpiritAbility
	dbw OWN_TEMPO, OwnTempoAbility
	dbw OBLIVIOUS, ObliviousAbility
	dbw THERMAL_EXCHANGE, WaterVeilAbility
	dbw -1, -1

CloudNineAbility:
	ld hl, NotifyCloudNineText
	jp NotificationAbilities
PressureAbility:
	ld hl, NotifyPressureText
	jp NotificationAbilities

OpponentHasPressure::
; z if the target has Pressure and the move targets the foe, the field or sets
; a foe-side hazard. Mold Breaker doesn't bypass it.
	call GetOpponentAbility
	cp PRESSURE
	ret nz
	push bc
	push de
	push hl
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_CURSE
	jr z, .curse
	ld hl, PressureExemptEffects
	ld de, 1
	call IsInArray
	pop hl
	pop de
	pop bc
	jr c, .exempt
.applies
	xor a ; z
	ret
.curse
	; Curse targets the foe only when its user is a Ghost type; otherwise
	; it is a self-targeting stat move.
	pop hl
	pop de
	pop bc
	call SwitchTurn
	ld a, GHOST
	call OpponentIsType ; is the user a Ghost?
	call SwitchTurn
	jr z, .applies
.exempt
	or 1 ; nz
	ret

PressureExemptEffects:
	db EFFECT_DEFENSE_UP_3
	db EFFECT_SP_ATK_UP_3
	db EFFECT_COSMIC_POWER
	db EFFECT_RECYCLE
	db EFFECT_ATTACK_UP
	db EFFECT_DEFENSE_UP
	db EFFECT_SPEED_UP
	db EFFECT_SP_ATK_UP
	db EFFECT_SP_DEF_UP
	db EFFECT_ACCURACY_UP
	db EFFECT_EVASION_UP
	db EFFECT_ATTACK_UP_2
	db EFFECT_DEFENSE_UP_2
	db EFFECT_SPEED_UP_2
	db EFFECT_SP_ATK_UP_2
	db EFFECT_SP_DEF_UP_2
	db EFFECT_ACCURACY_UP_2
	db EFFECT_EVASION_UP_2
	db EFFECT_CONVERSION
	db EFFECT_HEAL
	db EFFECT_LIGHT_SCREEN
	db EFFECT_MIST
	db EFFECT_FOCUS_ENERGY
	db EFFECT_REFLECT
	db EFFECT_SUBSTITUTE
	db EFFECT_SPLASH
	db EFFECT_HEAL_BELL
	db EFFECT_PROTECT
	db EFFECT_ENDURE
	db EFFECT_SAFEGUARD
	db EFFECT_BATON_PASS
	db EFFECT_MORNING_SUN
	db EFFECT_SYNTHESIS
	db EFFECT_MOONLIGHT
	db EFFECT_BELLY_DRUM
	db EFFECT_TELEPORT
	db EFFECT_DEFENSE_CURL
	db EFFECT_BULK_UP
	db EFFECT_CALM_MIND
	db EFFECT_DRAGON_DANCE
	db EFFECT_HONE_CLAWS
	db EFFECT_SHELL_SMASH
	db EFFECT_ROOST
	db EFFECT_BANEFUL_BUNKER
	db EFFECT_QUIVER_DANCE
	db EFFECT_WORK_UP
	db EFFECT_WISH
	db EFFECT_CONVERSION2 ; this game keeps the Gen II-IV self-targeting Conversion 2
	db EFFECT_DESTINY_BOND
	db EFFECT_SLEEP_TALK
	db EFFECT_METRONOME
	db EFFECT_STICKY_WEB ; foe-side hazard without forced Pressure
	db EFFECT_SPIDER_WEB
	db EFFECT_BIDE
	db -1
MoldBreakerAbility:
	ld hl, NotifyMoldBreakerText
	jr NotificationAbilities
UnnerveAbility:
	ld hl, NotifyUnnerveText
	jr NotificationAbilities
NeutralizingGasAbility:
	ld a, 1
	ld [wNeutralizingGasActive], a
	ld hl, NotifyNeutralizingGasText
	; fallthrough
NotificationAbilities:
	push hl
	call ShowAbilityBannerBrief
	pop hl
	jp StdBattleTextbox

TraceAbility:
; Doubles: copy a random foe's traceable ability, or wait as in singles.
	ld a, [wDoubleBattle]
	and a
	jr z, TraceLoadedFoe
	farcall DB_UserPosition
	ld b, a
	and 1
	xor 1
	ld c, a ; the left foe
	call .traceable
	jr nc, .right_only
	ld a, c
	xor 2
	call .traceable_a
	jr nc, .run ; only the left one
	push bc
	call BattleRandom
	pop bc
	and 2
	xor c
	ld c, a
	jr .run
.right_only
	ld a, c
	xor 2
	ld c, a
	call .traceable
	jr nc, TraceLoadedFoe
.run
	ld hl, TraceLoadedFoe
	jp RunWithAbilityPair

.traceable
; carry if position c holds a live foe with a traceable ability
	ld a, c
.traceable_a
	push bc
	farcall_a DB_EffectiveAbilityAt
	pop bc
	and a
	ret z ; nc
	call AbilityCanBeTraced
	scf
	ret z
	and a
	ret

TraceLoadedFoe:
	; An untraceable ability leaves the search pending; No Ability ends it.
	call GetUserSide
	call ReadItemStateFlags
	res 4, b
	call WriteItemStateFlags
	call GetOpponentAbility
	and a
	ret z
	call AbilityCanBeTraced
	jr z, .copy
	call GetUserSide
	call ReadItemStateFlags
	set 4, b
	jp WriteItemStateFlags
.copy
	push af
	call BeginAbility
	call ShowAbilityActivation
	call ShowEnemyAbilityActivation
	pop af
	push af
	call ShowAbilityReplacement
	call BannerHoldAndDismiss
	; announce the traced ability AFTER the banners (the banner GFX
	; clobbers wStringBuffer1, so buffer the name here, not earlier)
	pop af
	push af
	ld b, a
	call AbilityBufferAbilityName
	ld hl, TraceActivationText
	call StdBattleTextbox
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVarAddr
	pop af
	ld [hl], a
	jp RunEntryAbilitiesInner

RunPendingTraceUpdatesBoth:
	ldh a, [hBattleTurn]
	push af
	call SetPlayerTurn
	call .side
	call SetEnemyTurn
	call .side
	pop af
	ldh [hBattleTurn], a
	ret
.side
	call UserHasFainted
	ret z
	call GetTrueUserAbility
	cp TRACE
	ret nz
	call GetUserSide
	call ReadItemStateFlags
	bit 4, b
	ret z
	jp TraceAbility

ImposterAbility:
; BattleCommand_Transform plays the animation. Doubles: only the foe opposite
; can be copied.
	ld a, [wDoubleBattle]
	and a
	jr z, .transform
	farcall DB_UserPosition
	ld b, a
	xor 1
	ld c, a
	push bc
	farcall_a DB_IsActive
	pop bc
	ret z
	ld hl, .transform
	jp RunWithAbilityPair
.transform
	; Fails silently if the target can't be copied.
	farcall CheckTransformFails
	ret nz
	call ShowAbilityBannerBrief
	; $ff: never a move animation ID (MOVE_TABLE_MINIMUM_RESERVED_INDEX), so
	; it can't be mistaken for the one usedmovetext leaves here
	ld a, $ff
	ld [wTempByteValue], a
	farcall BattleCommand_Transform
	xor a
	ld [wTempByteValue], a
	jp EndAbility

; Lasts 5 turns, consistent with Generation VI.
DrizzleAbility:
	ld a, WEATHER_RAIN
	ld hl, DownpourText
	jr WeatherAbility
DroughtAbility:
	ld a, WEATHER_SUN
	ld hl, SunGotBrightText
	jr WeatherAbility
SandStreamAbility:
	ld a, WEATHER_SANDSTORM
	ld hl, SandstormBrewedText
	jr WeatherAbility
SnowWarningAbility:
	ld a, WEATHER_HAIL
	ld hl, ItStartedToHailText
	; fallthrough
WeatherAbility:
	ld b, a
	ld a, [wBattleWeather]
	and WEATHER_TYPE_MASK
	cp b
	ret z ; don't re-activate it
	push hl
	push bc
	call ShowAbilityBannerBrief
	pop bc
	ld a, b
	call SetBattleWeatherPreservingSuppression
	call SetWeatherDurationFromUserItem
	pop hl
	call StdBattleTextbox
	; show the weather itself, right after the "it started" text
	ld a, [wBattleWeather]
	and WEATHER_TYPE_MASK
	ld b, a
	; fallthrough

PlayWeatherAbilityAnim:
; b = WEATHER_*. Play that weather's full-screen effect animation once.
	ld a, b
	cp WEATHER_RAIN
	ld de, RAIN_DANCE
	jr z, PlayWeatherAnimDE
	cp WEATHER_SUN
	ld de, SUNNY_DAY
	jr z, PlayWeatherAnimDE
	cp WEATHER_SANDSTORM
	ld de, ANIM_IN_SANDSTORM
	jr z, PlayWeatherAnimDE
	ld de, ANIM_IN_HAIL ; WEATHER_HAIL
	; fallthrough

PlayWeatherAnimDE:
; de = animation id. Play it full-screen.
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	xor a
	ld [wNumHits], a
	farcall PlayBattleAnim
	ret

PlayPerTurnWeatherAnim::
; Replays rain and sun. Sandstorm and hail animate with their damage.
	ld a, [wBattleWeather]
	; Raw compare (no mask): while Cloud Nine suppresses weather, the
	; suppression bit makes these fail, matching every gameplay check.
	cp WEATHER_RAIN
	ld de, RAIN_DANCE
	jr z, PlayWeatherAnimDE
	cp WEATHER_SUN
	ret nz
	ld de, SUNNY_DAY
	jr PlayWeatherAnimDE

IntimidateAbility:
; One banner, then the Attack drop on each foe.
	xor a
	ld [wIntimidateBannerShown], a
	ld hl, .one
	jp RunForAllFoes
.one
	call OppHasFainted
	ret z
	; does not work against Inner Focus, Own Tempo, Oblivious, Scrappy
	call GetOpponentIgnorableAbility
	ld b, a
	and a
	jr z, .intimidate_ok
	call GetAbilityFlags
	and ABILFLAG_NO_INTIMIDATE
	jr z, .intimidate_ok
	; Buffer the name after the banners, which clobber wStringBuffer1.
	ld a, b
	push af
	call BeginAbility
	ld a, [wIntimidateBannerShown]
	and a
	call z, ShowAbilityActivation
	ld a, 1
	ld [wIntimidateBannerShown], a
	call ShowEnemyAbilityActivation
	call BannerHoldAndDismiss
	pop af
	ld b, a
	call AbilityBufferAbilityName
	ld hl, IntimidateResistedText
	jp StdBattleTextbox

.intimidate_ok
	ld a, [wIntimidateBannerShown]
	and a
	jr nz, .banner_done
	inc a
	ld [wIntimidateBannerShown], a
	call ShowAbilityBannerBrief
.banner_done
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ld b, ATTACK
	call AbilityLowerOppStat
	; Rattled still reacts if Attack was already at -6 (wFailedMessage 3).
	ld a, [wFailedMessage]
	and a
	jr z, .rattled
	cp 3
	jp nz, EndAbility
.rattled
	call SwitchTurn
	call GetTrueUserIgnorableAbility
	cp RATTLED
	ld b, SPEED
	call z, StatUpAbility
	call SwitchTurn
	jp EndAbility

FriskAbility:
	ld hl, .one
	jp RunForAllFoes
.one
	call OppHasFainted
	ret z
	; wEnemyMonItem is in switchable WRAM, unlike wBattleMonItem. Select
	; its bank explicitly so Frisk is safe in every entry/switch context.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wEnemyMonItem)
	ldh [rSVBK], a
	ldh a, [hBattleTurn]
	and a
	ld a, [wEnemyMonItem]
	jr z, .got_item
	ld a, [wBattleMonItem]
.got_item
	ld b, a
	pop af
	ldh [rSVBK], a
	ld a, b
	and a
	ret z ; no item
	; Kept on the stack: the banner can overwrite wNamedObjectIndexBuffer.
	push af
	call ShowAbilityBannerBrief
	pop af
	call AbilityBufferItemName
	ld hl, FriskedItemText
	jp StdBattleTextbox

ScreenCleanerAbility:
	; the other bits are Safeguard, Spikes and Toxic Spikes
	ld a, [wPlayerScreens]
	and (1 << SCREENS_REFLECT) | (1 << SCREENS_LIGHT_SCREEN)
	jr nz, .screens_up
	ld a, [wEnemyScreens]
	and (1 << SCREENS_REFLECT) | (1 << SCREENS_LIGHT_SCREEN)
	ret z
.screens_up
	call ShowAbilityBannerBrief
	ldh a, [hBattleTurn]
	push af
	call .do_it
	call SwitchTurn
	call .do_it
	pop af
	ldh [hBattleTurn], a
	ret

.do_it
	; the text starts with the side's name from wStringBuffer1
	ldh a, [hBattleTurn]
	and a
	ld de, .Your
	jr z, .got_side
	ld de, .Enemy
.got_side
	ld hl, wStringBuffer1
	call CopyName2
	ldh a, [hBattleTurn]
	and a
	ld hl, wPlayerScreens
	jr z, .got_screens
	ld hl, wEnemyScreens
.got_screens
	ld a, [hl]
	push af
	res SCREENS_REFLECT, [hl]
	res SCREENS_LIGHT_SCREEN, [hl]
	and 1 << SCREENS_REFLECT
	jr z, .no_reflect
	ld hl, BattleText_MonsReflectFaded
	call StdBattleTextbox
.no_reflect
	pop af
	and 1 << SCREENS_LIGHT_SCREEN
	ret z
	ld hl, BattleText_MonsLightScreenFell
	jp StdBattleTextbox

.Your:
	db "Your@"
.Enemy:
	db "Enemy@"

SetBattleWeatherFromB::
; For farcalls: b = WEATHER_*.
	ld a, b
	; fallthrough
SetBattleWeatherPreservingSuppression::
; a = WEATHER_*. Keeps the Cloud Nine bit.
	push bc
	ld b, a
	ld a, [wBattleWeather]
	and WEATHER_SUPPRESSED
	or b
	ld [wBattleWeather], a
	pop bc
	ret

SetWeatherDurationFromUserItem::
; b = WEATHER_*. Weather lasts 8 turns when its summoner holds the
; matching weather rock, and 5 turns otherwise.
	ld a, 5
	ld [wWeatherCount], a
	push bc
	call GetUserItem_Core
	ld a, b
	cp HELD_WEATHER_ROCK
	jr nz, .normal_duration
	ld a, c
	pop bc
	cp b
	ret nz
	ld a, 8
	ld [wWeatherCount], a
	ret

.normal_duration
	pop bc
	ret

RefreshWeatherSuppression::
; Recompute whether Cloud Nine is suppressing the weather.
	ld a, [wDoubleBattle]
	and a
	jr z, .singles
	; double battles: any of the four battlers (not just the loaded pair)
	push bc ; TransformCopyAbility keeps its pending flag in c
	farcall DB_FieldCloudNine
	pop bc
	ld hl, wBattleWeather
	res WEATHER_SUPPRESSED_F, [hl]
	ret nc
	set WEATHER_SUPPRESSED_F, [hl]
	ret
.singles
	ld hl, wBattleWeather
	res WEATHER_SUPPRESSED_F, [hl]
	ld a, [wBattleMonHP]
	ld b, a
	ld a, [wBattleMonHP + 1]
	or b
	jr z, .enemy
	call GetPlayerAbilityEffective
	cp CLOUD_NINE
	jr z, .suppress
.enemy
	ld a, [wEnemyMonHP]
	ld b, a
	ld a, [wEnemyMonHP + 1]
	or b
	ret z
	call GetEnemyAbilityEffective
	cp CLOUD_NINE
	ret nz
.suppress
	set WEATHER_SUPPRESSED_F, [hl]
	ret

; ==== Stat change helpers =================================================

StatUpAbility::
; Raise the user's stat b, after showing its banner.
	push bc
	call BeginAbility
	call ShowPotentialAbilityActivation
	ld c, 24
	call DelayFrames
	call EndAbility
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	pop bc
	; fallthrough
AbilityRaiseStat::
; b = stat. Prints the text on success; the generic stat-up
; animation plays from BattleCommand_StatUpMessage itself.
	farcall RaiseStat
	ld a, [wFailedMessage]
	and a
	ret nz
	farcall BattleCommand_StatUpMessage
	ret

AbilityLowerOppStat::
; Lower the opponent's stat b. Respects Mist, skips the 25% AI miss roll.
	push hl
	ld hl, wDisguiseBusted
	set 6, [hl]
	; Marks the whole drop as ability-driven, because the move effect byte is
	; stale here.
	ld hl, wAbilityStatDropFlag
	ld [hl], 1
	pop hl
	farcall AbilityStatDown
AbilityLowerOppStat_Message:
	ld a, [wFailedMessage]
	and a
	jr nz, .done
	farcall BattleCommand_StatDownMessage
.done
	push hl
	ld hl, wAbilityStatDropFlag
	ld [hl], 0
	pop hl
	ret

AbilityLowerOppStatSelfInflicted:
; b = stat. Lowers the holder's own stat; Mist and drop-blocking abilities
; don't apply.
	push hl
	ld hl, wDisguiseBusted
	set 6, [hl] ; resolved here: no substitute recheck in StatDown
	ld hl, wAbilityStatDropFlag
	ld [hl], 1
	pop hl
	ld a, b
	ld [wLoweredStat], a
	farcall StatDownSkipProtect
	jr AbilityLowerOppStat_Message

; ==== Status heal / prevention ============================================

RunStatusHealAbilities::
	call CheckPartnerVeilHeal
	ld hl, StatusHealAbilities
	call GetTrueUserAbility
	jp BattleJumptable

RunStatusHealAbilitiesBoth::
; At move end, cure a status that got past an immunity through Mold Breaker.
	ldh a, [hBattleTurn]
	push af
	call SetPlayerTurn
	call .side
	call SetEnemyTurn
	call .side
	pop af
	ldh [hBattleTurn], a
	ret
.side
	call UserHasFainted
	ret z
	jp RunStatusHealAbilities

RunPostActionAbilityUpdates::
; The move is over: reactivate field abilities and items.
	call RunPendingTraceUpdatesBoth
	call RunFaintAbilities
	jp RunStatusHealAbilitiesBoth

RunHealingItemUpdatesBoth::
; In Speed order. Item handlers expect the holder as the opponent.
	farcall HandleBerserkGene
	; Only roll the Speed tie if both can use an item, to keep the RNG in sync.
	ldh a, [hBattleTurn]
	push af
	call SetPlayerTurn
	call .eligible
	ld b, 0
	jr nc, .enemy_checked
	inc b
.enemy_checked
	push bc
	call SetEnemyTurn
	call .eligible
	pop bc
	jr c, .player_pending
	ld a, b
	and a
	jr z, .restore_turn
	call SetPlayerTurn
	jr .one_item
.player_pending
	ld a, b
	and a
	jr z, .one_item
	call GetResidualFirstSide
	xor 1
	ldh [hBattleTurn], a
	farcall HandleOpponentHealingItems
	call SwitchTurn
.one_item
	farcall HandleOpponentHealingItems
.restore_turn
	pop af
	ldh [hBattleTurn], a
	ret
.eligible
	call OppHasFainted
	jr z, .no
	call GetOpponentItem_Core
	ld a, b
	cp HELD_BERRY
	jr z, .legacy_hp_item
	cp HELD_HEAL_POISON
	jr c, .modern
	cp HELD_HEAL_CONFUSION + 1
	jr nc, .modern
	; A switch or ability change may have lifted Unnerve or Klutz.
	farcall BerryHolderIsUnnerved
	jr nz, .no
	call StackCallOpponentTurn
	jp StatusBerryWouldHeal
.modern
	farcall ModernHPItemEligibleOpp_Core
	ret
.legacy_hp_item
	ld a, [hl]
	cp BERRY_JUICE
	jr z, .threshold
	farcall BerryHolderIsUnnerved
	jr nz, .no
.threshold
	jp BerryThresholdCheck_Core
.no
	and a
	ret

PastelVeilAbility:
	call ImmunityAbility
	; A newly active veil also cures a poisoned partner already in play.
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, [wDBMirror]
	and a
	ret nz ; both allies are already in the status update pair
	farcall DB_UserPosition
	xor 2
	ld b, a
	farcall_a DB_IsActive
	ret z
	ld a, b
	ld c, DBB_MON + DB_MON_STATUS
	farcall_a DB_ReadBlockByte
	bit PSN, a
	ret z
	farcall DB_TargetPosition
	ld c, a
	ld hl, CheckPartnerVeilHeal
	jp RunWithAbilityPair

CheckPartnerVeilHeal:
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	bit PSN, a
	ret z
	call UserHasFainted
	ret z
	call PartnerHasPastelVeil
	ret nz
	call ShowOffPairAbilityBanner
	ld b, 1 << PSN
	push bc
	jr HealStatusAbility.cure

ImmunityAbility:
	ld a, 1 << PSN
	jr HealStatusAbility
WaterVeilAbility:
	ld a, 1 << BRN
	jr HealStatusAbility
MagmaArmorAbility:
	ld a, 1 << FRZ
	jr HealStatusAbility
LimberAbility:
	ld a, 1 << PAR
	jr HealStatusAbility
InsomniaAbility:
VitalSpiritAbility:
	ld a, SLP
	; fallthrough
HealStatusAbility:
	ld b, a
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and b
	ret z ; not afflicted / wrong status
	push bc
	call ShowAbilityBannerBrief
.cure
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	xor a
	ld [hl], a
	pop bc
	; Curing poison also ends Toxic. ALL_STATUS cures land here too, so test the
	; bit.
	ld a, b
	and 1 << PSN
	call nz, .clear_toxic
	; Waking up also ends Nightmare.
	ld a, b
	and SLP
	call nz, .clear_nightmare
	push bc
	call UpdateBattleHuds ; the status goes from the HUD now, not next turn
	pop bc
	ld hl, BecameHealthyText
	; StdBattleTextbox runs the text engine, which clobbers bc; preserve the
	; cured-status mask in b for the stat-recalc checks below.
	push bc
	call StdBattleTextbox
	ldh a, [hBattleTurn]
	and a
	jr nz, .update_enemy
	call UpdateBattleMonInParty
	pop bc
	; The stored stats still include the cured status's penalty.
	ld a, b
	and (1 << PAR) | (1 << BRN) | (1 << FRZ)
	ret z
	farcall CalcPlayerStats
	ret
.update_enemy
	call UpdateEnemyMonInParty
	pop bc
	ld a, b
	and (1 << PAR) | (1 << BRN) | (1 << FRZ)
	ret z
	farcall CalcEnemyStats
	ret

.clear_toxic
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVarAddr
	res SUBSTATUS_TOXIC, [hl]
	farcall ToxicClearUser_Core
	ld hl, wPlayerToxicCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_toxic_count
	ld hl, wEnemyToxicCount
.got_toxic_count
	xor a
	ld [hl], a
	ret

.clear_nightmare
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	res SUBSTATUS_NIGHTMARE, [hl]
	ret

OwnTempoAbility:
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVar
	bit SUBSTATUS_CONFUSED, a
	ret z ; not confused
	call ShowAbilityBannerBrief
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVarAddr
	res SUBSTATUS_CONFUSED, [hl]
	ld hl, ConfusedNoMoreText
	jp StdBattleTextbox

ObliviousAbility:
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVar
	bit SUBSTATUS_IN_LOVE, a
	jr z, .taunt ; not infatuated
	call ShowAbilityBannerBrief
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	res SUBSTATUS_IN_LOVE, [hl]
	ld hl, NoLongerInfatuatedText
	call StdBattleTextbox
.taunt
	; Gen VI onward, Oblivious also ends Taunt (Mold Breaker's Taunt, or
	; Oblivious gained by Skill Swap/Trace while taunted).
	ld hl, wPlayerTauntCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_taunt_count
	ld hl, wEnemyTauntCount
.got_taunt_count
	ld a, [hl]
	and a
	ret z ; not taunted
	ld [hl], 0
	call ShowAbilityBannerBrief
	ld hl, BattleText_ShookOffTheTaunt
	jp StdBattleTextbox

; ==== Status prevention ====
; Called on the attacker's turn. Return carry if the defender's ability blocks
; the status. Must preserve de when not blocking.

PartnerHasPastelVeil:
; z and a = position when the user's partner protects it from poison.
	ld a, [wDoubleBattle]
	and a
	jr nz, .check
	or 1
	ret
.check
	push bc
	farcall DB_UserPosition
	xor 2
	ld b, a
	farcall_a DB_EffectiveAbilityAt
	cp PASTEL_VEIL
	ld a, b
	pop bc
	ret

GetUserPoisonGuard_b::
; Toxic Orb, Baneful Bunker and hazards ignore Mold Breaker.
	call PartnerHasPastelVeil
	jp nz, GetTrueUserAbility_b
	ld b, PASTEL_VEIL
	ret

AbilityPreventsSleep::
	ld hl, .abilities
	jp CheckStatusPrevention
.abilities
	db INSOMNIA, VITAL_SPIRIT, LEAF_GUARD, -1

AbilityPreventsSleepResidual::
; Yawn's sleep isn't part of the move, so ignore the foe's Mold Breaker.
	ld hl, AbilityPreventsSleep.abilities
	call GetOpponentAbility
	jr CheckStatusPrevention.got_ability

AbilityPreventsParalysis::
	ld hl, .abilities
	jr CheckStatusPrevention
.abilities
	db LIMBER, LEAF_GUARD, -1

AbilityPreventsPoison::
	ld hl, .abilities
	call CheckStatusPrevention
	ret c
	ld a, [wDoubleBattle]
	and a
	ret z
	call GetTrueUserAbility
	cp MOLD_BREAKER
	ret z ; nc
	call SwitchTurn
	call PartnerHasPastelVeil
	call SwitchTurn
	jr nz, .allowed
	call ShowOffPairAbilityBanner
	scf
	ret
.allowed
	and a
	ret
.abilities
	db IMMUNITY, PASTEL_VEIL, LEAF_GUARD, -1

AbilityPreventsBurn::
	; Flash Fire also blocks Fire-type status moves (notably Will-O-Wisp).
	; Damaging Fire moves are handled earlier by RunNullificationAbilities.
	call GetOpponentIgnorableAbility
	cp FLASH_FIRE
	jr nz, .ordinary
	; No move caused this burn, so skip the move type check.
	ld a, [wDisguiseBusted + 1]
	bit 6, a
	jr nz, .ordinary
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp FIRE
	jr nz, .ordinary
	call SwitchTurn
	call ShowAbilityBannerBrief
	call FlashFireRaiseHigherAttackStatus
	call SwitchTurn
	scf
	ret
.ordinary
	ld hl, .abilities
	jr CheckStatusPrevention
.abilities
	db WATER_VEIL, THERMAL_EXCHANGE, LEAF_GUARD, -1

AbilityPreventsFreeze::
	ld hl, .abilities
	jr CheckStatusPrevention
.abilities
	db MAGMA_ARMOR, LEAF_GUARD, -1

AbilityPreventsConfusion::
	ld hl, .abilities
	jr CheckStatusPrevention
.abilities
	db OWN_TEMPO, -1

AbilityPreventsAttraction::
	ld hl, .abilities
	jr CheckStatusPrevention
.abilities
	db OBLIVIOUS, -1

CheckStatusPrevention:
; hl = -1-terminated ability list. Carry if the defender's ability matches.
	call GetOpponentIgnorableAbility
.got_ability
	and a
	ret z ; nc
	ld b, a
.loop
	ld a, [hli]
	cp -1
	jr z, .no_match
	cp b
	jr nz, .loop
	; Leaf Guard only protects in harsh sunlight
	cp LEAF_GUARD
	jr nz, .not_leaf_guard
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	jr nz, .no_match
	ld a, b
.not_leaf_guard
	; Thermal Exchange already showed its banner for the Attack boost.
	cp THERMAL_EXCHANGE
	jr z, .prevented_no_banner
	; show the defender's banner
	call ShowEnemyAbilityBannerBrief
.prevented_no_banner
	scf
	ret
.no_match
	and a ; nc
	ret

; ==== End-of-turn abilities ==============================================

RunEndTurnStatusAbility::
; Shed Skin and Hydration act before Leech Seed and status damage.
	call UserHasFainted
	ret z
	call GetTrueUserAbility
	ld hl, EndTurnStatusAbilities
	jp BattleJumptable

RunEndTurnAbilitiesBoth::
; Speed Boost, Bad Dreams, Harvest and Cud Chew share one pass in Speed order.
	ld hl, EndTurnAbilities
	ldh a, [hBattleTurn]
	push af
	push hl
	call GetResidualFirstSide
	ldh [hBattleTurn], a
	pop hl
	push hl
	call .run
	pop hl
	call SwitchTurn
	call .run
	pop af
	ldh [hBattleTurn], a
	ret
.run
	ld a, [wBattleEnded]
	and a
	ret nz
	push hl
	call UserHasFainted
	pop hl
	ret z
	push hl
	call GetTrueUserAbility
	pop hl
	jp BattleJumptable

EndTurnStatusAbilities:
	dbw SHED_SKIN, ShedSkinAbility
	dbw HYDRATION, HydrationAbility
	dbw -1, -1

EndTurnAbilities:
	dbw SPEED_BOOST, SpeedBoostAbility
	dbw BAD_DREAMS, BadDreamsEndTurnAbility
	dbw HARVEST, HarvestAbility
	dbw CUD_CHEW, CudChewAbility
	dbw -1, -1

RunWeatherResidualAbilitiesBoth::
; In Speed order, before Wish, Leftovers and status damage. Doubles run this
; once per pair.
	ld a, [wDoubleBattle]
	and a
	call z, PlayPerTurnWeatherAnim
	ldh a, [hBattleTurn]
	push af
	call GetResidualFirstSide
	and a
	jr nz, .enemy_first
	call SetPlayerTurn
	call .side
	call SetEnemyTurn
	jr .second
.enemy_first
	call SetEnemyTurn
	call .side
	call SetPlayerTurn
.second
	call .side
	pop af
	ldh [hBattleTurn], a
	ret
.side
	ld a, [wBattleEnded]
	and a
	ret nz
	call UserHasFainted
	ret z
	farcall HandleWeatherChip
	ld a, [wBattleEnded]
	and a
	ret nz
	call UserHasFainted
	ret z
	ld hl, WeatherResidualAbilities
	call GetTrueUserAbility
	call BattleJumptable
	farcall CheckResidualFaint
	ret

WeatherResidualAbilities:
	dbw RAIN_DISH, RainDishAbility
	dbw ICE_BODY, IceBodyAbility
	dbw DRY_SKIN, DrySkinAbility
	dbw SOLAR_POWER, SolarPowerAbility
	dbw -1, -1

BadDreamsEndTurnAbility:
; Resolve the sleeping victim's knockout before the next holder acts.
	ld hl, .one
	jp RunForAllFoes
.one
	call OppHasFainted
	ret z
	ldh a, [hBattleTurn]
	push af
	call BadDreamsAbility
	call SwitchTurn
	farcall CheckResidualFaint
	pop af
	ldh [hBattleTurn], a
	ret

RunForAllFoes:
; Run the ability in hl for each living foe.
	ld a, [wDoubleBattle]
	and a
	jp z, _hl_
	push hl
	farcall DB_UserPosition
	ld b, a
	and 1
	xor 1
	ld c, a
	pop hl
	push bc
	push hl
	call .try
	pop hl
	pop bc
	inc c
	inc c
.try
	push hl
	ld a, c
	farcall_a DB_IsActive
	pop hl
	ret z
	; fallthrough

RunWithAbilityPair:
; Run hl with user b and target c, then restore the loaded pair.
	ldh a, [hBattleTurn]
	push af
	ld a, [wDBTmpUser]
	push af
	ld a, [wDBTmpTarget]
	push af
	ld a, [wDBLoadedPlayer]
	ld d, a
	ld a, [wDBLoadedEnemy]
	ld e, a
	ld a, [wDBMirror]
	bit DB_MIRROR_PLAYER_AREA_F, a
	jr nz, .reverse
	ld a, d
	cp DB_NO_POSITION
	jr nz, .save
.reverse
	ld d, e
	ld a, [wDBLoadedPlayer]
	ld e, a
.save
	push de
	push hl
	farcall DB_LoadPair
	pop hl
	call _hl_
	pop bc
	farcall DB_LoadPair
	pop af
	ld [wDBTmpTarget], a
	pop af
	ld [wDBTmpUser], a
	pop af
	ldh [hBattleTurn], a
	ret

GetResidualFirstSide::
; a = first side for residual effects (0 player, 1 enemy). Trick Room reverses
; it.
	push bc
	call CompareSpeedsWithAbilities
	ld b, 0
	jr z, .tie
	jr nc, .done
	inc b
	jr .done
.tie
	call BattleRandom
	and 1
	ld b, a
	; Both games of a link battle draw the same number but see the sides swapped.
	ld a, [wLinkMode]
	and a
	jr z, .done
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr nz, .done
	ld a, b
	xor 1
	ld b, a
.done
	ld a, b
	pop bc
	ret

SpeedBoostAbility:
	; No Speed Boost on the turn the holder entered after its side had acted.
	ld hl, wPlayerFirstImpressionFresh
	ldh a, [hBattleTurn]
	and a
	jr z, .got_freshness
	inc hl ; wEnemyFirstImpressionFresh
.got_freshness
	ld a, [hl]
	and a
	ret nz
	call BeginAbility
	ld b, SPEED
	call StatUpAbility
	jp EndAbility

ShedSkinAbility:
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and a
	ret z
	; One-in-three chance to proc (Gen V onward).
	ld a, 3
	call BattleRandomRange
	and a
	ret nz
	jr HealAllStatusAbility

HydrationAbility:
	ld a, [wBattleWeather]
	cp WEATHER_RAIN
	ret nz
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and a
	ret z
	; fallthrough
HealAllStatusAbility:
	ld a, ALL_STATUS
	jp HealStatusAbility

RainDishAbility:
	ld a, [wBattleWeather]
	cp WEATHER_RAIN
	ret nz
	jr Heal16thAbility

IceBodyAbility:
	ld a, [wBattleWeather]
	cp WEATHER_HAIL
	ret nz
	; fallthrough
Heal16thAbility:
; Heal 1/16 max HP, if not already at full HP.
	call CheckUserFullHP
	ret z
	call ShowAbilityBannerBrief
	farcall GetEighthMaxHP
	; halve for 1/16, minimum 1
	srl b
	rr c
	ld a, c
	or b
	jr nz, .got_amount
	inc c
.got_amount
	call AbilityRestoreUserHP
	ld hl, RegainedHealthText
	call StdBattleTextbox
	jp EndAbility

DrySkinAbility:
	ld a, [wBattleWeather]
	cp WEATHER_RAIN
	jr z, .heal
	cp WEATHER_SUN
	ret nz
	; hurt 1/8 in sun
	call ShowAbilityBannerBrief
	farcall GetEighthMaxHP
	farcall SubtractHPFromUser
	ld hl, IsHurtText
	call StdBattleTextbox
	jp EndAbility
.heal
	call CheckUserFullHP
	ret z
	call ShowAbilityBannerBrief
	farcall GetEighthMaxHP
	call AbilityRestoreUserHP
	ld hl, RegainedHealthText
	call StdBattleTextbox
	jp EndAbility

SolarPowerAbility:
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	ret nz
	call ShowAbilityBannerBrief
	farcall GetEighthMaxHP
	farcall SubtractHPFromUser
	ld hl, IsHurtText
	call StdBattleTextbox
	jp EndAbility

BadDreamsAbility:
	; only if the opponent is asleep
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and SLP
	ret z
	call OppHasFainted
	ret z
	; Magic Guard prevents indirect damage from opposing abilities.
	call GetOpponentAbility
	cp MAGIC_GUARD
	ret z
	call ShowAbilityBannerBrief
	call SwitchTurn
	farcall GetEighthMaxHP
	farcall SubtractHPFromUser
	ld hl, TormentedText
	call StdBattleTextbox
	call SwitchTurn
	jp EndAbility

; ==== Post-battle abilities ==============================================

RunPostBattleAbilities::
; Party-wide Pickup / Honey Gather / Natural Cure.
	ld a, [wPartyCount]
	and a
	ret z
	xor a
.loop
	push af
	ld [wCurPartyMon], a
	; skip eggs: the party struct holds an Egg's real species, only
	; wPartySpecies says EGG
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld a, [hl]
	cp EGG
	jr z, .next
	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld a, [hl]
	ld c, a
	ld a, MON_PERSONALITY
	call GetPartyParamLocation
	ld b, [hl]
	call GetAbility
	ld a, b
	cp NATURAL_CURE
	jr z, .natural_cure
	cp PICKUP
	jr z, .pickup
	cp HONEY_GATHER
	jr z, .honey_gather
.next
	pop af
	inc a
	ld hl, wPartyCount
	cp [hl]
	jr c, .loop
	ret

.natural_cure
	ld a, MON_STATUS
	call GetPartyParamLocation
	xor a
	ld [hl], a
	jr .next

.pickup
	; 10% chance to pick up an item, if not holding one
	ld a, MON_ITEM
	call GetPartyParamLocation
	ld a, [hl]
	and a
	jr nz, .next
	ld a, 10
	call BattleRandomRange
	and a
	jr nz, .next
	push hl
	call GetRandomPickupItem
	pop hl
	ld [hl], a
	jr .next

.honey_gather
	; (level + 9) / 2 percent chance, floored to nearest 5%, to find honey
	ld a, MON_ITEM
	call GetPartyParamLocation
	ld a, [hl]
	and a
	jr nz, .next
	push hl
	ld a, 20
	call BattleRandomRange
	inc a
	ld c, a
	ld a, MON_LEVEL
	call GetPartyParamLocation
	ld a, [hl]
	add 9
	call SimpleDivide
	pop hl
	; chance = floor((level + 9) / 10) * 5%
	ld a, b
	cp 10
	jr c, .next
	ld a, GOLD_BERRY ; no honey item; closest sweet treat
	ld [hl], a
	jr .next

GetRandomPickupItem:
; out: a = item
	ld a, 10
	call BattleRandomRange
	push hl
	ld hl, .items
	push bc
	ld c, a
	ld b, 0
	add hl, bc
	pop bc
	ld a, [hl]
	pop hl
	ret

.items
	db BERRY
	db GOLD_BERRY
	db SUPER_POTION
	db FULL_HEAL
	db ETHER
	db REVIVE
	db RARE_CANDY
	db NUGGET
	db MAX_POTION
	db ELIXER

RunNullificationAbilities::
; Runs at the end of BattleCommand_Stab: nullification, then ability damage
; modifiers. The AI also uses it to predict damage, so every side effect must
; check wAIDamagePrediction.
	ld a, [wAIDamagePrediction]
	and a
	jr nz, .prediction
	; clear a stale Disguise flag from a move that missed
	ld hl, wDisguiseBusted + 1
	res 7, [hl]
	; An unreachable target absorbs nothing.
	call TargetEvadesTryHitAbilities
	jp c, RunDamageModifiers
.prediction
	; Grass types block Stun Spore here, unless Sap Sipper absorbs it.
	call GrassBlocksCurrentPowder
	ret c
	call CheckAirBalloonImmunity
	ret c
	call .CheckNullification
	ret c ; nullified
	jp RunDamageModifiers

.CheckNullification:
	call GetOpponentIgnorableAbility
	and a
	ret z
	ld b, a
	ld a, [wTypeModifier]
	and $7f
	ld a, b
	jr nz, .not_immune
	; Absorbers resolve before type immunity; Levitate and Disguise after it.
	cp LEVITATE
	jr z, .not_immune_done
	cp DISGUISE
	jr z, .not_immune_done
.not_immune
	cp DISGUISE
	jr nz, .not_disguise
	; Status moves never bust Disguise.
	push bc
	call GetMoveCategory
	cp CATEGORIZE_STATUS
	pop bc
	jp nz, DisguiseBlock
.not_immune_done
	and a ; nc: not nullified
	ret
.not_disguise
	ld b, a
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	ld c, a
	ld hl, NullificationAbilities
.loop
	ld a, [hli]
	cp -1
	jr z, .list_abilities ; type table exhausted; try move-list blockers
	cp b
	jr nz, .next
	ld a, [hli]
	cp c
	jr z, .found
	inc hl
	inc hl
	jr .loop
.next
	inc hl
	inc hl
	inc hl
	jr .loop
.found
	; wTypeModifier alone doesn't cancel damage that is already calculated
	xor a
	ld [wTypeModifier], a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	; AI prediction: damage is already 0, so skip the live effects.
	ld a, [wAIDamagePrediction]
	and a
	scf ; nullified
	ret nz
	; run the absorb effect on the defender's side
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call SwitchTurn
	push hl
	call ShowAbilityBannerBrief
	pop hl
	call _hl_
	call SwitchTurn
	; flag the miss AFTER the effect (the stat-up helpers clear it)
	ld a, 1
	ld [wAttackMissed], a
	scf ; nullified
	ret

.list_abilities
	; Soundproof / Bulletproof / Wind Rider block whole move classes
	ld a, b
	push af
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	call GetMoveIndexFromID
	ld b, h
	ld c, l
	pop af
	ld de, 2
	cp SOUNDPROOF
	ld hl, SoundMoves
	jr z, .try_block
	cp BULLETPROOF
	ld hl, BallBombMoves
	jr z, .try_block
	cp WIND_RIDER
	jr nz, .no_block
	; Wind Rider also raises Attack when it blocks
	ld hl, WindMoves
	call IsInHalfwordArray
	jr nc, .no_block
	ld hl, AbsorbRaiseAttack
	jr .do_block
.try_block
	call IsInHalfwordArray
	jr nc, .no_block
	ld hl, AbsorbNothing
.do_block
	xor a
	ld [wTypeModifier], a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	; AI prediction: damage zeroed above; skip banner, effect and miss flag.
	ld a, [wAIDamagePrediction]
	and a
	scf ; blocked
	ret nz
	call SwitchTurn
	push hl
	call ShowAbilityBannerBrief
	pop hl
	call _hl_
	call SwitchTurn
	ld a, 1
	ld [wAttackMissed], a
	scf ; blocked
	ret
.no_block
	and a ; nc
	ret

; ==== Ability-aware switch AI cores (farcalled from engine/battle/ai/switch.asm)

AISwitchAbilityAwareness:
; carry if the current trainer class has SWITCH_ABILITIES.
; Preserves bc, de. Clobbers a, hl.
	push bc
	ld hl, TrainerClassAttributes + TRNATTR_AI_ITEM_SWITCH
	; Battle Tower uses the first trainer class, like AI_SwitchOrTryItem
	ld a, [wInBattleTowerBattle]
	and a
	jr nz, .got_attr
	ld a, [wTrainerClass]
	dec a
	ld bc, NUM_TRAINER_ATTRIBUTES
	call AddNTimes
.got_attr
	ld a, BANK(TrainerClassAttributes)
	call GetFarByte
	pop bc
	bit SWITCH_ABILITIES_F, a
	scf
	ret nz
	and a ; nc
	ret

AIActiveEnemyAbilityNullifiesTypeFar::
; c = player's move type. Carry if the enemy's ability nullifies it.
	call AISwitchAbilityAwareness
	jr nc, .no
	ld a, [wPlayerAbility]
	cp MOLD_BREAKER
	jr z, .no
	push bc
	call GetEnemyAbilityEffective
	pop bc
	ld b, a
	jp AbilityNullifiesType
.no
	and a ; nc
	ret

AIPlayerAbilityNullifiesTypeFar::
; c = enemy's move type. Carry if the player's ability nullifies it.
	call AISwitchAbilityAwareness
	jr nc, .no
	ld a, [wEnemyAbility]
	cp MOLD_BREAKER
	jr z, .no
	push bc
	call GetPlayerAbilityEffective
	pop bc
	ld b, a
	jp AbilityNullifiesType
.no
	and a ; nc
	ret

AIPartyIndexAbilityNullifiesTypeFar::
; d = OT party index, c = move type. Carry if that mon's ability nullifies it.
	call AISwitchAbilityAwareness
	jr nc, .no
	ld a, [wPlayerAbility]
	cp MOLD_BREAKER
	jr z, .no
	ld a, d
	ld hl, wOTPartyMon1
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	pop bc
	push bc ; save c = move type
	ld c, [hl] ; species id
	ld de, MON_PERSONALITY
	add hl, de
	ld b, [hl] ; personality
	call GetAbility ; out: b = ability (clobbers c)
	pop de ; e = saved move type
	ld c, e
	jp AbilityNullifiesType
.no
	and a ; nc
	ret

AIScoredMoveFails_Core::
; AI: carry if the player's ability or typing blocks the scored move (priority
; shields, Prankster vs. Dark, powder, sound, wind, absorbed status moves).
	call GetMoveCategory
	cp CATEGORIZE_STATUS
	jr nz, .priority
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_CURSE
	jr z, .curse
	cp EFFECT_PERISH_SONG
	jr z, .priority ; global song: priority shields apply, Dark typing doesn't
	ld hl, AIFoeTargetedStatusEffects
	ld de, 1
	call IsInArray
	ret nc ; self, side or field move: nothing here applies
.aimed_at_player
	call GrassBlocksCurrentPowder
	ret c
	call GetTrueUserAbility
	cp PRANKSTER
	jr nz, .no_prankster
	ld a, DARK
	call OpponentIsType
	jr z, .fails
.no_prankster
	call GetOpponentIgnorableAbility
	ld b, a
	ld hl, SoundMoves
	cp SOUNDPROOF
	jr z, .in_list
	ld hl, WindMoves
	cp WIND_RIDER
	jr z, .in_list
	ld hl, PowderMoves
	cp OVERCOAT
	jr z, .in_list
	cp LEVITATE
	jr z, .priority ; Levitate doesn't stop status moves
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	ld c, a
	call AbilityNullifiesType ; b = ability, c = move type
	ret c
	jr .priority
.in_list
	call CurrentMoveInList
	ret c
.priority
	call FindPriorityShield
	ret nc
.check_priority
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld e, a
	farcall GetMovePriority_e
	ld d, e ; base priority
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld b, a ; move id
	call GetTrueUserAbility
	ld c, a
	ldh a, [hBattleTurn]
	ld e, a ; whose move it is
	call AbilityCompareMovePriority.Adjust
	ld a, d
	cp BASE_PRIORITY + 1
	ccf ; carry if the move has raised priority
	ret
.curse
	; Only a Ghost's Curse is aimed at the foe.
	call SwitchTurn
	ld a, GHOST
	call OpponentIsType ; z if the user is a Ghost type
	call SwitchTurn
	jr z, .aimed_at_player
	and a
	ret
.fails
	scf
	ret

AIFoeTargetedStatusEffects:
; Status effects aimed at the foe.
	db EFFECT_SLEEP
	db EFFECT_POISON
	db EFFECT_TOXIC
	db EFFECT_PARALYZE
	db EFFECT_BURN
	db EFFECT_CONFUSE
	db EFFECT_SWAGGER
	db EFFECT_ATTRACT
	db EFFECT_YAWN
	db EFFECT_LEECH_SEED
	db EFFECT_ATTACK_DOWN
	db EFFECT_DEFENSE_DOWN
	db EFFECT_SPEED_DOWN
	db EFFECT_ACCURACY_DOWN
	db EFFECT_EVASION_DOWN
	db EFFECT_ATTACK_DOWN_2
	db EFFECT_DEFENSE_DOWN_2
	db EFFECT_SPEED_DOWN_2
	db EFFECT_FORCE_SWITCH
	db EFFECT_DISABLE
	db EFFECT_ENCORE
	db EFFECT_TAUNT
	db EFFECT_TORMENT
	db EFFECT_SPITE
	db EFFECT_FORESIGHT
	db EFFECT_LOCK_ON
	db EFFECT_MIMIC
	db EFFECT_MIRROR_MOVE
	db EFFECT_PSYCH_UP
	db EFFECT_PAIN_SPLIT
	db EFFECT_SKILL_SWAP
	db EFFECT_TRICK
	db EFFECT_DEFOG
	db EFFECT_CONVERSION2
	db EFFECT_MEAN_LOOK
	db EFFECT_NIGHTMARE
	db EFFECT_SKETCH
	db EFFECT_TRANSFORM
	db -1

AbilityNullifiesType::
; b = ability, c = move type. Carry if immune. Preserves bc and de.
	push hl
	ld hl, NullificationAbilities
.loop
	ld a, [hli]
	cp -1
	jr z, .no
	cp b
	jr z, .match_ability
	inc hl ; skip type
	inc hl ; skip handler
	inc hl
	jr .loop
.match_ability
	ld a, [hli] ; type
	inc hl ; skip handler
	inc hl
	cp c
	jr nz, .loop
	scf
	jr .done
.no
	and a
.done
	pop hl
	ret

NullificationAbilities:
; ability, move type, handler
	db VOLT_ABSORB, ELECTRIC
	dw AbsorbHealQuarter
	db LIGHTNING_ROD, ELECTRIC
	dw AbsorbRaiseSpAtk
	db MOTOR_DRIVE, ELECTRIC
	dw AbsorbRaiseSpeed
	db WATER_ABSORB, WATER
	dw AbsorbHealQuarter
	db STORM_DRAIN, WATER
	dw AbsorbRaiseSpAtk
	db DRY_SKIN, WATER
	dw AbsorbHealQuarter
	db FLASH_FIRE, FIRE
	dw FlashFireRaiseHigherAttack
	db SAP_SIPPER, GRASS
	dw AbsorbRaiseAttack
	db LEVITATE, GROUND
	dw AbsorbNothing
	db -1

AbsorbHealQuarter:
	call CheckUserFullHP
	ret z ; immune, but nothing to heal
	farcall GetQuarterMaxHP
	call AbilityRestoreUserHP
	ld hl, RegainedHealthText
	jp StdBattleTextbox

AbsorbRaiseSpAtk:
	ld b, SP_ATTACK
	jr AbsorbRaiseStat
AbsorbRaiseSpeed:
	ld b, SPEED
	jr AbsorbRaiseStat
AbsorbRaiseAttack:
	ld b, ATTACK
AbsorbRaiseStat:
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	jp AbilityRaiseStat

AbsorbNothing:
	ret

FlashFireRaiseHigherAttack:
; Flash Fire here raises the higher of Attack and Sp. Atk by one stage. Ties
; go to Sp. Atk.
	ld hl, wBattleMonAttack
	ld de, wBattleMonSpclAtk
	ldh a, [hBattleTurn]
	and a
	jr z, .compare
	ld hl, wEnemyMonAttack
	ld de, wEnemyMonSpclAtk
.compare
	ld c, 2
	call CompareBytes ; carry if Special Attack < Attack
	ld b, SP_ATTACK
	jr nc, .raise
	ld b, ATTACK
.raise
	jp AbsorbRaiseStat

FlashFireRaiseHigherAttackStatus:
; Will-O-Wisp is mid-status-effect; preserve its caller's failure state.
	ld a, [wAttackMissed]
	ld b, a
	ld a, [wEffectFailed]
	ld c, a
	push bc
	call FlashFireRaiseHigherAttack
	pop bc
	ld a, b
	ld [wAttackMissed], a
	ld a, c
	ld [wEffectFailed], a
	ret

CheckPlayerMoveRestrictions_Core:
; b = selected move. Carry and hl = reason text if it can't be selected.
	ld a, [wPlayerGigaHammerLock]
	and a
	jr z, .not_giga_locked
	cp b
	jr z, .torment_blocked
.not_giga_locked
	push bc
	callfar GetUserItem
	ld a, b
	cp HELD_ASSAULT_VEST
	jr nz, .no_vest
	ld a, [hl]
	call AbilityBufferItemName
	pop bc
	ld l, b
	ld a, MOVE_CATEGORY
	call GetMoveAttribute
	cp CATEGORIZE_STATUS
	jr z, .vest_blocked
	jr .taunt
.no_vest
	pop bc
.taunt
	ld a, [wPlayerTauntCount]
	and a
	jr z, .no_taunt
	ld l, b
	ld a, MOVE_CATEGORY
	call GetMoveAttribute
	cp CATEGORIZE_STATUS
	jr z, .taunt_blocked
.no_taunt
	ld a, [wPlayerSubStatus2]
	bit SUBSTATUS_TORMENTED, a
	jr z, .allowed
	ld a, [wLastPlayerMove]
	and a
	jr z, .allowed
	cp b
	jr z, .torment_blocked
.allowed
	and a
	ret
.vest_blocked
	ld hl, BattleText_AssaultVestPreventsMove
	scf
	ret
.taunt_blocked
	ld hl, BattleText_CantUseAfterTaunt
	scf
	ret
.torment_blocked
	ld hl, BattleText_MoveCantBeUsedTwice
	scf
	ret

PlayerMustStruggleExtra_Core:
; Carry if no move is selectable. Runs before the player's turn is set.
	ldh a, [hBattleTurn]
	push af
	xor a
	ldh [hBattleTurn], a
	call .check
	pop bc
	ld a, b
	ldh [hBattleTurn], a
	ret
.check
	ld hl, wBattleMonMoves
	ld de, wBattleMonPP
	ld c, 0
.loop
	ld a, [hl]
	and a
	jr z, .next
	ld b, a
	ld a, [de]
	and PP_MASK
	jr z, .next
	ld a, [wDisabledMove]
	cp b
	jr z, .next
	push bc
	push de
	push hl
	call CheckPlayerMoveRestrictions_Core
	pop hl
	pop de
	pop bc
	jr c, .next
	push bc
	push de
	push hl
	call .choice_allowed
	pop hl
	pop de
	pop bc
	jr c, .next
.legal
	and a
	ret
.next
	inc hl
	inc de
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .loop
	scf
	ret
.choice_allowed
	push bc
	callfar GetUserItem
	ld a, b
	sub HELD_CHOICE_BAND
	cp HELD_CHOICE_SCARF - HELD_CHOICE_BAND + 1
	pop bc
	jr nc, .choice_unlocked
	ld a, [wPlayerChoiceLockedMove]
	and a
	ret z
	cp b
	ret z
	; Mimic or Sketch may have replaced the locked move.
	ld hl, wBattleMonMoves
	ld b, NUM_MOVES
.find_lock
	cp [hl]
	jr z, .choice_blocked
	inc hl
	dec b
	jr nz, .find_lock
.choice_unlocked
	and a
	ret
.choice_blocked
	scf
	ret

LockChoiceMove_Core:
; Using a move locks the holder of a Choice item into it, even if the item
; only arrived this turn (Trick).
	callfar GetUserItem
	ld a, b
	sub HELD_CHOICE_BAND
	cp HELD_CHOICE_SCARF - HELD_CHOICE_BAND + 1
	ret nc
	ldh a, [hBattleTurn]
	and a
	ld a, [wCurMoveNum]
	ld hl, wBattleMonMoves
	ld de, wPlayerChoiceLockedMove
	jr z, .got_user
	ld a, [wCurEnemyMoveNum]
	ld hl, wEnemyMonMoves
	ld de, wEnemyChoiceLockedMove
.got_user
	cp NUM_MOVES
	ret nc
	ld c, a
	ld a, [de]
	and a
	ret nz ; locked already
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld [de], a
	ret

CheckPlayerChoiceLock_Core:
; b = selected move. Carry if a Choice item locks another move.
	push bc
	callfar GetUserItem
	ld a, b
	sub HELD_CHOICE_BAND
	cp HELD_CHOICE_SCARF - HELD_CHOICE_BAND + 1
	jr nc, .not_choice
	ld a, [hl]
	call AbilityBufferItemName
	pop bc
	ld a, [wPlayerChoiceLockedMove]
	and a
	jr z, .set_lock
	cp b
	jr nz, .blocked
	and a
	ret
.set_lock
	ld a, b
	ld [wPlayerChoiceLockedMove], a
	and a
	ret
.not_choice
	pop bc
	xor a
	ld [wPlayerChoiceLockedMove], a
	and a
	ret
.blocked
; a = locked move, b = selected move. Struggle if the locked move is unusable.
	ld c, a
	ld a, [wDisabledMove]
	cp c
	jr z, .must_struggle
	ld hl, wBattleMonMoves
	ld de, wBattleMonPP
	push bc
	ld b, NUM_MOVES
.find_locked
	ld a, [hli]
	cp c
	jr nz, .next_locked
	ld a, [de]
	and PP_MASK
	jr nz, .found_locked
.next_locked
	inc de
	dec b
	jr nz, .find_locked
	; Was the move replaced, or just out of PP? A later copy has its own PP.
	pop bc
	ld a, c
	ld hl, wBattleMonMoves
	ld c, NUM_MOVES
.locked_present
	cp [hl]
	jr z, .must_struggle
	inc hl
	dec c
	jr nz, .locked_present
	; the locked move is gone (e.g. overwritten): drop the lock
	ld a, b
	ld [wPlayerChoiceLockedMove], a
	and a
	ret
.found_locked
	pop bc
	scf
	ret
.must_struggle
	ld hl, STRUGGLE
	call GetMoveIDFromIndex
	ld b, a
	and a
	ret


ResolvePlayerEncoreSlot_Core::
; Find the Encored slot again if the moves changed.
	ld a, [wLastPlayerMove]
	ld b, a
	and a
	jr z, .ended
	ld a, [wCurMoveNum]
	cp NUM_MOVES
	jr nc, .search
	ld e, a
	ld d, 0
	ld hl, wBattleMonMoves
	add hl, de
	ld a, [hl]
	cp b
	jr z, .found
.search
	ld hl, wBattleMonMoves
	ld e, 0
.loop
	ld a, [hli]
	cp b
	jr z, .found
	inc e
	ld a, e
	cp NUM_MOVES
	jr c, .loop
.ended
	ld hl, wPlayerSubStatus5
	res SUBSTATUS_ENCORED, [hl]
	xor a
	ld [wPlayerEncoreCount], a
	ret
.found
	ld a, e
	ld [wCurMoveNum], a
	scf
	ret

HandleEnemyHeldMoveLocks_Core:
	call SetEnemyTurn
	callfar GetUserItem
	ld a, b
	sub HELD_CHOICE_BAND
	cp HELD_CHOICE_SCARF - HELD_CHOICE_BAND + 1
	jr nc, .not_choice
	ld a, [wEnemyChoiceLockedMove]
	and a
	jr nz, .use_locked
.new_choice
	; Pick a legal move before locking. The lock holds even if the move fails.
	call SelectLegalEnemyMove
	ld a, [wCurEnemyMove]
	push af
	ld hl, STRUGGLE
	call GetMoveIDFromIndex
	pop bc
	cp b
	ret z ; forced Struggle must not establish a Choice lock
	ld a, b
	ld [wEnemyChoiceLockedMove], a
	ret
.use_locked
	ld b, a
	call SelectedEnemyMoveWithPP
	jr c, .check_locked
	ld a, c
	cp NUM_MOVES
	jr nz, ForceEnemyStruggle
	; If the locked move was overwritten, release the lock.
	xor a
	ld [wEnemyChoiceLockedMove], a
	jr .new_choice
.check_locked
	ld a, b
	ld [wCurEnemyMove], a
	; Struggle if Taunt or Torment forbids the locked move.
	call EnemyMoveMeetsRestrictions
	ret c
	jr ForceEnemyStruggle
.not_choice
	xor a
	ld [wEnemyChoiceLockedMove], a
	; Klutz/Gas are handled by GetUserItem, including during the scan.
	; Keep the AI's choice whenever it satisfies every active restriction.
SelectLegalEnemyMove:
	ld a, [wCurEnemyMove]
	cp $ff
	ret z ; link partner skipped its turn
	ld b, a
	push bc
	ld hl, STRUGGLE
	call GetMoveIDFromIndex
	pop bc
	cp b
	ret z ; Struggle is always legal
	call SelectedEnemyMoveWithPP
	jr nc, .find_another
	call EnemyMoveMeetsRestrictions
	ret c
.find_another
	call FindLegalEnemyMove
	ret c
	; fallthrough
ForceEnemyStruggle:
	ld hl, STRUGGLE
	call GetMoveIDFromIndex
	ld [wCurEnemyMove], a
	ret

SelectedEnemyMoveWithPP:
; Keep a valid slot so the right copy loses PP.
	ld a, [wCurEnemyMoveNum]
	cp NUM_MOVES
	jr nc, FindEnemyMoveWithPP
	ld c, a ; present but unusable, or no lock?
	ld e, a
	ld d, 0
	ld hl, wEnemyMonMoves
	add hl, de
	ld a, [hl]
	cp b
	jr nz, FindEnemyMoveWithPP
	ld a, [wEnemyDisabledMove]
	cp b
	jr z, .no
	ld hl, wEnemyMonPP
	add hl, de
	ld a, [hl]
	and PP_MASK
	jr z, FindEnemyMoveWithPP ; another copy of this move may still have PP
	scf
	ret
.no
	and a
	ret

FindEnemyMoveWithPP:
; b = move. Carry if usable; otherwise c = its slot, or NUM_MOVES if absent.
	ld hl, wEnemyMonMoves
	ld de, wEnemyMonPP
	ld c, 0
.loop
	ld a, [hli]
	cp b
	jr nz, .next
	ld a, [wEnemyDisabledMove]
	cp b
	jr z, .no
	ld a, [de]
	and PP_MASK
	jr z, .next
	ld a, c
	ld [wCurEnemyMoveNum], a
	ld a, b
	ld [wCurEnemyMove], a
	scf
	ret
.next
	inc de
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .loop
	; Only an absent move returns NUM_MOVES.
	ld hl, wEnemyMonMoves
	ld c, 0
.presence
	ld a, [hli]
	cp b
	jr z, .no
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .presence
.no
	and a
	ret

FindLegalEnemyMove:
; Carry if a usable move was loaded into wCurEnemyMove and wCurEnemyMoveNum.
	ld hl, wEnemyMonMoves
	ld de, wEnemyMonPP
	ld c, 0
.loop
	ld a, [hl]
	and a
	jr z, .next
	ld b, a
	ld a, [wEnemyDisabledMove]
	cp b
	jr z, .next
	ld a, [de]
	and PP_MASK
	jr z, .next
	call EnemyMoveMeetsRestrictions
	jr nc, .next
.usable
	ld a, c
	ld [wCurEnemyMoveNum], a
	ld a, b
	ld [wCurEnemyMove], a
	scf
	ret
.next
	inc hl
	inc de
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .loop
	and a
	ret

EnemyMoveMeetsRestrictions:
; b = move. Carry if Taunt, Torment and the held item allow it.
	ld a, [wEnemyGigaHammerLock]
	and a
	jr z, .not_giga_locked
	cp b
	jr nz, .not_giga_locked
	and a
	ret
.not_giga_locked
	push hl
	push de
	push bc
	push bc
	callfar GetUserItem
	ld a, b
	pop bc
	cp HELD_ASSAULT_VEST
	jr z, .check_status
	ld a, [wEnemyTauntCount]
	and a
	jr z, .torment
.check_status
	ld l, b
	push bc
	ld a, MOVE_CATEGORY
	call GetMoveAttribute
	pop bc
	cp CATEGORIZE_STATUS
	jr z, .blocked
.torment
	ld a, [wEnemySubStatus2]
	bit SUBSTATUS_TORMENTED, a
	jr z, .allowed
	ld a, [wLastEnemyMove]
	and a
	jr z, .allowed
	cp b
	jr z, .blocked
.allowed
	pop bc
	pop de
	pop hl
	scf
	ret
.blocked
	pop bc
	pop de
	pop hl
	and a
	ret

ApplySameTypeAttackBonus::
; STAB with Adaptability. Preserves de.
	call GetTrueUserAbility
	cp ADAPTABILITY
	jp z, DoubleDamage
	jp DamageX1_5

RunDamageModifiers:
; Apply ability modifiers to wCurDamage. Leaves 0 damage at 0.
	ld hl, wCurDamage
	ld a, [hli]
	or [hl]
	ret z
	call GetMoveCategory
	cp CATEGORIZE_STATUS
	ret z
	ld e, a ; e = category
	call ApplyHeldItemDamageModifiers
	; Steely Spirit boosts the partner independently of the user's ability.
	ld a, [wDoubleBattle]
	and a
	jr z, .attacker
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp STEEL
	jr nz, .attacker
	farcall DB_UserPosition
	xor 2
	farcall_a DB_EffectiveAbilityAt
	cp STEELY_SPIRIT
	call z, DamageX1_5

	; ---- attacker's ability ----
.attacker
	call GetTrueUserAbility
	ld d, a
	cp ANALYTIC
	jp z, .analytic
	cp SHEER_FORCE
	jp z, .sheer_force
	cp SNIPER
	jp z, .sniper
	cp RIVALRY
	jp z, .rivalry
	cp TOUGH_CLAWS
	jp z, .tough_claws
	cp IRON_FIST
	jp z, .iron_fist
	cp SHARPNESS
	jp z, .sharpness
	cp RECKLESS
	jp z, .reckless
	cp STEELY_SPIRIT
	jp z, .steely_spirit
	cp MEGA_LAUNCHER
	jp z, .mega_launcher
	cp SAND_FORCE
	jp z, .sand_force
	cp HUGE_POWER
	jp z, .huge_power
	cp GUTS
	jp z, .guts
	cp HUSTLE
	jp z, .hustle
	cp FUR_COAT
	jp z, .fur_coat_body_press
	cp MARVEL_SCALE
	jp z, .marvel_scale_body_press
	cp TECHNICIAN
	jp z, .technician
	cp TINTED_LENS
	jp z, .tinted_lens
	cp STRONG_JAW
	jp z, .strong_jaw
	cp SUPREME_OVERLORD
	jp z, .supreme_overlord
	cp SOLAR_POWER
	jp z, .solar_power
	cp OVERGROW
	ld b, GRASS
	jp z, .pinch_boost
	cp BLAZE
	ld b, FIRE
	jp z, .pinch_boost
	cp TORRENT
	ld b, WATER
	jp z, .pinch_boost
	cp SWARM
	ld b, BUG
	jp z, .pinch_boost
	call CheckAteAbilityBoost
	jp nc, .defender
	call DamageX1_2
	jp .defender

.huge_power
	; Body Press uses Defense instead.
	ld a, e
	and a ; CATEGORIZE_PHYSICAL == 0
	jp nz, .defender
	call CurrentMoveIsBodyPress
	jp z, .defender
	call DoubleDamage
	jp .defender

.guts
	ld a, e
	and a
	jp nz, .defender
	; Body Press doesn't use Attack, so Guts doesn't boost it.
	call CurrentMoveIsBodyPress
	jp z, .defender
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and a
	jp z, .defender
	; ReadOffensiveStat_Core already ignored the user's burn penalty.
	call DamageX1_5
	jp .defender

.hustle
	ld a, e
	and a ; physical?
	jp nz, .defender
	call CurrentMoveIsBodyPress
	jp z, .defender
	call DamageX1_5
	jp .defender

.technician
	call TechnicianBoostsCurrentHit
	jp nc, .defender
	call DamageX1_5
	jp .defender

.tinted_lens
	ld a, [wTypeModifier]
	and $7f
	cp EFFECTIVE
	jp nc, .defender
	call DoubleDamage
	jp .defender

.solar_power
	ld a, e
	cp CATEGORIZE_SPECIAL
	jp nz, .defender
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	jp nz, .defender
	call DamageX1_5
	jp .defender

.pinch_boost
	; 1.5x for the matching type when at 1/3 max HP or less
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp b
	jp nz, .defender
	call CheckUserThirdHP
	jp nc, .defender
	call DamageX1_5
	; fallthrough

.defender
	; ---- defender's ability ----
	call GetOpponentIgnorableAbility
	ld d, a
	cp THICK_FAT
	jp z, .thick_fat
	cp MULTISCALE
	jp z, .multiscale
	cp FUR_COAT
	jp z, .fur_coat
	cp MARVEL_SCALE
	jp z, .marvel_scale
	cp FILTER
	jp z, .filter
	cp SOLID_ROCK
	jp z, .filter
	cp DRY_SKIN
	jp z, .dry_skin
	cp FLUFFY
	jp z, .fluffy
	ret

.thick_fat
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp FIRE
	jp z, HalveDamage
	cp ICE
	jp z, HalveDamage
	ret

.multiscale
	call SwitchTurn
	call CheckUserFullHP
	call SwitchTurn
	ret nz
	jp HalveDamage

.fur_coat
	; Psyshock/Psystrike are special attacks that target physical Defense.
	callfar DefendedStatCategory
	and a
	ret nz
	jp HalveDamage

.marvel_scale
	; A 1.5x Defense boost is equivalent to two-thirds physical damage.
	callfar DefendedStatCategory
	and a
	ret nz
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and a
	ret z
	jp DamageX2_3

.filter
	ld a, [wTypeModifier]
	and $7f
	cp EFFECTIVE + 1
	ret c ; not super effective
	cp SUPER_EFFECTIVE * 2
	jp nc, HalveDamage
	jp DamageX0_75

.dry_skin
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp FIRE
	ret nz
	jp DamageX1_25

.fluffy
	; Contact Fire hits cancel both modifiers before any rounding.
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp FIRE
	jr z, .fluffy_fire
	call CheckContactMove
	ret nc
	jp HalveDamage
.fluffy_fire
	call CheckContactMove
	ret c
	jp DoubleDamage

.strong_jaw
	; x1.5 for biting moves
	push de
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	call GetMoveIndexFromID
	ld b, h
	ld c, l
	ld de, 2
	ld hl, BiteMoves
	call IsInHalfwordArray
	pop de
	jp nc, .defender
	call DamageX1_5
	jp .defender

.supreme_overlord
	; +10% per recorded faint, capped and snapshotted on ability entry.
	push de
	farcall ReadSupremeFallen_Core
	pop de
	and a
	jp z, .defender
	call SupremeOverlordBoost
	jp .defender

.analytic
	; A faster target alone is insufficient while any move is queued.
	ld a, [wDoubleBattle]
	and a
	jr z, .analytic_singles
	farcall DB_UserActsLast
	jp nc, .defender
	jr .analytic_boost
.analytic_singles
	ld a, [wEnemyGoesFirst] ; 0 if the player went first
	ld b, a
	ldh a, [hBattleTurn]
	and a
	jp z, .analytic_player
	; enemy attacker: boost only if the player went first
	ld a, b
	and a
	jp nz, .defender
	jp .analytic_boost
.analytic_player
	; player attacker: boost only if the enemy went first
	ld a, b
	and a
	jp z, .defender
.analytic_boost
	ld a, 130
	call DamagePercent
	jp .defender

.sheer_force
	; Only moves with a removable secondary effect. Self-drops and Thief also use
	; MOVE_CHANCE.
	call CurrentMoveHasSheerForceEffect
	jp nc, .defender
	ld a, 130
	call DamagePercent
	jp .defender

.sniper
	; x1.5 damage on critical hits
	ld a, [wCriticalHit]
	and a
	jp z, .defender
	call DamageX1_5
	jp .defender

.rivalry
	; x1.25 vs the same gender, x0.75 vs the opposite gender
	push de
	call CheckGenderMatchup
	pop de
	and a
	jp z, .rivalry_boost
	dec a
	jp nz, .defender ; genderless involved: no change
	call DamageX0_75
	jp .defender
.rivalry_boost
	call DamageX1_25
	jp .defender

.tough_claws
	; x1.3 for contact moves
	call CheckContactMove
	jp nc, .defender
	ld a, 130
	call DamagePercent
	jp .defender

.iron_fist
	; x1.2 for punching moves
	ld hl, PunchMoves
	call CurrentMoveInList
	jp nc, .defender
	call DamageX1_2
	jp .defender

.sharpness
	; x1.5 for slicing moves
	ld hl, SliceMoves
	call CurrentMoveInList
	jp nc, .defender
	call DamageX1_5
	jp .defender

.mega_launcher
	; x1.5 for pulse moves
	ld hl, PulseMoves
	call CurrentMoveInList
	jp nc, .defender
	call DamageX1_5
	jp .defender

.reckless
	; x1.2 for recoil and crash-damage moves
	; Struggle uses fixed max-HP recoil, which does not qualify.
	push bc
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	ld bc, STRUGGLE
	farcall_a CompareMove
	pop bc
	jp z, .defender
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_RECOIL_HIT
	jp z, .reckless_boost
	cp EFFECT_FLARE_BLITZ
	jp z, .reckless_boost
	cp EFFECT_VOLT_TACKLE
	jp z, .reckless_boost
	cp EFFECT_JUMP_KICK
	jp nz, .defender
.reckless_boost
	call DamageX1_2
	jp .defender

.fur_coat_body_press
	; Body Press attacks with Defense, so Fur Coat applies.
	call CurrentMoveIsBodyPress
	jp nz, .defender
	call DoubleDamage
	jp .defender

.marvel_scale_body_press
	; ... and Marvel Scale x1.5 while the user has a status condition.
	call CurrentMoveIsBodyPress
	jp nz, .defender
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and a
	jp z, .defender
	call DamageX1_5
	jp .defender

.steely_spirit
	; x1.5 for Steel-type moves
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp STEEL
	jp nz, .defender
	call DamageX1_5
	jp .defender

.sand_force
	; x1.3 for Rock/Ground/Steel moves in a sandstorm
	ld a, [wBattleWeather]
	cp WEATHER_SANDSTORM
	jp nz, .defender
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp ROCK
	jp z, .sand_force_boost
	cp GROUND
	jp z, .sand_force_boost
	cp STEEL
	jp nz, .defender
.sand_force_boost
	ld a, 130
	call DamagePercent
	jp .defender

CurrentMoveIsBodyPress:
; z if the current move is Body Press. Preserves bc, de and hl.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_BODY_PRESS
	ret

ApplyHeldItemDamageModifiers:
	farcall ModernDamageItems_Core
	callfar GetUserItem
	ld a, b
	cp HELD_CHOICE_BAND
	jr z, .physical_50
	cp HELD_CHOICE_SPECS
	jr z, .special_50
	cp HELD_EXPERT_BELT
	jr z, .expert_belt
	cp HELD_LIFE_ORB
	jr z, .life_orb
	cp HELD_MUSCLE_BAND
	jr z, .physical_10
	cp HELD_WISE_GLASSES
	jr z, .special_10
	ret
.physical_50
	; Choice Band modifies Attack, which Body Press doesn't use.
	ld a, e
	and a
	ret nz
	call CurrentMoveIsBodyPress
	ret z
	ld a, 150
	jp DamagePercent
.special_50
	ld a, e
	cp CATEGORIZE_SPECIAL
	ret nz
	ld a, 150
	jp DamagePercent
.expert_belt
	ld a, [wTypeModifier]
	and $7f
	cp EFFECTIVE + 1
	ret c
	ld a, 120
	jp DamagePercent
.life_orb
	ld a, 130
	jp DamagePercent
.physical_10
	ld a, e
	and a
	ret nz
	ld a, 110
	jp DamagePercent
.special_10
	ld a, e
	cp CATEGORIZE_SPECIAL
	ret nz
	ld a, 110
	jp DamagePercent

GetMoveCategory::
; a = current move's damage category
	push hl
	ld hl, wPlayerMoveStructCategory
	ldh a, [hBattleTurn]
	and a
	jr z, .got
	ld hl, wEnemyMoveStructCategory
.got
	ld a, [hl]
	pop hl
	ret

GetMoveCategory_b::
	call GetMoveCategory
	ld b, a
	ret

CheckUserThirdHP:
; carry if the user's HP is at 1/3 max or below
	push hl
	push de
	push bc
	ld hl, wBattleMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_hp
	ld hl, wEnemyMonHP
.got_hp
	; bc = HP * 3 (with overflow guard in a)
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	push hl
	ld h, b
	ld l, c
	add hl, bc
	jr c, .no ; HP*2 overflowed; certainly above 1/3
	add hl, bc
	jr c, .no
	ld b, h
	ld c, l
	pop hl
	; compare with max HP: carry if HP*3 <= MaxHP i.e. MaxHP >= HP*3
	ld a, [hli]
	cp b
	jr c, .no_pop
	jr nz, .yes
	ld a, [hl]
	cp c
	jr c, .no_pop
.yes
	scf
	jr .done
.no
	pop hl
.no_pop
	and a
.done
	pop bc
	pop de
	pop hl
	ret

; ---- wCurDamage fraction helpers ----
DamagePercent:
; a = percent. Scales wCurDamage within 1..$ffff, leaving 0 alone. Preserves
; bc, de and hl.
	push hl
	push bc
	push de
	ldh [hMultiplier], a
	xor a
	ldh [hMultiplicand + 0], a
	ld hl, wCurDamage
	ld a, [hli]
	ldh [hMultiplicand + 1], a
	ld a, [hl]
	ldh [hMultiplicand + 2], a
	call Multiply
	ld a, 100
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ld hl, wCurDamage
	ldh a, [hQuotient + 1]
	and a
	jr z, .in_range
	ld a, $ff
	ld [hli], a
	ld [hl], a
	jr .done
.in_range
	ldh a, [hQuotient + 2]
	ld b, a
	ldh a, [hQuotient + 3]
	ld c, a
	or b
	jr nz, .store
	ld a, [hli]
	or [hl]
	dec hl
	jr z, .store
	inc c
.store
	ld a, b
	ld [hli], a
	ld a, c
	ld [hl], a
.done
	pop de
	pop bc
	pop hl
	ret

DamageX2_3:
; Exact floor(2 * wCurDamage / 3), minimum 1. Preserves bc and de.
	push hl
	push bc
	push de
	xor a
	ldh [hMultiplicand + 0], a
	ld hl, wCurDamage
	ld a, [hli]
	ldh [hMultiplicand + 1], a
	ld a, [hl]
	ldh [hMultiplicand + 2], a
	ld a, 2
	ldh [hMultiplier], a
	call Multiply
	ld a, 3
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 2]
	ld b, a
	ldh a, [hQuotient + 3]
	ld c, a
	ld a, b
	or c
	jr nz, .store
	inc c
.store
	ld a, b
	ld [wCurDamage], a
	ld a, c
	ld [wCurDamage + 1], a
	pop de
	pop bc
	pop hl
	ret

DoubleDamage:
	push hl
	ld hl, wCurDamage
	ld a, [hli]
	ld l, [hl]
	ld h, a
	add hl, hl
	jr nc, .store
	ld hl, $ffff
.store
	ld a, h
	ld [wCurDamage], a
	ld a, l
	ld [wCurDamage + 1], a
	pop hl
	ret

DamageX1_5:
	push hl
	push de
	ld hl, wCurDamage
	ld a, [hli]
	ld l, [hl]
	ld h, a
	ld d, h
	ld e, l
	srl d
	rr e
	add hl, de
	jr nc, .store
	ld hl, $ffff
.store
	ld a, h
	ld [wCurDamage], a
	ld a, l
	ld [wCurDamage + 1], a
	pop de
	pop hl
	ret

DamageX1_2:
; Exact 120% multiplier used by -ate abilities, Iron Fist and Reckless.
	ld a, 120
	jp DamagePercent

DamageX1_25:
	push hl
	push de
	ld hl, wCurDamage
	ld a, [hli]
	ld l, [hl]
	ld h, a
	ld d, h
	ld e, l
	srl d
	rr e
	srl d
	rr e
	add hl, de
	jr nc, .store
	ld hl, $ffff
.store
	ld a, h
	ld [wCurDamage], a
	ld a, l
	ld [wCurDamage + 1], a
	pop de
	pop hl
	ret

DamageX0_75:
	push hl
	push de
	ld hl, wCurDamage
	ld a, [hli]
	ld l, [hl]
	ld h, a
	ld d, h
	ld e, l
	srl d
	rr e
	srl d
	rr e
	ld a, l
	sub e
	ld l, a
	ld a, h
	sbc d
	ld h, a
	jr HalveDamage.store_min1

HalveDamage:
	push hl
	push de
	ld hl, wCurDamage
	ld a, [hli]
	ld l, [hl]
	ld h, a
	srl h
	rr l
.store_min1
	ld a, h
	or l
	jr nz, .store
	ld l, 1
.store
	ld a, h
	ld [wCurDamage], a
	ld a, l
	ld [wCurDamage + 1], a
	pop de
	pop hl
	ret

ContraryInvertsSelfDrop::
; Contrary turns the user's own drops into raises. Carry if it did.
	ld a, [wAttackMissed]
	and a
	jr z, .try
	; the move missed or was absorbed
	and a ; nc
	ret
.try
	ld a, [wEffectFailed]
	and a
	jr nz, .no
	call GetOpponentAbility
	cp CONTRARY
	jp z, AbilityProtectsStatDrop.contrary
.no
	and a ; nc
	ret

AbilityProtectsStatDrop::
	farcall ModernClearAmulet_Core
	ret c
; Carry if the target's ability protects wLoweredStat. Shows its banner.
	ld a, [wEntryWebStatDrop]
	and a
	jr z, .move_ability
	call GetOpponentAbility
	jr .got_ability
.move_ability
	call GetOpponentIgnorableAbility
.got_ability
	and a
	ret z ; nc
	ld b, a
	cp MIRROR_ARMOR
	jr z, .mirror_armor
	cp CONTRARY
	jr z, .contrary
	cp CLEAR_BODY
	jr z, .protected
	cp WHITE_SMOKE
	jr z, .protected
	ld a, [wLoweredStat]
	and $f
	ld c, a
	ld a, b
	cp HYPER_CUTTER
	jr nz, .not_atk
	ld a, c
	cp ATTACK
	jr z, .protected
	jr .no
.not_atk
	cp KEEN_EYE
	jr z, .check_acc
	cp MINDS_EYE
	jr nz, .not_acc
.check_acc
	ld a, c
	cp ACCURACY
	jr z, .protected
	jr .no
.not_acc
	cp BIG_PECKS
	jr nz, .no
	ld a, c
	cp DEFENSE
	jr z, .protected
.no
	and a ; nc
	ret
.protected
	call ShowEnemyAbilityBannerBrief
	scf
	ret

.contrary
	; The marker bit stops ContraryCheckRaise from inverting it again.
	call ShowEnemyAbilityBannerBrief
	ld a, [wLoweredStat]
	and $1f
	ld b, a
	ld a, [wLoweredStat]
	or $80
	ld [wLoweredStat], a
	call SwitchTurn
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	call AbilityRaiseStat
	call SwitchTurn
	scf ; the original drop "fails"
	ret

.mirror_armor
	; don't bounce between two Mirror Armors
	ld a, [wDisguiseBusted]
	bit 7, a
	jr nz, .no
	call ShowEnemyAbilityBannerBrief
	; A web has no attacker to reflect the drop to.
	ld a, [wEntryWebStatDrop]
	and a
	jr z, .reflect_drop
	ld b, a
	ldh a, [hBattleTurn]
	and a
	ld a, [wCurBattleMon]
	jr z, .got_web_source
	ld a, [wCurOTMon]
.got_web_source
	inc a
	cp b
	jr nz, .web_blocked
	call UserHasFainted
	jr z, .web_blocked
.reflect_drop
	ld hl, wDisguiseBusted
	set 7, [hl]
	ld a, [wLoweredStat]
	ld b, a ; stat | possible $10 sharp-drop flag
	call StackCallOpponentTurn
	; (defender's perspective from here; ret unswitches)
	call AbilityLowerOppStat
	ld hl, wDisguiseBusted
	res 7, [hl]
	scf
	ret
.web_blocked
	scf
	ret

AbilityImmuneToSandstorm::
	push hl
	farcall ModernGogglesUser_Core
	pop hl
	jr z, WeatherImmune
; Carry if the current turn holder's ability grants sandstorm immunity.
	call GetTrueUserAbility
	cp SAND_VEIL
	jr z, WeatherImmune
	cp SAND_RUSH
	jr z, WeatherImmune
	cp SAND_FORCE
	jr z, WeatherImmune
	jr WeatherImmuneCommon

AbilityImmuneToHail::
	push hl
	farcall ModernGogglesUser_Core
	pop hl
	jr z, WeatherImmune
; Carry if the user's ability blocks hail damage. Slush Rush doesn't.
	call GetTrueUserAbility
	cp ICE_BODY
	jr z, WeatherImmune
	cp SNOW_CLOAK
	jr z, WeatherImmune
	; fallthrough
WeatherImmuneCommon:
	cp OVERCOAT
	jr z, WeatherImmune
	cp MAGIC_GUARD
	jr z, WeatherImmune
	and a ; nc
	ret
WeatherImmune:
	scf
	ret

; ==== Reachability ====
; stab runs before checkhit, so ability hooks must check for Protect and
; semi-invulnerability themselves.

NoGuardOnField_Core::
; Carry if the user's or the target's effective ability is No Guard.
	call GetTrueUserAbility
	cp NO_GUARD
	jr z, .yes
	call GetOpponentAbility
	cp NO_GUARD
	jr z, .yes
	and a
	ret
.yes
	scf
	ret

SemiInvulnerableMiss_Core::
; nz if the target is semi-invulnerable to the current move. Lock-On is
; handled by checkhit.
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	ret z
	push bc
	ld b, a
	call NoGuardOnField_Core
	jr c, .reach_pop
	push hl
	call PoisonTypeUsingToxic
	pop hl
	jr c, .reach_pop
	ld a, b
	pop bc
	; A Phantom Force user sets both bits at once: no move reaches it.
	cp 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	jr z, .miss
	bit SUBSTATUS_FLYING, a
	ld hl, FlyHittingMoves
	jr nz, .check_list
	ld hl, DigHittingMoves
.check_list
	push bc
	call CurrentMoveInList
	pop bc
	jr c, .reach
.miss
	or 1 ; nz
	ret
.reach_pop
	pop bc
.reach
	xor a ; z
	ret

CurrentMoveHitsUnderground_Core::
; Carry if the current move is one that reaches an underground target
; (Earthquake, Magnitude). Farcalled by checkhit's Lock-On rule.
	push bc
	ld hl, DigHittingMoves
	call CurrentMoveInList
	pop bc
	ret

DrainedHPAmount_Core::
; bc = HP drained: half of wCurDamage, or 3/4 for Draining Kiss. At least 1.
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	call GetMoveIndexFromID
	ld a, [wCurDamage]
	ld b, a
	ld a, [wCurDamage + 1]
	ld c, a
	ld a, h
	cp HIGH(DRAINING_KISS)
	jr nz, .half
	ld a, l
	cp LOW(DRAINING_KISS)
	jr nz, .half
	; (3 * damage + 2) >> 2, with the 18-bit sum in a:hl
	ld h, b
	ld l, c
	xor a
	add hl, bc
	adc 0
	add hl, bc
	adc 0
	ld bc, 2
	add hl, bc
	adc 0
	srl a
	rr h
	rr l
	jr .shift_once
.half
	; (damage + 1) >> 1
	ld h, b
	ld l, c
	xor a
	ld bc, 1
	add hl, bc
	adc 0
.shift_once
	srl a
	rr h
	rr l
	ld b, h
	ld c, l
	ld a, b
	or c
	ret nz
	inc c
	ret

PursuitInterceptsSwitch::
; Carry while the opponent is switching out.
	ld hl, wEnemyIsSwitching
	ldh a, [hBattleTurn]
	and a
	jr z, .check
	ld hl, wPlayerIsSwitching
.check
	ld a, [hl]
	rra
	ret

CurrentMoveSkipsAccuracy_Core::
; Carry if the move can't miss. Clobbers bc and hl.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_PURSUIT
	jp z, PursuitInterceptsSwitch
	ld hl, NeverMissMoves
	call CurrentMoveInList
	ret c
	call PoisonTypeUsingToxic
	ret c
	call OpponentIsMinimized
	ret z ; nc
	ld hl, MinimizeBoostMoves
	jp CurrentMoveInList

CurrentMoveDoublesOnMinimize_Core::
; Carry if the current move deals double damage to the minimized target.
; Clobbers bc and hl.
	call OpponentIsMinimized
	ret z ; nc
	ld hl, MinimizeBoostMoves
	jp CurrentMoveInList

PoisonTypeUsingToxic:
; Carry if a Poison type is using Toxic.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_TOXIC
	jr nz, .no
	ld hl, wBattleMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .got_types
	ld hl, wEnemyMonType1
.got_types
	ld a, [hli]
	cp POISON
	jr z, .yes
	ld a, [hl]
	cp POISON
	jr z, .yes
.no
	and a
	ret
.yes
	scf
	ret

OpponentIsMinimized:
; nz if the current move's target used Minimize (clears carry).
	ld hl, wEnemyMinimized
	ldh a, [hBattleTurn]
	and a
	jr z, .got_minimized
	ld hl, wPlayerMinimized
.got_minimized
	ld a, [hl]
	and a
	ret

NeverMissMoves:
; Moves that never miss, but still run checkhit.
	dw WHIRLWIND
	dw ROAR
	dw LOCK_ON
	dw MIND_READER
	dw FORESIGHT
	dw PAIN_SPLIT
	dw DEFOG
	dw YAWN
	dw STRUGGLE
	dw -1

MinimizeBoostMoves:
; Moves that never miss and deal double damage against a minimized target.
	dw STOMP
	dw BODY_SLAM
	dw HEAVY_SLAM
	dw HEAT_CRASH
	dw -1

FlyHittingMoves:
; moves that hit a target using Fly or Bounce
	dw GUST
	dw THUNDER
	dw TWISTER
	dw HURRICANE
	dw SKY_UPPERCUT
	dw -1

DigHittingMoves:
; moves that hit a target using Dig
	dw EARTHQUAKE
	dw MAGNITUDE
	dw -1

TargetEvadesTryHitAbilities:
; Carry if Protect or semi-invulnerability stops the move before ability
; reactions. Preserves bc and de.
	push bc
	push de
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVar
	bit SUBSTATUS_PROTECT, a
	jr z, .reachability
	; King's Shield lets status moves reach the target's abilities.
	farcall KingsShieldAllowsStatus
	ld a, b
	and a
	jr nz, .reachability
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_FORCE_SWITCH
	jr nz, .check_phantom_force
	call GetMoveCategory
	cp CATEGORIZE_STATUS
	jr z, .reachability
.check_phantom_force
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	call GetMoveIndexFromID
	ld a, h
	cp HIGH(PHANTOMFORCE)
	jr nz, .evades
	ld a, l
	cp LOW(PHANTOMFORCE)
	jr nz, .evades
.reachability
	; Lock-On doesn't let Earthquake and co. reach the sky.
	farcall DB_AimedAtOpponent
	jr nz, .no_lock_on
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	bit SUBSTATUS_FLYING, a
	jr z, .reaches
	call CurrentMoveHitsUnderground_Core
	jr nc, .reaches
.no_lock_on
	call SemiInvulnerableMiss_Core
	jr nz, .evades
.reaches
	and a
	jr .done
.evades
	scf
.done
	pop de
	pop bc
	ret

GrassBlocksCurrentPowder:
; Grass types and Safety Goggles block powder, after Sap Sipper.
	push bc
	push hl
	call SwitchTurn
	farcall ModernGogglesUser_Core
	call SwitchTurn
	pop hl
	pop bc
	jr z, .check_powder
	call OpponentIsGrassType
	jr nz, .not_blocked
.check_powder
	push bc
	push hl
	ld hl, PowderMoves
	call CurrentMoveInList
	pop hl
	pop bc
	ret nc
	call GetOpponentIgnorableAbility
	cp SAP_SIPPER
	jr nz, .blocked
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp GRASS
	jr z, .not_blocked
.blocked
	scf
	ret
.not_blocked
	and a
	ret

AbilityPreHitTargetBlock::
; Carry if the move is blocked outright. Must run first in checkhit.
	call GrassBlocksCurrentPowder
	ret c
	; Future Sight's hit has no priority.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_FUTURE_SIGHT
	ret z ; cp equality also clears carry
	; Let Sap Sipper and Wind Rider absorb status moves.
	call AbilityAccuracyMods.status_class_block
	ret c
	; Dark types are immune to foes' Prankster status moves.
	ld a, [wDBMirror]
	and a
	ret nz ; nc
	call GetTrueUserAbility
	cp PRANKSTER
	jr nz, .not_prankster
	farcall UserActionHasPranksterBoost
	jr nz, .not_prankster
	ld a, DARK
	call OpponentIsType
	jr nz, .not_prankster
	scf
	ret
.not_prankster
	; Armor Tail / Queenly Majesty fail increased-priority moves outright.
	; "Priority" is EFFECTIVE priority, counting Prankster/Gale Wings/Triage.
	; fallthrough

AbilityPriorityTargetBlock::
; Priority shields also block Perish Song.
	call FindPriorityShield
	ret nc
	call AbilityAccuracyMods.armor_tail_blocks
	ret nc
	ld a, b
	cp DB_NO_POSITION
	jr nz, .partner
	call ShowEnemyAbilityBannerBrief
	scf
	ret
.partner
	call ShowOffPairAbilityBanner
	scf
	ret

FindPriorityShield:
; Carry if Armor Tail or Queenly Majesty protects the target. b = the
; partner's position, or DB_NO_POSITION for its own shield.
	ld a, [wDBMirror]
	and a
	ret nz ; allies' moves are allowed
	ld b, DB_NO_POSITION
	call GetOpponentIgnorableAbility
	call .shield
	ret c
	ld a, [wDoubleBattle]
	and a
	ret z
	call GetTrueUserAbility
	cp MOLD_BREAKER
	ret z ; nc
	farcall DB_TargetPosition
	xor 2
	ld b, a
	farcall_a DB_EffectiveAbilityAt
.shield
	cp ARMOR_TAIL
	jr z, .blocked
	cp QUEENLY_MAJESTY
	jr z, .blocked
.not_blocked
	and a
	ret
.blocked
	scf
	ret

AbilityPreExecutionTargetBlock::
; Stop blocked priority moves before charging or self-fainting. Preserves bc,
; de and hl.
	push hl
	push de
	push bc
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_CURSE
	jr z, .curse
	cp EFFECT_PERISH_SONG
	jr z, .global_priority
	cp EFFECT_BIDE
	jp z, .not_blocked
	cp EFFECT_FUTURE_SIGHT
	jp z, .not_blocked
	call GetMoveCategory
	cp CATEGORIZE_STATUS
	jr nz, .check_ability
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	ld hl, .effects
	ld de, 1
	call IsInArray
	jr nc, .not_blocked
	jr .check_ability
.curse
	; Curse targets the foe only when its user is a Ghost type.
	ld hl, wBattleMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .got_types
	ld hl, wEnemyMonType1
.got_types
	ld a, [hli]
	cp GHOST
	jr z, .check_ability
	ld a, [hl]
	cp GHOST
	jr nz, .not_blocked
.check_ability
	; Reflection precedes Prankster's Dark immunity. Mean Look has no
	; checkhit command, so its bounce exemption must also run here.
	farcall MagicBounceSkipsPreExecutionBlock_Core
	jr c, .not_blocked
	call AbilityPreHitTargetBlock
	jr .done
.global_priority
	call AbilityPriorityTargetBlock
	jr .done
.not_blocked
	and a ; nc
.done
	pop bc
	pop de
	pop hl
	ret

.effects
	db EFFECT_MIMIC
	db EFFECT_MIRROR_MOVE
	db EFFECT_PSYCH_UP
	db EFFECT_MEAN_LOOK
	db EFFECT_NIGHTMARE
	db EFFECT_SKETCH
	db EFFECT_TRANSFORM
	db -1

AbilityAccuracyMods::
; b = hit chance (-1 = never miss). Apply boosts last so they aren't capped
; early.
	call .abilities
	jp ApplyWideLensAccuracy_Core
.abilities
	; No Guard on either side: always hit.
	call GetTrueUserAbility
	cp NO_GUARD
	jp z, .always_hit
	call GetOpponentAbility
	cp NO_GUARD
	jp z, .always_hit
	; attacker mods (jp: the status-class block is between here and there)
	call GetTrueUserAbility
	cp COMPOUND_EYES
	jp z, .compound_eyes
	cp HUSTLE
	jp z, .hustle
.defender
	call GetOpponentIgnorableAbility
	cp SAND_VEIL
	jp z, .sand_veil
	cp SNOW_CLOAK
	jp z, .snow_cloak
	cp TANGLED_FEET
	jp z, .tangled_feet
	; Wonder Skin is applied before the stage math: WonderSkinBaseAccuracy_Core
	ret

.status_class_block
	; Block status moves here. Skip it if the move already failed, so nothing
	; blocks twice.
	ld a, [wAttackMissed]
	and a
	jr nz, .class_not_blocked
	call GetMoveCategory
	cp CATEGORIZE_STATUS
	jr nz, .class_not_blocked
	; Let checkhit report a miss before anything absorbs the move.
	call TargetEvadesTryHitAbilities
	jr c, .class_not_blocked
	call GetOpponentIgnorableAbility
	cp SOUNDPROOF
	jr z, .soundproof_status
	cp WIND_RIDER
	jr z, .wind_rider_status
	cp SAP_SIPPER
	jr z, .sap_sipper_status
	cp OVERCOAT
	jr z, .overcoat_status
	jr .class_not_blocked
.soundproof_status
	ld hl, SoundMoves
	jr .block_if_in_list
.overcoat_status
	; powder and spore moves don't affect an Overcoat holder
	ld hl, PowderMoves
.block_if_in_list
	push bc
	call CurrentMoveInList
	pop bc
	jr nc, .class_not_blocked
	call ShowEnemyAbilityBannerBrief
	ld b, 0
	scf
	ret
.sap_sipper_status
	; Sap Sipper absorbs Grass status moves.
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp GRASS
	jr nz, .class_not_blocked
	jr .absorb_status
.wind_rider_status
	push bc
	ld hl, WindMoves
	call CurrentMoveInList
	pop bc
	jr nc, .class_not_blocked
.absorb_status
	; same convention as RunNullificationAbilities.found: the banner and
	; the +1 Atk absorb handler run from the defender's perspective
	call SwitchTurn
	call ShowAbilityBannerBrief
	call AbsorbRaiseAttack
	call SwitchTurn
	ld b, 0
	scf
	ret
.class_not_blocked
	and a
	ret

.always_hit
	ld b, -1
	ret

.compound_eyes
	call .defender
	ld a, 130
	jp AccuracyPercent

.hustle
	; physical moves only: x0.8
	call GetMoveCategory
	and a ; CATEGORIZE_PHYSICAL
	jp nz, .defender
	jr ReduceAccuracyQuarter_Defender

.sand_veil
	; A Mega Sol attacker's moves see sun, so the evasion boost is lost.
	call GetUserMoveWeather
	cp WEATHER_SANDSTORM
	ret nz
	jr ReduceAccuracyQuarter
.snow_cloak
	call GetUserMoveWeather
	cp WEATHER_HAIL
	ret nz
	jr ReduceAccuracyQuarter

.tangled_feet
	; only while the defender is confused
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	bit SUBSTATUS_CONFUSED, a
	ret z
	srl b
	ret

.armor_tail_blocks
; carry if the attacker's move has increased EFFECTIVE priority
; (base priority plus the attacker's Prankster/Gale Wings/Triage boosts)
	push bc
	farcall GetUserActionMoveContext ; b = selected move, c = initial ability
	ld a, b
	and a
	jr z, .armor_tail_ok ; no move (item/switch edge case)
	push bc
	ld e, a
	farcall GetMovePriority_e
	ld d, e ; d = base priority
	pop bc
	ldh a, [hBattleTurn]
	ld e, a ; whose move it is
	call AbilityCompareMovePriority.Adjust
	ld a, d
	cp BASE_PRIORITY + 1
	jr c, .armor_tail_ok ; normal or negative priority
	pop bc
	scf
	ret
.armor_tail_ok
	pop bc
	and a
	ret

ReduceAccuracyQuarter_Defender:
	call ReduceAccuracyQuarter
	jp AbilityAccuracyMods.defender
ReduceAccuracyQuarter:
; Exact 80% accuracy multiplier.
	ld a, 80
	; fallthrough

AccuracyPercent:
; a = percent, b = hit chance. Returns the product in b, capped at $ff (sure
; hit). Preserves c, de and hl.
	push hl
	push de
	push bc
	ldh [hMultiplier], a
	xor a
	ldh [hMultiplicand + 0], a
	ldh [hMultiplicand + 1], a
	ld a, b
	ldh [hMultiplicand + 2], a
	call Multiply
	ld a, 100
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 2]
	and a
	jr nz, .cap
	ldh a, [hQuotient + 3]
	jr .done
.cap
	ld a, $ff
.done
	pop bc
	ld b, a
	pop de
	pop hl
	ret

ApplyWideLensAccuracy_Core::
; b = adjusted hit chance. GetUserItem_Core honours Klutz on either side.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_OHKO
	ret z ; OHKO accuracy is not boosted by accuracy items
	push bc
	call GetUserItem_Core
	ld a, b
	pop bc
	cp HELD_WIDE_LENS
	ret nz
	ld a, 110
	jp AccuracyPercent

WonderSkinBaseAccuracy_Core::
; Wonder Skin sets a status move's accuracy to 50% before other modifiers.
	call GetOpponentIgnorableAbility
	cp WONDER_SKIN
	ret nz
	call GetMoveCategory
	cp CATEGORIZE_STATUS
	ret nz
	ld hl, wPlayerMoveStruct + MOVE_ACC
	ldh a, [hBattleTurn]
	and a
	jr z, .got_acc
	ld hl, wEnemyMoveStruct + MOVE_ACC
.got_acc
	ld [hl], 50 percent
	ret

DefenderUnawareAccuracy_Core::
; b = the user's accuracy stage. Unaware makes it neutral. Preserves c, de and
; hl.
	call GetOpponentIgnorableAbility
	cp UNAWARE
	ret nz
	ld b, BASE_STAT_LEVEL
	ret

AbilityIgnoresOpponentEvasion::
; Carry if the user's ability ignores evasion.
	call GetTrueUserAbility
	cp KEEN_EYE
	jr z, .ignore
	cp MINDS_EYE
	jr z, .ignore
	cp UNAWARE
	jr z, .ignore
	and a ; clear carry: this ability does not touch evasion
	ret
.ignore
	scf
	ret

CompareSpeedsWithAbilities::
; Compare ability-adjusted speeds. Returns like CompareBytes on
; (player speed, enemy speed): z = tie, carry = enemy is faster.
	push hl
	push de
	push bc
	call GetBattleEffectiveSpeeds
	; compare hl (player) vs de (enemy)
	ld a, h
	cp d
	jr nz, .done
	ld a, l
	cp e
.done
	jr z, .finish
	sbc a ; $ff if the enemy is faster, else $00
	ld b, a
	ld a, [wTrickRoomTimer]
	and a
	ld a, b
	jr z, .tr_done
	cpl ; Trick Room inverts speed order
.tr_done
	and a
	jr z, .player_faster
	scf ; enemy faster: carry set, z clear (a is $ff)
	jr .finish
.player_faster
	or 1 ; player faster: carry and z clear
.finish
	pop bc
	pop de
	pop hl
	ret

GetBattleEffectiveSpeeds::
; Returns effective speeds: hl = player, de = enemy.
	call GetPlayerAbilityEffective
	ld c, a
	ld a, [wBattleMonStatus]
	ld b, a
	ld hl, wBattleMonSpeed
	ld e, 0
	call .GetEffectiveSpeed
	ld b, 0
	ld d, h
	ld e, l
	farcall ModernQuickPowder_Core
	ld a, [wBattleMonItem]
	ld b, a
	call GetPlayerAbilityEffective
	cp KLUTZ
	ld a, b
	jr z, .player_no_scarf
	call .ChoiceScarfBoost
.player_no_scarf
	ld d, 0
	call .UnburdenBoost
	push hl
	call GetEnemyAbilityEffective
	ld c, a
	ld a, [wEnemyMonStatus]
	ld b, a
	ld hl, wEnemyMonSpeed
	ld e, 1
	call .GetEffectiveSpeed
	ld b, 1
	ld d, h
	ld e, l
	farcall ModernQuickPowder_Core
	ld a, [wEnemyMonItem]
	ld b, a
	call GetEnemyAbilityEffective
	cp KLUTZ
	ld a, b
	jr z, .enemy_no_scarf
	call .ChoiceScarfBoost
.enemy_no_scarf
	ld d, 1
	call .UnburdenBoost
	ld d, h
	ld e, l
	pop hl
	ret

.GetEffectiveSpeed:
; hl = stored Speed, c = ability, b = status, e = side. Returns Speed in hl.
	ld a, [hli]
	ld l, [hl]
	ld h, a
	ld a, c
	cp QUICK_FEET
	jr z, .quick_feet
	ld d, WEATHER_RAIN
	cp SWIFT_SWIM
	jr z, .weather_double
	ld d, WEATHER_SUN
	cp CHLOROPHYLL
	jr z, .weather_double
	ld d, WEATHER_SANDSTORM
	cp SAND_RUSH
	jr z, .weather_double
	ld d, WEATHER_HAIL
	cp SLUSH_RUSH
	ret nz
	; fallthrough
.weather_double
	ld a, [wBattleWeather]
	cp d
	ret nz
	add hl, hl
	ret nc
	ld hl, $ffff
	ret

.UnburdenBoost:
; d = side (0 player, 1 enemy). Doubles the speed in hl if Unburden is active.
	ld a, d
	and a
	jr nz, .unburden_enemy
	call GetPlayerAbilityEffective
	ld b, a
	ld a, [wBattleMonItem]
	jr .unburden_join
.unburden_enemy
	call GetEnemyAbilityEffective
	ld b, a
	ld a, [wEnemyMonItem]
.unburden_join
	and a
	ret nz
	ld a, b
	cp UNBURDEN
	ret nz
	push bc
	ld c, d
	call ReadItemStateFlags
	ld a, b
	pop bc
	and %00000011 ; ate or lost an item
	ret z
	add hl, hl
	ret nc
	ld hl, $ffff
	ret

.ChoiceScarfBoost:
	cp CHOICE_SCARF
	ret nz
	ld d, h
	ld e, l
	srl d
	rr e
	add hl, de
	ret nc
	ld hl, $ffff
	ret

.quick_feet
	; Quick Feet: 1.5x Speed when statused, undoing the paralysis halving.
	ld a, b
	and a
	ret z
	bit PAR, b
	jr z, .quick_feet_boost
	ld a, e
	and a
	ld de, wPlayerSpeed
	ld a, [wPlayerSpdLevel]
	jr z, .quick_feet_calc
	ld de, wEnemySpeed
	ld a, [wEnemySpdLevel]
.quick_feet_calc
	ld c, a
	farcall CalcStagedBattleStat
.quick_feet_boost
	ld d, h
	ld e, l
	srl d
	rr e
	add hl, de
	ret nc
	ld hl, $ffff
	ret

CheckAirBalloonImmunity:
	call GetMoveCategory
	cp CATEGORIZE_STATUS
	jr z, .no
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp GROUND
	jr nz, .no
	; Flying types already get the type chart's message.
	ld a, [wTypeModifier]
	and $7f
	jr z, .no
	call GetOpponentIgnorableAbility
	cp LEVITATE
	jr z, .no
	callfar GetOpponentItem
	ld a, b
	cp HELD_AIR_BALLOON
	jr nz, .no
	xor a
	ld [wTypeModifier], a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	; AI prediction: immune, damage zeroed; skip item name, miss flag, banner.
	ld a, [wAIDamagePrediction]
	and a
	scf
	ret nz
	ld a, [hl]
	call AbilityBufferItemName
	ld a, 1
	ld [wAttackMissed], a
	ld hl, AirBalloonImmuneText
	call StdBattleTextbox
	scf
	ret
.no
	and a
	ret

RunPostDamageDefenderHeldItems:
	; A Substitute takes the hit, so only an Air Balloon reacts. Infiltrator
	; hits the holder.
	ld a, [wHitSubstitute]
	and a
	jr nz, AirBalloonPop
	call UserMoveBypassesSubstitute_Core
	jr c, .hit_holder
	ld a, BATTLE_VARS_SUBSTATUS4_OPP
	call GetBattleVar
	bit SUBSTATUS_SUBSTITUTE, a
	ret nz
.hit_holder
	call AirBalloonPop
	call WeaknessPolicyBoost
	jp RockyHelmetDamage

LifeOrbRecoil::
	; After the defender's after-move abilities, so Pickpocket can take the Orb
	; first. Spread moves apply the recoil once, after all targets.
	ld a, [wDBSpread]
	and a
	jr z, LifeOrbRecoil_Apply
	ld hl, wDBMoveEndPending
	set DB_MOVEEND_LIFE_ORB_F, [hl]
	ret

RunSpreadMoveEnd::
; Doubles: b = DB_MOVEEND_* effects due after a spread move's last target.
	push bc
	bit DB_MOVEEND_SPRAY_F, b
	jr z, .no_spray
	farcall ModernThroatSpray_Apply
.no_spray
	pop bc
	push bc
	bit DB_MOVEEND_LIFE_ORB_F, b
	call nz, LifeOrbRecoil_Apply
	pop bc
	ld a, b
	swap a
	and $f ; targets knocked out (1-3)
	ret z
	dec a
	swap a ; $10: two stages, $20: three (RaiseStat)
	ld b, a
	assert ATTACK == 0
	call UserHasFainted
	ret z
	jp MoxieBoost

LifeOrbRecoil_Apply::
	callfar GetUserItem
	ld a, b
	cp HELD_LIFE_ORB
	ret nz
	call GetTrueUserAbility
	cp MAGIC_GUARD
	ret z
	cp SHEER_FORCE
	jr nz, .do_recoil
	; Sheer Force also stops Life Orb recoil.
	call CurrentMoveHasSheerForceEffect
	ret c
.do_recoil
	call UserHasFainted
	ret z
	ld d, 10
	call GetUserMaxHPFraction
	farcall SubtractHPFromUser
	ld hl, LifeOrbRecoilText
	jp StdBattleTextbox

AirBalloonPop:
	call OppHasFainted
	ret z ; the balloon goes down with its holder
	callfar GetOpponentItem
	ld a, b
	cp HELD_AIR_BALLOON
	ret nz
	ld a, [hl]
	call AbilityBufferItemName
	callfar ConsumeHeldItem
	ld hl, AirBalloonPoppedText
	jp StdBattleTextbox

WeaknessPolicyBoost:
	call OppHasFainted
	ret z ; no boost if the holder fainted
	ld a, [wTypeModifier]
	and $7f
	cp EFFECTIVE + 1
	ret c
	callfar GetOpponentItem
	ld a, b
	cp HELD_WEAKNESS_POLICY
	ret nz
	; A maxed-out stat mustn't stop the remaining hits or secondary effects.
	ld a, [wAttackMissed]
	push af
	ld a, [hl]
	call AbilityBufferItemName
	callfar ConsumeHeldItem
	call SwitchTurn
	ld hl, AbilityItemActivatedText
	call StdBattleTextbox
	; One stat up anim + "ATTACK and SPCL.ATK sharply rose!"
	farcall DeferStatMessages_Core
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	farcall BattleCommand_AttackUp2
	farcall BattleCommand_StatUpMessage
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	farcall BattleCommand_SpecialAttackUp2
	farcall BattleCommand_StatUpMessage
	farcall FlushStatMessages_Core
	pop af
	ld [wAttackMissed], a
	jp SwitchTurn

RockyHelmetDamage:
	call CheckContactMove
	ret nc
	call UserHasFainted
	ret z
	call GetTrueUserAbility
	cp MAGIC_GUARD
	ret z
	callfar GetOpponentItem
	ld a, b
	cp HELD_ROCKY_HELMET
	ret nz
	ld a, [hl]
	call AbilityBufferItemName
	ld d, 6
	call GetUserMaxHPFraction
	farcall SubtractHPFromUser
	ld hl, RockyHelmetText
	jp StdBattleTextbox

GetUserMaxHPFraction:
; d = divisor. bc = max(1, max HP / d). Also sets wBuffer1-2 to the user's max
; HP for the HP bar animation.
	ld hl, wBattleMonMaxHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_hp
	ld hl, wEnemyMonMaxHP
.got_hp
	xor a
	ldh [hDividend + 0], a
	ldh [hDividend + 1], a
	ld a, [hli]
	ldh [hDividend + 2], a
	ld [wBuffer2], a ; HP-bar max HP, high byte
	ld a, [hl]
	ldh [hDividend + 3], a
	ld [wBuffer1], a ; HP-bar max HP, low byte
	ld a, d
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 2]
	ld b, a
	ldh a, [hQuotient + 3]
	ld c, a
	or b
	ret nz
	inc c
	ret

PsywaveDamage_Core::
; b = level. Returns Psywave damage in b: level * 50-150%, at least 1. The AI
; assumes 100% and leaves the RNG alone.
	ld a, [wAIDamagePrediction]
	and a
	ret nz

	ld c, b
.roll
	call BattleRandom
	; Two complete sets of 101 values give every multiplier equal weight.
	cp 202
	jr c, .accepted
IF DEF(DEBUG_BATTLE)
	ldh a, [hDebugRNGMode]
	dec a
	jr nz, .roll
	ld a, 201 ; a fixed test roll can't be rerolled
ELSE
	jr .roll
ENDC
.accepted
	push bc
	ld c, 101
	call SimpleDivide
	pop bc
	add 50
	ldh [hMultiplier], a
	xor a
	ldh [hMultiplicand + 0], a
	ldh [hMultiplicand + 1], a
	ld a, c
	ldh [hMultiplicand + 2], a
	call Multiply
	ld a, 100
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 3]
	and a
	jr nz, .got_damage
	inc a
.got_damage
	ld b, a
	ret

JumpKickCrashDamage_Core::
; Crash damage: half the user's max HP, at least 1.
	ld d, 2
	call GetUserMaxHPFraction
	ld a, b
	ld [wCurDamage], a
	ld a, c
	ld [wCurDamage + 1], a
	ret

RunContactAbilitiesHook::
; After damage, on the attacker's turn. wEffectFailed is saved because the
; reactions below reset it before the move's secondary effect is applied.
	ld a, [wEffectFailed]
	push af
	call RunContactAbilitiesHookBody
	pop af
	ld [wEffectFailed], a
	ret

RunContactAbilitiesHookBody:
	; the animation is over, so show the busted Disguise
	ld hl, wDisguiseBusted + 1
	bit 7, [hl]
	call nz, DisguisePresentation
	ld a, [wAttackMissed]
	and a
	ret nz
	ld a, [wTypeModifier]
	and $7f
	ret z
	ld a, [wCurDamage]
	ld b, a
	ld a, [wCurDamage + 1]
	or b
	ret z
	call RunPostDamageDefenderHeldItems
	; no procs through a Substitute unless Infiltrator hit the holder
	ld a, [wHitSubstitute]
	and a
	jp nz, .life_orb
	call UserMoveBypassesSubstitute_Core
	jr c, .through_substitute
	ld a, BATTLE_VARS_SUBSTATUS4_OPP
	call GetBattleVar
	bit SUBSTATUS_SUBSTITUTE, a
	jp nz, .life_orb
.through_substitute
	farcall IllusionDirectHit
	; Stench: the attacker's damaging hits have a 10% flinch chance
	call GetTrueUserAbility
	cp STENCH
	call z, StenchAbility
	; On-hit abilities, contact or not. Only Thermal Exchange is ignorable.
	call GetOpponentIgnorableAbility
	; These still work when the hit knocks out the holder.
	cp CURSED_BODY
	jp z, .cursed_body
	cp TOXIC_DEBRIS
	jp z, .toxic_debris
	ld b, a
	call OppHasFainted
	jr z, .contact
	ld a, b
	cp STAMINA
	jr z, .stamina
	cp THERMAL_EXCHANGE
	jr z, .thermal_exchange
	cp JUSTIFIED
	jr z, .justified
	cp RATTLED
	jr z, .rattled
	cp WEAK_ARMOR
	jp z, .weak_armor
	cp ANGER_POINT
	jp z, .anger_point
.contact
	call CheckContactMove
	jr nc, .check_aftermath
	; keep Magic Bounce from reflecting contact statuses (see
	; RunGuardedStatusProc)
	ld hl, wDisguiseBusted + 1
	set 6, [hl]
	; attacker on-contact abilities
	call OppHasFainted
	jr z, .defender_contact ; don't try to status a fainted defender
	call GetTrueUserAbility
	cp POISON_TOUCH
	call z, PoisonTouchAbility
	; defender on-contact abilities (perspective switches to the defender)
.defender_contact
	; Not StackCallOpponentTurn: the turn must flip back right after this.
	call SwitchTurn
	call _RunDefenderContactAbilities
	call SwitchTurn
	ld hl, wDisguiseBusted + 1
	res 6, [hl]
.check_aftermath
	call OppHasFainted
	jp z, .aftermath
	jp .life_orb

.stamina
	ld b, DEFENSE
	jr .on_hit_stat_up
.thermal_exchange
	; only Fire-type hits (checked from the attacker's perspective)
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp FIRE
	jr nz, .contact
	ld b, ATTACK
	jr .on_hit_stat_up
.justified
	; Atk+1 when hit by a Dark-type move
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp DARK
	jr nz, .contact
	ld b, ATTACK
	jr .on_hit_stat_up
.rattled
	; Dark, Ghost and Bug moves raise Speed. Intimidate's trigger is in
	; IntimidateAbility.
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp DARK
	jr z, .rattled_raise
	cp GHOST
	jr z, .rattled_raise
	cp BUG
	jr nz, .contact
.rattled_raise
	ld b, SPEED
.on_hit_stat_up
	call SwitchTurn
	call BeginAbility
	call StatUpAbility
	call EndAbility
	call SwitchTurn
	; don't leak a maxed-stat failure into the rest of the move script
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	jr .contact

.weak_armor
	; physical hits lower the holder's Defense but sharply raise its Speed
	call GetMoveCategory
	and a ; CATEGORIZE_PHYSICAL
	jr nz, .contact
	call ShowEnemyAbilityBannerBrief
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ld b, DEFENSE
	call AbilityLowerOppStatSelfInflicted
	call SwitchTurn
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ld b, $10 | SPEED ; sharply (+2)
	call AbilityRaiseStat
	call SwitchTurn
	; don't leak a failed stat change into the rest of the move script
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	jp .contact

.cursed_body
	; 30% chance to disable the move that hit the holder
	call ContactChance
	jp nc, .contact
	call CursedBodyEffect
	jp .contact

.anger_point
	; a critical hit maxes the holder's Attack
	ld a, [wCriticalHit]
	and a
	jp z, .contact
	call AngerPointEffect
	jp .contact

.toxic_debris
	; Toxic Debris: scatter Toxic Spikes on the attacker's side (max 2 layers).
	call GetMoveCategory
	and a ; CATEGORIZE_PHYSICAL
	jp nz, .contact
	call .toxic_debris_screens
	bit SCREENS_TOXIC_SPIKES_2, b
	jp nz, .contact ; already two layers down
	call ShowEnemyAbilityBannerBrief
	; The animation plays from the holder's side, so the spikes land on the
	; attacker's.
	ld de, TOXIC_SPIKES
	call AbilityStatusAnim
	call .toxic_debris_screens ; the banner + anim clobbered bc
	bit SCREENS_TOXIC_SPIKES_1, b
	set SCREENS_TOXIC_SPIKES_1, b
	jr z, .toxic_debris_store
	set SCREENS_TOXIC_SPIKES_2, b
.toxic_debris_store
	ld a, [wDBMirror]
	and a
	jr nz, .toxic_debris_foes
	call .toxic_debris_side
	ld [hl], b
	jr .toxic_debris_text
.toxic_debris_foes
	farcall DB_WriteFoeScreens
.toxic_debris_text
	ld hl, ToxicDebrisText
	call StdBattleTextbox
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	; Rapid Spin and Mortal Spin sweep up the spikes they just set off.
	ld a, [wDBMirror]
	and a
	jp nz, .contact
	farcall UserHasFainted
	jp z, .contact
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_RAPID_SPIN
	jr z, .spin_away
	cp EFFECT_MORTAL_SPIN
	jp nz, .contact
.spin_away
	farcall BattleCommand_ClearHazards
	jp .contact
.toxic_debris_screens
; b = the screens byte the spikes go to: the attacker's side, or the foes' if
; the holder's own partner hit it.
	ld a, [wDBMirror]
	and a
	jr z, .toxic_debris_attacker
	farcall DB_ReadFoeScreens
	ret
.toxic_debris_attacker
	call .toxic_debris_side
	ld b, [hl]
	ret
.toxic_debris_side
	ldh a, [hBattleTurn]
	and a
	ld hl, wPlayerScreens
	ret z
	ld hl, wEnemyScreens
	ret

.aftermath
	; the fainted defender's Aftermath hurts a contact attacker (1/4 max HP)
	call GetOpponentAbility
	cp AFTERMATH
	jr nz, .life_orb
	; a Damp attacker suffers no Aftermath damage
	call GetTrueUserAbility
	cp DAMP
	jr z, .life_orb
	cp MAGIC_GUARD
	jr z, .life_orb
	call FindDampOutsidePair
	jr c, .life_orb
	call CheckContactMove
	jr nc, .life_orb
	call UserHasFainted
	jr z, .life_orb
	call ShowEnemyAbilityBannerBrief
	ld d, 4
	call GetUserMaxHPFraction
	farcall SubtractHPFromUser
	ld hl, IsHurtText
	call StdBattleTextbox
.life_orb
	ret ; recoil and move-end reactions follow the completed move script

RunAfterMoveAbilities_Core::
	farcall ModernBlunderPolicyMoveEnd_Core
	farcall ModernThroatSpray_Core
	farcall ModernReactiveSwitch_Core
	farcall ReadAfterMoveAbilitiesPending_Core
	ld a, b
	and a
	jr z, .berserk
	; The Future Sight caster has left: no attacker rewards or recoil.
	ld a, [wDBSourcePass]
	cp DB_FUTURE_NO_USER
	jr z, .berserk
	call RunPickpocketMoveEnd
	call LifeOrbRecoil
	call RunMoveKOAbilities
.berserk
	call ApplyBerserkMoveEnd
	farcall ClearMoveDamageToHolder_Core
	; Single hits trigger Berserk before the HP Berry. Multi-hit moves check at
	; the end.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBerserkBerryPending)
	ldh [rSVBK], a
	ld a, [wBerserkBerryPending]
	ld b, a
	xor a
	ld [wBerserkBerryPending], a
	pop af
	ldh [rSVBK], a
	ld a, b
	and a
	ret z
	call OppHasFainted
	ret z
	farcall HandleHPHealingItem
	ret

RunPickpocketMoveEnd:
; Pickpocket acts after the whole move, unless Sheer Force boosted it.
	farcall ReadMoveDamageToHolder_Core
	ld a, b
	or c
	ret z ; no hit reached the holder through its Substitute
	call GetTrueUserAbility
	cp SHEER_FORCE
	jr nz, .eligible
	call CurrentMoveHasSheerForceEffect
	ret c
.eligible
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_CIRCLE_THROW
	jr nz, .contact
	; No steal if the target was forced out.
	call UserHasFainted
	jr z, .contact
	ldh a, [hBattleTurn]
	and a
	jr nz, .player_target
	ld a, [wBattleMode]
	dec a
	ret z ; a wild target leaves the battle
	farcall CheckAnyOtherAliveEnemyMons
	ret nz
	jr .contact
.player_target
	farcall CheckAnyOtherAlivePartyMons
	ret nz
.contact
	call CheckContactMove
	ret nc
	call GetOpponentAbility
	cp PICKPOCKET
	ret nz
	call SwitchTurn
	call PickpocketAbility
	jp SwitchTurn

CheckBerserkBerryDelay_Core::
; Carry if the target's HP Berry must wait for Berserk.
	call GetOpponentAbility
	cp BERSERK
	jr nz, .no
	call GetTrueUserAbility
	cp SHEER_FORCE
	jr nz, .ordinary_move
	call CurrentMoveHasSheerForceEffect
	jr c, .no
.ordinary_move
	farcall CheckParentalBondMove_Core
	jr c, .no
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_MULTI_HIT
	jr z, .no
	cp EFFECT_DOUBLE_HIT
	jr z, .no
	cp EFFECT_SP_DEF_DOWN_DOUBLE_HIT
	jr z, .no
	cp EFFECT_POISON_MULTI_HIT
	jr z, .no
	cp EFFECT_TRIPLE_KICK
	jr z, .no
	cp EFFECT_BEAT_UP
	jr z, .no
	cp EFFECT_SCALE_SHOT
	jr z, .no
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBerserkBerryPending)
	ldh [rSVBK], a
	ld a, 1
	ld [wBerserkBerryPending], a
	pop af
	ldh [rSVBK], a
	scf
	ret
.no
	and a
	ret

ApplyBerserkMoveEnd:
; For multi-hit moves, only the final HP matters. Excludes damage to a
; Substitute.
	call GetOpponentAbility
	cp BERSERK
	ret nz
	call OppHasFainted
	ret z
	call GetTrueUserAbility
	cp SHEER_FORCE
	jr nz, .eligible
	call CurrentMoveHasSheerForceEffect
	ret c
.eligible
	farcall ReadMoveDamageToHolder_Core
	ld a, b
	or c
	ret z
	push bc ; damage dealt to the holder
	ld hl, wEnemyMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .hp
	ld hl, wBattleMonHP
.hp
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld b, a
	ld c, [hl]
	srl b
	rr c
	; Current HP must be <= half max HP.
	ld a, d
	cp b
	jr c, .below_half
	jr nz, .no
	ld a, e
	cp c
	jr z, .below_half
	jr nc, .no
.below_half
	ld h, d
	ld l, e
	pop de ; total damage
	add hl, de
	jr c, .activate
	ld a, h
	cp b
	ret c
	jr nz, .activate
	ld a, l
	cp c
	ret c
	ret z
.activate
	call SwitchTurn
	call BeginAbility
	ld b, SP_ATTACK
	call StatUpAbility
	call EndAbility
	call SwitchTurn
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ret
.no
	pop bc
	ret

AngerPointEffect:
; Turn = attacker. Maximizes the crit victim's Attack.
	call SwitchTurn ; holder's perspective
	; already maxed?
	ld hl, wPlayerStatLevels + ATTACK
	ldh a, [hBattleTurn]
	and a
	jr z, .got_levels
	ld hl, wEnemyStatLevels + ATTACK
.got_levels
	ld a, [hl]
	cp MAX_STAT_LEVEL
	jr nc, .done
	call ShowAbilityBannerBrief
.raise_loop
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ld b, $10 | ATTACK
	farcall RaiseStat
	ld a, [wFailedMessage]
	and a
	jr z, .raise_loop
	; clear the cap-failure state RaiseStat left behind
	xor a
	ld [wFailedMessage], a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ld hl, MaxedAttackText
	call StdBattleTextbox
.done
	jp SwitchTurn

CursedBodyEffect:
; Cursed Body: disable the attacker's move for 4 turns, unless one already is.
	ldh a, [hBattleTurn]
	and a
	jr z, .player_attacker
	ld a, [wEnemyDisableCount]
	and a
	ret nz
	ld a, [wCurEnemyMoveNum]
	ld c, a
	ld de, wEnemyDisableCount
	ld hl, wDisabledMove + 1
	jr .apply
.player_attacker
	ld a, [wPlayerDisableCount]
	and a
	ret nz
	ld a, [wCurMoveNum]
	ld c, a
	ld de, wPlayerDisableCount
	ld hl, wDisabledMove
.apply
	; get the move id; don't disable Struggle (or no-move hits)
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	and a
	ret z
	ld b, a
	push hl
	push de
	push bc
	ld hl, STRUGGLE
	call GetMoveIDFromIndex
	pop bc
	pop de
	pop hl
	cp b
	ret z
	; Disable the slot that was used, not a move called by Metronome and co.
	push hl
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonMoves
	jr z, .got_moves
	ld hl, wEnemyMonMoves
.got_moves
	ld b, 0
	add hl, bc
	ld b, [hl]
	pop hl
	ld a, b
	and a
	ret z
	; store the disabled move id
	ld [hl], b
	; count = (slot+1)<<4 | 4 turns
	ld a, c
	inc a
	swap a
	or 4
	ld [de], a
	; banner on the defender's side, then the disable text (naming the
	; attacker, so print it from the defender's perspective)
	call ShowEnemyAbilityBannerBrief
	ld a, b
	call AbilityBufferMoveName
	call SwitchTurn
	ld hl, CursedBodyDisabledText
	call StdBattleTextbox
	jp SwitchTurn

_RunDefenderContactAbilities:
	; Defender's turn. Works even if the holder fainted, but not if the attacker
	; did.
	call OppHasFainted
	ret z
	call GetTrueUserAbility
	ld hl, TargetContactAbilities
	jp BattleJumptable

TargetContactAbilities:
	dbw STATIC, StaticAbility
	dbw FLAME_BODY, FlameBodyAbility
	dbw POISON_POINT, PoisonPointAbility
	dbw EFFECT_SPORE, EffectSporeAbility
	dbw TANGLING_HAIR, TanglingHairAbility
	dbw CUTE_CHARM, CuteCharmAbility
	dbw IRON_BARBS, IronBarbsAbility
	dbw PERISH_BODY, PerishBodyAbility
	dbw -1, -1

CheckContactMove::
	push hl
	farcall ModernGloveContact_Core
	pop hl
	jr nc, .ordinary
	and a
	ret
.ordinary
; carry if the current move makes contact
	push hl
	push bc
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld c, a
	call CheckContactMoveID
	pop bc
	pop hl
	ret

CheckContactMoveID::
; c = 8-bit move ID. Carry if it makes contact, before held items. Shell Side
; Arm uses its resolved category. Preserves bc, de and hl.
	push hl
	push de
	push bc
	ld a, c
	and a
	jr z, .no ; no move (e.g. confusion self-hit)
	call GetMoveIndexFromID
	ld a, h
	cp HIGH(SHELLSIDEARM)
	jr nz, .bitfield
	ld a, l
	cp LOW(SHELLSIDEARM)
	jr nz, .bitfield
	; Its physical arm strike makes contact; its special shot does not.
	ld hl, wPlayerMoveStructCategory
	ldh a, [hBattleTurn]
	and a
	jr z, .shell_side_arm
	ld hl, wEnemyMoveStructCategory
.shell_side_arm
	ld a, [hl]
	cp CATEGORIZE_PHYSICAL
	jr nz, .no
	scf
	jr .yes
.bitfield
	; bit l&7 of ContactMoves[index >> 3]
	ld a, l
	and %111
	ld c, a
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	ld de, ContactMoves
	add hl, de
	ld b, [hl]
	inc c
.shift
	srl b
	dec c
	jr nz, .shift
	; bit now in carry
	jr c, .yes
.no
	and a
.yes
	pop bc
	pop de
	pop hl
	ret

PoisonTouchAbility:
; Poison Touch: 30% to poison. Covert Cloak and Shield Dust block it.
	farcall ModernCloakOpp_Core
	ret z
	call GetOpponentAbility
	cp SHIELD_DUST
	ret z
	ld a, 10
	call BattleRandomRange
	cp 3
	ret nc
	jp TryPoisonOpponentContact

StaticAbility:
	call ContactChance
	ret nc
	; fallthrough
TryParalyzeOpponent:
; Paralyzes the turn holder's opponent, with banner/anim/text.
; Shared by Static, Effect Spore, Synchronize and Magic Bounce.
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and a
	ret nz
	call SafeCheckSafeguard_Core
	ret nz
	call OpponentIsElectricType
	ret z ; Electric-types cannot be paralyzed
	call AbilityPreventsParalysis
	ret c
	call ShowAbilityBannerBrief
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	set PAR, [hl]
	call UpdateOpponentInParty
	; CallBattleCore only works from the Effect Commands bank.
	farcall ApplyPrzEffectOnSpeed
	ld de, ANIM_PAR
	call AbilityStatusAnim
	call UpdateBattleHuds
	farcall PrintParalyze
	ld hl, TryParalyzeOpponent
	jp FinishSynchronizableStatus

FlameBodyAbility:
	call ContactChance
	ret nc
	; fallthrough
TryBurnOpponent:
; Burns the turn holder's opponent, with banner/anim/text.
; Shared by Flame Body, Synchronize and Magic Bounce.
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and a
	ret nz
	call SafeCheckSafeguard_Core
	ret nz
	call OpponentIsFireType
	ret z ; Fire-types can't be burned (move burns already ensure this
	      ; via CheckTargetType; this covers the ability paths)
	call AbilityPreventsBurn
	ret c
	call ShowAbilityBannerBrief
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	set BRN, [hl]
	call UpdateOpponentInParty
	; see StaticAbility: CallBattleCore is not callable from this bank
	farcall ApplyBrnEffectOnAttack
	ld de, ANIM_BRN
	call AbilityStatusAnim
	call UpdateBattleHuds
	ld hl, WasBurnedText
	call StdBattleTextbox
	ld hl, TryBurnOpponent
	jp FinishSynchronizableStatus

PoisonPointAbility:
	call ContactChance
	ret nc
TryPoisonOpponentContact:
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and a
	ret nz
	call SafeCheckSafeguard_Core
	ret nz
	call OpponentIsPoisonImmuneType
	ret z
	call AbilityPreventsPoison
	ret c
	call ShowAbilityBannerBrief
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	set PSN, [hl]
	call UpdateOpponentInParty
	ld de, ANIM_PSN
	call AbilityStatusAnim
	call UpdateBattleHuds
	ld hl, WasPoisonedText
	call StdBattleTextbox
	ld hl, TryPoisonOpponentContact
	jp FinishSynchronizableStatus

TryToxicOpponent:
; Badly poison the opponent, for Synchronize and Magic Bounce.
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and a
	ret nz
	call SafeCheckSafeguard_Core
	ret nz
	call OpponentIsPoisonImmuneType
	ret z
	call AbilityPreventsPoison
	ret c
	call ShowAbilityBannerBrief
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	set PSN, [hl]
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVarAddr
	set SUBSTATUS_TOXIC, [hl]
	ld bc, wEnemyToxicCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_toxic_count
	ld bc, wPlayerToxicCount
.got_toxic_count
	xor a
	ld [bc], a
	farcall ToxicMarkOpp_Core
	call UpdateOpponentInParty
	ld de, ANIM_PSN
	call AbilityStatusAnim
	call UpdateBattleHuds
	ld hl, BadlyPoisonedText
	call StdBattleTextbox
	ld hl, TryToxicOpponent
	jp FinishSynchronizableStatus

EffectSporeAbility:
	; Grass-types and Overcoat holders are immune to spores.
	call OpponentIsGrassType
	ret z
	call GetOpponentAbility
	cp OVERCOAT
	ret z
	; Safety Goggles also make the attacker immune to Effect Spore.
	call SwitchTurn
	farcall ModernGogglesUser_Core
	push af
	call SwitchTurn
	pop af
	ret z
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and a
	ret nz
	; One roll: poison (9%), paralysis (10%) or sleep (11%).
	call BattleRandom
	cp 9 percent + 1
	jp c, TryPoisonOpponentContact
	cp 19 percent + 1
	jp c, TryParalyzeOpponent
	cp 30 percent + 1
	ret nc
	; fallthrough for sleep
TrySleepOpponent:
; Puts the turn holder's opponent to sleep, with banner/anim/text.
; Shared by Effect Spore and Magic Bounce.
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and a
	ret nz
	call SafeCheckSafeguard_Core
	ret nz
	call AbilityPreventsSleep
	ret c
	call ShowAbilityBannerBrief
.sleep_roll
	; 2-4, i.e. 1-3 turns asleep (see BattleCommand_SleepTarget)
	call BattleRandom
	swap a
	and %11
	jr z, .sleep_roll
	inc a
	ld b, a
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	ld [hl], b
	call UpdateOpponentInParty
	ld de, ANIM_SLP
	call AbilityStatusAnim
	call UpdateBattleHuds
	ld hl, FellAsleepText
	call StdBattleTextbox
	jp FinishAbilityMajorStatus

FinishSynchronizableStatus:
; hl = the Try* helper that inflicted the status. Lets the target's
; Synchronize pass it back; statused inflicters are skipped, so it can't loop.
	push hl
	call FinishAbilityMajorStatus
	pop hl
	call GetOpponentAbility
	cp SYNCHRONIZE
	ret nz
	call UserHasFainted
	ret z
	call SwitchTurn
	; Leave the guard set for the procs that follow.
	ld a, [wDisguiseBusted + 1]
	bit 6, a
	jr nz, .guarded
	call RunGuardedStatusProc
	jp SwitchTurn
.guarded
	call _hl_
	jp SwitchTurn

FinishAbilityMajorStatus:
; Berries and other status-curing items react here too.
	farcall UseHeldStatusHealingItem
	jp EndAbility

TryConfuseOpponent:
; Confuses the turn holder's opponent, with banner/anim/text (Magic Bounce).
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	bit SUBSTATUS_CONFUSED, a
	ret nz
	call SafeCheckSafeguard_Core
	ret nz
	call AbilityPreventsConfusion
	ret c
	farcall ModernConfuseCharmOpp_Core
	ret z ; a held Stout Charm prevents confusion from any source
	call ShowAbilityBannerBrief
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVarAddr
	set SUBSTATUS_CONFUSED, [hl]
	; confused for 2-5 turns
	ld bc, wEnemyConfuseCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_confuse_count
	ld bc, wPlayerConfuseCount
.got_confuse_count
	call BattleRandom
	and %11
	inc a
	inc a
	ld [bc], a
	ld de, ANIM_CONFUSED
	call AbilityStatusAnim
	ld hl, BecameConfusedText
	call StdBattleTextbox
	farcall UseConfusionHealingItem
	jp EndAbility

CuteCharmAbility:
; Defender contact ability: 30% to infatuate the attacker. Turn = defender.
	call ContactChance
	ret nc
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVar
	bit SUBSTATUS_IN_LOVE, a
	ret nz
	; genders must be opposite (CheckOppositeGender is turn-agnostic:
	; it compares the two active battlers directly)
	farcall CheckOppositeGender
	ret c
	call AbilityPreventsAttraction
	ret c
	call ShowAbilityBannerBrief
	farcall DB_InfatuateOpponent
	ld hl, FellInLoveText
	call StdBattleTextbox
	jp EndAbility

IronBarbsAbility:
; Defender contact ability: the attacker loses 1/8 of its max HP.
	call GetOpponentAbility
	cp MAGIC_GUARD
	ret z
	call ShowAbilityBannerBrief
	call SwitchTurn
	ld d, 8
	call GetUserMaxHPFraction
	farcall SubtractHPFromUser
	ld hl, IsHurtText
	call StdBattleTextbox
	jp SwitchTurn

TanglingHairAbility:
	; an attacker behind its own Substitute keeps its Speed: no empty banner
	ld a, BATTLE_VARS_SUBSTATUS4_OPP
	call GetBattleVar
	bit SUBSTATUS_SUBSTITUTE, a
	ret nz
	call ShowAbilityBannerBrief
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ld b, SPEED
	call AbilityLowerOppStat
	; don't leak a failed drop into the rest of the move script
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	jp EndAbility

PerishBodyAbility:
; Defender contact ability: both mons will faint in three turns
; (unless the attacker is already perishing). Turn = defender.
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVar
	bit SUBSTATUS_PERISH, a
	ret nz
	call ShowAbilityBannerBrief
	; doom the attacker
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVarAddr
	set SUBSTATUS_PERISH, [hl]
	ld hl, wPlayerPerishCount
	ldh a, [hBattleTurn]
	and a
	jr nz, .got_attacker_count ; holder = enemy -> attacker = player
	ld hl, wEnemyPerishCount
.got_attacker_count
	ld [hl], 4
	; the holder is doomed too (unless already counting down)
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	bit SUBSTATUS_PERISH, [hl]
	jr nz, .text
	set SUBSTATUS_PERISH, [hl]
	ld hl, wEnemyPerishCount
	ldh a, [hBattleTurn]
	and a
	jr nz, .got_holder_count
	ld hl, wPlayerPerishCount
.got_holder_count
	ld [hl], 4
.text
	ld hl, StartPerishText
	jp StdBattleTextbox

ContactChance:
; carry 30% of the time
	ld a, 10
	call BattleRandomRange
	cp 3
	ret

AbilityStatusAnim::
; de = status animation. Plays it on the opponent. The banner must be gone by
; now.
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	xor a
	ld [wNumHits], a
	call SwitchTurn
	farcall PlayBattleAnim
	jp SwitchTurn

OpponentIsElectricType::
	ld a, ELECTRIC
	jr OpponentIsType

OpponentIsGrassType:
	ld a, GRASS
	jr OpponentIsType

OpponentIsFireType:
; z if the turn holder's opponent is the type in a.
	ld a, FIRE
OpponentIsType:
	push hl
	push bc
	ld b, a
	ld hl, wEnemyMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .got_types
	ld hl, wBattleMonType1
.got_types
	ld a, [hli]
	cp b
	jr z, .done
	ld a, [hl]
	cp b
.done
	pop bc
	pop hl
	ret

OpponentIsPoisonImmuneType:
; z if the opponent is Poison- or Steel-type
	push hl
	ld hl, wEnemyMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .got_types
	ld hl, wBattleMonType1
.got_types
	ld a, [hli]
	cp POISON
	jr z, .immune
	cp STEEL
	jr z, .immune
	ld a, [hl]
	cp POISON
	jr z, .immune
	cp STEEL
.immune
	pop hl
	ret

INCLUDE "data/moves/contact_moves.asm"

AbilityConvertMoveType::
; Galvanize, Pixilate, Refrigerate and Aerilate: change the user's Normal
; moves. Struggle is exempt.
	call GetTrueUserAbility
	and a
	ret z
	ld b, a
	; Weather Ball and Hidden Power are never converted.
	push bc
	ld hl, AteTypeExcludedMoves
	call CurrentMoveInList
	pop bc
	ret c
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp NORMAL
	ret nz
	ld a, b
	ld c, ELECTRIC
	cp GALVANIZE
	jr z, .convert
	ld c, FAIRY
	cp PIXILATE
	jr z, .convert
	ld c, ICE
	cp REFRIGERATE
	jr z, .convert
	ld c, FLYING
	cp AERILATE
	ret nz
.convert
	; not Struggle
	push hl
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	call GetMoveIndexFromID
	ld a, h
	cp HIGH(STRUGGLE)
	jr nz, .not_struggle
	ld a, l
	cp LOW(STRUGGLE)
	jr z, .abort
.not_struggle
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVarAddr
	ld [hl], c
.abort
	pop hl
	ret

AteTypeExcludedMoves:
	dw WEATHER_BALL
	dw HIDDEN_POWER
	dw STRUGGLE
	dw -1

CheckAteAbilityBoost:
; Carry if the user's ability converted this move.
	push bc
	call GetTrueUserAbility
	ld c, ELECTRIC
	cp GALVANIZE
	jr z, .check_live
	ld c, FAIRY
	cp PIXILATE
	jr z, .check_live
	ld c, ICE
	cp REFRIGERATE
	jr z, .check_live
	ld c, FLYING
	cp AERILATE
	jr nz, .no_boost
.check_live
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp c
	jr nz, .no_boost
.check_original
	push hl
	push de
	; Hidden Power is stored as Normal but never converted.
	ld hl, AteTypeExcludedMoves
	call CurrentMoveInList
	jr c, .no_boost_after_push
	; The move's original type.
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld l, a
	ld a, MOVE_TYPE
	call GetMoveAttribute
	cp NORMAL
	pop de
	pop hl
	pop bc
	scf
	ret z
	and a ; nc
	ret
.no_boost_after_push
	pop de
	pop hl
	pop bc
	and a ; nc
	ret
.no_boost
	pop bc
	and a ; nc
	ret

AbilityCapCore::
; ABILITY CAP: cycle through the mon's abilities, skipping empty slots.
	ld b, PARTYMENUACTION_HEALING_ITEM
	callfar UseItem_SelectMon
	ret c ; cancelled
	; no eggs (the party struct holds an Egg's real species)
	ld a, [wCurPartyMon]
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld a, [hl]
	cp EGG
	jr z, .no_effect
	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld a, [hl]
	ld [wCurSpecies], a
	push af
	call GetBaseData
	pop af
	ld c, a ; c = species id
	; current slot
	ld a, MON_PERSONALITY
	call GetPartyParamLocation
	ld a, [hl]
	and ABILITY_MASK
	ld d, a
	; availability
	ld a, [wBaseAbility2]
	and a
	ld e, 0
	jr z, .no_second
	set 1, e
.no_second
	ld a, [wBaseAbility3]
	and a
	jr z, .no_slot3
	set 2, e
.no_slot3
	ld a, e
	and a
	jr z, .no_effect ; only one ability exists
	; cycle d to the next available slot
	ld a, d
	cp ABILITY_1
	jr z, .from_one
	cp ABILITY_2
	jr z, .from_two
	; from slot 3 (or unset): go to slot 1
	ld d, ABILITY_1
	jr .apply
.from_one
	bit 1, e
	ld d, ABILITY_2
	jr nz, .apply
	ld d, ABILITY_3
	jr .apply
.from_two
	bit 2, e
	ld d, ABILITY_3
	jr nz, .apply
	ld d, ABILITY_1
.apply
	ld a, [hl]
	and ~ABILITY_MASK & $ff
	or d
	ld [hl], a
	; announce the new ability
	ld b, a
	call GetAbility
	call AbilityBufferAbilityName
	push de
	ld de, SFX_FULL_HEAL
	call PlaySFX
	call WaitSFX
	pop de
	ld hl, .BecameText
	jp PrintText

.no_effect
	ld hl, .NoEffectText
	jp PrintText

.BecameText:
	text "Its ability"
	line "is now"
	cont "@"
	text_ram wBattleDynamicNameBuffer
	text "!"
	prompt

.NoEffectText:
	text "It won't have"
	line "any effect."
	prompt
RunFaintAbilities::
	; Generic faint cleanup runs for direct and indirect KOs alike.
	farcall RecordFaintHistoryBoth_Core
	call RefreshWeatherSuppression
	; The faint hooks may not have the right turn set.
	ld a, [wNeutralizingGasActive]
	and a
	jp z, RunHealingItemUpdatesBoth
	ldh a, [hBattleTurn]
	push af
	call SetPlayerTurn
	ld a, [wPlayerAbility]
	cp NEUTRALIZING_GAS
	jr nz, .enemy_gas
	call UserHasFainted
	jr z, .ended
.enemy_gas
	call SetEnemyTurn
	ld a, [wEnemyAbility]
	cp NEUTRALIZING_GAS
	jr nz, .restore_turn
	call UserHasFainted
	jr nz, .restore_turn
.ended
	call CheckNeutralizingGasEnded
.restore_turn
	pop af
	ldh [hBattleTurn], a
	jp RunHealingItemUpdatesBoth

RunMoveKOAbilities:
; After a damaging move: Moxie, if the attacker survived and the target
; fainted.
	call UserHasFainted
	ret z
	call OppHasFainted
	ret nz ; opponent alive; the fainter was the user's side
	; Doubles: wait for a spread move's last target.
	ld b, ATTACK
	ld a, [wDBSpread]
	and a
	jr z, MoxieBoost
	ld hl, wDBMoveEndPending
	ld a, [hl]
	add DB_MOVEEND_KO
	ld [hl], a
	ret

MoxieBoost:
; b = Attack, with RaiseStat's flag for more than one stage
	push bc
	call GetTrueUserAbility
	pop bc
	cp MOXIE
	ret nz
	push bc
	call BeginAbility
	pop bc
	call StatUpAbility
	jp EndAbility

CheckUserFullHP:
; z if the user is at full HP
	push hl
	push de
	ld hl, wBattleMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_hp
	ld hl, wEnemyMonHP
.got_hp
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	ld a, [hli]
	cp d
	jr nz, .done
	ld a, [hl]
	cp e
.done
	pop de
	pop hl
	ret

; ==== Session 4 additions ================================================

AbilityCriticalMods::
; Carry if an ability decided the critical hit: Battle Armor and Shell Armor
; block it, Merciless forces it on poisoned targets.
	call GetOpponentIgnorableAbility
	cp BATTLE_ARMOR
	jr z, .blocked
	cp SHELL_ARMOR
	jr z, .blocked
	call GetTrueUserAbility
	cp MERCILESS
	jr nz, .normal
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and 1 << PSN
	jr z, .normal
	ld a, 1
	ld [wCriticalHit], a
	scf
	ret
.blocked
	xor a
	ld [wCriticalHit], a
	scf
	ret
.normal
	and a
	ret

AbilityCompareMovePriority::
; Carry if the player goes first, z if priorities match. Gale Wings gives
; Flying moves +1 at any HP, Triage gives healing moves +3.
	ld a, [wCurPlayerMove]
	ld e, a
	farcall GetMovePriority_e
	ld d, e
	ld a, [wCurPlayerMove]
	ld b, a
	call GetPlayerAbilityEffective
	ld c, a
	ld e, 0 ; the player's move
	call .Adjust
	push de
	ld a, [wCurEnemyMove]
	ld e, a
	farcall GetMovePriority_e
	ld d, e
	ld a, [wCurEnemyMove]
	ld b, a
	call GetEnemyAbilityEffective
	ld c, a
	ld e, 1 ; the enemy's move
	call .Adjust
	pop bc ; b = player priority
	ld a, d ; enemy priority
	cp b
	ret

.Adjust:
; b = move, c = ability, d = priority, e = side (0 player, 1 enemy). Returns
; the adjusted priority in d.
	ld a, b
	and a
	ret z ; no move chosen (switch/item)
	ld a, c
	cp GALE_WINGS
	jr z, .gale_wings
	cp TRIAGE
	jr z, .triage
	cp PRANKSTER
	ret nz
	; +1 priority for status moves
	push hl
	ld l, b
	ld a, MOVE_CATEGORY
	call GetMoveAttribute
	pop hl
	cp CATEGORIZE_STATUS
	ret nz
	inc d
	ret

.gale_wings
	; Hidden Power uses the mon's own type.
	push hl
	farcall GaleWingsMoveIsFlying ; z if Flying; preserves bc, de
	pop hl
	ret nz
	inc d
	ret

.triage
	; +3 priority for HP-restoring moves
	ld a, b
	call GetMoveIndexFromID
	ld b, h
	ld c, l
	push de
	ld de, 2
	ld hl, TriageMoves
	call IsInHalfwordArray
	pop de
	ret nc
	ld a, d
	add 3
	ld d, a
	ret

CountFaintedAllies:
; a = number of fainted mons in the user's party (0-5). Eggs don't count.
	push hl
	push de
	push bc
	ldh a, [hBattleTurn]
	and a
	jr z, .player
	; wild mons have no party
	ld a, [wBattleMode]
	dec a ; WILDMON?
	jr z, .none
	ld a, [wOTPartyCount]
	and a
	jr z, .none
	ld c, a
	ld hl, wOTPartySpecies
	ld de, wOTPartyMon1HP
	jr .count
.player
	ld a, [wPartyCount]
	and a
	jr z, .none
	ld c, a
	ld hl, wPartySpecies
	ld de, wPartyMon1HP
.count
	ld b, 0
.loop
	ld a, [hli]
	cp EGG
	jr z, .next
	push hl
	ld h, d
	ld l, e
	ld a, [hli]
	or [hl]
	pop hl
	jr nz, .next
	inc b
.next
	push hl
	ld hl, PARTYMON_STRUCT_LENGTH
	add hl, de
	ld d, h
	ld e, l
	pop hl
	dec c
	jr nz, .loop
	ld a, b
	jr .done
.none
	xor a
.done
	pop bc
	pop de
	pop hl
	ret

SupremeOverlordBoost:
; Multiply damage by (100 + 10 * fainted allies)% (a = 1-5).
	push bc
	ld b, a
	add a, a ; 2n
	add a, a ; 4n
	add a, b ; 5n
	add a, a ; 10n
	add 100
	call DamagePercent
	pop bc
	ret

; ==== Disguise (Sun/Moon behavior) ========================================

DisguiseBlock:
; Disguise blocks the first hit's damage, but not its other effects. Carry if
; blocked.
	call SwitchTurn ; user = the Disguise holder from here
	ldh a, [hBattleTurn]
	and a
	ld a, [wBattleMonSpecies]
	jr z, .got_species
	ld a, [wEnemyMonSpecies]
.got_species
	call GetPokemonIndexFromID
	ld a, l
	cp LOW(MIMIKYU)
	jr nz, .no_block
	ld a, h
	cp HIGH(MIMIKYU)
	jr nz, .no_block
	; Sound moves and Infiltrator hit the holder through a Substitute.
	call SwitchTurn
	call UserMoveBypassesSubstitute_Core
	call SwitchTurn
	jr c, .check_busted
	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVar
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .no_block
.check_busted
	call GetDisguiseFlag
	and [hl]
	jr nz, .no_block ; already busted
	; cancel the damage, but keep the move's secondary effects:
	; zero wCurDamage and neutralize the effectiveness text
	xor a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ld [wCriticalHit], a
	ld a, [wTypeModifier]
	and $80
	or EFFECTIVE
	ld [wTypeModifier], a
	; AI prediction: block the damage but don't arm the real disguise bust.
	ld a, [wAIDamagePrediction]
	and a
	jr nz, .predicted
	; DisguisePresentation shows it after the animation, and only if the move hits
	ld hl, wDisguiseBusted + 1
	set 7, [hl]
.predicted
	call SwitchTurn
	scf
	ret
.no_block
	call SwitchTurn
	and a
	ret

DisguisePresentation:
; Deferred from DisguiseBlock; runs from the kingsrock hook (turn =
; attacker), after the move animation and HP bar update.
	ld hl, wDisguiseBusted + 1
	res 7, [hl]
	; if the move ultimately missed, the disguise never broke
	ld a, [wAttackMissed]
	and a
	ret nz
	call SwitchTurn ; the Disguise holder's side
	; only bust an actual Mimikyu with an intact disguise
	ldh a, [hBattleTurn]
	and a
	ld a, [wBattleMonSpecies]
	jr z, .got_species
	ld a, [wEnemyMonSpecies]
.got_species
	call GetPokemonIndexFromID
	ld a, l
	cp LOW(MIMIKYU)
	jp nz, SwitchTurn
	ld a, h
	cp HIGH(MIMIKYU)
	jp nz, SwitchTurn
	call GetDisguiseFlag
	ld b, a
	ld a, [hl]
	and b
	jp nz, SwitchTurn ; already busted
	ld a, [hl]
	or b
	ld [hl], a ; mark this slot's disguise as busted
	call ShowAbilityBannerBrief
	ld hl, DisguiseDecoyText
	call StdBattleTextbox
	; a minimized Mimikyu stays tiny
	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerMinimized]
	jr z, .got_minimized
	ld a, [wEnemyMinimized]
.got_minimized
	and a
	call z, LoadBrokenDisguisePic
	ld a, 1
	ldh [hBGMapMode], a
	ld hl, DisguiseBustedText
	call StdBattleTextbox
	jp SwitchTurn

GetDisguiseFlag:
; hl = the turn holder's wDisguiseBusted byte, a = its party slot's bit (bit 0
; if wild).
	ldh a, [hBattleTurn]
	and a
	jr z, .player
	ld hl, wDisguiseBusted + 1
	ld a, [wBattleMode]
	dec a ; WILDMON?
	ld a, 0
	jr z, .got_slot
	ld a, [wCurOTMon]
	jr .got_slot
.player
	ld hl, wDisguiseBusted
	ld a, [wCurBattleMon]
.got_slot
	and %111
	push bc
	ld b, a
	ld a, 1
	inc b
.shift
	dec b
	jr z, .shifted
	add a, a
	jr .shift
.shifted
	pop bc
	ret

ReapplyBrokenDisguiseIn::
; b = area whose pic was just reloaded
	ldh a, [hBattleTurn]
	push af
	ld a, b
	ldh [hBattleTurn], a
	call ReapplyBrokenDisguise
	pop af
	ldh [hBattleTurn], a
	ret

ReapplyBrokenDisguise:
; A Mimikyu that was already busted re-enters with the broken sprite.
	ldh a, [hBattleTurn]
	and a
	ld a, [wBattleMonSpecies]
	jr z, .got_species
	ld a, [wEnemyMonSpecies]
.got_species
	call GetPokemonIndexFromID
	ld a, l
	cp LOW(MIMIKYU)
	ret nz
	ld a, h
	cp HIGH(MIMIKYU)
	ret nz
	call GetDisguiseFlag
	and [hl]
	ret z
	; fallthrough

LoadBrokenDisguisePic:
; Load the busted pic: a 5x5 frontpic padded to 7x7, or a 6x6 backpic.
; Doubles: right-hand battlers have their pic in VRAM bank 1.
	push hl
	push de
	push bc
	ldh a, [hBGMapMode]
	push af
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	xor a
	ldh [hBGMapMode], a
	ldh a, [hBattleTurn]
	farcall_a DB_AreaHoldsPlayerMon
	jr nz, .backpic
	; enemy frontpic
	ld a, BANK(MimikyuBrokenFrontpic)
	ld hl, MimikyuBrokenFrontpic
	ld de, wDecompressScratch
	call FarDecompress
	ld de, wDecompressScratch
	ld hl, wDecompressScratch + 50 tiles
	call .Pad5x5To7x7
	ld de, vTiles2
	call .pic_dest
	ld de, wDecompressScratch + 50 tiles
	ld c, 7 * 7
	ldh a, [hROMBank]
	ld b, a
	call Get2bpp
	ld a, [wDoubleBattle]
	and a
	jr nz, .reset_vbk
	; animation frames -> VRAM bank 1, after the padded base pic
	ld a, BANK(vTiles3)
	ldh [rVBK], a
	ld hl, vTiles2 tile $31
	ld de, wDecompressScratch + 25 tiles
	ld c, 25
	ldh a, [hROMBank]
	ld b, a
	call Get2bpp
	jr .reset_vbk
.backpic
	ld a, BANK(MimikyuBrokenBackpic)
	ld hl, MimikyuBrokenBackpic
	ld de, wDecompressScratch
	call FarDecompress
	ld de, vTiles2 tile $31
	call .pic_dest
	ld de, wDecompressScratch
	ld c, 6 * 6
	ldh a, [hROMBank]
	ld b, a
	call Get2bpp
.reset_vbk
	xor a
	ldh [rVBK], a
	pop af
	ldh [rSVBK], a
	pop af
	ldh [hBGMapMode], a
	pop bc
	pop de
	pop hl
	ret

.pic_dest:
; de = singles pic address. Returns its real address in hl, with rVBK set.
	ld h, d
	ld l, e
	ld a, [wDoubleBattle]
	and a
	ret z
	ldh a, [hBattleTurn]
	ld b, a
	farcall DB_PicDestFor
	ret

.Pad5x5To7x7:
; de = 5x5 pic, hl = 7x7 destination. Same layout as PadFrontpic.
	xor a
	ld c, 7 * 16
	call .fill
	ld b, 5
.column
	xor a
	ld c, 2 * 16
	call .fill
	ld c, 5 * 16
.copy
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .copy
	dec b
	jr nz, .column
	xor a
	ld c, 7 * 16
	; fallthrough
.fill
	ld [hli], a
	dec c
	jr nz, .fill
	ret

; ==== Session 6 additions ================================================

RunSynchronizePar::
; Called (farcall) right after the attacker's move paralyzed the defender.
	ld hl, TryParalyzeOpponent
	jr RunSynchronize
RunSynchronizeBrn::
; Called right after the attacker's move burned the defender.
	ld hl, TryBurnOpponent
	jr RunSynchronize
RunSynchronizePsn::
; The attacker's move just poisoned the defender.
	call RunPoisonPuppeteer
	ld hl, TryPoisonOpponentContact
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVar
	bit SUBSTATUS_TOXIC, a
	jr z, RunSynchronize
	ld hl, TryToxicOpponent
	; fallthrough
RunSynchronize:
; Synchronize passes the status back. Attacker's turn.
	call GetOpponentAbility
	cp SYNCHRONIZE
	ret nz
	call SwitchTurn
	call RunGuardedStatusProc
	jp SwitchTurn

RunPoisonPuppeteer:
; Poison Puppeteer: the target also becomes confused.
	call GetTrueUserAbility
	cp POISON_PUPPETEER
	ret nz
	ld hl, TryConfuseOpponent
	; fallthrough
RunGuardedStatusProc:
; Run the status helper in hl with the Magic Bounce guard set, so an ability's
; status isn't reflected. Preserves the helper's flags.
	push hl
	ld hl, wDisguiseBusted + 1
	set 6, [hl]
	pop hl
	call _hl_
	ld hl, wDisguiseBusted + 1
	res 6, [hl]
	ret

AbilityEffectChanceMods::
	farcall ModernCloakOpp_Core
	jr z, .cloak_or_dust
; b = effect chance. Serene Grace doubles it. Carry if Sheer Force or Shield
; Dust removes it.
	push bc
	call GetOpponentIgnorableAbility
	pop bc
	cp SHIELD_DUST
	jr nz, .check_user_ability
.cloak_or_dust
	; Shield Dust blocks additional effects on its holder, not secondary
	; effects that benefit the attacker itself.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_DEFENSE_UP_HIT
	jr z, .check_user_ability
	cp EFFECT_ATTACK_UP_HIT
	jr z, .check_user_ability
	cp EFFECT_ALL_UP_HIT
	jr z, .check_user_ability
	cp EFFECT_SPEED_UP_HIT
	jr z, .check_user_ability
	cp EFFECT_RAPID_SPIN
	jr z, .check_user_ability
	cp EFFECT_SP_ATK_UP_HIT
	jr nz, .suppress
.check_user_ability
	call GetTrueUserAbility
	cp SHEER_FORCE
	jr z, .check_sheer_force
	cp SERENE_GRACE
	jr z, .double
	and a ; nc
	ret
.check_sheer_force
	call CurrentMoveHasSheerForceEffect
	jr c, .suppress
	and a ; this effect is not removable; nc
	ret
.double
	sla b
	ret nc
	ld b, $ff
	and a ; nc
	ret
.suppress
	ld a, b
	and a
	ret z ; no chance to suppress; nc
	scf
	ret

CurrentMoveHasSheerForceEffect::
; Carry if the move has a secondary effect Sheer Force can remove. Preserves
; bc, de and hl.
	push hl
	push de
	push bc
	; Some effects are shared with moves that have no secondary effect.
	ld hl, wPlayerMoveStruct + MOVE_CHANCE
	ldh a, [hBattleTurn]
	and a
	jr z, .got_chance
	ld hl, wEnemyMoveStruct + MOVE_CHANCE
.got_chance
	ld a, [hl]
	and a
	jr z, .no
	ld a, BATTLE_VARS_MOVE_POWER
	call GetBattleVar
	and a
	jr z, .no ; status moves never receive Sheer Force's damage boost
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	ld hl, SheerForceEffects
	ld de, 1
	call IsInArray
	jr c, .yes
.no
	pop bc
	pop de
	pop hl
	and a ; nc
	ret
.yes
	pop bc
	pop de
	pop hl
	scf
	ret

UserSheerForceSuppresses_Core::
; Carry if the user's Sheer Force removes this move's effects. Preserves bc
; and de.
	push bc
	call GetTrueUserAbility
	pop bc
	cp SHEER_FORCE
	jp z, CurrentMoveHasSheerForceEffect
	and a ; nc
	ret

SheerForceEffects:
; Excludes primary effects (Thief), recoil, thawing and user drawbacks.
; Includes Mortal Spin's hazard clearing.
	db EFFECT_POISON_HIT
	db EFFECT_BURN_HIT
	db EFFECT_FREEZE_HIT
	db EFFECT_PARALYZE_HIT
	db EFFECT_FLINCH_HIT
	db EFFECT_TRI_ATTACK
	db EFFECT_ATTACK_DOWN_HIT
	db EFFECT_DEFENSE_DOWN_HIT
	db EFFECT_SPEED_DOWN_HIT
	db EFFECT_SP_ATK_DOWN_HIT
	db EFFECT_SP_DEF_DOWN_HIT
	db EFFECT_SP_DEF_DOWN_DOUBLE_HIT
	db EFFECT_DEF_SPDEF_DOWN_HIT
	db EFFECT_ACCURACY_DOWN_HIT
	db EFFECT_EVASION_DOWN_HIT
	db EFFECT_DEFENSE_UP_HIT
	db EFFECT_ATTACK_UP_HIT
	db EFFECT_ALL_UP_HIT
	db EFFECT_SPEED_UP_HIT
	db EFFECT_SP_ATK_UP_HIT
	db EFFECT_SKY_ATTACK
	db EFFECT_CONFUSE_HIT
	db EFFECT_POISON_MULTI_HIT
	db EFFECT_SNORE
	db EFFECT_FLAME_WHEEL
	db EFFECT_SACRED_FIRE
	db EFFECT_TWISTER
	db EFFECT_STOMP
	db EFFECT_THUNDER
	db EFFECT_POISON_FANG
	db EFFECT_BLIZZARD
	db EFFECT_FAKE_OUT
	db EFFECT_FLARE_BLITZ
	db EFFECT_HURRICANE
	db EFFECT_SCALD
	db EFFECT_MORTAL_SPIN
	db EFFECT_RAPID_SPIN ; Gen VIII+ self Speed boost
	db EFFECT_VOLT_TACKLE
	db EFFECT_DIRE_CLAW
	db EFFECT_BARB_BARRAGE
	db EFFECT_HEX
	db EFFECT_SHELL_SIDE_ARM
	db EFFECT_FREEZE_DRY
	db EFFECT_BOUNCE
	db EFFECT_STEALTH_ROCK_HIT
	db EFFECT_EERIE_SPELL
	db -1

GetTrueUserAbility_b::
; farcall-safe wrapper: the user's effective ability, returned in b.
	call GetTrueUserAbility
	ld b, a
	ret

GetUserMoveWeather_b::
; Mega Sol only affects the user's own moves.
	call GetUserMoveWeather
	ld b, a
	ret

GetUserMoveWeather:
; a = the weather the user's moves see. Preserves bc, de and hl.
	call GetTrueUserAbility
	cp MEGA_SOL
	ld a, WEATHER_SUN
	ret z
	ld a, [wBattleWeather]
	ret

FoeUnnerveCheck_b::
; b = TRUE if the turn holder (a held-item holder) can't eat Berries because
; its opponent has Unnerve.
	call StackCallOpponentTurn
	; fallthrough
UnnerveCheck_b::
; b = TRUE if the turn holder's Unnerve stops its opponent from eating
; Berries.
	call CudChewReplaying_b
	ld a, b
	and a
	ld b, FALSE
	ret nz
	ld a, [wDoubleBattle]
	and a
	jr nz, .doubles
	call GetTrueUserAbility
	cp UNNERVE
	ld b, FALSE
	ret nz
	call UserHasFainted
	ret z
	inc b
	ret
.doubles
	; Check both foes, even if a slot is empty.
	push hl
	farcall DB_TargetPosition
	and 1
	xor 1
	ld b, a
	farcall_a DB_EffectiveAbilityAt
	cp UNNERVE
	jr z, .blocked
	ld a, b
	xor 2
	farcall_a DB_EffectiveAbilityAt
	cp UNNERVE
	ld b, FALSE
	jr nz, .done
.blocked
	ld b, TRUE
.done
	pop hl
	ret

GetOpponentAbility_b::
; farcall-safe wrapper: the opponent's effective ability, returned in b.
	call GetOpponentAbility
	ld b, a
	ret

GetPlayerAbilityEffective_b::
; farcall-safe wrapper: the player's effective ability, returned in b.
	call GetPlayerAbilityEffective
	ld b, a
	ret

GetEnemyAbilityEffective_b::
; farcall-safe wrapper: the enemy's effective ability, returned in b.
	call GetEnemyAbilityEffective
	ld b, a
	ret

GetAbilityFlags_b::
; For farcalls: b = ability. Returns its flags in b.
	ld a, b
	call GetAbilityFlags
	ld b, a
	ret

TransformCopyAbility::
; Transform copies the target's ability, unless it has ABILFLAG_NO_TRANSFORM.
; The new ability starts in TransformedAbilityStart.
	push hl
	push bc
	ld c, FALSE ; start pending?
	ld a, BATTLE_VARS_ABILITY_OPP
	call GetBattleVar
	and a
	jr z, .done ; target has no ability; keep ours
	ld b, a
	call GetAbilityFlags
	and ABILFLAG_NO_TRANSFORM
	jr nz, .done
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVarAddr
	ld a, [hl]
	cp b
	jr z, .same_ability
	inc c ; TRUE
.same_ability
	ld [hl], b
	call RefreshWeatherSuppression ; preserves c
.done
	ldh a, [rSVBK]
	push af
	ld a, BANK(wTransformedAbilityPending)
	ldh [rSVBK], a
	ld a, c
	ld [wTransformedAbilityPending], a
	pop af
	ldh [rSVBK], a
	pop bc
	pop hl
	ret

TransformedAbilityStart::
; Start the copied ability as if the mon had just entered, unless it already
; had it. Also ends Neutralizing Gas if its holder transformed.
	call CheckNeutralizingGasEnded
	ldh a, [rSVBK]
	push af
	ld a, BANK(wTransformedAbilityPending)
	ldh [rSVBK], a
	ld a, [wTransformedAbilityPending]
	ld b, a
	xor a
	ld [wTransformedAbilityPending], a
	pop af
	ldh [rSVBK], a
	ld a, b
	and a
	ret z
	call UserHasFainted
	ret z
	call GetTrueUserAbility
	cp IMPOSTER
	ret z
	ld hl, BattleEntryAbilitiesNonfainted
	call BattleJumptable
	ld a, [wTempByteValue]
	inc a ; $ff = Imposter
	ret z
	jp RunHealingItemUpdatesBoth

RecordDamageCalcPower_Core::
; d = the base power damagecalc is about to use. Preserves bc, de.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDamageCalcBasePower)
	ldh [rSVBK], a
	ld a, d
	ld [wDamageCalcBasePower], a
	pop af
	ldh [rSVBK], a
	ret

TechnicianBoostsCurrentHit:
; Carry if the move's base power is 60 or less. Moves that double their damage
; after stab are counted here.
	push bc
	push de
	push hl
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDamageCalcBasePower)
	ldh [rSVBK], a
	ld a, [wDamageCalcBasePower]
	ld b, a
	pop af
	ldh [rSVBK], a
	ld c, 0 ; doublings still to come
	call .CountLaterDoublings
	ld a, b
	inc c
.double_loop
	dec c
	jr z, .threshold
	add a
	jr nc, .double_loop
	and a ; overflowed: far above 60
	jr .done
.threshold
	cp 60 + 1 ; carry if 60 or less
.done
	pop hl
	pop de
	pop bc
	ret

.CountLaterDoublings:
; c += doublings the move's own command applies after stab.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_FURY_CUTTER
	jr z, .fury_cutter
	cp EFFECT_ROLLOUT
	jr z, .rollout
	cp EFFECT_ACROBATICS
	jr z, .acrobatics
	cp EFFECT_AVALANCHE
	jr z, .avalanche
	cp EFFECT_HEX
	jr z, .hex
	cp EFFECT_BARB_BARRAGE
	jr z, .barb_barrage
	cp EFFECT_PURSUIT
	ret nz
	; Pursuit: doubled against a target that is switching out
	call PursuitInterceptsSwitch
	ret nc
	inc c
	ret

.acrobatics
	; doubled when the user holds nothing
	ld hl, wBattleMonItem
	ldh a, [hBattleTurn]
	and a
	jr z, .got_acrobatics_item
	ld hl, wEnemyMonItem
.got_acrobatics_item
	ld a, [hl]
	and a
	ret nz
	inc c
	ret

.avalanche
	; The AI predicts before the turn's attacks, so use normal power.
	ld a, [wAIDamagePrediction]
	and a
	ret nz
	farcall AvalancheShouldDouble_Core
	ret z
	inc c
	ret

.barb_barrage
	; The venoshockdouble command only checks poison.
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and 1 << PSN
	ret z
	inc c
	ret

.hex
	; Hex and Infernal Parade: doubled against a statused target
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and a
	ret z
	inc c
	ret

.fury_cutter
	; Fury Cutter doubles min(count, 3) - 1 times.
	ld hl, wPlayerFuryCutterCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_fury_cutter_count
	ld hl, wEnemyFuryCutterCount
.got_fury_cutter_count
	ld c, [hl]
	farcall CheckParentalBondSecondHit_Core ; preserves bc
	jr c, .fury_cutter_counted
	inc c
.fury_cutter_counted
	ld a, c
	cp 3 + 1
	jr c, .fury_cutter_capped
	ld a, 3
.fury_cutter_capped
	and a
	jr z, .fury_cutter_doublings
	dec a
.fury_cutter_doublings
	ld c, a
	ret

.rollout
	; Rollout doubles count + Defense Curl - 1 times.
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and SLP
	ret nz
	ld hl, wPlayerRolloutCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_rollout_count
	ld hl, wEnemyRolloutCount
.got_rollout_count
	ld c, [hl]
	ld a, BATTLE_VARS_SUBSTATUS2
	call GetBattleVar
	bit SUBSTATUS_CURLED, a
	ret z
	inc c
	ret

CheckPlayerIsTrapped::
; Carry if the player's mon is trapped. Doubles: check each foe.
	ld a, [wDoubleBattle]
	and a
	jr z, CheckPlayerIsTrapped_One
	farcall DB_CheckPlayerTrapped
	ret

CheckPlayerIsTrapped_One::
	ld a, [wBattleMonType1]
	cp GHOST
	jr z, .free
	ld a, [wBattleMonType2]
	cp GHOST
	jr z, .free
	ld a, [wPlayerWrapCount]
	and a
	jr nz, .trapped
	farcall DB_EnemyHoldsPlayer ; Mean Look, Jaw Lock
	jr z, CheckOpponentTrapAbility
.trapped
	scf
	ret
.free
	and a
	ret

CheckOpponentTrapAbility::
; Carry if the ENEMY's ability prevents the player's mon from
; switching or fleeing. Preserves hl/de/bc.
	push hl
	push de
	push bc
	; Ghost-types can always leave (Gen 6 rules)
	ld a, [wBattleMonType1]
	cp GHOST
	jr z, .free
	ld a, [wBattleMonType2]
	cp GHOST
	jr z, .free
	call GetEnemyAbilityEffective
	cp SHADOW_TAG
	jr z, .shadow_tag
	cp MAGNET_PULL
	jr z, .magnet_pull
	cp ARENA_TRAP
	jr nz, .free
	; Arena Trap only traps grounded mons
	ld a, [wBattleMonType1]
	cp FLYING
	jr z, .free
	ld a, [wBattleMonType2]
	cp FLYING
	jr z, .free
	call GetPlayerAbilityEffective
	cp KLUTZ
	jr z, .player_grounded
	ld a, [wBattleMonItem]
	cp AIR_BALLOON
	jr z, .free
.player_grounded
	call GetPlayerAbilityEffective
	cp LEVITATE
	jr z, .free
	jr .trapped
.shadow_tag
	; Shadow Tag doesn't trap another Shadow Tag holder (Gen 4 rules)
	call GetPlayerAbilityEffective
	cp SHADOW_TAG
	jr z, .free
	jr .trapped
.magnet_pull
	; only Steel-types are trapped
	ld a, [wBattleMonType1]
	cp STEEL
	jr z, .trapped
	ld a, [wBattleMonType2]
	cp STEEL
	jr z, .trapped
.free
	pop bc
	pop de
	pop hl
	and a
	ret
.trapped
	pop bc
	pop de
	pop hl
	scf
	ret

CheckPlayerTrapsEnemy::
; Carry if the PLAYER's ability prevents the enemy mon from
; fleeing or switching. Preserves hl/de/bc.
	push hl
	push de
	push bc
	ld a, [wEnemyMonType1]
	cp GHOST
	jr z, .free
	ld a, [wEnemyMonType2]
	cp GHOST
	jr z, .free
	call GetPlayerAbilityEffective
	cp SHADOW_TAG
	jr z, .shadow_tag
	cp MAGNET_PULL
	jr z, .magnet_pull
	cp ARENA_TRAP
	jr nz, .free
	ld a, [wEnemyMonType1]
	cp FLYING
	jr z, .free
	ld a, [wEnemyMonType2]
	cp FLYING
	jr z, .free
	call GetEnemyAbilityEffective
	cp KLUTZ
	jr z, .enemy_grounded
	ld a, [wEnemyMonItem]
	cp AIR_BALLOON
	jr z, .free
.enemy_grounded
	call GetEnemyAbilityEffective
	cp LEVITATE
	jr z, .free
	jr .trapped
.shadow_tag
	call GetEnemyAbilityEffective
	cp SHADOW_TAG
	jr z, .free
	jr .trapped
.magnet_pull
	ld a, [wEnemyMonType1]
	cp STEEL
	jr z, .trapped
	ld a, [wEnemyMonType2]
	cp STEEL
	jr z, .trapped
.free
	pop bc
	pop de
	pop hl
	and a
	ret
.trapped
	pop bc
	pop de
	pop hl
	scf
	ret

RunPlayerSwitchOutAbilities::
; Natural Cure / Regenerator for the outgoing player mon (wLastPlayerMon).
; Called right before RecallPlayerMon; edits the party struct directly.
	call GetPlayerAbilityEffective
	cp NATURAL_CURE
	jr z, .natural_cure
	cp REGENERATOR
	ret nz
	ld a, [wLastPlayerMon]
	ld hl, wPartyMon1HP
	jr DoRegenerator
.natural_cure
	ld a, [wLastPlayerMon]
	ld hl, wPartyMon1Status
	call GetPartyLocation
	xor a
	ld [hl], a
	ret

RunEnemySwitchOutAbilities::
; Natural Cure / Regenerator for the outgoing enemy mon (wCurOTMon).
; Called before AI_Switch swaps it out.
	ld a, [wBattleMode]
	dec a ; WILDMON?
	ret z
	call GetEnemyAbilityEffective
	cp NATURAL_CURE
	jr z, .natural_cure
	cp REGENERATOR
	ret nz
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1HP
	jr DoRegenerator
.natural_cure
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1Status
	call GetPartyLocation
	xor a
	ld [hl], a
	ret

DoRegenerator:
; a = party index, hl = partymon 1 HP base. Heals 1/3 max HP, capped.
	call GetPartyLocation
	; skip if fainted
	ld a, [hli]
	ld b, a
	ld a, [hld]
	or b
	ret z
	; de = max HP / 3
	push hl
	inc hl
	inc hl ; -> max HP
	xor a
	ldh [hDividend + 0], a
	ldh [hDividend + 1], a
	ld a, [hli]
	ldh [hDividend + 2], a
	ld a, [hld]
	ldh [hDividend + 3], a
	ld a, 3
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 2]
	ld d, a
	ldh a, [hQuotient + 3]
	ld e, a
	; bc = max HP
	ld a, [hli]
	ld b, a
	ld c, [hl]
	pop hl
	; HP += de (big-endian in the struct)
	inc hl ; -> HP low
	ld a, [hl]
	add e
	ld [hld], a
	ld a, [hl]
	adc d
	ld [hli], a
	; cap at max HP: hl -> HP low, compare (high in a)
	ld d, a
	ld e, [hl]
	ld a, d
	cp b
	jr c, .done
	jr nz, .cap
	ld a, e
	cp c
	jr c, .done
	jr z, .done
.cap
	ld a, c
	ld [hld], a
	ld [hl], b
	ret
.done
	ret

; ==== Session 7 additions ================================================

ContraryCheckRaise::
; b = stat ($10: two stages, $20: three). Carry if Contrary turned the raise
; into a drop.
	ld a, [wLoweredStat]
	add a ; bit 7 -> carry
	jr c, .no ; this raise IS a Contrary inversion - don't recurse
	ld a, [wAttackMissed]
	and a
	jr nz, .no
	ld a, [wEffectFailed]
	and a
	jr nz, .no
	call GetTrueUserAbility
	cp CONTRARY
	jr z, .invert
.no
	and a
	ret
.invert
	call SwitchTurn
	; Lower the holder's own stat, skipping Mist and other protection.
	ld hl, wDisguiseBusted
	set 6, [hl] ; skip the AI 25% miss roll
	ld a, b
	and $3f
	ld [wLoweredStat], a
	farcall StatDownSkipProtect
	farcall BattleCommand_StatDownMessage
	call SwitchTurn
	; mark the pending statupmessage as handled; report success
	ld a, [wLoweredStat]
	or $80
	ld [wLoweredStat], a
	xor a
	ld [wFailedMessage], a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	scf
	ret

AbilityPiercesGhosts::
; Carry if Scrappy or Mind's Eye lets Normal and Fighting moves hit Ghosts.
	call GetTrueUserAbility
	cp SCRAPPY
	jr z, .yes
	cp MINDS_EYE
	jr z, .yes
	and a
	ret
.yes
	scf
	ret

CurrentMoveInList:
; hl = -1-terminated dw move-index list. Carry if the current move is in
; the list. Preserves de.
	push de
	push hl
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	call GetMoveIndexFromID
	ld b, h
	ld c, l
	pop hl
	ld de, 2
	call IsInHalfwordArray
	pop de
	ret

MoveIsPowder::
; a = runtime move ID. Carry if powder/spore; preserves hl, de, bc.
	push hl
	push de
	push bc
	call GetMoveIndexFromID
	ld b, h
	ld c, l
	ld hl, PowderMoves
	ld de, 2
	call IsInHalfwordArray
	pop bc
	pop de
	pop hl
	ret

AbilityCritLevelMods::
; c = crit stage. Super Luck adds one stage (capped at the table limit).
	call GetTrueUserAbility
	cp SUPER_LUCK
	ret nz
	inc c
	ld a, c
	cp 5
	ret c
	ld c, 4
	ret

AbilityPreventsFlinch::
	farcall ModernCloakOpp_Core
	jr z, .block
; Carry if the defender's ability blocks this flinch. No message.
	call GetOpponentIgnorableAbility
	cp INNER_FOCUS
	jr z, .block
	cp SHIELD_DUST
	jr z, .block
	and a ; nc
	ret
.block
	scf
	ret

RunSteadfast::
; Called when the turn holder loses its action to a flinch.
	call GetTrueUserAbility
	cp STEADFAST
	ret nz
	call BeginAbility
	ld b, SPEED
	call StatUpAbility
	call EndAbility
	; a maxed Speed shouldn't leave failure flags set mid-turn
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ld [wFailedMessage], a
	ret

RunStatDropReaction::
; Called after a successful stat-drop message. If the victim (the turn
; holder's opponent) has Defiant/Competitive, its Atk/SpA sharply rises.
	ld a, [wFailedMessage]
	and a
	ret nz
	; Drops from a partner never trigger these abilities.
	ld a, [wDBMirror]
	and a
	ret nz
	; Ability-driven drops always come from the opponent.
	ld a, [wAbilityStatDropFlag]
	and a
	jr nz, .from_opponent
	; Self-inflicted drops never trigger Defiant or Competitive.
	farcall CheckSelfInflictedStatDrop
	ret z
.from_opponent
	call GetOpponentAbility
	cp DEFIANT
	ld b, $10 | ATTACK
	jr z, .proc
	cp COMPETITIVE
	ld b, $10 | SP_ATTACK
	ret nz
.proc
	push bc
	call SwitchTurn
	call BeginAbility
	pop bc
	call StatUpAbility
	call EndAbility
	call SwitchTurn
	; restore the caller's success state (the drop DID land)
	xor a
	ld [wFailedMessage], a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ret

AbilityPreventsSelfdestruct::
; Carry if Damp blocks the user's selfdestructing move, which then fails.
	call GetOpponentIgnorableAbility
	cp DAMP
	jr z, .blocked_opp
	call GetTrueUserAbility
	cp DAMP
	jr z, .blocked_self
	cp MOLD_BREAKER
	ret z ; nc
	call FindDampOutsidePair
	ret nc
	call ShowOffPairAbilityBanner
	jr .fail
.blocked_opp
	call ShowEnemyAbilityBannerBrief
	jr .fail
.blocked_self
	call ShowAbilityBannerBrief
.fail
	ld a, 1
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ld [wDBMoveBlocked], a ; stop the spread loop before another target
	scf
	ret

FindDampOutsidePair:
; Carry and a = position when a live, unsuppressed bystander has Damp.
	ld a, [wDoubleBattle]
	and a
	ret z
	ld b, 0
.loop
	ld a, [wDBLoadedPlayer]
	cp b
	jr z, .next
	ld a, [wDBLoadedEnemy]
	cp b
	jr z, .next
	ld a, b
	farcall_a DB_EffectiveAbilityAt
	cp DAMP
	jr z, .found
.next
	inc b
	ld a, b
	cp NUM_DB_POSITIONS
	jr c, .loop
	ret ; nc
.found
	ld a, b
	scf
	ret

GetOpponentIgnorableAbility_b::
GetOppIgnorableAbility_b::
; farcall-safe wrapper: the opponent's effective (Mold Breaker-ignorable)
; ability, returned in b.
	call GetOpponentIgnorableAbility
	ld b, a
	ret

RunResidualStatusAbilities::
; Carry if Magic Guard ignores the damage or Poison Heal replaces it.
	call GetTrueUserAbility
	cp MAGIC_GUARD
	jr z, .no_damage
	cp POISON_HEAL
	jr z, .poison_heal
	and a ; nc
	ret
.poison_heal
	; heals 1/8 max HP while poisoned; burn damages normally
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and 1 << PSN
	ret z ; nc
	call CheckUserFullHP
	jr z, .no_damage
	call ShowAbilityBannerBrief
	farcall GetEighthMaxHP
	call AbilityRestoreUserHP
	ld hl, RegainedHealthText
	call StdBattleTextbox
	call EndAbility
.no_damage
	scf
	ret

CheckGenderMatchup::
; a = 0 for same gender, 1 for opposite, 2 if either is genderless. A mirrored
; partner's gender comes from its own party.
	ld a, MON_SPECIES
	call BattlePartyAttr
	ld a, [hl]
	ld [wCurPartySpecies], a
	ld a, [wCurBattleMon]
	ld [wCurPartyMon], a
	ld a, [wDBMirror]
	and 1 << DB_MIRROR_PLAYER_AREA_F
	assert PARTYMON == 0 && OTPARTYMON == 1
	ld [wMonType], a ; or OTPARTYMON
	farcall GetGender
	jr c, .genderless
	ld b, 1
	jr nz, .got_gender
	dec b
.got_gender
	push bc
	ld a, [wDBMirror]
	bit DB_MIRROR_ENEMY_AREA_F, a
	jr z, .enemy_gender
	ld a, MON_SPECIES
	call OTPartyAttr
	ld a, [hl]
	ld [wCurPartySpecies], a
	ld a, [wCurOTMon]
	ld [wCurPartyMon], a
	xor a ; PARTYMON
	jr .got_type
.enemy_gender
	ld a, [wTempEnemyMonSpecies]
	ld [wCurPartySpecies], a
	; Both wild and trainer mons keep it in wEnemyMonShinyGenderFlags.
	ld a, WILDMON
.got_type
	ld [wMonType], a
	farcall GetGender
	pop bc
	jr c, .genderless
	ld a, 1
	jr nz, .got_enemy_gender
	dec a
.got_enemy_gender
	xor b ; 0 = same, 1 = opposite
	ret
.genderless
	ld a, 2
	ret

BattleCommand_EffectChance_Core::
; Includes Serene Grace and Sheer Force.
	xor a
	ld [wEffectFailed], a
	; Attacker-beneficial secondaries still activate on a Substitute hit.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_DEFENSE_UP_HIT
	jr z, .check_chance
	cp EFFECT_ATTACK_UP_HIT
	jr z, .check_chance
	cp EFFECT_ALL_UP_HIT
	jr z, .check_chance
	cp EFFECT_SPEED_UP_HIT
	jr z, .check_chance
	cp EFFECT_RAPID_SPIN
	jr z, .check_chance
	cp EFFECT_SP_ATK_UP_HIT
	jr z, .check_chance
	callfar CheckSubstituteOpp
	jr nz, .failed
.check_chance
	ld hl, wPlayerMoveStruct + MOVE_CHANCE
	ldh a, [hBattleTurn]
	and a
	jr z, .got_move_chance
	ld hl, wEnemyMoveStruct + MOVE_CHANCE
.got_move_chance
	ld b, [hl]
	call AbilityEffectChanceMods
	jr c, .failed ; Sheer Force

	; $ff is guaranteed, so skip the roll.
	ld a, b
	cp $ff
	ret z
	call BattleRandom
	cp b
	ret c

.failed
	ld a, 1
	ld [wEffectFailed], a
	and a
	ret

BattleDefSpDefDownHit_Core::
; Octazooka: one roll lowers both defenses, with one message.
	callfar BattleCommand_EffectChance
	ld a, [wEffectFailed]
	and a
	ret nz
	ld a, [wAttackMissed]
	and a
	ret nz
	callfar BattleCommand_DeferStatMessages
	callfar BattleCommand_DefenseDown
	callfar BattleCommand_StatDownMessage
	callfar BattleCommand_ResetMiss
	callfar BattleCommand_SpecialDefenseDown
	callfar BattleCommand_StatDownMessage
	callfar BattleCommand_FlushStatMessages
	ret

BattleOHKO_Core::
; Includes Sturdy.
	call ResetDamage
	ld a, [wTypeModifier]
	and $7f
	jr z, .no_effect
	; Sturdy is immune to OHKO moves (classic effect)
	call GetOpponentIgnorableAbility
	cp STURDY
	jr z, .sturdy
	ld hl, wEnemyMonLevel
	ld de, wBattleMonLevel
	ld bc, wPlayerMoveStruct + MOVE_ACC
	ldh a, [hBattleTurn]
	and a
	jr z, .got_move_accuracy
	push hl
	ld h, d
	ld l, e
	pop de
	ld bc, wEnemyMoveStruct + MOVE_ACC
.got_move_accuracy
	ld a, [de]
	sub [hl]
	jr c, .no_effect
	add a
	ld e, a
	ld a, [bc]
	add e
	jr nc, .finish_ohko
	ld a, $ff
.finish_ohko
	ld [bc], a
	callfar BattleCommand_CheckHit
	ld hl, wCurDamage
	ld a, $ff
	ld [hli], a
	ld [hl], a
	ld a, $2
	ld [wCriticalHit], a
	ret

.sturdy
	call ShowEnemyAbilityBannerBrief
.no_effect
	ld a, $ff
	ld [wCriticalHit], a
	ld a, $1
	ld [wAttackMissed], a
	ret

BattleRecoil_Core::
; Includes Rock Head and Magic Guard.
	ld a, [wAttackMissed]
	and a
	ret nz
	call UserHasFainted
	ret z
	; Struggle recoil: a share of max HP that no ability stops.
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	call GetMoveIndexFromID
	ld b, h
	ld c, l
	ld a, h
	cp HIGH(STRUGGLE)
	jr nz, .ordinary
	ld a, l
	cp LOW(STRUGGLE)
	jr nz, .ordinary
	ld d, 1
	call GetUserMaxHPFraction
	ld a, 25
	jr .fraction
.ordinary
	call GetTrueUserAbility
	cp MAGIC_GUARD
	ret z
	cp ROCK_HEAD
	ret z
	; Recoil is 33%, except Take Down and Submission (25%) and Head Smash (50%).
	ld a, b
	cp HIGH(HEAD_SMASH)
	jr nz, .not_head_smash
	ld a, c
	cp LOW(HEAD_SMASH)
	ld a, 50
	jr z, .damage_fraction
.not_head_smash
	ld a, b
	and a
	jr nz, .third
	ld a, c
	cp TAKE_DOWN
	jr z, .quarter
	cp SUBMISSION
	jr z, .quarter
.third
	ld a, 33
	jr .damage_fraction
.quarter
	ld a, 25
.damage_fraction
	ld d, a
	farcall ParentalBondRecoilDamage_Core
	ld a, b
	or c
	ret z
	ld a, d
.fraction
; bc = source amount; a = percentage. Round to nearest, minimum 1.
	ldh [hMultiplier], a
	xor a
	ldh [hMultiplicand + 0], a
	ld a, b
	ldh [hMultiplicand + 1], a
	ld a, c
	ldh [hMultiplicand + 2], a
	call Multiply
	ldh a, [hProduct + 3]
	add 50
	ldh [hProduct + 3], a
	ldh a, [hProduct + 2]
	adc 0
	ldh [hProduct + 2], a
	ldh a, [hProduct + 1]
	adc 0
	ldh [hProduct + 1], a
	ld a, 100
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 2]
	ld b, a
	ldh a, [hQuotient + 3]
	ld c, a
	ld a, b
	or c
	jr nz, .recoil
	inc c
.recoil
	push bc
	ld d, 1
	call GetUserMaxHPFraction ; refresh HP-bar maximum for the user
	pop bc
	farcall SubtractHPFromUser
	ld hl, RecoilText
	jp StdBattleTextbox

PunchMoves:
; Iron Fist: punching moves in this game
	dw COMET_PUNCH
	dw MEGA_PUNCH
	dw FIRE_PUNCH
	dw ICE_PUNCH
	dw THUNDERPUNCH
	dw DIZZY_PUNCH
	dw MACH_PUNCH
	dw DYNAMICPUNCH
	dw SHADOW_PUNCH
	dw BULLET_PUNCH
	dw DRAIN_PUNCH
	dw PIXIE_PUNCH
	dw RAGE_FIST
	dw HAMMER_ARM
	dw HEADLONGRUSH
	dw METEOR_MASH
	dw SKY_UPPERCUT
	dw JET_PUNCH
	dw -1

SliceMoves:
; Sharpness: slicing moves in this game
	dw CUT
	dw RAZOR_LEAF
	dw SLASH
	dw FURY_CUTTER
	dw BITTER_BLADE
	dw AIR_SLASH
	dw LEAF_BLADE
	dw X_SCISSOR
	dw SOLAR_BLADE
	dw AERIAL_ACE
	dw NIGHT_SLASH
	dw PSYCHO_CUT
	dw SACRED_SWORD
	dw AIR_CUTTER
	dw CROSS_POISON
	dw KOWTOW_CLEAVE
	dw STONE_AXE
	dw -1

PulseMoves:
; Mega Launcher: aura/pulse moves in this game
	dw DARK_PULSE
	dw DRAGON_PULSE
	dw WATER_PULSE
	dw AURA_SPHERE
	dw -1

SoundMoves:
; Soundproof: sound-based moves in this game
	dw GROWL
	dw ROAR
	dw SING
	dw SUPERSONIC
	dw SCREECH
	dw SNORE
	dw PERISH_SONG
	dw BUG_BUZZ
	dw HYPER_VOICE
	dw DISARMING_VOICE
	dw SNARL
	dw EERIE_SPELL
	dw HEAL_BELL ; no foe target; counts for Throat Spray
	dw -1

BallBombMoves:
; Bulletproof: ball and bomb moves in this game
	dw EGG_BOMB
	dw BARRAGE
	dw SLUDGE_BOMB
	dw OCTAZOOKA
	dw ZAP_CANNON
	dw SHADOW_BALL
	dw AURA_SPHERE
	dw ENERGY_BALL
	dw FOCUS_BLAST
	dw GYRO_BALL
	dw ROCK_BLAST
	dw SEED_BOMB
	dw BULLET_SEED
	dw WEATHER_BALL
	dw ELECTRO_BALL
	dw ROCK_WRECKER
	dw -1

WindMoves:
; Wind Rider: wind moves in this game
	dw GUST
	dw WHIRLWIND
	dw BLIZZARD
	dw AEROBLAST
	dw ICY_WIND
	dw TWISTER
	dw HURRICANE
	dw HEAT_WAVE
	dw AIR_CUTTER
	dw PETAL_BLIZZARD
	dw FAIRY_WIND
	dw -1

PowderMoves:
; Powder and spore moves blocked by Grass typing and Overcoat.
	dw POISONPOWDER
	dw STUN_SPORE
	dw SLEEP_POWDER
	dw SPORE
	dw COTTON_SPORE
	dw -1

BiteMoves:
; Strong Jaw: biting moves
	dw BITE
	dw CRUNCH
	dw HYPER_FANG
	dw FIRE_FANG
	dw ICE_FANG
	dw THUNDER_FANG
	dw POISON_FANG
	dw PSYCHIC_FANGS
	dw JAW_LOCK
	dw -1

TryEnemyFlee_Core::
; Carry if the wild mon flees.
	ld a, [wBattleMode]
	dec a
	jr nz, .Stay
	; Ghosts ignore binding and escape prevention as well as trap abilities.
	ld a, [wEnemyMonType1]
	cp GHOST
	jr z, .CanFlee
	ld a, [wEnemyMonType2]
	cp GHOST
	jr z, .CanFlee

	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_CANT_RUN, a
	jr nz, .Stay

	ld a, [wEnemyWrapCount]
	and a
	jr nz, .Stay

	; trapping abilities
	call CheckPlayerTrapsEnemy
	jr c, .Stay
.CanFlee
	ld a, [wEnemyMonStatus]
	and SLP ; only sleep pins a wild mon
	jr nz, .Stay

	ld a, [wTempEnemyMonSpecies]
	call GetPokemonIndexFromID
	ld b, h
	ld c, l
	ld de, 2
	ld hl, AlwaysFleeMons
	call IsInHalfwordArray
	jr c, .Flee

	call BattleRandom
	add a, a
	jr nc, .Stay

	push af
	; de preserved from last call
	ld hl, OftenFleeMons
	call IsInHalfwordArray
	pop de
	jr c, .Flee

	ld a, d
	cp 20 percent ; doubled by the add a, a above
	jr nc, .Stay

	ld de, 2
	ld hl, SometimesFleeMons
	call IsInHalfwordArray
	jr c, .Flee

.Stay:
	and a
	ret

.Flee:
	scf
	ret

INCLUDE "data/wild/flee_mons.asm"

TriageMoves:
; Triage: HP-restoring moves
	dw ABSORB
	dw MEGA_DRAIN
	dw GIGA_DRAIN
	dw LEECH_LIFE
	dw DREAM_EATER
	dw DRAIN_PUNCH
	dw DRAINING_KISS
	dw BITTER_BLADE
	dw HORN_LEECH
	dw RECOVER
	dw SOFTBOILED
	dw ROOST
	dw REST
	dw MILK_DRINK
	dw MORNING_SUN
	dw SYNTHESIS
	dw MOONLIGHT
	dw SLACK_OFF
	dw WISH
	dw -1

UserCantRest::
; Carry if the user's ability prevents Rest.
	call GetTrueUserAbility
	cp INSOMNIA
	jr z, .prevented
	cp VITAL_SPIRIT
	jr z, .prevented
	cp LEAF_GUARD
	jr nz, .allowed
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	jr z, .prevented
.allowed
	and a
	ret
.prevented
	scf
	ret

INCLUDE "data/abilities/flags.asm"


; ==== Item state (WRAM bank 2) ====
; c = side (0 player, 1 enemy)

GetItemStateAddrs:
; c = side -> hl = flags addr, de = consumed-item addr
	ld hl, wPlayerItemStateFlags
	ld de, wPlayerConsumedItem
	ld a, c
	and a
	ret z
	ld hl, wEnemyItemStateFlags
	ld de, wEnemyConsumedItem
	ret

ReadItemStateFlags::
; c = side -> b = flags
	push hl
	push de
	call GetItemStateAddrs
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlayerItemStateFlags)
	ldh [rSVBK], a
	ld b, [hl]
	pop af
	ldh [rSVBK], a
	pop de
	pop hl
	ret

WriteItemStateFlags::
; c = side, b = flags
	push hl
	push de
	call GetItemStateAddrs
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlayerItemStateFlags)
	ldh [rSVBK], a
	ld [hl], b
	pop af
	ldh [rSVBK], a
	pop de
	pop hl
	ret

ReadConsumedItem::
; c = side -> b = recorded item id (0 = none)
	push hl
	push de
	call GetItemStateAddrs
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlayerConsumedItem)
	ldh [rSVBK], a
	ld a, [de]
	ld b, a
	pop af
	ldh [rSVBK], a
	pop de
	pop hl
	ret

WriteConsumedItem::
; c = side, b = item id
	push hl
	push de
	call GetItemStateAddrs
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlayerConsumedItem)
	ldh [rSVBK], a
	ld a, b
	ld [de], a
	pop af
	ldh [rSVBK], a
	pop de
	pop hl
	ret

GetUserSide:
; -> c = the turn holder's side (0 = player, 1 = enemy)
	ldh a, [hBattleTurn]
	and a
	ld c, 0
	ret z
	inc c
	ret

InitAbilityItemState::
	farcall InitRecycleItems_Core
; Farcalled from the battle-start send-out (replaces the plain wInAbility
; clear there). Zeroes held-item state and once-per-battle ability state.
	farcall InitSupremeHistory_Core
	xor a
	ld [wInAbility], a
	ld b, a
	ld c, 0
	call WriteItemStateFlags
	call WriteConsumedItem
	ld bc, 1
	call WriteItemStateFlags
	call WriteConsumedItem
	; Supersweet Syrup is once per battle for each party member.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlayerSyrupUsedFlags)
	ldh [rSVBK], a
	xor a
	ld [wPlayerSyrupUsedFlags], a
	ld [wEnemySyrupUsedFlags], a
	pop af
	ldh [rSVBK], a
	ret

ClearUserItemState:
; Clears the item state for the side whose mon is entering (turn holder).
	push bc
	call GetUserSide
	ld b, 0
	call WriteItemStateFlags
	call WriteConsumedItem
	pop bc
	ret

ClearUserItemState_Core::
; Called on switch-in only, so Skill Swap can't erase the state.
	jp ClearUserItemState

RecordConsumedItem::
; Called before ConsumeHeldItem clears the item. de = the holder's item.
; Records it and arms Cud Chew.
	push hl
	push de
	push bc
	; which side holds the item? de is either wBattleMonItem (WRAM0) or
	; wEnemyMonItem (banked WRAM): the high bytes differ.
	ld a, d
	cp HIGH(wBattleMonItem)
	ld c, 0
	jr z, .got_side
	ld c, 1
.got_side
	ld a, [de]
	ld e, a ; e = item id
	ld b, a
	; a popped Air Balloon can't be recycled
	push hl
	push de
	push bc
	farcall GetItemHeldEffect
	ld a, b
	pop bc
	pop de
	pop hl
	cp HELD_AIR_BALLOON
	jr z, .recorded
	call WriteConsumedItem
	farcall WriteRecycleItem_Core
.recorded
	call ReadItemStateFlags
	set 0, b ; consumed a held item
	; Cud Chew replays HP Berries at the end of the next turn
	push bc
	ld a, c
	and a
	jr nz, .enemy_ability
	call GetPlayerAbilityEffective
	jr .got_ability
.enemy_ability
	call GetEnemyAbilityEffective
.got_ability
	cp CUD_CHEW
	pop bc
	jr nz, .store
	; Any Berry. Check item IDs, as other items share the held effects.
	push bc
	ld b, e
	call IsBerryItem_Core
	pop bc
	jr nc, .store
	set 2, b
.store
	call WriteItemStateFlags
	pop bc
	pop de
	pop hl
	ret

; --- Entry abilities ------------------------------------------------------

DownloadAbility:
; Download: raise Attack or Sp. Atk, whichever faces the lower defense. Ties
; go to Sp. Atk.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wEnemyMonDefense)
	ldh [rSVBK], a
	ld hl, wEnemyMonDefense
	ld de, wEnemyMonSpclDef
	ldh a, [hBattleTurn]
	and a
	jr z, .got_stats
	ld hl, wBattleMonDefense
	ld de, wBattleMonSpclDef
.got_stats
	; bc = Defense
	ld a, [hli]
	ld b, a
	ld c, [hl]
	; hl = Sp.Def
	ld a, [de]
	ld h, a
	inc de
	ld a, [de]
	ld l, a
	pop af
	ldh [rSVBK], a
	; Doubles: compare the totals over both foes (Gen V+).
	ld a, [wDoubleBattle]
	and a
	jr z, .compare
	push hl
	push bc
	farcall DB_OtherFoeDefenses ; bc = Defense, de = Special Defense
	pop hl
	add hl, bc
	ld b, h
	ld c, l
	pop hl
	add hl, de
.compare
	; Def < SpDef -> raise Attack, else raise Sp.Atk
	ld a, b
	cp h
	jr c, .raise_attack
	jr nz, .raise_spatk
	ld a, c
	cp l
	jr c, .raise_attack
.raise_spatk
	ld b, SP_ATTACK
	jr .raise
.raise_attack
	ld b, ATTACK
.raise
	call BeginAbility
	call StatUpAbility
	jp EndAbility

SupersweetSyrupAbility:
; Lowers evasion on entry, once per party member per battle.
	call CheckAndMarkSupersweetSyrup
	ret c
	call ShowAbilityBannerBrief
	ld hl, .lower
	jp RunForAllFoes
.lower
	call OppHasFainted
	ret z
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ld b, EVASION
	call AbilityLowerOppStat
	jp EndAbility

CheckAndMarkSupersweetSyrup:
; Carry if this party member already used it.
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy_index
	ldh a, [rSVBK]
	push af
	ld a, BANK(wCurBattleMon)
	ldh [rSVBK], a
	ld a, [wCurBattleMon]
	ld c, a
	jr .select_state_bank
.enemy_index
	ld a, [wCurOTMon]
	ld c, a
	ldh a, [rSVBK]
	push af
.select_state_bank
	ld a, BANK(wPlayerSyrupUsedFlags)
	ldh [rSVBK], a
	ld hl, wPlayerSyrupUsedFlags
	ldh a, [hBattleTurn]
	and a
	jr z, .got_side
	inc hl
.got_side
	ld a, c
	ld b, 1
	and a
	jr z, .got_mask
.mask_loop
	sla b
	dec a
	jr nz, .mask_loop
.got_mask
	ld a, [hl]
	and b
	jr nz, .already_used
	ld a, [hl]
	or b
	ld [hl], a
	pop af
	ldh [rSVBK], a
	and a
	ret
.already_used
	pop af
	ldh [rSVBK], a
	scf
	ret

CopyOppMovesToBuffer:
; Copies the opponent's four move ids to wBuffer1-4 (bank-safe).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wEnemyMonMoves)
	ldh [rSVBK], a
	ld hl, wEnemyMonMoves
	ldh a, [hBattleTurn]
	and a
	jr z, .got_moves
	ld hl, wBattleMonMoves
.got_moves
	ld de, wBuffer1
	ld bc, NUM_MOVES
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ret

ForewarnAbility:
; Reveal the foes' strongest move. Status moves are never revealed; ties are
; random.
	xor a
	ld [wDBScanBest], a
	ld [wDBScanMove], a
	ld [wDBScanTies], a
	ld hl, ForewarnScanFoe
	call RunForAllFoes
	ld a, [wDBScanMove]
	and a
	ret z ; no damaging moves: Forewarn stays silent
	call ShowAbilityBannerBrief
	ld a, [wDBScanMove]
	call AbilityBufferMoveName
	ld hl, ForewarnAlertText
	jp StdBattleTextbox

ForewarnScanFoe:
; The loaded foe's moves against the best so far (wDBScan*).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBuffer1)
	ldh [rSVBK], a
	call CopyOppMovesToBuffer
	ld hl, wBuffer1
	ld a, [wDBScanBest]
	ld b, a ; best power
	ld a, [wDBScanMove]
	ld c, a ; chosen move id
	ld e, NUM_MOVES
.scan
	ld a, [hli]
	and a
	jr z, .scanned
	ld d, a
	push hl
	push de
	push bc
	call ForewarnMovePower
	pop bc
	pop de
	pop hl
	and a
	jr z, .next ; status move
	cp b
	jr c, .next
	jr z, .tie
	; a new best: it is the only candidate so far
	ld b, a
	ld c, d
	ld a, 1
	ld [wDBScanTies], a
	jr .next
.tie
	; reservoir pick: the n-th equally strong move replaces the choice 1/n
	ld a, [wDBScanTies]
	inc a
	ld [wDBScanTies], a
	push hl
	push de
	push bc
	call BattleRandomRange
	pop bc
	pop de
	pop hl
	and a
	jr nz, .next
	ld c, d
.next
	dec e
	jr nz, .scan
.scanned
	ld a, b
	ld [wDBScanBest], a
	ld a, c
	ld [wDBScanMove], a
	pop af
	ldh [rSVBK], a
	ret

ForewarnMovePower:
; a = move. OHKO, counter and variable-power moves have special ranks.
	push de
	ld e, a
	ld l, a
	ld a, MOVE_EFFECT
	call GetMoveAttribute
	cp EFFECT_OHKO
	jr z, .ohko
	cp EFFECT_COUNTER
	jr z, .counter
	cp EFFECT_MIRROR_COAT
	jr z, .counter
	cp EFFECT_STATIC_DAMAGE
	jr z, .variable ; ROM data stores Sonic Boom/Dragon Rage's fixed damage
	cp EFFECT_HIDDEN_POWER
	jr z, .hidden_power ; its table power is a placeholder 1, not "variable"
	ld l, e
	ld a, MOVE_POWER
	call GetMoveAttribute
	cp 1
	jr z, .variable
	and a
	jr nz, .done
	ld l, e
	ld a, MOVE_CATEGORY
	call GetMoveAttribute
	cp CATEGORIZE_STATUS
	jr nz, .variable
	xor a
	jr .done
.ohko
	ld a, 150
	jr .done
.counter
	ld a, 120
	jr .done
.hidden_power
	ld a, HIDDEN_POWER_BASE_POWER
	jr .done
.variable
	ld a, 80
.done
	pop de
	ret

AnticipationAbility:
; Shudders (once) if any foe has a super-effective or OHKO move.
	xor a
	ld [wDBScanBest], a
	ld hl, AnticipationScanFoe
	call RunForAllFoes
	ld a, [wDBScanBest]
	and a
	ret z
	call ShowAbilityBannerBrief
	ld hl, AnticipationShudderText
	jp StdBattleTextbox

AnticipationScanFoe:
; wDBScanBest = 1 if the loaded foe has a move to shudder at.
	ld a, [wDBScanBest]
	and a
	ret nz
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBuffer1)
	ldh [rSVBK], a
	call CopyOppMovesToBuffer
	; the holder's own types -> wBuffer5/6
	ld hl, wBattleMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .got_types
	ld hl, wEnemyMonType1
.got_types
	ld a, [hli]
	ld [wBuffer5], a
	ld a, [hl]
	ld [wBuffer6], a
	; at most NUM_MOVES: a full moveset has no terminator
	ld hl, wBuffer1
	ld c, NUM_MOVES
.scan
	ld a, [hli]
	and a
	jr z, .no_shudder
	push hl
	push bc
	ld e, a ; e = move id
	; OHKO moves always trigger
	ld l, a
	ld a, MOVE_EFFECT
	call GetMoveAttribute
	cp EFFECT_OHKO
	jr z, .shudder
	; by category, so fixed-damage moves count too
	ld l, e
	ld a, MOVE_CATEGORY
	call GetMoveAttribute
	cp CATEGORIZE_STATUS
	jr z, .next
	; super effective vs the holder's typing?
	call AnticipationMoveType
	ld b, a
	ld hl, wBuffer5
	ld a, BANK(CheckTypeMatchupFar)
	ld de, CheckTypeMatchupFar
	call FarCall_de
	ld a, [wTypeMatchup]
	cp 10 + 1
	jr nc, .shudder
.next
	pop bc
	pop hl
	dec c
	jr nz, .scan
	jr .no_shudder
.shudder
	pop bc
	pop hl
	ld a, 1
	ld [wDBScanBest], a
.no_shudder
	pop af
	ldh [rSVBK], a
	ret

AnticipationMoveType:
; e = foe's move. Hidden Power uses its stored type. Preserves de.
	push de
	ld a, e
	call GetMoveIndexFromID
	ld a, h
	cp HIGH(HIDDEN_POWER)
	jr nz, .ordinary
	ld a, l
	cp LOW(HIDDEN_POWER)
	jr nz, .ordinary
	ld hl, wEnemyMonHiddenPowerType
	ldh a, [hBattleTurn]
	and a
	jr z, .hidden_power
	ld hl, wBattleMonHiddenPowerType
.hidden_power
	ld a, [hl]
	and a
	jr nz, .done
	ld a, HIDDEN_POWER_DEFAULT_TYPE
.done
	pop de
	ret
.ordinary
	pop de
	ld l, e
	ld a, MOVE_TYPE
	jp GetMoveAttribute

; --- On-hit abilities -----------------------------------------------------

StenchAbility:
; Stench: 10% flinch chance, unless the move already has one.
	call OppHasFainted
	ret z
	; Too late to flinch if the foe already moved.
	callfar CheckOpponentWentFirst
	ret nz
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	ld hl, .native_flinch_effects
	ld de, 1
	call IsInArray
	ret c
	; Stench and King's Rock/Razor Fang share the added-flinch slot.
	call GetUserItem_Core
	ld a, b
	cp HELD_FLINCH
	ret z
	ld a, 10
	call BattleRandomRange
	and a
	ret nz
	; This roll is independent of the move's own secondary effect, so save its
	; result.
	ld a, [wEffectFailed]
	push af
	xor a
	ld [wEffectFailed], a
	farcall BattleCommand_FlinchTarget
	pop af
	ld [wEffectFailed], a
	ret

.native_flinch_effects
	db EFFECT_FLINCH_HIT
	db EFFECT_SNORE
	db EFFECT_TWISTER
	db EFFECT_STOMP
	db EFFECT_FAKE_OUT
	db EFFECT_SKY_ATTACK
	db -1

PickpocketAbility:
; Move end, on the holder's turn. Sticky Hold and mail can't be stolen.
	call UserHasFainted
	ret z
	; the holder's item slot must be empty
	ld hl, wBattleMonItem
	ldh a, [hBattleTurn]
	and a
	jr z, .got_holder_item
	ld hl, wEnemyMonItem
.got_holder_item
	ld a, [hl]
	and a
	ret nz
	; Sticky Hold keeps the attacker's item where it is
	call OppHasFainted
	jr z, .attacker_item ; a fainted holder's Sticky Hold doesn't count
	call GetOpponentAbility
	cp STICKY_HOLD
	ret z
.attacker_item
	; the attacker must have an item
	ld hl, wEnemyMonItem
	ldh a, [hBattleTurn]
	and a
	jr z, .got_attacker_item
	ld hl, wBattleMonItem
.got_attacker_item
	ld a, [hl]
	and a
	ret z
	; no stealing mail
	ld d, a
	push de
	farcall ItemIsMail
	pop de
	ret c
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy_holder
	; the player's mon steals the enemy's item.
	; Mirror Thief's rule: no permanent theft in link non-trainer battles.
	ld a, [wLinkMode]
	and a
	jr z, .take_from_enemy
	ld a, [wBattleMode]
	dec a
	ret z
.take_from_enemy
	xor a
	ld [wEnemyMonItem], a
	push de
	ld a, MON_ITEM
	call OTPartyAttr
	xor a
	ld [hl], a
	pop de
	ld a, d
	ld [wBattleMonItem], a
	push de
	ld a, MON_ITEM
	call BattlePartyAttr
	pop de
	ld [hl], d
	ld c, 1 ; the enemy side lost its item
	jr .stole
.enemy_holder
	xor a
	ld [wBattleMonItem], a
	push de
	ld a, MON_ITEM
	call BattlePartyAttr
	xor a
	ld [hl], a
	pop de
	ld a, d
	ld [wEnemyMonItem], a
	push de
	ld a, MON_ITEM
	call OTPartyAttr
	pop de
	ld [hl], d
	ld c, 0 ; the player side lost its item
.stole
	; mark the victim's side for Unburden
	push de
	call ReadItemStateFlags
	set 1, b
	call WriteItemStateFlags
	pop de
	; banner, then buffer the name (the banner clobbers wStringBuffer1)
	push de
	call ShowAbilityBannerBrief
	pop de
	ld a, d
	ld [wNamedObjectIndexBuffer], a
	call GetItemName
	ld hl, StoleText
	jp StdBattleTextbox

; --- End-of-turn abilities ------------------------------------------------

HarvestAbility:
; 50% chance (100% in sun) to restore the holder's consumed Berry.
	call GetUserSide
	call ReadItemStateFlags
	bit 0, b
	ret z
	; the holder must currently hold nothing
	ld hl, wBattleMonItem
	ldh a, [hBattleTurn]
	and a
	jr z, .got_item
	ld hl, wEnemyMonItem
.got_item
	ld a, [hl]
	and a
	ret nz
	; the consumed item must have been a Berry
	call ReadConsumedItem
	ld a, b
	and a
	ret z
	push bc
	call IsBerryItem_Core
	pop bc
	ret nc
	; roll: guaranteed in sun, 50% otherwise
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	jr z, .restore
	ld a, 2
	call BattleRandomRange
	and a
	ret nz
.restore
	; put the Berry back: battle item...
	ld hl, wBattleMonItem
	ldh a, [hBattleTurn]
	and a
	jr z, .got_item2
	ld hl, wEnemyMonItem
.got_item2
	ld [hl], b
	; ...and the party struct (skip the OT struct in wild battles)
	push bc
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy_struct
	ld a, MON_ITEM
	call BattlePartyAttr
	jr .write_struct
.enemy_struct
	ld a, [wBattleMode]
	dec a
	jr z, .skip_struct
	ld a, MON_ITEM
	call OTPartyAttr
.write_struct
	pop bc
	ld [hl], b
	push bc
	jr .cleared
.skip_struct
	pop bc
	push bc
.cleared
	; forget the consumed record (the Berry is back)
	call GetUserSide
	; Harvest must not rearm a Gene used earlier during this field entry.
	call ReadItemStateFlags
	ld a, b
	and 1 << ITEMSTATE_BERSERK_GENE_USED
	ld b, a
	call WriteItemStateFlags
	ld b, 0
	call WriteConsumedItem
	farcall WriteRecycleItem_Core
	pop bc
	; banner + text with the item name
	push bc
	call ShowAbilityBannerBrief
	pop bc
	ld a, b
	call AbilityBufferItemName
	ld hl, HarvestedBerryText
	jp StdBattleTextbox

IsBerryItem_Core:
; Returns carry if item b is a Berry (used by Incinerate).
	ld a, b
	call GetItemIndexFromID
	ld a, h
	and a
	ret nz
	ld a, l
	ld hl, BerryItems
	ld de, 1
	jp IsInArray

BerryItems:
	db PSNCUREBERRY
	db PRZCUREBERRY
	db BURNT_BERRY
	db ICE_BERRY
	db BITTER_BERRY
	db MINT_BERRY
	db MIRACLEBERRY
	db MYSTERYBERRY
	db BERRY
	db GOLD_BERRY
	db -1

CudChewAbility:
; Cud Chew: eat the last Berry again. Silent if it would do nothing.
	call GetUserSide
	call ReadItemStateFlags
	; Armed (bit 2) becomes due (bit 3) at the start of the next turn.
	bit 3, b
	ret z
	res 2, b
	res 3, b
	call WriteItemStateFlags
	call ReadConsumedItem
	ld a, b
	and a
	ret z
	push bc
	call IsBerryItem_Core
	pop bc
	ret nc ; a later non-Berry item replaced the record
	ld e, b
	push de
	farcall GetItemHeldEffect
	pop de ; e = Berry id
	ld a, b
	cp HELD_BERRY
	jr nz, .other_berry
	; bc = 0:param = the Berry's heal amount
	ld b, 0
	call CheckUserFullHP
	ret z
	push bc
	call ShowAbilityBannerBrief
	pop bc
	call AbilityRestoreUserHP
	ld hl, RegainedHealthText
	call StdBattleTextbox
	jp EndAbility

.other_berry
	ld a, b
	cp HELD_GOLD_BERRY
	jr z, .modern_berry
	cp HELD_SALAC_BERRY
	jr nz, .ordinary_berry
.modern_berry
	farcall ModernCudChewBerry_Core
	jp EndAbility
.ordinary_berry
	push de
	call .WouldEat
	pop de
	ret nc
	push bc
	push de
	call ShowAbilityBannerBrief
	pop de
	pop bc
	; Borrow the item slot for the Berry text, then restore the current item.
	ld hl, wBattleMonItem
	ldh a, [hBattleTurn]
	and a
	jr z, .got_item
	ld hl, wEnemyMonItem
.got_item
	ld a, [hl]
	push af
	ld [hl], e
	push hl
	ld a, TRUE
	call SetCudChewReplay
	ld a, b
	cp HELD_RESTORE_PP
	jr z, .restore_pp
	call SwitchTurn ; these two act on the turn holder's opponent
	farcall UseHeldStatusHealingItem
	jr nz, .status_done
	farcall UseConfusionHealingItem
.status_done
	call SwitchTurn
	jr .eaten
.restore_pp
	farcall CudChewRestorePP_Core
.eaten
	xor a
	call SetCudChewReplay
	pop hl
	pop af
	ld [hl], a
	; eating it a second time doesn't arm Cud Chew again
	call GetUserSide
	call ReadItemStateFlags
	res 2, b
	call WriteItemStateFlags
	jp EndAbility

.WouldEat:
; b = the Berry's held effect. Carry if eating it now would do something.
	ld a, b
	cp HELD_RESTORE_PP
	jr nz, StatusBerryWouldHeal
	; Replay Eat, not the automatic Berry trigger: PP need not be zero.
	push bc
	farcall CudChewFindPPMove_Core
	pop bc
	ret

StatusBerryWouldHeal:
; b = held effect. Carry if the current holder has a matching condition.
	ld a, b
	cp HELD_HEAL_CONFUSION
	jr z, .confused
	ld hl, StatusBerryMasks
.find
	ld a, [hli]
	cp -1
	jr z, .no
	cp b
	ld a, [hli]
	jr nz, .find
	ld d, a
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and d
	jr nz, .yes
	ld a, b
	cp HELD_HEAL_STATUS
	jr nz, .no
.confused
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVar
	bit SUBSTATUS_CONFUSED, a
	jr nz, .yes
.no
	and a
	ret
.yes
	scf
	ret

StatusBerryMasks:
; Mirrors HeldStatusHealingEffects (data/battle/held_heal_status.asm).
	db HELD_HEAL_POISON,   1 << PSN
	db HELD_HEAL_FREEZE,   1 << FRZ
	db HELD_HEAL_BURN,     1 << BRN
	db HELD_HEAL_SLEEP,    SLP
	db HELD_HEAL_PARALYZE, 1 << PAR
	db HELD_HEAL_STATUS,   ALL_STATUS
	db -1

SetCudChewReplay:
; a = TRUE while Cud Chew re-eats a Berry, which Unnerve can't stop. Preserves
; bc, de and hl.
	push bc
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wCudChewReplaying)
	ldh [rSVBK], a
	ld a, b
	ld [wCudChewReplaying], a
	pop af
	ldh [rSVBK], a
	pop bc
	ret

CudChewReplaying_b::
; b = TRUE during the remembered Berry's Eat effect. Preserves c, de and hl.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wCudChewReplaying)
	ldh [rSVBK], a
	ld a, [wCudChewReplaying]
	ld b, a
	pop af
	ldh [rSVBK], a
	ret

PromoteCudChewFlags::
; At the start of each turn: Berries eaten earlier are now due.
	ld c, 0
	call .side
	ld c, 1
.side
	call ReadItemStateFlags
	bit 2, b
	ret z
	res 2, b
	set 3, b
	jp WriteItemStateFlags

; --- Escape / force-switch ------------------------------------------------

StickyHoldAnnounce_Core::
; Farcalled from Thief/Knock Off when the victim's Sticky Hold keeps its
; item: just present the victim's banner.
	jp ShowEnemyAbilityBannerBrief

MarkSideLostItem_Core::
; c = side that lost its held item (for Unburden).
	call ReadItemStateFlags
	set 1, b
	jp WriteItemStateFlags

CheckAmuletCoin_Core::
; Post-battle money hook. Klutz disables the active battler's Amulet Coin.
	call GetPlayerAbilityEffective
	cp KLUTZ
	ret z
	ld a, [wBattleMonItem]
	ld b, a
	farcall GetItemHeldEffect
	ld a, b
	cp HELD_AMULET_COIN
	ret nz
	ld a, 1
	ld [wAmuletCoin], a
	ret

CheckRunAwayEscape_Core::
; Carry if Run Away lets the player's mon flee. Otherwise b = whether Klutz
; disables its Smoke Ball.
	call GetPlayerAbilityEffective
	cp RUN_AWAY
	jr z, .escape
	cp KLUTZ
	jr z, .klutz
	ld b, FALSE
	and a
	ret
.klutz
	ld b, TRUE
	and a
	ret
.escape
	call SetPlayerTurn
	call ShowAbilityBannerBrief
	scf
	ret

SuctionCupsBlock_Core::
; Farcalled from BattleCommand_ForceSwitch. Carry if the force-switch
; target (the turn holder's opponent) anchors itself.
	call GetOpponentIgnorableAbility
	cp SUCTION_CUPS
	jr z, .block
	and a
	ret
.block
	call ShowEnemyAbilityBannerBrief
	ld hl, AnchorsItselfText
	call StdBattleTextbox
	scf
	ret

; --- Effect Commands routines ---

EarlyBirdPlayerSleep::
; Tick the sleep counter, twice with Early Bird. Returns it in c, with flags.
	ld a, [wBattleMonStatus]
	and SLP
	dec a
	jr z, .store
	ld b, a
	call GetPlayerAbilityEffective
	cp EARLY_BIRD
	ld a, b
	jr nz, .store
	dec a
.store
	ld [wBattleMonStatus], a
	and SLP
	ld c, a
	ret

EarlyBirdEnemySleep::
; Enemy-side twin of EarlyBirdPlayerSleep.
	ld a, [wEnemyMonStatus]
	and SLP
	dec a
	jr z, .store
	ld b, a
	call GetEnemyAbilityEffective
	cp EARLY_BIRD
	ld a, b
	jr nz, .store
	dec a
.store
	ld [wEnemyMonStatus], a
	and SLP
	ld c, a
	ret

CheckSubstituteOpp_Core::
; nz if a Substitute is in the way. Infiltrator and sound moves ignore it, but
; not for ability-driven stat drops.
	ld a, [wAbilityStatDropFlag]
	and a
	jr nz, .check_sub
	ld a, [wHitSubstitute]
	and a
	ret nz ; the last hit may have broken it
	call UserMoveBypassesSubstitute_Core
	jr c, .pierce
.check_sub
	ld a, BATTLE_VARS_SUBSTATUS4_OPP
	call GetBattleVar
	bit SUBSTATUS_SUBSTITUTE, a
	ret
.pierce
	xor a
	ret

AbilitySubBypass_Core::
; c = TRUE if the move hits through a Substitute.
	call UserMoveBypassesSubstitute_Core
	ld c, FALSE
	ret nc
	inc c ; TRUE
	ret

UserMoveBypassesSubstitute_Core::
; Carry if the move bypasses a Substitute (sound or Infiltrator). Preserves
; bc, de and hl.
	push hl
	push de
	push bc
	call GetTrueUserAbility
	cp INFILTRATOR
	jr z, .yes
	ld hl, SoundMoves
	call CurrentMoveInList
	jr c, .yes
	pop bc
	pop de
	pop hl
	and a
	ret
.yes
	pop bc
	pop de
	pop hl
	scf
	ret

SafeCheckSafeguard_Core::
; nz if Safeguard protects the opponent. Infiltrator ignores it.
	push hl
	call GetTrueUserAbility
	cp INFILTRATOR
	jr z, .pierced
	ld hl, wEnemyScreens
	ldh a, [hBattleTurn]
	and a
	jr z, .got_turn
	ld hl, wPlayerScreens
.got_turn
	bit SCREENS_SAFEGUARD, [hl]
	pop hl
	ret
.pierced
	xor a
	pop hl
	ret

CheckPoisonTypeImmunity_Core::
; z if the target's type blocks poison. Corrosion ignores this.
	call GetTrueUserAbility
	cp CORROSION
	jr z, .corrosion
	ld de, wEnemyMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld de, wBattleMonType1
.ok
	ld b, 2
.type_loop
	ld a, [de]
	inc de
	cp POISON
	ret z
	cp STEEL
	ret z
	dec b
	jr nz, .type_loop
.corrosion
	or 1
	ret

CorrosionPiercesCurrentMove_Core::
; b = TRUE when Corrosion should neutralize Poison-vs-Steel immunity for the
; current poison-inflicting move; damaging Poison attacks remain ineffective.
	call GetTrueUserAbility
	cp CORROSION
	jr nz, .no
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp POISON
	jr nz, .no
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_POISON
	jr z, .yes
	cp EFFECT_TOXIC
	jr z, .yes
.no
	ld b, FALSE
	ret
.yes
	ld b, TRUE
	ret

GetUserItem_Core::
; hl = the user's item address, bc = effect and param. b = 0 with Klutz.
	ld hl, wBattleMonItem
	ldh a, [hBattleTurn]
	and a
	jr z, .go
	ld hl, wEnemyMonItem
.go
	call GetTrueUserAbility
	cp KLUTZ
	jr z, .klutz
	ld b, [hl]
	push hl ; farcall clobbers hl
	farcall GetItemHeldEffect
	pop hl
	ret
.klutz
	ld b, 0
	ld c, 0
	ret

GetOpponentItem_Core::
; hl = the opponent's item address, bc = effect and param. b = 0 with Klutz.
	ld hl, wEnemyMonItem
	ldh a, [hBattleTurn]
	and a
	jr z, .go
	ld hl, wBattleMonItem
.go
	call GetOpponentAbility
	cp KLUTZ
	jr z, .klutz
	ld b, [hl]
	push hl ; farcall clobbers hl
	farcall GetItemHeldEffect
	pop hl
	ret
.klutz
	ld b, 0
	ld c, 0
	ret

BerryThresholdCheck_Core::
; Carry if the opponent should eat its HP Berry (half HP or less).
; Doubles the amount in c for Ripen, except Berry Juice.
; Returns hl = max HP, de = current HP low byte, HP in wBuffer3-4.
	ld de, wEnemyMonHP + 1
	ld hl, wEnemyMonMaxHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_ptrs
	ld de, wBattleMonHP + 1
	ld hl, wBattleMonMaxHP
.got_ptrs
	push hl
	push de
	push bc
	; current HP -> wBuffer3/4 and bc
	ld a, [de]
	ld [wBuffer3], a
	ld c, a
	dec de
	ld a, [de]
	ld [wBuffer4], a
	ld b, a
	; max HP -> de
	ld a, [hli]
	ld d, a
	ld e, [hl]
	; Berry Juice shares HELD_BERRY, but Ripen doesn't affect it.
	ldh a, [hBattleTurn]
	and a
	ld a, [wEnemyMonItem]
	jr z, .got_holder_item
	ld a, [wBattleMonItem]
.got_holder_item
	push af
	; eat when HP * 2 <= max
	sla c
	rl b
.compare
	ld a, b
	cp d
	jr c, .eat
	jr nz, .no
	ld a, c
	cp e
	jr c, .eat
	jr z, .eat
.no
	pop af ; actual held item
	pop bc
	pop de
	pop hl
	and a
	ret
.eat
	pop af ; actual held item
	ld h, a
	pop bc
	; Ripen doubles the restored amount
	call GetOpponentAbility
	cp RIPEN
	jr nz, .no_ripen
	ld a, h
	cp BERRY_JUICE
	jr z, .no_ripen
	sla c
.no_ripen
	pop de
	pop hl
	scf
	ret

ModernPunchMoveCheck_Core::
	ld hl, PunchMoves
	jp CurrentMoveInList

ModernSoundMoveCheck_Core::
	ld hl, SoundMoves
	jp CurrentMoveInList

SECTION "Mimikyu Broken Pics", ROMX

MimikyuBrokenFrontpic: INCBIN "gfx/pokemon/mimikyu-broken/front.animated.2bpp.lz"
MimikyuBrokenBackpic:  INCBIN "gfx/pokemon/mimikyu-broken/back.2bpp.lz"
