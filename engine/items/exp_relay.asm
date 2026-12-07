PUSHS
SECTION "Stat Relay", ROMX

DEF RELAY_STATIC_TILE EQU $0e ; PokeCom Center VRAM bank 1
DEF RELAY_STATIC_CYCLES EQU 10
DEF RELAY_STATIC_FRAME_DELAY EQU 5 ; plus one VBlank for each tile upload

ExpRelayBootScreen::
	ld a, RELAY_STATIC_CYCLES ; 20 phases at 6 frames each
.cycle
	push af
	ld de, ExpRelayAlternateStatic
	call .show_tile
	ld de, ExpRelayOriginalStatic
	call .show_tile
	pop af
	dec a
	jr nz, .cycle
	ret

.show_tile
	call .upload_tile
	ld c, RELAY_STATIC_FRAME_DELAY
	jp DelayFrames

.upload_tile
	ldh a, [rVBK]
	push af
	ld a, BANK(vTiles5)
	ldh [rVBK], a
	ld hl, vTiles5 tile RELAY_STATIC_TILE
	lb bc, BANK(ExpRelayOriginalStatic), 1
	call Get2bpp
	pop af
	ldh [rVBK], a
	ret

ExpRelayStopStatic:
	xor a
	ld [wExpRelayStaticActive], a
	ld de, ExpRelayOriginalStatic
	jp ExpRelayBootScreen.upload_tile

ExpRelayCore::
	ld a, [wBattleMode]
	and a
	ret nz
	ld a, [wPartyCount]
	cp 2
	jr c, .need_two
	cp PARTY_LENGTH + 1
	ret nc
	call .select_pair
	ret c
	push bc
	call ExpRelayValidatePair
	jr c, .invalid_pair
	ld a, TRUE
	ld [wExpRelayStaticActive], a
	call ReturnToMapWithSpeechTextbox
	pop bc
	; Copy names after closing the party menu, which uses the string buffers.
	push bc
	ld a, b
	ld hl, wPartyMonNicknames
	call GetNick
	ld hl, wStringBuffer1
	ld de, wStringBuffer3
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	pop bc
	push bc
	ld a, c
	ld hl, wPartyMonNicknames
	call GetNick
	ld hl, .ConfirmText
	call PrintText
	call YesNoBox
	pop bc
	jp c, ExpRelayStopStatic
	push bc
	call ExpRelayTransfer
	pop bc
	jp c, ExpRelayStopStatic
	farcall ExpRelayAnimation
	ld hl, .SuccessText
	jp PrintText

.invalid_pair
	pop bc
	jp ReturnToMapWithSpeechTextbox

.need_two
	ld hl, .NeedTwoText
	jp PrintText

.select_pair
	ld b, PARTYMENUACTION_EXP_RELAY_DONOR
	farcall OpenPartyMenuForSelection
	farcall PartyMenuSelect
	jr c, .cancel_selection
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .egg
	ld a, [wCurPartyMon]
	call ExpRelayHasStatExp
	jr z, .no_stat_exp
	ld a, [wCurPartyMon]
	ld b, a
	push bc ; hold the donor outside party menu scratch RAM
.recipient
	ld a, PARTYMENUACTION_EXP_RELAY_RECIPIENT
	ld [wPartyMenuActionText], a
	farcall PrintPartyMenuText
	farcall PartyMenuSelect
	pop bc
	jr c, .cancel_selection
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .egg
	ld a, [wCurPartyMon]
	ld c, a
	cp b
	jr z, .same_mon
	and a
	ret

.same_mon
	push bc
	hlcoord 0, 14
	lb bc, 2, 18
	call Textbox
	bccoord 1, 15
	ld hl, .SameMonText
	call PlaceHLTextAtBC
	jr .recipient

.cancel_selection
	jp ReturnToMapWithSpeechTextbox

.egg
	call ReturnToMapWithSpeechTextbox
	ld hl, .EggText
	jr .cancel_with_text

.no_stat_exp
	ld a, [wCurPartyMon]
	push af
	call ReturnToMapWithSpeechTextbox
	pop af
	ld hl, wPartyMonNicknames
	call GetNick
	ld hl, .NoStatExpText

.cancel_with_text
	call PrintText
	scf
	ret

