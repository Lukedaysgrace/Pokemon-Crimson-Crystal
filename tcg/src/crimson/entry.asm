; Everything enters TCG code here. See engine/tcg/swap.asm in the main game for
; the other side of this: by the time it calls EnterTCG it has put its own
; memory away, cleared C000-DFFF and TCG's part of HRAM, copied the kernel to
; RAM, pointed its interrupt vectors at it and filled in the parameters below.
; Interrupts are off, the machine is in double speed, sp is at the top of TCG's
; stack, and this bank is mapped.

SECTION "Common", ROMX

; marks the bank that BANK("Common") refers to; the block itself is in every bank
CommonStart::

SECTION "Entry", ROMX

EnterTCG::
	xor a
	call BankswitchSRAM
	call DisableSRAM
	call BankswitchVRAM0
	call DisableLCD
	ld a, CONSOLE_CGB
	ld [wConsole], a
	ld a, $20
	ld [wTileMapFill], a
	call SetupVRAM
	call SetupRegisters
	call SetupPalettes
	call SetupSound
	call SetupTimer
	call CopyDMAFunction
	xor a
	ldh [rIF], a
	call EnableInt_VBlank
	call EnableInt_Timer
	ld a, PLAYER_TURN
	ldh [hWhoseTurn], a
	ld a, TRUE
	ld [wUppercaseHalfWidthLetters], a
	call LoadCardGameSettings
	ld hl, wTCGSeed
	ld de, wRNGVars
	ld bc, RNGVARS_SIZE
	call CopyDataHLtoDE
	farcall LoadConsolePaletteData
	xor a
	ld [wLineSeparation], a ; DOUBLE_SPACED
	ei

	ld a, [wTCGMode]
	ld hl, TCGModes
	call JumpToFunctionInTable

; go back to Crimson with the screen white and nothing left running
	push af
	call StopMusic
	call ResetDoFrameFunction
	call EnableAndClearSpriteAnimations
	call ZeroObjectPositions
	ld a, TRUE
	ld [wVBlankOAMCopyToggle], a
	farcall SetWhitePalettes
	call FlushAllPalettes
	; one frame for the palettes and OAM, a few timer ticks for the music
	call DoFrameIfLCDEnabled
	call DoFrameIfLCDEnabled
	call DoFrameIfLCDEnabled
	call DisableLCD
	call DisableSRAM
	di
	pop af
	ret

TCGModes:
	table_width 2
	dw TCGMode_Duel
	dw TCGMode_Decks
	dw TCGMode_Album
	dw TCGMode_Glossary
	dw TCGMode_Settings
	dw TCGMode_Boosters
	dw TCGMode_Cards
	dw TCGMode_StarterDeck
	dw TCGMode_DeckMachine
	dw TCGMode_NewCards
	assert_table_length NUM_TCG_MODES

; returns a = 0 for a win, 1 for a loss (DUEL_WIN and DUEL_LOSS)
TCGMode_Duel:
	ld a, [wTCGOpponentDeckID]
	ld [wNPCDuelDeckID], a
	farcall LoadDuelConfiguration
	ld a, [wTCGPrizes]
	or a
	jr z, .got_prizes
	ld [wNPCDuelPrizes], a
.got_prizes
	ld a, [wTCGMatchStartTheme]
	or a
	jr nz, .got_match_start_theme
	; the original went by NPC, which comes to the same thing: the Grand Masters
	; have duel theme 3 and match start 3, and the Club Masters 2 and 2
	ld a, [wDuelTheme]
	cp MUSIC_DUEL_THEME_3
	ld a, MUSIC_MATCH_START_3
	jr z, .got_match_start_theme
	ld a, [wDuelTheme]
	cp MUSIC_DUEL_THEME_2
	ld a, MUSIC_MATCH_START_2
	jr z, .got_match_start_theme
	ld a, MUSIC_MATCH_START_1
.got_match_start_theme
	ld [wMatchStartTheme], a
	farcall SetDefaultPalettes
	farcall Duel_Init
	farcall Func_12871
	farcall StartDuel_VSAIOpp
	ld a, [wDuelResult]
	ret

; the settings screen's choices, or the given ones if there is no collection yet
LoadCardGameSettings:
	ld a, [wTCGTextSpeed]
	ld [wTextSpeed], a
	ld a, [wTCGAnimationsDisabled]
	ld [wAnimationsDisabled], a
	call EnableSRAM
	ld a, [sCollectionStarted]
	cp TRUE
	jr nz, .done
	ld a, [sTextSpeed]
	ld [wTextSpeed], a
	ld a, [sAnimationsDisabled]
	ld [wAnimationsDisabled], a
	ld a, [sSkipDelayAllowed]
	ld [wSkipDelayAllowed], a
.done
	call DisableSRAM
	ret
