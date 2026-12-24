; Mirror Move, which has to know what the attacks of both games do

; sets Arena card as Stare target
; used when Mirror Move is copying Stare attack
SetArenaCardAsStareTarget:
	xor a
	ldh [hTemp_ffa0], a
	ret

MirrorMove_AIEffect:
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_DAMAGE
	get_turn_duelist_var
	ld a, [hl]
	ld [wAIMinDamage], a
	ld [wAIMaxDamage], a
	ret

MirrorMove_InitialEffect1:
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_DAMAGE
	get_turn_duelist_var
	ld a, [hli] ; DUELVARS_ARENA_CARD_LAST_TURN_DAMAGE
	or [hl]     ;
	inc hl
	or [hl]     ; DUELVARS_ARENA_CARD_LAST_TURN_STATUS
	inc hl
	jr nz, .check_last_turn_effect
	ld a, [hli] ; DUELVARS_ARENA_CARD_LAST_TURN_SUBSTATUS2
	or a
	jr nz, .check_last_turn_effect
	inc hl
	ld a, [hl] ; DUELVARS_ARENA_CARD_LAST_TURN_CHANGE_WEAK
	or a
	jr nz, .check_last_turn_effect
	ldtx hl, YouDidNotReceiveAnAttackToMirrorMoveText
	scf
	ret

.check_last_turn_effect
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	get_turn_duelist_var
	cp LAST_TURN_EFFECT_DRY_UP
	jr z, .dry_up
	or a
	ret

.dry_up
	call MirrorMoveDryUpCheck
	ret

MirrorMove_InitialEffect2:
	ld a, $ff
	ldh [hTemp_ffa0], a
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	get_turn_duelist_var
	or a
	ret z ; no effect
	cp LAST_TURN_EFFECT_AMNESIA
	jr z, .pick_amnesia_attack
	cp LAST_TURN_EFFECT_DRY_UP
	jr z, .pick_dry_up_pkmn
	or a
	ret

.pick_amnesia_attack
	call PlayerPickAttackForAmnesia
	ret

.pick_dry_up_pkmn
	call MirrorMoveDryUpSelectArenaCard
	ret

MirrorMove_PlayerSelection:
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	get_turn_duelist_var
	or a
	ret z ; no effect
; handle Energy card discard effect
	cp LAST_TURN_EFFECT_DISCARD_ENERGY
	jr z, .discard_energy
	cp LAST_TURN_EFFECT_DRY_UP
	jr z, .dry_up
	cp LAST_TURN_EFFECT_STARE
	jr z, .stare
	ret

.discard_energy
	call HandleDiscardEnergyFromDefendingCardPlayerSelection
	ret

.dry_up
	call HandleDryUpPlayerSelection
	ret

.stare
	call SetArenaCardAsStareTarget
	ret

MirrorMove_AISelection:
	ld a, $ff
	ldh [hTemp_ffa0], a
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	get_turn_duelist_var
	or a
	ret z ; no effect
	cp LAST_TURN_EFFECT_DISCARD_ENERGY
	jr z, .discard_energy
	cp LAST_TURN_EFFECT_AMNESIA
	jr z, .pick_amnesia_attack
	cp LAST_TURN_EFFECT_DRY_UP
	jr z, .dry_up
	cp LAST_TURN_EFFECT_STARE
	jr z, .stare
	ret

.discard_energy
	call AIPickEnergyCardToDiscardFromDefendingPokemon_GR
	ret

.pick_amnesia_attack
	call AIPickAttackForAmnesia_GR
	ret

.dry_up
	call AISelectTargetForDryUp
	ret

.stare
	call AISelectStareTarget
	ret

MirrorMove_SwitchDefendingPkmn:
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	get_turn_duelist_var
	or a
	ret z ; no effect
	cp LAST_TURN_EFFECT_DRY_UP
	jr z, .dry_up
	ret

.dry_up
	call AISelectEnergiesForDryUp
	ret

MirrorMove_BeforeDamage:
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	get_turn_duelist_var

	cp LAST_TURN_EFFECT_AMNESIA
	jr z, .apply_amnesia

	cp LAST_TURN_EFFECT_TRANS_DAMAGE
	jr z, .trans_damage

	cp LAST_TURN_EFFECT_SWIFT
	jr z, .swift

	cp LAST_TURN_EFFECT_DRY_UP
	jr z, .dry_up

	cp LAST_TURN_EFFECT_STARE
	jr z, .stare

