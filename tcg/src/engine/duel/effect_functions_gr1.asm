; Effects of the cards from the second game, from its engine/duel/effect_functions1.asm.
; What both games have in common is in effect_functions.asm.

Paralysis50PercentOrNoEffect:
	ldtx de, ParalysisInflictionCheckText
	call TossCoin
	jp c, ParalysisEffect
	jp SetNoEffectFromStatus

Confusion50PercentOrNoEffect:
	ldtx de, ConfusionInflictionCheckText
	call TossCoin
	jp c, ConfusionEffect
	jp SetNoEffectFromStatus

Sleep50PercentOrNoEffect:
	ldtx de, SleepInflictionCheckText
	call TossCoin
	jp c, SleepEffect
	jp SetNoEffectFromStatus

SetIsDamageToSelf:
	ld a, TRUE
	ld [wIsDamageToSelf], a
	ret

UnsetIsDamageToSelf:
	xor a
	ld [wIsDamageToSelf], a
	ret

; sets wPkmnPowerAlreadyShown to TRUE
; still not sure what wPkmnPowerAlreadyShown is, might have something to do
; with syncing with the Link Opponent in specific effect commands
Func_6808d:
	ld a, TRUE
	ld [wPkmnPowerAlreadyShown], a
	or a
	ret

; handles effects which make it so that a specific attack next turn
; has boosted attack (either double or triple damage)
; always assumes that the second attack is the one being boosted
; input:
; - a = SUBSTATUS1_NEXT_TURN_DOUBLE_DAMAGE or SUBSTATUS1_NEXT_TURN_TRIPLE_DAMAGE
SetAttackDoubleOrTripleDamageNextTurn:
	call ApplySubstatus1ToAttackingCardAndSetCountdown
	; load card's data to copy attack's name
	ld hl, wTempCardID_ccc2
	ld e, [hl]
	inc hl
	ld d, [hl]
	call LoadCardDataToBuffer2_FromCardID
	ld hl, wLoadedCard2Atk2Name
	ld e, [hl]
	inc hl
	ld d, [hl]
	; store attack name's ID in duelist variable
	ld a, DUELVARS_ATTACK_NAME
	get_turn_duelist_var
	ld [hl], e
	inc hl
	ld [hl], d
	ret

SetDefiniteDamageAndSetUnaffectedByWR:
	call SetDefiniteDamage
	ld hl, wDamage + 1
	set UNAFFECTED_BY_WEAKNESS_RESISTANCE_F, [hl]
	ret

CreateNonTurnDuelistArenaEnergyCardList:
	call SwapTurn
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	call SwapTurn
	ret

; lists all Fire energies on card in [hTempPlayAreaLocation_ff9d]
; considers Energy Burn and Rainbow energies
; returns list sorted by ID in wDuelTempList,
; and carry set if list is empty
GetListOfFireEnergiesFromPlayAreaCard:
	; first check if energy donor has Energy Burn
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	cp16 CHARIZARD
	jr z, .has_energy_burn
	cp16 CHARIZARD_ALT_LV76
	jr z, .has_energy_burn
.no_energy_burn
	ldh a, [hTempPlayAreaLocation_ff9d]
	add CARD_LOCATION_ARENA
	ld [wPlayAreaListTotal], a
	ld a, TYPE_ENERGY_FIRE
	jr CreateListOfEnergyAttachedToPlayAreaCard
.has_energy_burn
	; can it use its Pkmn Power?
	ldh a, [hTempPlayAreaLocation_ff9d]
	call CheckIsIncapableOfUsingPkmnPower
	jr c, .no_energy_burn
	; has active Energy Burn, can transfer any energy
	ldh a, [hTempPlayAreaLocation_ff9d]
	call CreateArenaOrBenchEnergyCardList
	ret

; creates in wDuelTempList a list of cards that
; are in the Arena of the same type as input a.
; this is called to list Energy cards of a specific type
; that are attached to the Arena Pokemon.
; input:
;	a = TYPE_ENERGY_* constant
; output:
;	a = number of cards in list;
;	wDuelTempList filled with cards, terminated by $ff
;   carry set if no cards in list
CreateListOfEnergyAttachedToArena_GR:
	push af
	ld a, CARD_LOCATION_ARENA
	ld [wPlayAreaListTotal], a
	pop af
;	fallthrough

CreateListOfEnergyAttachedToPlayAreaCard:
	ld b, a
	ld c, 0
	ld de, wDuelTempList
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop
	ld a, [hl]
	push hl
	ld hl, wPlayAreaListTotal
	cp [hl]
	pop hl
	jr nz, .next
	push de
	ld a, l
	call GetCardIDFromDeckIndex
	cp16 RAINBOW_ENERGY
	jr nz, .not_rainbow
	pop de
	jr .add_card
.not_rainbow
	call GetCardType
	pop de
	cp b
	jr nz, .next
.add_card
	ld a, l
	ld [de], a
	inc de
	inc c
.next
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop

	ld a, $ff
	ld [de], a
	ld a, c
	push af
	call SortCardsInDuelTempListByID
	pop af
	or a
	ret nz

	; has no cards
	scf
	ret

; creates a list of all basic cards attached to a given
; play area Pokémon, if none are found then carry set is returned
; input:
; - b = PLAY_AREA_* constant
; output:
; - wDuelTempList = list of cards found
; - carry set if list is empty
CreateListOfBasicEnergyCardsAttachedToPlayAreaCard:
	ld a, b
	or CARD_LOCATION_PLAY_AREA
	ld c, a
	ld de, wDuelTempList
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop
	ld a, [hl]
	cp c
	jr nz, .next_card
	ld a, l
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wLoadedCard1Type]
	bit TYPE_ENERGY_F, a
	jr z, .next_card ; is not energy
	cp TYPE_ENERGY_DOUBLE_COLORLESS
	jr nc, .next_card ; is not basic
	; is basic energy card
	ld a, l
	ld [de], a
	inc de
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop
	ld a, $ff ; terminating byte
	ld [de], a

	; any card in list?
	ld a, [wDuelTempList + 0]
	cp $ff
	jr z, .empty
	or a
	ret
.empty
	scf
	ret

; called by attack effects that can target any card in the Play Area
; and the target chosen is the Arena card
; in this case, the residual flag needs to be reset and No Damage/Effect
; substatus needs to be handled
; return carry and zero damage output if Arena card is unaffected by attack
PreparePlayAreaAttackAgainstArena:
	ld hl, wLoadedAttackCategory
	res RESIDUAL_F, [hl]
	call SwapTurn
	call HandleNoDamageOrEffectSubstatus
	call SwapTurn
	ret nc ; unaffected
	xor a
	call SetDefiniteDamage
	scf
	ret

; adds damage given in register a to current damage
; if duelist gets heads
AddDamageIfHeads:
	ld l, a
	ld h, $00
	push hl
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsPlusDamageText
	call TossCoin
	pop hl
	ret nc ; return if tails
	ld a, l
	call AddToDamage
	ret

CreatePokemonCardListFromDiscardPile:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_DISCARD_PILE
	get_turn_duelist_var
	ld b, a
	add DUELVARS_DECK_CARDS
	ld l, a
	ld de, wDuelTempList
	inc b
	jr .next_card
.loop_discard_pile
	ld a, [hl]
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	jr nc, .next_card
	; is Pkmn, add card to list
	ld a, [hl]
	ld [de], a
	inc de
.next_card
	dec l
	dec b
	jr nz, .loop_discard_pile
	ld a, $ff ; terminating byte
	ld [de], a

	; check if got any cards in list
	ld a, [wDuelTempList]
	cp $ff
	jr z, .no_cards
	or a
	ret
.no_cards
	ldtx hl, NoPokemonInDiscardPileText
	scf
	ret

; makes a list in wDuelTempList with the deck indices
; of Basic Pokémon cards found in Turn Duelist's Discard Pile.
; returns carry set if no such cards found, or if
CreateBasicPkmnCardListFromDiscardPile:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_DISCARD_PILE
	get_turn_duelist_var
	ld b, a
	add DUELVARS_DECK_CARDS
	ld l, a
	ld de, wDuelTempList
	inc b
	jr .next_card
.loop_discard_pile
	ld a, [hl]
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	jr nc, .next_card
	ld a, [wLoadedCard2Stage]
	or a
	jr nz, .next_card
	; Basic Pkmn card, add it to wDuelTempList
	ld a, [hl]
	ld [de], a
	inc de
.next_card
	dec l
	dec b
	jr nz, .loop_discard_pile
	ld a, $ff ; terminating byte
	ld [de], a

	ld a, [wDuelTempList]
	cp $ff
	jr z, .empty_list
	or a
	ret
.empty_list
	ldtx hl, NoBasicPokemonInDiscardPileText
	scf
	ret

; return carry if non-turn duelist does
; not have benched Pokémon
CheckNonTurnDuelistHasBench:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	ldtx hl, EffectNoBenchedPokemonText
	cp 2
	ret

; return carry if turn duelist does
; not have benched Pokémon
CheckIfTurnDuelistHasBench:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ldtx hl, EffectNoBenchedPokemonText
	cp 2
	ret

; returns carry if Pokémon in Play Area location
; in [hTempPlayAreaLocation_ff9d] already used its
; Pkmn Power this turn or if it's otherwise incapable
; of using it
; input:
; - [hTempPlayAreaLocation_ff9d] = PLAY_AREA_* location
; output:
; - hl = text ID of reason why it cannot use it
CheckIfCanUsePkmnPowerThisTurn:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	and USED_PKMN_POWER_THIS_TURN
	jr nz, .already_used
	ldh a, [hTempPlayAreaLocation_ff9d]
	call CheckIsIncapableOfUsingPkmnPower
	ret
.already_used
	ldtx hl, OnlyOncePerTurnText
	scf
	ret

SetUsedPkmnPowerThisTurnFlag:
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	set USED_PKMN_POWER_THIS_TURN_F, [hl]
	ret

; input:
; - a = SUBSTATUS1_* constant
ApplySubstatus1ToAttackingCardAndSetCountdown:
	call ApplySubstatus1ToAttackingCard

	; set turn countdown to %01
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	get_turn_duelist_var
	set SUBSTATUS3_TURN_COUNTDOWN_LO_F, [hl]
	res SUBSTATUS3_TURN_COUNTDOWN_HI_F, [hl]
	ret

; check if turn-holder's arena card
; is affected by substatus given in a
; if yes, then it cannot use this attack
; input:
; - a = SUBSTATUS1_* constant
CheckIfHasSubstatusThatPreventsUsingAttack:
	ld e, a
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS1
	get_turn_duelist_var
	cp e
	jr z, .cannot_use
	or a
	ret
.cannot_use
	ldtx hl, CannotUseThisTurnText
	scf
	ret

; returns carry if Defending Pokemon has no attacks
CheckIfDefendingCardHasAnyAttacks:
	call SwapTurn
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Atk1Category]
	cp POKEMON_POWER
	jr nz, .has_attack
	ld hl, wLoadedCard2Atk2Name
	ld a, [hli]
	or [hl]
	jr nz, .has_attack
; has no attack
	call SwapTurn
	ldtx hl, NoAttacksMayBeChosenText
	scf
	ret
.has_attack
	call SwapTurn
	or a
	ret

; overwrites HP and Stage data of the card that was
; devolved in the Play Area to the values of new card.
; if the damage exceeds HP of pre-evolution,
; then HP is set to zero.
; input:
;	a = card index of pre-evolved card
UpdateDevolvedCardHPAndStage_GR:
	push bc
	push de
	push af
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld e, a
	call GetCardDamageAndMaxHP
	ld b, a ; store damage

	; set this card index to duelist's Play Area
	ld a, e
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	pop af
	ld [hl], a

	; set this card location to Play Area
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [hl]
	ld l, a ; card location
	ldh a, [hTempPlayAreaLocation_ff9d]
	or CARD_LOCATION_PLAY_AREA
	ld [hl], a

	ld a, e
	add DUELVARS_ARENA_CARD_HP
	ld l, a
	ld a, [wLoadedCard2HP]
	sub b ; subtract damage from new HP
	jr nc, .got_hp
	; damage exceeds HP
	xor a ; 0 HP
.got_hp
	ld [hl], a
	ld a, e
; overwrite card stage
	add DUELVARS_ARENA_CARD_STAGE
	ld l, a
	ld a, [wLoadedCard2Stage]
	ld [hl], a
	pop de
	pop bc
	ret

; handles the selection of a Bench Pokémon
; due to an effect that forces a switch
; if no Bench, output $ff
; output:
; - [hTempPlayAreaLocation_ff9d]: selected PLAY_AREA_* value
HandleMandatorySwitchSelection:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	cp 2
	jr nc, .has_bench
; no Bench
	ld a, $ff
	ldh [hTempPlayAreaLocation_ff9d], a
	ret
.has_bench
	ld a, DUELVARS_DUELIST_TYPE
	call GetNonTurnDuelistVariable
	cp DUELIST_TYPE_LINK_OPP
	jr z, .link_opp
	cp DUELIST_TYPE_PLAYER
	jr z, .player

; ai
	call SwapTurn
	call AIDoAction_ForcedSwitch
	call SwapTurn
	ld a, [wPlayerAttackingAttackIndex]
	ld e, a
	ld a, [wPlayerAttackingCardIndex]
	ld d, a
	ld hl, wPlayerAttackingCardID
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call CopyAttackDataAndDamage_FromCardID
	call UpdateTempDuelistCardIDsAndClearTwoTurnDuelVars
	ret

.player
	ldtx hl, SelectBenchedPokemonToSwitchWithActiveText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	call HasAlivePokemonInBench
