SECTION "Smooth Palette Fades", ROMX

; Palette fades, ported from Polished Crystal.
; Moves each color channel to its destination in up to 31 steps, one per
; frame.

_DoFadePalettes::
; Fade the active palettes over c frames. hPalFadeMode:
; PALFADE_BOTH / PALFADE_BG / PALFADE_OBJ: fade toward wBGPals1/wOBPals1
; PALFADE_TO_BLACK: fade everything to black
; PALFADE_TO_WHITE: fade everything to white
; PALFADE_FLASH: fade to black, then back toward wBGPals1/wOBPals1
	ldh a, [rSVBK]
	push af
	push hl
	push de
.restart_dofade
	push bc
	ld a, BANK(wBGPals2)
	ldh [rSVBK], a

	call FadePalettesInit
	jr c, .done

.outer_loop
	ldh a, [hVBlankCounter]
	ld [wPalFadeFrameStamp], a
	call FadePalettesStep
	call .FadeDelay
	ld a, [wPalFadeDelayFrames]
	dec a
	ld [wPalFadeDelayFrames], a
	jp nz, .outer_loop
.done
	pop bc
	ldh a, [hPalFadeMode]
	bit PALFADE_FLASH_F, a
	res PALFADE_FLASH_F, a
	ldh [hPalFadeMode], a
	jp nz, .restart_dofade
	pop de
	pop hl
	pop af
	ldh [rSVBK], a
	ret

.FadeDelay:
; Show the step and hold it until its time is up, counted from its start, so
; all steps last equally long.
	ld a, [wPalFadeDelayFrames]
	ld c, a
	ld hl, wPalFadeDelay
	ld a, [hl]
	call SimpleDivide
	inc b
	dec b
	jr nz, .delay_ok
	inc b
.delay_ok
	ld a, [hl]
	sub b
	ld [hld], a
	ld a, 1
	jr nz, .delay_finished
	ld [hl], a
.delay_finished
	ldh [hCGBPalUpdate], a
	; c = this step's length in frames. At single speed, a step needs at least
	; two.
	ldh a, [rKEY1]
	rlca ; carry = double speed
	ld a, 1
	jr c, .got_min_length
	inc a
.got_min_length
	cp b
	jr nc, .got_length
	ld a, b
.got_length
	ld c, a
.wait_loop
	call DelayFrame
	ld a, [wPalFadeFrameStamp]
	ld b, a
	ldh a, [hVBlankCounter]
	sub b
	jr z, .counter_dead
	cp c
	jr c, .wait_loop
	ret

.counter_dead
; Some VBlank routines don't update hVBlankCounter, so don't wait for it.
	jp DelayFrame

CrimsonVSFadeStep::
; One step of the VS screen's white fade. c = steps left, including this one.
; The caller sets hCGBPalUpdate.
; Only fades the BG until the last step, as no sprites are visible.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals2)
	ldh [rSVBK], a
	ld a, PALFADE_TO_WHITE | PALFADE_BG
	ldh [hPalFadeMode], a
	ld a, c
	ld [wPalFadeDelayFrames], a
	push bc
	call FadePalettesStep
	pop bc
	dec c
	jr nz, .done
	ld hl, wOBPals2
	ld b, 8 palettes
.white
	ld a, LOW(PALRGB_WHITE)
	ld [hli], a
	ld a, HIGH(PALRGB_WHITE)
	ld [hli], a
	dec b
	dec b
	jr nz, .white
.done
	ld a, PALFADE_TO_WHITE
	ldh [hPalFadeMode], a
	pop af
	ldh [rSVBK], a
	ret

FadePalettesInit:
; At most 31 steps, with the delay spread evenly for longer fades.
	ld a, c
	cp 32
	ld [wPalFadeDelayFrames], a
	ld [wPalFadeDelay], a
	jr c, .got_delay
	ld a, 31
	ld [wPalFadeDelayFrames], a

.got_delay
	and a
	jr nz, .has_delay
	call SetPalettes
	scf
	ret

.has_delay
	ldh a, [hPalFadeMode]
	bit PALFADE_PARTIAL_F, a
	jr z, .not_partial
	ld a, b
	ld [wPalFadeDelay], a

.not_partial
	and a
	ret

FadePalettesStep:
; Advance every fading color one step toward its destination.

	; wPalFadeStepBase = FadeStepAmounts + steps left * 32
	ld a, [wPalFadeDelayFrames]
	ld l, a
	ld h, 0
rept 5
	add hl, hl
endr
	ld de, FadeStepAmounts
	add hl, de
	ld a, l
	ld [wPalFadeStepBase], a
	ld a, h
	ld [wPalFadeStepBase + 1], a

	ldh a, [hPalFadeMode]
	and PALFADE_WHICH
	ld hl, wBGPals2
	ld d, NUM_PAL_COLORS * 16 ; bg + ob palettes
	jr z, .got_count
	dec a
	ld d, NUM_PAL_COLORS * 8 ; bg or ob palettes only
	jr z, .got_count
	ld hl, wOBPals2
.got_count
.inner_loop
	push de
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ldh a, [hPalFadeMode]
	and PALFADE_FLASH | PALFADE_TO_BLACK
	jr z, .not_black
	ld bc, 0 ; destination: black
	dec hl
	jr .got_destination

.not_black
	ldh a, [hPalFadeMode]
	and PALFADE_TO_WHITE
	jr z, .from_pals1
	ld bc, $7fff ; destination: white
	dec hl
	jr .got_destination

