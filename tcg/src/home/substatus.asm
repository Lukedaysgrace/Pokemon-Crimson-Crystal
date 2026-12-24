; Everything about a duel's rules that depends on what Pokemon are in play and what
; was done to them: substatuses, Pokemon Powers that are always on, Weakness, Resistance.
; This is the second game's code, which has all of the first's in it, with the fixes
; made to that kept.

; input: de = damage of the turn holder's attack before Weakness and Resistance
; output: de = the same after things that change what the Arena Pokemon does
HandleDamageModifiersEffects::
	call HandlePrehistoricDreamDamageBoost
	call HandleDarkWaveDamageBoost

	ld a, DUELVARS_ARENA_CARD_SUBSTATUS1
	get_turn_duelist_var
	or a
	call nz, .HandleSubstatus1DamageModifiers
	ret

.HandleSubstatus1DamageModifiers:
	cp SUBSTATUS1_NEXT_TURN_DOUBLE_DAMAGE
	jr z, .double_damage
	cp SUBSTATUS1_NEXT_TURN_TRIPLE_DAMAGE
	jr z, .triple_damage
	ret
.double_damage
	call .IsSameAttack
	ret nz
	ld a, e
	or d
	ret z
	sla e
	rl d
	ret
.triple_damage
	call .IsSameAttack
	ret nz
	ld l, e
	ld h, d
	add hl, hl
	add hl, de
	ld e, l
	ld d, h
	ret

; compares loaded attack name with
; turn holder's DUELVARS_ATTACK_NAME
; if it's the same, then return z
.IsSameAttack:
	push hl
	push de
	ld l, DUELVARS_ATTACK_NAME
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld hl, wLoadedAttackName
	ld a, [hli]
	cp e
	jr nz, .not_same
	ld a, [hl]
	cp d
.not_same
	pop de
	pop hl
	ret