.select_pkmn
	call OpenPlayAreaScreenForSelection
	jr c, .select_pkmn ; mandatory
	call SwapTurn
	ret

.link_opp
	ld a, OPPACTION_FORCE_SWITCH_ACTIVE
	call SetOppAction_SerialSendDuelData
.loop_wait_link_opp_decision
	call SerialRecvByte
	jr nc, .got_link_opp_decision
	halt
	nop
	jr .loop_wait_link_opp_decision
.got_link_opp_decision
	ldh [hTempPlayAreaLocation_ff9d], a
	ret

; returns in a the card index of energy card
; attached to Defending Pokemon
; that is to be discarded by the AI for an effect.
; outputs -1 is none was found.
; output:
;	a = deck index of attached energy card chosen
_AIPickEnergyCardToDiscardFromDefendingPokemon:
	call SwapTurn
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies

	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	jr nc, .has_energy
	; no energy, return
	ld a, -1
	jr .done

.has_energy
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer1_FromDeckIndex
	ld e, COLORLESS
	ld a, [wAttachedEnergies + COLORLESS]
	or a
	jr nz, .pick_color ; has colorless attached?

	; no colorless energy attached.
	; if it's colorless Pokemon, just
	; pick any energy card at random...
	ld a, [wLoadedCard1Type]
	cp COLORLESS
	jr nc, .choose_random

	; ...if not, check if it has its
	; own color energy attached.
	; if it doesn't, pick at random.
	ld e, a
	ld d, $00
	ld hl, wAttachedEnergies
	add hl, de
	ld a, [hl]
	or a
	jr z, .choose_random

.pick_color
; pick attached card with same color as e
	ld hl, wDuelTempList
.loop_energy
	ld a, [hli]
	cp $ff
	jr z, .choose_random
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	and TYPE_PKMN
	cp e
	jr nz, .loop_energy
	dec hl

.done_chosen
	ld a, [hl]
.done
	call SwapTurn
	ret
.choose_random
	call CountCardsInDuelTempList
	ld hl, wDuelTempList
	call ShuffleCards
	jr .done_chosen

; handles AI logic to pick attack for Amnesia
AIPickAttackForAmnesia_GR:
; load Defending Pokemon attacks
	call SwapTurn
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	call HandleEnergyBurn
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	ld d, a
	call LoadCardDataToBuffer2_FromDeckIndex
; if has no attack 1 name, return
	ld hl, wLoadedCard2Atk1Name
	ld a, [hli]
	or [hl]
	jr z, .chosen

; if Defending Pokemon has enough energy for second attack, choose it
	ld e, SECOND_ATTACK
	call CheckIfEnoughEnergiesForGivenAttack
	jr nc, .chosen
; otherwise if first attack isn't a Pkmn Power, choose it instead.
	ld e, FIRST_ATTACK_OR_PKMN_POWER
	ld a, [wLoadedCard2Atk1Category]
	cp POKEMON_POWER
	jr nz, .chosen
; if it is a Pkmn Power, choose second attack.
	ld e, SECOND_ATTACK
.chosen
	ld a, e
	ldh [hTemp_ffa0], a
	call SwapTurn
	ret

; same as HandlePlayerSelectOppBenchPkmn but
; includes all Play Area cards
HandlePlayerSelectOppPlayAreaPkmn:
	ldtx hl, ChoosePokemonToGiveDamageText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	call HasAlivePokemonInPlayArea
.select_pkmn
	call OpenPlayAreaScreenForSelection
	jr c, .select_pkmn
	call SwapTurn
	ldh [hTemp_ffa0], a
	ret

; attempts to find a suitable Play Area target for an attack on player's side
; if Arena card is unaffected by attacks, attempt to target Bench
; if Aurora Veil is active, target Arena card instead
; else, just find card with lowest remaining HP in whole Play Area
; outputs selection (PLAY_AREA_*) in a
AIFindTargetForPlayAreaAttack:
	; if Arena card is unaffected, check Bench instead
	call SwapTurn
	call HandleNoDamageOrEffectSubstatus
	jr c, .arena_card_unaffected
	; try checking if can damage Bench
	ld a, PLAY_AREA_BENCH_1
	ldh [hTempPlayAreaLocation_ff9d], a
	call CheckArticunoAuroraVeil
	jr c, .target_arena
	; find Play Area target with lowest remaining HP
	xor a
	ld [wNoDamageOrEffect], a
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld c, a
	lb de, PLAY_AREA_ARENA, 255
	ld b, PLAY_AREA_ARENA
	ld a, DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
.loop_play_area
	ld a, e
	cp [hl]
	jr c, .next_play_area
	ld e, [hl]
	ld d, b
.next_play_area
	inc hl
	inc b
	dec c
	jr nz, .loop_play_area
	ld a, d ; Play Area card with lowest remaining HP
	call SwapTurn
	ret

.arena_card_unaffected
	xor a
	ld [wNoDamageOrEffect], a
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	cp 2
	jr c, .target_arena
	; find Bench card with lowest remaining HP
	call SwapTurn
	jp AIFindTargetForBenchAttack

.target_arena
	; output PLAY_AREA_ARENA
	call SwapTurn
	xor a
	ld [wNoDamageOrEffect], a
	ret

; returns carry if no Grass Energy (or Rainbow energy)
; found in turn duelist's Play Area
CheckIfGrassEnergyInPlayArea:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ldh a, [hTempPlayAreaLocation_ff9d]
	call CheckIsIncapableOfUsingPkmnPower
	ret c ; cannot use Pkmn Power

; search in Play Area for at least 1 Grass Energy type
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop_deck
	ld a, [hl]
	and CARD_LOCATION_PLAY_AREA
	jr z, .next
	push hl
	ld a, l
	call GetCardIDFromDeckIndex
	pop hl
	cp16 GRASS_ENERGY
	jr z, .found
	cp16 RAINBOW_ENERGY
	jr z, .found
.next
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_deck

; none found
	ldtx hl, NoGrassEnergyText
	scf
	ret

.found
	or a
	ret

PrintProcedureForEnergyTrans:
	ldtx hl, ProcedureForEnergyTransferText
	call DrawWholeScreenTextBox
	or a
	ret

EnergyTransEffect:
	ld a, DUELVARS_DUELIST_TYPE
	get_turn_duelist_var
	cp DUELIST_TYPE_PLAYER
	jr z, .player
; not player
	call SetupPlayAreaScreen
	call PrintPlayAreaCardList_EnableLCD
	ret

.player
	xor a
	ldh [hCurSelectionItem], a
	call SetupPlayAreaScreen

.draw_play_area
	call PrintPlayAreaCardList_EnableLCD
	push af
	ldh a, [hCurSelectionItem]
	ld hl, PlayAreaSelectionMenuParameters
	call InitializeMenuParameters
	pop af
	ld [wNumMenuItems], a

; handle the action of taking a Grass Energy card
.loop_input_take
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input_take
	cp MENU_CANCEL ; b press?
	ret z

; a press
	ldh [hTempPlayAreaLocation_ffa1], a
	ldh [hCurSelectionItem], a
	call CheckIfCardHasGrassOrRainbowEnergyAttached
	jr c, .play_sfx ; no Grass attached

	ldh [hAIEnergyTransEnergyCard], a
	ldh a, [hAIEnergyTransEnergyCard] ; useless
	; temporarily take card away to draw Play Area
	call AddCardToHand
	call PrintPlayAreaCardList_EnableLCD
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld e, a
	ldh a, [hAIEnergyTransEnergyCard]
	; give card back
	call PutHandCardInPlayArea

	; draw Grass/Rainbow symbol near cursor
	ldh a, [hAIEnergyTransEnergyCard]
	ld b, SYM_GRASS
	call GetCardIDFromDeckIndex
	cp16 GRASS_ENERGY
	jr z, .got_symbol
	ld b, SYM_RAINBOW
.got_symbol
	ldh a, [hTempPlayAreaLocation_ffa1]
	call DrawSymbolOnPlayAreaCursor

; handle the action of placing a Grass Energy card
.loop_input_put
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input_put
	cp MENU_CANCEL ; b press?
	jr z, .remove_symbol

; a press
	ldh [hCurSelectionItem], a
	ldh [hAIEnergyTransPlayAreaLocation], a
	ld a, OPPACTION_6B15
	call SetOppAction_SerialSendDuelData
	ldh a, [hAIEnergyTransPlayAreaLocation]
	ld e, a
	ldh a, [hAIEnergyTransEnergyCard]
	; give card being held to this Pokemon
	call AddCardToHand
	call PutHandCardInPlayArea

.remove_symbol
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld b, SYM_SPACE
	call DrawSymbolOnPlayAreaCursor
	call EraseCursor
	jr .draw_play_area

.play_sfx
	call PlaySFX_InvalidChoice
	jr .loop_input_take

EnergyTransAITransfer:
	ldh a, [hAIEnergyTransPlayAreaLocation]
	ld e, a
	ldh a, [hAIEnergyTransEnergyCard]
	call AddCardToHand
	call PutHandCardInPlayArea
	call PrintPlayAreaCardList_EnableLCD
	ret

; returns carry if no Grass/Rainbow Energy cards
; attached to card in Play Area location of a.
; input:
;	a = PLAY_AREA_* of location to check
CheckIfCardHasGrassOrRainbowEnergyAttached:
	or CARD_LOCATION_PLAY_AREA
	ld e, a

	ld bc, RAINBOW_ENERGY
	call .CheckIfHasEnergy
	ret nc ; has Rainbow energy

	ld bc, GRASS_ENERGY
.CheckIfHasEnergy:
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop
	ld a, [hl]
	cp e
	jr nz, .next
	push de
	push hl
	ld a, l
	call GetCardIDFromDeckIndex
	cp16 bc
	pop hl
	pop de
	jr z, .no_carry
.next
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop
	scf
	ret
.no_carry
	ld a, l
	or a
	ret

VenusaurAltEnergyTrans_CheckPlayArea:
	jp CheckIfGrassEnergyInPlayArea

VenusaurAltEnergyTrans_PrintProcedure:
	jp PrintProcedureForEnergyTrans

VenusaurAltEnergyTrans_TransferEffect:
	jp EnergyTransEffect

VenusaurAltEnergyTrans_AIEffect:
	jr EnergyTransAITransfer

; applies the damage bonus for attacks that get bonus
; from extra Water/Rainbow energy cards.
; this bonus is always 10 more damage for each extra Water energy
; and is always capped at a maximum of 20 damage.
; input:
;	b = number of Water energy cards needed for paying Energy Cost
;	c = number of colorless energy cards needed for paying Energy Cost
ApplyExtraWaterEnergy10DamageBonus:
	call CalculateExtraWaterEnergiesForDamageBonus
	call ApplyCalculatedWaterEnergyBonusToDamage
	ret

; same as ApplyExtraWaterEnergy10DamageBonus but does 20 more damage
; for each extra Water energy instead of 10
; input:
;	b = number of Water energy cards needed for paying Energy Cost
;	c = number of colorless energy cards needed for paying Energy Cost
ApplyExtraWaterEnergy20DamageBonus:
	call CalculateExtraWaterEnergiesForDamageBonus
	add a ; *2
	call ApplyCalculatedWaterEnergyBonusToDamage
	ret

; input:
;	b = number of Water energy cards needed for paying Energy Cost
;	c = number of colorless energy cards needed for paying Energy Cost
; output:
;	a = how many Water/Rainbow energies to apply to the bonus damage
CalculateExtraWaterEnergiesForDamageBonus:
	ld a, [wMetronomeEnergyCost]
	or a
	jr z, .not_metronome
	ld c, a ; amount of colorless needed for Metronome
	ld b, 0 ; no Water energy needed for Metronome

.not_metronome
	push bc
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld e, a
	call GetPlayAreaCardAttachedEnergies
	ld a, [wAttachedEnergies + RAINBOW]
	ld hl, wAttachedEnergies + WATER
	add [hl]
	ld e, a
	ld a, [wTotalAttachedEnergies]
	sub e
	ld d, a
	pop bc
	; e = number of Water/Rainbow energies
	; d = number of all other energies

	; check if non-Water/Rainbow energies
	; satisfies colorless requirements
	ld a, d
	sub c
	jr nc, .got_extra_energies
	; it doesn't, so some Water/Rainbow energies
	; are subtracted from e
	add e
	ld e, a
.got_extra_energies
	ld a, e
	sub b
	jr c, .no_bonus
; a holds number of water energy not payed for energy cost
	cp 3
	jr c, .less_than_3
	ld a, 2 ; cap this to 2 for bonus effect
.less_than_3
	ret
.no_bonus
	xor a
	ret

; input:
;	a = how many Water/Rainbow energies to apply to the bonus damage
ApplyCalculatedWaterEnergyBonusToDamage:
	call ATimes10
	call AddToDamage
	ld a, [wDamage]
	ld [wAIMinDamage], a
	ld [wAIMaxDamage], a
	ret

BlastoiseHydroPumpEffect:
	lb bc, 3, 0
	jp ApplyExtraWaterEnergy10DamageBonus

BlastoiseAltRainDanceEffect:
	scf
	ret

BlastoiseAltHydroPumpEffect:
	jr BlastoiseHydroPumpEffect

ApplyAmnesiaToAttack_GotSubstatus:
	call ApplySubstatus2ToDefendingCard
	ld a, [wNoDamageOrEffect]
	or a
	ret nz ; no effect

; set selected attack as disabled
	ld a, DUELVARS_ARENA_CARD_DISABLED_ATTACK_INDEX
	call GetNonTurnDuelistVariable
	ldh a, [hTemp_ffa0]
	ld [hl], a

	ld l, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	ld [hl], LAST_TURN_EFFECT_AMNESIA

	call IsPlayerTurn
	ret c ; return if Player

