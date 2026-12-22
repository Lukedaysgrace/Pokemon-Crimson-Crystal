; Everything TCG keeps in cartridge RAM, in SRAM bank TCG_SRAM_BANK of Crimson.

SECTION "SRAM Buffers", SRAM[$a000], BANK[TCG_SRAM_BANK]

; buffers used to temporary store gfx related data
; such as tiles or BG maps
sGfxBuffer0:: ; a000
	ds $400

sGfxBuffer1:: ; a400
	ds $400

sGfxBuffer2:: ; a800
	ds $400

	ds $400

; the duel at the start of the current turn of a practice duel
sBackupCurrentDuel:: ; b000
	ds SAVE_DUEL_SIZE

SECTION "SRAM Cards", SRAM[$b800], BANK[TCG_SRAM_BANK]

; the card block. Crimson copies this to and from its save file as a whole, so
; what is in here only becomes permanent when the player saves the game

; for each card, how many (0-127) the player owns
; CARD_NOT_OWNED ($80) indicates that the player has not yet seen the card
sCardCollection:: ; b800
	ds $100

sBuiltDecks::
sDeck1:: deck_struct sDeck1
sDeck2:: deck_struct sDeck2
sDeck3:: deck_struct sDeck3
sDeck4:: deck_struct sDeck4

sCurrentlySelectedDeck::
	ds $1

; keeps track of how many unnamed decks have been built
; this is the number that gets appended at the end of
; an unnamed deck (i.e. DECK XXX)
; max number is MAX_UNNAMED_DECK_NUM
sUnnamedDeckCounter::
	ds $2

; whether player has had Promotional cards
; to decide whether to show the option
; in the Card Album PC menu
sHasPromotionalCards::
	ds $1

; whether the Grand Masters have been beaten and gave the Legendary Cards.
; Ronald and the Grand Masters play better once this is set
sReceivedLegendaryCards::
	ds $1
