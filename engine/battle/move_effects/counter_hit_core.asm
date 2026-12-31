ResetCounterHitHistory_Core::
; Clear at the start of each round, before either side acts.
	push hl
	push bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlayerCounterHit)
	ldh [rSVBK], a
	ld hl, wPlayerCounterHit
	ld b, wCounterHitHistoryEnd - wPlayerCounterHit
	xor a
.clear
	ld [hli], a
	dec b
	jr nz, .clear
	pop af
	ldh [rSVBK], a
	pop bc
	pop hl
	ret

RecordCounterHit_Core::
; Record the HP lost to a direct hit. Multi-hit moves only count the last one,
; and Substitutes don't count.
	push bc
	ld a, [wHitSubstitute]
	and a
	jr nz, .return
	ld a, [wCurDamage]
	ld b, a
	ld a, [wCurDamage + 1]
	or b
	jr z, .return
	farcall ModernRecordHit_Core
	push hl
	push de
	ld hl, wEnemyCounterHit
	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerMoveStructCategory]
	jr z, .got_side
	ld hl, wPlayerCounterHit
	ld a, [wEnemyMoveStructCategory]
.got_side
	cp CATEGORIZE_STATUS
	jr z, .done
	inc a
	ld b, a
	; wCurDamage lives in bank 1; cache it before selecting bank 2.
	ld a, [wCurDamage]
	ld d, a
	ld a, [wCurDamage + 1]
	ld e, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlayerCounterHit)
	ldh [rSVBK], a
	ld a, b
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, e
	ld [hl], a
	pop af
	ldh [rSVBK], a
	farcall DB_NoteCounterHit ; doubles: who hit whom
	farcall DB_NoteHitter
.done
	pop de
	pop hl
.return
	pop bc
	ret

LoadCounterHit_Core::
; Return the recorded category in b (0 = no hit) and damage in wCurDamage.
	push hl
	push de
	ld a, [wDoubleBattle]
	and a
	jr z, .singles
	farcall DB_LoadCounterHit
	jr .done
.singles
	ld hl, wPlayerCounterHit
	ldh a, [hBattleTurn]
	and a
	jr z, .got_side
	ld hl, wEnemyCounterHit
.got_side
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlayerCounterHit)
	ldh [rSVBK], a
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld d, a
	ld a, [hl]
	ld e, a
	pop af
	ldh [rSVBK], a
	; Write bank-1 damage only after restoring the caller's bank.
	ld a, d
	ld [wCurDamage], a
	ld a, e
	ld [wCurDamage + 1], a
.done
	pop de
	pop hl
	ret
