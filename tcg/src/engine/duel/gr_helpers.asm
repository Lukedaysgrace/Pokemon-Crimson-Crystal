; What the effects in effect_functions_gr1.asm and effect_functions_gr2.asm need
; from other parts of the second game

_QueueStatusCondition::
	call SwapTurn
	call CheckIfArenaCardIsProtectedFromStatusCondition
	call SwapTurn
	jr nc, .not_protected
	ld a, c
	ld hl, wNoEffectFromWhichStatus
	or [hl]
	ld [hl], a
	ld a, EFFECT_FAILED_NO_EFFECT
	ld [wEffectFailed], a
	or a
	ret

.not_protected
	; insert new entry to wStatusConditionQueue
	ld hl, wStatusConditionQueueIndex
	push hl
	ld e, [hl]
	ld d, $00
	ld hl, wStatusConditionQueue
	add hl, de
	call SwapTurn
	ldh a, [hWhoseTurn]
	ld [hli], a
	call SwapTurn
	ld [hl], b ; mask of status to not overwrite
	inc hl
	ld [hl], c ; status to inflict
	pop hl
	; increment wStatusConditionQueueIndex by 3 (size of entry)
	inc [hl]
	inc [hl]
	inc [hl]
	scf
	ret

; load the ID of the turn holder's Pokemon at PLAY_AREA_* a to wTempTurnDuelistCardID
LoadPlayAreaCardID_ToTempTurnDuelistCardID::
	ld hl, wTempTurnDuelistCardID
	ld [wTempTurnDuelistPlayAreaLocation], a
	jr LoadPlayAreaCardID

; and to wTempNonTurnDuelistCardID
LoadPlayAreaCardID_ToTempNonTurnDuelistCardID::
	ld hl, wTempNonTurnDuelistCardID
	ld [wTempNonTurnDuelistPlayAreaLocation], a
;	fallthrough

LoadPlayAreaCardID:
	push de
	push hl
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	pop hl
	ld [hl], e
	inc hl
	ld [hl], d
	pop de
	ret

CheckIfHasSpaceInBench:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	cp MAX_PLAY_AREA_POKEMON
	ldtx hl, NoSpaceOnTheBenchText
	ccf
	ret

; b = attacking card Play Area location
; c = defending card Play Area location
; de = base damage
DamageCalculation::
	push bc
	ld a, c
	ld [wTempPlayAreaLocation_cceb], a
	xor a
	ld [wDamageEffectiveness], a
	ld a, b
	or a
	jr nz, .skip_damage_modifiers
	call HandleDamageModifiersEffects
.skip_damage_modifiers
	pop bc
	ld a, e
	or d
	ret z ; no damage

DamageCalculation_WeaknessAndResistance:
	ld a, b
	call GetPlayAreaCardColor
	call TranslateColorToWR
	ld b, a
	call CheckWhetherToApplyWeakness
	jr c, .check_resistance
	ld a, [wIsDamageToSelf]
	or a
	jr z, .not_self_damage_1
	ld a, [wTempPlayAreaLocation_cceb]
	call GetPlayAreaCardWeakness
	jr .got_weakness
.not_self_damage_1
	call SwapTurn
	ld a, [wTempPlayAreaLocation_cceb]
	call GetPlayAreaCardWeakness
	call SwapTurn
.got_weakness
	and b
	jr z, .check_resistance
	; double the damage
	sla e
	rl d
	ld hl, wDamageEffectiveness
	set WEAKNESS, [hl]

.check_resistance
	call CheckWhetherToApplyResistance
	jr c, .no_resistance
	ld a, [wIsDamageToSelf]
	or a
	jr z, .not_self_damage_2
	ld a, [wTempPlayAreaLocation_cceb]
	call GetPlayAreaCardResistance
	jr .got_resistance
.not_self_damage_2
	call SwapTurn
	ld a, [wTempPlayAreaLocation_cceb]
	call GetPlayAreaCardResistance
	call SwapTurn
.got_resistance
	and b
	jr z, .no_resistance
	ld hl, -30
	add hl, de
	ld e, l
	ld d, h
	ld hl, wDamageEffectiveness
	set RESISTANCE, [hl]
.no_resistance
	ret

; saves a to wCardSearchFunc and de to wCardSearchFuncParam
; input:
; - a = CARDSEARCH_* constant
; - de = parameter for card search function
SetCardSearchFuncParams:
	push hl
	ld [wCardSearchFunc], a
	ld hl, wCardSearchFuncParam
	ld [hl], e
	inc hl
	ld [hl], d
	pop hl
	ret

