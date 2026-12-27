; Effects of the cards from the second game, from its engine/duel/effect_functions2.asm.
; What both games have in common is in effect_functions.asm.

ImposterOaksRevenge_CheckHand:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	get_turn_duelist_var
	cp 2
	; return carry if no card to discard for effect
	ldtx hl, NotEnoughCardsInHandText
	ret

ImposterOaksRevenge_PlayerSelectEffect:
	ldtx hl, ChooseCardFromHandToDiscardText
	call DrawWideTextBox_WaitForInput
	call CreateHandCardList
	ldh a, [hTempCardIndex_ff9f]
	call RemoveCardFromDuelTempList
	call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	call DisplayCardList
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a
	ret

ImposterOaksRevenge_ReturnHandAndDrawEffect:
	; discard selected card
	ldh a, [hTemp_ffa0]
	call RemoveCardFromHand
	call PutCardInDiscardPile

	; shuffle other duelist's hand into deck
	call SwapTurn
	call CreateHandCardList
	call SortCardsInDuelTempListByID
	ld hl, wDuelTempList
.loop_return_to_deck
	ld a, [hli]
	cp $ff
	jr z, .shuffle
	call RemoveCardFromHand
	call ReturnCardToDeck
	jr .loop_return_to_deck
.shuffle
	call ShuffleCardsInDeck

	; draw 4 cards
	ld a, 4
	call DisplayDrawNCardsScreen
	ld c, 4
.loop_draw
	call DrawCardFromDeck
	jr c, .done
	call AddCardToHand
	dec c
	jr nz, .loop_draw

.done
	call SwapTurn
	ret

SleepCardEffect:
	ldtx de, IfHeadsInflictSleepText
	call TossCoin
	ret nc ; got tails

	call DrawDuelMainScene

	call SwapTurn
	call CheckIfArenaCardIsProtectedFromStatusCondition
	push af
	call SwapTurn
	ld a, ATK_ANIM_SLEEP
	call PlaySpecialAttackAnimation
	pop af
	jr nc, .sleep
	; is unaffected
	ldtx hl, ThereWasNoEffectText
	call DrawWideTextBox_WaitForInput
	ret

.sleep
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	and PSN_DBLPSN
	or ASLEEP
	ld [hl], a
	; reset changed type
	ld l, DUELVARS_ARENA_CARD_CHANGED_TYPE
	ld [hl], 0
	; reset Poison Mist flag
	ld l, DUELVARS_ARENA_CARD_FLAGS
	res AFFECTED_BY_POISON_MIST_F, [hl]
	call DrawDuelHUDs
	ret

DiggerEffect:
.toss_coin
	ldtx de, DiggerCheckText
	call TossCoin
	jr nc, .user_got_tails
	call SwapTurn
	ldtx de, DiggerCheckText
	call TossCoin
	jr nc, .other_got_tails
	call SwapTurn
	jr .toss_coin
.user_got_tails
	call .Deal10Damage
	jr .after_damage
.other_got_tails
	call .Deal10Damage
	call SwapTurn
.after_damage
	call HandleDestinyBondAndBetweenTurnKnockOuts
	ret

.Deal10Damage:
	ld b, PLAY_AREA_ARENA
	ld de, 10
	call InflictEnergyOrTrainerCardDamage
	ret

; input:
; - b = PLAY_AREA_* card
; - de = damage
InflictEnergyOrTrainerCardDamage:
	push hl
	push de
	push bc
	; for the Bench
	ld c, ATK_ANIM_BENCH_HIT
	ld a, b
	or a
	jr nz, .got_anim
	; for the Arena card
	ld c, ATK_ANIM_ENERGY_TRAINER_DAMAGE
	ldh a, [hWhoseTurn]
	ld hl, wWhoseTurn
	cp [hl]
	jr nz, .got_anim
	ld c, ATK_ANIM_RECOIL_HIT
.got_anim
	ld a, c
	ld [wLoadedAttackAnimation], a

	push de
	ld a, b
	call LoadPlayAreaCardID_ToTempNonTurnDuelistCardID
	pop de
	ld a, b
	or a
	jr nz, .got_final_damage
	push bc
	; a = 0
	ld [wNoDamageOrEffect], a
	ld a, POKEMON_POWER
	ld [wLoadedAttackCategory], a
	call HandleDamageReductionExceptSubstatus2
	pop bc
	bit 7, d
	jr z, .got_final_damage
	ld de, 0 ; avoid underflow
.got_final_damage
	ldh a, [hWhoseTurn]
	push af
	push bc
	ld a, b
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	ld c, $00
	ld a, [wWhoseTurn]
	ldh [hWhoseTurn], a
	call PlayAttackAnimation_DealAttackDamageSimple
	pop bc
	pop af
	ldh [hWhoseTurn], a
	ld a, b
	call PrintPlayAreaCardKnockedOutIfNoHP
	pop bc
	pop de
	pop hl
	ret

TheBosssWay_CheckDeck:
	call CheckIfDeckIsEmpty
	ret

TheBosssWay_PlayerSelectEffect:
	call CreateDeckCardList
	ldtx hl, ChooseADarkEvolutionCardText
	ldtx bc, EffectTargetDarkPokemonText
	ld a, CARDSEARCH_DARK_POKEMON
	call LookForCardsInDeck_GR
	jr c, .got_selection
	ldtx hl, ChooseADarkPokemonText
	ldtx de, DuelistDeckText
	call SelectCardSearchTarget
.got_selection
	ldh [hTemp_ffa0], a
	ret

TheBosssWay_AddToHandEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	jr z, .finish ; no valid selection

	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call IsPlayerTurn
	jr c, .finish

	; show card to player
	ldh a, [hTemp_ffa0]
	ldtx hl, WasPlacedInTheHandText
	call DisplayCardDetailScreen

.finish
	call ShuffleCardsInDeck
	ret

