; SAFARI ZONE battles, rebuilt to play like Red/Blue's: the player never
; sends out a #MON. Each turn they throw a SAFARI BALL, BAIT or a ROCK
; (or RUN), then the wild #MON eats or fumes, and may run off.

SafariBattleTurn::
.loop
	farcall BattleMenu
	ret c ; caught it, or got away
	ld a, [wBattleEnded]
	and a
	ret nz

	ld a, [wSafariBallsRemaining]
	and a
	jr nz, .balls_left
	; that was the last ball
	call Call_LoadTempTileMapToTileMap
	ld hl, BattleText_SafariOutOfBalls
	call StdBattleTextbox
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	add DRAW
	ld [wBattleResult], a
	ld a, 1
	ld [wBattleEnded], a
	ret

.balls_left
	call HandleSafariAngerEatingStatus

; Will it run? As in Red/Blue this hinges on the low byte of its Speed:
; anything over 127 always runs; otherwise it runs if a random number is
; below Speed * 2 (quartered while eating, doubled while angry).
	ld a, [wEnemyMonSpeed + 1]
	add a
	ld b, a
	jr c, .ran
	ld a, [wSafariMonEating]
	and a
	jr z, .check_angry
	srl b
	srl b
.check_angry
	ld a, [wSafariMonAngerCount]
	and a
	jr z, .roll
	sla b
	jr nc, .roll
	ld b, $ff
.roll
	call Random
	cp b
	jr nc, .loop

.ran
	farcall WildFled_EnemyFled_LinkBattleCanceled
	ret

SafariThrowBaitOrRock::
; BAIT halves the catch rate, but a #MON that is eating is less likely
; to run; it also calms an angry one down. A ROCK doubles the catch
; rate, but an angry #MON is more likely to run; it also stops one
; from eating. Either lasts 1-5 turns, stacking with earlier throws.
	call Call_LoadTempTileMapToTileMap
	ld a, [wBattleMenuCursorBuffer]
	cp $3 ; THROW ROCK
	jr z, .rock

	ld hl, BattleText_SafariThrewBait
	call StdBattleTextbox
	ld hl, wEnemyMonCatchRate
	srl [hl]
	ld de, ANIM_SAFARI_BAIT
	ld hl, wSafariMonEating
	ld bc, wSafariMonAngerCount
	jr .common

.rock
	ld hl, BattleText_SafariThrewRock
	call StdBattleTextbox
	ld hl, wEnemyMonCatchRate
	ld a, [hl]
	add a
	jr nc, .no_cap
	ld a, $ff
.no_cap
	ld [hl], a
	ld de, ANIM_SAFARI_ROCK
	ld hl, wSafariMonAngerCount
	ld bc, wSafariMonEating

.common
	xor a
	ld [bc], a
.random_loop
	call Random
	and 7
	cp 5
	jr nc, .random_loop
	inc a
	add [hl]
	jr nc, .no_overflow
	ld a, $ff
.no_overflow
	ld [hl], a

	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	xor a
	ldh [hBattleTurn], a
	ld [wNumHits], a
	ld [wBattleAnimParam], a
	predef PlayBattleAnim
	ld c, 70
	call DelayFrames
	ret

HandleSafariAngerEatingStatus:
; Red/Blue's end-of-turn message: a #MON busy eating stays put; an angry
; one calms down a turn at a time, and its catch rate goes back to
; normal once it has.
	ld hl, wSafariMonEating
	ld a, [hl]
	and a
	jr z, .angry
	dec [hl]
	ld hl, BattleText_WildMonIsEating
	jr .finish

.angry
	dec hl ; wSafariMonAngerCount
	ld a, [hl]
	and a
	ret z
	dec [hl]
	ld hl, BattleText_WildMonIsAngry
	jr nz, .finish
	push hl
	ld a, [wEnemyMonSpecies]
	ld [wCurSpecies], a
	call GetBaseData
	ld a, [wBaseCatchRate]
	ld [wEnemyMonCatchRate], a
	pop hl