.from_pals1
	ld bc, wBGPals1 - wBGPals2
	add hl, bc
	ld a, [hld]
	ld b, a
	ld c, [hl]
	push bc
	ld bc, wBGPals2 - wBGPals1
	add hl, bc
	pop bc

.got_destination
	; de: active color, bc: color we're fading towards (high endian)
	push hl

	; Red
	ld a, c
	and %00011111
	ld l, a
	ld a, e
	and %00011111
	call .fadeColorStep
	ld a, e
	and %11100000
	or l
	ld e, a

	; Green
	push bc
	call .getGreen
	ld l, a
	ld b, d
	ld c, e
	call .getGreen
	pop bc
	call .fadeColorStep
	sla l
	swap l
	ld a, l
	and %11100000
	ld h, a
	ld a, e
	and %00011111
	or h
	ld e, a
	ld a, l
	and %00000011
	ld l, a
	ld a, d
	and %01111100
	or l
	ld d, a

	; Blue
	ld a, b
	call .getBlue
	ld l, a
	ld a, d
	call .getBlue
	call .fadeColorStep
	sla l
	sla l
	ld a, d
	and %00000011
	or l
	ld d, a

	; Store changed color
	pop hl
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	pop de
	dec d
	jr nz, .inner_loop
	ret

.getGreen:
	srl b
	rr c
	srl b
	rr c
	ld a, c
	rrca
.getBlue:
	rrca
	rrca
	and %00011111
	ret

.fadeColorStep:
; a = current channel, l = target. Returns the next value in l. Preserves bc
; and de.
	cp l
	ret z
	jr c, .increasing

	; decreasing: new = target + dist - move
	sub l ; a = dist (1-31)
	ld h, a
	push hl ; h = dist, l = target
	call .lookup
	pop hl
	cpl
	inc a ; a = -move
	add h
	add l
	ld l, a
	ret

.increasing
	; increasing: new = active + move
	ld h, a
	ld a, l
	sub h ; a = dist (1-31)
	push hl ; h = active
	call .lookup
	pop hl
	add h
	ld l, a
	ret

.lookup:
; a = distance (1-31) -> a = step amount from this step's table row
	ld l, a
	ld a, [wPalFadeStepBase]
	add l
	ld l, a
	ld a, [wPalFadeStepBase + 1]
	adc 0
	ld h, a
	ld a, [hl]
	ret

FadeStepAmounts:
; Distance to move, indexed by [steps left][distance to target].
INCLUDE "data/fade_step_amounts.asm"


; ---- Menu fades ----
; FadeToMenu fades out and sets wMenuFadeInPending. The next screen's
; MenuFadeIn then fades in, or just sets the palettes if there was no request.

FadeOutMenuScreen::
; Fade to white over 10 frames, unless the screen already is. Drops any
; fade-in request.
	call CancelMenuFadeIn
	ldh a, [hCGB]
	and a
	jr z, .done
	call .IsBGPal0White
	jr nz, .done
	ld c, 10
	call FadeToWhitePals
.done
	call ClearPalettes
	jp WaitBGMap

.IsBGPal0White:
; nz if every color of the active BG palette 0 is white (nothing to fade).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals2)
	ldh [rSVBK], a
	ld hl, wBGPals2
	ld bc, NUM_PAL_COLORS << 8 ; b = colors left, c = result (0 = no)
.loop
	ld a, [hli]
	cp $ff
	jr nz, .no
	ld a, [hli]
	or $80 ; bit 15 is unused
	cp $ff
	jr nz, .no
	dec b
	jr nz, .loop
	inc c
.no
	pop af
	ldh [rSVBK], a
	ld a, c
	and a
	ret

FadeOutForMenu::
; FadeToMenu's fade out; the menu screen it opens then fades in.
	farcall FadeOutPalettes
	; fallthrough
RequestMenuFadeIn::
	ld a, TRUE
	jr SetMenuFadeInPending

FadeInAfterMenu::
; FinishExitMenu's fade back in to the map.
	call CancelMenuFadeIn
	farcall FadeInPalettes
	ret

CancelMenuFadeIn::
; Returns the previous request in a.
	xor a
SetMenuFadeInPending:
; Store a in wMenuFadeInPending; return the previous value in a.
; Preserves bc, de and hl.
	push bc
	ld b, a
	ldh a, [rSVBK]
	ld c, a
	ld a, BANK(wMenuFadeInPending)
	ldh [rSVBK], a
	ld a, [wMenuFadeInPending]
	push af
	ld a, b
	ld [wMenuFadeInPending], a
	ld a, c
	ldh [rSVBK], a
	pop af
	pop bc
	ret

MenuHoldWhiteIfPending::
; If a fade-in is pending, keep the screen white while it is still being
; drawn.
	call CancelMenuFadeIn
	and a
	ret z
	call RequestMenuFadeIn
	ldh a, [hCGB]
	and a
	ret z
	jp ClearPalettes

MenuFadeIn::
; Drop-in replacement for SetPalettes where a full-screen menu reveals itself
; (call it once the screen is drawn).
	call MenuFadeInIfPending
	ret c
	jp SetPalettes

MenuFadeInNow::
; Fade the drawn screen in from white whether or not a request is pending.
	call RequestMenuFadeIn
	; fallthrough
MenuFadeInIfPending::
; Fade in over 10 frames and return carry if requested. Preserves bc, de and
; hl.
	call CancelMenuFadeIn
	and a
	ret z ; no carry
	ldh a, [hCGB]
	and a
	ret z
	push hl
	push de
	push bc
	; Overwrite any palettes already queued for this VBlank.
	call ClearPalettes
	ld c, 10
	call FadePalettes
	pop bc
	pop de
	pop hl
	scf
	ret
