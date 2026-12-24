; What the player can do besides dueling. In the original these were reached from
; the pause menu, a PC, deck machines and scripts in the overworld.

SECTION "Modes", ROMX

TCGMode_Decks::
	ld a, MUSIC_PAUSE_MENU
	call SetUpMenuMode
	farcall DeckSelectionMenu
	xor a
	ret

TCGMode_Album::
	ld a, MUSIC_PC_MAIN_MENU
	call SetUpMenuMode
	farcall CardAlbum
	xor a
	ret

TCGMode_Glossary::
	ld a, MUSIC_PC_MAIN_MENU
	call SetUpMenuMode
	call Set_OBJ_8x8
	farcall _PCMenu_Glossary
	xor a
	ret

TCGMode_Settings::
	ld a, MUSIC_PAUSE_MENU
	call SetUpMenuMode
	call Set_OBJ_8x8
	farcall _PauseMenu_Config
	xor a
	ret

TCGMode_DeckMachine::
	ld a, MUSIC_DECK_MACHINE
	call SetUpMenuMode
	call EnableLCD
	ld a, [wTCGRewards]
	ld [wCurAutoDeckMachine], a
	farcall HandleAutoDeckMenu
	xor a
	ret

; a = song
SetUpMenuMode:
	call PlaySong
	xor a
	ldh [hSCX], a
	ldh [hSCY], a
	call Set_OBJ_8x16
	farcall SetDefaultPalettes
	ret

TCGMode_Boosters::
	call Set_OBJ_8x8
	farcall SetDefaultPalettes
	ld hl, wTCGRewards
	ld c, TCG_MAX_REWARDS
	xor a
	ld [wAnotherBoosterPack], a
.loop
	ld a, [hli]
	cp $ff
	jr z, .done
	push hl
	push bc
	farcall GiveBoosterPack
	ld a, TRUE
	ld [wAnotherBoosterPack], a
	pop bc
	pop hl
	dec c
	jr nz, .loop
.done
	xor a
	ret

; the same with cards of the second game: the rewards are their IDs - FIRST_NEW_CARD
TCGMode_NewCards::
	ld d, HIGH(FIRST_NEW_CARD)
	jr ShowCardRewards

TCGMode_Cards::
	ld d, 0
;	fallthrough

ShowCardRewards:
	push de
	call Set_OBJ_8x8
	farcall SetDefaultPalettes
	pop de
	ld hl, wTCGRewards
	ld c, TCG_MAX_REWARDS
.loop
	ld a, [hli]
	cp $ff
	jr z, .done
	push hl
	push bc
	ld e, a
	push de
	call AddCardToCollection
	call DisableLCD
	farcall InitMenuScreen
	pop de
	push de
	farcall _ShowPromotionalCardScreen
	pop de
	push de
	call ZeroObjectPositions
	pop de
	ld a, TRUE
	ld [wVBlankOAMCopyToggle], a
	pop bc
	pop hl
	dec c
	jr nz, .loop
.done
	xor a
	ret

; Give the player an empty collection, starter deck [wTCGRewards] (0 = Charmander,
; 1 = Squirtle, 2 = Bulbasaur) in the first deck slot, and the cards that come with it.
; Nothing is shown.
TCGMode_StarterDeck::
	call EnableSRAM
	ld hl, sCardBlock
	ld bc, sCrimsonProgress - sCardBlock
.clear
	xor a
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .clear
	ld hl, sCardCollection
	ld bc, CARD_COLLECTION_SIZE
.no_cards
	ld a, CARD_NOT_OWNED
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .no_cards
	ld a, 1
	ld [sUnnamedDeckCounter], a
	ld a, TEXT_SPEED_3
	ld [sTextSpeed], a
	call DisableSRAM
	ld a, [wTCGRewards]
	farcall _AddStarterDeck
	call EnableSRAM
	ld a, TRUE
	ld [sCollectionStarted], a
	call DisableSRAM
	xor a
	ret

; from the overworld code

; converts a D-pad byte (one of the high four bits) to a NORTH/EAST/SOUTH/WEST
GetDirectionFromDPad::
	push hl
	ld hl, KeypadDirectionMap
	or a
	jr z, .get_direction
.loop
	rlca
	jr c, .get_direction
	inc hl
	jr .loop
.get_direction
	ld a, [hl]
	pop hl
	ret

KeypadDirectionMap:
	db SOUTH, NORTH, WEST, EAST

WhiteOutDMGPals::
	xor a
	call SetBGP
	xor a
	call SetOBP0
	xor a
	call SetOBP1
	ret