; the rest of the routine if for Opponent
; to announce which attack was used for Amnesia.
	ld a, ATK_ANIM_AMNESIA
	ld [wLoadedAttackAnimation], a
	call SwapTurn
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	ld d, a
	ldh a, [hTemp_ffa0]
	ld e, a
	call GetAttackName
	call LoadTxRam2
	ldtx hl, DisabledNextTurnText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	ret

; returns carry if Arena card has no Fire/Rainbow Energy cards
CheckIfArenaCardHasFireOrRainbowEnergy:
	ld e, PLAY_AREA_ARENA
	call GetNumberOfAttachedFireAndRainbowEnergy
	cp 1
	ret

; returns number of Fire/Rainbow cards attached to Play Area card
; input:
; - e = location to check, i.e. PLAY_AREA_*
; output:
; - a = number of Fire + Rainbow energies
GetNumberOfAttachedFireAndRainbowEnergy:
	call GetPlayAreaCardAttachedEnergies
	ld a, [wAttachedEnergies + FIRE]
	ld hl, wAttachedEnergies + RAINBOW
	add [hl]
	ldtx hl, NotEnoughFireEnergyText
	ret

; return carry if has less than 2 Fire Energy cards
CheckIfArenaCardHasAtLeast2FireOrRainbowEnergyCards:
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	call CountCardsInDuelTempList
	ldtx hl, NotEnoughEnergyCardsText
	cp 2
	ret

HandlePlayerSelect2CardsInDuelTempList:
	ldtx hl, ChooseAndDiscard2EnergyCardsText
	call DrawWideTextBox_WaitForInput

	xor a
	ldh [hCurSelectionItem], a
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	xor a ; PLAY_AREA_ARENA
	call DisplayEnergyDiscardMenu

	ld a, 2
	ld [wAttachedEnergyMenuDenominator], a
.loop_input
	call HandleAttachedEnergyMenuInput
	ret c
	call GetNextPositionInTempList
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	ld hl, wAttachedEnergyMenuNumerator
	inc [hl]
	ldh a, [hCurSelectionItem]
	cp 2
	jr nc, .done
	ldh a, [hTempCardIndex_ff98]
	call RemoveCardFromDuelTempList
	call UpdateAttachedEnergyMenu
	jr .loop_input
.done
	or a
	ret

AISelect2EnergyCardsAttachedToArena:
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	ld hl, wDuelTempList
	ld a, [hli]
	ldh [hTempList], a
	ld a, [hl]
	ldh [hTempList + 1], a
	ret

; discards first 2 cards in hTempList
Discard2CardsFromTempList:
	ld hl, hTempList
	ld a, [hli]
	call PutCardInDiscardPile
	ld a, [hli]
	call PutCardInDiscardPile
	ret

CharizardAltEnergyBurnEffect:
	scf
	ret

CharizardAltFireSpin_CheckEnergy:
	jp CheckIfArenaCardHasAtLeast2FireOrRainbowEnergyCards

CharizardAltFireSpin_PlayerSelectEffect:
	jr HandlePlayerSelect2CardsInDuelTempList

CharizardAltFireSpin_DiscardEffect:
	jr Discard2CardsFromTempList

CharizardAltFireSpin_AISelectEffect:
	jr AISelect2EnergyCardsAttachedToArena

MankeyPeek_SelectEffect:
; set Pkmn Power used flag
	call SetUsedPkmnPowerThisTurnFlag

	ld a, DUELVARS_DUELIST_TYPE
	get_turn_duelist_var
	cp DUELIST_TYPE_LINK_OPP
	jr z, .link_opp
	and DUELIST_TYPE_AI_OPP
	jr nz, .ai_opp

; player
	call FinishQueuedAnimations
	call HandlePeekSelection
	ldh [hAIPkmnPowerEffectParam], a
	call SerialSend8Bytes
	ret

.link_opp
	call SerialRecv8Bytes
	ldh [hAIPkmnPowerEffectParam], a

.ai_opp
	ldh a, [hAIPkmnPowerEffectParam]
	bit AI_PEEK_TARGET_HAND_F, a
	jr z, .prize_or_deck
	and (~AI_PEEK_TARGET_HAND & $ff) ; unset bit to get deck index
; if masked value is higher than $40, then it means
; that AI chose to look at Player's deck.
; all deck indices will be smaller than $40.
	cp $40
	jr c, .hand
	ldh a, [hAIPkmnPowerEffectParam]
	jr .prize_or_deck

.hand
; AI chose to look at random card in hand,
; so display it to the Player on screen.
	call SwapTurn
	ldtx hl, PeekWasUsedToLookInYourHandText
	call DisplayCardDetailScreen
	call SwapTurn
	ret

.prize_or_deck
; AI chose either a prize card or Player's top deck card,
; so show Play Area and draw cursor appropriately.
	call FinishQueuedAnimations
	call SwapTurn
	ldh a, [hAIPkmnPowerEffectParam]
	xor $80
	call DrawAIPeekScreen
	call SwapTurn
	ldtx hl, CardPeekWasUsedOnText
	call DrawWideTextBox_WaitForInput
	ret

FlyingPikachuFlyAIEffect:
	ld a, 30
	lb de, 0, 30
	call SetExpectedAIDamage
	ret

FlyingPikachuFlySuccess50PercentEffect:
	ldtx de, AttackSuccessCheckText
	call TossCoin
	jr c, .heads
; tails
	xor a
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage
	call SetWasUnsuccessful
	ret
.heads
	ld a, ATK_ANIM_AGILITY_PROTECT
	ld [wLoadedAttackAnimation], a
	ld a, SUBSTATUS1_FLY
	call ApplySubstatus1ToAttackingCard
	ret

FlyingPikachuAltThundershockEffect:
	call Paralysis50PercentEffect
	ret

FlyingPikachuAltFly_AIEffect:
	jr FlyingPikachuFlyAIEffect

FlyingPikachuAltFly_Success50PercentEffect:
	jr FlyingPikachuFlySuccess50PercentEffect

AIPickEnergyCardToDiscardFromDefendingPokemon_GR:
	call _AIPickEnergyCardToDiscardFromDefendingPokemon
	ldh [hTemp_ffa0], a
	ret

; handles player selection for attacks that discard
; an energy card attached to the defending card
; outputs selection in [hTemp_ffa0]
; if defending Pokémon has no energy, then output -1 instead
HandleDiscardEnergyFromDefendingCardPlayerSelection:
	call SwapTurn
	; nothing to select if Arena card has no energy
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	jr c, .no_energies

	; prompt player to select energy
	ldtx hl, ChooseEnergyCardFromOppActiveToDiscardText
	call DrawWideTextBox_WaitForInput

	; handle selection
	xor a ; PLAY_AREA_ARENA
	call DisplayEnergyDiscardMenu
.loop
	call HandleAttachedEnergyMenuInput
	jr c, .loop
	call SwapTurn
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a
	ret

.no_energies
	call SwapTurn
	ld a, -1
	ldh [hTemp_ffa0], a
	ret

; discards an energy due to an attack's effect
; selection is expected to be in [hTemp_ffa0]
DiscardEnergyEffect:
	; check if energy card was chosen to discard
	ldh a, [hTemp_ffa0]
	cp -1
	ret z ; return if none selected

	call HandleNoDamageOrEffect
	ret c ; return if attack had no effect

	; discard Defending card's energy
	call SwapTurn
	ldh a, [hTemp_ffa0]
	call PutCardInDiscardPile
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	get_turn_duelist_var
	ld [hl], LAST_TURN_EFFECT_DISCARD_ENERGY
	call SwapTurn
	ret

; handles Metronome selection, and validates
; whether it can use the selected attack.
; if unsuccessful, returns carry.
; input:
;	a = amount of colorless energy needed for Metronome
HandlePlayerMetronomeEffect_GR:
	ld [wMetronomeEnergyCost], a
	ldtx hl, ChooseOppAttackForMetronomeText
	call DrawWideTextBox_WaitForInput
.select_attack
	call HandleDefendingPokemonAttackSelection
	jr c, .select_attack

; store this attack as selected attack to use
	ld hl, wMetronomeSelectedAttack
	ld [hl], d
	inc hl
	ld [hl], e

; compare selected attack's name with
; the attack that is loaded, which is Metronome.
; if equal, then cannot select it.
; (i.e. cannot use Metronome with Metronome.)
	ld hl, wLoadedAttackName
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl
	call SwapTurn
	call CopyAttackDataAndDamage_FromDeckIndex
	call SwapTurn
	pop de
	ld hl, wLoadedAttackName
	ld a, e
	cp [hl]
	jr nz, .try_use
	inc hl
	ld a, d
	cp [hl]
	jr nz, .try_use
	; cannot select Metronome
	ldtx hl, UnableToSelectText
	call DrawWideTextBox_WaitForInput
	jr .select_attack

.try_use
; run the attack checks to determine
; whether it can be used.
	ld a, EFFECTCMDTYPE_INITIAL_EFFECT_1
	call TryExecuteEffectCommandFunction
	jr nc, .initial_effect_2
	; some requirement is not met
	call DrawWideTextBox_WaitForInput
	ld a, TRUE
	ld [wMetronomeAttackCannotBeUsed], a
	call .UseAttack
	scf
	ret

.initial_effect_2
; run initial effect 2 where player selection
; happens for some attacks
	ld a, EFFECTCMDTYPE_INITIAL_EFFECT_2
	call TryExecuteEffectCommandFunction
	jr c, .initial_effect_2

.UseAttack:
	call SendAttackDataToLinkOpponent
	ld a, OPPACTION_USE_METRONOME_ATTACK
	call SetOppAction_SerialSendDuelData
	ld hl, wMetronomeSelectedAttack
	ld d, [hl]
	inc hl
	ld e, [hl]
	ld a, [wMetronomeEnergyCost]
	ld c, a
	ld a, [wMetronomeAttackCannotBeUsed]
	call SerialSend8Bytes

	ldh a, [hTempCardIndex_ff9f]
	ld [wPlayerAttackingCardIndex], a
	ld a, [wSelectedAttack]
	ld [wPlayerAttackingAttackIndex], a
	ld a, [wTempCardID_ccc2]
	ld [wPlayerAttackingCardID], a
	ld a, [wTempCardID_ccc2 + 1]
	ld [wPlayerAttackingCardID + 1], a
	or a
	ret

; return carry if Defending card has no weakness
CheckIfDefendingCardHasWeakness:
	call SwapTurn
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer2_FromDeckIndex
	call SwapTurn
	ld a, [wLoadedCard2Weakness]
	or a
	ret nz
	ldtx hl, NoWeaknessText
	scf
	ret

HandleConversion1PlayerSelection:
	ldtx hl, ChooseWeaknessToConversion1Text
	xor a ; PLAY_AREA_ARENA
	call HandleColorChangeScreen
	jr c, HandleConversion1PlayerSelection ; it can't be cancelled
	ldh [hTemp_ffa0], a
	ret

; change Defending card's weakness given in [hTemp_ffa0]
ChangeDefendingCardsWeakness:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z
	call HandleNoDamageOrEffect
	ret c ; is unaffected

; apply changed weakness
	ld a, DUELVARS_ARENA_CARD_CHANGED_WEAKNESS
	call GetNonTurnDuelistVariable
	ldh a, [hTemp_ffa0]
	call TranslateColorToWR
	ld [hl], a
	ld l, DUELVARS_ARENA_CARD_LAST_TURN_CHANGE_WEAK
	ld [hl], a
	ld l, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	ld [hl], LAST_TURN_EFFECT_CHANGE_WEAKNESS

; print text box
	call SwapTurn
	ldtx hl, ChangedTheWeaknessOfPokemonToColorText
	call PrintChangedCardWRText
	call SwapTurn

; apply substatus
	ld a, SUBSTATUS2_CONVERSION2
	call ApplySubstatus2ToDefendingCard
	ret

; return carry if Attacking card has no resistance
CheckIfAttackingCardHasResistance:
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Resistance]
	or a
	ret nz
	ldtx hl, NoResistanceText
	scf
	ret

HandleConversion2PlayerSelection:
	ldtx hl, ChooseResistanceToConversion2Text
	ld a, $80
	call HandleColorChangeScreen
	jr c, HandleConversion2PlayerSelection ; it can't be cancelled
	ldh [hTemp_ffa0], a
	ret

AISelectConversion2Color:
; AI will choose Defending Pokemon's color
; unless it is colorless.
	call SwapTurn
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer1_FromDeckIndex
	call SwapTurn
	ld a, [wLoadedCard1Type]
	cp COLORLESS
	jr z, .is_colorless
	ldh [hTemp_ffa0], a
	ret
.is_colorless
	call SwapTurn
	call AISelectConversionColor
	call SwapTurn
	ret

; change Attacking card's resistance given in [hTemp_ffa0]
ChangeAttackingCardsResistance:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z
; apply changed resistance
	ld a, DUELVARS_ARENA_CARD_CHANGED_RESISTANCE
	get_turn_duelist_var
	ldh a, [hTemp_ffa0]
	call TranslateColorToWR
	ld [hl], a
	ldtx hl, ChangedTheResistanceOfPokemonToColorText

;	fallthrough
PrintChangedCardWRText:
	push hl
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer1_FromDeckIndex
	ldh a, [hTemp_ffa0]
	call LoadCardNameAndInputColor
	pop hl
	call DrawWideTextBox_PrintText
	ret

GatherFire_CheckUse:
	call CheckIfCanUsePkmnPowerThisTurn
	ret

GatherFire_PlayerSelectEffect:
	ldtx hl, ProcedureForGatherFireText
	call DrawWholeScreenTextBox
	call HasAlivePokemonInPlayArea