GoopGasAttackEffect:
	ld a, 2 ; effect is active for 2 turns (user and opponent's turn)
	ld [wGoopGasAttackActiveTurns], a
	call ResetChangedTypes
	ret

RocketsSneakAttack_PlayerSelectEffect:
	; default to invalid selection
	ld a, $ff
	ldh [hTemp_ffa0], a

	call SwapTurn
	call CreateHandCardList
	jr nc, .has_hand_cards
	ldtx hl, DuelistHasNoCardsInHandText
	call DrawWideTextBox_WaitForInput
	jr .done
.has_hand_cards
	call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, ChooseATrainerCardText_2
	ldtx de, DuelistHandText
	call SetCardListHeaderAndInfoText
.loop_selection
	call DisplayCardList
	jr c, .check_if_can_exit
	ldh a, [hTempCardIndex_ff98]
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_TRAINER
	jr nz, .loop_selection
	; is Trainer
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a
	jr .done

.check_if_can_exit
; player tried exiting
	; check if a Trainer card can be selected (mandatory)
	; if yes, then don't allow exiting
	ld hl, wDuelTempList
.loop_check
	ld a, [hli]
	cp $ff
	jr z, .done
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_TRAINER
	jr nz, .loop_check
	; has Trainer card, go back to previous loop
	jr .loop_selection
.done
	call SwapTurn
	ret

RocketsSneakAttack_ReturnToDeckEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z ; no selection
	call SwapTurn
	call RemoveCardFromHand
	call ReturnCardToDeck
	call ShuffleCardsInDeck
	call SwapTurn
	ret

HereComesTeamRocketEffect:
	ld a, TRUE
	ld [wPrizeCardsFaceUp], a
	ret

NightlyGarbageRun_CheckDiscardPile:
	call CreatePokemonAndBasicEnergyCardListFromDiscardPile
	ldtx hl, NoRecoverableCardsInDiscardPileText
	ret

NightlyGarbageRun_PlayerSelectEffect:
	xor a
	ldh [hCurSelectionItem], a
	ldtx hl, NightlyGarbageRunPromptText
	call DrawWideTextBox_WaitForInput

	; handles player selection of cards in Discard Pile
	call CreatePokemonAndBasicEnergyCardListFromDiscardPile
.loop_select
	call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, ChooseACardToReturnToDeckText
	ldtx de, DuelistDiscardPileText
	call SetCardListHeaderAndInfoText
	call DisplayCardList
	jr nc, .select_card
	ld a, 3
	call AskWhetherToQuitSelectingCards
	jr c, .loop_select
	jr .finished
.select_card
	; add this card to list and loop back if not finished
	ldh a, [hTempCardIndex_ff98]
	get_turn_duelist_var
	call GetNextPositionInTempList
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	call RemoveCardFromDuelTempList
	jr c, .finished
	; needs 3 targets
	ldh a, [hCurSelectionItem]
	cp 3
	jr c, .loop_select
.finished
	call GetNextPositionInTempList
	ld [hl], $ff
	or a
	ret

NightlyGarbageRun_ReturnToDeckEffect:
	ld hl, hTemp_ffa0
	ld de, wDuelTempList
.loop_return_to_deck
	ld a, [hli]
	ld [de], a
	inc de
	cp $ff
	jr z, .done_return
	call MoveDiscardPileCardToHand
	call ReturnCardToDeck
	jr .loop_return_to_deck
.done_return
	call IsPlayerTurn
	jr c, .finish
	; display list to player
	call DisplayCardListDetails
.finish
	call ShuffleCardsInDeck
	ret

; creates list in wDuelTempList with all Pokémon cards
; and Basic energy cards in turn-holder's Discard Pile
; returns carry if Black Hole is active or no such cards
CreatePokemonAndBasicEnergyCardListFromDiscardPile:
	; create list of Pokémon and Basic energy cards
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
	jr c, .add_card_to_list ; pkmn cards
	cp TYPE_ENERGY_DOUBLE_COLORLESS
	jr nc, .next_card
	and TYPE_ENERGY
	jr z, .next_card
	; basic energies
.add_card_to_list
	ld a, [hl]
	ld [de], a
	inc de
.next_card
	dec l
	dec b
	jr nz, .loop_discard_pile
	ld a, $ff ; terminating byte
	ld [de], a

	ld a, [wDuelTempList + 0]
	cp $ff
	jr z, .no_cards
	or a
	ret
.no_cards
	scf
	ret

PotionEnergyEffect:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld e, a
	call GetCardDamageAndMaxHP
	or a
	ret z ; no damage
	ld a, 10
	call HealPlayAreaPokemon
	ret

FullHealEnergyEffect:
	ldh a, [hTempPlayAreaLocation_ff9d]
	or a
	ret nz ; nothing to do on Bench
	ld a, ATK_ANIM_FULL_HEAL
	call PlaySpecialAttackAnimation

	; clear any status and redraw HUDs
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	ld [hl], NO_STATUS
	call DrawDuelHUDs
	ret

RainbowEnergyEffect:
	; deals 10 damage to Play Area card
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	ld de, 10
	call InflictEnergyOrTrainerCardDamage
	call HandleDestinyBondAndBetweenTurnKnockOuts
	ret

Challenge_PlayerAndOpponentSelectEffect:
	ld a, DUELVARS_DUELIST_TYPE
	call GetNonTurnDuelistVariable
	cp DUELIST_TYPE_LINK_OPP
	jr z, .link_opp
	cp DUELIST_TYPE_PLAYER
	jr z, .player

; ai opponent
	call SwapTurn
	call AIAcceptOrDeclineChallenge
	call SwapTurn
	call .ProcessResponse
	ret c ; declined

	; this is unreachable, AI always declines
	; seems like an attempt was made to have AI work with
	; this card, but then it was scrapped for simplicity
	call HandleChallengeCardPlayerSelection
	call SwapTurn
	call AIDecideChallengeCards
	call SwapTurn
	xor a
	ldh [hTemp_ffa0], a
	ret

.player
	call SwapTurn
	call DrawDuelMainScene
	ldtx hl, ChallengePromptText
	call YesOrNoMenuWithText
	call SwapTurn
	call .ProcessResponse
	ret c ; declined

	; have player select cards
	call HandleChallengeCardPlayerSelection

	; have AI select cards, but HandleChallengeCardPlayerSelection
	; only works for player selection
	call SwapTurn
	call HandleChallengeCardPlayerSelection
	call SwapTurn

	xor a
	ldh [hTemp_ffa0], a
	ret

.link_opp
	ld a, OPPACTION_REACT_TO_CHALLENGE
	call SetOppAction_SerialSendDuelData
.loop_wait_response
	call SerialRecvByte
	jr nc, .got_response
	halt
	nop
	jr .loop_wait_response
.got_response
	call .ProcessResponse
	ret c ; declined

	; handle player's selection of cards
	call HandleChallengeCardPlayerSelection

	; send selection to link opponent
	ld a, OPPACTION_ACCEPT_CHALLENGE_PUT_BASIC_PKMN
	call SetOppAction_SerialSendDuelData

	; await other player's selection
	ldtx hl, SelectingPokemonFromDeckText
	call DrawWideTextBox_PrintText
	call SerialRecvDuelData
	call SwapTurn
	ldh a, [hCurSelectionItem]
	ld e, a
	ldh a, [hTemp_ffa0]
	sub e
	inc a
	ldh [hTemp_ffa0], a
	call PrintHowManyCardsLinkOpponentChoseDueToChallenge
	call SwapTurn
	xor a
	ldh [hTemp_ffa0], a
	ret

; input:
; - a = TRUE if declined challenge, FALSE if accepted
; output:
; - carry set if challenge was declined
; - either way, $1 is loaded to hTemp_ffa0
.ProcessResponse:
	ldh [hTemp_ffa0], a
	ldtx hl, ChallengeDeclinedText
	or a
	scf ; carry set
	jr nz, .print_text
	ldtx hl, ChallengeAcceptedText
	ld a, $01
	ldh [hTemp_ffa0], a
	or a ; carry not set
.print_text
	push af
	call SwapTurn
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	pop af
	ret

Challenge_DrawOrPlaceInPlayAreaEffect:
	ld hl, hTemp_ffa0
	ld a, [hli]
	or a
	jr z, .loop_add_to_play_area_player

; challenge was declined, draw 2 cards
	ldh a, [hTempCardIndex_ff9f]
	call RemoveCardFromHand
	ld a, 2
	call DisplayDrawNCardsScreen
	ld c, 2
.loop_draw
	call DrawCardFromDeck
	jr c, .done_draw
	ldh [hTempCardIndex_ff98], a
	call AddCardToHand
	call IsPlayerTurn
	jr nc, .next_draw
	push bc
	call DisplayPlayerDrawCardScreen
	pop bc
.next_draw
	dec c
	jr nz, .loop_draw
.done_draw
	ret

; hTempList holds 2 $ff-terminated lists of cards
; first is the player's cards, and the second is the opponent's cards
.loop_add_to_play_area_player
	ld a, [hli]
	cp $ff
	jr z, .done_add_to_play_area_player
	push hl
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call PutHandPokemonCardInPlayArea
	pop hl
	jr .loop_add_to_play_area_player

.done_add_to_play_area_player
	; shuffle deck
	push hl
	call ShuffleCardsInDeck
	pop hl

; process opponent's cards to add to Play Area
	call SwapTurn
.loop_add_to_play_area_opp
	ld a, [hli]
	cp $ff
	jr z, .done_add_to_play_area_opp
	push hl
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call PutHandPokemonCardInPlayArea
	pop hl
	jr .loop_add_to_play_area_opp

.done_add_to_play_area_opp
	; shuffle deck
	call ShuffleCardsInDeck
	call SwapTurn
	ret

BulbasaurFirstAid_DamageCheck:
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	ldtx hl, NoDamageCountersText
	cp 10
	ret

BulbasaurFirstAid_HealEffect:
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	or a
	ret z ; no damage to heal
	ld de, 10
	call ApplyAndAnimateHPRecovery
	ret

CharmanderGrowlEffect:
	ld a, SUBSTATUS2_GROWL
	call ApplySubstatus2ToDefendingCard
	ret

SquirtleWaterPowerEffect:
	ld a, SUBSTATUS1_NEXT_TURN_TRIPLE_DAMAGE
	call SetAttackDoubleOrTripleDamageNextTurn
	ret

MetapodGreenShieldEffect:
	scf
	ret

KakunaPoisonFluidEffect:
	scf
	ret

PidgeyQuickAttack_AIEffect:
	ld a, (10 + 30) / 2
	lb de, 10, 30
	call SetExpectedAIDamage
	ret

PidgeyQuickAttack_DamageBoostEffect:
	ld a, 20
	call AddDamageIfHeads
	ret

RattataTailWhipEffect:
	ldtx de, IfHeadsOpponentCannotAttackText
	call TossCoin
	jr nc, .tails
; heads
	ld a, SUBSTATUS2_TAIL_WAG
	call ApplySubstatus2ToDefendingCard
	ret
.tails
	ld a, ATK_ANIM_TAIL_WHIP_FAILED
	ld [wLoadedAttackAnimation], a
	call SetWasUnsuccessful
	ret

PikachuAgilityEffect:
	ldtx de, IfHeadsDoNotReceiveDamageOrEffectText
	call TossCoin
	jr nc, .tails
; heads
	ld a, SUBSTATUS1_AGILITY
	call ApplySubstatus1ToAttackingCard
	ret
.tails
	ld a, ATK_ANIM_QUICK_ATTACK
	ld [wLoadedAttackAnimation], a
	ret

NidoranFTailWhipEffect:
	ldtx de, IfHeadsOpponentCannotAttackText
	call TossCoin
	jr nc, .tails
; heads
	ld a, SUBSTATUS2_TAIL_WAG
	call ApplySubstatus2ToDefendingCard
	ret
.tails
	ld a, ATK_ANIM_TAIL_WHIP_FAILED
	ld [wLoadedAttackAnimation], a
	call SetWasUnsuccessful
	ret

NidoranMFocusEnergyEffect:
	ld a, SUBSTATUS1_NEXT_TURN_DOUBLE_DAMAGE
	call SetAttackDoubleOrTripleDamageNextTurn
	ret

HornRush_AIEffect:
	ld a, 40
	lb de, 0, 40
	call SetExpectedAIDamage
	ret

HornRush_NoDamage50PercentEffect:
	ldtx de, AttackSuccessCheckText
	call TossCoin
	ret c ; heads
	xor a
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage
	call SetWasUnsuccessful
	ret

FollowMe_AssertPokemonInBench:
	call CheckNonTurnDuelistHasBench
	ret

FollowMe_SelectSwitchPokemon:
	ldtx hl, SelectBenchedPokemonToSwitchWithActiveText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	call HasAlivePokemonInBench
.loop
	call OpenPlayAreaScreenForSelection
	jr c, .loop ; mandatory selection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	call SwapTurn
	ret

FollowMe_GetBenchPokemonWithLowestHP:
	call AIFindTargetForBenchAttack
	ldh [hTemp_ffa0], a
	ret

FollowMe_SwitchDefendingPokemon:
	call SwapTurn
	call CheckIfDefendingPokemonIsProtectedFromSwitch
	jr c, .done
	ldh a, [hTemp_ffa0]
	ld e, a
	call HandlePlayAreaCardNoDamageOrEffect
	call nc, SwapArenaWithBenchPokemon
.done
	call SwapTurn
	xor a
	ld [wDuelDisplayedScreen], a
	ret

HelpingHandEffect_CheckUse:
	; can only use this Pkmn Power on the Bench
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldtx hl, CanOnlyBeUsedOnTheBenchText
	or a
	jr z, .set_carry
	call Func_6808d
	call CheckIfCanUsePkmnPowerThisTurn
	ret c ; cannot use Pkmn Power

	; only use if Arena card is statused
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	or a
	ret nz ; has status
	ldtx hl, NotAffectedByStatusText
.set_carry
	scf
	ret

HelpingHandEffect_PlayerSelectEffect:
	; set result as unsuccessful by default
	ld a, $ff
	ldh [hTempPlayAreaLocation_ffa1], a
	ldtx de, IfHeadsHeal1StatusOfYourActiveText
	call Serial_TossCoin
	jr c, .heads
	; tails, return
	or a
	ret
.heads
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	and PSN_DBLPSN
	jr z, .one_status_only
	; has poison
	ld a, [hl]
	and CNF_SLP_PRZ
	jr nz, .two_status
.one_status_only
	xor a
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

.two_status
	; choose between poison and whatever
	; other status Arena card has
	ld a, [hl]
	and CNF_SLP_PRZ
	ldtx hl, EffectTargetSleepText
	cp ASLEEP
	jr z, .got_status
	ldtx hl, EffectTargetParalysisText
	cp PARALYZED
	jr z, .got_status
	ldtx hl, EffectTargetConfusionText
.got_status
	call LoadTxRam2
	call DrawDuelMainScene
	ldtx hl, Choose1StatusToHealText
	call TwoItemHorizontalMenu
	ld e, PSN_DBLPSN ; keep poison, heal cnf/slp/prz
	ldh a, [hCurMenuItem]
	or a
	jr nz, .got_choice
	ld e, CNF_SLP_PRZ ; keep cnf/slp/prz, heal poison
.got_choice
	ld a, e
	ldh [hTempPlayAreaLocation_ffa1], a
	or a
	ret

HelpingHandEffect_HealStatusEffect:
	call SetUsedPkmnPowerThisTurnFlag
	ldh a, [hTempPlayAreaLocation_ffa1]
	cp $ff
	ret z ; got tails
	ld a, ATK_ANIM_FULL_HEAL
	call PlaySpecialAttackAnimation
	; hTempPlayAreaLocation_ffa1 holds mask to apply to status
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld e, a
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	and e
	ld [hl], a
	call DrawDuelHUDs
	ret

WigglytuffExpandEffect:
	ld a, SUBSTATUS1_REDUCE_BY_10
	call ApplySubstatus1ToAttackingCard
	ret

GolbatLv25LeechLifeEffect:
	ld hl, wDealtDamage
	ld e, [hl]
	inc hl
	ld d, [hl]
	call ApplyAndAnimateHPRecovery
	ret

Nosedive_Recoil50PercentEffect:
	ldtx de, IfTails40DamageToYourselfTooText
	call TossCoin
	ldh [hTemp_ffa0], a ; store coin toss result
	ret

Nosedive_RecoilEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; was heads
	ld a, 40
	call DealRecoilDamageToSelf
	ret

ScatterSpores_CheckDeckAndBench:
	call CheckIfDeckIsEmpty
	ret c ; return if deck empty
	call CheckIfHasSpaceInBench
	ret

ScatterSpores_PlayerSelectEffect:
	call CreateDeckCardList
	ldtx hl, ChooseAParasFromDeckText
	ldtx bc, EffectTargetParasText
	ld de, DEX_PARAS
	ld a, CARDSEARCH_POKEDEX_NUMBER
	call LookForCardsInDeck_GR
	jr c, .got_selection
	ldtx hl, ChooseAParasText
	ldtx de, DuelistDeckText
	call SelectCardSearchTarget
.got_selection
	ldh [hTemp_ffa0], a
	ret

ScatterSpores_AISelectEffect:
	ld de, DEX_PARAS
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

ScatterSpores_PlaceInPlayAreaEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	jr z, .no_selection
	ldh [hTempCardIndex_ff98], a
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call PutHandPokemonCardInPlayArea
	call IsPlayerTurn
	jr c, .no_selection
	; show card to player
	ldh a, [hTemp_ffa0]
	ldtx hl, PlacedOnBenchText
	call DisplayCardDetailScreen
.no_selection
	call ShuffleCardsInDeck
	ret

ParasectLeechLifeEffect:
	ld hl, wDealtDamage
	ld e, [hl]
	inc hl
	ld d, [hl]
	call ApplyAndAnimateHPRecovery
	ret

TwiddleEffect:
	; inflict confusion if heads
	; and sleep if tails
	ldtx de, ConfusedIfHeadsSleepIfTailsText
	call TossCoin
	jr c, .confusion
	call SleepEffect
	ret
.confusion
	call ConfusionEffect
	ret

PoliwrathHydroPumpEffect:
	lb bc, 3, 0
	call ApplyExtraWaterEnergy10DamageBonus
	ret

AbraPsychic_AIEffect:
	ld a, 10
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret

AbraPsychic_PlayerSelectEffect:
	call HandlePlayerSelectOppPlayAreaPkmn
	ret

AbraPsychic_AISelectEffect:
	call AIFindTargetForPlayAreaAttack
	ldh [hTemp_ffa0], a
	ret

AbraPsychic_ArenaDamageEffect:
	ldh a, [hTemp_ffa0]
	or a
	jr nz, .bench
	call PreparePlayAreaAttackAgainstArena
	ret c ; unaffected
	ld a, 10
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret
.bench
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ret

AbraPsychic_BenchDamageEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; is arena
	call SwapTurn
	ld b, a
	ld a, ATK_ANIM_PSYCHIC_BENCH
	ld [wLoadedAttackAnimation], a
	ld de, 10
	call DealDamageToPlayAreaPokemon
	call SwapTurn
	ret

GeodudeHardenEffect:
	ld a, SUBSTATUS1_PREVENT_LESS_THAN_30
	call ApplySubstatus1ToAttackingCard
	ret

FlameInferno_AIEffect:
	xor a ; useless
	call CreateListOfFireEnergyAttachedToArena
	lb de, 10, 50
	ld c, 10 ; base damage
	cp 2
	jr nc, .at_least_2
	; less than 2 fire energies
	add a ; *2
	call ATimes10
	add 10
	ld e, a ; max damage
	ld c, a
.at_least_2
	ld a, c ; expected damage
	call SetExpectedAIDamage
	ret

; output: [hTemp_ffa0] = number of cards to discard, and the cards in hTempList + 1,
; $ff-terminated, like FlameInferno_PlayerSelectEffect
FlameInferno_AISelectEffect:
	xor a ; 0 cards
	ldh [hTemp_ffa0], a
	dec a ; $ff
	ldh [hTempList + 1], a ; the list has to end even if nothing is chosen

	call CreateListOfFireEnergyAttachedToArena
	ret c ; no fire energies to discard
	ld c, a ; num of cards that can be discarded

	; first check if defending card can be KO'd with no discard
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	cp 20
	ret c ; can be KO'd, no need to boost damage

	; if defending card can be KO'd with 1 or 2 discards, then do it
	ld b, 1
	cp 40
	jr c, .got_num_to_discard ; hp < 40
	ld b, 2
	cp 60
	jr c, .got_num_to_discard ; 40 <= hp < 60
	; else, only discard if has more than 2 fire energies
	ld a, c
	cp 3
	ret c
.got_num_to_discard
	ld a, c
	cp b
	ret c ; need more cards to discard than has attached
	ld a, b
	ldh [hTemp_ffa0], a

	; select first b cards to discard
	ld hl, wDuelTempList
	ld de, hTempList + 1
.loop_select_cards
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .loop_select_cards
	ld a, $ff ; terminating byte
	ld [de], a
	ret

FlameInferno_PlayerSelectEffect:
	xor a
	ld [wAttachedEnergyMenuNumerator], a

	; start on 1 because hTemp_ffa0 will hold num cards discarded
	ld a, 1
	ldh [hCurSelectionItem], a

	; create list of fire energies
	call CreateListOfFireEnergyAttachedToArena
	jr c, .finish_list

	; start selection
	ldtx hl, ChooseUpTo2FireEnergyPlus20DamageForEachText
	call DrawWideTextBox_WaitForInput
	xor a
	call DisplayEnergyDiscardMenu

	ld a, 2 ; can select up to 2 cards
	ld [wAttachedEnergyMenuDenominator], a
.loop_selection
	call HandleAttachedEnergyMenuInput
	jr nc, .add_card
	; double-check if player wants to exit selection
	ld a, 2 + 1
	call AskWhetherToQuitSelectingCards
	jr nc, .finish_list ; player selected yes
	jr .next_card ; player selected no

.add_card
	ld hl, wAttachedEnergyMenuNumerator
	inc [hl]
	call GetNextPositionInTempList
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	call RemoveCardFromDuelTempList
	jr c, .finish_list
	ldh a, [hCurSelectionItem]
	cp 2 + 1
	jr nc, .finish_list
.next_card
	call UpdateAttachedEnergyMenu
	jr .loop_selection

.finish_list
	call GetNextPositionInTempList
	ld [hl], $ff ; terminating byte

	; also output num of cards discarded
	ld a, [wAttachedEnergyMenuNumerator]
	ldh [hTemp_ffa0], a
	or a
	ret

FlameInferno_DiscardAndDamageBoostEffect:
	; discard selected cards
	ld hl, hTempList + 1
.loop_discard
	ld a, [hli]
	cp $ff
	jr z, .calculate_damage_boost
	call PutCardInDiscardPile
	jr .loop_discard

.calculate_damage_boost
	ldh a, [hTemp_ffa0] ; num cards discarded
	add a
	call ATimes10
	call AddToDamage
	ret

KickAway_CheckBench:
	call HandleMandatorySwitchSelection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ret

KickAway_SwitchEffect:
	ldh a, [hTemp_ffa0]
	call HandleSwitchDefendingPokemonEffect
	ret

DoduoGrowlEffect:
	ld a, SUBSTATUS2_GROWL
	call ApplySubstatus2ToDefendingCard
	ret

TriAttack_AIEffect:
	ld a, (20 * 3) / 2
	lb de, 0, 60
	call SetExpectedAIDamage
	ret

TriAttack_MultiplierEffect:
	ld hl, 20
	call LoadTxRam3
	ldtx de, DamageCheckXDamageTimesHeadsText
	ld a, 3
	call TossCoinATimes
	add a
	call ATimes10
	call SetDefiniteDamage
	ret

LickitungStomp_AIEffect:
	ld a, (20 + 30) / 2
	lb de, 20, 30
	call SetExpectedAIDamage
	ret

LickitungStomp_DamageBoostEffect:
	ld a, 10
	call AddDamageIfHeads
	ret

ChanseyDoubleSlap_AIEffect:
	ld a, (20 * 2) / 2
	lb de, 0, 40
	call SetExpectedAIDamage
	ret

ChanseyDoubleSlap_MultiplierEffect:
	ld hl, 20
	call LoadTxRam3
	ldtx de, DamageCheckXDamageTimesHeadsText
	ld a, 2
	call TossCoinATimes
	add a
	call ATimes10
	call SetDefiniteDamage
	ret

DampeningShieldEffect:
	scf
	ret

Juggling_AIEffect:
	ld a, (10 * 4) / 2
	lb de, 0, 40
	call SetExpectedAIDamage
	ret

Juggling_MultiplierEffect:
	ld hl, 10
	call LoadTxRam3
	ldtx de, DamageCheckXDamageTimesHeadsText
	ld a, 4
	call TossCoinATimes
	call ATimes10
	call SetDefiniteDamage
	ret

SlicingThrow_AIEffect:
	ld a, (10 + 20) / 2
	lb de, 10, 20
	call SetExpectedAIDamage
	ret

SlicingThrow_DamageBoostEffect:
	ld a, 10
	call AddDamageIfHeads
	ret

EeveeLunge_AIEffect:
	ld a, 20
	lb de, 0, 20
	call SetExpectedAIDamage
	ret

EeveeLunge_NoDamage50PercentEffect:
	ldtx de, AttackSuccessCheckText
	call TossCoin
	ret c ; heads
	xor a
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage
	call SetWasUnsuccessful
	ret

Porygon3DAttack_AIEffect:
	ld a, (10 * 3) / 2
	lb de, 0, 30
	call SetExpectedAIDamage
	ret

Porygon3DAttack_MultiplierEffect:
	ld hl, 10
	call LoadTxRam3
	ldtx de, DamageCheckXDamageTimesHeadsText
	ld a, 3
	call TossCoinATimes
	call ATimes10
	call SetDefiniteDamage
	ret

PorygonLv18Conversion2_ResistanceCheck:
	call CheckIfAttackingCardHasResistance
	ret

PorygonLv18Conversion2_PlayerSelectEffect:
	call HandleConversion2PlayerSelection
	ret

PorygonLv18Conversion2_AISelectEffect:
	call AISelectConversion2Color
	ret

PorygonLv18Conversion2_ChangeResistanceEffect:
	call ChangeAttackingCardsResistance
	ret

GuardEffect:
	scf
	ret

RollOverEffect:
	call Sleep50PercentEffect
	call SwapTurn
	call SleepEffect
	call SwapTurn
	ret

PsycrushEffect:
	; go through all cards in opponent's deck
	; and count how many Psychic/Rainbow cards are in Play Area
	call SwapTurn
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
	ld c, 0
.loop_cards
	ld a, [hl]
	and CARD_LOCATION_PLAY_AREA
	jr z, .next_card
	ld a, l
	call GetCardIDFromDeckIndex
	cp16 RAINBOW_ENERGY
	jr z, .increment
	cp16 PSYCHIC_ENERGY
	jr nz, .next_card
.increment
	inc c
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_cards
	call SwapTurn

	; inflict 10 times that count
	ld a, c
	call ATimes10
	call SetDefiniteDamage
	ret

TheRocketsTrap_CheckHand:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetNonTurnDuelistVariable
	or a
	ret nz ; has cards
	ldtx hl, NoCardsInOpponentsHandText
	scf
	ret

TheRocketsTrap_ReturnToDeck50PercentEffect:
	ldtx de, TheRocketsTrapCheckText
	call TossCoin
	ret nc ; tails

	; shuffle other duelist's hand cards
	call SwapTurn
	call CreateHandCardList
	ld hl, wDuelTempList
	call ShuffleCards

	; place terminating byte on end of list
	ld a, $ff
	ld [wDuelTempList + 3], a

	; go through shuffled hand cards and add to wDuelTempList
	ld c, a ; -1
.loop_cards
	inc c
	ld a, [hli]
	cp $ff
	jr z, .got_cards
	call RemoveCardFromHand
	call ReturnCardToDeck
	jr .loop_cards
.got_cards
	ld l, c ; num of cards returned to deck
	ld h, $00
	call LoadTxRam3
	ldtx hl, ReturnedXCardsToDeckText
	call DrawWideTextBox_WaitForInput
	call ShuffleCardsInDeck
	call SwapTurn
	ret

FossilExcavation_DeckAndDiscardPileCheck:
	call CheckIfDeckIsEmpty
	ret nc ; deck not empty
	call CreateDiscardPileCardList
	ret c ; both deck and discard pile empty
	call CheckIfMysteriousFossilInList
	ldtx hl, NoFossilsInDiscardPileText
	ccf
	ret

FossilExcavation_AISelectEffect:
	; AI will get it from Deck if possible
	call CreateDeckCardList
	call CheckIfMysteriousFossilInList
	ld a, $00
	jr nc, .got_selection
	; otherwise fetch it from Discard Pile
	call CreateDiscardPileCardList
	call CheckIfMysteriousFossilInList
	ld a, $01
	jr nc, .got_selection
	ld a, $ff
.got_selection
	ldh [hTemp_ffa0], a
	; [hTempPlayAreaLocation_ffa1] already has deck index
	; of Mysterious Fossil because of CheckIfMysteriousFossilInList
	ret

; returns carry set if Mysterious Fossil is found in wDuelTempList
; also outputs first card it finds in [hTempPlayAreaLocation_ffa1]
CheckIfMysteriousFossilInList:
	ld hl, wDuelTempList
.loop_find
	ld a, [hli]
	ldh [hTempPlayAreaLocation_ffa1], a
	cp $ff
	ret z ; didn't find any
	call GetCardIDFromDeckIndex
	cp16 MYSTERIOUS_FOSSIL
	jr nz, .loop_find
	scf
	ret

FossilExcavation_PlayerSelectEffect:
.select_deck_or_discard_pile
	ldtx hl, ChooseDeckOrDiscardPileToCheckText
	call TwoItemHorizontalMenu
	ldh [hTemp_ffa0], a
	jr nc, .deck

; discard pile
	call CreateDiscardPileCardList
	jr c, .select_deck_or_discard_pile
	call CheckIfMysteriousFossilInList
	jr c, .pick_from_discard_pile
	; no Mysterious Fossil in Discard Pile
	ldtx hl, NoFossilsInDiscardPileText
	call DrawWideTextBox_WaitForInput
	jr .select_deck_or_discard_pile

.pick_from_discard_pile
	call InitAndDrawCardListScreenLayout
	ldtx de, DuelistDiscardPileText
	ldtx hl, ChooseAFossilText
	call SetCardListHeaderAndInfoText
.loop_discard_pile_input
	call DisplayCardList
	jr c, .loop_discard_pile_input
	ldh [hTempPlayAreaLocation_ffa1], a
	call GetCardIDFromDeckIndex
	cp16 MYSTERIOUS_FOSSIL
	jr nz, .loop_discard_pile_input
	ret

.deck
	call CreateDeckCardList
	jr c, .select_deck_or_discard_pile
	ldtx hl, ChooseAFossilFromDeckText
	ldtx bc, EffectTargetFossilText
	ld de, MYSTERIOUS_FOSSIL
	xor a ; CARDSEARCH_CARD_ID
	call LookForCardsInDeck_GR
	jr c, .got_selection
	ldtx hl, ChooseAFossilText
	ldtx de, DuelistDeckText
	call SelectCardSearchTarget
.got_selection
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

FossilExcavation_AddToHandEffect:
	ldh a, [hTemp_ffa0]
	or a
	jr z, .get_from_deck

	; get from Discard Pile
	ldh a, [hTempPlayAreaLocation_ffa1]
	ldh [hTempCardIndex_ff98], a
	call MoveDiscardPileCardToHand
	call AddCardToHand
	call IsPlayerTurn
	ret c
	; display it to the player
	call DisplayPlayerDrawCardScreen
	ret

.get_from_deck
	ldh a, [hTempPlayAreaLocation_ffa1]
	ldh [hTempCardIndex_ff98], a
	cp $ff
	jr z, .finish ; no valid card in deck
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call IsPlayerTurn
	jr c, .finish
	; display it to the player
	call DisplayPlayerDrawCardScreen
.finish
	call ShuffleCardsInDeck
	ret

MoonStone_DeckCheck:
	call CheckIfDeckIsEmpty
	ret

MoonStone_AISelectEffect:
	; AI always chooses no target here since
	; this is handled in Trainer-specific logic
	ld a, $ff
	ldh [hTemp_ffa0], a
	ret

MoonStone_PlayerSelectEffect:
	call CreateDeckCardList
	ldtx hl, ChooseAColorlessEvolutionCardText
	ldtx bc, EffectTargetColorlessEvolutionCardText
	ld a, CARDSEARCH_EVOLUTION_COLORLESS_POKEMON
	call LookForCardsInDeck_GR
	jr c, .got_selection
	ldtx hl, ChooseAColorlessEvolutionPokemonText
	ldtx de, DuelistDeckText
	call SelectCardSearchTarget
.got_selection
	ldh [hTemp_ffa0], a
	ret

MoonStone_AddToHandEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	jr z, .finish
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call IsPlayerTurn
	jr c, .finish
	ldh a, [hTemp_ffa0]
	ldtx hl, WasPlacedInTheHandText
	call DisplayCardDetailScreen
.finish
	call ShuffleCardsInDeck
	ret

MaxRevive_DiscardPileAndHandCheck:
	call CheckIfHasSpaceInBench
	ret c ; no space in Bench
	call CreateBasicPkmnCardListFromDiscardPile
	ret c ; no Basics
	call CreateEnergyCardListFromHand
	ldtx hl, NotEnoughEnergyCardsInHandText
	cp 2 ; carry set if less than 2 energy cards in hand
	ret

MaxRevive_PlayerSelectEffect:
	ldtx hl, Choose2EnergyCardsFromHandToDiscardText
	ldtx de, ChooseTheCardToDiscardText
	push de
	call DrawWideTextBox_WaitForInput
	call CreateEnergyCardListFromHand
	xor a
	ldh [hCurSelectionItem], a
	pop hl
.loop_select_energy_cards
	push hl
	call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	pop hl
	call SetCardListInfoBoxText
	push hl
	call DisplayCardList
	pop hl
	jr c, .cancelled
	push hl
	call GetNextPositionInTempList
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	call RemoveCardFromDuelTempList
	pop hl
	ldh a, [hCurSelectionItem]
	cp 2
	jr c, .loop_select_energy_cards

	; energy cards in hand done, now select Pkmn in Discard Pile
	call CreateBasicPkmnCardListFromDiscardPile
	call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, PleaseSelectCardText
	ldtx de, DuelistDiscardPileText
	call SetCardListHeaderAndInfoText
	call DisplayCardList
	jr c, .cancelled
	ldh a, [hTempCardIndex_ff98]
	ldh [hTempList + 2], a
	or a
	ret

.cancelled
	scf
	ret

MaxRevive_DiscardAndPlaceInBenchEffect:
	ld hl, hTempList
	ld a, [hli] ; first energy
	call RemoveCardFromHand
	call PutCardInDiscardPile
	ld a, [hli] ; second energy
	call RemoveCardFromHand
	call PutCardInDiscardPile

	ld a, [hl] ; pkmn card
	call MoveDiscardPileCardToHand
	call AddCardToHand
	call PutHandPokemonCardInPlayArea

	call IsPlayerTurn
	jr c, .done
	ldh a, [hTempList + 2]
	ldtx hl, PlacedOnBenchText
	call DisplayCardDetailScreen
.done
	ret

MasterBall_DeckCheck:
	call CheckIfDeckIsEmpty
	ret

MasterBall_PlayerSelectEffect:
	ld c, 7
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	get_turn_duelist_var
	ld a, DECK_SIZE
	sub [hl]
	; a = number of cards in deck
	cp c
	jr nc, .got_num_cards
	; less than 7 cards, load c with num of card in deck
	ld c, a

.got_num_cards
	; create list at wDuelTempList
	; with top c cards
	ld de, wDuelTempList
	ld a, [hl]
	add DUELVARS_DECK_CARDS
	ld l, a
.loop_create_list
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .loop_create_list
	ld a, $ff ; terminating byte
	ld [de], a

	; show selection screen
	call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, ChooseBasicOrEvolutionCardText
	ldtx de, DuelistDeckText
	call SetCardListHeaderAndInfoText
.loop_selection
	call DisplayCardList
	jr c, .try_exit
	ldh [hTemp_ffa0], a
	call CheckIfCardIsNotPkmn
	jr c, .loop_selection ; not a Pkmn
.done
	or a
	ret

.try_exit
	; only exit if player cannot choose a Pokémon card
	; will exit with $ff in hTemp_ffa0, in case there are no valid targets
	ld hl, wDuelTempList
.loop_check
	ld a, [hli]
	ldh [hTemp_ffa0], a
	cp $ff
	jr z, .done
	call CheckIfCardIsNotPkmn
	jr nc, .loop_selection
	jr .loop_check

MasterBall_AddToHandEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	jr z, .finish
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	ldh [hTempCardIndex_ff98], a
	call IsPlayerTurn
	jr c, .finish
	call DisplayPlayerDrawCardScreen
.finish
	call ShuffleCardsInDeck
	ret

; returns carry if card index given in a
; is not a Pokémon card
CheckIfCardIsNotPkmn:
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	ccf
	; carry set if is not Pkmn
	ret

PokemonRecall_DiscardPileCheck:
	jr CreateListOfEvolutionCardsFromDiscardPile

PokemonRecall_PlayerSelectEffect:
	call CreateListOfEvolutionCardsFromDiscardPile
	call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, PleaseSelectCardText
	ldtx de, DuelistDiscardPileText
	call SetCardListHeaderAndInfoText
	call DisplayCardList
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a
	; if player cancelled during DisplayCardList,
	; then carry is set here and effect will not continue
	ret

PokemonRecall_AddToHandEffect:
	ldh a, [hTemp_ffa0]
	call MoveDiscardPileCardToHand
	call ReturnCardToDeck
	call IsPlayerTurn
	ret c
	ldtx hl, CardWasChosenText
	ldh a, [hTemp_ffa0]
	call DisplayCardDetailScreen
	ret

CreateListOfEvolutionCardsFromDiscardPile:
	; create list of Evolution cards in Discard Pile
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
	jr z, .next_card
	; is Evolution card
	ld a, [hl]
	ld [de], a
	inc de
.next_card
	dec l
	dec b
	jr nz, .loop_discard_pile
	ld a, $ff ; terminating byte
	ld [de], a

	ld a, [wDuelTempList + 0]
	cp $ff
	jr z, .no_evolution_cards
	or a
	ret
.no_evolution_cards
	ldtx hl, NoEvolutionCardsInDiscardPileText
	scf
	ret

BillsComputerEffect:
	; cannot use card
	ldtx hl, CannotUseText
	scf
	ret

ComputerError_DecksCheck:
	call CheckIfDeckIsEmpty
	ret nc ; deck not empty
	call SwapTurn
	call CheckIfDeckIsEmpty
	call SwapTurn
	ret

ComputerError_PlayerAndOppSelection:
	call HandleComputerErrorPlayerSelection
	ldh [hTemp_ffa0], a
	call .OtherDuelist
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

.OtherDuelist:
	ld a, DUELVARS_DUELIST_TYPE
	call GetNonTurnDuelistVariable
	cp DUELIST_TYPE_LINK_OPP
	jr z, .link_opp
	cp DUELIST_TYPE_PLAYER
	jr z, .player
	call SwapTurn
	call AIChooseCardsToDrawFromComputerError
	call SwapTurn
	ret

.player
	call SwapTurn
	call HandleComputerErrorPlayerSelection
	call SwapTurn
	ret

.link_opp
	ld a, OPPACTION_REACT_TO_COMPUTER_ERROR
	call SetOppAction_SerialSendDuelData
.loop_wait
	call SerialRecvByte
	jr nc, .got_response
	halt
	nop
	jr .loop_wait
.got_response
	ret

ComputerError_DrawEffect:
	ldh a, [hTempCardIndex_ff9f]
	call RemoveCardFromHand

	; turn duelist draws
	ldh a, [hTemp_ffa0]
	call .DrawCards

	; non-turn duelist draws
	call SwapTurn
	ldh a, [hTempPlayAreaLocation_ffa1]
	call .DrawCards
	call SwapTurn

	; turn will end due to effect
	ld a, TRUE
	ld [wTurnEndedDueToComputerError], a
	ret

; input:
; - a = number of cards chosen to draw
.DrawCards:
	or a
	ret z ; no cards to draw
	push af
	call DisplayDrawNCardsScreen
	pop af
	ld c, a
.loop_draw
	call DrawCardFromDeck
	ldh [hTempCardIndex_ff98], a
	call AddCardToHand
	call IsPlayerTurn
	jr nc, .skip_display_card
	push bc
	call DisplayPlayerDrawCardScreen
	pop bc
.skip_display_card
	dec c
	jr nz, .loop_draw
	ret

SpearowFuryAttack_AIEffect:
	ld a, 10 * 2 ; bug, should be (10 * 2) / 2
	lb de, 0, 40 ; bug, should be 0, 20
	call SetExpectedAIDamage
	ret

SpearowFuryAttack_MultiplierEffect:
	ld hl, 10
	call LoadTxRam3
	ldtx de, DamageCheckXDamageTimesHeadsText
	ld a, 2
	call TossCoinATimes
	call ATimes10
	call SetDefiniteDamage
	ret

FearowQuickAttack_AIEffect:
	ld a, (10 + 30) / 2
	lb de, 10, 30
	call SetExpectedAIDamage
	ret

FearowQuickAttack_DamageBoostEffect:
	ld a, 20
	call AddDamageIfHeads
	ret

DrillDescent_AIEffect:
	ld a, 50
	lb de, 0, 50
	call SetExpectedAIDamage
	ret

DrillDescent_NoDamage50PercentEffect:
	ldtx de, AttackSuccessCheckText
	call TossCoin
	ret c ; heads
	xor a
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage
	call SetWasUnsuccessful
	ret

ShortCircuit_WaterEnergyCheck:
	; loop all deck cards to find either
	; a Water or Rainbow energy in the Play Area
	call SwapTurn
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop_deck
	bit CARD_LOCATION_PLAY_AREA_F, [hl]
	jr z, .next_card
	ld a, l
	call GetCardIDFromDeckIndex
	cp16 WATER_ENERGY
	jr z, .no_carry
	cp16 RAINBOW_ENERGY
	jr z, .no_carry
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_deck

	; no Water/Rainbow energy in Play Area
	call SwapTurn
	ldtx hl, NoWaterEnergyText
	scf
	ret

.no_carry
	call SwapTurn
	or a
	ret

ShortCircuit_PlayerSelectEffect:
	ldtx hl, ChoosePokemonWithWaterEnergyText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	call HasAlivePokemonInPlayArea
.loop_selection
	call OpenPlayAreaScreenForSelection
	jr c, .loop_selection ; mandatory selection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	call GetNumberOfWaterEnergiesAttachedToPlayAreaCard
	; does it have any Water energies?
	or a
	jr z, .loop_selection ; no, loop back
	; at least one
	call SwapTurn
	ret

ShortCircuit_AISelectEffect:
	; choose play area location with most Water cards attached
	call SwapTurn
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var

	; AI builds a list in wPlayAreaList, that corresponds to number of
	; Water energies attached for each Play Area card
	; but it seems like it goes to waste, since it just chooses
	; the one with the most Water energies attached
	ld hl, wPlayAreaList

	lb de, 0, 0
	ld c, a ; num pokemon in play
	ld b, PLAY_AREA_ARENA
.loop_play_area
	push hl
	push de
	push bc
	ld a, b
	call GetNumberOfWaterEnergiesAttachedToPlayAreaCard
	pop bc
	pop de
	pop hl
	ld [hli], a ; num Water energies
	cp d
	jr nc, .next_play_area_pkmn
	ld d, a ; new max
	ld e, b ; play area location of max
.next_play_area_pkmn
	inc b
	dec c
	jr nz, .loop_play_area
	ld a, e
	ldh [hTemp_ffa0], a
	call SwapTurn
	ret

ShortCircuit_DamageArenaEffect:
	ldh a, [hTemp_ffa0]
	or a
	jr nz, .bench
	call PreparePlayAreaAttackAgainstArena
	ret c ; unaffected
	call SwapTurn
	xor a ; PLAY_AREA_ARENA
	call GetNumberOfWaterEnergiesAttachedToPlayAreaCard
	call SwapTurn
	call ATimes10
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret
.bench
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ret

ShortCircuit_DamageBenchEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; arena
	ld a, ATK_ANIM_SHORT_CIRCUIT_BENCH
	ld [wLoadedAttackAnimation], a
	call SwapTurn
	ldh a, [hTemp_ffa0]
	call GetNumberOfWaterEnergiesAttachedToPlayAreaCard
	call ATimes10
	ld e, a
	ld d, 0
	ldh a, [hTemp_ffa0]
	ld b, a
	call DealDamageToPlayAreaPokemon
	call SwapTurn
	ret

; input:
; - a = PLAY_AREA_* constant
; output:
; - a = number of Water/Rainbow energies attached to Play Area card
GetNumberOfWaterEnergiesAttachedToPlayAreaCard:
	or CARD_LOCATION_ARENA
	ld [wPlayAreaListTotal], a
	ld a, TYPE_ENERGY_WATER
	call CreateListOfEnergyAttachedToPlayAreaCard
	ret

SetSandshrewSwiftDamage:
	ld de, 20
	jr CalculateDamageImmuneToDefendingCardEffects_GotDamage

SandshrewSwift_BeforeDamage:
	call SetSandshrewSwiftDamage
	jr PlaySwiftAnimationAndZeroDamage

SandshrewSwift_AfterDamage:
	call SetSandshrewSwiftDamage
	jr DealDamageImmuneToDefendingCardEffects

; input:
; - de = base damage to inflict
; output:
; - de = damage after attacking card modifiers
CalculateDamageImmuneToDefendingCardEffects_GotDamage:
	call HandleDamageModifiersEffects
	ld a, DUELVARS_ARENA_CARD_ATTACHED_PLUSPOWER
	get_turn_duelist_var
	call ATimes10
	ld l, a
	ld h, $00
	add hl, de
	ld e, l
	ld d, h
	call LoadTxRam3
	ld hl, wDamage
	ld [hl], e
	inc hl
	ld [hl], d
	ret

PlaySwiftAnimationAndZeroDamage:
	ld a, ATK_ANIM_SWIFT
	call PlaySpecialAttackAnimation
	xor a
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	call GetNonTurnDuelistVariable
	ld [hl], LAST_TURN_EFFECT_SWIFT
	ret

DealDamageImmuneToDefendingCardEffects:
	ld hl, wDealtDamage
	ld a, e
	add [hl]
	ld [hli], a
	ld a, d
	adc [hl]
	ld [hl], a
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	call SubtractHP
	call PrintKnockedOutIfHLZero
	ret

StirUpTwister_AISelectEffect:
	; handle own switch
	call HandleMandatorySwitchSelection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a

	; handle player switch
	call CheckIfTurnDuelistHasBench
	ld c, a
	ld a, $ff ; output $ff if player has no bench
	jr c, .no_bench
	; otherwise pick a random bench Pokémon
	ld a, c
	dec a
	call Random
	inc a
.no_bench
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

StirUpTwister_PlayerSelectEffect:
	; handle own switch
	call HandleMandatorySwitchSelection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	cp $ff
	jr z, .select_opp_switch
	call IsPlayerTurn
	jr nc, .select_opp_switch
	call SwapTurn
	ldh a, [hTemp_ffa0]
	call DrawPlayAreaScreenToShowChanges
	call SwapTurn

.select_opp_switch
	call SwapTurn
	call HandleMandatorySwitchSelection
	call SwapTurn
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

StirUpTwister_SwitchEffect:
	; switch defending card first
	ldh a, [hTemp_ffa0]
	call HandleSwitchDefendingPokemonEffect

	ldh a, [hTempPlayAreaLocation_ffa1]
	cp $ff
	ret z
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	or a
	jr nz, .no_ko
	; was KO'd by attack, in case it has Destiny Bond
	; then skip switching out attacking card
	ld a, [wDefenderSubstatus1]
	cp SUBSTATUS1_DESTINY_BOND
	jr z, .skip_attacking_switch
.no_ko
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld [wAttackerPlayAreaLocation], a
	ld e, a
	call SwapArenaWithBenchPokemon
.skip_attacking_switch
	xor a
	ld [wDuelDisplayedScreen], a
	ret

RainbowPowderEffect:
	ldtx de, ParalyzedIfHeadsPoisonedIfTailsText
	call TossCoin
	jr c, .paralysis
; poison
	call PoisonEffect
	ret
.paralysis
	call ParalysisEffect
	ret

FocusedOneShotEffect:
	ldtx de, FocusedOneShotCheckText
	call TossCoin
	jr c, .heads

	; was tails, next turn cannot use Corkscrew Punch
	ld a, SUBSTATUS1_CANNOT_USE_CORKSCREW_PUNCH
	call ApplySubstatus1ToAttackingCardAndSetCountdown
	ld a, ATK_ANIM_FOCUSED_ONE_SHOT_FAILED
	ld [wLoadedAttackAnimation], a
	ret

.heads
	; heads, next turn Corkscrew Punch is double damage
	ld a, SUBSTATUS1_NEXT_TURN_DOUBLE_DAMAGE
	call SetAttackDoubleOrTripleDamageNextTurn
	ret

CorkscrewPunchEffect:
	ld a, SUBSTATUS1_CANNOT_USE_CORKSCREW_PUNCH
	call CheckIfHasSubstatusThatPreventsUsingAttack
	ret

SteadyPunch_AIEffect:
	ld a, (30 + 50) / 2
	lb de, 30, 50
	call SetExpectedAIDamage
	ret

SteadyPunch_DamageBoostEffect:
	ld a, 20
	call AddDamageIfHeads
	ret

GravelerStoneBarrage_AIEffect:
	ld a, 20
	lb de, 0, 100
	call SetExpectedAIDamage
	ret

GravelerStoneBarrage_MultiplierEffect:
	xor a
	ldh [hTemp_ffa0], a
.loop_coin_toss
	ldtx de, FlipUntilTails20DamageTimesHeadsText
	xor a
	call TossCoinATimes
	jr nc, .tails
	ld hl, hTemp_ffa0
	inc [hl] ; increase heads count
	jr .loop_coin_toss

.tails
; store resulting damage
	ldh a, [hTemp_ffa0]
	ld l, a
	ld h, 20
	call HtimesL
	ld de, wDamage
	ld a, l
	ld [de], a
	inc de
	ld a, h
	ld [de], a
	ret

GravelerEarthquakeEffect:
	call SetIsDamageToSelf
	ld a, 10
	call DealDamageToAllBenchedPokemon
	call UnsetIsDamageToSelf
	ret

Microwave_InitialEffect:
	call Func_6808d
	ret

Microwave_AIEffect:
	ld a, 20
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret

Microwave_AISelectEffect:
	call AIFindTargetForPlayAreaAttack
	ldh [hTemp_ffa0], a
	call SwapTurn
	call CreateArenaOrBenchEnergyCardList
	ldh [hTempPlayAreaLocation_ffa1], a
	call SwapTurn
	ret c ; no energy cards
	ldtx de, IfHeadsDiscard1EnergyCardText
	call Serial_TossCoin
	ldh [hTempPlayAreaLocation_ffa1], a
	ret nc ; tails

	; select energy card to discard
	call SwapTurn
	ldh a, [hTemp_ffa0]
	call CreateArenaOrBenchEnergyCardList
	call SwapTurn
	; simply select first card in list
	ld a, [wDuelTempList + 0]
	ldh [hPlayAreaEffectTarget], a
	ret

Microwave_PlayerSelectEffect:
	call HandlePlayerSelectOppPlayAreaPkmn
	call SwapTurn
	call CreateArenaOrBenchEnergyCardList
	ldh [hTempPlayAreaLocation_ffa1], a
	call SwapTurn
	ret c ; no energy cards
	ldtx de, IfHeadsDiscard1EnergyCardText
	call Serial_TossCoin
	ldh [hTempPlayAreaLocation_ffa1], a
	ret nc ; tails

	; select energy card to discard
	call SwapTurn
	ldh a, [hTemp_ffa0]
	call DisplayEnergyDiscardMenu
.loop
	call HandleAttachedEnergyMenuInput
	jr c, .loop ; mandatory selection
	call SwapTurn
	ldh a, [hTempCardIndex_ff98]
	ldh [hPlayAreaEffectTarget], a
	ret

Microwave_ArenaDamageEffect:
	ldh a, [hTemp_ffa0]
	or a
	jr nz, .bench
	call PreparePlayAreaAttackAgainstArena
	ret c
	ld a, 20
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret
.bench
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ret

Microwave_BenchDamageAndDiscardEffect:
	ldh a, [hTemp_ffa0]
	or a
	jr z, .arena
	call SwapTurn
	ld a, ATK_ANIM_THUNDER_WAVE_BENCH
	ld [wLoadedAttackAnimation], a
	ldh a, [hTemp_ffa0]
	ld b, a
	ld de, 20
	call DealDamageToPlayAreaPokemon
	call SwapTurn
.arena
	ldh a, [hTempPlayAreaLocation_ffa1]
	or a
	ret z ; no energy to discard
	call SwapTurn
	ldh a, [hTemp_ffa0]
	ld e, a
	call HandlePlayAreaCardNoDamageOrEffect
	jr c, .skip_discard
	ldh a, [hPlayAreaEffectTarget]
	call PutCardInDiscardPile
.skip_discard
	call SwapTurn
	ldh a, [hTemp_ffa0]
	or a
	ret nz
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	call GetNonTurnDuelistVariable
	ld [hl], LAST_TURN_EFFECT_DISCARD_ENERGY
	ret

SeelGrowlEffect:
	ld a, SUBSTATUS2_GROWL
	call ApplySubstatus2ToDefendingCard
	ret

Rest_SleepEffect:
	; clear all status
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	ld [hl], NO_STATUS
	; set attacking card to sleep
	call SwapTurn
	call SleepEffect
	call SwapTurn
	ret

Rest_HealEffect:
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	ld e, a ; heal all damage
	ld d, 0
	call ApplyAndAnimateHPRecovery
	ret

WaterSpoutEffect:
	lb bc, 1, 1
	call ApplyExtraWaterEnergy10DamageBonus
	ret

RockSealEffect:
	ldtx de, IfHeadsOpponentCannotRetreatText
	call TossCoin
	ret nc ; tails
	ld a, SUBSTATUS2_ROCK_SEAL
	call ApplySubstatus2ToDefendingCard
	ret

GroupSparkEffect:
	ld e, 0 ; tally number of Voltorb in play
	call .CountVoltorbInPlayArea
	call SwapTurn
	call .CountVoltorbInPlayArea
	call SwapTurn
	ld a, e ; num of total Voltorb
	call ATimes10
	call AddToDamage
	ret

.CountVoltorbInPlayArea:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld b, a
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
.loop_play_area
	ld a, [hli]
	cp $ff
	jr z, .empty_slot
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wLoadedCard1PokedexNumber]
	cp DEX_VOLTORB
	jr nz, .next
