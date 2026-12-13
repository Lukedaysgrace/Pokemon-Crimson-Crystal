; Shared by the Grav Apple and the Heat Crash comet.
; Param bits 0-6: hover height above the impact point (at most 88px).
; Param bit 7: streak straight in without the hover, and burst (vanish) on
; impact instead of resting on the target.
; The object eases in from 32px above its hover point, holds, lifts 4px as a
; wind-up, then accelerates (1px/frame^2, capped at 10px/frame) into the
; target. A resting object rebounds 4px, settles and vanishes 12 frames after impact.
BattleAnimFunction_HeavyDrop:
	call BattleAnim_AnonJumptable
.anon_dw
	dw .init
	dw .enter
	dw .hover
	dw .fall
	dw .rest

.init
	call BattleAnim_IncAnonJumptableIndex
	call .height
	add 32
	cpl
	inc a
	ld hl, BATTLEANIMSTRUCT_YOFFSET
	add hl, bc
	ld [hl], a
	ret

.enter
; Move a quarter of the remaining distance each frame (at least 1px).
	call .height
	cpl
	inc a
	ld hl, BATTLEANIMSTRUCT_YOFFSET
	add hl, bc
	sub [hl]
	jr z, .hovering
	srl a
	srl a
	jr nz, .ease
	inc a
.ease
	add [hl]
	ld [hl], a
	ret

.hovering
	call BattleAnim_IncAnonJumptableIndex
	; a bursting object (comet) streaks straight in without holding
	ld hl, BATTLEANIMSTRUCT_PARAM
	add hl, bc
	bit 7, [hl]
	ret z
	jr .release

.hover
; Hold for 6 frames, lift 1px every other frame for 8, then let go.
	ld hl, BATTLEANIMSTRUCT_0F
	add hl, bc
	ld a, [hl]
	inc [hl]
	cp 14
	jr nc, .release
	cp 6
	ret c
	and 1
	ret nz
	ld hl, BATTLEANIMSTRUCT_YOFFSET
	add hl, bc
	dec [hl]
	ret

.release
	call BattleAnim_IncAnonJumptableIndex
	ld hl, BATTLEANIMSTRUCT_10
	add hl, bc
	ld [hl], 1
	ret

.fall
	ld hl, BATTLEANIMSTRUCT_10
	add hl, bc
	ld a, [hl]
	cp 10
	jr nc, .velocity
	inc [hl]
.velocity
	ld d, [hl]
	ld hl, BATTLEANIMSTRUCT_YOFFSET
	add hl, bc
	ld a, [hl]
	add d
	ld [hl], a
	bit 7, a
	ret nz
	; landed
	ld [hl], 0
	ld hl, BATTLEANIMSTRUCT_PARAM
	add hl, bc
	bit 7, [hl]
	jp nz, DeinitBattleAnimation
	ld hl, BATTLEANIMSTRUCT_0F
	add hl, bc
	ld [hl], 0
	jp BattleAnim_IncAnonJumptableIndex

.rest
	ld hl, BATTLEANIMSTRUCT_0F
	add hl, bc
	ld a, [hl]
	inc [hl]
	cp 12
	jp nc, DeinitBattleAnimation
	cp 8
	ret nc
	ld e, a
	ld d, 0
	ld hl, .rebound
	add hl, de
	ld a, [hl]
	ld hl, BATTLEANIMSTRUCT_YOFFSET
	add hl, bc
	ld [hl], a
	ret

.rebound
	db -2, -3, -4, -4, -3, -2, -1, 0

.height
	ld hl, BATTLEANIMSTRUCT_PARAM
	add hl, bc
	ld a, [hl]
	and $7f
	ret

; Six separately phased beetles open into a ring, orbit, then close in.
BattleAnimFunction_SwarmOrbit:
	ld hl, BATTLEANIMSTRUCT_0F
	add hl, bc
	ld a, [hl]
	inc [hl]
	cp 48
	jp nc, DeinitBattleAnimation
	cp 16
	jr c, .opening
	cp 32
	ld d, 24
	jr c, .angle
	ld d, a
	ld a, 56
	sub d
	ld d, a
	jr .angle
.opening
	add 8
	ld d, a