.loop
	call OpenPlayAreaScreenForSelection
	ret c ; operation cancelled
	; is the same card as Charmander?
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld e, a
	ldh a, [hTemp_ffa0]
	cp e
	jr z, .loop
	; not same Pokémon, transfer energy
	call GetListOfFireEnergiesFromPlayAreaCard
	jr c, .loop ; no cards

	; list was created, select one
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldtx de, ChooseEnergyCardToRemoveText
	call DisplayAttachedEnergyMenu
	call HandleAttachedEnergyMenuInput
	ret c ; operation cancelled

	; store selection
	ldh a, [hTempCardIndex_ff98]
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

GatherFire_TransferEnergyEffect:
	call SetUsedPkmnPowerThisTurnFlag
	ldh a, [hTemp_ffa0]
	ldh [hTempPlayAreaLocation_ff9d], a
	ld e, a
	or a
	jr z, .no_animation
	ld a, ATK_ANIM_PKMN_POWER_1
	ld [wLoadedAttackAnimation], a
.no_animation
	ldh a, [hTempPlayAreaLocation_ffa1]
	call AddCardToHand
	call PutHandCardInPlayArea
	ld a, [wLoadedAttackAnimation]
	call PlayAttackAnimationOverAttackingPokemon
	ret

Fireball_AIEffect:
	ld a, 70
	lb de, 0, 70
	call SetExpectedAIDamage
	ret

Fireball_CheckEnergy:
	call Func_6808d
	call CheckIfArenaCardHasFireOrRainbowEnergy
	ret

Fireball_AISuccess50PercentEffect:
	ldtx de, DamageCheckIfTailsNoDamageText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
	call AIPickFireEnergyCardToDiscard
	ldh [hTempPlayAreaLocation_ffa1], a
	ld a, $01
	ldh [hTemp_ffa0], a
	ret

Fireball_PlayerSuccess50PercentEffect:
	ldtx de, DamageCheckIfTailsNoDamageText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
.select_energy
	call PlayerPickFireEnergyCardToDiscard
	jr c, .select_energy
	ld a, $01
	ldh [hTemp_ffa0], a
	ldh a, [hTempCardIndex_ff98]
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

Fireball_DiscardEffect:
	; if result was heads, discard card
	ldh a, [hTemp_ffa0]
	or a
	jr z, .not_successful
	ldh a, [hTempPlayAreaLocation_ffa1]
	jp PutCardInDiscardPile
.not_successful
	; else set 0 damage and unsuccessful flag
	xor a
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage ; 0 damage
	call SetWasUnsuccessful
	ret

ContinuousFireball_CheckEnergy:
	call Func_6808d
	call CheckIfArenaCardHasFireOrRainbowEnergy
	ret

ContinuousFireball_AIEffect:
	ld e, PLAY_AREA_ARENA
	call GetNumberOfAttachedFireAndRainbowEnergy
	ld l, a
	ld h, 50
	call HtimesL
	ld a, h
	or a
	jr z, .capped
	ld l, 255
.capped
	; sets max damage as (num fire energy) * 50
	ld a, l
	ld [wAIMaxDamage], a
	; sets expected damage as half max amount
	srl a ; /2
	ld [wDamage], a
	; sets min damage as 0
	xor a ; 0
	ld [wAIMinDamage], a
	ret

ContinuousFireball_AIMultiplierEffect:
	ld hl, 50
	call LoadTxRam3
	ld e, PLAY_AREA_ARENA
	call GetNumberOfAttachedFireAndRainbowEnergy
	ld hl, 50
	ldtx de, DamageCheckXDamageTimesHeadsText
	call Serial_TossCoinATimes
	ldh [hTemp_ffa0], a
	or a
	ret z ; no heads

	call CreateListOfFireEnergyAttachedToArena

	; cap number of heads to 14
	ldh a, [hTemp_ffa0]
	cp 15
	jr c, .capped
	ld a, 14
.capped
	ld c, a
	ld hl, wDuelTempList
	ld de, hTempList + 1
.loop_selection
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .loop_selection
	ld a, $ff ; terminating byte
	ld [de], a
	ret

ContinuousFireball_PlayerMultiplierEffect:
	ld hl, 50
	call LoadTxRam3
	ld e, PLAY_AREA_ARENA
	call GetNumberOfAttachedFireAndRainbowEnergy
	ld hl, 50
	ldtx de, DamageCheckXDamageTimesHeadsText
	call Serial_TossCoinATimes
	ldh [hTemp_ffa0], a
	or a
	ret z ; no heads

	; cap number of heads to 14
	cp 16 ; bug, should be 15
	jr c, .capped
	ld a, 14
	ldh [hTemp_ffa0], a
.capped
	; select Fire energies to discard
	; start at hTempList + 1
	ld a, 1
	ldh [hCurSelectionItem], a

	call CreateListOfFireEnergyAttachedToArena
	xor a ; PLAY_AREA_ARENA
	call DisplayEnergyDiscardMenu
	ldh a, [hTemp_ffa0]
	ld [wAttachedEnergyMenuDenominator], a
.loop_selection
	call HandleAttachedEnergyMenuInput
	jr c, .loop_selection ; mandatory selection
	call GetNextPositionInTempList
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	call RemoveCardFromDuelTempList
	ld hl, wAttachedEnergyMenuNumerator
	inc [hl]
	ld a, [wAttachedEnergyMenuDenominator]
	cp [hl]
	ret z ; no more energies to discard
	call UpdateAttachedEnergyMenu
	jr .loop_selection

ContinuousFireball_DiscardEffect:
	; discard if any heads
	ld hl, hTemp_ffa0
	ld a, [hli]
	or a
	jr z, .no_discard
	ld c, a
.loop_discard
	ld a, [hli]
	call PutCardInDiscardPile
	dec c
	jr nz, .loop_discard
.no_discard
	; set damage to num heads * 50
	ldh a, [hTemp_ffa0]
	ld l, a
	ld h, 50
	call HtimesL
	ld a, l
	ld [wDamage], a
	ld a, h
	ld [wDamage + 1], a
	ret

PonytaEmber_CheckEnergy:
	call CheckIfArenaCardHasFireOrRainbowEnergy
	ret

PonytaEmber_PlayerSelectEffect:
	call PlayerPickFireEnergyCardToDiscard
	ret

PonytaEmber_AISelectEffect:
	call AIPickFireEnergyCardToDiscard
	ret

PonytaEmber_DiscardEffect:
	ldh a, [hTemp_ffa0]
	jp PutCardInDiscardPile

FlamePillar_AISelectEffect:
	; AI always selects "no"
	ld a, $01
	ldh [hTemp_ffa0], a
	ret

FlamePillar_PlayerSelectEffect:
	; default is "no"
	ld a, $01
	ldh [hTemp_ffa0], a

	; has any Fire/Rainbow energy?
	call CheckIfArenaCardHasFireOrRainbowEnergy
	jr c, .no_carry
	; does opponent have Bench?
	call CheckNonTurnDuelistHasBench
	jr c, .no_carry
	; prompt player if they want to discard
	ldtx hl, RemoveEnergyCardPromptText
	call YesOrNoMenuWithText
	ldh [hTemp_ffa0], a
	jr c, .no_carry

.select_energy
	call PlayerPickFireEnergyCardToDiscard
	jr c, .select_energy
	xor a
	ldh [hTemp_ffa0], a

	ldh a, [hTempCardIndex_ff98]
	ldh [hTempPlayAreaLocation_ffa1], a
.select_bench_pkmn
	call SwapTurn
	call HasAlivePokemonInBench
	call OpenPlayAreaScreenForSelection
	call SwapTurn
	jr c, .select_bench_pkmn
	ldh [hPlayAreaEffectTarget], a
.no_carry
	or a
	ret

FlamePillar_BenchDamageEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; no damage to bench

	; first discard selected card
	ldh a, [hTempPlayAreaLocation_ffa1]
	call PutCardInDiscardPile

	; then damage Bench Pokémon
	call SwapTurn
	ldh a, [hPlayAreaEffectTarget]
	ld b, a
	ld de, 10
	call ApplyDarkWaveDamageBoost
	call DealDamageToPlayAreaPokemon_RegularAnim
	call SwapTurn
	ret

DarkFlareonRage_AIEffect:
	ldh a, [hTempPlayAreaLocation_ff9d]
	jr CalculateDarkFlareonRageDamage

DarkFlareonRage_DamageBoostEffect:
	xor a ; PLAY_AREA_ARENA

CalculateDarkFlareonRageDamage:
	ld e, a
	call GetCardDamageAndMaxHP
	call AddToDamage
	ret

PlayingWithFire_InitialEffect:
	call Func_6808d
	ret

PlayingWithFire_AIEffect:
	ld e, PLAY_AREA_ARENA
	call GetNumberOfAttachedFireAndRainbowEnergy
	cp 1
	jr c, .no_damage
	ld a, (30 + 50) / 2
	lb de, 30, 50
	call SetExpectedAIDamage
	ret
.no_damage
	ld a, 0
	lb de, 0, 0
	call SetExpectedAIDamage
	ret

PlayingWithFire_AISelectEffect:
	ld hl, 20
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsPlusDamageText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a ; useless, this will be overwritten
	ret nc ; got tails
	call AIPickFireEnergyCardToDiscard
	ldh a, [hTemp_ffa0]
	ldh [hTempPlayAreaLocation_ffa1], a
	ld a, $01
	ldh [hTemp_ffa0], a
	ret

PlayingWithFire_PlayerSelectEffect:
	ld hl, 20
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsPlusDamageText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; got tails

	; select Fire energy if any
	ld e, PLAY_AREA_ARENA
	call GetNumberOfAttachedFireAndRainbowEnergy
	cp 1
	jr c, .no_fire_energy
.select_energy
	call PlayerPickFireEnergyCardToDiscard
	jr c, .select_energy
	ldh a, [hTempCardIndex_ff98]
	jr .got_card
.no_fire_energy
	ld a, $ff
.got_card
	ldh [hTempPlayAreaLocation_ffa1], a
	ld a, $01
	ldh [hTemp_ffa0], a
	or a
	ret

PlayingWithFire_DiscardAndDamageBonusEffect:
	; did we get heads?
	ldh a, [hTemp_ffa0]
	or a
	ret z ; got tails
	; did we select a card to discard?
	ldh a, [hTempPlayAreaLocation_ffa1]
	cp $ff
	jr z, .no_damage
	call PutCardInDiscardPile
	ld a, 20
	call AddToDamage
	ret

.no_damage
	xor a
	call SetDefiniteDamage
	call SetWasUnsuccessful
	ret

DarkWartortleDoubleslap_AIEffect:
	ld a, (10 * 2) / 2
	lb de, 0, 20
	call SetExpectedAIDamage
	ret

DarkWartortleDoubleslap_MultiplierEffect:
	ld hl, 10
	call LoadTxRam3
	ldtx de, DamageCheckXDamageTimesHeadsText
	ld a, 2
	call TossCoinATimes
	call ATimes10
	call SetDefiniteDamage
	ret

DarkWartortleMirrorShellEffect:
	ld a, SUBSTATUS1_MIRROR_SHELL
	call ApplySubstatus1ToAttackingCard
	ret

HydrocannonEffect:
	lb bc, 2, 0
	call ApplyExtraWaterEnergy20DamageBonus
	ret

RocketTackle_NoDamageCheckEffect:
	ldtx de, IfHeadsNoDamageNextTurnText
	call TossCoin
	ldh [hTemp_ffa0], a
	ret c ; got heads
	ld a, ATK_ANIM_ROCKET_TACKLE_NO_PROTECT
	ld [wLoadedAttackAnimation], a
	ret

RocketTackle_NoDamageEffect:
	; deal recoil damage
	ld de, 10
	call ApplyDarkWaveDamageBoost
	ld a, e
	call DealRecoilDamageToSelf
	ldh a, [hTemp_ffa0]
	or a
	ret z ; got tails
	; if got heads, no damage next turn
	ld a, SUBSTATUS1_NO_DAMAGE_ROCKET_TACKLE
	call ApplySubstatus1ToAttackingCard
	ret

Dizziness_CheckDeck:
	call CheckIfDeckIsEmpty
	ret

Dizziness_DrawCardEffect:
	ldtx hl, Draw1CardFromTheDeckText
	call DrawWideTextBox_WaitForInput
	call DisplayDrawOneCardScreen
	call DrawCardFromDeck
	ret c
	call AddCardToHand
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wDuelistType]
	cp DUELIST_TYPE_PLAYER
	ret nz
	; show card on screen if it was Player
	call OpenCardPage_FromHand
	ret

PsyduckWaterGunEffect:
	lb bc, 1, 1
	call ApplyExtraWaterEnergy10DamageBonus
	ret

ThirdEye_DeckAndEnergyCheck:
	call CheckIfDeckIsEmpty
	ret c ; return if no cards in deck
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	ld a, [wTotalAttachedEnergies]
	or a
	ret nz ; has energy
	ldtx hl, NoEnergyCardsText
	scf
	ret

ThirdEye_AISelectEffect:
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	call SortCardsInDuelTempListByID
	; select the first card in the list
	ld a, [wDuelTempList]
	ldh [hTemp_ffa0], a
	ret

ThirdEye_PlayerSelectEffect:
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	xor a ; PLAY_AREA_ARENA
	call DisplayEnergyDiscardMenu
	call HandleAttachedEnergyMenuInput
	ret c ; operation cancelled
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a
	ret

ThirdEye_DiscardEffect:
	ldh a, [hTemp_ffa0]
	jp PutCardInDiscardPile

