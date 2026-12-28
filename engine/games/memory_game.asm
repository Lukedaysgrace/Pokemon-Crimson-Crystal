DEF MEMORY_GAME_COLUMNS EQU 9
DEF MEMORY_GAME_ROWS EQU 5
DEF MEMORY_GAME_NUM_CARDS EQU MEMORY_GAME_COLUMNS * MEMORY_GAME_ROWS
DEF MEMORY_GAME_NUM_PAIRS EQU MEMORY_GAME_NUM_CARDS / 2
DEF MEMORY_GAME_CARD_X EQU 1
DEF MEMORY_GAME_CARD_Y EQU 2
DEF MEMORY_GAME_TRIES EQU 5
DEF MEMORY_GAME_ENTRY_COINS EQU 3
DEF MEMORY_GAME_MATCH_COINS EQU 3
DEF MEMORY_GAME_REMOVED EQU $ff

_MemoryGame:
	ld a, [wOptions]
	push af
	ld hl, wOptions
	set NO_TEXT_SCROLL, [hl]
	ldh a, [hOAMUpdate]
	push af
	xor a
	ldh [hOAMUpdate], a
	ld [wMemoryGameTries], a
	call MemoryGame_LoadGraphics
	ld hl, MemoryGameEntryText

.OfferRound:
	push hl
	call MemoryGame_UpdateStatus
	pop hl
	call MemoryGame_PrintText
	call YesNoBox
	jp c, .Quit
	ld a, MEMORY_GAME_ENTRY_COINS
	call MemoryGame_LoadCoinAmount
	farcall CheckCoins
	jr nc, .Pay
	ld hl, MemoryGameNotEnoughText
	call MemoryGame_PrintText
	jr .Quit

.Pay:
	farcall TakeCoins
	call MemoryGame_Deal
	call MemoryGame_UpdateStatus
	ld de, SFX_SLOT_MACHINE_START
	call PlaySFX

.PickPair:
	ld a, MEMORY_GAME_REMOVED
	ld [wMemoryGameFirstCard], a
	ld hl, MemoryGameFirstCardText
	call MemoryGame_SelectCard
	jr c, .Quit
	ld [wMemoryGameFirstCard], a
	call MemoryGame_TurnCard
	ld hl, MemoryGameSecondCardText
	call MemoryGame_SelectCard
	jr c, .Quit
	ld [wMemoryGameSecondCard], a
	call MemoryGame_TurnCard
	call ClearSprites
	call MemoryGame_CheckMatch
	ld a, [wMemoryGamePairs]
	cp MEMORY_GAME_NUM_PAIRS
	ld hl, MemoryGameClearedText
	jr z, .RoundOver
	ld a, [wMemoryGameTries]
	and a
	jr nz, .PickPair
	ld hl, MemoryGameGameOverText

.RoundOver:
	push hl
	call MemoryGame_RevealBoard
	pop hl
	call MemoryGame_PrintText
	call WaitPressAorB_BlinkCursor
	ld hl, MemoryGamePlayAgainText
	jp .OfferRound

.Quit:
	call ClearSprites
	ld de, SFX_QUIT_SLOTS
	call PlaySFX
	call WaitSFX
	call ClearBGPalettes
	pop af
	ldh [hOAMUpdate], a
	pop af
	ld [wOptions], a
	ret

MemoryGame_LoadGraphics:
	call ClearSprites
	call DisableLCD
	ld b, SCGB_DIPLOMA
	call GetSGBLayout
	call LoadStandardFont
	call LoadFontsExtra
	ld hl, MemoryGameCardGFX
	ld de, vTiles2 tile $00
	call Decompress
	ld hl, MemoryGameCursorGFX
	ld de, vTiles0 tile $00
	ld bc, 1 tiles
	call CopyBytes
	call ClearScreen
	xor a
	ldh [hSCX], a
	ldh [hSCY], a
	ldh [rSCX], a
	ldh [rSCY], a
	ld a, SCREEN_HEIGHT_PX
	ldh [hWY], a
	ldh [rWY], a
	call EnableLCD
	call WaitBGMap2
	ld a, %11100100
	call DmgToCgbBGPals
	ld a, %11100000
	jp DmgToCgbObjPal0

MemoryGame_Deal:
	ld hl, MemoryGameDeck
	ld de, wMemoryGameCards
	ld bc, MEMORY_GAME_NUM_CARDS
	call CopyBytes

	; Fisher-Yates. Pick from the remaining cards for each slot, from last to first.
	ld hl, wMemoryGameCardsEnd - 1
	ld b, MEMORY_GAME_NUM_CARDS