; runs the card search function loaded in wCardSearchFunc
; if the input card passes the predicate, then carry set is returned
; input:
; - a = card index
; - [wCardSearchFunc] = CARDSEARCH_* constant
; - wCardSearchFuncParam = parameter for func
; output:
; - carry set if input card passes all checks of the function
ExecuteCardSearchFunc:
	push hl
	push de
	push bc
	ld e, a
	ld a, [wCardSearchFunc]
	ld hl, .FuncTable
	call JumpToFunctionInTable
	pop bc
	pop de
	pop hl
	ret

.FuncTable:
	dw .SearchCardID                 ; CARDSEARCH_CARD_ID
	dw .SearchNidoran                ; CARDSEARCH_NIDORAN
	dw .SearchBasicFightingPkmn      ; CARDSEARCH_BASIC_FIGHTING_POKEMON
	dw .SearchBasicEnergy            ; CARDSEARCH_BASIC_ENERGY
	dw .SearchPkmn                   ; CARDSEARCH_POKEMON
	dw .SearchPokedexNumber          ; CARDSEARCH_POKEDEX_NUMBER
	dw .SearchDarkPkmn               ; CARDSEARCH_DARK_POKEMON
	dw .SearchPsychicEnergy          ; CARDSEARCH_PSYCHIC_ENERGY
	dw .SearchEvolutionPkmn          ; CARDSEARCH_EVOLUTION_POKEMON
	dw .Func_24df6                   ; CARDSEARCH_UNK_9
	dw .SearchTrainer                ; CARDSEARCH_TRAINER
	dw .SearchEvolutionColorlessPkmn ; CARDSEARCH_EVOLUTION_COLORLESS_POKEMON
	dw .SearchLightningEnergy        ; CARDSEARCH_LIGHTNING_ENERGY
	dw .Func_24df6                   ; CARDSEARCH_UNK_D
	dw .SearchBasicPkmn              ; CARDSEARCH_BASIC_POKEMON

.no_carry
	or a
	ret

; returns carry if input card has same card ID
; as wCardSearchFuncParam
.SearchCardID:
	ld a, e
	call GetCardIDFromDeckIndex
	ld hl, wCardSearchFuncParam + 1
	ld a, d
	cp [hl]
	jr nz, .no_carry
	dec hl
	ld a, e
	cp [hl]
	jr nz, .no_carry
	scf
	ret

; returns carry if input card is a NidoranF or NidoranM
.SearchNidoran:
	ld a, e
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2PokedexNumber]
	cp DEX_NIDORAN_F
	jr z, .is_nidoran
	cp DEX_NIDORAN_M
	jr nz, .no_carry
.is_nidoran
	scf
	ret

; returns carry if input card is a Basic Fighting Pokémon
.SearchBasicFightingPkmn:
	ld a, e
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_PKMN_FIGHTING
	jr nz, .no_carry
	ld a, [wLoadedCard2Stage]
	or a
	jr nz, .no_carry
	scf
	ret

; returns carry if input card is a Basic energy
.SearchBasicEnergy:
	ld a, e
	call GetCardIDFromDeckIndex
	call GetCardType
	cp TYPE_ENERGY_DOUBLE_COLORLESS
	jr nc, .no_carry
	and TYPE_ENERGY
	jr z, .no_carry
	scf
	ret

; returns carry if input card is a Pokémon Card
.SearchPkmn:
	ld a, e
	call GetCardIDFromDeckIndex
	call GetCardType
	cp TYPE_ENERGY
	jr nc, .no_carry
	scf
	ret

; returns carry if input card has same Pokédex number
; as wCardSearchFuncParam
.SearchPokedexNumber:
	ld a, e
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2PokedexNumber]
	ld hl, wCardSearchFuncParam
	cp [hl]
	jr nz, .no_carry
	scf
	ret

; returns carry if input card is a Dark Pokémon
.SearchDarkPkmn:
	ld a, e
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	jr nc, .no_carry
	ld a, [wLoadedCard2Dark]
	or a
	jr z, .no_carry ; not Dark
	scf
	ret

; returns carry if input card is a Psychic energy
.SearchPsychicEnergy:
	ld a, e
	call GetCardIDFromDeckIndex
	call GetCardType
	cp TYPE_ENERGY_PSYCHIC
	jp nz, .no_carry
	scf
	ret

; returns carry if input card is an Evolution Pokémon
.SearchEvolutionPkmn:
	ld a, e
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	jp nc, .no_carry
	ld a, [wLoadedCard2Stage]
	or a
	jp z, .no_carry
	scf
	ret

; returns carry if input card is a Trainer card
.SearchTrainer:
	ld a, e
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_TRAINER
	jp nz, .no_carry
	scf
	ret