.angle
	ld hl, BATTLEANIMSTRUCT_PARAM
	add hl, bc
	ld a, [hl]
	add 3
	ld [hl], a
	push af
	push de
	call BattleAnim_Sine
	ld hl, BATTLEANIMSTRUCT_YOFFSET
	add hl, bc
	ld [hl], a
	pop de
	pop af
	call BattleAnim_Cosine
	ld hl, BATTLEANIMSTRUCT_XOFFSET
	add hl, bc
	ld [hl], a
	ret

; Fiery Dance / Heat Crash: a flame circles the user's feet on a flat ellipse
; (20px wide, 6px tall) while climbing 24px, then disappears after 48 frames.
; Param = starting angle.
BattleAnimFunction_FlameTwirl:
	ld hl, BATTLEANIMSTRUCT_0F
	add hl, bc
	ld a, [hl]
	inc [hl]
	cp 48
	jp nc, DeinitBattleAnimation
	srl a
	cpl
	inc a
	ld e, a
	ld hl, BATTLEANIMSTRUCT_PARAM
	add hl, bc
	ld a, [hl]
	add 3
	ld [hl], a
	push af
	push de
	ld d, 6
	call BattleAnim_Sine
	pop de
	add e
	ld hl, BATTLEANIMSTRUCT_YOFFSET
	add hl, bc
	ld [hl], a
	pop af
	ld d, 20
	call BattleAnim_Cosine
	ld hl, BATTLEANIMSTRUCT_XOFFSET
	add hl, bc
	ld [hl], a
	ret

; Apple Acid: a bubble rises 1px per frame with a gentle 3px sway.
; Param = starting sway phase. Its frameset grows it, then pops it.
BattleAnimFunction_BubbleRise:
	ld hl, BATTLEANIMSTRUCT_PARAM
	add hl, bc
	ld a, [hl]
	add 2
	ld [hl], a
	ld d, 3
	call BattleAnim_Sine
	ld hl, BATTLEANIMSTRUCT_XOFFSET
	add hl, bc
	ld [hl], a
	ld hl, BATTLEANIMSTRUCT_YOFFSET
	add hl, bc
	dec [hl]
	ret

BattleAnimFunction_GhostRise:
; Poltergeist's ghost. Rises 36px out of its portal at 1px/frame while shaking
; side to side, bobs while
; it hovers, then dips into the portal as it fades out. Its frameset reveals
; the tile rows in step with the rise; the portal (created first, so drawn on
; top) hides the cut edge of the lowest visible row.
	ld hl, BATTLEANIMSTRUCT_0F
	add hl, bc
	ld a, [hl]
	inc [hl]
	cp 36
	jr c, .rise
	cp 36 + 84
	jr c, .hover
	cp 36 + 84 + 16
	ret nc
	sub 36 + 84
	srl a
	sub 36 ; sink 8px at 0.5px/frame while the frameset flickers it out
	jr .set
.rise
	; shake side to side (3px either way, flipping every 2 frames) as it rises
	ld d, 3
	bit 1, a
	jr z, .shake
	ld d, -3
.shake
	ld hl, BATTLEANIMSTRUCT_XOFFSET
	add hl, bc
	ld [hl], d
	inc a
	cpl
	inc a ; -(frame + 1)
	jr .set
.hover
	ld hl, BATTLEANIMSTRUCT_XOFFSET
	add hl, bc
	ld [hl], 0 ; settle once it has fully risen
	add a ; one bob every 32 frames
	ld d, 2
	call BattleAnim_Sine
	sub 36
.set
	ld hl, BATTLEANIMSTRUCT_YOFFSET
	add hl, bc
	ld [hl], a
	ret