; check if there was last turn damage,
; and write it to wDamage.
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_DAMAGE
	get_turn_duelist_var
	ld de, wDamage
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hld]
	ld [de], a
	or [hl]
	jr z, .no_damage
	ld a, ATK_ANIM_HIT
	ld [wLoadedAttackAnimation], a
.no_damage
	inc hl
	inc hl ; DUELVARS_ARENA_CARD_LAST_TURN_STATUS
	push hl
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	ld e, l
	ld d, h
	pop hl
	ld a, [hli]
	or a
	jr z, .no_status
	push hl
	push de
	call MirrorMove_ExecuteStatusEffect
	pop de
	pop hl
.no_status
; hl is at DUELVARS_ARENA_CARD_LAST_TURN_SUBSTATUS2
; apply substatus2 to defending card
	ld e, DUELVARS_ARENA_CARD_SUBSTATUS2
	ld a, [hli]
	ld [de], a
	ld e, DUELVARS_ARENA_CARD_LAST_TURN_SUBSTATUS2
	ld [de], a
	ret

.apply_amnesia
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_SUBSTATUS2
	get_turn_duelist_var
	call ApplyAmnesiaToAttack_GotSubstatus
	ret

.trans_damage
	call PlayMirrorMoveTransDamageAnimation
	ret

.swift
	call PlayMirrorMoveSwiftAnimationAndZeroDamage
	ret

.dry_up
	call DryUpProcessArenaEffects
	ret

.stare
	call SetAttackAnimationToNoneAndResetResidualIfTargetIsArenaCard
	ret

MirrorMove_AfterDamage:
	ld a, [wNoDamageOrEffect]
	or a
	ret nz ; is unaffected
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	get_turn_duelist_var
	cp LAST_TURN_EFFECT_DISCARD_ENERGY
	jr z, .discard_energy

	cp LAST_TURN_EFFECT_DRY_UP
	jr z, .dry_up

	cp LAST_TURN_EFFECT_STARE
	jr z, .stare

	cp LAST_TURN_EFFECT_TWISTER
	jr z, .twister

	cp LAST_TURN_EFFECT_SPINNING_SHOWER
	jr z, .spinning_shower

	cp LAST_TURN_EFFECT_CHANGE_WEAKNESS
	jr z, .change_weakness

	cp LAST_TURN_EFFECT_SWIFT
	jr z, .swift

	cp LAST_TURN_EFFECT_TRANS_DAMAGE
	jr z, .trans_damage
	jr .done

.discard_energy
	call DiscardEnergyEffect
	jr .done

.dry_up
	call DiscardDryUpEnergies
	jr .done

.stare
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_DAMAGE
	get_turn_duelist_var
	ld e, [hl]
	inc hl
	ld d, [hl]
	call DealStareDamage
	jr .done

.twister
	call TwisterEffect_SkipCoinToss
	jr .done

.spinning_shower
	call SpinningShower_AttackRandomPlayAreaCardsEffect.DiscardRandomArenaCardEnergy
	jr .done

.change_weakness
	call .ChangeWeakness
	jr .done

.swift
	call DealMirrorMoveSwiftDamage
	jr .done

.trans_damage
	call ApplyMirrorMoveTransDamageAttackDamage
	jr .done ; useless jump

.done
	ret

.ChangeWeakness:
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_CHANGE_WEAK
	get_turn_duelist_var
	push hl
	call SwapTurn
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer2_FromDeckIndex
	call SwapTurn
	pop hl
	ld a, [wLoadedCard2Weakness]
	or a
	ret z ; defending Pokemon has no weakness to change

; apply same color weakness to Defending Pokemon
	ld c, [hl]
	ld a, DUELVARS_ARENA_CARD_CHANGED_WEAKNESS
	call GetNonTurnDuelistVariable
	ld [hl], c
	ld l, DUELVARS_ARENA_CARD_LAST_TURN_CHANGE_WEAK
	ld [hl], c
	ld l, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	ld [hl], LAST_TURN_EFFECT_CHANGE_WEAKNESS
	ld l, DUELVARS_ARENA_CARD_LAST_TURN_SUBSTATUS2
	ld [hl], SUBSTATUS2_CONVERSION2
	ld l, DUELVARS_ARENA_CARD_SUBSTATUS2
	ld [hl], SUBSTATUS2_CONVERSION2

