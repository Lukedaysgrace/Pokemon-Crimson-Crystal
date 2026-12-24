; adds the chosen starter deck to the player's first deck configuration
; and also adds to the collection its corresponding extra cards
; input:
; - a = starter deck chosen
;   $0 = Charmander
;   $1 = Squirtle
;   $2 = Bulbasaur
_AddStarterDeck:
	add a
	ld e, a
	ld d, 0
	ld hl, .StarterCardIDs
	add hl, de
	ld a, PLAYER_TURN
	ldh [hWhoseTurn], a
	ld a, [hli] ; main deck
	add 2
	push hl
	ld hl, sDeck1
	call CopyDeckNameAndCards
	pop hl
	call SwapTurn
	ld a, [hli] ; extra deck
	add 2
	call LoadDeck
	call SwapTurn

; wPlayerDeck = main starter deck
; wOpponentDeck = extra cards
	call EnableSRAM
	ld hl, wPlayerDeck
	ld c, DECK_SIZE
.loop_main_cards
	call .GetCollectionEntry
	res CARD_NOT_OWNED_F, [hl]
	pop hl
	dec c
	jr nz, .loop_main_cards

	ld hl, wOpponentDeck
	ld c, 30 ; number of extra cards
.loop_extra_cards
	call .GetCollectionEntry
	res CARD_NOT_OWNED_F, [hl]
	inc [hl]
	pop hl
	dec c
	jr nz, .loop_extra_cards
	call DisableSRAM
	ret

; push hl past the card ID it points to, and return in hl its place in the collection
.GetCollectionEntry
	pop de ; return address
	ld a, [hli]
	push af
	ld a, [hli]
	ld b, a
	pop af
	push hl
	push de
	ld de, sCardCollection
	add e
	ld l, a
	ld a, b
	adc d
	ld h, a
	ret

.StarterCardIDs
	; main deck, extra cards
	db CHARMANDER_AND_FRIENDS_DECK_ID, CHARMANDER_EXTRA_DECK_ID
	db SQUIRTLE_AND_FRIENDS_DECK_ID,   SQUIRTLE_EXTRA_DECK_ID
	db BULBASAUR_AND_FRIENDS_DECK_ID,  BULBASAUR_EXTRA_DECK_ID

; input:
;    a = Deck ID
;    hl = destination to copy
CopyDeckNameAndCards:
	push de
	push bc
	push hl
	call LoadDeck
	jr c, .done
	call .CopyDeckName
	pop hl
	call EnableSRAM
	push hl
	ld de, wDefaultText
.loop_write_name
	ld a, [de]
	inc de
	ld [hli], a
	or a
	jr nz, .loop_write_name
	pop hl

	push hl
	ld de, DECK_NAME_SIZE
	add hl, de
	ld d, h
	ld e, l
	ld hl, wPlayerDeck
	call CopyDeckToSRAM
	or a
.done
	pop hl
	pop bc
	pop de
	ret

.CopyDeckName
	ld hl, wDeckName
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wDefaultText
	call CopyText
	ret