.Shuffle:
	ld a, b
	call RandomRange
	ld e, a
	ld d, 0
	ld c, [hl]
	push hl
	ld hl, wMemoryGameCards
	add hl, de
	ld a, [hl]
	ld [hl], c
	pop hl
	ld [hld], a
	dec b
	jr nz, .Shuffle

	xor a
	ld [wMemoryGamePairs], a
	ld [wMemoryGameCursor], a
	ld a, MEMORY_GAME_TRIES
	ld [wMemoryGameTries], a
	ld b, 0
.DrawBacks:
	push bc
	ld a, b
	ld c, 0
	call MemoryGame_PlaceCard
	pop bc
	inc b
	ld a, b
	cp MEMORY_GAME_NUM_CARDS
	jr c, .DrawBacks
	ret

MemoryGame_SelectCard:
; Show the requested prompt. Return the selected position in a, or carry for B.
	call MemoryGame_PrintText
	call MemoryGame_DrawCursor
.WaitInput:
	call DelayFrame
	call JoyTextDelay
	ldh a, [hJoyPressed]
	bit B_BUTTON_F, a
	jr nz, .Cancel
	bit A_BUTTON_F, a
	jr nz, .Choose
	ldh a, [hJoyLast]
	and D_PAD
	jr z, .WaitInput
	ld e, a
	ld a, [wMemoryGameCursor]
	ld d, a
	ld c, MEMORY_GAME_COLUMNS
	call SimpleDivide
	bit D_LEFT_F, e
	jr nz, .Left
	bit D_RIGHT_F, e
	jr nz, .Right
	bit D_UP_F, e
	jr nz, .Up
	ld a, d
	cp MEMORY_GAME_NUM_CARDS - MEMORY_GAME_COLUMNS
	jr nc, .WaitInput
	add MEMORY_GAME_COLUMNS
	jr .Move
.Left:
	and a
	jr z, .WaitInput
	ld a, d
	dec a
	jr .Move
.Right:
	cp MEMORY_GAME_COLUMNS - 1
	jr z, .WaitInput
	ld a, d
	inc a
	jr .Move
.Up:
	ld a, d
	cp MEMORY_GAME_COLUMNS
	jr c, .WaitInput
	sub MEMORY_GAME_COLUMNS
.Move:
	ld [wMemoryGameCursor], a
	call MemoryGame_DrawCursor
	jr .WaitInput
.Choose:
	ld a, [wMemoryGameCursor]
	ld hl, wMemoryGameFirstCard
	cp [hl]
	jr z, .WaitInput
	call MemoryGame_CardAddress
	ld a, [hl]
	cp MEMORY_GAME_REMOVED
	jr z, .WaitInput
	ld a, [wMemoryGameCursor]
	and a
	ret
.Cancel:
	scf
	ret

MemoryGame_DrawCursor:
	ld a, [wMemoryGameCursor]
	ld c, MEMORY_GAME_COLUMNS
	call SimpleDivide
	swap a
	add MEMORY_GAME_CARD_X * TILE_WIDTH + 8
	ld e, a
	ld a, b
	swap a
	add MEMORY_GAME_CARD_Y * TILE_WIDTH + 16
	ld d, a
	ld hl, wVirtualOAM
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	xor a
	ld [hli], a
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, e
	add TILE_WIDTH
	ld [hli], a
	xor a
	ld [hli], a
	ld a, X_FLIP
	ld [hli], a
	ld a, d
	add TILE_WIDTH
	ld [hli], a
	ld a, e
	ld [hli], a
	xor a
	ld [hli], a
	ld a, Y_FLIP
	ld [hli], a
	ld a, d
	add TILE_WIDTH
	ld [hli], a
	ld a, e
	add TILE_WIDTH
	ld [hli], a
	xor a
	ld [hli], a
	ld [hl], X_FLIP | Y_FLIP
	ret

MemoryGame_TurnCard:
	push af
	call MemoryGame_CardAddress
	ld c, [hl]
	pop af
	call MemoryGame_PlaceCard
	ld de, SFX_STOP_SLOT
	jp PlaySFX

MemoryGame_CheckMatch:
	ld a, [wMemoryGameFirstCard]
	call MemoryGame_CardAddress
	ld c, [hl]
	ld a, [wMemoryGameSecondCard]
	call MemoryGame_CardAddress
	ld a, [hl]
	cp c
	jr nz, .Miss

	ld hl, wMemoryGamePairs
	inc [hl]
	ld a, MEMORY_GAME_MATCH_COINS
	call MemoryGame_LoadCoinAmount
	farcall GiveCoins
	call MemoryGame_UpdateStatus
	ld de, SFX_3RD_PLACE
	call PlaySFX
	ld hl, MemoryGameMatchText
	call MemoryGame_PrintText
	call WaitPressAorB_BlinkCursor
	ld a, [wMemoryGameFirstCard]
	call .RemoveCard
	ld a, [wMemoryGameSecondCard]
