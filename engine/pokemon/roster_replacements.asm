; Reuse retired roster indexes without shifting any unrelated save indexes.
; Espathra's old slot now holds battle-only Blade data. Nuzleaf's old slot
; is reserved, and older saves carry that species forward as Wolfan.

PUSHS
SECTION "Saved Species Conversion", ROM0

GetSavedPokemonIDFromIndex::
; The Hall of Fame stores canonical indexes separately from the party.
	push de
	ld d, h
	ld e, l
	farcall NormalizeRetiredRosterIndexDE
	ld h, d
	ld l, e
	pop de
	jp GetPokemonIDFromIndex

POPS

NormalizeRetiredRosterIndexDE::
; Save-ingress only. Never apply this to graphics/base-data lookups.
; Preserves bc; de is the canonical saved species index.
	ld a, d
	cp HIGH(AEGISLASH_BLADE)
	jr nz, .check_nuzleaf
	ld a, e
	cp LOW(AEGISLASH_BLADE)
	jr nz, .check_nuzleaf
	ld de, SABLEYE
	ret
.check_nuzleaf
	ld a, d
	cp HIGH(RETIRED_NUZLEAF)
	ret nz
	ld a, e
	cp LOW(RETIRED_NUZLEAF)
	ret nz
	ld de, WOLFAN
	ret

NormalizeLoadedRoster::
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokemonIndexTable)
	ldh [rSVBK], a
	ld hl, wPokemonIndexTableEntries
	ld b, MON_TABLE_ENTRIES
.indexes
	ld e, [hl]
	inc hl
	ld d, [hl]
	push hl
	call NormalizeRetiredRosterIndexDE
	pop hl
	ld [hl], d
	dec hl
	ld [hl], e
	inc hl
	inc hl
	dec b
	jr nz, .indexes
	ld a, BANK(wPokedexSeen)
	ldh [rSVBK], a
	ld hl, wPokedexSeen
	ld de, AEGISLASH_BLADE - 1
	ld bc, SABLEYE - 1
	call TransferRetiredDexFlag
	ld hl, wPokedexCaught
	ld de, AEGISLASH_BLADE - 1
	ld bc, SABLEYE - 1
	call TransferRetiredDexFlag
	ld hl, wPokedexSeen
	ld de, RETIRED_NUZLEAF - 1
	ld bc, WOLFAN - 1
	call TransferRetiredDexFlag
	ld hl, wPokedexCaught
	ld de, RETIRED_NUZLEAF - 1
	ld bc, WOLFAN - 1
	call TransferRetiredDexFlag
	call NormalizeLoadedReplacementNames
	call RecalculateReplacementPartyStats
	ld a, BANK(wPartyMon1Moves)
	ldh [rSVBK], a
	call NormalizeLoadedMoves
	pop af
	ldh [rSVBK], a
	ret

NormalizeLoadedMoves:
	ld hl, wPartyMon1Moves
	ld a, [wPartyCount]
	and a
	jr z, .daycare
	ld b, a
.party
	push bc
	push hl
	call NormalizeRetiredMonMoves
	pop hl
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	dec b
	jr nz, .party
.daycare
	ld hl, wBreedMon1Moves
	call NormalizeRetiredMonMoves
	ld hl, wBreedMon2Moves
	call NormalizeRetiredMonMoves
	ld hl, wEggMonMoves
	jr NormalizeRetiredMonMoves

NormalizeRetiredTempMonMoves::
	ld hl, wTempMonMoves
	; fallthrough

NormalizeRetiredMonMoves:
; hl points to the moves in a party or box struct. Remove retired moves
; together with their PP bytes and keep the remaining moves in order.
	ld a, [hl]
	and a
	ret z
	push hl
	ld c, NUM_MOVES
.check
	ld a, [hl]
	and a
	jr z, .done
	push hl
	push bc
	call GetMoveIndexFromID
	ld b, h
	ld c, l
	farcall CheckRetiredMove
	pop bc
	pop hl
	jr c, .remove
	inc hl
	dec c
	jr nz, .check
.done
	pop hl
	ld a, [hl]
	and a
	ret nz
	; A Pokémon whose only move was retired still needs a usable move.
	push hl
	ld hl, TACKLE
	call GetMoveIDFromIndex
	pop hl
	ld [hl], a
	ld de, MON_PP - MON_MOVES
	add hl, de
	push hl
	ld l, a
	ld a, MOVE_PP
	call GetMoveAttribute
	pop hl
	ld [hl], a
	ret
.remove
	push hl
	call .shift
	pop hl
	push hl
	ld de, MON_PP - MON_MOVES
	add hl, de
	call .shift
	pop hl
	jr .check
.shift
	ld b, c
	dec b
	jr z, .clear
.copy
	inc hl
	ld a, [hld]
	ld [hli], a
	dec b
	jr nz, .copy
.clear
	xor a
	ld [hl], a
	ret