BattleAnimFunction_JawLockBite:
; Jaw Lock's jaws. Param: bit 7 = this jaw sits on the negative side (top or
; left), bit 6 = it moves horizontally, bits 0-5 = how far open it starts.
; Every jaw snaps shut on frame 8, opens again on its own side (it never
; passes through to the far side like Bite's jaws), snaps shut a second time
; on frame 28 and then stays clamped together until the script clears it.
	ld hl, BATTLEANIMSTRUCT_10
	add hl, bc
	ld a, [hl]
	and a
	jr z, .move
	inc a
	jr z, .closed ; $ff: clamped shut for good
	dec [hl] ; short pause, shut, after the first chomp
.closed
	xor a
	jr .store

.move
	ld hl, BATTLEANIMSTRUCT_0F
	add hl, bc
	ld a, [hl]
	inc [hl]
	inc [hl]
	push af
	add $10 ; sin($10) = 1: start fully open
	ld e, a
	ld hl, BATTLEANIMSTRUCT_PARAM
	add hl, bc
	ld a, [hl]
	and $3f
	ld d, a
	ld a, e
	call BattleAnim_Sine
	bit 7, a
	jr z, .open_amount
	cpl
	inc a
.open_amount
	ld e, a
	pop af
	add 2
	cp $10
	jr nz, .not_first_chomp
	ld a, 4
	jr .set_pause
.not_first_chomp
	cp $30
	jr nz, .got_offset
	ld a, $ff
.set_pause
	ld hl, BATTLEANIMSTRUCT_10
	add hl, bc
	ld [hl], a
.got_offset
	ld a, e
.store
; a = how far this jaw is from the bite point
	ld e, a
	ld hl, BATTLEANIMSTRUCT_PARAM
	add hl, bc
	ld a, [hl]
	bit 7, a
	jr z, .got_side
	ld a, e
	cpl
	inc a
	ld e, a
	ld a, [hl]
.got_side
	ld hl, BATTLEANIMSTRUCT_YOFFSET
	bit 6, a
	jr z, .got_axis
	ld hl, BATTLEANIMSTRUCT_XOFFSET
.got_axis
	add hl, bc
	ld [hl], e
	ret

BattleAnimFunction_BlockX:
; Block's X sign, timed like Gen 3's: it drops onto the target at 10px a
; frame, bounces twice, rests, then blinks out over six 9-frame steps.
	call BattleAnim_AnonJumptable
.anon_dw
	dw .init
	dw .fall
	dw .bounce1
	dw .bounce2
	dw .rest
	dw .blink

.init
	call BattleAnim_IncAnonJumptableIndex
	ld hl, BATTLEANIMSTRUCT_YOFFSET
	add hl, bc
	ld [hl], LOW(-112)
	ld hl, BATTLEANIMSTRUCT_0F
	add hl, bc
	xor a
	ld [hli], a
	ld [hl], a
	ret

.fall
	ld hl, BATTLEANIMSTRUCT_YOFFSET
	add hl, bc
	ld a, [hl]
	add 10
	ld [hl], a
	bit 7, a
	ret nz
	ld [hl], 0
	jp BattleAnim_IncAnonJumptableIndex

.bounce1
	lb de, 24, 1 ; height, speed
	jr .bounce

.bounce2
	lb de, 12, 2
.bounce
	ld hl, BATTLEANIMSTRUCT_0F
	add hl, bc
	ld a, [hl]
	add e
	ld [hl], a
	cp $20
	jr nc, .landed
	call BattleAnim_Sine
	cpl
	inc a
	ld hl, BATTLEANIMSTRUCT_YOFFSET
	add hl, bc
	ld [hl], a
	ret

.landed
	xor a
	ld [hl], a
	ld hl, BATTLEANIMSTRUCT_YOFFSET
	add hl, bc
	ld [hl], a
	ld hl, BATTLEANIMSTRUCT_10
	add hl, bc
	ld [hl], 8 ; rest after the bounces
	jp BattleAnim_IncAnonJumptableIndex

.rest
	ld hl, BATTLEANIMSTRUCT_10
	add hl, bc
	dec [hl]
	ret nz
	jp BattleAnim_IncAnonJumptableIndex

.blink
	ld hl, BATTLEANIMSTRUCT_0F
	add hl, bc
	inc [hl]
	ld a, [hl]
	cp 6 * 9
	jp nc, DeinitBattleAnimation
	ld e, 0
.divide
	sub 9
	jr c, .got_step
	inc e
	jr .divide
.got_step
	; hidden on even steps, by pushing the whole sign below the screen
	bit 0, e
	ld a, 0
	jr nz, .got_blink
	ld a, LOW(-116)
.got_blink
	ld hl, BATTLEANIMSTRUCT_YOFFSET
	add hl, bc
	ld [hl], a
	ret