; print message of weakness color change
	ld a, c
	ld c, -1
.loop_color
	inc c
	rla
	jr nc, .loop_color
	ld a, c
	call SwapTurn
	push af
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer1_FromDeckIndex
	pop af
	call LoadCardNameAndInputColor
	ldtx hl, ChangedTheWeaknessOfPokemonToColorText
	call DrawWideTextBox_PrintText
	call SwapTurn
	ret

MirrorMove_ExecuteStatusEffect:
	ld c, a
	and PSN_DBLPSN
	jr z, .cnf_slp_prz
	ld b, a
	cp DOUBLE_POISONED
	push bc
	call z, DoublePoisonEffect
	pop bc
	ld a, b
	cp POISONED
	push bc
	call z, PoisonEffect
	pop bc
.cnf_slp_prz
	ld a, c
	and CNF_SLP_PRZ
	ret z
	cp CONFUSED
	jp z, ConfusionEffect
	cp ASLEEP
	jp z, SleepEffect
	cp PARALYZED
	jp z, ParalysisEffect
	ret

; for Sandshrew's Swift attack, do everything that a normal attack
; would do except check of substatus/pkmn powers/other effects
; damage calculation is done here and applied "manually"
; gets damage from DUELVARS_ARENA_CARD_LAST_TURN_DAMAGE
CalculateDamageImmuneToDefendingCardEffects:
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_DAMAGE
	get_turn_duelist_var
	ld e, a
	inc hl
	ld d, [hl]
;	fallthrough
	jp CalculateDamageImmuneToDefendingCardEffects_GotDamage

PlayMirrorMoveSwiftAnimationAndZeroDamage:
	call CalculateDamageImmuneToDefendingCardEffects
	jp PlaySwiftAnimationAndZeroDamage

DealMirrorMoveSwiftDamage:
	call CalculateDamageImmuneToDefendingCardEffects
	jp DealDamageImmuneToDefendingCardEffects

; check if Mirror Move Dry Up can be used
; against the Defending Pokémon, that is to say
; whether the Defending Pokémon has any Water energies to discard
MirrorMoveDryUpCheck:
	call Func_6808d
	call SwapTurn
	xor a ; PLAY_AREA_ARENA
	call GetNumberOfWaterEnergiesAttachedToPlayAreaCard
	call SwapTurn
	or a
	ret nz ; has Water energies
	ldtx hl, NoWaterEnergyText
	scf
	ret

; Mirror Move Dry Up is forced to select Arena card as target
MirrorMoveDryUpSelectArenaCard:
	xor a
	ldh [hTemp_ffa0], a
	ret

HandleDryUpPlayerSelection:
	call SwapTurn
	ld a, 1
	ldh [hCurSelectionItem], a
	ldh a, [hTemp_ffa0] ; selected play area card
	call GetNumberOfWaterEnergiesAttachedToPlayAreaCard
	call SwapTurn
	ldh [hPlayAreaEffectTarget], a

	call TossCoinsUntilTails
	ldh [hTempPlayAreaLocation_ffa1], a
	or a
	jr z, .no_heads

	; got at least 1 heads
	call SwapTurn
	ldh a, [hTemp_ffa0]
	call DisplayEnergyDiscardMenu

	; can only select up to the number of Water/Rainbow cards
	; that are attached to target
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld hl, hPlayAreaEffectTarget
	cp [hl]
	jr c, .got_num_to_select
	ld a, [hl]
.got_num_to_select
	ld [wAttachedEnergyMenuDenominator], a
	xor a
	ld [wAttachedEnergyMenuNumerator], a

.loop_selection
	call HandleAttachedEnergyMenuInput
	jr c, .loop_selection ; mandatory selection
	call GetNextPositionInTempList
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	call RemoveCardFromDuelTempList
	ld hl, wAttachedEnergyMenuNumerator
	inc [hl]
	ld a, [hl]
	ld hl, wAttachedEnergyMenuDenominator
	cp [hl]
	jr nc, .selection_done
	ldh a, [hCurSelectionItem]
	cp 15
	jr nc, .selection_done
	call UpdateAttachedEnergyMenu
	jr .loop_selection
.selection_done
	call SwapTurn
.no_heads
	call GetNextPositionInTempList
	ld [hl], $ff
	ret