ThirdEye_DrawCardsEffect:
	ld a, 3
	call DisplayDrawNCardsScreen
	ld c, 3
.loop_draw
	call DrawCardFromDeck
	jr c, .done
	ldh [hTempCardIndex_ff98], a
	call AddCardToHand
	call IsPlayerTurn
	jr nc, .dont_display_card
	push bc
	call DisplayPlayerDrawCardScreen
	pop bc
.dont_display_card
	dec c
	jr nz, .loop_draw
.done
	ret

RapidEvolution_CheckEvolutionAndDeck:
	; check if it's Magikarp using this attack
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	cp16 MAGIKARP_LV6
	jr nz, .cannot_evolve
	; next check if deck is empty
	call CheckIfDeckIsEmpty
	ret
.cannot_evolve
	; not Magikarp, cannot use this to evolve
	ldtx hl, CannotEvolveText
	scf
	ret

RapidEvolution_PlayerSelectEffect:
	call CreateDeckCardList
	ldtx hl, ChooseEvolutionCardForMagikarpFromDeckText
	ldtx bc, EffectTargetGyaradosText
	ld de, DEX_GYARADOS
	ld a, CARDSEARCH_POKEDEX_NUMBER
	call LookForCardsInDeck_GR
	jr c, .got_selection
	ldtx hl, ChooseAGyaradosText
	ldtx de, DuelistDeckText
	call SelectCardSearchTarget
.got_selection
	ldh [hTemp_ffa0], a
	ret

RapidEvolution_AISelectEffect:
	ld de, DEX_GYARADOS
	ld a, CARDSEARCH_POKEDEX_NUMBER
	call SetCardSearchFuncParams
	call CreateDeckCardList
	ld hl, wDuelTempList
.loop
	ld a, [hli]
	ldh [hTemp_ffa0], a
	cp $ff
	ret z
	call ExecuteCardSearchFunc
	jr nc, .loop
	ret

RapidEvolution_EvolveEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	jr z, .none_chosen
	; a Gyarados card was successfully chosen
	; play it as evolution to Magikarp
	ldh [hTempCardIndex_ff98], a
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	xor a
	ldh [hTempPlayAreaLocation_ff9d], a
	call EvolvePokemonCard
.none_chosen
	call ShuffleCardsInDeck
	ret

FinalBeamEffect:
	scf
	ret

DarkGyaradosIceBeamEffect:
	call Paralysis50PercentEffect
	ret

DarkVaporeonWhirlpool_PlayerSelectEffect:
	call HandleDiscardEnergyFromDefendingCardPlayerSelection
	ret

DarkVaporeonWhirlpool_AISelectEffect:
	call AIPickEnergyCardToDiscardFromDefendingPokemon_GR
	ret

DarkVaporeonWhirlpool_DiscardEffect:
	call DiscardEnergyEffect
	ret

EkansPoisonSting_AIEffect:
	ld a, 10 / 2
	lb de, 0, 10
	call UpdateExpectedAIDamage_AccountForPoison
	ret

EkansPoisonSting_Poison50PercentEffect:
	ldtx de, PoisonInflictionCheckText
	call TossCoin
	jr nc, .tails
	call PoisonEffect
	ret
.tails
	ld a, ATK_ANIM_HIT
	ld [wLoadedAttackAnimation], a
	ret

Stare_AIEffect:
	ld a, 10
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret

Stare_PlayerSelectEffect:
	call HandlePlayerSelectOppPlayAreaPkmn
	ret

Stare_AISelectEffect:
	jr AISelectStareTarget

Stare_BeforeDamageEffect:
	jr SetAttackAnimationToNoneAndResetResidualIfTargetIsArenaCard

Stare_DamageBenchEffect:
	ld de, 10
	jr DealStareDamage

AISelectStareTarget:
	call AIFindTargetForPlayAreaAttack
	ldh [hTemp_ffa0], a
	ret

SetAttackAnimationToNoneAndResetResidualIfTargetIsArenaCard:
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; is Bench
	ld hl, wLoadedAttackCategory
	res RESIDUAL_F, [hl]
	ret

; input:
; - de = damage to deal
; - [hTemp_ffa0] = target chosen
DealStareDamage:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z ; no target
	push de
	call SwapTurn
	ld e, a
	call HandlePlayAreaCardNoDamageOrEffect
	call SwapTurn
	pop de
	ret c ; is unaffected

	; go through with attack
	ld a, ATK_ANIM_STARE_BENCH
	ld [wLoadedAttackAnimation], a
	call SwapTurn
	ldh a, [hTemp_ffa0]
	or a
	jr nz, .bench_target

; arena target
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	get_turn_duelist_var
	ld [hl], LAST_TURN_EFFECT_STARE
	ld a, ATK_ANIM_STARE
	ld [wLoadedAttackAnimation], a
.bench_target
	ldh a, [hTemp_ffa0]
	ld b, a
	call ApplyDarkWaveDamageBoostIfTargetIsBench
	call DealDamageToPlayAreaPokemon
	ld a, [wNoDamageOrEffect]
	or a
	jr nz, .done ; no effect or damage
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	or a
	jr z, .done ; target was KO'd

	; set Stare flag
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	set AFFECTED_BY_STARE_F, [hl]
	; reset changed type
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_CHANGED_TYPE
	ld l, a
	ld [hl], 0

.done
	call SwapTurn
	ret

PoisonVapor_PoisonEffect:
	call PoisonEffect
	ret

PoisonVapor_DamageBenchEffect:
	call SwapTurn
	ld de, 10
	call ApplyDarkWaveDamageBoost
	ld a, e
	call DealDamageToAllBenchedPokemon
	call SwapTurn
	ret

SneakAttack_InitialEffect:
	scf
	ret

SneakAttack_PlayerSelectEffect:
	call SwapTurn
	call HasAlivePokemonInPlayArea
.select_pkmn
	call OpenPlayAreaScreenForSelection
	jr c, .select_pkmn ; mandatory selection
	ldh [hTemp_ffa0], a
	call SwapTurn
	ret

SneakAttack_AISelectEffect:
	call AIFindTargetForPlayAreaAttack
	ldh [hTemp_ffa0], a
	ret

SneakAttack_DealDamageEffect:
	call SwapTurn
	ldh a, [hTemp_ffa0]
	ld b, a
	ld de, 10
	call DealDamageToPlayAreaPokemon_RegularAnim
	call SwapTurn
	call HandleDestinyBondAndBetweenTurnKnockOuts
	ret

Flitter_AIEffect:
	ld a, 20
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret

Flitter_PlayerSelectEffect:
	call HandlePlayerSelectOppPlayAreaPkmn
	ret

Flitter_AISelectEffect:
	call AIFindTargetForPlayAreaAttack
	ldh [hTemp_ffa0], a
	ret

Flitter_DamageArenaEffect:
	ldh a, [hTemp_ffa0]
	or a
	jr nz, .bench
	call PreparePlayAreaAttackAgainstArena
	ret c ; unaffected
	ld a, 20
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret
.bench
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ret

Flitter_DamageBenchEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; Arena was chosen
	call SwapTurn
	ld b, a
	ld de, 20
	call ApplyDarkWaveDamageBoost
	call DealDamageToPlayAreaPokemon_RegularAnim
	call SwapTurn
	ret

SleepPowderEffect:
	call SleepEffect
	ret

OddishPoisonPowder_AIEffect:
	ld a, 10
	lb de, 10, 10
	call UpdateExpectedAIDamage_AccountForPoison
	ret

OddishPoisonPowder_PoisonEffect:
	call PoisonEffect
	ret

PollenStench_CheckUse:
	call CheckIfCanUsePkmnPowerThisTurn
	ret

PollenStench_ConfusionEffect:
	call SetUsedPkmnPowerThisTurnFlag

	; toss coin: heads defending card is confused
	;            tails attacking card is confused
	ldtx de, ConfuseOppIfHeadsConfuseYourselfIfTailsText
	call TossCoin
	jr c, .got_heads

; got tails
	ld a, ATK_ANIM_POLLEN_STENCH_OWN_CONFUSION
	call PlayAttackAnimationOverAttackingPokemon
	call SwapTurn
	call ConfusionEffect
	call SwapTurn
	jr .animate

.got_heads
	ld a, ATK_ANIM_POLLEN_STENCH_CONFUSION
	call PlayAttackAnimationOverAttackingPokemon
	call ConfusionEffect

.animate
	call PlayStatusConditionQueueAnimations
	call WaitAttackAnimation

	; apply confusion status
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_STATUS
	get_turn_duelist_var
	push af
	push hl
	call ApplyStatusConditionQueue
	pop hl
	pop af
	ld [hl], a
	call DrawDuelMainScene
	call DrawDuelHUDs

	; print text if failed
	call PrintFailedEffectText
	call c, WaitForWideTextBoxInput
	ret

DarkGloomPoisonPowder_AIEffect:
	ld a, 10
	lb de, 10, 10
	call UpdateExpectedAIDamage_AccountForPoison
	ret

DarkGloomPoisonPowder_PoisonEffect:
	call PoisonEffect
	ret

HayFeverEffect:
	scf
	ret

PetalWhirlwindEffect_AIEffect:
	ld a, (30 * 3) / 2
	lb de, 0, 90
	call SetExpectedAIDamage
	ret

PetalWhirlwindEffect_MultiplierEffect:
	ld hl, 30
	call LoadTxRam3
	ld a, 3
	ldtx de, DamageCheckXDamageTimesHeadsText
	call TossCoinATimes
	ld e, a
	add a
	add e
	call ATimes10
	call SetDefiniteDamage

	; confuse attacking card if more than 2 heads
	ld a, e
	cp 2
	ret c
	call SwapTurn
	call ConfusionEffect
	call SwapTurn
	ret

GrimerPoisonGas_AIEffect:
	ld a, 10
	lb de, 10, 10
	call UpdateExpectedAIDamage_AccountForPoison
	ret

GrimerPoisonGas_PoisonEffect:
	call PoisonEffect
	ret

StickyHands_AIEffect:
	ld a, (10 + 30) / 2
	lb de, 10, 30
	call SetExpectedAIDamage
	ret

StickyHands_DamageBoostAndParalysisEffect:
	ldtx de, IfHeadsPlus20AndParalysisText
	call TossCoin
	ret nc ; got tails
	ld a, 20
	call AddToDamage
	call ParalysisEffect
	ret

StickyGooEffect:
	scf
	ret

SludgePunch_AIEffect:
	ld a, 30
	lb de, 30, 30
	call UpdateExpectedAIDamage_AccountForPoison
	ret

SludgePunch_PoisonEffect:
	call PoisonEffect
	ret

KoffingLv12PoisonGas_AIEffect:
	ld a, 10 / 2
	lb de, 0, 10
	call UpdateExpectedAIDamage_AccountForPoison
	ret

KoffingLv12PoisonGas_Poison50PercentEffect:
	call Poison50PercentEffect
	ret

MassExplosion_MultiplierEffect:
	ld e, 0
	call CountNumberOfKoffingOrWeezingInPlayArea
	call SwapTurn
	call CountNumberOfKoffingOrWeezingInPlayArea
	call SwapTurn
	ld a, e
	add a
	call ATimes10
	call SetDefiniteDamage
	ret

MassExplosion_DamageBenchEffect:
	call SwapTurn
	call HandleMassExplosionDamage
	call SwapTurn
	call SetIsDamageToSelf
	call HandleMassExplosionDamage
	call UnsetIsDamageToSelf
	ret

; adds to e the number of Koffing or (Dark) Weezing
; in turn holder's Play Area
CountNumberOfKoffingOrWeezingInPlayArea:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld b, a
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
.loop_play_area
	ld a, [hli]
	cp $ff
	jr z, .next
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wLoadedCard1PokedexNumber]
	cp DEX_KOFFING
	jr z, .is_koffing_or_weezing
	cp DEX_WEEZING
	jr nz, .next
.is_koffing_or_weezing
	inc e
.next
	dec b
	jr nz, .loop_play_area
	ret

; handles damage done to Koffing and (Dark) Weezing due
; to Mass Explosion's effect
HandleMassExplosionDamage:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld b, a
	ld c, PLAY_AREA_ARENA
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
.loop_play_area
	ld a, [hli]
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wLoadedCard1PokedexNumber]
	cp DEX_KOFFING
	jr z, .is_koffing_or_weezing
	cp DEX_WEEZING
	jr nz, .next
.is_koffing_or_weezing
	push hl
	push bc
	ld a, c
	call LoadPlayAreaCardID_ToTempNonTurnDuelistCardID
	ld a, [wIsDamageToSelf]
	or a
	jr z, .damage_against_other_duelist
	call .CalculateDamageOrDamageSelf
	jr .asm_6b3bb
.damage_against_other_duelist
	call SwapTurn
	call .CalculateDamageOrDamageSelf
	call SwapTurn
.asm_6b3bb
	jr c, .skip_bench_hit
	ld a, ATK_ANIM_BENCH_HIT
	ld [wLoadedAttackAnimation], a
	call DealDamageToPlayAreaPokemon_GotPlayAreaLocation
.skip_bench_hit
	pop bc
	pop hl
.next
	inc c
	dec b
	jr nz, .loop_play_area
	ret

; if damage is done to attacker, then deal damage and return carry
; else, calculate damage against target and output it in de
; input:
; - c = PLAY_AREA_* location to damage
.CalculateDamageOrDamageSelf:
	ld de, 20
	ld a, c
	or a
	jr z, .arena
	ld b, PLAY_AREA_ARENA
	call DamageCalculation
	or a
	ret