; returns carry if input card is an Evolution Colorless Pokémon
.SearchEvolutionColorlessPkmn:
	ld a, e
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_PKMN_COLORLESS
	jp nz, .no_carry
	ld a, [wLoadedCard2Stage]
	or a
	jp z, .no_carry
	scf
	ret

; returns carry if input card is a Lightning energy
.SearchLightningEnergy:
	ld a, e
	call GetCardIDFromDeckIndex
	call GetCardType
	cp TYPE_ENERGY_LIGHTNING
	jp nz, .no_carry
	scf
	ret

; returns carry if input card is a Basic Pokémon
.SearchBasicPkmn:
	ld a, e
	call GetCardIDFromDeckIndex
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	jp nc, .no_carry
	ld a, [wLoadedCard2Stage]
	or a
	jp nz, .no_carry
	scf
	ret

.Func_24df6:
	scf
	ret

; displays the deck card selection screen for a specific target
; the target is set by a previous call to SetCardSearchFuncParams
; expected to be called after LookForCardsInDeck, since
; we need to know whether there is a valid target or not in wCardSearchResult
; input:
; - hl = info text ID
; - de = header text ID
; returns carry if no selection made, else return selection in [hTempCardIndex_ff98]
SelectCardSearchTarget:
	push hl
	push de
	call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	pop de
	pop hl
	call SetCardListHeaderAndInfoText
.loop
	; player input for selection
	call DisplayCardList
	jr c, .check_can_exit
	; is selected card valid selection?
	call ExecuteCardSearchFunc
	jr nc, .invalid_selection
	ld a, [wCardSearchResult]
	or a
	jr nz, .loop
	; valid selection
	ldh a, [hTempCardIndex_ff98]
	or a
	ret

.check_can_exit
	ld a, [wCardSearchResult]
	or a
	jr nz, .exit_without_selecting
.invalid_selection
	call PlaySFX_InvalidChoice
	jr .loop

.exit_without_selecting
	ld a, $ff
	scf
	ret

; input:
; - a = CARDSEARCH_* constant
; - de = parameter for card search function
; - hl = text to print while selecting target in deck
; - bc = target name to print in case target not found
; returns -1 in a if no valid target found in wDuelTempList
; and carry set if player agreed to check deck anyway
LookForCardsInDeck_GR:
	push hl
	push bc
	call SetCardSearchFuncParams
	ld a, [wDuelTempList]
	cp $ff
	jr z, .none_in_deck

	ld hl, wDuelTempList
.loop_deck
	ld a, [hli]
	cp $ff
	jr z, .none_in_deck
	call ExecuteCardSearchFunc
	jr nc, .loop_deck
	pop bc
	pop hl
	call DrawWideTextBox_WaitForInput
	xor a
	ld [wCardSearchResult], a
	ret

.none_in_deck
	pop hl
	call LoadTxRam2
	pop hl
	ldtx hl, NoTargetsInDeckText
	call DrawWideTextBox_WaitForInput
	ldtx hl, NoTargetsButCheckDeckPromptText
	call YesOrNoMenuWithText_SetCursorToYes
	ld a, $ff
	ld [wCardSearchResult], a
	ret

; get AI response to Challenge! card effect
; always declines
AIAcceptOrDeclineChallenge::
	; AI always declines challenge, which
	; corresponds to an output of TRUE
	ld a, TRUE
	ldh [hTemp_ffa0], a
	ret

; looks like scrapped code to select Pokémon in the deck for AI
; AI selects no cards
AIDecideChallengeCards::

	; iterate list to find terminating byte...
	ld hl, hTempList
.loop
	ld a, [hli]
	cp $ff
	jr nz, .loop
	; ...then load a terminating byte in next position
	; (signalling that no cards were chosen)
	ld a, $ff
	ld [hl], a
	ret

AIChooseCardsToDrawFromComputerError::
	; choose so that at least 10 cards
	; are remaining in the deck after drawing
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	get_turn_duelist_var
	ld b, a
	ld a, DECK_SIZE - 10
	sub b
	jr c, .dont_draw
	; if less than 6, draw that amount of cards
	cp 6
	ret c
	; no risk of having less than 10 cards left,
	; draw max amount of cards
	ld a, 5
	ret

.dont_draw
	xor a
	ret

; handles player selection when opponent
; accepts challenge due to the effects of Challenge! card
HandleChallengeCardPlayerSelection:
	ldh a, [hTemp_ffa0]
	ldh [hCurSelectionItem], a
	call CreateDeckCardList
	jr nc, .has_deck_cards
	; no cards
	ldtx hl, NoCardsLeftInTheDeckText
	call DrawWideTextBox_WaitForInput
	jr .done_selection

