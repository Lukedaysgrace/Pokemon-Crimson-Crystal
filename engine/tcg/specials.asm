; What scripts can ask of the card game. All but CheckCardCollection fade the screen
; out and in, so opentext or refreshscreen has to come before them, as for any
; other game.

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
; Open the booster packs won from an opponent. [wScriptVar] = a TCG_*_DECK.
	call StartCardGame
	ld a, [wScriptVar]
	add a
	ld e, a
	ld d, 0
	ld hl, CardBoosterRewards
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	cp -1
	ret z
	lb de, -1, -1
	ld c, TCG_MODE_BOOSTERS
	jr RunTCGWithRewards

CardBooster::
; Open one booster pack. [wScriptVar] = a TCG_BOOSTER_*.
	call StartCardGame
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
; a = what to put in wTCGPlayerDeck: the player's own deck if there is one, and
; otherwise one to borrow. Preserves bc.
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
	jr z, .borrow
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