.empty_slot ; weird, counts an empty Play Area slot as Voltorb
	inc e ; increment tally
.next
	dec b
	jr nz, .loop_play_area
	ret

HitmonleeDoubleKick_AIEffect:
	ld a, (30 * 2) / 2
	lb de, 0, 60
	call SetExpectedAIDamage
	ret

HitmonleeDoubleKick_MultiplierEffect:
	ld hl, 30
	call LoadTxRam3
	ldtx de, DamageCheckXDamageTimesHeadsText
	ld a, 2
	call TossCoinATimes
	ld e, a
	add a
	add e ; * 3
	call ATimes10
	call SetDefiniteDamage
	ret

MatchPunch_InitialEffect:
	call Func_6808d
	ret

MatchPunch_AISelectEffect:
	xor a
	ldh [hTemp_ffa0], a
	call CheckNonTurnDuelistHasBench
	ret c ; no bench
	ldtx de, IfHeads10DamageToBenchText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
	call AIFindTargetForBenchAttack
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

MatchPunch_PlayerSelectEffect:
	xor a
	ldh [hTemp_ffa0], a
	call CheckNonTurnDuelistHasBench
	ret c ; no bench
	ldtx de, IfHeads10DamageToBenchText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
	ldtx hl, ChooseBenchedPokemonToGiveDamageText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	call HasAlivePokemonInBench
	ld a, $ff
	jr c, .got_selection
.loop
	call OpenPlayAreaScreenForSelection
	jr c, .loop ; mandatory selection
.got_selection
	ldh [hTempPlayAreaLocation_ffa1], a
	call SwapTurn
	ret

MatchPunch_DamageBenchEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z
	ldh a, [hTempPlayAreaLocation_ffa1]
	cp $ff
	ret z
	call SwapTurn
	ld b, a
	ld de, 10
	call DealDamageToPlayAreaPokemon_RegularAnim
	call SwapTurn
	ret

PrehistoricDream_CheckUse:
	call CheckIfCanUsePkmnPowerThisTurn
	ret

PrehistoricDream_IncrementBoostEffect:
	call SetUsedPkmnPowerThisTurnFlag
	ldtx de, PrehistoricDreamCheckText
	call TossCoin
	ret nc ; tails
	ld hl, wPrehistoricDreamBoost
	inc [hl]
	ret

Fossilize_CheckUse:
	call Func_6808d
	call CheckIfCanUsePkmnPowerThisTurn
	ret

Fossilize_PlayerSelectEffect:
	ld a, $ff
	ldh [hTempPlayAreaLocation_ffa1], a
	ldtx de, FossilizeCheckText
	call Serial_TossCoin
	jr c, .successful

; unsuccessful
	call SetWasUnsuccessful
	call PrintFailedEffectText
	call WaitForWideTextBoxInput
	or a
	ret

.successful
	ldtx hl, ChoosePokemonEvolvingFromFossilText
	call DrawWideTextBox_WaitForInput
	call HasAlivePokemonInPlayArea
.loop_select
	call OpenPlayAreaScreenForSelection
	jr c, .loop_select
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call CheckIfCardIsFossilPokemon
	jr c, .loop_select ; not a valid target
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempPlayAreaLocation_ffa1], a
	or a
	ret

Fossilize_DevolveEffect:
	call SetUsedPkmnPowerThisTurnFlag
	ldh a, [hTempPlayAreaLocation_ffa1]
	cp $ff
	ret z ; didn't choose any target

	; devolve this card in Play Area
	ldh a, [hTempPlayAreaLocation_ffa1]
	ldh [hTempPlayAreaLocation_ff9d], a
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	push hl
	call GetCardOneStageBelow
	ld a, e
	call AddCardToHand
	ld a, d
	call UpdateDevolvedCardHPAndStage_GR
	pop hl
	ld a, [hl]
	call GetCardOneStageBelow
	jr c, .devolved
	; still one stage left to devolve
	ld a, e
	call AddCardToHand
	ld a, d
	call UpdateDevolvedCardHPAndStage_GR

.devolved
	call ResetDevolvedCardStatus
	ldh a, [hTempPlayAreaLocation_ffa1]
	call PrintPlayAreaCardKnockedOutIfNoHP
	call IsPlayerTurn
	jr c, .skip_show_changes
	; show changes to player
	xor a
	ld [wDuelDisplayedScreen], a
	ldh a, [hTempPlayAreaLocation_ffa1]
	call DrawPlayAreaScreenToShowChanges
.skip_show_changes
	call HandleDestinyBondAndBetweenTurnKnockOuts
	ret

; returns carry if card index given in a is NOT a fossil Pokémon
CheckIfCardIsFossilPokemon:
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2PokedexNumber]
	cp DEX_OMANYTE
	jr c, .not_fossil
	cp DEX_AERODACTYL + 1
	jr nc, .not_fossil
	or a
	ret
.not_fossil
	scf
	ret

SharpClaws_AIEffect:
	ld a, 30 ; bug, should be (10 + 40) / 2
	lb de, 10, 40
	call SetExpectedAIDamage
	ret

SharpClaws_DamageBoostEffect:
	ld a, 30
	call AddDamageIfHeads
	ret

TailspinAttackEffect:
	call SetIsDamageToSelf
	ld b, PLAY_AREA_ARENA
	ld de, 10
	call DealDamageToPlayAreaPokemon_RegularAnim
	call UnsetIsDamageToSelf
	ret

AuroraVeilEffect:
	scf
	ret

RagingThunder_InitialEffect:
	call Func_6808d
	ret