.has_deck_cards
	call CheckIfHasSpaceInBench
	jr nc, .has_space_in_bench
	call DrawWideTextBox_WaitForInput
	ldtx hl, NoTargetsButCheckDeckPromptText
	call YesOrNoMenuWithText_SetCursorToYes
	jr c, .done_selection

	; no space in Bench, but player chose to look at deck anyway
	call CreateDeckCardList ; unnecessary, already done above
	call InitAndDrawCardListScreenLayout
	ldtx hl, ChooseCardToCheckText
	ldtx de, DuelistDeckText
	call SetCardListHeaderAndInfoText
	ld a, PAD_A | PAD_START
	ld [wNoItemSelectionMenuKeys], a
	call DisplayCardList
	jr .done_selection

.has_space_in_bench
	; get number of maximum cards that can select
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld a, MAX_PLAY_AREA_POKEMON
	sub [hl]
	ld [wNumberOfCardsToOrder], a
.start_selection
	call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, ChooseBasicPokemonText
	ldtx de, DuelistDeckText
	call SetCardListHeaderAndInfoText
.loop_selection
	call DisplayCardList
	ldh [hTempCardIndex_ff98], a
	cp MENU_CANCEL
	jr z, .try_cancel ; player cancelled operation
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	jr nc, .loop_selection ; not Pkmn
	ld a, [wLoadedCard2Stage]
	or a
	jr nz, .loop_selection ; not Basic
	; add this Basic Pokémon to hTempList
	call GetNextPositionInTempList
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	call RemoveCardFromDuelTempList
	jr c, .done_selection
	; check if we are done selecting
	ld hl, wNumberOfCardsToOrder
	dec [hl]
	jr nz, .start_selection

.done_selection
	call GetNextPositionInTempList
	ld [hl], $ff ; terminating byte
	ldh a, [hCurSelectionItem]
	ldh [hTemp_ffa0], a
	ret

.try_cancel
	; prompt player if they still want to exit
	; since they can still select more cards
	ld a, [wNumberOfCardsToOrder]
	ld l, a
	ld h, $00
	call LoadTxRam3
	ldtx hl, MaySelectMoreCardsButQuitPromptText
	call YesOrNoMenuWithText
	jr c, .start_selection
	jr .done_selection

; draws a menu on screen for selecting number of cards
; that player chooses to draw from the deck
; due to the effects of Computer Error
HandleComputerErrorPlayerSelection:
	call EmptyScreen
	lb de, 0, 0
	lb bc, 20, 13
	call DrawRegularTextBox
	ldtx hl, ComputerErrorPromptText
	call DrawWideTextBox_PrintText

	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	get_turn_duelist_var
	ld a, DECK_SIZE
	sub [hl]
	; a = num cards in deck
	ld c, 5
	cp c
	jr nc, .got_num_cards
	ld c, a ; load num cards left
.got_num_cards
	inc c ; plus 1 due to 0
	ld a, c
	ld [wNumCardsBeingDrawn], a

	; draws 0 1 2 3 4 5
	lb de, 2, 2
	ld b, SYM_0
.loop_draw_numbers
	push bc
	ld a, b
	ld c, e
	ld b, d
	call WriteByteToBGMap0
	push de
	inc d ; y + 1
	ldtx hl, EffectTargetCardsUnitText
	call InitTextPrinting_ProcessTextFromID
	pop de
	pop bc
	inc e ; increment x
	inc b ; increment digit to draw
	dec c
	jr nz, .loop_draw_numbers

	call EnableLCD
	ld hl, .MenuParameters
	xor a
	call InitializeMenuParameters
	ld a, [wNumCardsBeingDrawn]
	ld [wNumMenuItems], a
.loop_input
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input
	cp MENU_CANCEL
	jr z, .loop_input ; mandatory
	ldh a, [hCurMenuItem]
	ret

.MenuParameters:
	menu_params 1, 2, 1, 6, SYM_CURSOR_R, SYM_SPACE, NULL

PrintHowManyCardsLinkOpponentChoseDueToChallenge:
	ldh a, [hTemp_ffa0]
	sub $02
	ld hl, wTxRam3
	ld [hli], a
	ld [hl], $00
	inc hl
	push hl
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld a, [wTxRam3]
	add [hl]
	pop hl
	ld [hli], a
	ld [hl], TX_END
	ldtx hl, DuelistSelectsPokemonTotalNumberText
	call DrawWideTextBox_WaitForInput
	ret