.finish
	push hl
	call Call_LoadTempTileMapToTileMap
	pop hl
	jp StdBattleTextbox

SafariBallCatchCalc_Gen1::
; Red/Blue's capture check for a SAFARI BALL, which those games treat
; exactly like an ULTRA BALL. Uses wEnemyMonCatchRate as BAIT and ROCKs
; left it. Returns carry if the #MON is caught; otherwise [wBuffer1] is
; how many times the ball wobbles (0-3) before it breaks free.

; Rand1: a random number in [0, 150]
.rand1
	call Random
	cp 150 + 1
	jr nc, .rand1
	ld b, a

; Asleep/frozen: subtract 25; burned/paralyzed/poisoned: subtract 12.
; Going below zero is a guaranteed catch.
	ld a, [wEnemyMonStatus]
	and a
	jr z, .no_status
	and 1 << FRZ | SLP
	ld c, 12
	jr z, .got_status
	ld c, 25
.got_status
	ld a, b
	sub c
	jr c, .caught
	ld b, a
.no_status
	push bc ; b = Rand1 - Status

; W = (MaxHP * 255 / 12) / max(HP / 4, 1)
	xor a
	ldh [hMultiplicand], a
	ld hl, wEnemyMonMaxHP
	ld a, [hli]
	ldh [hMultiplicand + 1], a
	ld a, [hl]
	ldh [hMultiplicand + 2], a
	ld a, 255
	ldh [hMultiplier], a
	call Multiply
	ld a, 12
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ld hl, wEnemyMonHP
	ld a, [hli]
	ld b, a
	ld a, [hl]
	srl b
	rr a
	srl b
	rr a
	and a
	jr nz, .hp_ok
	inc a
.hp_ok
	ldh [hDivisor], a
	ld b, 4
	call Divide

; X = min(W, 255)
	ldh a, [hQuotient + 2]
	and a
	jr z, .x_ok
	ld a, 255
	ldh [hQuotient + 3], a
.x_ok
	pop bc

; Rand1 - Status > CatchRate: it breaks free.
	ld a, [wEnemyMonCatchRate]
	cp b
	jr c, .failed

; W > 255: caught.
	ldh a, [hQuotient + 2]
	and a
	jr nz, .caught

; Rand2 > X: it breaks free.
	call Random
	ld b, a
	ldh a, [hQuotient + 3]
	cp b
	jr c, .failed

.caught
	scf
	ret

.failed
; Wobbles: Z = (X * Y / 255) + Status2, with Y = CatchRate * 100 / 150
	ldh a, [hQuotient + 3]
	ld [wBuffer1], a ; X
	xor a
	ldh [hMultiplicand], a
	ldh [hMultiplicand + 1], a
	ld a, [wEnemyMonCatchRate]
	ldh [hMultiplicand + 2], a
	ld a, 100
	ldh [hMultiplier], a
	call Multiply
	ld a, 150
	ldh [hDivisor], a
	ld b, 4
	call Divide
	; Y (at most 170) is now the multiplicand
	ld a, [wBuffer1]
	ldh [hMultiplier], a
	call Multiply
	ld a, 255
	ldh [hDivisor], a
	ld b, 4
	call Divide

	ld a, [wEnemyMonStatus]
	and a
	ld b, 0
	jr z, .add_status2
	and 1 << FRZ | SLP
	ld b, 5
	jr z, .add_status2
	ld b, 10
.add_status2
	ldh a, [hQuotient + 3]
	add b

; Z < 10: no wobble; < 30: one; < 70: two; otherwise three
	ld b, 0
	cp 10
	jr c, .got_wobbles
	inc b
	cp 30
	jr c, .got_wobbles
	inc b
	cp 70
	jr c, .got_wobbles
	inc b
.got_wobbles
	ld a, b
	ld [wBuffer1], a
	and a
	ret