.arena
	ld a, [wIsDamageToSelf]
	jr nz, .self_damage
	ld a, c
	ld [wTempPlayAreaLocation_cceb], a
	xor a
	ld [wDamageEffectiveness], a
	ld b, PLAY_AREA_ARENA
	call DamageCalculation_WeaknessAndResistance
	or a
	ret
.self_damage
	ld de, 20
	call ApplyDarkWaveDamageBoost
	ld a, e
	call DealRecoilDamageToSelf
	scf
	ret

StunGasEffect:
	ldtx de, PoisonedIfHeadsParalyzedIfTailsText
	call TossCoin
	jr c, .poison
; paralyzes
	call ParalysisEffect
	ret
.poison
	call PoisonEffect
	ret

AbraVanish_CheckBench:
	call CheckIfTurnDuelistHasBench
	ret

AbraVanish_PlayerSelectEffect:
	ldtx hl, SelectPokemonToPlaceInTheArenaText
	call DrawWideTextBox_WaitForInput
	call HasAlivePokemonInBench
.select_bench
	call OpenPlayAreaScreenForSelection
	jr c, .select_bench ; mandatory selection
	ldh [hTemp_ffa0], a
	ret

AbraVanish_ReturnToDeckEffect:
	; discard all cards in the arena
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop_cards
	ld a, [hl]
	cp CARD_LOCATION_ARENA
	jr nz, .next_card
	ld a, l
	call PutCardInDiscardPile
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_cards

	; return attacking card to deck from the Discard Pile
	ld l, DUELVARS_ARENA_CARD
	ld a, [hl]
	call MoveDiscardPileCardToHand
	call ReturnCardToDeck

	; empty out arena card and zero HP
	ld [hl], $ff
	ld l, DUELVARS_ARENA_CARD_HP
	ld [hl], 0

	; switch in selected card to replace
	ldh a, [hTemp_ffa0]
	ld e, a
	call SwapArenaWithBenchPokemon
	call ShiftAllPokemonToFirstPlayAreaSlots
	call ShuffleCardsInDeck
	ret

AbraLv14PsyshockEffect:
	call Paralysis50PercentEffect
	ret

MatterExchange_CheckUseDeckAndHandCards:
	call CheckIfCanUsePkmnPowerThisTurn
	ret c
	call CheckIfDeckIsEmpty
	ret c ; return if no cards in deck
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	get_turn_duelist_var
	ldtx hl, NotEnoughCardsInHandText
	cp 1 ; return carry if no cards in hand
	ret

MatterExchange_PlayerSelectEffect:
	call CreateHandCardList
	call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	call DisplayCardList
	ret c ; operation cancelled
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

MatterExchange_DiscardAndDrawEffect:
	call SetUsedPkmnPowerThisTurnFlag
	ldh a, [hTemp_ffa0]
	ldh [hTempPlayAreaLocation_ff9d], a
	or a
	jr z, .no_animation
	ld a, ATK_ANIM_PKMN_POWER_1
	ld [wLoadedAttackAnimation], a
.no_animation
	ld a, [wLoadedAttackAnimation]
	call PlayAttackAnimationOverAttackingPokemon

	; discard chosen card
	ldh a, [hTempPlayAreaLocation_ffa1]
	call RemoveCardFromHand
	call PutCardInDiscardPile

	; draw one card from deck
	ld a, 1
	call DisplayDrawNCardsScreen
	call DrawCardFromDeck
	ldh [hTempCardIndex_ff98], a
	call AddCardToHand
	call IsPlayerTurn
	ret nc
	call DisplayPlayerDrawCardScreen
	ret

DarkKadabraMindShockEffect:
	ld hl, wDamage + 1
	set UNAFFECTED_BY_WEAKNESS_RESISTANCE_F, [hl]
	ret

TeleportBlast_PlayerSelectEffect:
	ld a, $ff
	ldh [hTemp_ffa0], a
	call CheckIfTurnDuelistHasBench
	ret c ; no bench

	; prompt player if they want to switch out
	ldtx hl, SwitchOutDarkAlakazamPromptText
	call YesOrNoMenuWithText
	ret c ; no selected

	; have player select Pokémon to switch in
	call HasAlivePokemonInBench
.select_switch_in
	call OpenPlayAreaScreenForSelection
	jr c, .select_switch_in
	ldh [hTemp_ffa0], a
	ret

TeleportBlast_AISelectEffect:
	; AI always selects "no"
	ld a, $ff
	ldh [hTemp_ffa0], a
	ret

TeleportBlast_BeforeDamageEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret nz ; has switching
	ld a, ATK_ANIM_PSYCHIC_HIT
	ld [wLoadedAttackAnimation], a
	ret

TeleportBlast_SwitchEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z ; no switching

	; if KO'd defending card and it has Destiny Bond, don't switch
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	or a
	jr nz, .no_destiny_bond
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS1
	call GetNonTurnDuelistVariable
	cp SUBSTATUS1_DESTINY_BOND
	ret z

.no_destiny_bond
	; if dealt no damage, skip switching
	ld hl, wDealtDamage
	ld a, [hli]
	or [hl]
	ret z ; no damage

	; actually do switching
	ldh a, [hTemp_ffa0]
	ld [wAttackerPlayAreaLocation], a
	ld e, a
	call SwapArenaWithBenchPokemon
	xor a
	ld [wDuelDisplayedScreen], a
	ret

DarkAlakazamMindShockEffect:
	ld hl, wDamage + 1
	set UNAFFECTED_BY_WEAKNESS_RESISTANCE_F, [hl]
	ret

AfternoonNap_CheckDeck:
	call CheckIfDeckIsEmpty
	ret

AfternoonNap_PlayerSelectEffect:
	call CreateDeckCardList
	ldtx hl, ChooseAPsychicEnergyCardFromDeckText
	ldtx bc, EffectTargetPsychicEnergyText
	ld a, CARDSEARCH_PSYCHIC_ENERGY
	call LookForCardsInDeck_GR
	jr c, .got_selection
	ldtx hl, ChooseAPsychicEnergyCardText
	ldtx de, DuelistDeckText
	call SelectCardSearchTarget
.got_selection
	ldh [hTemp_ffa0], a
	ret

AfternoonNap_AISelectEffect:
	ld a, CARDSEARCH_PSYCHIC_ENERGY
	call SetCardSearchFuncParams
	call CreateDeckCardList
	ld hl, wDuelTempList
.loop
	ld a, [hli]
	ldh [hTemp_ffa0], a
	cp $ff
	ret z
	call ExecuteCardSearchFunc
	jr nc, .loop
	ret

AfternoonNap_AttachEnergyEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	jr z, .no_selection
	; got card to attach
	call SearchCardInDeckAndAddToHand
	get_turn_duelist_var
	ld [hl], CARD_LOCATION_ARENA
.no_selection
	call ShuffleCardsInDeck
	ret

ReelIn_InitialEffect:
	scf
	ret

ReelIn_PlayerSelectEffect:
	call CreatePokemonCardListFromDiscardPile
	jr nc, .got_cards_to_select
	; no cards, output empty list
	call DrawWideTextBox_WaitForInput
	ld a, $ff
	ldh [hTempList], a
	ret

.got_cards_to_select
	xor a
	ldh [hCurSelectionItem], a
	ldtx hl, ChooseUpTo3PokemonCardsFromDiscardPileText
	call DrawWideTextBox_WaitForInput
.loop_selection
	call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, ChooseCardToPlaceInHandText
	ldtx de, DuelistDiscardPileText
	call SetCardListHeaderAndInfoText
	call DisplayCardList
	jr nc, .selected_card

	; trying to exit with more cards to select,
	; ask player if they still want to quit
	ld a, 3
	call AskWhetherToQuitSelectingCards
	jr c, .loop_selection
	jr .got_selection

.selected_card
	ldh a, [hTempCardIndex_ff98]
	get_turn_duelist_var
	call GetNextPositionInTempList
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	call RemoveCardFromDuelTempList
	jr c, .got_selection
	ldh a, [hCurSelectionItem]
	cp 3
	jr c, .loop_selection
.got_selection
	call GetNextPositionInTempList
	ld [hl], $ff
	or a
	ret

ReelIn_AISelectEffect:
	xor a
	ldh [hCurSelectionItem], a
	call CreatePokemonCardListFromDiscardPile
	jr c, .done
	ld de, wDuelTempList
.loop_cards
	ld a, [de]
	cp $ff
	jr z, .done
	inc de
	push de
	push af
	call GetNextPositionInTempList
	pop af
	ld [hl], a
	pop de
	ldh a, [hCurSelectionItem]
	cp 3
	jr c, .loop_cards
.done
	call GetNextPositionInTempList
	ld [hl], $ff
	ret

ReelIn_AddToHandEffect:
	ld hl, hTempList
	ld de, wDuelTempList
	ld a, [hl]
	cp $ff
	jr nz, .loop_add_cards
	ret

.loop_add_cards
	; copy from hTempList to wDuelTempList
	ld a, [hli]
	ld [de], a
	inc de
	cp $ff
	jr z, .add_done
	; add card to hand
	call MoveDiscardPileCardToHand
	call AddCardToHand
	jr .loop_add_cards
.add_done
	call IsPlayerTurn
	jr c, .done
	call DisplayCardListDetails
.done
	ret

FickleAttack_AIEffect:
	ld a, 40
	lb de, 0, 40
	call SetExpectedAIDamage
	ret

FickleAttack_NoDamage50PercentEffect:
	ldtx de, AttackSuccessCheckText
	call TossCoin
	ret c ; got heads
	xor a
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage
	call SetWasUnsuccessful
	ret

LongDistanceHypnosis_CheckUse:
	call CheckIfCanUsePkmnPowerThisTurn
	ret

LongDistanceHypnosis_SleepEffect:
	call SetUsedPkmnPowerThisTurnFlag

	; toss coin: if heads, defending card is put to sleep
	;            it tails, own arena card is put to sleep
	ldtx de, LongDistanceHypnosisCheckText
	call TossCoin
	jr c, .heads

; tails
	ld a, ATK_ANIM_LONG_DISTANCE_HYPNOSIS_FAILED
	call PlayAttackAnimationOverAttackingPokemon
	call SwapTurn
	call SleepEffect
	call SwapTurn
	jr .play_animation

.heads
	ld a, ATK_ANIM_LONG_DISTANCE_HYPNOSIS_SUCCESS
	call PlayAttackAnimationOverAttackingPokemon
	call SleepEffect

.play_animation
	call PlayStatusConditionQueueAnimations
	call WaitAttackAnimation

	ld a, DUELVARS_ARENA_CARD_LAST_TURN_STATUS
	get_turn_duelist_var
	push af
	push hl
	call ApplyStatusConditionQueue
	pop hl
	pop af
	ld [hl], a
	call DrawDuelMainScene
	call DrawDuelHUDs

	; print text if failed
	call PrintFailedEffectText
	call c, WaitForWideTextBoxInput
	ret

DrowzeeNightmareEffect:
	call SleepEffect
	ret

BenchManipulation_AIEffect:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	add a
	call ATimes10
	; sets max damage as (num bench cards) * 20
	ld [wAIMaxDamage], a
	; sets expected damage as half that
	srl a ; /2
	ld [wDamage], a
	; sets min damage as 0
	xor a
	ld [wAIMinDamage], a
	ret

BenchManipulation_CheckBench:
	call CheckNonTurnDuelistHasBench
	ret

BenchManipulation_MultiplierEffect:
	; don't do damage if Aurora Veil is active
	; on other duelist's side
	call SwapTurn
	ld a, PLAY_AREA_BENCH_1
	ld [wTempPlayAreaLocation_cceb], a
	call CheckArticunoAuroraVeil
	call SwapTurn
	jr nc, .no_aurora_veil
	ret
.no_aurora_veil
	ld hl, 20
	call LoadTxRam3
	call SwapTurn
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	push hl
	dec a ; toss (num play area pkmn) - 1 coins
	ldtx de, DamageCheckXDamageTimesTailsText
	call TossCoinATimes
	pop hl
	call SwapTurn
	ld e, a ; num of heads
	ld a, [hl]
	dec a
	sub e
	; a = num of tails
	add a
	call ATimes10
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret

DigUnder_AIEffect:
	ld a, 10
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret

DigUnder_PlayerSelectEffect:
	call HandlePlayerSelectOppPlayAreaPkmn
	ret

DigUnder_AISelectEffect:
	call AIFindTargetForPlayAreaAttack
	ldh [hTemp_ffa0], a
	ret

DigUnder_ArenaDamageEffect:
	ldh a, [hTemp_ffa0]
	or a
	jr nz, .bench
	call PreparePlayAreaAttackAgainstArena
	ret c ; unaffected
	ld a, 10
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret
.bench
	xor a
	ld [wLoadedAttackAnimation], a
	ret

DigUnder_BenchDamageEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; arena
	call SwapTurn
	ld b, a
	ld de, 10
	call DealDamageToPlayAreaPokemon_RegularAnim
	call SwapTurn
	ret

SinkholeEffect:
	scf
	ret

KnockDown_AIEffect:
	ld a, (20 + 40) / 2
	lb de, 20, 40
	call SetExpectedAIDamage
	ret

KnockDown_DamageBoostEffect:
	ld hl, 20
	call LoadTxRam3
	call SwapTurn
	ldtx de, DamageCheckIfTailsPlusDamageText
	call TossCoin
	call SwapTurn
	jr c, .heads
	ld a, 20
	call AddToDamage
.heads
	ret

Mischief_CheckDeck:
	call SwapTurn
	call CheckIfDeckIsEmpty
	call SwapTurn
	ret

Mischief_ShuffleDeckEffect:
	call SwapTurn
	call ShuffleCardsInDeck
	call SwapTurn
	ret

