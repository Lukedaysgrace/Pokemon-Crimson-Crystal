; Specials for the card game. All but CheckCardCollection fade the screen, so
; use opentext or refreshscreen first.

CardDuel::
; [wScriptVar] = the opponent, a TCG_*_DECK (constants/tcg_constants.asm).
; Returns [wScriptVar] = TRUE if the player won, or FALSE.
	call StartCardGame
	ld a, [wScriptVar]
	ld b, a
	ld c, TCG_MODE_DUEL
	ld de, NoCardRewards
	call RunTCG
	and a ; 0 is a win over there
	jr nz, .lost
	call RecordCardWin
	ld a, TRUE
	jr .got_result
.lost
	xor a
.got_result
	ld [wScriptVar], a
	ret

CardGameScreen::
; [wScriptVar] = TCG_MODE_DECKS, _ALBUM, _GLOSSARY or _SETTINGS.
	call StartCardGame
	ld a, [wScriptVar]
	ld c, a
	ld de, NoCardRewards
	jp RunTCG

CardBoosters::
; [wScriptVar] = TCG_*_DECK of the opponent. Open the packs won, and get the
; card that goes with them if it is new.
	call StartCardGame
	ld a, [wScriptVar]
	ld e, a
	ld d, 0
	ld hl, CardBoosterRewards
rept 4
	add hl, de
endr
	ld a, [hli]
	cp -1
	ret z
	ld c, a
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld e, a
	ld d, -1
	ld a, [hl] ; the card
	push af
	ld h, b
	ld l, c
	ld c, TCG_MODE_BOOSTERS
	call RunTCGWithRewards
	pop af
	cp -1
	ret z
	ld [wScriptVar], a
	call CheckNewCardEverOwned
	ret nz
	; fallthrough

RunTCGNewCard:
	ld c, TCG_MODE_NEW_CARDS
	jr RunTCGWithReward

ReceiveCupPrize::
; Receive the card for the Challenge Cup being won.
	call StartCardGame
	call GetCupPrize
	jr c, RunTCGNewCard
	ld c, TCG_MODE_CARDS
	jr RunTCGWithReward

CardBooster::
; Open one booster pack. [wScriptVar] = a TCG_BOOSTER_*.
	call StartCardGame
	ld c, TCG_MODE_BOOSTERS
	jr RunTCGWithReward

OpenBoughtBooster::
; The same for the card counters, which have faded out already and come back by
; themselves.
	ld c, TCG_MODE_BOOSTERS
	jr RunTCGWithReward

ReceiveCard::
; Receive one card. [wScriptVar] = its ID.
	call StartCardGame
	ld c, TCG_MODE_CARDS
	jr RunTCGWithReward

CardStarterDeck::
; Throw away any collection there is and start one. [wScriptVar] = TCG_STARTER_*.
	call StartCardGame
	ld c, TCG_MODE_STARTER_DECK
	jr RunTCGWithReward

CardDeckMachine::
; [wScriptVar] = TCG_*_MACHINE
	call StartCardGame
	ld c, TCG_MODE_DECK_MACHINE
	; fallthrough

RunTCGWithReward:
	ld a, [wScriptVar]
	ld l, a
	ld h, -1
	lb de, -1, -1
	; fallthrough

RunTCGWithRewards:
; Run mode c with the four rewards l, h, e, d.
	push de
	push hl
	ld hl, sp+0
	ld d, h
	ld e, l
	call RunTCG
	pop hl
	pop de
	ret

StartCardGame:
; Fade out, run the rest of the caller, and fade the map back in.
	call FadeToMenu
	pop hl
	call _hl_
	jp ExitAllMenus

NoCardRewards:
	db -1, -1, -1, -1
	assert @ - NoCardRewards == TCG_MAX_REWARDS

CheckCardCollection::
; Returns [wScriptVar] = TRUE if the player has a card collection.
	call .Check
	ld [wScriptVar], a
	ret

.Check:
	ld a, BANK(sCardBlock)
	call GetSRAMBank
	ld a, [TCG_sCollectionStarted]
	dec a
	ld a, TRUE
	jr z, .got_it
	xor a
.got_it
	jp CloseSRAM

GetCardDuelDeck:
; a = wTCGPlayerDeck: the player's own deck, or a borrowed one. Preserves bc.
	push bc
	call CheckCardCollection.Check
	and a
	jr z, .borrow
	ld a, BANK(sCardBlock)
	call GetSRAMBank
	ld a, [TCG_sCurrentlySelectedDeck]
	cp TCG_NUM_DECKS
	jr nc, .borrow
	ld hl, TCG_sDeck1Cards
	ld bc, TCG_sDeck2Cards - TCG_sDeck1Cards
	call AddNTimes
	ld a, [hl]
	and a
	jr nz, .own
	; the first of the second game's cards is $100: see if the high bit is set
	ld bc, TCG_DECK_SIZE
	add hl, bc
	bit 0, [hl]
	jr z, .borrow
.own
	ld b, TCG_PLAYERS_OWN_DECK
	jr .done

.borrow
	ld b, TCG_LOAN_DECK
.done
	call CloseSRAM
	ld a, b
	pop bc
	ret

INCLUDE "data/tcg/rewards.asm"
