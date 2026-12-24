; Things TCG code needs to know about Crimson Crystal.

; rst vectors in Crimson's ROM0
DEF Bankswitch EQU $10
DEF FarCallVector EQU $20

; SRAM bank with everything TCG keeps in cartridge RAM
DEF TCG_SRAM_BANK EQU 7

; what the player came for: wTCGMode
	const_def
	const TCG_MODE_DUEL
	const TCG_MODE_DECKS        ; the deck builder
	const TCG_MODE_ALBUM
	const TCG_MODE_GLOSSARY
	const TCG_MODE_SETTINGS
	const TCG_MODE_BOOSTERS     ; open wTCGRewards, up to 4 BOOSTER_*
	const TCG_MODE_CARDS        ; receive wTCGRewards, up to 4 card IDs
	const TCG_MODE_STARTER_DECK ; start a collection. wTCGRewards = 0-2
	const TCG_MODE_DECK_MACHINE ; wTCGRewards = 0-9
	const TCG_MODE_NEW_CARDS    ; receive cards of the second game: IDs less FIRST_NEW_CARD
DEF NUM_TCG_MODES EQU const_value

; wTCGPlayerDeck: play with the deck selected in the deck builder.
; any other value is a deck of data/decks.asm
DEF TCG_PLAYERS_OWN_DECK EQU $ff

DEF TCG_MAX_REWARDS EQU 4