.ConfirmText:
	text "Move all Stat EXP"
	line "from @"
	text_ram wStringBuffer3
	text ""
	cont "to @"
	text_ram wStringBuffer1
	text "?"
	para "The donor loses"
	line "all its Stat EXP."
	cont "Stat EXP past the"
	cont "max is lost."
	done

.SuccessText:
	text "Stat EXP relayed!"
	line "Stats updated."
	prompt

.SameMonText:
	text "Choose a different<LF>#MON."
	prompt

.NeedTwoText:
	text "You need two"
	line "#MON to relay."
	prompt

.EggText:
	text "An EGG can't use"
	line "the STAT RELAY."
	prompt

.NoStatExpText:
	text_ram wStringBuffer1
	text " has no"
	line "Stat EXP to give."
	prompt

ExpRelayHasStatExp:
; a = party slot. Return zero if all five Stat EXP words are zero.
	ld hl, wPartyMon1StatExp
	call GetPartyLocation
	ld b, 2 * NUM_EXP_STATS
.loop
	ld a, [hli]
	and a
	ret nz
	dec b
	jr nz, .loop
	ret

ExpRelayValidatePair:
; b = donor, c = recipient (zero based). Carry rejects without writes.
	ld a, [wBattleMode]
	and a
	jr nz, .invalid
	ld a, [wPartyCount]
	cp 2
	jr c, .invalid
	cp PARTY_LENGTH + 1
	jr nc, .invalid
	cp b
	jr z, .invalid
	jr c, .invalid
	cp c
	jr z, .invalid
	jr c, .invalid
	ld a, b
	cp c
	jr z, .invalid
	call .valid_mon
	ret c
	ld a, c
	call .valid_mon
	ret c
	push bc
	ld a, b
	call ExpRelayHasStatExp
	pop bc
	jr z, .invalid
	ret

.valid_mon
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld a, [hl]
	cp EGG
	jr z, .invalid
	call IsAPokemon
	ret c
	ld hl, wPartyMon1Species
	ld a, e
	push bc
	call GetPartyLocation
	pop bc
	ld a, [hl]
	cp EGG
	jr z, .invalid
	jp IsAPokemon
.invalid
	scf
	ret

ExpRelayTransfer::
; Atomic after confirmation. Five unsigned big-endian words, saturating at
; $ffff. Uses no saved scratch fields; never changes regular EXP or DVs.
	push bc
	call ExpRelayValidatePair
	pop bc
	ret c
	ld a, [wCurPartyMon]
	push af
	push bc
	ld a, b
	ld [wCurPartyMon], a
	ld a, MON_STAT_EXP
	call GetPartyParamLocation
	push hl
	ld a, c
	ld [wCurPartyMon], a
	ld a, MON_STAT_EXP
	call GetPartyParamLocation
	pop de ; donor; hl = recipient
	ld b, NUM_EXP_STATS
.transfer
	; Low byte first, then add high bytes with carry.
	inc de
	inc hl
	ld a, [de]
	add [hl]
	ld [hld], a
	dec de
	ld a, [de]
	adc [hl]
	ld [hl], a
	jr nc, .no_overflow
	ld a, $ff
	ld [hli], a
	ld [hld], a
.no_overflow
	xor a
	ld [de], a
	inc de
	ld [de], a
	inc de
	inc hl
	inc hl
	dec b
	jr nz, .transfer
	pop bc
	push bc
	ld a, b
	call ExpRelayRecalculate
	pop bc
	ld a, c
	call ExpRelayRecalculate
	pop af
	ld [wCurPartyMon], a
	and a
	ret

ExpRelayRecalculate:
; Use the same base data and calculator as vitamins, including stat modes.
	ld [wCurPartyMon], a
	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld a, [hl]
	ld [wCurSpecies], a
	call GetBaseData
	ld a, MON_LEVEL
	call GetPartyParamLocation
	ld a, [hl]
	ld [wCurPartyLevel], a
	callfar UpdateStatsAfterItem
	; Preserve current HP unless the new maximum is smaller. Never revive or
	; heal the recipient, and never leave a donor above its new maximum HP.
	ld a, MON_HP
	call GetPartyParamLocation
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	cp b
	jr c, .clamp
	ret nz
	ld a, [hl]
	cp c
	ret nc
.clamp
	ld a, [hld]
	ld c, a
	ld b, [hl]
	dec hl
	ld a, c
	ld [hld], a
	ld [hl], b
	ret

POPS