RagingThunder_AISelectEffect:
	ldtx de, IfTails30DamageTo1OfYourPokemonText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret c ; heads

	; this is incorrect, if AI doesn't have bench then
	; it will output whatever value is in hTempPlayAreaLocation_ffa1 already
	; seems like they wanted to output PLAY_AREA_ARENA here instead
	xor a
	ldh [hTemp_ffa0], a ; bug, should be ldh [hTempPlayAreaLocation_ffa1], a
	call CheckIfTurnDuelistHasBench
	ret c ; no bench

	; find card with highest remaining HP
	ld c, a
	ld b, PLAY_AREA_ARENA
	ld a, DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	lb de, 0, PLAY_AREA_ARENA
.loop_bench
	ld a, [hl]
	cp d
	jr c, .next ; has less HP
	ld d, a
	ld e, b
.next
	inc hl
	inc b
	dec c
	jr nz, .loop_bench
	; e has the bench location with highest remaining HP
	ld a, e
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

RagingThunder_PlayerSelectEffect:
	ldtx de, IfTails30DamageTo1OfYourPokemonText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret c ; heads

	; player has to choose a card in play area to damage
	call HasAlivePokemonInPlayArea
	ldtx hl, ChoosePokemonToGiveDamageText
	call DrawWideTextBox_WaitForInput
.loop
	call OpenPlayAreaScreenForSelection
	jr c, .loop ; mandatory selection
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

RagingThunder_DamageOwnPlayAreaEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; got heads

	; deal 30 damage to selected target
	call SetIsDamageToSelf
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld b, a
	ld de, 30
	call DealDamageToPlayAreaPokemon_RegularAnim
	ret

ThunderCrash_AIEffect:
	ld a, (50 + 70) / 2
	lb de, 50, 70
	call SetExpectedAIDamage
	ret

ThunderCrash_DamageBoostOrRecoilEffect:
	ldtx de, Plus20DamageIfHeads20DamageToYourselfIfTailsText
	call TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails, will recoil instead
	ld a, 20
	call AddToDamage
	ret

ThunderCrash_RecoilEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; got heads
	ld a, 20
	call DealRecoilDamageToSelf
	ret

TwisterEffect:
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	or a
	ret z ; defending card was KO'd

	call HandleNoDamageOrEffect
	ret c ; no effect

	; count how many Energy/Trainer cards are attached
	; to the Defending card
	call SwapTurn
	ld c, 0
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop_cards_1
	ld a, [hl]
	cp CARD_LOCATION_ARENA
	jr nz, .next_card_1
	ld a, l
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wLoadedCard1Type]
	cp TYPE_ENERGY
	jr c, .next_card_1
	; is Energy or Trainer card
	inc c
.next_card_1
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_cards_1

	call SwapTurn
	ld a, c
	or a
	ret z ; no cards attached

	ldtx de, TwisterCheckText
	call TossCoin
	ret nc ; tails
;	fallthrough

TwisterEffect_SkipCoinToss:
	call HandleNoDamageOrEffect
	ret c ; not affected

	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	or a
	ret z ; defending card was KO'd

	call SwapTurn
	; clear number of Defender cards attached
	ld a, DUELVARS_ARENA_CARD_ATTACHED_DEFENDER
	get_turn_duelist_var
	ld [hl], 0

	ld l, 0
.loop_cards_2
	ld a, [hl]
	cp CARD_LOCATION_ARENA
	jr nz, .next_card_2
	ld a, l
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wLoadedCard1Type]
	cp TYPE_ENERGY
	jr c, .next_card_2
	; return to hand
	ld a, l
	call AddCardToHand
.next_card_2
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_cards_2
	xor a
	ld [wDuelDisplayedScreen], a
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	get_turn_duelist_var
	ld [hl], LAST_TURN_EFFECT_TWISTER
	call SwapTurn
	ret

PidgeottoFly_AIEffect:
	ld a, 30
	lb de, 0, 30
	call SetExpectedAIDamage
	ret

PidgeottoFly_Success50PercentEffect:
	ldtx de, AttackSuccessCheckText
	call TossCoin
	jr c, .successful
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage
	call SetWasUnsuccessful
	ret
.successful
	ld a, SUBSTATUS1_FLY
	call ApplySubstatus1ToAttackingCard
	ret

AddDeadlyPoisonDamageBoost:
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	and PSN_DBLPSN
	cp POISONED
	ret nz ; not poisoned
	ld a, 10
	call AddToDamage
	ret

DeadlyPoisonEffect:
	call AddDeadlyPoisonDamageBoost
	call PoisonEffect
	ret

SandVeilEffect:
	ldtx de, IfHeadsNoDamageNextTurnText
	call TossCoin
	jr nc, .unsuccessful
	ld a, SUBSTATUS1_SAND_VEIL
	call ApplySubstatus1ToAttackingCard
	ret
.unsuccessful
	xor a
	ld [wLoadedAttackAnimation], a
	call SetWasUnsuccessful
	ret

RollingNeedle_AIEffect:
	ld a, (10 * 3) / 2
	lb de, 0, 30
	call SetExpectedAIDamage
	ret

RollingNeedle_MultiplierEffect:
	ld hl, 10
	call LoadTxRam3
	ldtx de, Plus10DamageToOppAndYourselfForEachHeadsText
	ld a, 3
	call TossCoinATimes
	ldh [hTemp_ffa0], a ; save num of heads
	call ATimes10
	call AddToDamage
	ret

RollingNeedle_RecoilEffect:
	ldh a, [hTemp_ffa0] ; num of heads
	call ATimes10
	call DealRecoilDamageToSelf
	ret

StrengthInNumbersEffect:
	ld e, 0
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld b, a
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	jr .next
.loop_play_area
	ld a, [hl]
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wLoadedCard1PokedexNumber]
	cp DEX_NIDORAN_F
	jr c, .next
	cp DEX_NIDOKING + 1
	jr nc, .next
	inc e
.next
	inc hl
	dec b
	jr nz, .loop_play_area

	; e = num of Nidoran/Nidorino/Nidorina/Nidoqueen/Nidoking
	ld a, e
	call ATimes10
	call AddToDamage
	ret

NidorinaFurySwipes_AIEffect:
	ld a, (30 * 3) / 2
	lb de, 0, 90
	call SetExpectedAIDamage
	ret

NidorinaFurySwipes_MultiplierEffect:
	ld hl, 30
	call LoadTxRam3
	ldtx de, DamageCheckXDamageTimesHeadsText
	ld a, 3
	call TossCoinATimes
	ld e, a
	add a
	add e ; *3
	call ATimes10
	call SetDefiniteDamage
	ret

SwiftLunge_AIEffect:
	; inconsistent with other AI estimations,
	; which would put the full damage here
	ld a, 30
	lb de, 0, 60
	call SetExpectedAIDamage
	ret

SwiftLunge_NoDamage50PercentEffect:
	ldtx de, IfTailsNoDamageToOppAnd20ToYourselfText
	call TossCoin
	ldh [hTemp_ffa0], a
	ret c ; heads
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage
	call SetWasUnsuccessful
	ret

SwiftLunge_RecoilEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; got heads
	ld a, 20
	call DealRecoilDamageToSelf
	ret

FoxFire_AISelectEffect:
	call AIFindTargetForPlayAreaAttack
	ldh [hTemp_ffa0], a
	ret

FoxFire_PlayerSelectEffect:
	ldtx hl, SelectBenchedPokemonToSwitchWithActiveText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	call HasAlivePokemonInPlayArea
	jr c, .no_play_area
	call OpenPlayAreaScreenForSelection
	jr nc, .got_selection
.no_play_area
	; don't switch
	xor a
.got_selection
	ldh [hTemp_ffa0], a
	call SwapTurn
	ret

FoxFire_SwitchAndDamageEffect:
	ldh a, [hTemp_ffa0]
	or a
	jr nz, .chose_bench_card
	; just attack Arena card normally
	call PreparePlayAreaAttackAgainstArena
	ret
.chose_bench_card
	xor a
	ld [wNoDamageOrEffect], a
	call SwapTurn
	call CheckIfDefendingPokemonIsProtectedFromSwitch
	jr c, .no_effect
	ldh a, [hTemp_ffa0]
	ld e, a
	call HandlePlayAreaCardNoDamageOrEffect
	jr nc, .affected
.no_effect
	xor a ; no damage
	call SetDefiniteDamage
	jr .finish
.affected
	xor a
	ld [wDefenderSubstatus1], a

	; swap cards
	call SwapArenaWithBenchPokemon

	; update non-turn-duelist card ID
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	ld hl, wTempNonTurnDuelistCardID
	ld [hl], e
	inc hl
	ld [hl], d

	xor a
	ld [wDuelDisplayedScreen], a
	call SwapTurn
	call ClearDamageReductionSubstatus2
	call SwapTurn
.finish
	xor a
	ld [wNoDamageOrEffect], a
	call SwapTurn
	ret

Disable_CheckAttacks:
	call Func_6808d
	call CheckIfDefendingCardHasAnyAttacks
	ret

Disable_AISelectEffect:
	ldtx de, AttackSuccessCheckText
	call Serial_TossCoin
	ldh [hTempPlayAreaLocation_ffa1], a
	ret nc
	call AIPickAttackForAmnesia_GR
	ret

Disable_PlayerSelectEffect:
	ldtx de, AttackSuccessCheckText
	call Serial_TossCoin
	ldh [hTempPlayAreaLocation_ffa1], a
	ret nc ; was tails
.select_atk
	call PlayerPickAttackForAmnesia
	jr c, .select_atk ; mandatory selection
	ret

Disable_DisableEffect:
	ldh a, [hTempPlayAreaLocation_ffa1]
	or a
	jr z, .unsuccessful
	ld a, SUBSTATUS2_DISABLE
	call ApplyAmnesiaToAttack_GotSubstatus
	ret
.unsuccessful
	xor a
	ld [wLoadedAttackAnimation], a
	call SetWasUnsuccessful
	ret

GolduckPsychicEffect:
	call GetEnergyAttachedMultiplierDamage
	ld hl, wDamage
	ld a, e
	add [hl]
	ld [hli], a
	ld a, d
	adc [hl]
	ld [hl], a
	call SetDefiniteAIDamage
	ret

ErrandRunning_DeckCheck:
	call Func_6808d
	call CheckIfDeckIsEmpty
	ret

ErrandRunning_PlayerSelectEffect:
	ldtx de, AttackSuccessCheckText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
	call CreateDeckCardList
	ldtx hl, ChooseATrainerCardFromDeckText
	ldtx bc, TrainerCardText
	ld a, CARDSEARCH_TRAINER
	call LookForCardsInDeck_GR
	jr c, .got_selection
	ldtx hl, ChooseATrainerCardText
	ldtx de, DuelistDeckText
	call SelectCardSearchTarget
.got_selection
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

ErrandRunning_AISelectEffect:
	ldtx de, AttackSuccessCheckText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
	ld a, CARDSEARCH_TRAINER
	call SetCardSearchFuncParams
	call CreateDeckCardList
	ld hl, wDuelTempList
.loop
	ld a, [hli]
	ldh [hTempPlayAreaLocation_ffa1], a
	cp $ff
	ret z
	call ExecuteCardSearchFunc
	jr nc, .loop
	ret

ErrandRunning_SetAnimationEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; was heads
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ret

ErrandRunning_AddToHandEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; got tails
	ldh a, [hTempPlayAreaLocation_ffa1]
	cp $ff
	jr z, .finish
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call IsPlayerTurn
	jr c, .finish
	; show to the player
	ldh a, [hTempPlayAreaLocation_ffa1]
	ldtx hl, WasPlacedInTheHandText
	call DisplayCardDetailScreen
.finish
	call ShuffleCardsInDeck
	ret

GrowlitheLv16Ember_CheckEnergy:
	call CheckIfArenaCardHasFireOrRainbowEnergy
	ret

GrowlitheLv16Ember_PlayerSelectEffect:
	call PlayerPickFireEnergyCardToDiscard
	ret

GrowlitheLv16Ember_AISelectEffect:
	call AIPickFireEnergyCardToDiscard
	ret

GrowlitheLv16Ember_DiscardEffect:
	ldh a, [hTemp_ffa0]
	call PutCardInDiscardPile
	ret

KadabraPsychoPanicEffect:
	call CheckIfDefendingCardIsPsychic
	ret nz ; not Psychic
	ld a, 60
	call SetDefiniteDamage
	ret

; returns z if defending card is Psychic
CheckIfDefendingCardIsPsychic:
	call SwapTurn
	call GetArenaCardColor
	call SwapTurn
	cp PSYCHIC
	ret

BlinkEffect:
	ld a, SUBSTATUS1_BLINK
	call ApplySubstatus1ToAttackingCard
	ret

AlakazamPsychoPanicEffect:
	call CheckIfDefendingCardIsPsychic
	ret nz ; not Psychic
	ld a, 60
	call SetDefiniteDamage
	ret

TransDamage_DamageCheck:
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	or a
	ret nz ; has damage
	ldtx hl, NoDamageCountersText
	scf
	ret

TransDamage_DiscardAllEnergiesEffect:
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	ld hl, wDuelTempList
.loop_discard
	inc b
	ld a, [hli]
	cp $ff
	ret z ; done
	call PutCardInDiscardPile
	jr .loop_discard

TransDamage_AIEffect:
	ldh a, [hTempPlayAreaLocation_ff9d]
	jr SetTransDamageAttackDamage_GotPlayAreaLocation

SetTransDamageAttackDamage:
	xor a ; PLAY_AREA_ARENA

SetTransDamageAttackDamage_GotPlayAreaLocation:
	ld e, a
	call GetCardDamageAndMaxHP
	call SetDefiniteDamageAndSetUnaffectedByWR
	ld a, [wDamage]
	ld e, a
	ld d, 0
	ld l, e
	ld h, d
	call LoadTxRam3
	ret

TransDamage_AnimateAndSetDamageEffect:
	call PreparePlayAreaAttackAgainstArena
	ret c ; not affected
	call SwapTurn
	call HandleTransparency
	call SwapTurn
	ret c ; not affected due to Transparency
	ld a, ATK_ANIM_TRANS_DAMAGE
	ld [wLoadedAttackAnimation], a
	call SetTransDamageAttackDamage
	jr ApplyTransDamageAttackDamage

TransDamage_MoveCountersEffect:
	call HandleNoDamageOrEffect
	jr c, .recover_hp
	call SetTransDamageAttackDamage
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	call SubtractHP
.recover_hp
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	ld e, a
	ld d, 0
	call ApplyAndAnimateHPRecovery
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	call PrintKnockedOutIfHLZero
	ret

ApplyTransDamageAttackDamage:
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_CHANGE_WEAK
	call GetNonTurnDuelistVariable
	ld [hl], e
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	call GetNonTurnDuelistVariable
	ld [hl], LAST_TURN_EFFECT_TRANS_DAMAGE
	ld a, [wLoadedAttackAnimation]
	call PlaySpecialAttackAnimation
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage
	ret

FocusBlast_InitialEffect:
	call Func_6808d
	ret

FocusBlast_AIEffect:
	ld a, 20
	call SetDefiniteDamage
	ret

FocusBlast_PlayerSelectEffect:
	xor a
	ldh [hTemp_ffa0], a
	ldtx de, IfHeads20DamageTo1OfOppPokemonText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
	ldtx hl, ChoosePokemonToGiveDamageText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	call HasAlivePokemonInPlayArea
.select_pkmn
	call OpenPlayAreaScreenForSelection
	jr c, .select_pkmn ; mandatory selection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempPlayAreaLocation_ffa1], a
	call SwapTurn
	ret

FocusBlast_AISelectEffect:
	ldtx de, IfHeads20DamageTo1OfOppPokemonText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
	call AIFindTargetForPlayAreaAttack
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

FocusBlast_ClearAnimationEffect:
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ret

FocusBlast_DealDamageEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; got tails
	ld e, ATK_ANIM_FOCUS_BLAST
	ldh a, [hTempPlayAreaLocation_ffa1]
	or a
	jr z, .got_anim
	ld e, ATK_ANIM_FOCUS_BLAST_BENCH
.got_anim
	ld a, e
	ld [wLoadedAttackAnimation], a

	ldh a, [hTempPlayAreaLocation_ffa1]
	or a
	jr nz, .bench
	ld hl, wLoadedAttackCategory
	res RESIDUAL_F, [hl]
.bench
	ldh a, [hTempPlayAreaLocation_ffa1]
	call SwapTurn
	call LoadPlayAreaCardID_ToTempNonTurnDuelistCardID
	call SwapTurn
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld c, a
	ld b, 0
	ld de, 20
	call DamageCalculation
	call SwapTurn
	call DealDamageToPlayAreaPokemon_GotPlayAreaLocation
	call SwapTurn
	ret

SeethingAnger_AIEffect:
	; bug, AI incorrectly estimates damage here
	; it doesn't take into account that
	; this attack has 20 base (guaranteed) damage
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	; set attacking card's damage as max damage
	ld [wAIMaxDamage], a
	; set half as expected damage
	srl a ; /2
	ld [wDamage], a
	; set 0 as min damage
	xor a ; 0
	ld [wDamage + 1], a
	ld [wAIMinDamage], a
	ret

SeethingAnger_DamageBoostEffect:
	ld hl, 10
	call LoadTxRam3
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	or a
	ret z ; no damage

	; flip num of coins equal to damage counters
	call ADividedBy10
	ldtx de, DamageCheckXDamageTimesHeadsText
	call TossCoinATimes
	; add (num heads) * 10 to damage
	call ATimes10
	call AddToDamage
	ret

MachampFling_CheckBench:
	call HandleMandatorySwitchSelection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ret

MachampFling_SwitchEffect:
	ldh a, [hTemp_ffa0]
	call HandleSwitchDefendingPokemonEffect
	ret

SwayEffect:
	ldtx de, IfHeadsDoNotReceiveDamageText
	call TossCoin
	jr nc, .unsuccessful
	ld a, SUBSTATUS1_SWAY
	call ApplySubstatus1ToAttackingCard
	ret
.unsuccessful
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ret

RegenerationEffect:
	; heal all damage and play animation
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	ld e, a
	ld d, 0
	call ApplyAndAnimateHPRecovery

	; loop all deck cards
	; discard all cards attached to Arena
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop
	ld a, [hl]
	cp CARD_LOCATION_ARENA
	jr nz, .next_card
	; is in Arena, discard if is Energy/Trainer
	ld a, l
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wLoadedCard1Type]
	cp TYPE_ENERGY
	jr nc, .discard
	; is a Pkmn card, discard if not Basic
	ld a, [wLoadedCard1Stage]
	or a
	jr nz, .discard
	; is basic, devolve it using its deck index
	push hl
	xor a ; PLAY_AREA_ARENA
	ldh [hTempPlayAreaLocation_ff9d], a
	ld a, l
	call UpdateDevolvedCardHPAndStage_GR
	call ResetDevolvedCardStatus
	pop hl
	jr .next_card
.discard
	ld a, l
	call PutCardInDiscardPile
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop

	; its Defenders and PlusPowers went too
	ld a, DUELVARS_ARENA_CARD_ATTACHED_DEFENDER
	get_turn_duelist_var
	xor a
	ld [hl], a
	ld l, DUELVARS_ARENA_CARD_ATTACHED_PLUSPOWER
	ld [hl], a
	ld [wDuelDisplayedScreen], a
	ret

Dissolve_ArenaEnergyCheck:
	call CreateNonTurnDuelistArenaEnergyCardList
	jr c, .no_energy_cards
	call Func_6808d
.no_energy_cards
	or a
	ret

Dissolve_PlayerSelectEffect:
	xor a
	ldh [hTempPlayAreaLocation_ffa1], a
	call CreateNonTurnDuelistArenaEnergyCardList
	ret c ; no energies
	ldtx de, IfHeadsDiscard1EnergyCardFromOpponentText
	call Serial_TossCoin
	ldh [hTempPlayAreaLocation_ffa1], a
	ret nc ; got tails
	call HandleDiscardEnergyFromDefendingCardPlayerSelection
	ret

Dissolve_AISelectEffect:
	xor a
	ldh [hTempPlayAreaLocation_ffa1], a
	call CreateNonTurnDuelistArenaEnergyCardList
	ret c ; no energies
	ldtx de, IfHeadsDiscard1EnergyCardFromOpponentText
	call Serial_TossCoin
	ldh [hTempPlayAreaLocation_ffa1], a
	ret nc ; got tails
	call _AIPickEnergyCardToDiscardFromDefendingPokemon
	ldh [hTemp_ffa0], a
	ret

Dissolve_DiscardEnergyEffect:
	ldh a, [hTempPlayAreaLocation_ffa1]
	or a
	ret z ; got tails or no energy to discard
	call DiscardEnergyEffect
	ret

BoulderSmash_InitialEffect:
	call Func_6808d
	ret

BoulderSmash_PlayerSelectEffect:
	xor a
	ldh [hTemp_ffa0], a
	call CheckNonTurnDuelistHasBench
	ret c ; no bench
	; flip 2 coins, for each heads
	; you can choose a bench Pokémon to place a damage counter
	ldtx de, ForEachHeads10DamageToBenchInAnyWayYouLikeText
	ld a, 2
	call Serial_TossCoinATimes
	call BenchMultiSelectMenuPlayerSelection
	ret

BoulderSmash_AISelectEffect:
	xor a
	ldh [hTemp_ffa0], a
	call CheckNonTurnDuelistHasBench
	ret c ; no bench
	ldtx de, ForEachHeads10DamageToBenchInAnyWayYouLikeText
	ld a, 2
	call Serial_TossCoinATimes
	call BenchMultiSelectMenuAISelection
	ret

BoulderSmash_BenchDamageEffect:
	ld hl, hTemp_ffa0
	ld a, [hli]
	or a
	ret z ; no selections

	call SwapTurn
	ld b, PLAY_AREA_ARENA
	ld c, MAX_PLAY_AREA_POKEMON
.loop_selected_counts
	ld a, [hli]
	push hl
	push bc
	or a
	jr z, .next
	; deal damage equal to count * 10
	call ATimes10
	ld e, a
	ld d, $00
	call DealDamageToPlayAreaPokemon_RegularAnim
.next
	pop bc
	pop hl
	inc b
	dec c
	jr nz, .loop_selected_counts
	call SwapTurn
	ret