.RemoveCard:
	push af
	call MemoryGame_CardAddress
	ld [hl], MEMORY_GAME_REMOVED
	pop af
	ld c, MEMORY_GAME_REMOVED
	jp MemoryGame_PlaceCard

.Miss:
	ld hl, wMemoryGameTries
	dec [hl]
	call MemoryGame_UpdateStatus
	ld de, SFX_WRONG
	call PlaySFX
	ld hl, MemoryGameMissText
	call MemoryGame_PrintText
	call WaitPressAorB_BlinkCursor
	ld a, [wMemoryGameFirstCard]
	ld c, 0
	call MemoryGame_PlaceCard
	ld a, [wMemoryGameSecondCard]
	ld c, 0
	jp MemoryGame_PlaceCard

MemoryGame_RevealBoard:
	ld b, 0
.Loop:
	push bc
	ld a, b
	call MemoryGame_CardAddress
	ld c, [hl]
	ld a, b
	call MemoryGame_PlaceCard
	pop bc
	inc b
	ld a, b
	cp MEMORY_GAME_NUM_CARDS
	jr c, .Loop
	ret

MemoryGame_CardAddress:
	ld e, a
	ld d, 0
	ld hl, wMemoryGameCards
	add hl, de
	ret

MemoryGame_PlaceCard:
; a = position, c = card type (0 for a card back, $ff for an empty space).
	push bc
	ld c, MEMORY_GAME_COLUMNS
	call SimpleDivide
	add a
	ld e, a
	ld d, 0
	hlcoord MEMORY_GAME_CARD_X, MEMORY_GAME_CARD_Y
	add hl, de
	ld a, b
	ld bc, 2 * SCREEN_WIDTH
	call AddNTimes
	pop bc
	ld a, c
	cp MEMORY_GAME_REMOVED
	jr z, .Blank
	add a
	add a
	add 4 ; each card is four consecutive tiles
	ld [hli], a
	inc a
	ld [hld], a
	inc a
	ld bc, SCREEN_WIDTH
	add hl, bc
	ld [hli], a
	inc a
	ld [hl], a
	ret
.Blank:
	lb bc, 2, 2
	jp ClearBox

MemoryGame_UpdateStatus:
	hlcoord 0, 0
	ld de, .CoinLabel
	call PlaceString
	hlcoord 5, 0
	ld de, wCoins
	lb bc, PRINTNUM_LEADINGZEROS | 2, 4
	call PrintNum
	hlcoord 12, 0
	ld de, .TriesLabel
	call PlaceString
	hlcoord 18, 0
	ld a, [wMemoryGameTries]
	add '0'
	ld [hl], a
	ret
.CoinLabel:
	db "COIN@"
.TriesLabel:
	db "TRIES@"

MemoryGame_PrintText:
	push hl
	call SpeechTextbox
	pop hl
	jp BuenaPrintText

MemoryGame_LoadCoinAmount:
; The coin routines read a big-endian amount from RAM across the bank switch.
	ldh [hMoneyTemp + 1], a
	xor a
	ldh [hMoneyTemp], a
	ld bc, hMoneyTemp
	ret

MemoryGameEntryText:
	text "Play MEMORY for"
	line "three coins?"
	done

MemoryGameNotEnoughText:
	text_far UnknownText_0x1c57ab ; Not enough coins…
	text_end

MemoryGameFirstCardText:
	text "Choose first card."
	line "B to quit."
	done

MemoryGameSecondCardText:
	text "Choose next card."
	line "B to quit."
	done

MemoryGameMatchText:
	text "A match!"
	done

MemoryGameMissText:
	text "No match…"
	done

MemoryGameGameOverText:
	text "Out of tries!"
	done

MemoryGameClearedText:
	text "All pairs found!"
	done

MemoryGamePlayAgainText:
	text "Play again for"
	line "three coins?"
	done

MemoryGameDeck:
	; The last symbol is a singleton. The other cards form 22 pairs.
	ds 8, 1
	ds 2, 2
	ds 6, 3
	ds 6, 4
	ds 8, 5
	ds 8, 6
	ds 6, 7
	db 8
	assert @ - MemoryGameDeck == MEMORY_GAME_NUM_CARDS
	assert wMemoryGameCardsEnd - wMemoryGameCards == MEMORY_GAME_NUM_CARDS

MemoryGameCardGFX:
	INCBIN "gfx/dummy_game/dummy_game.2bpp.lz"

MemoryGameCursorGFX:
	; One corner, flipped for the other three corners of the selected card.
	db %11111000, %11111000
	db %10000000, %11110000
	db %10000000, %11000000
	db %10000000, %11000000
	db %10000000, %10000000
	db %00000000, %00000000
	db %00000000, %00000000
	db %00000000, %00000000