AISelectTargetForDryUp:
	call SwapTurn
	; select Arena card if Aurora Veil is in effect
	call CheckArticunoAuroraVeil
	ld e, PLAY_AREA_ARENA
	jr c, .got_target

	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld c, a
	ld b, $00
	lb de, 0, PLAY_AREA_ARENA

	; if Arena card is unaffected by effects, start with bench
	push bc
	push de
	call HandleNoDamageOrEffectSubstatus
	pop de
	pop bc
	jr c, .next_pkmn

	; if Arena card has any Water/Rainbow energies, choose it as target
	push bc
	push de
	xor a ; PLAY_AREA_ARENA
	call GetNumberOfWaterEnergiesAttachedToPlayAreaCard
	pop de
	pop bc
	jr z, .loop
	ld e, PLAY_AREA_ARENA
	jr .got_target

	; loop through Play Area, output the target
	; with most Water/Rainbow energy cards
.loop
	push de
	push bc
	ld a, b
	call GetNumberOfWaterEnergiesAttachedToPlayAreaCard
	pop bc
	pop de
	cp d ; does it have more than the one already found?
	jr c, .next_pkmn
	; yes, store this location
	ld d, a
	ld e, b
.next_pkmn
	inc b
	dec c
	jr nz, .loop

.got_target
	call SwapTurn
	ld a, e
	ldh [hTemp_ffa0], a
	ret

AISelectEnergiesForDryUp:
	call SwapTurn
	ldh a, [hTemp_ffa0]
	call GetNumberOfWaterEnergiesAttachedToPlayAreaCard
	call SwapTurn
	call TossCoinsUntilTails
	ldh [hTempPlayAreaLocation_ffa1], a

	; cap num of energies to discard to 13
	cp 14
	jr c, .got_num
	ld a, 13
.got_num
	ld c, a
	ld hl, hTempList + 1
	ld de, wDuelTempList
	ld a, c
	or a
	jr z, .done

	; just run through list and choose energies sequentially
.loop_list
	ld a, [de]
	cp $ff
	jr z, .done
	inc de
	ld [hli], a
	dec c
	jr nz, .loop_list
.done
	ld [hl], $ff ; terminating byte
	ret

DryUpProcessArenaEffects:
	ldh a, [hTemp_ffa0] ; target chosen
	or a
	ret nz ; is in bench
	; was there any energy cards chosen?
	ldh a, [hTempList + 1]
	cp $ff
	jr z, .none_chosen
	; at least one was chosen
	call PreparePlayAreaAttackAgainstArena
	ret c
.none_chosen
	ld a, ATK_ANIM_DRY_UP
	ld [wLoadedAttackAnimation], a
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	call GetNonTurnDuelistVariable
	ld [hl], LAST_TURN_EFFECT_DRY_UP
	ret

DiscardDryUpEnergies:
	ldh a, [hTempList + 1]
	cp $ff
	jr z, .none_chosen
	call SwapTurn
	ldh a, [hTemp_ffa0]
	ld e, a
	call HandlePlayAreaCardNoDamageOrEffect
	jr c, .done ; unaffected

	; start discarding chosen energies
	ld hl, hTempList + 1
.loop_discard
	ld a, [hli]
	cp $ff
	jr z, .show_changes
	call PutCardInDiscardPile
	jr .loop_discard

.none_chosen
	call SwapTurn
.show_changes
	ldh a, [hTemp_ffa0]
	call DrawPlayAreaScreenToShowChanges
.done
	call SwapTurn
	ret

; flips coins until tails
; outputs number of heads in a
TossCoinsUntilTails:
	ld c, 0 ; num heads
.loop_coin_toss
	push bc
	ldtx de, DryUpCheckText
	xor a
	call Serial_TossCoinATimes
	pop bc
	ld a, c
	ret nc ; tails
	inc c ; increment num of tails
	jr .loop_coin_toss

PlayMirrorMoveTransDamageAnimation:
	ld a, ATK_ANIM_TRANS_DAMAGE
	ld [wLoadedAttackAnimation], a
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_CHANGE_WEAK
	get_turn_duelist_var
	ld e, a
	ld d, 0
	jp ApplyTransDamageAttackDamage

ApplyMirrorMoveTransDamageAttackDamage:
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_CHANGE_WEAK
	get_turn_duelist_var
	ld e, a
	ld d, 0
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	call SubtractHP
	call PrintKnockedOutIfHLZero
	ret