; handles selections for effects that involve choosing Bench Pokémon
; up to a number of times given by register a
; the same Bench Pokémon may be chosen more than once
; input:
; - a = number of selections that can be chosen
BenchMultiSelectMenuPlayerSelection:
	ldh [hTemp_ffa0], a
	or a
	ret z ; can't choose any

	; clears all selection values
	call ClearPlayAreaList

	call CheckNonTurnDuelistHasBench
	jr nc, .has_bench
	; no bench, output 0
	xor a
	ldh [hTemp_ffa0], a
	ret

.has_bench
	ldtx hl, ChoosePokemonToGiveDamageText
	call DrawWideTextBox_WaitForInput
	call SwapTurn

	; set num of selections made to 0
	xor a
	ld [wPlayAreaMultiSelectMenuNumSelections], a

	; set current item to 0 and set to start
	; at hTempList + 1
	ldh [hCurMenuItem], a
	ld a, 1
	ldh [hCurSelectionItem], a

	; prepare to show Play Area
	call SetupPlayAreaScreen
	call PrintPlayAreaCardList_EnableLCD

.init_menu
	ldh a, [hCurMenuItem]
	ld hl, BenchMultiSelectMenuParameters
	call InitializeMenuParameters
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	dec a
	; a = num of bench pkmn
	ld [wNumMenuItems], a

.select_loop
	call RefreshBenchMultiSelectCounts
.loop_input
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input
	cp MENU_CANCEL
	jr nz, .selected_pkmn
	; B was pressed
	call .UndoLastSelection
	jr .select_loop

.selected_pkmn
	call GetNextPositionInTempList
	ldh a, [hCurMenuItem]
	inc a
	ld [hl], a
	ld e, a
	ld d, $00
	ld hl, wPlayAreaList
	add hl, de
	inc [hl]

	; increment num of selections
	ld hl, wPlayAreaMultiSelectMenuNumSelections
	inc [hl]
	; is it equal to total selections allowed?
	ldh a, [hTemp_ffa0]
	cp [hl]
	jr nz, .select_loop
	; done all allowable selections
	call RefreshBenchMultiSelectCounts

	ldh a, [hCurMenuItem]
	inc a
	call DrawPlayAreaScreenToShowChanges
	ldh a, [hKeysPressed]
	and PAD_B
	jr z, .apply_selection
	call .UndoLastSelection
	jr .init_menu

.apply_selection
	call SwapTurn

	; wPlayAreaList list holds number of times each
	; bench Pokémon was chosen
	ld hl, hTempList + 1
	ld de, wPlayAreaList
	ld c, MAX_PLAY_AREA_POKEMON
.loop_selected_counts
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .loop_selected_counts
	ret

.UndoLastSelection:
	ld hl, wPlayAreaMultiSelectMenuNumSelections
	ld a, [hl]
	or a
	ret z ; nothing to undo
	dec [hl] ; decrement total selections
	ld hl, hCurSelectionItem
	dec [hl] ; decrement current item
	ld e, [hl]
	ld d, $00
	ld hl, hTempList
	add hl, de
	ld e, [hl]
	ld d, $00
	ld hl, wPlayAreaList
	add hl, de
	dec [hl] ; decrement count of this play area pkmn
	ret

RefreshBenchMultiSelectCounts:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	dec a
	ld e, a ; num bench pkmn
	lb bc, 0, 5 ; x, y
	ld hl, wPlayAreaList + PLAY_AREA_BENCH_1
.loop_bench
	ld a, [hli]
	add SYM_0
	call WriteByteToBGMap0
	inc c
	inc c
	inc c ; y += 3
	dec e
	jr nz, .loop_bench
	ret

BenchMultiSelectMenuParameters:
	menu_params 0, 3, 3, MAX_PLAY_AREA_POKEMON, SYM_CURSOR_R, SYM_SPACE, NULL

BenchMultiSelectMenuAISelection:
	ldh [hTemp_ffa0], a
	or a
	ret z ; can't choose any

	; clears all selection values
	call ClearPlayAreaList

	call CheckNonTurnDuelistHasBench
	jr nc, .has_bench
	; no bench, output 0
	xor a
	ldh [hTemp_ffa0], a
	ret

.has_bench
	ld c, 1
	ldh a, [hTemp_ffa0]
	cp 1
	jr z, .only_1_selection
	call CheckNonTurnDuelistHasBench
	cp 2
	jr z, .only_one_target
	; has more than 1 bench card and can select more than once
	ld c, 2
.only_1_selection
	; select lowest HP card, once or twice according to c
	push bc
	call AIFindTargetForBenchAttack
	ld e, a
	ld d, $00
	ld hl, wPlayAreaList
	add hl, de
	pop bc
	ld [hl], c ; choose this card once or twice, according to c
.got_counts
	ld hl, hTempList + 1
	ld de, wPlayAreaList
	ld c, MAX_PLAY_AREA_POKEMON
.loop_selected_counts
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .loop_selected_counts
	ret

.only_one_target
	; select single target 2 times
	ld a, 2
	ld [wPlayAreaList + PLAY_AREA_BENCH_1], a
	jr .got_counts

; clears wPlayAreaList
ClearPlayAreaList:
	ld hl, wPlayAreaList
	xor a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ret

RockBlast_AIEffect:
	ld a, TYPE_ENERGY_FIGHTING
	call CreateListOfEnergyAttachedToArena_GR
	cp 5
	jr c, .capped
	ld a, 5
.capped
	call ATimes10
	; bug, this is doing *10 but should be *20 damage
	; max damage = min(num Fighting energies, 5) * 10
	ld [wAIMaxDamage], a
	xor a
	ld [wDamage], a
	ld [wDamage + 1], a
	ld [wAIMinDamage], a
	ret

RockBlast_EnergiesCheck:
	ld a, TYPE_ENERGY_FIGHTING
	call CreateListOfEnergyAttachedToArena_GR
	ldtx hl, NoFightingEnergyText
	; carry set if no Fighting energy cards
	ret

RockBlast_AISelectEffect:
	; don't select any cards to discard
	xor a
	ldh [hTemp_ffa0], a
	ret

RockBlast_PlayerSelectEffect:
	; handle selection of Fighting energy cards to discard
	xor a
	ld [wAttachedEnergyMenuNumerator], a
	ld a, 1
	ldh [hCurSelectionItem], a
	ld a, TYPE_ENERGY_FIGHTING
	call CreateListOfEnergyAttachedToArena_GR
	xor a ; PLAY_AREA_ARENA
	call DisplayEnergyDiscardMenu
	ld a, 5
	ld [wAttachedEnergyMenuDenominator], a
.loop_select_energies
	; get player selection
	call HandleAttachedEnergyMenuInput
	jr nc, .got_energy_card_selection
	; tried to cancel, ask if player wants to finish selection
	ld a, 5 + 1
	call AskWhetherToQuitSelectingCards
	jr nc, .done_selecting_energies
	; not yet, loop back
	jr .update_discard_menu
.got_energy_card_selection
	ld hl, wAttachedEnergyMenuNumerator
	inc [hl]
	call GetNextPositionInTempList
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	call RemoveCardFromDuelTempList
	jr c, .done_selecting_energies
	; did we select 5 cards?
	; if so, then we are done
	ldh a, [hCurSelectionItem]
	cp 5 + 1
	jr nc, .done_selecting_energies
.update_discard_menu
	call UpdateAttachedEnergyMenu
	jr .loop_select_energies

.done_selecting_energies
	call GetNextPositionInTempList
	ld [hl], $ff ; terminating byte

	; clears all selection values
	call ClearPlayAreaList

	ldh a, [hCurSelectionItem]
	sub 2
	ldh [hTemp_ffa0], a
	jr z, .got_play_area_selection
	call SwapTurn

	; set num of selections made to 0
	xor a
	ld [wPlayAreaMultiSelectMenuNumSelections], a
	; set current item to 0
	ldh [hCurMenuItem], a

	; prepare to show Play Area
	call SetupPlayAreaScreen
	call PrintPlayAreaCardList_EnableLCD

.init_menu
	ldh a, [hCurMenuItem]
	ld hl, RockBlastSelectionMenuParameters
	call InitializeMenuParameters
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	; a = num of play area pkmn
	ld [wNumMenuItems], a

.select_loop
	call RefreshRockBlastSelectCounts
.loop_input
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input
	cp MENU_CANCEL
	jr nz, .selected_pkmn
	; B was pressed
	call UndoLastRockBlastSelection
	jr .select_loop

.selected_pkmn
	call GetNextPositionInTempList
	ldh a, [hCurMenuItem]
	ld [hl], a
	ld e, a
	ld d, $00
	ld hl, wPlayAreaList
	add hl, de
	inc [hl]

	; increment num of selections
	ld hl, wPlayAreaMultiSelectMenuNumSelections
	inc [hl]
	; is it equal to total selections allowed?
	ldh a, [hTemp_ffa0]
	cp [hl]
	jr nz, .select_loop
	; done all allowable selections
	call RefreshRockBlastSelectCounts

	ldh a, [hCurMenuItem]
	call DrawPlayAreaScreenToShowChanges
	ldh a, [hKeysPressed]
	and PAD_B
	jr z, .apply_selection
	call UndoLastRockBlastSelection
	jr .init_menu

.apply_selection
	call GetNextPositionInTempList
	ld [hl], $ff ; terminating byte
	call SwapTurn

.got_play_area_selection
	; wPlayAreaList list holds number of times each
	; bench Pokémon was chosen
	ldh a, [hTemp_ffa0]
	ld e, a
	ld d, $00
	ld hl, hTempList + 2
	add hl, de
	ld de, wPlayAreaList
	ld c, MAX_PLAY_AREA_POKEMON
.loop_selected_counts
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .loop_selected_counts
	ret

RockBlast_DiscardEnergiesAndDamageArenaEffect:
	ld hl, hTemp_ffa0
	ld a, [hli]
	or a
	jr nz, .loop_discard
	; a = ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ret
.loop_discard
	ld a, [hli]
	cp $ff
	jr z, .check_target
	call PutCardInDiscardPile
	jr .loop_discard
.check_target
	ld a, [hl]
	or a
	jr z, .selected_bench
	; deal damage to arena card
	call SwapTurn
	add a ; *2
	call ATimes10
	ld e, a
	ld d, $00
	ld b, PLAY_AREA_ARENA
	call DealDamageToPlayAreaPokemon_RegularAnim
	call SwapTurn
.selected_bench
	; we'll handle bench damage in next command
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ld hl, wLoadedAttackCategory
	res RESIDUAL_F, [hl]
	ret

RockBlast_DamageBenchEffect:
	ld hl, hTemp_ffa0
	ld a, [hli]
	or a
	ret z ; no cards discarded
	inc a
	ld e, a
	ld d, $00
	add hl, de
	ld b, PLAY_AREA_BENCH_1
	ld c, 5
	inc hl
	call SwapTurn
.loop_damage
	ld a, [hli]
	push hl
	push bc
	add a ; *2
	jr z, .next
	; deal count * 2 * 10 damage to this bench card
	call ATimes10
	ld e, a
	ld d, $00
	call DealDamageToPlayAreaPokemon_RegularAnim
.next
	pop bc
	pop hl
	inc b
	dec c
	jr nz, .loop_damage
	call SwapTurn
	ret

UndoLastRockBlastSelection:
	ld hl, wPlayAreaMultiSelectMenuNumSelections
	ld a, [hl]
	or a
	ret z ; nothing to undo
	dec [hl] ; decrement total selections
	ld hl, hCurSelectionItem
	dec [hl] ; decrement current item
	ld e, [hl]
	ld d, $00
	ld hl, hTempList
	add hl, de
	ld e, [hl]
	ld d, $00
	ld hl, wPlayAreaList
	add hl, de
	dec [hl] ; decrement count of this play area pkmn
	ret

RefreshRockBlastSelectCounts:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld e, a ; num play area pkmn
	lb bc, 0, 2 ; x, y
	ld hl, wPlayAreaList + PLAY_AREA_ARENA
.loop_play_area
	ld a, [hli]
	add SYM_0
	call WriteByteToBGMap0
	inc c
	inc c
	inc c ; y += 3
	dec e
	jr nz, .loop_play_area
	ret

RockBlastSelectionMenuParameters:
	menu_params 0, 0, 3, MAX_PLAY_AREA_POKEMON, SYM_CURSOR_R, SYM_SPACE, NULL

Fireworks_InitialEffect:
	call Func_6808d
	ret

Fireworks_AIEffect:
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	ret nc ; has energy
	xor a ; 0 damage
	call SetDefiniteDamage
	ret

Fireworks_AISelectEffect:
	ldtx de, IfTailsDiscard1EnergyCardFromYourselfText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret c ; got heads
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	ld a, [wDuelTempList + 0]
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

Fireworks_PlayerSelectEffect:
	ldtx de, IfTailsDiscard1EnergyCardFromYourselfText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	jr c, .heads

	; got tails, needs to discard a fire energy
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	ld a, $ff
	jr z, .got_selection
	xor a
	call DisplayEnergyDiscardMenu
.select
	call HandleAttachedEnergyMenuInput
	jr c, .select ; mandatory selection
	ldh a, [hTempCardIndex_ff98]
.got_selection
	ldh [hTempPlayAreaLocation_ffa1], a
.heads
	or a
	ret

Fireworks_DiscardEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; got heads
	ldh a, [hTempPlayAreaLocation_ffa1]
	cp $ff
	ret z ; selected a card
	call PutCardInDiscardPile
	ret

BigYawn_SleepCheck:
	; Slowbro is the only card that can attack while asleep
	; which means that the player can access its attacks
	; this prevents the player using Big Yawn if Slowbro is asleep
	call CheckIfAttackingCardIsAsleep
	ldtx hl, UnableDueToSleepText
	ret

BigYawn_SleepEffect:
	call SleepEffect
	call SwapTurn
	call SleepEffect
	call SwapTurn
	ret

BigSnoreEffect:
	; can only use this attack while asleep
	call CheckIfAttackingCardIsAsleep
	ldtx hl, CannotUseDueToNotAsleepText
	ccf ; carry set if NOT asleep
	ret

; returns carry if turn-holder's Arena card is asleep
CheckIfAttackingCardIsAsleep:
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	and CNF_SLP_PRZ
	cp ASLEEP
	jr nz, .not_asleep
	scf
	ret
.not_asleep
	or a
	ret

SpookifyEffect:
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	call GetNonTurnDuelistVariable
	set SUBSTATUS3_SPOOKIFY_F, [hl]
	ret

Poltergeist_AIEffect:
	ld a, 10 ; estimates 1 Trainer card in hand
	lb de, 0, 30 ; estimates min 0 and max 3 Trainer cards in hand
	call SetExpectedAIDamage
	ret

Poltergeist_10DamagePerTrainerEffect:
	call SwapTurn
	call CreateHandCardList
	jr c, .no_hand

	; shows hand card list
	call InitAndDrawCardListScreenLayout
	ldtx hl, ChooseCardToCheckText
	ldtx de, DuelistHandText
	call SetCardListHeaderAndInfoText
	ld a, PAD_A | PAD_START
	ld [wNoItemSelectionMenuKeys], a
	call DisplayCardList

	; count how many Trainer cards there are
	ld hl, wDuelTempList
	ld c, 0
.loop_hand_cards
	ld a, [hli]
	cp $ff
	jr z, .got_tally
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wLoadedCard1Type]
	cp TYPE_TRAINER
	jr nz, .loop_hand_cards
	inc c
	jr .loop_hand_cards

.got_tally
	call SwapTurn
	; does number of Trainer cards times 10 damage
	ld l, c
	ld h, 10
	call HtimesL
	ld a, l
	ld [wDamage], a
	ld a, h
	ld [wDamage + 1], a
	ret

.no_hand
	ldtx hl, DuelistHasNoCardsInHandText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	xor a
	call SetDefiniteDamage
	ret

BadDreamsEffect:
	ldtx de, AsleepIfHeadsConfusedIfTailsText
	call TossCoin
	jr c, .heads
; tails
	call ConfusionEffect
	ret
.heads
	call SleepEffect
	ret

GrudgeEffect:
	call SwapTurn
	call CountPrizes
	call SwapTurn
	ld e, a
	ld a, [wDuelInitialPrizes]
	sub e ; (initial prizes) - (current prizes)
	call ATimes10
	call AddToDamage
	ret

PowerOfDarkness_InitialEffect:
	call Func_6808d
	scf
	ret

PowerOfDarkness_PlayerSelectEffect:
	ldtx de, PowerOfDarknessCheckText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
	ldtx hl, ChoosePokemonToReturnToHandText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	call HasAlivePokemonInPlayArea
.select
	call OpenPlayAreaScreenForSelection
	jr c, .select ; mandatory selection
	call SwapTurn
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

PowerOfDarkness_AISelectEffect:
	ldtx de, PowerOfDarknessCheckText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
	xor a ; the Defending Pokémon
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

PowerOfDarkness_ReturnToHandEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; got tails

	; add to hand all cards that are in
	; the chosen Play Area location
	call SwapTurn
	ldh a, [hTempPlayAreaLocation_ffa1]
	or CARD_LOCATION_PLAY_AREA
	ld b, a
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop_add_to_hand
	ld a, [hl]
	cp b
	jr nz, .next_card
	ld a, l
	call AddCardToHand
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_add_to_hand

	ldh a, [hTempPlayAreaLocation_ffa1]
	add DUELVARS_ARENA_CARD
	ld l, a
	ld a, [hl]
	ldh [hTempCardIndex_ff98], a
	; indicate empty play area location
	ld [hl], $ff
	; zero out its HP
	ldh a, [hTempPlayAreaLocation_ffa1]
	add DUELVARS_ARENA_CARD_HP
	ld l, a
	ld [hl], $00
	; get card's name for printing text
	ldh a, [hTempCardIndex_ff98]
	call LoadCardDataToBuffer1_FromDeckIndex
	ld hl, wLoadedCard1Name
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call LoadTxRam2
	ldtx hl, PokemonAndAllAttachedCardsReturnedToHandText
	call DrawWideTextBox_WaitForInput

	xor a
	ld [wDuelDisplayedScreen], a
	call SwapTurn
	call HandleDestinyBondAndBetweenTurnKnockOuts
	ret

PsyHorrorEffect:
	ldtx de, AsleepIfHeadsConfusedIfTailsText
	call TossCoin
	jr c, .heads
; tails
	call ConfusionEffect
	ret
.heads
	call SleepEffect
	ret

PuppetMasterEffect:
	scf
	ret

HypnoMindShockEffect:
	ld hl, wDamage + 1
	set UNAFFECTED_BY_WEAKNESS_RESISTANCE_F, [hl]
	ret

SaltWater_DeckCheck:
	call Func_6808d
	call CheckIfDeckIsEmpty
	ret

SaltWater_AIEffect:
	; this selection is handled in AISelectSpecialAttackParameters
	xor a
	ldh [hTemp_ffa0], a
	ret

SaltWater_PlayerSelectEffect:
	ldtx de, IfHeadsAttachUpTo3WaterEnergyFromDeckText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails

	; was heads
	ld a, 1
	ldh [hCurSelectionItem], a
	call CreateDeckCardList
.init_menu
	call InitAndDrawCardListScreenLayout
	ldtx hl, ChooseWaterEnergyText
	ldtx de, DuelistDeckText
	call SetCardListHeaderAndInfoText
.loop_selection
	call DisplayCardList
	jr nc, .selected_card
	; prompt player if they want to quit if more cards
	; are available to be selected
	ld a, 3 + 1
	call AskWhetherToQuitSelectingCards
	jr nc, .finished_selection ; "yes"
	jr .init_menu              ; "no"
.selected_card
	ldh a, [hTempCardIndex_ff98]
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wLoadedCard1Type]
	cp TYPE_ENERGY_WATER
	jr nz, .loop_selection
	call GetNextPositionInTempList
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	call RemoveCardFromDuelTempList
	jr c, .finished_selection
	ldh a, [hCurSelectionItem]
	cp 3 + 1
	jr c, .init_menu
	; no more cards that can be selected
.finished_selection
	call GetNextPositionInTempList
	ld [hl], $ff ; terminating byte
	or a
	ret

SaltWater_ClearAnimationIfFailed:
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; was heads
	; a = ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ret

SaltWater_AttachToArenaEffect:
	ld hl, hTemp_ffa0
	ld a, [hli]
	or a
	ret z ; was tails

	; attach all cards selected from the deck
	; to the card in the Arena
.loop_attach_energy
	ld a, [hli]
	cp $ff
	jr z, .finish
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	push hl
	ld e, PLAY_AREA_ARENA
	call PutHandCardInPlayArea
	pop hl
	jr .loop_attach_energy

.finish
	call ShuffleCardsInDeck
	ret

DoubleEdgedPincersEffect:
	ld a, SUBSTATUS1_DOUBLE_DAMAGE
	call ApplySubstatus1ToAttackingCard
	ret

BoneToss_InitialEffect:
	call Func_6808d
	ret

BoneToss_AIEffect:
	ld a, 30 / 2
	lb de, 0, 30
	call SetExpectedAIDamage
	ret

BoneToss_AISelectEffect:
	ldtx de, IfHeads30DamageToOppIfTails10DamageToBenchText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret c ; heads

	; tails, choose a Bench pkmn to damage
	call CheckNonTurnDuelistHasBench
	jr c, SetUnsuccessfulBoneToss
	call AIFindTargetForBenchAttack
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

BoneToss_PlayerSelectEffect:
	ldtx de, IfHeads30DamageToOppIfTails10DamageToBenchText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret c ; heads

	; tails, choose a Bench pkmn to damage
	call CheckNonTurnDuelistHasBench
	jr c, SetUnsuccessfulBoneToss
	ldtx hl, ChooseBenchedPokemonToGiveDamageText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	call HasAlivePokemonInBench
.select
	call OpenPlayAreaScreenForSelection
	jr c, .select ; mandatory selection
	ldh [hTempPlayAreaLocation_ffa1], a
	call SwapTurn
	ret

SetUnsuccessfulBoneToss:
	xor a
	ldh [hTemp_ffa0], a
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

BoneToss_ArenaDamageEffect:
	ldh a, [hTemp_ffa0]
	or a
	jr z, .set_atk_anim_none
	; attack Arena card
	ld a, 30
	call SetDefiniteDamage
	ret