MankeyQuickAttack_AIEffect:
	ld a, (20 + 40) / 2
	lb de, 20, 40
	call SetExpectedAIDamage
	ret

MankeyQuickAttack_DamageBoostEffect:
	ld a, 20
	call AddDamageIfHeads
	ret

FrenzyEffect:
	scf
	ret

CalculateFrenziedAttackDamage:
	ld hl, wTempTurnDuelistCardID
	cphl DARK_PRIMEAPE
	jr nz, .no_damage_boost
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	and CNF_SLP_PRZ
	cp CONFUSED
	jr nz, .no_damage_boost
	ld a, 30
	call AddToDamage
.no_damage_boost
	ret

FrenziedAttackEffect:
	call CalculateFrenziedAttackDamage
	call SwapTurn
	call ConfusionEffect
	call SwapTurn
	ret

DragOff_CheckBench:
	call CheckNonTurnDuelistHasBench
	ret

DragOff_PlayerSelectEffect:
	call SwapTurn
	call HasAlivePokemonInBench
.select_bench
	call OpenPlayAreaScreenForSelection
	jr c, .select_bench ; mandatory selection
	call SwapTurn
	ldh [hTemp_ffa0], a
	ret

DragOff_AISelectEffect:
	call AIFindTargetForBenchAttack
	ldh [hTemp_ffa0], a
	ret

; return carry if the Defending Pokemon can't be switched, since it is protected from
; the effects of attacks (Agility, Barrier, Fly...), and say so. It has to be the turn
; of its owner. HandlePlayAreaCardNoDamageOrEffect only asks about the Benched Pokemon.
CheckIfDefendingPokemonIsProtectedFromSwitch:
	call HandleNoDamageOrEffectSubstatus
	jr c, .is_protected
	xor a ; PLAY_AREA_ARENA
	ld [wTempPlayAreaLocation_cceb], a
	call HandleTransparency
	ret nc
.is_protected
	call DrawWideTextBox_WaitForInput
	scf
	ret

DragOff_SwitchEffect:
	call SwapTurn
	call CheckIfDefendingPokemonIsProtectedFromSwitch
	jr c, .no_effect
	ldh a, [hTemp_ffa0]
	ld e, a
	call HandlePlayAreaCardNoDamageOrEffect
	jr nc, .switch
.no_effect
	xor a
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage
	jr .done
.switch
	xor a
	ld [wDefenderSubstatus1], a
	call SwapArenaWithBenchPokemon
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	ld hl, wTempNonTurnDuelistCardID
	ld [hl], e
	inc hl
	ld [hl], d
	ld hl, wLoadedAttackCategory
	res RESIDUAL_F, [hl]
.done
	call SwapTurn
	xor a
	ld [wDuelDisplayedScreen], a
	ret

KnockBack_CheckBench:
	call HandleMandatorySwitchSelection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ret

KnockBack_SwitchEffect:
	ldh a, [hTemp_ffa0]
	call HandleSwitchDefendingPokemonEffect
	ret

DarkMachampFling_CheckBench:
	call CheckNonTurnDuelistHasBench
	ret

DarkMachampFling_ShuffleToDeckEffect:
	call HandleNoDamageOrEffect
	ret c ; no damage or effect

	call SwapTurn
	ld e, PLAY_AREA_ARENA
	call HandlePlayAreaCardNoDamageOrEffect
	call SwapTurn
	ret c ; not affected

	; loop through all cards and return to deck
	; all cards that are in the Arena
	call SwapTurn
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop_cards
	ld a, [hl]
	cp CARD_LOCATION_ARENA
	jr nz, .next_card
	ld a, l
	call ReturnCardToDeck
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_cards

	; empty out Arena card and zero HP
	ld l, DUELVARS_ARENA_CARD
	ld a, [hl]
	ld [hl], $ff
	ld l, DUELVARS_ARENA_CARD_HP
	ld [hl], 0

	call LoadCardDataToBuffer1_FromDeckIndex
	ld hl, wLoadedCard1Name
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call LoadTxRam2
	ldtx hl, PokemonAndAllAttachedCardsWereReturnedToDeckText
	call DrawWideTextBox_WaitForInput
	call ShuffleCardsInDeck
	call SwapTurn
	ret

Trickery_CheckUseAndDeck:
	call CheckIfCanUsePkmnPowerThisTurn
	ret c
	call CheckIfDeckIsEmpty
	ret

Trickery_SwitchPrizeEffect:
	call SetUsedPkmnPowerThisTurnFlag

	ld a, DUELVARS_DUELIST_TYPE
	get_turn_duelist_var
	cp DUELIST_TYPE_LINK_OPP
	jr z, .link_opp
	and DUELIST_TYPE_AI_OPP
	jr nz, .ai_opp
	call FinishQueuedAnimations
	call HandlePrizeCardPlayerSelection
	ldh [hTempPlayAreaLocation_ffa1], a
	call SerialSend8Bytes
	jr .switch_cards
	ret

.link_opp
	call SerialRecv8Bytes
	ldh [hTempPlayAreaLocation_ffa1], a
.ai_opp
	call FinishQueuedAnimations
	call SwapTurn
	ldh a, [hTempPlayAreaLocation_ffa1]
	xor $80
	call DrawAIPeekScreen
	call SwapTurn
	ldtx hl, CardTrickeryWasUsedOnText
	call DrawWideTextBox_WaitForInput
.switch_cards
	ldh a, [hTempPlayAreaLocation_ffa1]
	and $0f
	add DUELVARS_PRIZE_CARDS
	get_turn_duelist_var
	ldh [hTempCardIndex_ff98], a
	call DrawCardFromDeck
	ld [hl], a
	ld l, a
	ld [hl], CARD_LOCATION_PRIZE
	ldh a, [hTempCardIndex_ff98]
	call ReturnCardToDeck
	ret

RattataQuickAttack_AIEffect:
	ld a, (10 + 20) / 2
	lb de, 10, 20
	call SetExpectedAIDamage
	ret

RattataQuickAttack_DamageBoostEffect:
	ld a, 10
	call AddDamageIfHeads
	ret

HyperFang_AIEffect:
	ld a, 50
	lb de, 0, 50
	call SetExpectedAIDamage
	ret

HyperFang_NoDamage50PercentEffect:
	ldtx de, AttackSuccessCheckText
	call TossCoin
	ret c ; heads
	xor a
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage
	call SetWasUnsuccessful
	ret

CoinHurl_InitialEffect:
	call Func_6808d
	ret

CoinHurl_AIEffect:
	ld a, 20
	call SetDefiniteDamage
	ret

CoinHurl_PlayerSelectEffect:
	ldtx de, DamageCheckIfTailsNoDamageText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
	call SwapTurn
	call HasAlivePokemonInPlayArea
.loop
	call OpenPlayAreaScreenForSelection
	jr c, .loop ; mandatory selection
	call SwapTurn
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

CoinHurl_AISelectEffect:
	ldtx de, DamageCheckIfTailsNoDamageText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
	call AIFindTargetForPlayAreaAttack
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

CoinHurl_DamageArenaEffect:
	ldh a, [hTemp_ffa0]
	or a
	jr nz, .successful
; unsuccessful
	xor a
	ld [wLoadedAttackAnimation], a
	call SetWasUnsuccessful
	ret
.successful
	ldh a, [hTempPlayAreaLocation_ffa1]
	or a
	jr nz, .bench
	call PreparePlayAreaAttackAgainstArena
	ret c ; unaffected
	ld a, 20
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret
.bench
	xor a
	ld [wLoadedAttackAnimation], a
	ret

CoinHurl_DamageBenchEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; unsuccessful
	ldh a, [hTempPlayAreaLocation_ffa1]
	or a
	ret z ; arena
	call SwapTurn
	ld b, a
	ld a, ATK_ANIM_COIN_HURL_BENCH
	ld [wLoadedAttackAnimation], a
	ld de, 20
	call DealDamageToPlayAreaPokemon
	call SwapTurn
	ret

DarkPersianFascinate_InitialEffect:
	jr FascinateInitialEffect

DarkPersianFascinate_PlayerSelectEffect:
	jr FascinatePlayerSelectEffect

DarkPersianFascinate_AISelectEffect:
	jr FascinateAISelectEffect

DarkPersianFascinate_LoadAnimation:
	jr FascinateLoadAnimation

DarkPersianFascinate_SwitchEffect:
	jr FascinateSwitchEffect

FascinateInitialEffect:
	call Func_6808d
	call CheckNonTurnDuelistHasBench
	ret

FascinateAISelectEffect:
	ldtx de, AttackSuccessCheckText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
	call AIFindTargetForBenchAttack
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

FascinatePlayerSelectEffect:
	ldtx de, AttackSuccessCheckText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
	call SwapTurn
	call HasAlivePokemonInBench
.loop
	call OpenPlayAreaScreenForSelection
	jr c, .loop ; mandatory selection
	call SwapTurn
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

FascinateLoadAnimation:
	ldh a, [hTemp_ffa0]
	or a
	ret nz
	; a = ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	call SetWasUnsuccessful
	ret

FascinateSwitchEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; not successful
	call SwapTurn
	call CheckIfDefendingPokemonIsProtectedFromSwitch
	jr c, .not_affected
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld e, a
	call HandlePlayAreaCardNoDamageOrEffect
	jr c, .not_affected
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld e, a
	call SwapArenaWithBenchPokemon
.not_affected
	call SwapTurn
	xor a
	ld [wDuelDisplayedScreen], a
	ret

PersianPoisonClaws_AIEffect:
	ld a, 10 / 2
	lb de, 0, 10
	call UpdateExpectedAIDamage_AccountForPoison
	ret

PersianPoisonClaws_Poison50PercentEffect:
	call Poison50PercentEffect
	ret

EeveeSandAttackEffect:
	ld a, SUBSTATUS2_SAND_ATTACK
	call ApplySubstatus2ToDefendingCard
	ret

PorygonLv20Conversion1_WeaknessCheck:
	call CheckIfDefendingCardHasWeakness
	ret

PorygonLv20Conversion1_PlayerSelectEffect:
	call HandleConversion1PlayerSelection
	ret

PorygonLv20Conversion1_AISelectEffect:
	call AISelectConversionColor
	ret

PorygonLv20Conversion1_ChangeWeaknessEffect:
	call ChangeDefendingCardsWeakness
	ret

PorygonPsybeamEffect:
	call Confusion50PercentEffect
	ret

DratiniWrapEffect:
	call Paralysis50PercentEffect
	ret

EvolutionaryLight_CheckUseAndDeck:
	call CheckIfCanUsePkmnPowerThisTurn
	ret c
	call CheckIfDeckIsEmpty
	ret

EvolutionaryLight_PlayerSelectEffect:
	call CreateDeckCardList
	ldtx hl, ChooseAnEvolutionCardFromDeckText
	ldtx bc, EffectTargetEvolutionCardText
	ld a, CARDSEARCH_EVOLUTION_POKEMON
	call LookForCardsInDeck_GR
	jr c, .got_selection
	ldtx hl, ChooseAnEvolutionCardText
	ldtx de, DuelistDeckText
	call SelectCardSearchTarget
.got_selection
	ldh [hTempPlayAreaLocation_ffa1], a
	or a
	ret

EvolutionaryLight_AddToHandEffect:
	call SetUsedPkmnPowerThisTurnFlag

	; was a valid selection made?
	ldh a, [hTempPlayAreaLocation_ffa1]
	cp $ff
	jr z, .done

	; if so, then add it to the hand
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call IsPlayerTurn
	jr c, .done

	; show it to the player
	ldh a, [hTempPlayAreaLocation_ffa1]
	ldtx hl, WasPlacedInTheHandText
	call DisplayCardDetailScreen

.done
	call ShuffleCardsInDeck
	ret

TailStrike_AIEffect:
	ld a, (20 + 40) / 2
	lb de, 20, 40
	call SetExpectedAIDamage
	ret

TailStrike_DamageBoostEffect:
	ld a, 20
	call AddDamageIfHeads
	ret

SummonMinions_InitialEffect:
	scf
	ret

SummonMinions_PlayerSelectEffect:
	ld a, $ff
	ldh [hTemp_ffa0], a
	call CreateDeckCardList
	jr c, .no_cards_in_deck

	call CheckIfHasSpaceInBench
	jr nc, .has_space_in_bench

	call DrawWideTextBox_WaitForInput
	ldtx hl, NoTargetsButCheckDeckPromptText
	call YesOrNoMenuWithText_SetCursorToYes
	ret c ; "no" selected
	ld a, $ff
	ld [wCardSearchResult], a
	ldtx hl, ChooseBasicPokemonText
	ldtx de, DuelistDeckText
	call SelectCardSearchTarget
	ret

.no_cards_in_deck
	ldtx hl, NoCardsLeftInTheDeckText
	call DrawWideTextBox_WaitForInput
	ret

.has_space_in_bench
	ldtx hl, ChooseUpTo2BasicPokemonFromDeckText
	ldtx bc, EffectTargetBasicPokemonText
	ld a, CARDSEARCH_BASIC_POKEMON
	call LookForCardsInDeck_GR
	ret c ; no basic pkmn

	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld a, MAX_PLAY_AREA_POKEMON
	sub [hl]
	cp 3
	jr c, .got_num_cards_to_pick
	ld a, 2
.got_num_cards_to_pick
	ld [wNumberOfCardsToOrder], a

	xor a
	ldh [hCurSelectionItem], a
.draw_list
	call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, ChooseBasicPokemonText
	ldtx de, DuelistDeckText
	call SetCardListHeaderAndInfoText