; check if the attacking card (non-turn holder's arena card) has any substatus that
; reduces the damage dealt this turn (SUBSTATUS2).
; check if the defending card (turn holder's arena card) has any substatus that
; reduces the damage dealt to it this turn (SUBSTATUS1 or Pkmn Powers).
; damage is given in de as input and the possibly updated damage is also returned in de.
HandleDamageReduction::
	call HandleDamageReductionExceptSubstatus2

	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	ret z

	ld a, DUELVARS_ARENA_CARD_SUBSTATUS2
	call GetNonTurnDuelistVariable
	or a
	ret z
	cp SUBSTATUS2_REDUCE_BY_20
	jr z, .reduce_damage_by_20
	cp SUBSTATUS2_POUNCE
	jr z, .reduce_damage_by_10
	cp SUBSTATUS2_GROWL
	jr z, .reduce_damage_by_10
	ret
.reduce_damage_by_20
	ld hl, -20
	add hl, de
	ld e, l
	ld d, h
	ret
.reduce_damage_by_10
	ld hl, -10
	add hl, de
	ld e, l
	ld d, h
	ret

; if Arena card has Blink substatus, then
; toss a coin, if heads, reduce damage to 0
HandleBlink::
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS1
	get_turn_duelist_var
	or a
	ret z ; no Substatus
	cp SUBSTATUS1_BLINK
	jp z, .has_blink ; can be jr
	ret
.has_blink
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	ret z ; not triggered by Pokemon Powers

	ld a, e
	or d
	ret z ; no damage, skip

	push de
	ld a, $00
	ld [wDuelDisplayedScreen], a
	ldtx de, BlinkCheckText
	call TossCoin
	pop de
	ret nc ; got tails
	ld de, 0 ; zero damage
	ret

; check if the defending card (turn holder's arena card) has any substatus that
; reduces the damage dealt to it this turn. (SUBSTATUS1 or Pkmn Powers)
; damage is given in de as input and the possibly updated damage is also returned in de.
HandleDamageReductionExceptSubstatus2::
	ld a, [wNoDamageOrEffect]
	or a
	jr nz, .no_damage
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS1
	get_turn_duelist_var
	or a
	jr z, .not_affected_by_substatus1

	cp SUBSTATUS1_DOUBLE_DAMAGE
	jp z, .double_damage
	cp SUBSTATUS1_SWAY
	jr z, .no_damage
	cp SUBSTATUS1_SAND_VEIL
	jr z, .no_damage
	cp SUBSTATUS1_NO_DAMAGE_STIFFEN
	jr z, .no_damage
	cp SUBSTATUS1_NO_DAMAGE_WITHDRAW
	jr z, .no_damage
	cp SUBSTATUS1_NO_DAMAGE_HIDE_IN_SHELL
	jr z, .no_damage
	cp SUBSTATUS1_NO_DAMAGE_SCRUNCH
	jr z, .no_damage
	cp SUBSTATUS1_NO_DAMAGE_ROCKET_TACKLE
	jr z, .no_damage
	cp SUBSTATUS1_PREVENT_LESS_THAN_40
	jr z, .prevent_less_than_40_damage
	cp SUBSTATUS1_PREVENT_LESS_THAN_30
	jr z, .prevent_less_than_30_damage
; the others only change what attacks do
	ld l, a
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	ret z
	ld a, l
	cp SUBSTATUS1_REDUCE_BY_10
	jr z, .reduce_damage_by_10
	cp SUBSTATUS1_REDUCE_BY_20
	jr z, .reduce_damage_by_20
	cp SUBSTATUS1_HALVE_DAMAGE
	jr z, .halve_damage

.not_affected_by_substatus1
	call ApplyDarknessVeilDamageReduction
	call CheckIsIncapableOfUsingPkmnPower_ArenaCard
	ret c
.pkmn_power
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	ret z
	ld hl, wTempNonTurnDuelistCardID
	cphl MR_MIME
	jr z, .invisible_wall
	cphl KABUTO
	jr z, .kabuto_armor
	ret

.no_damage
	ld de, 0
	ret

.reduce_damage_by_10
	ld hl, -10
	add hl, de
	ld e, l
	ld d, h
	ret

.reduce_damage_by_20
	ld hl, -20
	add hl, de
	ld e, l
	ld d, h
	ret

.prevent_less_than_40_damage
	ld bc, 40
	call CompareDEtoBC
	ret nc
	ld de, 0
	ret

.prevent_less_than_30_damage
	ld bc, 30
	call CompareDEtoBC
	ret nc
	ld de, 0
	ret

.halve_damage
	; Halve the entire signed damage word, then round down to tens.
	sra d
	rr e
	bit 0, e
	ret z
	ld hl, -5
	add hl, de
	ld e, l
	ld d, h
	ret

.invisible_wall
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	ret z
	ld bc, 30
	call CompareDEtoBC
	ret c
	ld de, 0
	ret

.kabuto_armor
	; Halve the entire signed damage word, then round down to tens.
	sra d
	rr e
	bit 0, e
	ret z
	ld hl, -5
	add hl, de
	ld e, l
	ld d, h
	ret

.double_damage
	sla e
	rl d
	ret

; handles all Pkmn Powers that reduce or prevent damage on bench
; (except for Go Underground, which is handled in HandleDamagePreventionDueToAuroraVeilOrGoUnderground)
HandleDamageReductionPkmnPowersInBench::
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	ret z ; not an attack, skip

	call CheckGoopGasAttackAndToxicGasActive
	ret c ; no Pkmn Powers active

	ld a, [wTempPlayAreaLocation_cceb]
	or a
	call nz, HandleDamageReductionExceptSubstatus2.pkmn_power
	ld a, e
	or d
	ret z ; no damage

	push de
	call CheckArticunoAuroraVeil
	jr c, .aurora_veil_active
	call HandleNoDamageOrEffectSubstatus.neutralizing_shield
	call nc, HandleTransparency
.aurora_veil_active
	pop de
	ret nc ; no Aurora Veil/Transparency/Neutralizing Shield

	ld de, 0 ; zero damage
	ret

HandleStrikesBackAndPoisonFluid_AgainstDamagingAttack::
	ld a, e
	or d
	ret z ; no damage

	ld a, [wIsDamageToSelf]
	or a
	ret nz ; is self damage, skip

	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	ret z ; is not an attack

	call CheckGoopGasAttackAndToxicGasActive
	ret c ; no Pkmn Powers active

	ld a, [wTempPlayAreaLocation_cceb]
	or a
	ret z ; is Arena, skip

HandleStrikesBackAndPoisonFluid::
	ld hl, wTempNonTurnDuelistCardID
	cphl MACHAMP
	jr z, .strikes_back
	cphl KAKUNA_LV20
	jr z, .poison_fluid
	ret

.strikes_back
	push hl
	push de
	call SwapTurn
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	push af
	push hl
	ld de, 10
	call SubtractHP
	ld a, [wLoadedCard2ID]
	ld [wTempNonTurnDuelistCardID], a
	ld a, [wLoadedCard2ID + 1]
	ld [wTempNonTurnDuelistCardID + 1], a
	ld hl, 10
	call LoadTxRam3
	ld hl, wLoadedCard2Name
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call LoadTxRam2
	ldtx hl, ReceivedDamageDueToStrikesBackText
	call DrawWideTextBox_WaitForInput
	pop hl
	pop af
	or a
	jr z, .done_strikes_back
	xor a
	call PrintPlayAreaCardKnockedOutIfNoHP
.done_strikes_back
	call SwapTurn
	pop de
	pop hl
	ret

.poison_fluid
	ld a, [wAttackerPlayAreaLocation]
	add DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	or a
	ret z ; no HP left

	call ResetAttackAnimationIsPlaying

	; apply status conditions that are queued up
	call ApplyStatusConditionQueue
	xor a
	ld [wStatusConditionQueueIndex], a
	ld [wDamageAnimPlayAreaLocation], a

	; queue poison status
	lb bc, CNF_SLP_PRZ, POISONED
	call _QueueStatusCondition
	call SwapTurn
	call PlayStatusConditionQueueAnimations
	call WaitAttackAnimation
	call SwapTurn

	ldtx hl, PoisonFluidActivatedText
	call DrawWideTextBox_WaitForInput
	ret

ApplyDarknessVeilDamageReduction::
	ldh a, [hWhoseTurn]
	ld hl, wWhoseTurn
	cp [hl]
	ret z
	ld hl, wDarknessVeilDamageModifier
	ld a, [hli]
	add e
	ld e, a
	ld a, [hl]
	adc d
	ld d, a
	ret

; determines what values to use if Dark Wave
; or Darkness Veil are activated this turn
; for each, randomly select between 0, 10 and 20
SetDarkWaveAndDarknessVeilDamageModifiers::
	xor a
	ld hl, wDarkWaveAndDarknessVeilDamageModifiers
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	call SetDarkWaveDamageModifiers
	call SwapTurn
	call SetDarknessVeilDamageModifiers
	call SwapTurn
	ret

SetDarkWaveDamageModifiers::
	xor a
	ld hl, wDarkWaveDamageModifier
	ld [hli], a
	ld [hl], a

	call CheckGoopGasAttackAndToxicGasActive
	ret c ; no Pkmn Powers

	; loop Play Area and search for GR's Mewtwo
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld c, a
	ld b, PLAY_AREA_ARENA
	ld de, 0 ; unused
.loop_play_area_1
	ld a, b
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	cp $ff
	jr z, .next_card_1

	; check if it's GR's Mewtwo
	push de
	call GetCardIDFromDeckIndex
	cp16 GRS_MEWTWO
	pop de
	jr nz, .next_card_1

	; the power stops working while it is Asleep, Confused or Paralyzed
	ld a, b
	or a
	jr nz, .no_status_check
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	and CNF_SLP_PRZ
	jr nz, .next_card_1
.no_status_check

	; check if it is affected by Stare
	ld a, b
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	and AFFECTED_BY_STARE
	jr nz, .next_card_1

	; store a random number: 0, 10 or 20
	ld a, 3
	call Random
	call ATimes10
	ld hl, wDarkWaveDamageModifier
	ld [hli], a
	ld [hl], 0
.next_card_1
	inc b
	dec c
	jr nz, .loop_play_area_1
	ret

SetDarknessVeilDamageModifiers::
	push de
	ld hl, wTempNonTurnDuelistCardID
	ld e, [hl]
	inc hl
	ld d, [hl]
	call CheckIfCardIDIsDarkPokemon
	pop de
	or a
	ret z

	call CheckGoopGasAttackAndToxicGasActive
	ret c ; no Pkmn Powers

	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	ret z ; not an attack

	; loop Play Area and search for Dark Clefable
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld c, a
	ld b, PLAY_AREA_ARENA
	ld de, 0
.loop_play_area_2

	; check if it's Dark Clefable
	push de
	ld a, b
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	cp16 DARK_CLEFABLE
	pop de
	jr nz, .next_card_2

	; is it Arena Card?
	ld a, b
	or a
	jr nz, .skip_status_check
	; check if it is statused
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	and CNF_SLP_PRZ
	jr nz, .next_card_2

.skip_status_check
	; check if it is affected by Stare
	ld a, b
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	and AFFECTED_BY_STARE
	jr nz, .next_card_2

	; store a random number: 0, 10 or 20
	ld a, 3
	call Random
	call ATimes10
	; de -= a
	ld l, a
	ld a, e
	sub l
	ld e, a
	ld a, d
	sbc 0
	ld d, a
	jr .break
.next_card_2
	inc b
	dec c
	jr nz, .loop_play_area_2

.break
	ld hl, wDarknessVeilDamageModifier
	ld [hl], e
	inc hl
	ld [hl], d
	ret

; if wTempTurnDuelistCardID corresponds to a Dark Pokémon
; then apply wDarkWaveDamageModifier to damage given in de
; de = damage
HandleDarkWaveDamageBoost::
	push de
	ld hl, wTempTurnDuelistCardID
	ld e, [hl]
	inc hl
	ld d, [hl]
	call CheckIfCardIDIsDarkPokemon
	pop de
	or a
	jr nz, ApplyDarkWaveDamageBoost
	ret

; input:
; - b = PLAY_AREA_* target
ApplyDarkWaveDamageBoostIfTargetIsBench::
	ld a, b
	or a
	ret z ; is Arena
;	fallthrough

; de = damage
ApplyDarkWaveDamageBoost::
	ld a, e
	or d
	ret z ; no damage
	ld a, [wMetronomeEnergyCost]
	or a
	ret nz
	ld hl, wDarkWaveDamageModifier
	ld a, [hli]
	add e
	ld e, a
	ld a, [hl]
	adc d
	ld d, a
	ret

; runs substatus and Pkmn Power checks to see if
; Play Area card given in e is impervious to effect/damage
; if it is, print related message and return carry
; input:
; - e = PLAY_AREA_* location
HandlePlayAreaCardNoDamageOrEffect::
	ld a, e
	ld [wTempPlayAreaLocation_cceb], a
	or a
	jr nz, HandlePlayAreaCardNoDamageOrEffect_SkipSubstatus

; arena card
	push de
	ld hl, wTempNonTurnDuelistCardID
	ld e, [hl]
	inc hl
	ld d, [hl]
	push hl
	push de
	push hl
	ld a, [wTempPlayAreaLocation_cceb]
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	pop hl
	ld [hl], d
	dec hl
	ld [hl], e
	call HandleNoDamageOrEffectSubstatus
	jr nc, .substatus_check_done
	; is under substatus that prevents damage/effect
	; print its corresponding text
	push af
	call DrawWideTextBox_PrintText
	ld a, [wDuelDisplayedScreen]
	cp DUEL_MAIN_SCENE
	jr z, .skip_wait_for_input
	call WaitForWideTextBoxInput
.skip_wait_for_input
	pop af

.substatus_check_done
	pop de
	pop hl
	ld [hl], d
	dec hl
	ld [hl], e
	pop de
	ret c ; exit if no damage

; the same, only for the Pkmn Powers of Mew, Haunter and Articuno
HandleNShieldAndTransparency::
	ld a, e
	ld [wTempPlayAreaLocation_cceb], a
HandlePlayAreaCardNoDamageOrEffect_SkipSubstatus::
	push de
	call CheckArticunoAuroraVeil
	jr c, .print_text
	ld a, [wTempPlayAreaLocation_cceb]
	call CheckIsIncapableOfUsingPkmnPower
	jr c, .no_carry
	ld a, [wTempPlayAreaLocation_cceb]
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	cp16 MEW_LV8
	jr z, .mew_lv8
	cp16 HAUNTER_LV17
	jr z, .haunter_lv17
.no_carry
	pop de
	or a
	ret

.mew_lv8
	ld a, DUELVARS_ARENA_CARD_STAGE
	call GetNonTurnDuelistVariable
	or a
	jr z, .no_carry
	ld a, NO_DAMAGE_OR_EFFECT_NSHIELD
	ld [wNoDamageOrEffect], a
	ldtx hl, NoDamageOrEffectDueToNShieldText
.print_text
	call DrawWideTextBox_WaitForInput
	pop de
	scf
	ret

.haunter_lv17
	call CheckHaunterTransparency
	jr nc, .no_carry
	call DrawWideTextBox_WaitForInput
	pop de
	scf
	ret

; return carry if the defending card (turn holder's arena card) is under a substatus
; that prevents any damage or effect dealt to it for a turn.
; also return the cause of the substatus in wNoDamageOrEffect
HandleNoDamageOrEffectSubstatus::
	xor a
	ld [wNoDamageOrEffect], a
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	ret z ; return if Pkmn Power

	ld a, DUELVARS_ARENA_CARD_SUBSTATUS1
	ld e, NO_DAMAGE_OR_EFFECT_HIDE
	ldtx hl, NoDamageOrEffectDueToHideText
	get_turn_duelist_var
	cp SUBSTATUS1_HIDE
	jr z, .no_damage_or_effect
	ld e, NO_DAMAGE_OR_EFFECT_FLY
	ldtx hl, NoDamageOrEffectDueToFlyText
	cp SUBSTATUS1_FLY
	jr z, .no_damage_or_effect
	ld e, NO_DAMAGE_OR_EFFECT_BARRIER
	ldtx hl, NoDamageOrEffectDueToBarrierText
	cp SUBSTATUS1_BARRIER
	jr z, .no_damage_or_effect
	ld e, NO_DAMAGE_OR_EFFECT_AGILITY
	ldtx hl, NoDamageOrEffectDueToAgilityText
	cp SUBSTATUS1_AGILITY
	jr z, .no_damage_or_effect

	; check Mew lv8
	call CheckIsIncapableOfUsingPkmnPower_ArenaCard
	ccf
	ret nc
.neutralizing_shield
	ld hl, wTempNonTurnDuelistCardID
	cphl MEW_LV8
	jr z, .has_neutralizing_shield
	or a
	ret

.no_damage_or_effect
	ld a, e
	ld [wNoDamageOrEffect], a
	scf
	ret

.has_neutralizing_shield
	ld a, [wIsDamageToSelf]
	or a
	ret nz
	; prevent damage if attacked by a non-basic Pokemon
	ld hl, wTempTurnDuelistCardID
	ld e, [hl]
	inc hl
	ld d, [hl]
	call LoadCardDataToBuffer2_FromCardID
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	ret nc ; not Pkmn card
	ld a, [wLoadedCard2Stage]
	or a
	ret z ; is basic card
	ld e, NO_DAMAGE_OR_EFFECT_NSHIELD
	ldtx hl, NoDamageOrEffectDueToNShieldText
	jr .no_damage_or_effect

; if the Pokemon being attacked is HAUNTER_LV17, and its Transparency is active,
; there is a 50% chance that any damage or effect is prevented
; return carry if damage is prevented
HandleTransparency::
	ld hl, wTempNonTurnDuelistCardID
	cphl HAUNTER_LV17
	jr z, .transparency
.done
	or a
	ret
.transparency
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	jr z, .done ; Transparency has no effect against Pkmn Powers
	ld a, [wTempPlayAreaLocation_cceb]
	call CheckIsIncapableOfUsingPkmnPower
	jr c, .done
;	fallthrough

CheckHaunterTransparency::
	xor a
	ld [wDuelDisplayedScreen], a
	ld a, [wTempPlayAreaLocation_cceb]
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	bit TRANSPARENCY_CHECKED_F, [hl]
	jr nz, .already_checked
	set TRANSPARENCY_CHECKED_F, [hl]
	res TRANSPARENCY_WORKED_F, [hl]
	push hl
	ldtx de, TransparencyCheckText
	call TossCoin
	pop hl
	ret nc
	set TRANSPARENCY_WORKED_F, [hl]
.no_damage_or_effect
	ld a, NO_DAMAGE_OR_EFFECT_TRANSPARENCY
	ld [wNoDamageOrEffect], a
	ldtx hl, NoDamageOrEffectDueToTransparencyText
	scf
	ret
.already_checked
	bit TRANSPARENCY_WORKED_F, [hl]
	jr nz, .no_damage_or_effect
	or a
	ret

; return carry and return the appropriate text id in hl if the target has an
; special status or power that prevents any damage or effect done to it this turn
; input: a = NO_DAMAGE_OR_EFFECT_*
CheckNoDamageOrEffect::
	ld a, [wNoDamageOrEffect]
	or a
	ret z
	bit 7, a
	jr nz, .dont_print_text ; already been here so don't repeat the text
	ld hl, wNoDamageOrEffect
	set 7, [hl]
	dec a
	add a
	ld e, a
	ld d, $0
	ld hl, NoDamageOrEffectTextIDTable
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	scf
	ret

.dont_print_text
	ld hl, NULL
	scf
	ret

NoDamageOrEffectTextIDTable::
	tx NoDamageOrEffectDueToAgilityText ; NO_DAMAGE_OR_EFFECT_AGILITY
	tx NoDamageOrEffectDueToBarrierText ; NO_DAMAGE_OR_EFFECT_BARRIER
	tx NoDamageOrEffectDueToFlyText ; NO_DAMAGE_OR_EFFECT_FLY
	tx NoDamageOrEffectDueToTransparencyText ; NO_DAMAGE_OR_EFFECT_TRANSPARENCY
	tx NoDamageOrEffectDueToNShieldText ; NO_DAMAGE_OR_EFFECT_NSHIELD
	tx NoDamageOrEffectDueToHideText ; NO_DAMAGE_OR_EFFECT_HIDE
	tx NoDamageOrEffectDueToAuroraVeilText ; NO_DAMAGE_OR_EFFECT_AURORA_VEIL

CheckIsIncapableOfUsingPkmnPower_ArenaCard::
	xor a ; PLAY_AREA_ARENA
;	fallthrough

; returns carry if Pokemon in turn holder's Play Area location in register a
; cannot use its Pkmn Power, and if so outputs in a the reason:
; - $0 = Muk's Toxic Gas
; - $1 = Goop Gas Attack
; - $2 = Dark Arbok's Stare
CheckIsIncapableOfUsingPkmnPower::
	ld [wPkmnPowerCheckLocation], a
	or a
	jr nz, .skip_arena_card_condition
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	and CNF_SLP_PRZ
	ldtx hl, CannotUseDueToStatusText
	scf
	ret nz
.skip_arena_card_condition
	call CheckGoopGasAttackAndToxicGasActive
	ret c
	ld a, [wPkmnPowerCheckLocation]
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	and AFFECTED_BY_STARE
	jr z, .can_use
	; can't use due to Dark Arbok's Stare attack
	ldtx hl, UnableDueToStareText
	ld a, $2
	scf
	ret
.can_use
	or a
	ret

; return in a the amount of cards that correspond to the
; card ID in input register de, which have their Pkmn Power active
; also return carry if at least 1 is found
; de = card ID
CountPokemonWithActivePkmnPowerInBothPlayAreas::
	push bc
	push de
	call CountTurnDuelistPokemonWithActivePkmnPower
	ld c, a
	call SwapTurn
	pop de
	call CountTurnDuelistPokemonWithActivePkmnPower
	call SwapTurn
	add c
	jr z, .none_found
	scf
.none_found
	pop bc
	ret

; same as CountTurnDuelistPokemonWithActivePkmnPower
; but does not account Arena Card
; de = card ID
CountTurnDuelistBenchWithActivePkmnPower::
	push hl
	push de
	push bc
	ld c, $00
	ld hl, wTempCardID_ce08
	ld [hl], e
	inc hl
	ld [hl], d
	ld a, DUELVARS_ARENA_CARD
	jr CountTurnDuelistPokemonWithActivePkmnPower.bench

; counts how many Pokemon with card ID in de
; is in Turn Duelist's Play Area with its Pkmn Power active
; de = card ID
CountTurnDuelistPokemonWithActivePkmnPower::
	push hl
	push de
	push bc
	ld c, 0
	call CheckArenaCardIDAndHasActivePkmnPower
	jr nc, .bench
	inc c

; if a Bench card is the same as wTempCardID_ce08,
; and its flag 4 is not set, then add to count
.bench
	ld b, PLAY_AREA_BENCH_1
	ldh a, [hWhoseTurn]
	ld h, a
.loop_bench
	ld a, b
	add DUELVARS_ARENA_CARD
	ld l, a
	ld a, [hl]
	cp $ff
	jr z, .tally
	call GetCardIDFromDeckIndex
	ld a, [wTempCardID_ce08 + 0]
	cp e
	jr nz, .next_bench_card
	ld a, [wTempCardID_ce08 + 1]
	cp d
	jr nz, .next_bench_card
	; is input card ID
	ld a, b
	add DUELVARS_ARENA_CARD_FLAGS
	ld l, a
	bit 4, [hl]
	jr nz, .next_bench_card
	inc c
.next_bench_card
	inc b
	jr .loop_bench

.tally
	ld a, c
	or a
	scf
	jr nz, .at_least_1
	or a
.at_least_1
	pop bc
	pop de
	pop hl
	ret

; returns carry if turn duelist's Arena card
; is the card in input registers de,
; is not affected either by a status condition or by Stare
CheckArenaCardIDAndHasActivePkmnPower::
	ld hl, wTempCardID_ce08
	ld [hl], e
	inc hl
	ld [hl], d
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	cp $ff
	jr z, .false
	call GetCardIDFromDeckIndex
	ld hl, wTempCardID_ce08
	ld a, [hli]
	cp e
	jr nz, .false
	ld a, [hl]
	cp d
	jr nz, .false
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	and CNF_SLP_PRZ
	jr nz, .false
	ld l, DUELVARS_ARENA_CARD_FLAGS
	bit AFFECTED_BY_STARE_F, [hl]
	jr nz, .false
; true
	scf
	ret
.false
	or a
	ret

; clears some SUBSTATUS2 conditions from the turn holder's active Pokemon.
; more specifically, those conditions that reduce the damage from an attack
; or prevent the opposing Pokemon from attacking the substatus condition inducer.
ClearDamageReductionSubstatus2::
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS2
	get_turn_duelist_var
	or a
	ret z
	cp SUBSTATUS2_REDUCE_BY_20
	jr z, .zero
	cp SUBSTATUS2_POUNCE
	jr z, .zero
	cp SUBSTATUS2_GROWL
	jr z, .zero
	cp SUBSTATUS2_TAIL_WAG
	jr z, .zero
	cp SUBSTATUS2_LEER
	jr z, .zero
	ret
.zero
	ld [hl], 0
	ret

; clears the SUBSTATUS1 and updates the double damage condition of the player about to start his turn
UpdateSubstatusConditions_StartOfTurn::
	xor a
	ld [wPrehistoricDreamBoost], a
	ld [wKnockedOutByGasExplosion], a

	; reset Poison Mist flag in all Play Area Pokémon
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	or a
	jr z, .no_play_area ; the loop would go through all of the duel's variables
	ld c, a
	ld l, DUELVARS_ARENA_CARD_FLAGS
.loop_play_area
	res AFFECTED_BY_POISON_MIST_F, [hl]
	inc hl
	dec c
	jr nz, .loop_play_area
.no_play_area

	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	get_turn_duelist_var
	res SUBSTATUS3_STRANGE_BEAM_F, [hl]

	; if turn countdown is not %11 then reset substatus1
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	get_turn_duelist_var
	bit SUBSTATUS3_TURN_COUNTDOWN_HI_F, [hl]
	ret nz
	ld l, DUELVARS_ARENA_CARD_SUBSTATUS1
	ld [hl], $00
	ret

; clears the SUBSTATUS2, Headache, and updates the double damage condition of the player ending his turn
UpdateSubstatusConditions_EndOfTurn::
	ld a, DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	ld c, MAX_PLAY_AREA_POKEMON
.loop_play_area
	res AFFECTED_BY_STARE_F, [hl]
	inc l
	dec c
	jr nz, .loop_play_area

	; decrement Goop Gas Attack turns
	ld hl, wGoopGasAttackActiveTurns
	ld a, [hl]
	or a
	jr z, .goop_gas_attack_not_active
	dec [hl]
.goop_gas_attack_not_active

	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	get_turn_duelist_var
	res SUBSTATUS3_HEADACHE_F, [hl]
	res SUBSTATUS3_SPOOKIFY_F, [hl]
	res SUBSTATUS3_PERPLEX_F, [hl]

	bit SUBSTATUS3_TURN_COUNTDOWN_HI_F, [hl]
	jr z, .tick_turn_countdown
	; reset turn countdown
	res SUBSTATUS3_TURN_COUNTDOWN_LO_F, [hl]
	res SUBSTATUS3_TURN_COUNTDOWN_HI_F, [hl]
	jr .reset_substatus2
.tick_turn_countdown
	bit SUBSTATUS3_TURN_COUNTDOWN_LO_F, [hl]
	jr z, .reset_substatus2
	; set turn countdown to %11
	set SUBSTATUS3_TURN_COUNTDOWN_HI_F, [hl]

.reset_substatus2
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS2
	get_turn_duelist_var
	ld [hl], $00
	ret

; return carry if turn player cannot draw due to Perplex
CheckIfCannotDrawDueToPerplex::
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	get_turn_duelist_var
	bit SUBSTATUS3_PERPLEX_F, [hl]
	jr nz, .perplex_active
	or a
	ret
.perplex_active
	ldtx hl, UnableToDrawCardDueToPerplexText
	scf
	ret

; checks if Goop Gas Attack is active and if so,
; returns carry and a = $1
; otherwise, checks for Muk in Play Area with Pkmn Power active
; and if there is at least 1, return carry and a = $0
CheckGoopGasAttackAndToxicGasActive::
	ld a, [wGoopGasAttackActiveTurns]
	or a
	jr nz, .goop_gas_attack_active
	push de
	ld de, MUK
	call CountPokemonWithActivePkmnPowerInBothPlayAreas
	pop de
	ld a, $00
	ldtx hl, UnableDueToToxicGasText
	ret
.goop_gas_attack_active
	ld a, $01
	ldtx hl, UnableDueToGoopGasAttackText
	scf
	ret

; return carry if turn holder has Blastoise and its Rain Dance Pkmn Power is active
IsRainDanceActive::
	ld de, BLASTOISE
	call CountTurnDuelistPokemonWithActivePkmnPower
	jr c, .has_rain_dance
	ld de, BLASTOISE_ALT_LV52
	call CountTurnDuelistPokemonWithActivePkmnPower
	jr c, .has_rain_dance
	ret
.has_rain_dance
	call CheckGoopGasAttackAndToxicGasActive
	ccf
	ret

; return carry if card at [hTempCardIndex_ff98] is a water energy card AND
; if card at [hTempPlayAreaLocation_ff9d] is a water Pokemon card.
CheckRainDanceScenario::
	ldh a, [hTempCardIndex_ff98]
	call GetCardIDFromDeckIndex
	call GetCardType
	cp TYPE_ENERGY_WATER
	jr nz, .no_carry
	ldh a, [hTempPlayAreaLocation_ff9d]
	call GetPlayAreaCardColor
	cp TYPE_PKMN_WATER
	jr nz, .no_carry
	scf
	ret
.no_carry
	or a
	ret

HandleDestinyBondAndFinalBeam::
	call HandleDestinyBondSubstatus
	call HandleFinalBeam
	ret

; if the defending (non-turn) card's HP is 0 and the attacking (turn) card's HP
;  is not, the attacking card faints if it was affected by destiny bond
HandleDestinyBondSubstatus::
	ld a, [wDefenderSubstatus1]
	cp SUBSTATUS1_DESTINY_BOND
	ret nz

	ld a, DUELVARS_ARENA_CARD
	call GetNonTurnDuelistVariable
	cp -1
	ret z
	ld a, [wForcedSwitchPlayAreaLocation]
	add DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	or a
	ret nz

	; don't apply Destiny Bond if target is in Bench
	; and Articuno's Aurora Veil is active
	ld a, [wAttackerPlayAreaLocation]
	ld [wTempPlayAreaLocation_cceb], a
	call CheckArticunoAuroraVeil
	jr c, .draw_text_box_and_exit

	ld a, [wAttackerPlayAreaLocation]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	or a
	ret z
	ld [hl], 0
	call DrawDuelMainScene
	call DrawDuelHUDs
	ld a, [wAttackerPlayAreaLocation]
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer2_FromDeckIndex
	ld hl, wLoadedCard2Name
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call LoadTxRam2
	ldtx hl, KnockedOutDueToDestinyBondText
.draw_text_box_and_exit
	call DrawWideTextBox_WaitForInput
	ret

HandleFinalBeam::
	; exit if turn holder's Arena cards has no HP
	ld a, [wAttackerPlayAreaLocation]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	or a
	ret z

	; exit if the knock out was due to Pkmn Power
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	ret z

	; look for Dark Gyarados in Bench with 0 HP
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	ld c, a
	ld b, PLAY_AREA_ARENA
.loop_play_area
	push bc
	ld a, [wAttackerPlayAreaLocation]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	or a
	jr z, .next_card
	ld a, b
	add DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	or a
	jr nz, .next_card ; has HP, skip

	; check if this card in Dark Gyarados
	call SwapTurn
	ld a, b
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	ld de, 0
	cp $ff
	call nz, GetCardIDFromDeckIndex
	call SwapTurn
	cp16 DARK_GYARADOS
	jr nz, .next_card

	; check if it can use its Pkmn Power
	ld a, b
	call SwapTurn
	call CheckIsIncapableOfUsingPkmnPower
	call SwapTurn
	jr c, .next_card
	pop bc
	push bc
	call ProcessFinalBeam
.next_card
	pop bc
	inc b
	dec c
	jr nz, .loop_play_area
	ret

ProcessFinalBeam::
	; count all Water and Rainbow energy cards attached
	call SwapTurn
	ld a, b
	ld [wTempPlayAreaLocation_cceb], a
	ld e, b
	call GetPlayAreaCardAttachedEnergies
	ld a, [wAttachedEnergies + RAINBOW]
	ld hl, wAttachedEnergies + WATER
	add [hl]
	ld [wTotalAttachedEnergies], a
	call SwapTurn
	or a
	ret z ; no attached Water energy cards

	; wTotalAttachedEnergies = (Water + Rainbow energy cards)
	call SwapTurn
	ld a, b
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	set AFFECTED_BY_STARE_F, [hl]
	xor a
	ld [wDuelDisplayedScreen], a

	; flip a coin to determine if successful
	ldtx de, FinalBeamSuccessCheckText
	call TossCoin
	call SwapTurn
	ret nc ; not successful

	ld a, [wTotalAttachedEnergies]
	ld l, a
	ld h, 20
	call HtimesL ; does (20 * wTotalAttachedEnergies) damage
	push hl
	call DrawDuelMainScene
	pop de
	ld a, [wAttackerPlayAreaLocation]
	call LoadPlayAreaCardID_ToTempNonTurnDuelistCardID
	call SwapTurn
	ld a, [wTempPlayAreaLocation_cceb]
	call LoadPlayAreaCardID_ToTempTurnDuelistCardID
	ld a, [wAttackerPlayAreaLocation]
	ld c, a
	ld a, [wTempPlayAreaLocation_cceb]
	ld b, a
	call DamageCalculation
	call SwapTurn
	ld l, e
	ld h, d
	bit 7, h
	jr z, .non_negative
	ld hl, 0 ; at least 0 damage
.non_negative
	ldtx de, ReceivedDamageDueToFinalBeamText
	call DealDamageToAttackerAndPrintText
	call nc, WaitForWideTextBoxInput
	ret

; handles all effects that are triggered when
; a card takes damage (Strikes Back, Poison Fluid, Mirror Shell)
ProcessEffectsTriggeredByTakingDamage::
	ld a, [wLoadedAttackCategory]
	and RESIDUAL
	ret nz ; is residual, skip

	ld hl, wDealtDamage
	ld a, [hli]
	or [hl]
	ret z ; no damage, skip

	ld a, [wDefenderSubstatus1]
	cp SUBSTATUS1_MIRROR_SHELL
	jr z, .mirror_shell

	ld a, [wAttackerPlayAreaLocation]
	or a
	jr nz, .attacking_card_is_in_bench
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	call GetNonTurnDuelistVariable
	cp LAST_TURN_EFFECT_STARE
	ret z ; its Pkmn Power has just been stopped (the original got this wrong)
.attacking_card_is_in_bench
	call SwapTurn
	ld a, [wAttackerPlayAreaLocation]
	call CheckIsIncapableOfUsingPkmnPower
	call SwapTurn
	ret c ; cannot use its Pkmn Power

.pkmn_powers
	ld hl, wTempNonTurnDuelistCardID
	cphl MACHAMP
	jr z, .strikes_back
	cphl KAKUNA_LV20
	jr z, .poison_fluid
	ret

.poison_fluid
	ld a, [wAttackerPlayAreaLocation]
	or a
	ret nz ; attacking card is in bench

	call SwapTurn
	call CheckIfArenaCardIsProtectedFromStatusCondition
	call SwapTurn
	ret c ; not affected by status conditions

	call ResetAttackAnimationIsPlaying

	; apply status conditions that are queued up
	call ApplyStatusConditionQueue
	xor a
	ld [wStatusConditionQueueIndex], a

	; queue poison status
	call SwapTurn
	lb bc, CNF_SLP_PRZ, POISONED
	call _QueueStatusCondition
	call SwapTurn
	call PlayStatusConditionQueueAnimations
	call WaitAttackAnimation

	ldtx hl, PoisonFluidActivatedText
	call DrawWideTextBox_PrintText
	ld a, DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	or a
	call nz, WaitForWideTextBoxInput
	ret

.strikes_back
	ld hl, 10
	ldtx de, ReceivedDamageDueToStrikesBackText
	call DealDamageToAttackerAndPrintText
	call nc, WaitForWideTextBoxInput
	ret

.mirror_shell
	; load card data of Mirror Shell Pokémon
	call SwapTurn
	ld a, [wForcedSwitchPlayAreaLocation]
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	cp -1 ; make sure it's a valid card
	jr z, .no_arena_card
	call LoadCardDataToBuffer1_FromDeckIndex
	jr .got_mirror_shell_card_data
.no_arena_card
	; if not valid, directly load Dark Wartortle data
	ld de, DARK_WARTORTLE
	call LoadCardDataToBuffer1_FromCardID
.got_mirror_shell_card_data
	call SwapTurn

	; load attacking card's card data
	ld a, [wAttackerPlayAreaLocation]
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer2_FromDeckIndex

	; no use continuing if already KO'd
	ld a, [wAttackerPlayAreaLocation]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	or a
	ret z ; was already KO'd

	; attack card with equal amount of damage

	; cache variables to stack first
	push af
	push hl
	ld a, [wNoDamageOrEffect]
	push af
	ld a, [wDarkWaveDamageModifier]
	ld c, a
	ld a, [wDarkWaveDamageModifier + 1]
	ld b, a
	push bc
	ld a, [wTempNonTurnDuelistCardID]
	ld c, a
	ld a, [wTempNonTurnDuelistCardID + 1]
	ld b, a
	push bc
	ld a, [wTempTurnDuelistCardID]
	ld c, a
	ld a, [wTempTurnDuelistCardID + 1]
	ld b, a
	push bc

	; temporarily replace duelist card ID's with
	; the IDs of cards involved in this calculation
	; wTempTurnDuelistCardID = Mirror Shell user
	; wTempNonTurnDuelistCardID = attacking card
	ld a, [wLoadedCard1ID]
	ld [wTempTurnDuelistCardID], a
	ld a, [wLoadedCard1ID + 1]
	ld [wTempTurnDuelistCardID + 1], a
	ld a, [wLoadedCard2ID]
	ld [wTempNonTurnDuelistCardID], a
	ld a, [wLoadedCard2ID + 1]
	ld [wTempNonTurnDuelistCardID + 1], a
	ld a, [wLoadedCard2Name]
	ld [wTxRam2], a
	ld a, [wLoadedCard2Name + 1]
	ld [wTxRam2 + 1], a

	push hl
	call GetMirrorShellDamage
	ld a, e
	or d
	jr z, .no_mirror_shell_damage ; no damage
	; is the attack receiver affected by damage?
	push de
	ld a, [wAttackerPlayAreaLocation]
	ld [wTempPlayAreaLocation_cceb], a
	call HandlePlayAreaCardNoDamageOrEffect_SkipSubstatus
	pop de
	jr c, .no_mirror_shell_damage ; unaffected

	; affected, set damage to print and subtract HP
	ld l, e
	ld h, d
	call LoadTxRam3
	pop hl
	push hl
	call SubtractHP
	push de
	ldtx hl, ReceivedDamageDueToMirrorShellText
	call DrawWideTextBox_WaitForInput
	pop de

	call .Func_74ab

.no_mirror_shell_damage
	; restore variables from cache
	pop hl
	pop bc
	ld hl, wTempTurnDuelistCardID
	ld [hl], c
	inc hl
	ld [hl], b
	pop bc
	ld hl, wTempNonTurnDuelistCardID
	ld [hl], c
	inc hl
	ld [hl], b
	pop bc
	ld hl, wDarkWaveDamageModifier
	ld [hl], c
	inc hl
	ld [hl], b
	pop af
	ld [wNoDamageOrEffect], a
	pop hl
	pop af

	ld a, [wAttackerPlayAreaLocation]
	call PrintPlayAreaCardKnockedOutIfNoHP
	call DrawDuelMainScene
	call DrawDuelHUDs
	call HandleFinalBeamAfterMirrorShell
	ret

.Func_74ab:
	ld a, [wAttackerPlayAreaLocation]
	or a
	jr nz, .not_arena
	call CheckIsIncapableOfUsingPkmnPower_ArenaCard
	ret c
.not_arena
	ld a, [wAttackerPlayAreaLocation]
	ld [wTempPlayAreaLocation_cceb], a
	push af
	ld a, [wForcedSwitchPlayAreaLocation]
	ld [wAttackerPlayAreaLocation], a
	call HandleStrikesBackAndPoisonFluid
	pop af
	ld [wAttackerPlayAreaLocation], a
	ret

GetMirrorShellDamage::
	call SwapTurn
	call SetDarkWaveDamageModifiers
	ld hl, wDealtDamage
	ld e, [hl]
	inc hl
	ld d, [hl]
	call ApplyDarkWaveDamageBoost
	call SwapTurn
	ld a, [wAttackerPlayAreaLocation]
	or CARD_LOCATION_PLAY_AREA
	ld b, a
	call ApplyAttachedDefender
	call HandleDamageReductionExceptSubstatus2.pkmn_power
	bit 7, d
	ret z
	; fix underflow, min damage is 0
	ld de, 0
	ret

HandleFinalBeamAfterMirrorShell::
	ld a, DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	or a
	ret nz ; turn duelist's Arena card still has HP

	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	or a
	ret z ; non-turn duelist's Arena card is KO'd

	; if we are here it's because turn duelist's Arena card was KO'd
	; and non-turn duelist's Arena card still has some HP left
	ld hl, wTempTurnDuelistCardID
	cphl DARK_GYARADOS
	ret nz ; not Dark Gyarados

	call CheckIsIncapableOfUsingPkmnPower_ArenaCard
	ret c ; cannot use Final Beam

	; process Final Beam
	call SwapTurn
	ld b, PLAY_AREA_ARENA
	call ProcessFinalBeam
	call SwapTurn
	ret

; hl = damage
; de = text ID
DealDamageToAttackerAndPrintText::
	push hl
	call LoadTxRam3
	ld a, e
	ld [wTextIDAfterDamage + 0], a
	ld a, d
	ld [wTextIDAfterDamage + 1], a
	ld hl, wTempTurnDuelistCardID
	ld e, [hl]
	inc hl
	ld d, [hl]
	call LoadCardDataToBuffer2_FromCardID
	ld hl, wLoadedCard2Name
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call LoadTxRam2

	ld a, [wAttackerPlayAreaLocation]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	pop de
	push af
	push hl
	call SubtractHP
	ld hl, wTextIDAfterDamage
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call DrawWideTextBox_PrintText
	pop hl
	pop af
	or a
	ret z
	call WaitForWideTextBoxInput
	ld a, [wAttackerPlayAreaLocation]
	call PrintPlayAreaCardKnockedOutIfNoHP
	call DrawDuelHUDs
	scf
	ret

; return the turn holder's arena card's color in a, accounting for Venomoth's Shift Pokemon Power if active
GetArenaCardColor::
	xor a

; input: a = play area location offset (PLAY_AREA_*) of the desired card
; return the turn holder's card's color in a, accounting for Venomoth's Shift Pokemon Power if active
GetPlayAreaCardColor::
	push hl
	push de
	ld e, a
	add DUELVARS_ARENA_CARD_CHANGED_TYPE
	get_turn_duelist_var
	bit HAS_CHANGED_COLOR_F, a
	jr nz, .has_changed_color
.regular_color
	ld a, e
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	call GetCardType
	cp TYPE_TRAINER
	jr nz, .got_type
	ld a, COLORLESS
.got_type
	pop de
	pop hl
	ret
.has_changed_color
	ld a, e
	call CheckIsIncapableOfUsingPkmnPower
	jr c, .regular_color ; jump if can't use Shift
	ld a, e
	add DUELVARS_ARENA_CARD_CHANGED_TYPE
	get_turn_duelist_var
	pop de
	pop hl
	and $f
	ret

; return in a the weakness of the turn holder's arena or benchx Pokemon given the PLAY_AREA_* value in a
; if a == 0 and [DUELVARS_ARENA_CARD_CHANGED_WEAKNESS] != 0,
; return [DUELVARS_ARENA_CARD_CHANGED_WEAKNESS] instead
GetPlayAreaCardWeakness::
	or a
	jr z, GetArenaCardWeakness
	add DUELVARS_ARENA_CARD
	jr GetCardWeakness

; return in a the weakness of the turn holder's arena Pokemon
; if [DUELVARS_ARENA_CARD_CHANGED_WEAKNESS] != 0, return it instead
GetArenaCardWeakness::
	ld a, DUELVARS_ARENA_CARD_CHANGED_WEAKNESS
	get_turn_duelist_var
	or a
	ret nz
	ld a, DUELVARS_ARENA_CARD
;	fallthrough

GetCardWeakness::
	get_turn_duelist_var
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Weakness]
	ret

; return in a the resistance of the turn holder's arena or benchx Pokemon given the PLAY_AREA_* value in a
; if a == 0 and [DUELVARS_ARENA_CARD_CHANGED_RESISTANCE] != 0,
; return [DUELVARS_ARENA_CARD_CHANGED_RESISTANCE] instead
GetPlayAreaCardResistance::
	or a
	jr z, GetArenaCardResistance
	add DUELVARS_ARENA_CARD
	jr GetCardResistance

; return in a the resistance of the arena Pokemon
; if [DUELVARS_ARENA_CARD_CHANGED_RESISTANCE] != 0, return it instead
GetArenaCardResistance::
	ld a, DUELVARS_ARENA_CARD_CHANGED_RESISTANCE
	get_turn_duelist_var
	or a
	ret nz
	ld a, DUELVARS_ARENA_CARD
	;	fallthrough

GetCardResistance::
	get_turn_duelist_var
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Resistance]
	ret

; this function checks if turn holder's CHARIZARD energy burn is active, and if so, turns
; all energies at wAttachedEnergies except double colorless energies into fire energies
HandleEnergyBurn::
	ld a, e
	ld c, a
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	cp16 CHARIZARD
	jr z, .has_energy_burn
	cp16 CHARIZARD_ALT_LV76
	ret nz
.has_energy_burn
	ld a, c
	call CheckIsIncapableOfUsingPkmnPower
	ret c
	ld hl, wAttachedEnergies
	ld c, NUM_COLORED_TYPES
	xor a
.zero_next_energy
	ld [hli], a
	dec c
	jr nz, .zero_next_energy
	ld a, [wTotalAttachedEnergies]
	ld [wAttachedEnergies], a
	ret

; return, in a, the retreat cost of the card in wLoadedCard1,
; adjusting for any all effects that affect Retreat Costs.
GetLoadedCard1RetreatCost::
	ld [wEffectiveRetreatCost], a
	call CheckGoopGasAttackAndToxicGasActive
	jr c, .no_pkmn_powers_active
	call .HandleRetreatAidReduction
	call .HandleStickyGooIncrease
.no_pkmn_powers_active
	ld a, [wEffectiveRetreatCost]
	bit 7, a
	ret z
	; underflow protection, min is 0 retreat cost
	xor a
	ret

; for each Dodrio with its Retreat Aid active
; in Play Area, reduce wEffectiveRetreatCost by 1
.HandleRetreatAidReduction:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld b, a
	ld c, PLAY_AREA_ARENA
	jr .next_play_area_card
.loop_play_area
	ldh a, [hWhoseTurn]
	ld h, a
	ld a, c
	add DUELVARS_ARENA_CARD_FLAGS
	ld l, a
	bit AFFECTED_BY_STARE_F, [hl]
	jr nz, .next_play_area_card
	ld a, c
	add DUELVARS_ARENA_CARD
	ld l, a
	ld a, [hl]
	call GetCardIDFromDeckIndex
	cp16 DODRIO
	jr nz, .next_play_area_card
	ld hl, wEffectiveRetreatCost
	dec [hl]
.next_play_area_card
	inc c
	dec b
	jr nz, .loop_play_area
	ret

; if Dark Muk has its Sticky Goo active
; in opponent's Arena, increase wEffectiveRetreatCost by 2
.HandleStickyGooIncrease:
	call SwapTurn
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	cp16 DARK_MUK
	jr nz, .no_sticky_goo
	ld l, DUELVARS_ARENA_CARD_FLAGS
	bit AFFECTED_BY_STARE_F, [hl]
	jr nz, .no_sticky_goo
	ld hl, wEffectiveRetreatCost
	inc [hl]
	inc [hl]
.no_sticky_goo
	call SwapTurn
	ret

; returns carry if unable to retreat
CheckUnableToRetreatDueToEffect::
	; can't retreat if affected by sleep or paralysis
	call CheckIfArenaCardIsParalyzedOrAsleep
	ret c

	; can't retreat if opponent has Snorlax lv35
	; and its Pkmn Power is active
	call CheckGoopGasAttackAndToxicGasActive
	jr c, .no_pkmn_powers
	call SwapTurn
	ld de, SNORLAX_LV35
	call CheckArenaCardIDAndHasActivePkmnPower
	call SwapTurn
	ldtx hl, UnableToRetreatDueToGuardText
	jr c, .set_carry ; can just be ret c

.no_pkmn_powers
	; can't retreat if used Drill Dive last turn
	call CheckIfArenaCardUsedDrillDiveLastTurn
	ldtx hl, UnableToRetreatDueToDrillDiveText
	ret c

	; can't retreat if affected by Acid or Rock Seal
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS2
	get_turn_duelist_var
	or a
	jr z, .can_retreat
	ldtx hl, UnableToRetreatDueToAcidText
	cp SUBSTATUS2_ACID
	jr z, .set_carry
	ldtx hl, UnableToRetreatDueToRockSealText
	cp SUBSTATUS2_ROCK_SEAL
	jr z, .set_carry
.can_retreat
	or a
	ret

.set_carry
	scf
	ret

; returns carry if Arena Card's substatus1 is SUBSTATUS1_USED_DRILL_DIVE
CheckIfArenaCardUsedDrillDiveLastTurn::
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS1
	get_turn_duelist_var
	cp SUBSTATUS1_USED_DRILL_DIVE
	jr nz, .no_carry
	scf
	ret
.no_carry
	or a
	ret

; handles Pkmn Powers that trigger when
; an Arena Card retreats to the bench
HandleRetreatPkmnPowers::
	call CheckGoopGasAttackAndToxicGasActive
	ret c
	call .HandleVinePull
	call .HandleSinkhole
	ret

.HandleVinePull:
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	cp16 DARK_IVYSAUR
	ret nz ; not Dark Ivysaur

	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	cp 2
	ret c ; no Bench Pokémon

	ld a, DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	and AFFECTED_BY_STARE | USED_PKMN_POWER_THIS_TURN
	ret nz ; Dark Ivysaur cannot use Vine Pull
	set USED_PKMN_POWER_THIS_TURN_F, [hl]

	xor a ; PLAY_AREA_ARENA
	ldh [hTempPlayAreaLocation_ff9d], a
	ld a, ATK_ANIM_VINE_PULL
	call PlayAttackAnimationOverAttackingPokemon
	; select random Bench Pokémon to switch
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	dec a
	call Random
	inc a
	call SwapTurn
	ld e, a
	call SwapArenaWithBenchPokemon
	call SwapTurn
	ldtx hl, SwitchedOutDueToVinePullText
	call DrawWideTextBox_WaitForInput
	xor a
	ld [wDuelDisplayedScreen], a
	ret

.HandleSinkhole:
	call SwapTurn
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld c, a
	ld b, PLAY_AREA_ARENA
	ld l, DUELVARS_ARENA_CARD
.loop_play_area
	push hl
	push bc
	ld a, [hl]
	call GetCardIDFromDeckIndex
	cp16 DARK_DUGTRIO
	jr nz, .next_card
	ld a, b
	call CheckIsIncapableOfUsingPkmnPower
	jr c, .next_card
	call SwapTurn
	call .DealSinkholeDamage
	call SwapTurn
.next_card
	pop bc
	pop hl
	inc hl
	inc b
	dec c
	jr nz, .loop_play_area
	call SwapTurn
	ret

.DealSinkholeDamage:
	ldtx de, SinkholeCheckText
	call TossCoin
	ret c ; exit if heads
	xor a
	ld [wNoDamageOrEffect], a
	ld a, POKEMON_POWER
	ld [wLoadedAttackCategory], a
	ld a, TRUE
	ld [wIsDamageToSelf], a
	ld a, ATK_ANIM_RECOIL_HIT
	ld [wLoadedAttackAnimation], a
	ld b, PLAY_AREA_ARENA
	ld de, 20
	call DealDamageToPlayAreaPokemon
	xor a
	ld [wDuelDisplayedScreen], a
	ret

; returns carry if Dark Primeape is Arena card,
; and its Frenzy Pkmn Power is active
; also returns the correct amount of damage to
; inflict to itself in case it's hurt by its own confusion
CheckIfArenaCardIsDarkPrimeapeAndHasPkmnPowerActive::
	call CheckGoopGasAttackAndToxicGasActive
	jr c, .no_carry
	ld a, DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	bit AFFECTED_BY_STARE_F, [hl]
	jr nz, .no_carry
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	cp16 DARK_PRIMEAPE
	jr nz, .no_carry
	ld de, 20 + 30 ; Frenzy adds 30 to confusion damage
	scf
	ret
.no_carry
	or a
	ret

; return carry if the turn holder is affected by an effect
; that doesn't allow trainer cards to be used
CheckCantUseTrainerDueToEffect::
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	get_turn_duelist_var
	ldtx de, UnableToUseTrainerDueToHeadacheText
	bit SUBSTATUS3_HEADACHE_F, [hl]
	jr nz, .cannot_use
	ldtx de, UnableToUseTrainerDueToSpookifyText
	bit SUBSTATUS3_SPOOKIFY_F, [hl]
	jr nz, .cannot_use
	call CheckGoopGasAttackAndToxicGasActive
	jr c, .skip_hay_fever_check
	; check Dark Vileplume's Hay Fever
	ld de, DARK_VILEPLUME
	call CountPokemonWithActivePkmnPowerInBothPlayAreas
	ldtx hl, UnableToUseTrainerDueToHayFeverText
	ret c
.skip_hay_fever_check
	or a
	ret
.cannot_use
	ld l, e
	ld h, d
	scf
	ret

; return carry if the turn holder's arena Pokemon cannot use
; selected attack at wSelectedAttack due to amnesia
HandleAmnesiaSubstatus::
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS2
	get_turn_duelist_var
	or a
	jr nz, .check_disable
	ret
.check_disable
	ldtx de, UnableToUseAttackDueToDisableText
	cp SUBSTATUS2_DISABLE
	jr z, .affected_by_disable_or_amnesia
	ldtx de, UnableToUseAttackDueToAmnesiaText
	cp SUBSTATUS2_AMNESIA
	jr z, .affected_by_disable_or_amnesia
.not_the_disabled_atk
	or a
	ret
.affected_by_disable_or_amnesia
	ld a, DUELVARS_ARENA_CARD_DISABLED_ATTACK_INDEX
	get_turn_duelist_var
	ld a, [wSelectedAttack]
	cp [hl]
	jr nz, .not_the_disabled_atk
	ld l, e
	ld h, d
	scf
	ret

; return carry if any duelist has Aerodactyl and its Prehistoric Power Pkmn Power is active
IsPrehistoricPowerActive::
	ld de, AERODACTYL
	call CountPokemonWithActivePkmnPowerInBothPlayAreas
	ret nc
	call CheckGoopGasAttackAndToxicGasActive
	ldtx hl, UnableToEvolveDueToPrehistoricPowerText
	ccf
	ret

; if the id of the card provided in register a as a deck index is MUK,
; clear the changed type of all arena and bench Pokemon
ClearChangedTypesIfMuk::
	call GetCardIDFromDeckIndex
	cp16 MUK
	ret nz
;	fallthrough

ResetChangedTypes::
	call SwapTurn
	call .zero_changed_types
	call SwapTurn
.zero_changed_types
	ld a, DUELVARS_ARENA_CARD_CHANGED_TYPE
	get_turn_duelist_var
	ld c, MAX_PLAY_AREA_POKEMON
.zero_changed_types_loop
	xor a
	ld [hli], a
	dec c
	jr nz, .zero_changed_types_loop
	ret

; return carry if turn holder has Omanyte and its Clairvoyance Pkmn Power is active
IsClairvoyanceActive::
	call CheckGoopGasAttackAndToxicGasActive
	ccf
	ret nc
	ld de, OMANYTE
	call CountTurnDuelistPokemonWithActivePkmnPower
	ret

CheckIfArenaCardIsUnableToAttack::
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS2
	get_turn_duelist_var
	or a
	jr z, .skip_check_substatus2

	ldtx hl, UnableToAttackDueToTailWagText
	cp SUBSTATUS2_TAIL_WAG
	jr z, .set_carry
	ldtx hl, UnableToAttackDueToLeerText
	cp SUBSTATUS2_LEER
	jr z, .set_carry
	ldtx hl, UnableToAttackDueToBoneAttackText
	cp SUBSTATUS2_BONE_ATTACK
	jr z, .set_carry

.skip_check_substatus2
	call CheckIfArenaCardUsedDrillDiveLastTurn
	ldtx hl, UnableToAttackDueToDrillDiveText
	ret c ; cannot attack due to Drill Dive

	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	cp16 SLOWBRO_LV35
	jr z, .slowbro_lv35
	call CheckIfArenaCardIsParalyzedOrAsleep
	ret

.slowbro_lv35
	; Slowbro lv35 can potentially select an attack
	; while asleep, so only return carry if it's paralyzed
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	and CNF_SLP_PRZ
	cp PARALYZED
	ldtx hl, UnableDueToParalysisText
	jr z, .set_carry
	or a
	ret

.set_carry
	scf
	ret

; returns carry if turn holder's Arena Card is paralyzed or asleep
; and outputs in hl text to display accordingly
CheckIfArenaCardIsParalyzedOrAsleep::
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	and CNF_SLP_PRZ
	cp PARALYZED
	jr z, .paralyzed
	cp ASLEEP
	jr z, .asleep
	or a
	ret
.paralyzed
	ldtx hl, UnableDueToParalysisText
	jr .has_status_condition
.asleep
	ldtx hl, UnableDueToSleepText
.has_status_condition
	scf
	ret

; return carry if the turn holder's attack was unsuccessful due to sand attack or smokescreen effect
HandleSandAttackSmokescreenOrLightningFlashSubstatus::
	call CheckSandAttackSmokescreenOrLightningFlashSubstatus
	ret nc
	call TossCoin
	ld [wGotHeadsFromSandAttackSmokescreenOrLightningFlashCheck], a
	ccf
	ret nc
	ldtx hl, AttackUnsuccessfulText
	call DrawWideTextBox_WaitForInput
	scf
	ret

; return carry if the turn holder's arena card is under
; the effects of sand attack or smokescreen
; and got tails on the coin toss
CheckSandAttackSmokescreenOrLightningFlashSubstatus::
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS2
	get_turn_duelist_var
	or a
	ret z
	ldtx de, SandAttackCheckText
	cp SUBSTATUS2_SAND_ATTACK
	jr z, .card_is_affected
	ldtx de, SmokescreenCheckText
	cp SUBSTATUS2_SMOKESCREEN
	jr z, .card_is_affected
	ldtx de, LightningFlashCheckText
	cp SUBSTATUS2_LIGHTNING_FLASH
	jr z, .card_is_affected
	or a
	ret
.card_is_affected
	ld a, [wGotHeadsFromSandAttackSmokescreenOrLightningFlashCheck]
	or a
	ret nz ; got heads
	; got tails
	scf
	ret

; return carry if turn duelist's Arena Card
; is protected from Status Conditions
CheckIfArenaCardIsProtectedFromStatusCondition::
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex

	; Clefairy Doll and Mysterious Fossil cannot be statused
	cp16 CLEFAIRY_DOLL
	jr z, .return_carry
	cp16 MYSTERIOUS_FOSSIL
	jr z, .return_carry

	; Snorlax lv20 cannot be statused if its Pkmn Power is active
	cp16 SNORLAX
	jr nz, .not_protected
	push de
	xor a
	call CheckIsIncapableOfUsingPkmnPower
	pop de
	jr c, .not_protected
.return_carry
	scf
	ret

.not_protected
	or a
	ret

; returns carry if weakness should not be applied
; in the current damage calculation
CheckWhetherToApplyWeakness::
	call CheckGoopGasAttackAndToxicGasActive
	jr c, .no_pkmn_powers
	call CheckIfDampeningShieldIsActive
	ret c ; Dampening Shield active, no Weakness/Resistance
	call .SwapTurnIfNotDamageToSelf
	call GetDefendingCardType
	call .SwapTurnIfNotDamageToSelf
	cp TYPE_PKMN_GRASS
	jr nz, .no_pkmn_powers
	call .CheckGreenShield
	ret c ; no Weakness/Resistance to Grass Pokémon
.no_pkmn_powers
	call .SwapTurnIfNotDamageToSelf
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	get_turn_duelist_var
	call .SwapTurnIfNotDamageToSelf
	bit SUBSTATUS3_STRANGE_BEAM_F, a
	jr z, .no_carry
	call .CheckStrangeBeam
	ret c
.no_carry
	or a
	ret

.CheckStrangeBeam:
	; don't apply weakness if Defending card is Water
	call .SwapTurnIfNotDamageToSelf
	call GetDefendingCardType
	call .SwapTurnIfNotDamageToSelf
	cp TYPE_PKMN_WATER
	jr nz, .no_carry
	scf
	ret

.CheckGreenShield:
	; if Defending card is Grass, and Metapod has active Pkmn Power
	; then do not apply weakness
	call .SwapTurnIfNotDamageToSelf
	push de
	ld de, METAPOD_LV20
	call CountTurnDuelistPokemonWithActivePkmnPower
	pop de
	call .SwapTurnIfNotDamageToSelf
	ret

.SwapTurnIfNotDamageToSelf:
	push af
	ld a, [wIsDamageToSelf]
	or a
	call z, SwapTurn
	pop af
	ret

; returns carry if resistance should not be applied
; in the current damage calculation
CheckWhetherToApplyResistance::
	call CheckGoopGasAttackAndToxicGasActive
	ccf
	ret nc
	call CheckIfDampeningShieldIsActive
	ret

; checks in both duelists' Bench whether Mr. Mime lv20
; exists and has its Pkmn Power active
; if there is at least one, return carry
CheckIfDampeningShieldIsActive::
	push de
	push bc
	ld de, MR_MIME_LV20
	call CountTurnDuelistBenchWithActivePkmnPower
	ld c, a
	call SwapTurn
	ld de, MR_MIME_LV20
	call CountTurnDuelistBenchWithActivePkmnPower
	call SwapTurn
	add c
	jr z, .no_carry
	scf
.no_carry
	pop bc
	pop de
	ret

; if Arena card was KO'd by Gas Explosion
; the new Arena card is poisoned
HandleGasExplosionKnockOut::
	ld a, [wKnockedOutByGasExplosion]
	or a
	ret z ; wasn't ko'd by Gas Explosion

	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	or a
	ret z ; hp == 0

	; this is a new Arena card after a Gas Explosion knock out,
	; poison it if it is affected
	call SwapTurn
	call CheckIfArenaCardIsProtectedFromStatusCondition
	jr c, .no_poison
	ld e, PLAY_AREA_ARENA
	call HandlePlayAreaCardNoDamageOrEffect
	jr c, .no_poison
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	ld [hl], POISONED
	xor a ; FALSE
	ld [wKnockedOutByGasExplosion], a
.no_poison
	call SwapTurn
	ret

; return carry if Poison Mist is active
IsPoisonMistActive::
	call CheckGoopGasAttackAndToxicGasActive
	ccf
	ret nc
	call .LookForActivePoisonMist
	jr c, .done
	call SwapTurn
	call .LookForActivePoisonMist
	call SwapTurn
.done
	ret

.LookForActivePoisonMist:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld c, a
	ld b, PLAY_AREA_ARENA
	ld l, DUELVARS_ARENA_CARD_FLAGS
.loop_play_area_pkmn
	bit AFFECTED_BY_POISON_MIST_F, [hl]
	jr z, .next_pkmn
	push hl
	push bc
	ld a, b
	call CheckIsIncapableOfUsingPkmnPower
	pop bc
	pop hl
	ccf
	ret c
.next_pkmn
	inc l
	inc b
	dec c
	jr nz, .loop_play_area_pkmn
	or a
	ret

; de = damage
HandlePrehistoricDreamDamageBoost::
	ld a, [wPrehistoricDreamBoost]
	or a
	ret z ; no boost
	ld a, [wIsDamageToSelf]
	or a
	ret nz
	call CheckGoopGasAttackAndToxicGasActive
	ret c ; can't use Pkmn Power

	; check if the attacking Pokémon
	; is a fossil card, by checking its Pokédex number
	ld hl, wTempTurnDuelistCardID
	push de
	ld e, [hl]
	inc hl
	ld d, [hl]
	call LoadCardDataToBuffer2_FromCardID
	pop de
	ld a, [wLoadedCard2PokedexNumber]
	cp DEX_OMANYTE
	jr c, .not_fossil_card
	cp DEX_AERODACTYL + 1
	jr nc, .not_fossil_card
	ld a, [wPrehistoricDreamBoost]
	call ATimes10
	add e
	ld e, a
	ld a, 0
	adc d
	ld d, a
.not_fossil_card
	ret

; returns carry if Articuno lv34 is Arena Card and its Pkmn Power is active,
; and if the attack target is a card in the Bench
CheckArticunoAuroraVeil::
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	jr z, .no_carry
	ld a, [wTempPlayAreaLocation_cceb]
	or a
	jr z, .no_carry
	push de
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	cp16 ARTICUNO_LV34
	pop de
	jr nz, .no_carry
	call CheckIsIncapableOfUsingPkmnPower_ArenaCard
	jr c, .no_carry
	ld a, $07
	ld [wNoDamageOrEffect], a
	ldtx hl, NoDamageOrEffectDueToAuroraVeilText
	scf
	ret
.no_carry
	or a
	ret

HandleDamageReductionOrNoDamageFromPkmnPowerEffects::
	call HandleDamageReductionPkmnPowersInBench
HandleDamagePreventionDueToAuroraVeilOrGoUnderground::
	call CheckGoopGasAttackAndToxicGasActive
	jr c, .no_carry ; no pkmn powers working
	call CheckArticunoAuroraVeil
	jr c, .zero_damage ; aurora veil active
	ld hl, wTempNonTurnDuelistCardID
	cphl DUGTRIO_LV40
	jr nz, .no_carry ; not Dugtrio
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	ret z ; not an attack, skip

	; if Go Underground is active and Dugtrio
	; is on the Bench, then prevent damage
	ld a, [wTempPlayAreaLocation_cceb]
	or a
	jr z, .no_carry
	call CheckIsIncapableOfUsingPkmnPower
	jr c, .no_carry

.zero_damage
	ld de, 0 ; zero damage
	scf
	ret

.no_carry
	or a
	ret

; returns carry if:
; - turn duelist has a Hypno lv30 in the Play Area;
; - Hypno is able to use its Pkmn Power;
; - Hypno has enough energy to pay for its Mind Shock attack
CheckHypnoPuppetMaster::
	push hl
	ldh a, [hWhoseTurn]
	ld hl, wWhoseTurn
	cp [hl]
	jr nz, .no_carry
	ld b, PLAY_AREA_ARENA - 1
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
.loop_play_area
	inc b
	ld a, [hli]
	cp $ff
	jr z, .no_carry
	call GetCardIDFromDeckIndex
	cp16 HYPNO_LV30
	jr nz, .loop_play_area
	; is Hypno lv30, check if it can use its Pkmn Power
	push hl
	push bc
	ld a, b
	call CheckIsIncapableOfUsingPkmnPower
	pop bc
	pop hl
	jr c, .loop_play_area ; not able to use, skip

	; Hypno lv30 is in Play Area, check if it
	; has enough energy to pay for its Mind Shock attack
	; loop through all card locations and count
	; how many Rainbow or Psychic energy cards
	; are attached to the found Play Area location
	push hl
	push de
	ld a, b
	or CARD_LOCATION_ARENA
	ld e, a
	ld c, 0 ; tracks the energy count
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop_card_locations
	ld a, [hl]
	cp e
	jr nz, .next_card_location
	push de
	ld a, l
	call GetCardIDFromDeckIndex
	cp16 RAINBOW_ENERGY
	jr z, .check_energy
	cp16 PSYCHIC_ENERGY
.check_energy
	pop de
	jr nz, .next_card_location
	inc c
.next_card_location
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_card_locations
	; no more cards to check, tally energy count
	pop de
	pop hl
	ld a, c ; number of energy cards
	cp 2
	jr c, .loop_play_area
	; enough energy
	pop hl
	scf
	ret
.no_carry
	pop hl
	or a
	ret

GetDefendingCardType::
	ld hl, wTempNonTurnDuelistCardID
	call GetPlayAreaPokemonType
	ret nc
	ld a, [wTempNonTurnDuelistPlayAreaLocation]
;	fallthrough
Func_7b0a::
	call GetPlayAreaCardColor
	ret

GetAttackingCardType::
	ld hl, wTempTurnDuelistCardID
	call GetPlayAreaPokemonType
	ret nc
	; is Venomoth, get its color
	ld a, [wTempTurnDuelistPlayAreaLocation]
	jr Func_7b0a

; gets type of Pokémon with ID given in [hl]
; if it's Venomoth lv28, then get its color
; taking into account Color Change
GetPlayAreaPokemonType::
	push de
	ld e, [hl]
	inc hl
	ld d, [hl]
	cp16 VENOMOTH
	jr z, .is_venomoth
	call GetCardType
	cp TYPE_TRAINER
	jr nz, .not_trainer
	ld a, TYPE_PKMN_COLORLESS
.not_trainer
	pop de
	or a
	ret
.is_venomoth
	pop de
	scf
	ret

GetPoisonDamage::
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	and DOUBLE_POISONED
	ret z
	cp DOUBLE_POISONED
	ld a, DBLPSN_DAMAGE
	ret z
	push de
	call IsPoisonMistActive
	pop de
	ld a, PSN_DAMAGE
	ret nc
	ld a, DBLPSN_DAMAGE
	ret
