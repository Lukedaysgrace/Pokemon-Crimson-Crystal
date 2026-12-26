; TCG's characters in the card clubs.

card_character: MACRO
; map, sprite ID there, whom it shows
	db MAP_\1, \2, \3_CHARACTER
ENDM

GetCardClubSprite::
; For GetSprite, on the card club maps. c = sprite ID.
; Carry if it is a TCG character: de = graphics, b = h = bank, c = tile count,
; l = sprite type. Otherwise preserves c.
	ld hl, CardClubCharacters
	ld a, [wMapNumber]
	ld b, a
.loop
	ld a, [hli]
	cp -1
	jr z, .not_here
	cp b
	ld a, [hli]
	jr nz, .next
	cp c
	jr z, .found
.next
	inc hl
	jr .loop

.found
	ld a, [hl]
	cp CUP_OPPONENT_CHARACTER
	call z, .GetCupOpponent
	ld hl, CardClubCharacterGFX
	ld bc, 2 * 12 tiles ; standing and walking
	call AddNTimes
	ld d, h
	ld e, l
	ld b, BANK(CardClubCharacterGFX)
	ld h, b
	ld c, 12
	ld l, WALKING_SPRITE
	scf
	ret

.not_here
	and a
	ret

.GetCupOpponent:
; whoever PickCupOpponent picked last
	ld a, BANK(sCardBlock)
	call GetSRAMBank
	ld a, [TCG_sCrimsonProgress + CARD_PROGRESS_CUP + CARD_CUP_ROUNDS]
	call CloseSRAM
	ld b, a
	cp TCG_INVINCIBLE_RONALD_DECK
	jr z, .known
	sub FIRST_CLUB_MEMBER_DECK
	cp NUM_CLUB_MEMBERS
	ld a, TcgClerk_CHARACTER
	ret nc
.known
	call GetCupOpponent
	ld a, [hl]
	ret

INCLUDE "data/tcg/characters.asm"