.loop_input
	call DisplayCardList
	jr nc, .check_is_basic
	ld a, [wCardSearchResult]
	or a
	jr nz, .finish

	; trying to exit
	ld a, [wNumberOfCardsToOrder]
	call AskWhetherToQuitSelectingCards
	jr c, .draw_list
	jr .finish

.check_is_basic
	ldh a, [hTempCardIndex_ff98]
	call ExecuteCardSearchFunc
	jr nc, .loop_input ; not basic
	; add it to hTempList
	call GetNextPositionInTempList
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	call RemoveCardFromDuelTempList
	jr c, .finish
	ldh a, [hCurSelectionItem]
	ld hl, wNumberOfCardsToOrder
	cp [hl]
	jr c, .draw_list
.finish
	call GetNextPositionInTempList
	ld [hl], $ff ; terminating byte
	ret

SummonMinions_AISelectEffect:
	xor a
	ldh [hCurSelectionItem], a
	call CreateDeckCardList
	jr c, .done
	ld de, wDuelTempList
	; one or two places on the Bench
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld a, MAX_PLAY_AREA_POKEMON
	sub [hl]
	cp 3
	jr c, .got_number
	ld a, 2
.got_number
	ld b, a
.loop_cards
	ldh a, [hCurSelectionItem]
	cp b
	jr nc, .done
	ld a, [de]
	cp $ff
	jr z, .done
	inc de
	push de
	push bc
	call LoadCardDataToBuffer2_FromDeckIndex
	pop bc
	pop de
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	jr nc, .loop_cards ; not a Pokémon
	ld a, [wLoadedCard2Stage]
	or a
	jr nz, .loop_cards ; not a Basic one
	push de
	push bc
	call GetNextPositionInTempList
	pop bc
	pop de
	dec de
	ld a, [de]
	inc de
	ld [hl], a
	jr .loop_cards
.done
	call GetNextPositionInTempList
	ld [hl], $ff
	ret

SummonMinions_AddToHandEffect:
	ld hl, hTempList
.loop_add_to_hand
	ld a, [hli]
	ldh [hTempCardIndex_ff98], a
	cp $ff
	jr z, .finish
	push hl
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call PutHandPokemonCardInPlayArea
	call IsPlayerTurn
	pop hl
	jr c, .loop_add_to_hand
	push hl
	ldh a, [hTempCardIndex_ff98]
	ldtx hl, PlacedInArenaText
	call DisplayCardDetailScreen
	pop hl
	jr .loop_add_to_hand
.finish
	call ShuffleCardsInDeck
	ret

GiantTail_AIEffect:
	ld a, 70
	lb de, 0, 70
	call SetExpectedAIDamage
	ret

GiantTail_NoDamage50PercentEffect:
	ldtx de, AttackSuccessCheckText
	call TossCoin
	ret c ; heads
	xor a
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage
	call SetWasUnsuccessful
	ret

MagnetismEffect:
	ld b, 0
	ld a, DUELVARS_BENCH
	get_turn_duelist_var
.loop_bench
	ld a, [hli]
	cp $ff
	jr z, .calculate_damage
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2PokedexNumber]
	cp DEX_MAGNEMITE
	jr z, .is_magnemite_or_magneton
	cp DEX_MAGNETON
	jr nz, .loop_bench
.is_magnemite_or_magneton
	inc b
	jr .loop_bench
.calculate_damage
	ld a, b ; num Magnemite/Magneton in bench
	call ATimes10
	call AddToDamage
	ret

DarkMagnetonSonicboomEffect:
	ld hl, wDamage + 1
	set UNAFFECTED_BY_WEAKNESS_RESISTANCE_F, [hl]
	ret

MagneticLines_AISelectEffect:
	ld a, $ff
	ldh [hTemp_ffa0], a
	call CheckNonTurnDuelistHasBench
	ret c ; no bench
	call CreateBasicEnergyListAttachedToDefendingCard
	ret c ; no basic energy cards
	; just choose the first energy card
	; and give it to weakest bench Pokémon
	ld a, [wDuelTempList]
	ldh [hTemp_ffa0], a
	call AIFindTargetForBenchAttack
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

MagneticLines_PlayerSelectEffect:
	ld a, $ff
	ldh [hTemp_ffa0], a
	call CheckNonTurnDuelistHasBench
	ret c ; no bench
	call CreateBasicEnergyListAttachedToDefendingCard
	ret c ; no basic energy cards

	; select an energy card
	call SwapTurn
	xor a ; PLAY_AREA_ARENA
	ldtx de, ChooseEnergyCardToRemoveText
	call DisplayAttachedEnergyMenu
.select_energy
	call HandleAttachedEnergyMenuInput
	jr c, .select_energy
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a

	; select a Bench Pokémon to give it to
	call HasAlivePokemonInBench
.select_bench_pkmn
	call OpenPlayAreaScreenForSelection
	jr c, .select_bench_pkmn
	ldh [hTempPlayAreaLocation_ffa1], a
	call SwapTurn
	ret

MagneticLines_TransferEnergyEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z ; no card to transfer
	call HandleNoDamageOrEffect
	ret c ; no effect
	call SwapTurn
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld e, a
	call HandlePlayAreaCardNoDamageOrEffect
	jr c, .done

	; add to hand then attach it to Bench card
	ldh a, [hTemp_ffa0]
	call AddCardToHand
	call PutHandCardInPlayArea
	call IsPlayerTurn
	jr c, .done

	; show it to the player
	ldh a, [hTempPlayAreaLocation_ffa1]
	call DrawPlayAreaScreenToShowChanges

.done
	call SwapTurn
	; interestingly we consider this as discarding energy
	; for purposes of Mirror Move
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	call GetNonTurnDuelistVariable
	ld [hl], LAST_TURN_EFFECT_DISCARD_ENERGY
	ret

; creates list of all Basic Energy cards attached
; to defending card, and returns carry if no cards are found
CreateBasicEnergyListAttachedToDefendingCard:
	call SwapTurn
	ld c, CARD_LOCATION_ARENA
	ld de, wDuelTempList
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop_cards
	ld a, [hl]
	cp c
	jr nz, .next_card
	ld a, l
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	jr c, .next_card
	cp TYPE_ENERGY_DOUBLE_COLORLESS
	jr nc, .next_card
	ld a, l
	ld [de], a ; add card index
	inc de
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_cards
	ld a, $ff
	ld [de], a
	call SwapTurn
	ld a, [wDuelTempList]
	cp $ff
	jr z, .set_carry
	or a
	ret
.set_carry
	scf
	ret

EnergyBomb_CheckEnergy:
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	ld a, [wTotalAttachedEnergies]
	or a
	ret nz
	; doesn't have any energies
	ldtx hl, NoEnergyCardsText
	scf
	ret

EnergyBomb_PlayerSelectEffect:
	call CheckIfTurnDuelistHasBench
	jr c, .no_bench
	ld a, DUELVARS_DUELIST_TYPE
	get_turn_duelist_var
	cp DUELIST_TYPE_PLAYER
	jr z, .player_selection
	cp DUELIST_TYPE_LINK_OPP
	jr z, .link_opp
	ret

.link_opp
	call SetupPlayAreaScreen
	call PrintPlayAreaCardList_EnableLCD
	call SerialRecv8Bytes
	ld a, d
	cp $ff
	ret z ; done
	ldh [hTemp_ffa0], a
	ld a, e
	ldh [hTempPlayAreaLocation_ffa1], a
	call TransferEnergyToPlayAreaPkmn
	jr .link_opp

.player_selection
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	jr c, .no_energies
	call InitAndDrawCardListScreenLayout
	ldtx hl, PleaseSelectCardText
	ldtx de, EnergyCardText
	call SetCardListHeaderAndInfoText
.select_energy
	call DisplayCardList
	jr c, .select_energy
	ldh [hTemp_ffa0], a
	call HasAlivePokemonInBench
.select_bench_pkmn
	call OpenPlayAreaScreenForSelection
	jr c, .select_bench_pkmn
	ldh [hTempPlayAreaLocation_ffa1], a
	ld e, a
	ldh a, [hTemp_ffa0]
	ld d, a
	call SerialSend8Bytes
	call AddCardToHand
	call PutHandCardInPlayArea
	jr .player_selection

.no_energies
	; finish selection
	lb de, $ff, $ff
	call SerialSend8Bytes
	ret

.no_bench
	; discard all energies attached to Arena card
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	ld hl, wDuelTempList
.loop_discard
	ld a, [hli]
	cp $ff
	jr z, .done_discard
	call PutCardInDiscardPile
	jr .loop_discard
.done_discard
	xor a
	call DrawPlayAreaScreenToShowChanges
	ret

TransferEnergyToPlayAreaPkmn:
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld e, a
	ldh a, [hTemp_ffa0]
	call AddCardToHand
	call PutHandCardInPlayArea
	call PrintPlayAreaCardList_EnableLCD
	ret

LightningFlashEffect:
	ld a, SUBSTATUS2_LIGHTNING_FLASH
	call ApplySubstatus2ToDefendingCard
	ret

ThunderAttack_Paralysis50PercentEffect:
	ldtx de, ThunderAttackCheckText
	call TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
	call ParalysisEffect
	ret

ThunderAttack_RecoilEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; got heads
	ld a, 10
	call DealRecoilDamageToSelf
	ret

PoisonSeed_AIEffect:
	ld a, 10
	lb de, 10, 10
	call UpdateExpectedAIDamage_AccountForPoison
	ret

PoisonSeed_PoisonEffect:
	call PoisonEffect
	ret

MysteriousPowerEffect:
	call Confusion50PercentEffect
	ret

PoisonHorn_AIEffect:
	ld a, 10
	lb de, 10, 10
	call UpdateExpectedAIDamage_AccountForPoison
	ret

PoisonHorn_PoisonEffect:
	call PoisonEffect
	ret

PikachuLv5ThundershockEffect:
	call Paralysis50PercentEffect
	ret

NidoranFPoisonSting_AIEffect:
	ld a, 10 / 2
	lb de, 0, 10
	call UpdateExpectedAIDamage_AccountForPoison
	ret

NidoranFPoisonSting_Poison50PercentEffect:
	call Poison50PercentEffect
	ret

ShiningFingersEffect:
	call SleepEffect
	ret

SuspiciousSoundwaveEffect:
	call Confusion50PercentEffect
	ret

ToxicSpore_AIEffect:
	ld a, 20
	lb de, 20, 20
	call UpdateExpectedAIDamage_AccountForPoison
	ret

ToxicSpore_PoisonEffect:
	call PoisonEffect
	ret

PoliwagBubbleEffect:
	call Paralysis50PercentEffect
	ret

PoliwagBodySlamEffect:
	call Paralysis50PercentEffect
	ret

LickitungLickEffect:
	call Paralysis50PercentOrNoEffect
	ret

ChanseySingEffect:
	call Sleep50PercentOrNoEffect
	ret

SparkingKickEffect:
	call Paralysis50PercentEffect
	ret

SandshrewPoisonSting_AIEffect:
	ld a, 10 / 2
	lb de, 0, 10
	call UpdateExpectedAIDamage_AccountForPoison
	ret

SandshrewPoisonSting_Poison50PercentEffect:
	call Poison50PercentEffect
	ret

SeelIceBeamEffect:
	call Paralysis50PercentEffect
	ret

AuroraWaveEffect:
	call Confusion50PercentEffect
	ret

OnixBindEffect:
	call Paralysis50PercentEffect
	ret

KrabbyBubbleEffect:
	call Paralysis50PercentEffect
	ret

VoltorbThundershockEffect:
	call Paralysis50PercentEffect
	ret

RollingKickEffect:
	call Paralysis50PercentEffect
	ret

IcePunchEffect:
	call Paralysis50PercentEffect
	ret

ColdBreathEffect:
	call Sleep50PercentEffect
	ret

LaprasSingEffect:
	call Sleep50PercentOrNoEffect
	ret

AerodactylSupersonicEffect:
	call Confusion50PercentOrNoEffect
	ret

ArticunoIceBeamEffect:
	call Paralysis50PercentEffect
	ret

ArbokWrapEffect:
	call Paralysis50PercentEffect
	ret

VenonatPsybeamEffect:
	call Confusion50PercentEffect
	ret

WickedJabEffect:
	call Paralysis50PercentEffect
	ret

BellsproutStunSporeEffect:
	call Paralysis50PercentEffect
	ret

FadeToBlackEffect:
	call Confusion50PercentEffect
	ret

EerieLightEffect:
	call Confusion50PercentOrNoEffect
	ret

PersianAltPoisonClaws_AIEffect:
	ld a, 10 / 2
	lb de, 0, 10
	call UpdateExpectedAIDamage_AccountForPoison
	ret

PersianAltPoisonClaws_Poison50PercentEffect:
	call Poison50PercentEffect
	ret

KoffingLv14PoisonGas_AIEffect:
	ld a, 10 / 2
	lb de, 0, 10
	call UpdateExpectedAIDamage_AccountForPoison
	ret

KoffingLv14PoisonGas_Poison50PercentEffect:
	call Poison50PercentEffect
	ret

KoffingConfusionGasEffect:
	call Confusion50PercentEffect
	ret

ElectabuzzLv30ThundershockEffect:
	call Paralysis50PercentEffect
	ret

MagmarLv18Smog_AIEffect:
	ld a, 10 / 2
	lb de, 0, 10
	call UpdateExpectedAIDamage_AccountForPoison
	ret

MagmarLv18Smog_Poison50PercentEffect:
	call Poison50PercentEffect
	ret

WartortleBubbleEffect:
	call Paralysis50PercentEffect
	ret

; these are effect commands that Mirror Move uses
; in order to mimic last turn's attack.
; it covers all possible effect steps to perform its commands
; (i.e. selection for Amnesia and Energy discarding attacks, etc)
