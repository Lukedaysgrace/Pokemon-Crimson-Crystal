INCLUDE "data/duel/duel_configurations.asm"

; set the opponent's portrait, name, number of prizes and music
; for the deck in [wNPCDuelDeckID]
LoadDuelConfiguration::
	ld a, [wNPCDuelDeckID]
	ld e, a
	ld bc, 9 ; size of struct - 1
	ld hl, DeckIDDuelConfigurations
.loop_deck_ids
	ld a, [hli]
	cp -1 ; end of list?
	ret z
	cp e
	jr z, .found
	add hl, bc
	jr .loop_deck_ids
.found
	ld a, [hli]
	ld [wOpponentPortrait], a
	ld a, [hli]
	ld [wOpponentName], a
	ld a, [hli]
	ld [wOpponentName + 1], a
	ld a, [hli]
	ld [wNPCDuelPrizes], a
	ld a, [hl]
	or a ; MUSIC_STOP
	jr nz, .got_theme
	; Sam has no music here: his map script chose it
	ld a, MUSIC_DUEL_THEME_1
.got_theme
	ld [wDuelTheme], a
	ret