.set_atk_anim_none
	; a = ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ret

BoneToss_BenchDamageEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; got heads
	ldh a, [hTempPlayAreaLocation_ffa1]
	or a
	ret z ; no selection

	; deal 10 damage to selected Bench pkmn
	call SwapTurn
	ld b, a
	ld a, ATK_ANIM_BONE_TOSS_BENCH
	ld [wLoadedAttackAnimation], a
	ld de, 10
	call DealDamageToPlayAreaPokemon
	call SwapTurn
	ret

PoisonMist_CheckUse:
	call CheckIfCanUsePkmnPowerThisTurn
	ret

PoisonMist_SetAffectedByPoisonMistEffect:
	call SetUsedPkmnPowerThisTurnFlag
	ldtx de, PoisonMistCheckText
	call TossCoin
	ret nc ; tails
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	set AFFECTED_BY_POISON_MIST_F, [hl]
	ret

GasExplosionEffect:
	ld a, 30
	call DealRecoilDamageToSelf
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	or a
	ret nz ;
	ld a, TRUE
	ld [wKnockedOutByGasExplosion], a
	ret

MountainBreak_DeckCheck:
	call CheckIfDeckIsEmpty
	ret

MountainBreak_DiscardAndAddToHandEffect:
	ld a, 5
	ldh [hCurSelectionItem], a
.loop_draw
	call DrawCardFromDeck
	jr c, .no_more_cards
	ldh [hTempCardIndex_ff98], a
	call PutCardInDiscardPile
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wLoadedCard1Type]
	cp TYPE_ENERGY_FIGHTING
	jr nz, .not_fighting
	; add it to the hand
	ldh a, [hTempCardIndex_ff98]
	call MoveDiscardPileCardToHand
	call AddCardToHand
.not_fighting
	; show card
	ldtx hl, DiscardedCardText
	ldh a, [hTempCardIndex_ff98]
	call DisplayCardDetailScreen
	ld hl, hCurSelectionItem
	dec [hl]
	jr nz, .loop_draw
.no_more_cards
	ret

OneTwoStrike_AIEffect:
	ld a, (30 + 50) / 2
	lb de, 30, 50
	call SetExpectedAIDamage
	ret

OneTwoStrike_DamageBoostEffect:
	ld a, 20
	call AddDamageIfHeads
	ret

TailDrop_AIEffect:
	ld a, 80
	lb de, 0, 80
	call SetExpectedAIDamage
	ret

TailDrop_NoDamage25PercentEffect:
	ldtx de, FailIfEitherOf2CoinsIsTailsText
	ld a, 2
	call TossCoinATimes
	cp 2
	ret z ; got 2 heads
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	; a = 0 damage
	call SetDefiniteDamage
	call SetWasUnsuccessful
	ret

HideEffect:
	ldtx de, AttackSuccessCheckText
	call TossCoin
	jr c, .successful
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	call SetWasUnsuccessful
	ret
.successful
	ld a, SUBSTATUS1_HIDE
	call ApplySubstatus1ToAttackingCard
	ret

HorseaWaterGunEffect:
	lb bc, 1, 0
	call ApplyExtraWaterEnergy10DamageBonus
	ret

WaterBomb_PlayerSelectEffect:
	lb bc, 2, 0
	call CalculateExtraWaterEnergiesForDamageBonus
	call BenchMultiSelectMenuPlayerSelection
	ret

WaterBomb_AISelectEffect:
	lb bc, 2, 0
	call CalculateExtraWaterEnergiesForDamageBonus
	call BenchMultiSelectMenuAISelection
	ret

WaterBomb_BenchDamageEffect:
	ld hl, hTemp_ffa0
	ld a, [hli]
	or a
	ret z ; no damage to bench
	call SwapTurn
	ld b, PLAY_AREA_ARENA
	ld c, MAX_PLAY_AREA_POKEMON
.loop_play_area
	ld a, [hli]
	push hl
	push bc
	or a
	jr z, .next
	; deal 10 damage to this Play Area card
	call ATimes10
	ld e, a
	ld d, 0
	call DealDamageToPlayAreaPokemon_RegularAnim
.next
	pop bc
	pop hl
	inc b
	dec c
	jr nz, .loop_play_area
	call SwapTurn
	ret

StrangeBeamEffect:
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	get_turn_duelist_var
	set SUBSTATUS3_STRANGE_BEAM_F, [hl]
	ret

SlashingStrike_CheckUse:
	ld a, SUBSTATUS1_CANNOT_USE_SLASHING_STRIKE
	call CheckIfHasSubstatusThatPreventsUsingAttack
	ret

SlashingStrike_CannotUseNextTurnEffect:
	ld a, SUBSTATUS1_CANNOT_USE_SLASHING_STRIKE
	call ApplySubstatus1ToAttackingCardAndSetCountdown
	ret

BurningFire_AIEffect:
	xor a
	call CreateListOfFireEnergyAttachedToArena
	call ATimes10
	add 10
	ld e, a  ; max damage
	ld d, 10 ; min damage
	ld a, d  ; mean damage
	call SetExpectedAIDamage
	ret

BurningFire_AISelectEffect:
	; this selection is handled in AISelectSpecialAttackParameters
	ld a, $ff
	ldh [hTemp_ffa0], a
	ret

BurningFire_PlayerSelectEffect:
	ldtx hl, ProcedureForBurningFireText
	call DrawWholeScreenTextBox
.start_selection
	; copy all player variables to temporary buffer
	; this is done so that we temporarily discard chosen cards
	; and at the end of selection this is reverted
	; actual discarding is done in next effect command step
	ldh a, [hWhoseTurn]
	ld h, a
	ld l, LOW(wPlayerDuelVariables)
	ld de, wTempCardCollection
.loop_copy_to_buffer
	ld a, [hli]
	ld [de], a
	inc e
	jr nz, .loop_copy_to_buffer

	xor a
	ldh [hCurSelectionItem], a

	; first select a play area Pokémon
.select_play_area_pkmn
	call HasAlivePokemonInPlayArea
.play_area_selection
	call OpenPlayAreaScreenForSelection
	cp MENU_CANCEL ; B pressed?
	jr z, .done_selecting_energies
	; selected a pkmn, does it have Fire energies?
	ldh [hTempPlayAreaLocation_ff9d], a
	call GetListOfFireEnergiesFromPlayAreaCard
	jr c, .play_area_selection ; no Fire energies
	ldh a, [hTempPlayAreaLocation_ff9d]
	call DisplayEnergyDiscardMenu
	ldh a, [hCurSelectionItem]
	ld [wAttachedEnergyMenuNumerator], a
	xor a
	ld [wAttachedEnergyMenuDenominator], a
	call HandleAttachedEnergyMenuInput
	jr c, .select_play_area_pkmn ; cancelled operation
	; selected a Fire energy, place it in Discard Pile
	call PutCardInDiscardPile
	call GetNextPositionInTempList
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	ldh a, [hCurSelectionItem]
	cp 15 ; max 15 energies chosen this way
	jr c, .select_play_area_pkmn

.done_selecting_energies
	call GetNextPositionInTempList
	ld [hl], $ff ; terminating byte

	; restore player variables from buffer
	ldh a, [hWhoseTurn]
	ld d, a
	ld e, LOW(wPlayerDuelVariables)
	ld hl, wTempCardCollection
.loop_copy_from_buffer
	ld a, [hli]
	ld [de], a
	inc e
	jr nz, .loop_copy_from_buffer
	ldh a, [hCurSelectionItem] ; num energies chosen to discard
	dec a
	ld l, a
	ld h, $00
	call LoadTxRam3
	ldtx hl, DiscardingXCardsPromptText
	call YesOrNoMenuWithText_SetCursorToYes
	jr c, .start_selection
	ret

BurningFire_DiscardAndMultiplierEffect:
	ld hl, hTemp_ffa0
	ld c, 0 ; energy discarded tally
.loop_discard
	ld a, [hli]
	cp $ff
	jr z, .done_discard
	call PutCardInDiscardPile
	inc c
	jr .loop_discard
.done_discard
	; do 10 * discarded energies in damage
	ld a, c
	call ATimes10
	call AddToDamage
	ret

KickingAndStamping_InitialEffect:
	call Func_6808d
	ret

KickingAndStamping_AIEffect:
	ld a, (20 + 30) / 2
	lb de, 20, 30
	call SetExpectedAIDamage
	ret

KickingAndStamping_Switch50PercentEffect:
	; AI flips a coin, if tails, defending card is forced to switch
	ldtx de, KickingAndStampingCheckText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret c ; tails, will do more damage
	call HandleMandatorySwitchSelection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

KickingAndStamping_DamageBoostEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; was tails, no damage boost
	ld a, 10
	call AddToDamage
	ret

KickingAndStamping_SwitchEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; was heads, no switching
	ldh a, [hTempPlayAreaLocation_ffa1]
	call HandleSwitchDefendingPokemonEffect
	ret

FossilGuidance_CheckUse:
	call CheckIfCanUsePkmnPowerThisTurn
	ret c
	call CheckIfAnyMysteriousFossilCardsInDiscardPile
	ldtx hl, NoFossilsInDiscardPileText
	ret

FossilGuidance_AddToHand50PercentEffect:
	call SetUsedPkmnPowerThisTurnFlag
	ldtx de, FossilGuidanceCheckText
	call TossCoin
	ret nc ; tails
	; was successful, add it to the hand
	call CheckIfAnyMysteriousFossilCardsInDiscardPile
	ldh a, [hTempCardIndex_ff98]
	call MoveDiscardPileCardToHand
	call AddCardToHand
	ldh a, [hTempCardIndex_ff98]
	call DisplayPlayerDrawCardScreen
	ret

; returns carry if NO Mysterious Fossil cards in the Discard Pile
CheckIfAnyMysteriousFossilCardsInDiscardPile:
	call CreateDiscardPileCardList
	ld hl, wDuelTempList
.loop
	ld a, [hli]
	ldh [hTempCardIndex_ff98], a
	cp $ff
	jr z, .none_found
	call GetCardIDFromDeckIndex
	cp16 MYSTERIOUS_FOSSIL
	jr nz, .loop
	or a
	ret
.none_found
	scf
	ret

TentacleGrip_DeckAndEnergyCheck:
	call CheckIfDeckIsEmpty
	ret c ; no cards in deck
	ld a, TYPE_ENERGY_WATER
	call CreateListOfEnergyAttachedToArena_GR
	ldtx hl, NoWaterEnergyText
	ret ; carry if no Water energies attached

TentacleGrip_FlipCoinsEffect:
	ld a, TYPE_ENERGY_WATER
	call CreateListOfEnergyAttachedToArena_GR
	; a = num of Water energies attached to Arena card
	ldtx de, DrawCardForEachHeadsText
	call TossCoinATimes
	ldh [hTemp_ffa0], a
	ret

TentacleGrip_DrawEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; no heads
	add a ; * 2
	; a = num of cards to draw
	call DisplayDrawNCardsScreen
	ldh a, [hTemp_ffa0]
	add a
	ld c, a
.loop_draw
	call DrawCardFromDeck
	jr c, .no_more_cards
	ldh [hTempCardIndex_ff98], a
	call AddCardToHand
	call IsPlayerTurn
	jr nc, .next_draw
	; show card to player
	push bc
	call DisplayPlayerDrawCardScreen
	pop bc
.next_draw
	dec c
	jr nz, .loop_draw
.no_more_cards
	ret

CorrosiveAcid_CheckCanUse:
	ld a, SUBSTATUS1_CANNOT_USE_CORROSIVE_ACID
	call CheckIfHasSubstatusThatPreventsUsingAttack
	ret

CorrosiveAcid_ParalysisOrCannotUseNextTurnEffect:
	ldtx de, ParalyzedIfHeadsUnableToAttackNextTurnIfTailsText
	call TossCoin
	jr nc, .tails
; heads
	call ParalysisEffect
	ret
.tails
	ld a, ATK_ANIM_CORROSIVE_ACID
	ld [wLoadedAttackAnimation], a
	ld a, SUBSTATUS1_CANNOT_USE_CORROSIVE_ACID
	call ApplySubstatus1ToAttackingCardAndSetCountdown
	ret

CompleteRecovery_HPAndStatusCheck:
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	or a
	ret nz ; has damage counters
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	or a
	ret nz ; has status
	ldtx hl, NotAffectedByStatusText
	scf
	ret

CompleteRecovery_ClearStatusAndHealDamageEffect:
	; clear any status
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	ld [hl], NO_STATUS

	; heal all damage
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	ld e, a
	ld d, 0
	call ApplyAndAnimateHPRecovery

	; discard all energies attached to Arena
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop_discard
	ld a, [hl]
	cp CARD_LOCATION_ARENA
	jr nz, .next_card
	ld a, l
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wLoadedCard1Type]
	cp TYPE_ENERGY
	jr c, .next_card
	cp TYPE_TRAINER
	jr nc, .next_card ; PlusPower and Defender stay
	ld a, l
	call PutCardInDiscardPile
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_discard
	ret

PsychoBlast_InitialEffect:
	call CreateNonTurnDuelistArenaEnergyCardList
	jr c, .no_cards
	call Func_6808d
.no_cards
	or a
	ret

PsychoBlast_PlayerSelectEffect:
	xor a
	ldh [hTempPlayAreaLocation_ffa1], a
	call CreateNonTurnDuelistArenaEnergyCardList
	ret c ; arena has no energy attached
	ldtx de, IfHeadsDiscard1EnergyCardFromOpponentText
	call Serial_TossCoin
	ldh [hTempPlayAreaLocation_ffa1], a
	ret nc ; tails
	; discard an energy from Defending card
	call HandleDiscardEnergyFromDefendingCardPlayerSelection
	ret

PsychoBlast_AISelectEffect:
	xor a
	ldh [hTempPlayAreaLocation_ffa1], a
	call CreateNonTurnDuelistArenaEnergyCardList
	ret c ; arena has no energy attached
	ldtx de, IfHeadsDiscard1EnergyCardFromOpponentText
	call Serial_TossCoin
	ldh [hTempPlayAreaLocation_ffa1], a
	ret nc ; tails
	; discard an energy from Defending card
	call _AIPickEnergyCardToDiscardFromDefendingPokemon
	ldh [hTemp_ffa0], a
	ret

PsychoBlast_DiscardEffect:
	ldh a, [hTempPlayAreaLocation_ffa1]
	or a
	ret z ; no discard
	call DiscardEnergyEffect
	ret

DarkPersianAltFascinate_InitialEffect:
	call FascinateInitialEffect
	ret

DarkPersianAltFascinate_AISelectEffect:
	call FascinateAISelectEffect
	ret

DarkPersianAltFascinate_PlayerSelectEffect:
	call FascinatePlayerSelectEffect
	ret

DarkPersianAltFascinate_LoadAnimation:
	call FascinateLoadAnimation
	ret

DarkPersianAltFascinate_SwitchEffect:
	call FascinateSwitchEffect
	ret

TextureMagic_ResistanceCheck:
	call CheckIfAttackingCardHasResistance
	ret

TextureMagic_AISelectEffect:
	; this is handled in AISelectSpecialAttackParameters
	ld a, $ff
	ldh [hTemp_ffa0], a
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

TextureMagic_PlayerSelectEffect:
	; assume Defending card has no weakness
	ld a, $ff
	ldh [hTempPlayAreaLocation_ffa1], a
	call CheckIfDefendingCardHasWeakness
	jr nc, .has_weakness
	; no weakness, skip
	ldtx hl, CannotChangeWeaknessDueToNoWeaknessText
	call DrawWideTextBox_WaitForInput
	jr .handle_selection_of_resistance
.has_weakness
	call HandleConversion1PlayerSelection
	ldh a, [hTemp_ffa0]
	ldh [hTempPlayAreaLocation_ffa1], a
.handle_selection_of_resistance
	call HandleConversion2PlayerSelection
	ret

TextureMagic_ChangeWeaknessAndResistanceEffect:
	ldh a, [hTempPlayAreaLocation_ffa1]
	cp $ff
	jr z, .skip_change_weakness
	ldh a, [hTemp_ffa0]
	push af
	ldh a, [hTempPlayAreaLocation_ffa1]
	ldh [hTemp_ffa0], a
	call ChangeDefendingCardsWeakness
	call WaitForWideTextBoxInput
	pop af
	ldh [hTemp_ffa0], a
.skip_change_weakness
	call ChangeAttackingCardsResistance
	ret

CoolPorygon3DAttack_AIEffect:
	ld a, (20 * 3) / 2
	lb de, 0, 60
	call SetExpectedAIDamage
	ret

CoolPorygon3DAttack_MultiplierEffect:
	ld hl, 20
	call LoadTxRam3
	ldtx de, DamageCheckXDamageTimesHeadsText
	ld a, 3
	call TossCoinATimes
	add a ; *2
	call ATimes10
	call SetDefiniteDamage
	ret

Eat_CountersCheck:
	ld a, DUELVARS_ARENA_CARD_FOOD_COUNTERS
	get_turn_duelist_var
	ldtx hl, CannotUseSinceItAlreadyHas2FoodCountersText
	cp 2
	ccf
	; carry set if food counters >= 2
	ret

Eat_AddFoodCounterEffect:
	; increment num of food counters
	ld a, DUELVARS_ARENA_CARD_FOOD_COUNTERS
	get_turn_duelist_var
	inc [hl]
	ld l, [hl]
	ld h, $00
	call LoadTxRam3
	ldtx hl, Put1FoodCounterCurrentNumberText
	call DrawWideTextBox_PrintText
	call DrawDuelHUDs
	ret

Rollout_AIEffect:
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_FOOD_COUNTERS
	get_turn_duelist_var
	ld e, a
	add a
	add e
	call ATimes10 ; *30
	add 20
	ld [wAIMaxDamage], a
	xor a
	ld [wDamage + 1], a
	ld a, 20
	ld [wDamage], a
	ld [wAIMinDamage], a
	ret

Rollout_AISelectEffect:
	; this is handled in AISelectSpecialAttackParameters
	xor a
	ldh [hTemp_ffa0], a
	ret

Rollout_PlayerSelectEffect:
	ld a, DUELVARS_ARENA_CARD_FOOD_COUNTERS
	get_turn_duelist_var
	ldh [hTemp_ffa0], a
	or a
	ret z ; has 0 counters, nothing to do
	inc a
	ldh [hCurSelectionItem], a

	; prepare to show selection screen
	call EmptyScreen
	lb de, 0, 0
	lb bc, 20, 13
	call DrawRegularTextBox
	ldtx hl, ChooseHowManyFoodCountersToRemoveText
	call DrawWideTextBox_PrintText

	; draw the different choices of
	; number of food counters to remove (0, 1, 2)
	; in a vertical list
	ldh a, [hCurSelectionItem]
	ld c, a
	lb de, 2, 2
	ld b, SYM_0
.loop_draw_digits
	push bc
	ld a, b ; digit symbol
	ld c, e ; y
	ld b, d ; x
	call WriteByteToBGMap0
	; print "counters" text
	push de
	inc d ; x += 1
	ldtx hl, EffectTargetGeneralUnitText
	call InitTextPrinting_ProcessTextFromID
	pop de
	pop bc
	inc e ; y += 1
	inc b ; next digit
	dec c
	jr nz, .loop_draw_digits

	call EnableLCD
	ld hl, RolloutMenuParameters
	xor a
	call InitializeMenuParameters
	ldh a, [hCurSelectionItem]
	ld [wNumMenuItems], a
.loop_input
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input
	cp $ff
	jr z, .cancelled
	; got choice
	ldh [hTemp_ffa0], a
	or a
	ret
.cancelled
	scf
	ret

Rollout_RemoveCountersAndDamageBoostEffect:
	; decrease num food counters selected
	ldh a, [hTemp_ffa0]
	ld e, a
	ld a, DUELVARS_ARENA_CARD_FOOD_COUNTERS
	get_turn_duelist_var
	sub e
	ld [hl], a

	; add num chosen * 30 to damage
	ld a, e
	add a
	add e
	call ATimes10
	call AddToDamage
	ret

RolloutMenuParameters:
	menu_params 1, 2, 1, 6, SYM_CURSOR_R, SYM_SPACE, NULL

	ret ; stray ret

EnergyControl_EnergyCheck:
	call Func_6808d

	; run through all cards on non-turn holder's side
	; and return carry if none of them have basic energy cards attached
	call SwapTurn
	ld b, PLAY_AREA_ARENA - 1
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
.loop_play_area
	inc b
	ld a, [hli]
	cp $ff
	jr z, .none_found
	push hl
	push bc
	call CreateListOfBasicEnergyCardsAttachedToPlayAreaCard
	pop bc
	pop hl
	jr c, .loop_play_area
	; found at least 1 basic card attached
.done
	call SwapTurn
	ret
.none_found
	ldtx hl, NoBasicEnergyAttachedToPokemonInOppPlayAreaText
	scf
	jr .done

EnergyControl_AISelectEffect:
	; this is handled in AISelectSpecialAttackParameters
	xor a
	ldh [hTemp_ffa0], a
	ret

EnergyControl_PlayerSelectEffect:
	ldtx de, AttackSuccessCheckText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	jr c, .successful
; unsuccessful
	call SetWasUnsuccessful
	ret

.successful
	ldtx hl, ChoosePokemonToRemoveEnergyFromText
	call DrawWideTextBox_WaitForInput

	; choose a Play Area card
	call SwapTurn
.start_selection
	call HasAlivePokemonInPlayArea
.select_play_area_1
	call OpenPlayAreaScreenForSelection
	jr c, .select_play_area_1 ; mandatory selection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	call CreateListOfBasicEnergyCardsAttachedToPlayAreaCard
	jr c, .select_play_area_1 ; no energy cards
	; has basic energy cards, select energy card
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempPlayAreaLocation_ffa1], a
	ld e, a
	call DisplayEnergyDiscardMenu
	call HandleAttachedEnergyMenuInput
	jr c, .start_selection
	ldh a, [hTempCardIndex_ff98]
	ldh [hTempRetreatCostCards], a

	; got selection of donor of energy card,
	; now select receiver of this energy
	ldtx hl, ChoosePokemonToAttachEnergyToText
	call DrawWideTextBox_WaitForInput
	call HasAlivePokemonInPlayArea