TransferRetiredDexFlag:
; hl = flag array, de = old bit, bc = replacement bit (zero-based).
	push hl
	push de
	push bc
	ld b, CHECK_FLAG
	call FlagAction
	pop bc
	pop de
	pop hl
	ret z
	push hl
	push de
	ld d, b
	ld e, c
	ld b, SET_FLAG
	call FlagAction
	pop de
	pop hl
	ld b, RESET_FLAG
	jp FlagAction

NormalizeLoadedReplacementNames:
	ld a, [wPartyCount]
	and a
	jr z, .daycare
	ld b, a
	ld hl, wPartyMon1Species
	ld de, wPartyMonNicknames
.party
	push bc
	push hl
	push de
	ld a, [hl]
	call NormalizeReplacementNickname
	pop hl
	ld bc, MON_NAME_LENGTH
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	dec b
	jr nz, .party
.daycare
	ld a, [wBreedMon1Species]
	ld de, wBreedMon1Nick
	call NormalizeReplacementNickname
	ld a, [wBreedMon2Species]
	ld de, wBreedMon2Nick
	; fallthrough

NormalizeReplacementNickname::
; a = species ID, de = nickname buffer. Update exact old default names.
	call GetPokemonIndexFromID
	ld a, h
	cp HIGH(WOLFAN)
	jr nz, .check_kamitora
	ld a, l
	cp LOW(WOLFAN)
	jr z, .wolfan
	cp LOW(WARWOLF)
	jr nz, .check_kamitora
	ld hl, .ShiftryName
	ld bc, .WarwolfName
	jr .rename
.wolfan
	ld hl, .SeedotName
	ld bc, .WolfanName
	call .rename
	ret z
	ld hl, .NuzleafName
	ld bc, .WolfanName
	call .rename
	ret z
	ld hl, .PreviousWolfanName
	ld bc, .WolfanName
	jr .rename
.check_kamitora
	ld a, h
	cp HIGH(KAMITORA)
	ret nz
	ld a, l
	cp LOW(KAMITORA)
	ret nz
	ld hl, .GorotoraName
	ld bc, .KamitoraName
.rename
	push bc
	push de
.compare
	ld a, [hli]
	ld b, a
	ld a, [de]
	inc de
	cp b
	jr nz, .done
	cp "@"
	jr nz, .compare
	pop de
	pop hl
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	xor a
	ret
.done
	pop de
	pop bc
	ret

	assert HIGH(WOLFAN) == HIGH(WARWOLF)
.SeedotName: db "SEEDOT@"
.NuzleafName: db "NUZLEAF@"
.ShiftryName: db "SHIFTRY@"
.GorotoraName: db "GOROTORA@"
.PreviousWolfanName: db "WOLFKIN@"
.WolfanName: db "WOLFAN@@@@@"
.WarwolfName: db "WARWOLF@@@@"
.KamitoraName: db "KAMITORA@@@"

RecalculateReplacementPartyStats:
; Existing saves must not retain retired species' stats after remapping.
; Keep current HP (clamped to the new maximum), moves, items, nickname and DVs.
	ld a, [wCurSpecies]
	push af
	ld a, [wCurPartyLevel]
	push af
	ld a, [wCurPartyMon]
	push af
	xor a
	ld [wCurPartyMon], a
.party
	ld a, [wPartyCount]
	ld b, a
	ld a, [wCurPartyMon]
	cp b
	jr nc, .done
	ld hl, wPartyMon1Species
	call GetPartyLocation
	ld a, [hl]
	ld [wCurSpecies], a
	call GetPokemonIndexFromID
	ld d, h
	ld e, l
	ld hl, .ReplacementIndexes
.find
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	or c
	jr z, .next
	ld a, b
	cp d
	jr nz, .find
	ld a, c
	cp e
	jr nz, .find
	call GetBaseData
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1Level
	call GetPartyLocation
	ld a, [hl]
	ld [wCurPartyLevel], a
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1MaxHP
	call GetPartyLocation
	ld d, h
	ld e, l
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1StatExp - 1
	call GetPartyLocation
	ld b, TRUE
	predef CalcMonStats
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1HP
	call GetPartyLocation
	ld d, [hl]
	inc hl
	ld e, [hl]
	inc hl
	ld a, d
	cp [hl]
	jr c, .next
	jr nz, .clamp
	inc hl
	ld a, e
	cp [hl]
	jr c, .next
	dec hl
.clamp
	ld a, [hli]
	ld e, [hl]
	dec hl
	dec hl
	ld [hl], e
	dec hl
	ld [hl], a
.next
	ld hl, wCurPartyMon
	inc [hl]
	jp .party
.done
	pop af
	ld [wCurPartyMon], a
	pop af
	ld [wCurPartyLevel], a
	pop af
	ld [wCurSpecies], a
	ret
.ReplacementIndexes
	dw ZORUA, ZOROARK, WOLFAN, WARWOLF
	dw HONEDGE, DOUBLADE, AEGISLASH, SABLEYE, 0
