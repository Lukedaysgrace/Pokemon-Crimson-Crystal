; The opponent's face. This works as in the second game: it changes when they draw
; cards, when somebody is on their last prize, and when the duel is over. How much it
; shows depends on the duelist. It never uses the duel's random numbers.

; input:
; [hWhoseTurn] = who [wDuelFinished] is about
SetOpponentExpressionForResult:
	ld a, [wDuelFinished]
	cp TURN_PLAYER_WON
	jr z, .won
	cp TURN_PLAYER_LOST
	jr z, .lost
	ld a, EXPRESSION_NORMAL
	jr .got_expression
.won
	ldh a, [hWhoseTurn]
	cp OPPONENT_TURN
	jr .check_winner
.lost
	ldh a, [hWhoseTurn]
	cp PLAYER_TURN
.check_winner
	; z if the opponent won
	ld a, EXPRESSION_HAPPY
	jr z, .got_expression
	ld a, EXPRESSION_SAD
.got_expression
	ld [wOpponentExpression], a
	ret

; input:
; a = number of cards the turn duelist is drawing, 0 for none
UpdateOpponentExpression:
	ld c, a
	ld a, [wDuelFinished]
	or a
	ret nz ; see SetOpponentExpressionForResult
	ld a, [wDuelType]
	cp DUELTYPE_LINK
	jr z, .set_normal

	ld a, [wOpponentPortrait]
	cp NUM_PICS
	jr nc, .set_normal
	ld e, a
	ld d, 0
	ld hl, DuelistPersonalities
	add hl, de
	ld a, [hl]
	ld b, a
	cp PERSONALITY_EMOTIONLESS
	jr z, .set_normal

	ld a, c
	or a
	jp z, .not_drawing
; the player drawing cards changes nothing
	ldh a, [hWhoseTurn]
	cp PLAYER_TURN
	ret z
	dec c
	jp z, .drawing_one_card

; more than one card
	ld a, 10
	call .Random
	ld c, a
	ld a, b
	cp PERSONALITY_EMOTIONAL
	jr z, .emotional
	cp PERSONALITY_SERIOUS
	jr z, .serious
; 10% sad, 40% happy, 50% normal
	ld a, c
	or a
	jr z, .set_sad
	cp 5
	jr c, .set_happy
	jr .set_normal
.emotional
; 90% happy, 10% normal
	ld a, c
	or a
	jr nz, .set_happy
	jr .set_normal
.serious
; 10% happy, 90% normal
	ld a, c
	or a
	jr z, .set_happy
;	fallthrough

.set_normal
	ld a, EXPRESSION_NORMAL
	jr .set
.set_happy
	ld a, EXPRESSION_HAPPY
	jr .set
.set_sad
	ld a, EXPRESSION_SAD
.set
	ld [wOpponentExpression], a
	ret

; a = random number below a
.Random
	push hl
	ld h, a
	ldh a, [rDIV]
	ld l, a
	ld a, [wRNG1]
	xor l
	ld l, a
	call HtimesL
	ld a, h
	pop hl
	ret

.not_drawing
; c = the opponent's prizes, e = the player's
	ldh a, [hWhoseTurn]
	cp PLAYER_TURN
	jr z, .players_turn
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	call GetTurnDuelistVariable
	cp DECK_SIZE
	jr z, .set_sad ; no cards left
	call CountPrizes
	ld c, a
	call SwapTurn
	call CountPrizes
	ld e, a
	call SwapTurn
	jr .got_prizes
.players_turn
	call CountPrizes
	ld e, a
	call SwapTurn
	call CountPrizes
	ld c, a
	call SwapTurn
.got_prizes
; only when one of them is on the last prize
	ld a, c
	dec a
	jr z, .last_prize
	ld a, e
	dec a
	jr nz, .set_normal
.last_prize
	ld a, e
	add 6
	sub c ; 0 to 12
	ld c, a
	add a
	add c
	add b
	ld c, a
	ld b, 0
	ld hl, PrizeExpressions
	add hl, bc
	ld a, [hl]
	jr .set

; look at the card on top of the deck
; what it is may leave the expression as it was
.drawing_one_card
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	call GetTurnDuelistVariable
	cp DECK_SIZE
	jp nc, .set_sad
	add DUELVARS_DECK_CARDS
	ld l, a
	ld c, [hl] ; deck index
	ld a, c
	call GetCardIDFromDeckIndex

	ld hl, .GoodCards
.loop_good_cards
	ld a, [hli]
	cp e
	ld a, [hli]
	jr nz, .next_good_card
	cp d
	jp z, .pleased