.select_play_area_2
	call OpenPlayAreaScreenForSelection
	jr c, .select_play_area_2 ; mandatory selection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hAIEnergyTransPlayAreaLocation], a
	call SwapTurn
	ret

EnergyControl_SwitchEnergyEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; none chosen

	call SwapTurn
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld e, a
	call HandlePlayAreaCardNoDamageOrEffect
	jr c, .done
	ldh a, [hAIEnergyTransPlayAreaLocation]
	ld e, a
	call HandlePlayAreaCardNoDamageOrEffect
	jr c, .done
	ldh a, [hAIEnergyTransPlayAreaLocation]
	ld e, a
	ldh a, [hTempRetreatCostCards]
	call AddCardToHand
	call PutHandCardInPlayArea
	ldh a, [hTempPlayAreaLocation_ffa1]
	or a
	jr nz, .done
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	get_turn_duelist_var
	ld [hl], LAST_TURN_EFFECT_DISCARD_ENERGY
.done
	call SwapTurn
	ret

Telekinesis_UnaffectedByWREffect:
	ld a, 30
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret

Telekinesis_PlayerSelectEffect:
	call HandlePlayerSelectOppPlayAreaPkmn
	ret

Telekinesis_AISelectEffect:
	call AIFindTargetForPlayAreaAttack
	ldh [hTemp_ffa0], a
	ret

Telekinesis_ArenaDamageEffect:
	ldh a, [hTemp_ffa0]
	or a
	jr nz, .bench
; arena
	call PreparePlayAreaAttackAgainstArena
	ret c
	ld a, 30
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret
.bench
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ret

Telekinesis_BenchDamageEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; arena

	; damage bench card
	call SwapTurn
	ld b, a
	ld a, ATK_ANIM_TELEKINESIS_BENCH
	ld [wLoadedAttackAnimation], a
	ld de, 30
	call DealDamageToPlayAreaPokemon
	call SwapTurn
	ret

Recharge_DeckCheck:
	call CheckIfDeckIsEmpty
	ret

Recharge_PlayerSelectEffect:
	call CreateDeckCardList
	ldtx hl, ChooseALightningEnergyFromDeckText
	ldtx bc, EffectTargetLightningEnergyText
	ld a, CARDSEARCH_LIGHTNING_ENERGY
	call LookForCardsInDeck_GR
	jr c, .got_selection
	ldtx hl, ChooseALightningEnergyText
	ldtx de, DuelistDeckText
	call SelectCardSearchTarget
.got_selection
	ldh [hTemp_ffa0], a
	ret

Recharge_AISelectEffect:
	ld a, CARDSEARCH_LIGHTNING_ENERGY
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

Recharge_AttachFromDeckEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	jr z, .finish
	; attach it from the deck
	call SearchCardInDeckAndAddToHand
	get_turn_duelist_var
	ld [hl], CARD_LOCATION_ARENA
.finish
	call ShuffleCardsInDeck
	ret

PikachuThunderboltEffect:
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	ld hl, wDuelTempList
.loop_discard
	ld a, [hli]
	cp $ff
	ret z
	call PutCardInDiscardPile
	jr .loop_discard

; return carry if already used attack in this duel
FarfetchdAltLeekSlap_OncePerDuelCheck:
; can only use attack if it was never used before this duel
	ld a, DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	and USED_LEEK_SLAP_THIS_DUEL
	ret z
	ldtx hl, CannotBeUsedTwiceText
	scf
	ret

FarfetchdAltLeekSlap_SetUsedThisDuelFlag:
	ld a, DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	set USED_LEEK_SLAP_THIS_DUEL_F, [hl]
	ret

FarfetchdAltLeekSlap_NoDamage50PercentEffect:
	ldtx de, DamageCheckIfTailsNoDamageText
	call TossCoin
	ret c
	xor a ; 0 damage
	call SetDefiniteDamage
	ret

DizzyPunch_AIEffect:
	ld a, (10 * 2) / 2
	lb de, 0, 20
	call SetExpectedAIDamage
	ret

DizzyPunch_MultiplierEffect:
	ld hl, 10
	call LoadTxRam3
	ldtx de, DamageCheckXDamageTimesHeadsText
	ld a, 2
	call TossCoinATimes
	call ATimes10
	call SetDefiniteDamage
	ret

TripOver_AIEffect:
	ld a, (20 + 30) / 2
	lb de, 20, 30
	call SetExpectedAIDamage
	ret

TripOver_DamageBoost50PercentEffect:
	ld a, 10
	call AddDamageIfHeads
	ret

GoUndergroundEffect:
	scf
	ret

EarthWave_PlayerSelectEffect:
	call CheckNonTurnDuelistHasBench
	jr nc, .has_bench
	ld a, $ff
	ldh [hTempList], a
	ret

.has_bench
	call SwapTurn
	ldtx hl, ChooseUpTo2BenchedPokemonToGiveDamageText
	call DrawWideTextBox_WaitForInput

; init number of items in list and cursor position
	xor a
	ldh [hCurSelectionItem], a
	ld [wCurGigashockItem], a
	call SetupPlayAreaScreen
.start
	call PrintPlayAreaCardList_EnableLCD
	push af
	ld a, [wCurGigashockItem]
	ld hl, EarthPowerMenuParameters
	call InitializeMenuParameters
	pop af

; exclude Arena Pokemon from number of items
	dec a
	ld [wNumMenuItems], a
.loop_input
	call DoFrame
	call HandleMenuInput
	ld a, e
	ld [wCurGigashockItem], a
	jr nc, .loop_input
	ldh a, [hCurMenuItem]
	cp MENU_CANCEL
	jr z, .try_cancel

	call .CheckIfChosenAlready
	jr nc, .asm_6648a
	; play SFX
	call PlaySFX_InvalidChoice
	jr .loop_input

.asm_6648a
; mark this Play Area location
	ldh a, [hCurMenuItem]
	inc a
	ld b, SYM_FIGHTING
	call DrawSymbolOnPlayAreaCursor
; store it in the list of chosen Bench Pokemon
	call GetNextPositionInTempList
	ldh a, [hCurMenuItem]
	inc a
	ld [hl], a

; check if 3 were chosen already
	ldh a, [hCurSelectionItem]
	ld c, a
	cp 2
	jr nc, .chosen ; check if already chose 2

	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	dec a
	cp c
	jr nz, .start ; if still more options available, loop back
	; fallthrough if no other options available to choose

.chosen
	ldh a, [hCurMenuItem]
	inc a
	call DrawPlayAreaScreenToShowChanges
	ldh a, [hKeysPressed]
	and PAD_B
	jr nz, .try_cancel
	call SwapTurn
	call GetNextPositionInTempList
	ld [hl], $ff ; terminating byte
	ret

.try_cancel
	ldh a, [hCurSelectionItem]
	or a
	jr z, .start ; none selected, can safely loop back to start

; undo last selection made
	dec a
	ldh [hCurSelectionItem], a
	ld e, a
	ld d, $00
	ld hl, hTempList
	add hl, de
	ld a, [hl]

	push af
	ld b, SYM_SPACE
	call DrawSymbolOnPlayAreaCursor
	call EraseCursor
	pop af

	dec a
	ld [wCurGigashockItem], a
	jp .start

; returns carry if Bench Pokemon
; in register a was already chosen.
.CheckIfChosenAlready:
	inc a
	ld c, a
	ldh a, [hCurSelectionItem]
	ld b, a
	ld hl, hTempList
	inc b
	jr .next_check
.check_chosen
	ld a, [hli]
	cp c
	scf
	ret z ; return if chosen already
.next_check
	dec b
	jr nz, .check_chosen
	or a
	ret

EarthWave_AISelectEffect:
; if Bench has 2 Pokemon or less, no need for selection,
; since AI will choose them all.
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	cp 1 + 2 ; should be 1 + 3
	jr nc, .start_selection

; select them all
	ld hl, hTempList
	ld b, PLAY_AREA_ARENA
	jr .next_bench
.select_bench
	ld [hl], b
	inc hl
.next_bench
	inc b
	dec a
	jr nz, .select_bench
	ld [hl], $ff ; terminating byte
	ret

.start_selection
; has more than 3 Bench cards, proceed to sort them
; by lowest remaining HP to highest, and pick first 3.
	call SwapTurn
	dec a
	ld c, a
	ld b, PLAY_AREA_BENCH_1

; first select all of the Bench Pokemon and write to list
	ld hl, hTempList
.loop_all
	ld [hl], b
	inc hl
	inc b
	dec c
	jr nz, .loop_all
	ld [hl], $00 ; end list with $00

; then check each of the Bench Pokemon HP
; sort them from lowest remaining HP to highest.
	ld de, hTempList
.loop_outer
	ld a, [de]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	ld c, a
	ld l, e
	ld h, d
	inc hl

.loop_inner
	ld a, [hli]
	or a
	jr z, .next ; reaching $00 means it's end of list

	push hl
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	pop hl
	cp c
	jr c, .loop_inner
	; a Bench Pokemon was found with less HP
	ld c, a ; store its HP

; switch the two
	dec hl
	ld b, [hl]
	ld a, [de]
	ld [hli], a
	ld a, b
	ld [de], a
	jr .loop_inner

.next
	inc de
	ld a, [de]
	or a
	jr nz, .loop_outer

; done
	ld a, $ff ; terminating byte
	ldh [hTempList + 2], a
	call SwapTurn
	ret

EarthWave_BenchDamageEffect:
	call SwapTurn
	ld hl, hTempList
.loop_selection
	ld a, [hli]
	cp $ff
	jr z, .done
	push hl
	ld b, a
	ld de, 10
	call DealDamageToPlayAreaPokemon_RegularAnim
	pop hl
	jr .loop_selection
.done
	call SwapTurn
	ret

EarthPowerMenuParameters:
	menu_params 0, 3, 3, MAX_PLAY_AREA_POKEMON, SYM_CURSOR_R, SYM_SPACE, NULL

SpecialDelivery_UseAndDeckCheck:
	call CheckIfCanUsePkmnPowerThisTurn
	ret c
	call CheckIfDeckIsEmpty
	ret

SpecialDelivery_PlayerSelectEffect:
	; draw a card (temporarily)
	call DrawCardFromDeck
	ldh [hTempRetreatCostCards], a
	ldh [hTempCardIndex_ff98], a
	call AddCardToHand
	call DisplayPlayerDrawCardScreen

	; select a card from hand to place on top of deck
	ldtx hl, ChooseCardToReturnToTopDeckText
	call DrawWideTextBox_WaitForInput
	call CreateHandCardList
	call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
.select_card
	call DisplayCardList
	jr c, .select_card ; mandatory selection
	ldh [hTempPlayAreaLocation_ffa1], a

	; return drawn card back to deck, it will be drawn in next step
	ldh a, [hTempRetreatCostCards]
	call RemoveCardFromHand
	call ReturnCardToDeck
	or a
	ret

SpecialDelivery_DrawAndPlaceInDeckEffect:
	call SetUsedPkmnPowerThisTurnFlag

	; actually draw card
	call DrawCardFromDeck
	call AddCardToHand

	; return selected card to deck
	ldh a, [hTempPlayAreaLocation_ffa1]
	call RemoveCardFromHand
	call ReturnCardToDeck
	ret

SupersonicFlight_AIEffect:
	ld a, 60
	lb de, 0, 60
	call SetExpectedAIDamage
	ret

SupersonicFlight_NoDamage50PercentEffect:
	ldtx de, AttackSuccessCheckText
	call TossCoin
	ret c ; got heads
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage
	call SetWasUnsuccessful
	ret

Trickle_AIEffect:
	ld a, (10 * 2) / 2
	lb de, 0, 20
	call SetExpectedAIDamage
	ret

Trickle_MultiplierEffect:
	ld hl, 10
	call LoadTxRam3
	ldtx de, DamageCheckXDamageTimesHeadsText
	ld a, 2
	call TossCoinATimes
	call ATimes10
	call SetDefiniteDamage
	ret

DragonRage_AIEffect:
	ld a, 50
	lb de, 0, 50
	call SetExpectedAIDamage
	ret

DragonRage_NoDamage75PercentEffect:
	ldtx de, FailIfEitherOf2CoinsIsTailsText
	ld a, 2
	call TossCoinATimes
	cp 2
	ret z ; got 2 heads
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage
	call SetWasUnsuccessful
	ret

TogepiSnivelEffect:
	ld a, SUBSTATUS2_REDUCE_BY_20
	call ApplySubstatus2ToDefendingCard
	ret

MiniMetronome_CheckAttacks:
	call Func_6808d
	call CheckIfDefendingCardHasAnyAttacks
	ret c ; no attacks selectable
	ld a, [wMiniMetronomeCoinTossResult]
	or a
	ret nz ; got heads in coin toss
	ldtx hl, UnableToSelectText
	scf
	ret

MiniMetronome_AISelectEffect:
	call GetMiniMetronomeCoinTossResult
	jr c, MiniMetronome_UseAttackEffect.no_carry
	call HandleAIMetronomeEffect
	ret

MiniMetronome_UseAttackEffect:
	call GetMiniMetronomeCoinTossResult
	jr c, .no_carry ; got heads, continue
	ld a, 2
	call HandlePlayerMetronomeEffect_GR
	ld a, [wMetronomeAttackCannotBeUsed]
	or a
	jr z, .no_carry ; requirements are met, continue
	; selected attack cannot be used due
	; to a missing requirement
	scf
	ret
.no_carry
	or a
	ret

; tosses coin to see if Mini-Metronome is successful
; returns carry if result was tails
GetMiniMetronomeCoinTossResult:
	ld a, [wMiniMetronomeCoinTossResult]
	cp 1
	jr nz, .toss_coin
	; coin toss already yielded heads
	or a
	ret
.toss_coin
	ldtx de, AttackSuccessCheckText
	call Serial_TossCoin
	ld [wMiniMetronomeCoinTossResult], a
	ccf
	ret nc ; got heads
	; got tails, unsuccessful
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	call SetWasUnsuccessful
	scf
	ret

MarillWaterGunEffect:
	lb bc, 2, 0
	call ApplyExtraWaterEnergy10DamageBonus
	ret

MankeyAltPeek_OncePerTurnCheck:
	call CheckIfCanUsePkmnPowerThisTurn
	ret

MankeyAltPeek_SelectEffect:
	call MankeyPeek_SelectEffect
	ret

IvysaurLeechSeedEffect:
	ld hl, wDealtDamage
	ld a, [hli]
	or [hl]
	ret z ; no damage dealt
	ld de, 10
	call ApplyAndAnimateHPRecovery
	ret

RaichuQuickAttack_AIEffect:
	ld a, (10 + 30) / 2
	lb de, 10, 30
	call SetExpectedAIDamage
	ret

RaichuQuickAttack_DamageBoostEffect:
	ld a, 20
	call AddDamageIfHeads
	ret

RaichuThunderboltEffect:
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	ld hl, wDuelTempList
.loop_discard
	ld a, [hli]
	cp $ff
	ret z
	call PutCardInDiscardPile
	jr .loop_discard

JynxDoubleSlap_AIEffect:
	ld a, (20 * 2) / 2
	lb de, 0, 40
	call SetExpectedAIDamage
	ret

JynxDoubleSlap_MultiplierEffect:
	ld hl, 20
	call LoadTxRam3
	ldtx de, DamageCheckXDamageTimesHeadsText
	ld a, 2
	call TossCoinATimes
	add a ; *2
	call ATimes10
	call SetDefiniteDamage
	ret

MeowthFurySwipes_AIEffect:
	ld a, 20 ; bug, should be (10 * 3) / 2
	lb de, 0, 40 ; bug, should be 30
	call SetExpectedAIDamage
	ret

MeowthFurySwipes_MultiplierEffect:
	ld hl, 10
	call LoadTxRam3
	ldtx de, DamageCheckXDamageTimesHeadsText
	ld a, 3
	call TossCoinATimes
	call ATimes10
	call SetDefiniteDamage
	ret

GrowlitheLunge_AIEffect:
	ld a, 20
	lb de, 0, 20
	call SetExpectedAIDamage
	ret

GrowlitheLunge_NoDamage50PercentEffect:
	ldtx de, AttackSuccessCheckText
	call TossCoin
	ret c ; was heads
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	call SetDefiniteDamage
	call SetWasUnsuccessful
	ret

GrowlitheLv12Ember_CheckEnergy:
	call CheckIfArenaCardHasFireOrRainbowEnergy
	ret

GrowlitheLv12Ember_PlayerSelectEffect:
	call PlayerPickFireEnergyCardToDiscard
	ret

GrowlitheLv12Ember_AISelectEffect:
	call AIPickFireEnergyCardToDiscard
	ret

GrowlitheLv12Ember_DiscardEffect:
	ldh a, [hTemp_ffa0]
	call PutCardInDiscardPile
	ret

ArcanineLv35TakeDownEffect:
	ld a, 20
	call DealRecoilDamageToSelf
	ret

SuperScoopUp_BenchCheck:
	call Func_6808d
	call CheckIfTurnDuelistHasBench
	ret

SuperScoopUp_PlayerSelection:
	; toss coin to check if successful
	ldtx de, TrainerCardSuccessCheckText
	call Serial_TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails

; print text box
	ldtx hl, ChoosePokemonToReturnToHandText
	call DrawWideTextBox_WaitForInput

; handle Player selection
	call HasAlivePokemonInPlayArea
.select_pkmn
	call OpenPlayAreaScreenForSelection
	jr c, .select_pkmn ; mandatory selection

	ldh [hTempPlayAreaLocation_ffa1], a
	or a
	ret nz ; if it wasn't the Active Pokemon, we are done

; handle switching to a Pokemon in Bench and store location selected.
	call EmptyScreen
	ldtx hl, SelectPokemonToPlaceInTheArenaText
	call DrawWideTextBox_WaitForInput
	call HasAlivePokemonInBench
	call OpenPlayAreaScreenForSelection
	ldh [hTempRetreatCostCards], a
	ret

SuperScoopUp_ReturnToHandEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; got tails

; store chosen card location to Scoop Up
	ldh a, [hTempPlayAreaLocation_ffa1]
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	ldh [hTempCardIndex_ff98], a
	ldh a, [hTempPlayAreaLocation_ffa1]
	or CARD_LOCATION_PLAY_AREA
	ld c, a

; find Basic Pokemon card that is in the selected Play Area location
; and add it and all cards attached to the hand
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop
	ld a, [hl]
	cp c
	jr nz, .next_card ; skip if not in selected location
	ld a, l
	call AddCardToHand
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop

; since the card has been moved to hand,
; MovePlayAreaCardToDiscardPile will take care
; of discarding every higher stage cards and other cards attached.
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld e, a
	call MovePlayAreaCardToDiscardPile

; if card was not played by Player, show detail screen
; and print corresponding text.
	call IsPlayerTurn
	jr c, .player_turn
	ldtx hl, PokemonWasReturnedFromArenaToHandText
	ldh a, [hTempPlayAreaLocation_ffa1]
	or a
	jr z, .display_list
	ldtx hl, PokemonWasReturnedFromBenchToHandText
.display_list
	ldh a, [hTempCardIndex_ff98]
	call DisplayCardDetailScreen

.player_turn
; if the Pokemon was in the Arena, clear status
	ldh a, [hTempPlayAreaLocation_ffa1]
	or a
	jr nz, .skip_clear_status
	call ClearAllStatusConditions
	ldh a, [hTempRetreatCostCards]
	ld d, a
	ld e, $00
	call SwapPlayAreaPokemon
.skip_clear_status
	call ShiftAllPokemonToFirstPlayAreaSlots
	ret

BillsTeleporterEffect:
	ldtx de, TrainerCardSuccessCheckText
	call TossCoin
	ret nc ; got tails

	; successful, remove Bill's Teleporter from hand
	ldh a, [hTempCardIndex_ff9f]
	call RemoveCardFromHand

	; draw 4 cards
	ld a, 4
	call DisplayDrawNCardsScreen
	ld c, 4
.loop_draw
	call DrawCardFromDeck
	jr c, .no_more_cards
	ldh [hTempCardIndex_ff98], a
	call AddCardToHand
	call IsPlayerTurn
	jr nc, .next
	push bc
	call DisplayPlayerDrawCardScreen
	pop bc
.next
	dec c
	jr nz, .loop_draw
.no_more_cards
	ret

DarknessVeilEffect:
	scf
	ret

DarkSong_Sleep50PercentEffect:
	ldtx de, SleepInflictionCheckText
	call TossCoin
	ldh [hTemp_ffa0], a
	ret nc ; tails
	call SleepEffect
	ret

DarkSong_BenchDamageEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; got tails

	call CheckNonTurnDuelistHasBench
	ret c ; no bench

	; deal damage to all non-dark Bench pkmn
	dec a
	ld c, a ; num bench pkmn
	ld b, PLAY_AREA_BENCH_1
	call SwapTurn
	ld a, DUELVARS_BENCH
	get_turn_duelist_var
.loop
	ld a, [hli]
	push hl
	push bc
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wLoadedCard1Dark]
	or a
	jr nz, .is_dark
	ld de, 10
	call ApplyDarkWaveDamageBoost
	call DealDamageToPlayAreaPokemon_RegularAnim
.is_dark
	pop bc
	pop hl
	inc b
	dec c
	jr nz, .loop
	call SwapTurn
	ret

Bother_Success50PercentEffect:
	ldtx de, BotherCheckText
	call TossCoin
	ldh [hTemp_ffa0], a
	ret

Bother_ReturnTrainerCardToDeckEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; got tails

	call SwapTurn
	call CreateHandCardList
	ldtx hl, NoCardsInOpponentsHandText
	jr c, .unsuccessful ; no hand cards
	call .FindTrainerCard
	ldtx hl, NoTrainerCardsInOppHandText
	jr c, .unsuccessful ; no Trainer cards

	; shuffle cards so that it picks a random Trainer card
	ld hl, wDuelTempList
	call CountCardsInDuelTempList
	call ShuffleCards
	call .FindTrainerCard
	push af
	call LoadCardDataToBuffer1_FromDeckIndex
	pop af

	; return this card to the deck
	call RemoveCardFromHand
	call ReturnCardToDeck

	; display card
	ldtx hl, PokemonWasReturnedToDeckText
	call _DisplayCardDetailScreen
	call ShuffleCardsInDeck
	call SwapTurn
	ret

