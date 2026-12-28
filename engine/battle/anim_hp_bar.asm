; The bar is animated as if it were twice as long, one step per frame. Any
; full bar drains in the same time (about 1.6 seconds), whatever its max HP.
DEF HP_BAR_ANIM_STEPS EQU HP_BAR_LENGTH_PX * 2

_AnimateHPBar:
	; double battles: compact per-position HUD bars
	ld a, [wWhichHPBar]
	cp 2
	jr nc, .singles
	ld a, [wDoubleBattle]
	and a
	jr z, .singles
	ld a, [wDBScreenActive]
	and a
	jr z, .singles
	farcall DB_AnimateHPBar
	ret

.singles
	push hl
	call HPBarAnim_ComputeDeltaHP
	ld hl, wCurHPAnimOldHP
	call HPBarAnim_ComputeSteps
	ld [wCurHPBarPixels], a
	ld hl, wCurHPAnimNewHP
	call HPBarAnim_ComputeSteps
	ld [wNewHPBarPixels], a
	; not a real palette, so the first step always sets one
	ld a, -1
	ld [wCurHPAnimPal], a
	pop hl

.loop
	push hl
	call HPBarAnim_UpdateVariables
	pop hl
	push af
	push hl
	push de
	call HPBarAnim_UpdateHPRemaining
	pop de
	push de
	call HPBarAnim_RedrawHPBar
	pop de
	call HPBarAnim_PaletteUpdate
	call HPBarAnim_BGMapUpdate
	pop hl
	pop af
	jr nc, .loop
	ret

HPBarAnim_ComputeDeltaHP:
; wCurHPAnimDeltaHP (big endian) = the HP gained or lost, for the text of
; healing items.
	ld hl, wCurHPAnimOldHP
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	ld a, [hli] ; wCurHPAnimNewHP
	ld h, [hl]
	ld l, a
	sub c
	ld e, a
	ld a, h
	sbc b
	ld d, a
	jr nc, .got_delta
	ld a, c
	sub l
	ld e, a
	ld a, b
	sbc h
	ld d, a
.got_delta
	ld hl, wCurHPAnimDeltaHP
	ld a, d
	ld [hli], a
	ld [hl], e
	ret

HPBarAnim_ComputeSteps:
; a = [hl] * HP_BAR_ANIM_STEPS / [wCurHPAnimMaxHP]. Both are little endian.
; Done by repeated addition, as the product can need more than 16 bits.
	ld a, [hli]
	ld c, a
	ld b, [hl]
	ld hl, wCurHPAnimMaxHP
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld hl, 0
	xor a
	ldh [hMathBuffer], a
	ld a, HP_BAR_ANIM_STEPS
	ldh [hMathBuffer + 1], a
.loop
	add hl, bc
	ld a, l
	sub e
	ld l, a
	ld a, h
	sbc d
	ld h, a
	jr c, .too_small
	ldh a, [hMathBuffer]
	inc a
	ldh [hMathBuffer], a
	jr .next
.too_small
	add hl, de
.next
	ldh a, [hMathBuffer + 1]
	dec a
	ldh [hMathBuffer + 1], a
	jr nz, .loop
	ldh a, [hMathBuffer]
	ret

HPBarAnim_UpdateVariables:
; Move one step towards the new HP.
; Return the bar's length in e, and carry on the last step.
	ld hl, wCurHPBarPixels
	ld a, [hli]
	ld b, a
	ld a, [hl] ; wNewHPBarPixels
	cp b
	jr z, .done
	jr c, .shrink
	inc b
	jr .moved
.shrink
	dec b
.moved
	cp b
	jr z, .done
	ld a, b
	ld [wCurHPBarPixels], a