.next_good_card
	ld a, [hl]
	inc hl
	or [hl]
	dec hl
	jr nz, .loop_good_cards

	ld a, e
	cp LOW(FULL_HEAL)
	jr nz, .not_full_heal
	ld a, d
	cp HIGH(FULL_HEAL)
	jr nz, .not_full_heal
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetTurnDuelistVariable
	or a
	ret z
	jp .pleased
.not_full_heal

	call GetCardType
	cp TYPE_ENERGY
	jr c, .pokemon
	cp TYPE_TRAINER
	jp nc, .other_trainer

; energy: good if none is in the hand and a Pokemon in play can use it
	push bc
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetTurnDuelistVariable
	ld b, d
	ld c, e
	ld l, DUELVARS_HAND
	inc a
	jr .next_in_hand
.loop_hand
	push af
	ld a, [hli]
	call GetCardIDFromDeckIndex
	ld a, e
	cp c
	jr nz, .different
	ld a, d
	cp b
	jr z, .in_hand
.different
	pop af
.next_in_hand
	dec a
	jr nz, .loop_hand
	pop bc

	ld a, [wTempCardID]
	ld d, a
	ld a, [wTempCardType]
	ld e, a
	push de
	ld l, DUELVARS_ARENA_CARD
.loop_play_area
	ld a, [hl]
	cp $ff
	jr z, .energy_useless ; nc
	inc l
	call GetCardIDFromDeckIndex
	call CardIDToByte
	ld [wTempCardID], a
	call GetCardType
	or TYPE_ENERGY
	ld [wTempCardType], a
	ld a, c
	farcall CheckIfEnergyIsUseful
	jr nc, .loop_play_area
.energy_useless
	pop de
	ld a, d
	ld [wTempCardID], a
	ld a, e
	ld [wTempCardType], a
	ret nc
	jp .pleased

.in_hand
	pop af
	pop bc
	ret

.pokemon
	ld a, c
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld c, a
	ld a, [wLoadedCard1Stage]
	or a
	jr nz, .evolution
; a basic one is good if there isn't another besides the active one
	ld a, c
	cp 2
	ret nc
	jp .pleased
.evolution
; good if what it evolves from is in play
	ld l, DUELVARS_ARENA_CARD
.loop_evolves_from
	ld a, [hli]
	call GetCardIDFromDeckIndex
	call GetCardName
	ld a, [wLoadedCard1PreEvoName]
	cp e
	jr nz, .next_evolves_from
	ld a, [wLoadedCard1PreEvoName + 1]
	cp d
	jp z, .pleased
.next_evolves_from
	dec c
	jr nz, .loop_evolves_from
	ret

; emotional: always happy, standard: 75%, serious: 10%
.pleased
	ld a, b
	cp PERSONALITY_EMOTIONAL
	jp z, .set_happy
	cp PERSONALITY_SERIOUS
	ld c, 2
	jr z, .got_chance
	ld c, 15
.got_chance
	ld a, 20
	call .Random
	cp c
	ret nc
	jp .set_happy

; emotional: 75% sad, standard: 25%, serious: 10%
.other_trainer
	ld a, b
	ld c, 15
	cp PERSONALITY_EMOTIONAL
	jr z, .got_sad_chance
	ld c, 2
	cp PERSONALITY_SERIOUS
	jr z, .got_sad_chance
	ld c, 5
.got_sad_chance
	ld a, 20
	call .Random
	cp c
	jp c, .set_sad
	jp .set_normal

.GoodCards
	dw PROFESSOR_OAK
	dw BILL
	dw BILLS_TELEPORTER
	dw ENERGY_SEARCH
	dw DOUBLE_COLORLESS_ENERGY
	dw POTION_ENERGY
	dw RAINBOW_ENERGY
	dw FULLHEAL_ENERGY
	dw 0