.unsuccessful
	call SwapTurn
	call DrawWideTextBox_PrintText
	ret

; returns deck index of first Trainer card found in wDuelTempList
; if none found, return carry set
.FindTrainerCard:
	ld hl, wDuelTempList
.loop_find
	ld a, [hli]
	cp $ff
	scf
	ret z ; none found
	call GetCardIDFromDeckIndex
	call GetCardType
	cp TYPE_TRAINER
	jr nz, .loop_find
	; got Trainer card
	dec hl
	ld a, [hl]
	or a
	ret

PlayTricks_CheckBenchAndDamage:
	call CheckNonTurnDuelistHasBench
	ret c ; no bench
	call SwapTurn
	call CheckIfPlayAreaHasAnyDamage
	call SwapTurn
	ldtx hl, NoPokemonWithDamageCountersText
	ret c ; no damage counters in Play Area
	call CheckIfCanUsePkmnPowerThisTurn
	ret

PlayTricks_ShuffleDamageEffect:
	call SetUsedPkmnPowerThisTurnFlag

	call SwapTurn
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld [wCurGigashockItem], a ; num of pkmn in Play Area

	ld c, 30 ; number of iterations
.loop
	push bc
	; get random Play Area location
	ld a, [wCurGigashockItem]
	call Random
	ld [wTempPlayAreaLocation_cceb], a
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	; does it have enough HP to receive damage?
	cp 10 + 10
	jr c, .next_iteration ; not enough HP

	; has enough HP to receive damage
	; get another random Play Area location
	; (possibly the same as the first sampled pkmn)
	ld a, [wCurGigashockItem]
	call Random
	ld e, a

	; does it have any damage?
	call GetCardDamageAndMaxHP
	or a
	jr z, .next_iteration ; no damage

	; remove a counter from second sampled pkmn
	ld a, e
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	add 10
	ld [hl], a

	; add a counter from first sampled pkmn
	ld a, [wTempPlayAreaLocation_cceb]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	sub 10
	ld [hl], a

.next_iteration
	pop bc
	dec c
	jr nz, .loop

	xor a
	call DrawPlayAreaScreenToShowChanges
	call SwapTurn
	ret

PushAside_Success50PercentEffect:
	; assume it is unsuccessful
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ldtx de, AttackSuccessCheckText
	call TossCoin
	ldh [hTemp_ffa0], a
	ret c ; got tails
	; set it as unsuccessful
	call SetWasUnsuccessful
	ret

PushAside_ReturnToDeckEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; got tails

	call SwapTurn
	; pick random Play Area pkmn
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	call Random
	ldh [hTempPlayAreaLocation_ffa1], a
	ldh [hTempPlayAreaLocation_ff9d], a

	; play animation
	ld a, ATK_ANIM_PUSH_ASIDE
	call PlayAttackAnimationOverAttackingPokemon

	ldh a, [hTempPlayAreaLocation_ffa1]
	ld e, a
	call HandlePlayAreaCardNoDamageOrEffect
	call SwapTurn
	ret c ; unaffected

	ldh a, [hTempPlayAreaLocation_ffa1]
	ld e, a
	ld b, e
	ld a, e ; redundant load
	or CARD_LOCATION_PLAY_AREA
	ld c, a
	call SwapTurn
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop_return_to_deck
	ld a, [hl]
	cp c
	jr nz, .next_card
	ld a, l
	call ReturnCardToDeck
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_return_to_deck

	; clear this Play Area slot
	ld a, b
	add DUELVARS_ARENA_CARD
	ld l, a
	ld a, [hl]
	ld [hl], $ff

	call LoadCardDataToBuffer1_FromDeckIndex

	; set HP to zero
	ld a, b
	add DUELVARS_ARENA_CARD_HP
	ld l, a
	ld [hl], 0

	; clear attached Defenders
	ld a, b
	add DUELVARS_ARENA_CARD_ATTACHED_DEFENDER
	ld l, a
	ld [hl], 0

	; load its name and show text
	ld hl, wLoadedCard1Name
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call LoadTxRam2
	ldtx hl, PokemonAndAllAttachedCardsWereReturnedToDeckText
	call DrawWideTextBox_WaitForInput

	; finally, shuffle deck
	call ShuffleCardsInDeck
	call SwapTurn
	ret

Rebirth_UseCheck:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	call CheckIsIncapableOfUsingPkmnPower
	ret

Rebirth_DiscardAndAddStaryuEffect:
	call CreateDeckCardList
	jr c, .unsuccessful ; no deck cards

	ld hl, wDuelTempList
.loop_find_staryu
	ld a, [hli]
	ldh [hTempCardIndex_ff98], a
	cp $ff
	jr z, .unsuccessful ; no Staryu found in deck
	call GetCardIDFromDeckIndex
	cp16 STARYU
	jr z, .is_staryu
	cp16 STARYU_LV17
	jr nz, .loop_find_staryu

.is_staryu
	; discard Dark Starmie
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld e, a
	call MovePlayAreaCardToDiscardPile

	; increment Play Area pkmn
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	inc [hl]

	; add found Staryu card and add it to hand
	ldh a, [hTempCardIndex_ff98]
	call SearchCardInDeckAndAddToHand

	; replace card deck index
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	ld l, a

	; set its location
	ldh a, [hTempPlayAreaLocation_ff9d]
	or CARD_LOCATION_PLAY_AREA
	ld [hl], a

	; set it as Basic Pokémon
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_STAGE
	ld l, a
	ld [hl], BASIC
	call ResetDevolvedCardStatus

	; restore all its HP
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld e, a
	call GetCardDamageAndMaxHP
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	ld [hl], c
	ret

.unsuccessful
	call SetWasUnsuccessful
	call PrintFailedEffectText
	call WaitForWideTextBoxInput
	ret

SpinningShower_Success50PercentEffect:
	ldtx de, AttackSuccessCheckText
	call TossCoin
	ldh [hTemp_ffa0], a
	ret c ; heads
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ret

SpinningShower_AttackRandomPlayAreaCardsEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; got tails

	ld hl, wLoadedAttackCategory
	res RESIDUAL_F, [hl]
	call CheckNonTurnDuelistHasBench
	ld c, a ; num of Play Area cards
	ld b, a ; num of Play Area cards
	dec a
	jr z, .AttackPlayAreaCard ; no bench, attack Arena card

	; label each Play Area card (0, 1, 2, etc)
	ld hl, wPlayAreaList
	push hl
	xor a
.loop_store_index
	ld [hli], a
	inc a
	dec c
	jr nz, .loop_store_index
	pop hl

	; shuffles this list, gets first entry and attacks it
	ld a, b
	call ShuffleCards
	ld a, [hl]
	call .AttackPlayAreaCard

	; 50% chance to pick next card in shuffled list
	; to attack it as well
	call UpdateRNGSources
	and 1
	ret z ; no second attack
	ld a, [wPlayAreaList + 1]
;	fallthrough
.AttackPlayAreaCard:
	call SwapTurn
	ld [wTempPlayAreaLocation_cceb], a
	ld b, a
	ld de, 20
	call ApplyDarkWaveDamageBoostIfTargetIsBench
	call DealDamageToPlayAreaPokemon_RegularAnim
	call .DiscardRandomEnergy
	call SwapTurn
	ret

; this is used specifically with Mirror Move,
; the attack's target is forced to be Arena card
.DiscardRandomArenaCardEnergy:
	call SwapTurn
	xor a ; PLAY_AREA_ARENA
	ld [wTempPlayAreaLocation_cceb], a
	call .DiscardRandomEnergy
	call SwapTurn
	ret

.DiscardRandomEnergy:
	ld a, [wTempPlayAreaLocation_cceb]
	ld e, a
	call HandlePlayAreaCardNoDamageOrEffect
	ret c ; unaffected
	ld a, [wTempPlayAreaLocation_cceb]
	call CreateArenaOrBenchEnergyCardList
	ret c ; no energy attached

	; shuffle energy card list and discard first entry
	ld hl, wDuelTempList
	call ShuffleCards
	ld a, [wDuelTempList]
	call PutCardInDiscardPile

	ld a, [wTempPlayAreaLocation_cceb]
	or a
	ret nz ; was bench
	; if was Arena card, then set last turn effect
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	get_turn_duelist_var
	ld [hl], LAST_TURN_EFFECT_SPINNING_SHOWER
	ret

FlyHighEffect:
	ld a, SUBSTATUS1_NEXT_TURN_DOUBLE_DAMAGE
	call SetAttackDoubleOrTripleDamageNextTurn
	ret

DrillDive_CheckUse:
	ld a, SUBSTATUS1_USED_DRILL_DIVE
	call CheckIfHasSubstatusThatPreventsUsingAttack
	ret

DrillDive_CannotUseNextTurnEffect:
	ld a, SUBSTATUS1_USED_DRILL_DIVE
	call ApplySubstatus1ToAttackingCardAndSetCountdown
	ret

SurpriseThunderEffect:
	call CheckNonTurnDuelistHasBench
	ret c ; no Bench
	; deal between 0 and 20 damage to all bench Pokémon
	ld a, 2 + 1
	call Random
	call ATimes10
	ld e, a
	ld d, $00
	call SwapTurn
	call ApplyDarkWaveDamageBoost
	ld a, e
	call DealDamageToAllBenchedPokemon
	call SwapTurn
	ret

PerplexEffect:
	call SwapTurn
	ldtx de, PerplexCheckText
	call TossCoin
	call SwapTurn
	jr c, .unsuccessful
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	call GetNonTurnDuelistVariable
	set SUBSTATUS3_PERPLEX_F, [hl]
	ret
.unsuccessful
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ret

NineTails_AIEffect:
	ld a, (10 * 9) / 2
	lb de, 0, 90
	call SetExpectedAIDamage
	ret

NineTails_MultiplierEffect:
	ld hl, 10
	call LoadTxRam3
	ldtx de, DamageCheckXDamageTimesHeadsText
	ld a, 9
	call TossCoinATimes
	call ATimes10
	call SetDefiniteDamage
	ret

BoneHeadbuttEffect:
	call CheckNonTurnDuelistHasBench
	ret c ; no Bench
	call SwapTurn

	; choose random Bench Pokémon
	dec a
	call Random
	inc a
	ld b, a ; PLAY_AREA_BENCH_* location chosen

	; deal between 0 and 20 damage
	ld a, 2 + 1
	call Random
	call ATimes10
	ld e, a
	ld d, $00
	push bc
	call ApplyDarkWaveDamageBoost
	call DealDamageToPlayAreaPokemon_RegularAnim
	pop bc

	ld a, [wNoDamageOrEffect]
	cp NO_DAMAGE_OR_EFFECT_AURORA_VEIL
	jr z, .unaffected ; was unaffected due to Aurora Veil

	call CheckIfDefendingPokemonIsProtectedFromSwitch
	jr c, .unaffected

	; choose another random Bench Pokémon
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	dec a
	call Random
	inc a
	ld e, a
	call HandlePlayAreaCardNoDamageOrEffect
	jr c, .unaffected
	call SwapArenaWithBenchPokemon
	ld a, e
	ld [wForcedSwitchPlayAreaLocation], a
.unaffected
	xor a
	ld [wDuelDisplayedScreen], a
	call SwapTurn
	ret

DarkWaveEffect:
	scf
	ret

DarkAmplification_AIEffect:
	call GetNumberOfDarkPokemonInTurnDuelistsPlayArea
	ret c ; none found
	; add (num of Dark Pokémon) * (20 / 2) to damage
	call ATimes10
	call AddToDamage
	ret

DarkAmplification_20Damage50PercentPerDarkPokemonEffect:
	call GetNumberOfDarkPokemonInTurnDuelistsPlayArea
	ret c ; none found
	ld hl, 20
	call LoadTxRam3
	ldtx de, DamageCheckPlusXDamageForEachHeadsText
	; toss coin number of times equal to Dark Pokémon
	ld a, b
	call TossCoinATimes
	; add 20 damage for each heads
	add a
	call ATimes10
	call AddToDamage
	ret

; counts number of Dark Pokémon in turn-holder's Play Area
; if no Bench, or if no Dark Pokémon found, return carry
GetNumberOfDarkPokemonInTurnDuelistsPlayArea:
	ld b, 0
	call CheckIfTurnDuelistHasBench
	ret c ; no bench
	ld c, a
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
.loop_play_area
	ld a, [hli]
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wLoadedCard1Dark]
	or a
	jr z, .next
	inc b
.next
	dec c
	jr nz, .loop_play_area
	ld a, b ; num Dark Pokémon found
	or a
	ret nz
	; none found
	scf
	ret

VinePullEffect:
	scf
	ret

FuryStrikesEffect:
	ld hl, wLoadedAttackCategory
	res RESIDUAL_F, [hl]
	call ClearPlayAreaList

	call SwapTurn

	; sample a random Play Area Pokémon 3 times
	; and for each sample increment corresponding entry in wPlayAreaList
	ld c, 3
.loop_sample
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	call Random
	ld e, a
	ld d, $00
	ld hl, wPlayAreaList
	add hl, de
	inc [hl]
	dec c
	jr nz, .loop_sample

	ld hl, wPlayAreaList
	ld b, PLAY_AREA_ARENA
	ld c, MAX_PLAY_AREA_POKEMON
.loop_list
	ld a, [hli]
	push hl
	push bc
	or a
	jr z, .next_entry
	; do value times 10 damage
	call ATimes10
	ld e, a
	ld d, 0

	; if dealing damage to Bench, don't forget
	; to add in the Dark Wave damage boost
	ld a, b
	or a
	jr z, .arena
	push bc
	call ApplyDarkWaveDamageBoost
	pop bc

.arena
	call DealDamageToPlayAreaPokemon_RegularAnim

.next_entry
	pop bc
	pop hl
	inc b
	dec c
	jr nz, .loop_list
	call SwapTurn
	ret

HorridPollenEffect:
	call PoisonEffect

	; equal chance to inflict confusion, paralysis or sleep
	ld a, 3
	call Random
	dec a
	jr z, .confusion
	dec a
	jr z, .sleep
; paralysis
	call ParalysisEffect
	ret
.confusion
	call ConfusionEffect
	ret
.sleep
	call SleepEffect
	ret

Aeroblast_AIEffect:
	ld a, (20 * 2) / 2
	call AddToDamage
	ret

Aeroblast_DamageBoostEffect:
	ld hl, 20
	call LoadTxRam3
	ldtx de, DamageCheckPlusXDamageForEachHeadsText
	ld a, 2
	call TossCoinATimes
	add a
	call ATimes10
	call AddToDamage
	ret

; some attacks and trainer cards play a special animation
; in the middle of resolving their effects, this routine
; plays an animation given in register a then waits for it to finish
; input:
; - a = ATK_ANIM_* constant to play
PlaySpecialAttackAnimation:
	ld [wLoadedAttackAnimation], a
	call ResetAttackAnimationIsPlaying
	lb bc, PLAY_AREA_ARENA, 0
	ldh a, [hWhoseTurn]
	ld h, a
	call PlayAttackAnimation
	call WaitAttackAnimation
	ret

; input:
; - a = amount of HP to heal
HealPlayAreaPokemon:
	ld e, a
	ld d, 0

	; play healing animation in Play Area
	push de
	call ResetAttackAnimationIsPlaying
	ld a, ATK_ANIM_HEALING_WIND_PLAY_AREA
	ld [wLoadedAttackAnimation], a
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	ld c, $01
	ldh a, [hWhoseTurn]
	ld h, a
	call PlayAttackAnimation
	call WaitAttackAnimation
	pop hl

	; load amount to heal as text
	push hl
	call LoadTxRam3
	ld hl, NULL
	call LoadTxRam2

	; load Pokémon's name
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, 18
	call CopyCardNameAndLevel
	ld [hl], TX_END

	; display text
	ldtx hl, PokemonHealedDamageText
	call DrawWideTextBox_WaitForInput
	pop de

	; actually add amount to heal
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	add e
	ld [hl], a
	ret

ClefairyDollMindShockEffect:
	ld a, ATK_ANIM_PSYCHIC_HIT
	ld [wLoadedAttackAnimation], a
	ld hl, wDamage + 1
	set UNAFFECTED_BY_WEAKNESS_RESISTANCE_F, [hl]
	ret

MagnetMove_CheckUse:
	call Func_6808d
	call CheckIfCanUsePkmnPowerThisTurn
	ret c
	call CheckIfDeckIsEmpty
	ret c
	call CheckIfHasSpaceInBench
	ret

MagnetMove_PlayerSelectEffect:
	ldtx de, MagnetCheckText
	call Serial_TossCoin
	ldh [hTempPlayAreaLocation_ffa1], a
	jr c, .successful

; unsuccessful
	call SetWasUnsuccessful
	call PrintFailedEffectText
	call WaitForWideTextBoxInput
	or a
	ret

.successful
	call CreateDeckCardList
	ldtx hl, ChooseAMagnemiteFromDeckText
	ldtx bc, EffectTargetMagnemiteText
	ld de, DEX_MAGNEMITE
	ld a, CARDSEARCH_POKEDEX_NUMBER
	call LookForCardsInDeck_GR
	jr c, .got_selection
	ldtx hl, ChooseAMagnemiteText
	ldtx de, DuelistDeckText
	call SelectCardSearchTarget
.got_selection
	ldh [hPlayAreaEffectTarget], a
	or a
	ret

MagnetMove_AISelectEffect:
	ldtx de, MagnetCheckText
	call Serial_TossCoin
	ldh [hTempPlayAreaLocation_ffa1], a
	ret nc
	ld de, DEX_MAGNEMITE
	ld a, CARDSEARCH_POKEDEX_NUMBER
	call SetCardSearchFuncParams
	call CreateDeckCardList
	ld hl, wDuelTempList
.loop
	ld a, [hli]
	ldh [hPlayAreaEffectTarget], a
	cp $ff
	ret z
	call ExecuteCardSearchFunc
	jr nc, .loop
	ret

MagnetMove_AddToPlayAreaEffect:
	call SetUsedPkmnPowerThisTurnFlag
	ldh a, [hTempPlayAreaLocation_ffa1]
	or a
	ret z ; not successful
	ldh a, [hPlayAreaEffectTarget]
	cp $ff
	jr z, .finish
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call PutHandPokemonCardInPlayArea
	call IsPlayerTurn
	jr c, .finish
	; show card to player
	ldh a, [hPlayAreaEffectTarget]
	ldtx hl, PlacedOnBenchText
	call DisplayCardDetailScreen
.finish
	call ShuffleCardsInDeck
	ret

Superconductivity_AIEffect:
	ld a, 10
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret

Superconductivity_AISelectEffect:
	call AIFindTargetForPlayAreaAttack
	ldh [hTemp_ffa0], a
	ret

Superconductivity_PlayerSelectEffect:
	call HandlePlayerSelectOppPlayAreaPkmn
	ret

Superconductivity_DamageArenaEffect:
	ldh a, [hTemp_ffa0]
	or a
	jr nz, .bench
	call PreparePlayAreaAttackAgainstArena
	ret c
	ld a, 10
	call SetDefiniteDamageAndSetUnaffectedByWR
	ret
.bench
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ret

Superconductivity_DamageBenchEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; arena
	call SwapTurn
	ld b, a
	ld a, ATK_ANIM_SUPERCONDUCTIVITY_BENCH
	ld [wLoadedAttackAnimation], a
	ld de, 10
	call DealDamageToPlayAreaPokemon
	call SwapTurn
	ret

DryUp_CheckPlayAreaWaterEnergies:
	call Func_6808d

	; check all cards in play area
	; if non are Water/Rainbow energy, then return carry
	call SwapTurn
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop_cards
	ld a, [hl]
	and CARD_LOCATION_PLAY_AREA
	jr z, .next_card
	ld a, l
	call GetCardIDFromDeckIndex
	cp16 WATER_ENERGY
	jr z, .has_water_or_rainbow_energy
	cp16 RAINBOW_ENERGY
	jr z, .has_water_or_rainbow_energy
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_cards
	; none found
	call SwapTurn
	ldtx hl, NoWaterEnergyInOppPlayAreaText
	scf
	ret
.has_water_or_rainbow_energy
	call SwapTurn
	or a
	ret

DryUp_PlayerSelectPlayAreaPkmnEffect:
	ldtx hl, ChoosePokemonToRemoveWaterEnergyFromText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	call HasAlivePokemonInPlayArea
.loop_select
	call OpenPlayAreaScreenForSelection
	ldh [hTemp_ffa0], a
	jr c, .got_selection
	call GetNumberOfWaterEnergiesAttachedToPlayAreaCard
	or a
	jr z, .loop_select
.got_selection
	call SwapTurn
	; carry set if operation cancelled
	ret

DryUp_PlayerSelectEnergyEffect:
	jp HandleDryUpPlayerSelection

DryUp_AISelectPlayAreaPkmnEffect:
	jp AISelectTargetForDryUp

DryUp_AISelectEnergyEffect:
	jp AISelectEnergiesForDryUp

DryUp_DiscardFromArenaEffect:
	jp DryUpProcessArenaEffects

DryUp_DiscardFromBenchEffect:
	jp DiscardDryUpEnergies

ClearProfit_DeckCheck:
	call CheckIfDeckIsEmpty
	ret

ClearProfit_FlipCoinUntilTailsEffect:
	xor a ; num of heads
	ldh [hTemp_ffa0], a
.loop_coin_toss
	ldtx de, ClearProfitCheckText
	xor a
	call TossCoinATimes
	jr nc, .done ; tails
	; heads, increment tally
	ld hl, hTemp_ffa0
	inc [hl]
	jr .loop_coin_toss
.done
	ret

ClearProfit_DrawEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; no heads
	; a = num of cards to draw
	call DisplayDrawNCardsScreen
	ldh a, [hTemp_ffa0]
	ld c, a
.loop_draw
	call DrawCardFromDeck
	jr c, .no_more_cards
	ldh [hTempCardIndex_ff98], a
	call AddCardToHand
	call IsPlayerTurn
	jr nc, .next
	; show card to player
	push bc
	call DisplayPlayerDrawCardScreen
	pop bc
.next
	dec c
	jr nz, .loop_draw
.no_more_cards
	ret
