; Things TCG code needs to know about Crimson Crystal.

; rst vectors in Crimson's ROM0
DEF Bankswitch EQU $10
DEF FarCallVector EQU $20

; SRAM bank with everything TCG keeps in cartridge RAM
DEF TCG_SRAM_BANK EQU 7

; what the player came for: wTCGMode
	const_def
	const TCG_MODE_DUEL
DEF NUM_TCG_MODES EQU const_value

; wTCGPlayerDeck: play with the deck selected in the deck builder.
; any other value is a deck of data/decks.asm
DEF TCG_PLAYERS_OWN_DECK EQU $ff