; rows: the player's prizes left minus the opponent's, from -6 to 6
PrizeExpressions:
	;  STANDARD           SERIOUS            EMOTIONAL
	db EXPRESSION_SAD,    EXPRESSION_SAD,    EXPRESSION_SAD    ; -6
	db EXPRESSION_SAD,    EXPRESSION_SAD,    EXPRESSION_SAD    ; -5
	db EXPRESSION_SAD,    EXPRESSION_SAD,    EXPRESSION_SAD    ; -4
	db EXPRESSION_SAD,    EXPRESSION_NORMAL, EXPRESSION_SAD    ; -3
	db EXPRESSION_NORMAL, EXPRESSION_NORMAL, EXPRESSION_SAD    ; -2
	db EXPRESSION_NORMAL, EXPRESSION_NORMAL, EXPRESSION_NORMAL ; -1
	db EXPRESSION_NORMAL, EXPRESSION_NORMAL, EXPRESSION_HAPPY  ; 0
	db EXPRESSION_HAPPY,  EXPRESSION_NORMAL, EXPRESSION_HAPPY  ; 1
	db EXPRESSION_HAPPY,  EXPRESSION_HAPPY,  EXPRESSION_HAPPY  ; 2
	db EXPRESSION_HAPPY,  EXPRESSION_HAPPY,  EXPRESSION_HAPPY  ; 3
	db EXPRESSION_HAPPY,  EXPRESSION_HAPPY,  EXPRESSION_HAPPY  ; 4
	db EXPRESSION_HAPPY,  EXPRESSION_HAPPY,  EXPRESSION_HAPPY  ; 5
	db EXPRESSION_HAPPY,  EXPRESSION_HAPPY,  EXPRESSION_HAPPY  ; 6

; those of the second game, where they go by deck
DuelistPersonalities:
	table_width 1
	db PERSONALITY_EMOTIONLESS ; INVALID_PIC
	db PERSONALITY_EMOTIONLESS ; PLAYER_PIC
	db PERSONALITY_SERIOUS     ; RONALD_PIC
	db PERSONALITY_EMOTIONLESS ; SAM_PIC
	db PERSONALITY_EMOTIONAL   ; IMAKUNI_PIC
	db PERSONALITY_EMOTIONAL   ; NIKKI_PIC
	db PERSONALITY_STANDARD    ; RICK_PIC
	db PERSONALITY_SERIOUS     ; KEN_PIC
	db PERSONALITY_SERIOUS     ; AMY_PIC
	db PERSONALITY_SERIOUS     ; ISAAC_PIC
	db PERSONALITY_STANDARD    ; MITCH_PIC
	db PERSONALITY_STANDARD    ; GENE_PIC
	db PERSONALITY_SERIOUS     ; MURRAY_PIC
	db PERSONALITY_EMOTIONAL   ; COURTNEY_PIC
	db PERSONALITY_STANDARD    ; STEVE_PIC
	db PERSONALITY_SERIOUS     ; JACK_PIC
	db PERSONALITY_STANDARD    ; ROD_PIC
	db PERSONALITY_STANDARD    ; JOSEPH_PIC
	db PERSONALITY_SERIOUS     ; DAVID_PIC
	db PERSONALITY_SERIOUS     ; ERIK_PIC
	db PERSONALITY_STANDARD    ; JOHN_PIC
	db PERSONALITY_EMOTIONAL   ; ADAM_PIC
	db PERSONALITY_EMOTIONAL   ; JONATHAN_PIC
	db PERSONALITY_EMOTIONAL   ; JOSHUA_PIC
	db PERSONALITY_STANDARD    ; NICHOLAS_PIC
	db PERSONALITY_EMOTIONLESS ; BRANDON_PIC
	db PERSONALITY_EMOTIONAL   ; MATTHEW_PIC
	db PERSONALITY_SERIOUS     ; RYAN_PIC
	db PERSONALITY_STANDARD    ; ANDREW_PIC
	db PERSONALITY_STANDARD    ; CHRIS_PIC
	db PERSONALITY_EMOTIONAL   ; MICHAEL_PIC
	db PERSONALITY_SERIOUS     ; DANIEL_PIC
	db PERSONALITY_STANDARD    ; ROBERT_PIC
	db PERSONALITY_EMOTIONAL   ; BRITTANY_PIC
	db PERSONALITY_STANDARD    ; KRISTIN_PIC
	db PERSONALITY_SERIOUS     ; HEATHER_PIC
	db PERSONALITY_EMOTIONAL   ; SARA_PIC
	db PERSONALITY_EMOTIONAL   ; AMANDA_PIC
	db PERSONALITY_STANDARD    ; JENNIFER_PIC
	db PERSONALITY_STANDARD    ; JESSICA_PIC
	db PERSONALITY_STANDARD    ; STEPHANIE_PIC
	db PERSONALITY_EMOTIONAL   ; AARON_PIC
	db PERSONALITY_EMOTIONLESS ; LINK_OPP_PIC
	db PERSONALITY_EMOTIONAL   ; ROCKET_M_PIC
	db PERSONALITY_STANDARD    ; ROCKET_F_PIC
	assert_table_length NUM_PICS
