; Base-data loading and type lookups. Typing, base stats and abilities come
; straight from data/pokemon/base_stats; there are no per-save rule variants.

_GetBaseData::
	push bc
	push de
	push hl

; Egg doesn't have BaseData.
	ld a, [wCurSpecies]
	cp EGG
	jr z, .egg

; Get BaseData.
	call GetPokemonIndexFromID
	ld b, h
	ld c, l
	ld a, BANK(BaseData)
	ld hl, BaseData
	call LoadIndirectPointer
	; jr z, <some error handler>
	ld de, wCurBaseData
	ld bc, BASE_DATA_SIZE
	call FarCopyBytes
	jr .loaded

.egg
	ld de, UnknownEggPic
	ld b, $55 ; 5x5
	ld hl, wBasePicSize
	ld [hl], b
	ld hl, wBasePadding
	ld [hl], e
	inc hl
	ld [hl], d
	inc hl
	ld [hl], e
	inc hl
	ld [hl], d
	ld a, [wCurSpecies]
	ld [wBaseSpecies], a
	jr .done

.loaded
; Base held-item slots contain low index bytes. Padding bits 0/1 hold their
; high bits, allowing expanded items without changing the 32-byte record.
	call ResolveBaseHeldItemIDs
; Replace Pokedex number with the runtime species ID.
	ld a, [wCurSpecies]
	ld [wBaseSpecies], a

.done
	pop hl
	pop de
	pop bc
	ret

ResolveBaseHeldItemIDs:
	ld a, [wBasePadding]
	and %11
	ld b, a
	ld a, [wBaseItem1]
	ld l, a
	ld a, b
	and 1
	ld h, a
	push bc
	call GetItemIDFromIndex
	pop bc
	ld [wBaseItem1], a
	ld a, [wBaseItem2]
	ld l, a
	ld a, b
	srl a
	ld h, a
	call GetItemIDFromIndex
	ld [wBaseItem2], a
	ret

; in: a = runtime species ID
SetEnemyTypesBySpecies::
	call GetPokemonIndexFromID
	ld b, h
	ld c, l
	call GetBaseTypesByIndex
	ld a, l
	ld [wEnemyMonType1], a
	ld a, h
	ld [wEnemyMonType2], a
	ret

; in: bc = true 16-bit Pokemon index
; out: l = type 1, h = type 2 (0, 0 if the index has no base data)
; Preserves bc and de.
GetBaseTypesByIndex::
	push de
	push bc
	ld a, BANK(BaseData)
	ld hl, BaseData
	call LoadIndirectPointer
	jr z, .missing
	ld bc, BASE_TYPES
	add hl, bc
	call GetFarHalfword
	pop bc
	pop de
	ret

.missing
	pop bc
	pop de
	ld hl, 0
	ret