; wCurHPAnimOldHP = a * wCurHPAnimMaxHP / HP_BAR_ANIM_STEPS
	push af
	ldh [hMultiplier], a
	xor a
	ldh [hMultiplicand + 0], a
	ld a, [wCurHPAnimMaxHP + 1]
	ldh [hMultiplicand + 1], a
	ld a, [wCurHPAnimMaxHP]
	ldh [hMultiplicand + 2], a
	call Multiply
	ld a, HP_BAR_ANIM_STEPS
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 3]
	ld [wCurHPAnimOldHP], a
	ldh a, [hQuotient + 2]
	ld [wCurHPAnimOldHP + 1], a
	pop af

	srl a
	ld e, a
	jr nz, .not_empty
	inc e ; the bar only empties at 0 HP
.not_empty
	and a
	ret

.done
; Show the exact HP, and the same length that the HUD will draw.
	ld a, [hl]
	ld [wCurHPBarPixels], a
	ld hl, wCurHPAnimMaxHP
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	inc hl
	inc hl
	ld a, [hli] ; wCurHPAnimNewHP
	ld c, a
	ld [wCurHPAnimOldHP], a
	ld a, [hl]
	ld b, a
	ld [wCurHPAnimOldHP + 1], a
	call ComputeHPBarPixels
	scf
	ret

HPBarAnim_RedrawHPBar:
	ld a, [wWhichHPBar]
	cp $2
	jr nz, .skip
	ld bc, 2 * SCREEN_WIDTH
	add hl, bc
.skip
	and $1
	ld b, a
	ld c, e
	ld d, HP_BAR_LENGTH
	jp DrawBattleHPBar

HPBarAnim_UpdateHPRemaining:
	ld a, [wWhichHPBar]
	and a
	ret z
	cp $1
	jr z, .load_15
	ld de, SCREEN_WIDTH + 2
	jr .loaded_de

.load_15
	ld de, SCREEN_WIDTH + 1
.loaded_de
	push hl
	add hl, de
	ld a, ' '
	ld [hli], a
	ld [hli], a
	ld [hld], a
	dec hl
	ld a, [wCurHPAnimOldHP]
	ld [wStringBuffer2 + 1], a
	ld a, [wCurHPAnimOldHP + 1]
	ld [wStringBuffer2], a
	ld de, wStringBuffer2
	lb bc, 2, 3
	call PrintNum
	pop hl
	ret

HPBarAnim_PaletteUpdate:
; e = length of the bar
	ldh a, [hCGB]
	and a
	ret z
	call GetHPPal
	ld hl, wCurHPAnimPal
	ld a, [hl]
	cp d
	ret z
	ld [hl], d
	ld c, d
	farcall ApplyHPBarPals
	ld a, [wWhichHPBar]
	cp $2
	ret nz
	; the party menu colors its bars by attributes
	ld a, 2
	ldh [hBGMapMode], a
	call HPBarAnim_PartyMonThirds
	push de
	ld a, d
	call .UpdateThird
	pop de
	ld a, d
	cp e
	ret z
	ld a, e
.UpdateThird:
	ldh [hBGMapThird], a
	jp DelayFrame

HPBarAnim_PartyMonThirds:
; d = the third of the screen with the mon's HP, e = the third with its bar.
	ld a, [wCurPartyMon]
	ld de, 0
	cp 2
	ret c
	ld e, 1
	ret z
	ld d, 1
	cp 5
	ret c
	inc e
	ret

HPBarAnim_BGMapUpdate:
; One frame per step, updating only the third of the screen with the bar.
	ld a, [wWhichHPBar] ; 0: enemy, top third. 1: player, middle third
	cp $2
	jr c, .got_third
	call HPBarAnim_PartyMonThirds
	; If the HP and the bar are in different thirds, take turns. The bar only
	; changes every other step, and AnimateHPBar finishes with WaitBGMap.
	ld a, [wCurHPBarPixels]
	rra
	ld a, d
	jr c, .got_third
	ld a, e
.got_third
	ldh [hBGMapThird], a
	ld a, 1
	ldh [hBGMapMode], a
	jp DelayFrame
