DummyPredef35:
DummyPredef36:
	ret

UpdateTimeOfDayPal::
	call UpdateTime
	ld a, [wTimeOfDay]
	ld [wCurTimeOfDay], a
	call GetTimePalette
	ld [wTimeOfDayPal], a
	; Settling wCurTimeOfDay here means _TimeOfDayPals never sees a dusk or
	; dawn that passed while a submenu (party, Pack, Pokegear, ...) was open,
	; so it never got to swap harsh sunlight for plain sun. The sun then kept
	; tinting the night palette until the next map load. Settle it here too;
	; the callers rebuild the palettes afterwards (map setup also re-reads the
	; weather right after, which this does not disturb).
	farcall RefreshTimeGatedWeather
	ret

_TimeOfDayPals::
; return carry if pals are changed

; forced pals?
	ld hl, wTimeOfDayPalFlags
	bit 7, [hl]
	jr nz, .dontchange

; do we need to bother updating?
	ld a, [wTimeOfDay]
	ld hl, wCurTimeOfDay
	cp [hl]
	jr z, .dontchange

; if so, the time of day has changed
	ld a, [wTimeOfDay]
	ld [wCurTimeOfDay], a

; Harsh sunlight is a morning-and-day condition, so crossing into or out of
; night can change the weather with no map reload behind it. Settle that first:
; the SCGB_MAPPALS layout below reapplies the weather tint and has to see the
; new value. Carry means the weather byte actually moved, which forces the
; rebuild even in the corner case where the new time of day shares a palette
; id with the one it replaced.
	farcall RefreshTimeGatedWeather
	jr c, .force_rebuild

; get palette id
	call GetTimePalette

; same palette as before?
	ld hl, wTimeOfDayPal
	cp [hl]
	jr z, .dontchange
	jr .rebuild

.force_rebuild
	call GetTimePalette

.rebuild
; update palette id
	ld [wTimeOfDayPal], a

; save bg palette 7
	ld hl, wBGPals1 palette PAL_BG_TEXT

; save wram bank
	ldh a, [rSVBK]
	ld b, a

	ld a, BANK(wBGPals1)
	ldh [rSVBK], a

; push palette
	ld c, NUM_PAL_COLORS
.push
	ld d, [hl]
	inc hl
	ld e, [hl]
	inc hl
	push de
	dec c
	jr nz, .push

; restore wram bank
	ld a, b
	ldh [rSVBK], a

; update sgb pals
	ld b, SCGB_MAPPALS
	call GetSGBLayout

; restore bg palette 7
	ld hl, wOBPals1 - 1 ; last byte in wBGPals1

; save wram bank
	ldh a, [rSVBK]
	ld d, a

	ld a, BANK(wOBPals1)
	ldh [rSVBK], a

; pop palette
	ld e, NUM_PAL_COLORS
.pop
	pop bc
	ld [hl], c
	dec hl
	ld [hl], b
	dec hl
	dec e
	jr nz, .pop

; restore wram bank
	ld a, d
	ldh [rSVBK], a

; update palettes
	farcall LoadGoldenrodStreetlightHeadPalette
	call _UpdateTimePals
	farcall RefreshGoldenrodStreetlightTiles
	call DelayFrame

; successful change
	scf
	ret

.dontchange
; no change occurred
	and a
	ret

_UpdateTimePals::
	ld c, $9 ; normal
	call GetTimePalFade
	call DmgToCgbTimePals
	ret

FadeInPalettes::
; Fade in from white to the loaded palettes.
	ldh a, [hCGB]
	and a
	jr z, .dmg
	ld c, 10 ; same as Polished: 10 frames, one color step per frame
	jr FadeInSmooth

.dmg
	ld c, $12
	call GetTimePalFade
	ld b, $4
	call ConvertTimePalsDecHL
	ret

FadeOutPalettes::
; Fade out to white.
	call FillWhiteBGColor
	ldh a, [hCGB]
	and a
	jr z, .dmg
	ld c, 10 ; same as Polished: 10 frames, one color step per frame
	jp FadeToWhitePals

.dmg
	ld c, $9
	call GetTimePalFade
	ld b, $4
	call ConvertTimePalsIncHL
	ret

BattleTowerFade:
; Slower fade out to white.
	call FillWhiteBGColor
	ldh a, [hCGB]
	and a
	jr z, .dmg
	ld c, 28 ; deliberately slower fade (28 frames, vanilla's length)
	jp FadeToWhitePals

.dmg
	ld c, $9
	call GetTimePalFade
	ld b, $4
.asm_8c09c
	call DmgToCgbTimePals
	inc hl
	inc hl
	inc hl
	ld c, $7
	call DelayFrames
	dec b
	jr nz, .asm_8c09c
	ret

FadeInQuickly:
; Fade in from black to the loaded palettes.
	ldh a, [hCGB]
	and a
	jr z, .dmg
	ld c, 8 ; 8 frames, vanilla's length, but smooth
	jr FadeInSmooth

.dmg
	ld c, $0
	call GetTimePalFade
	ld b, $4
	call ConvertTimePalsIncHL
	ret

FadeBlackQuickly:
; Fade out to black.
	ldh a, [hCGB]
	and a
	jr z, .dmg
	ld c, 8 ; 8 frames, vanilla's length, but smooth
	jp FadeToBlackPals

.dmg
	ld c, $9
	call GetTimePalFade
	ld b, $4
	call ConvertTimePalsDecHL
	ret

FadeInSmooth:
; Smoothly fade the active palettes toward wBGPals1/wOBPals1 in c frames,
; then reapply the weather tint (a no-op without overcast/rain weather),
; since the fade lands on the untinted loaded palettes.
	call FadePalettes
	farcall ApplyWeatherTint
	ld a, 1
	ldh [hCGBPalUpdate], a
	ret

FillWhiteBGColor:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a

	ld hl, wBGPals1
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld hl, wBGPals1 + 1 palettes
	ld c, 6
.loop
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
rept 6
	inc hl
endr
	dec c
	jr nz, .loop

	pop af
	ldh [rSVBK], a
	ret

ReplaceTimeOfDayPals:
; Flash darkness is a separate IN_DARKNESS bit on the map palette, so dark
; maps use their normal palette once Flash is lit.
	ld a, [wMapTimeOfDay]
	bit IN_DARKNESS_F, a
	jr z, .not_dark
	ld a, [wStatusFlags]
	bit STATUSFLAGS_FLASH_F, a
	jr nz, .not_dark
	ld a, DARKNESS_PALSET
	jr .done

.not_dark:
	ld hl, .BrightnessLevels
	ld a, [wMapTimeOfDay]
	and $7
	add l
	ld l, a
	ld a, $0
	adc h
	ld h, a
	ld a, [hl]
.done:
	ld [wTimeOfDayPalset], a
	ret

.BrightnessLevels:
; actual palettes used when time is
; DUSK_F,  NITE_F,  DAY_F,   MORN_F
	dc DUSK_F, NITE_F, DAY_F,  MORN_F ; PALETTE_AUTO
	dc DAY_F,  DAY_F,  DAY_F,  DAY_F  ; PALETTE_DAY
	dc NITE_F, NITE_F, NITE_F, NITE_F ; PALETTE_NITE
	dc MORN_F, MORN_F, MORN_F, MORN_F ; PALETTE_MORN
	dc DUSK_F, DUSK_F, DUSK_F, DUSK_F ; PALETTE_DUSK
	dc DUSK_F, NITE_F, DAY_F,  MORN_F
	dc DUSK_F, NITE_F, DAY_F,  MORN_F
	dc DUSK_F, NITE_F, DAY_F,  MORN_F

GetTimePalette:
	ld a, [wTimeOfDay]
	ld e, a
	ld d, 0
	ld hl, .TimePalettes
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.TimePalettes:
	dw .MorningPalette
	dw .DayPalette
	dw .NitePalette
	dw .DuskPalette

.MorningPalette:
	ld a, [wTimeOfDayPalset]
	and %00000011 ; 0
	ret

.DayPalette:
	ld a, [wTimeOfDayPalset]
	and %00001100 ; 1
	srl a
	srl a
	ret

.NitePalette:
	ld a, [wTimeOfDayPalset]
	and %00110000 ; 2
	swap a
	ret

.DuskPalette:
	ld a, [wTimeOfDayPalset]
	and %11000000 ; 3
	rlca
	rlca
	ret

DmgToCgbTimePals:
; Write the three DMG palette registers from the fade row at hl, then
; (on CGB) rebuild the active palette buffers, reapply the weather tint,
; and request the VBlank upload - strictly in that order.
;
; This used to go through DmgToCgbBGPals/DmgToCgbObjPals, which request
; the upload themselves, before ApplyWeatherTint had re-darkened the
; rebuilt buffers. If VBlank landed inside that window, the untinted
; (full-brightness) map palettes reached the hardware: a one-frame
; bright flash, or a screen stuck at full brightness when VBlank also
; consumed the request before the tint was in place. Most visible when
; opening or closing the start menu in overcast/rain/thunder weather.
; See _RebuildTimePalBuffers in engine/overworld/weather.asm.
	push hl
	push de
	push bc
	ld a, [hli]
	ldh [rBGP], a
	ld a, [hli]
	ldh [rOBP0], a
	ld a, [hli]
	ldh [rOBP1], a
	ldh a, [hCGB]
	and a
	jr z, .done
	farcall _RebuildTimePalBuffers
.done
	pop bc
	pop de
	pop hl
	ret

ConvertTimePalsIncHL:
.loop
	call DmgToCgbTimePals
	inc hl
	inc hl
	inc hl
	ld c, 2
	call DelayFrames
	dec b
	jr nz, .loop
	ret

ConvertTimePalsDecHL:
.loop
	call DmgToCgbTimePals
	dec hl
	dec hl
	dec hl
	ld c, 2
	call DelayFrames
	dec b
	jr nz, .loop
	ret

GetTimePalFade:
; check cgb
	ldh a, [hCGB]
	and a
	jr nz, .cgb

; else: dmg

; index
	ld a, [wTimeOfDayPal]
	and %11

; get fade table
	push bc
	ld c, a
	ld b, $0
	ld hl, .dmgfades
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop bc

; get place in fade table
	ld b, $0
	add hl, bc
	ret

.cgb
	ld hl, .cgbfade
	ld b, $0
	add hl, bc
	ret

.dmgfades
	dw .morn
	dw .day
	dw .nite
	dw .darkness

.morn
	dc 3,3,3,3, 3,3,3,3, 3,3,3,3
	dc 3,3,3,2, 3,3,3,2, 3,3,3,2
	dc 3,3,2,1, 3,2,1,0, 3,2,1,0
	dc 3,2,1,0, 3,1,0,0, 3,1,0,0
	dc 2,1,0,0, 2,0,0,0, 2,0,0,0
	dc 1,0,0,0, 1,0,0,0, 1,0,0,0
	dc 0,0,0,0, 0,0,0,0, 0,0,0,0

.day
	dc 3,3,3,3, 3,3,3,3, 3,3,3,3
	dc 3,3,3,2, 3,3,3,2, 3,3,3,2
	dc 3,3,2,1, 3,2,1,0, 3,2,1,0
	dc 3,2,1,0, 3,1,0,0, 3,1,0,0
	dc 2,1,0,0, 2,0,0,0, 2,0,0,0
	dc 1,0,0,0, 1,0,0,0, 1,0,0,0
	dc 0,0,0,0, 0,0,0,0, 0,0,0,0

.nite
	dc 3,3,3,3, 3,3,3,3, 3,3,3,3
	dc 3,3,3,2, 3,3,3,2, 3,3,3,2
	dc 3,3,2,1, 3,2,1,0, 3,2,1,0
	dc 3,2,2,1, 3,1,0,0, 3,1,0,0
	dc 2,1,0,0, 2,0,0,0, 2,0,0,0
	dc 1,0,0,0, 1,0,0,0, 1,0,0,0
	dc 0,0,0,0, 0,0,0,0, 0,0,0,0

.darkness
	dc 3,3,3,3, 3,3,3,3, 3,3,3,3
	dc 3,3,3,2, 3,3,3,2, 3,3,3,3
	dc 3,3,3,2, 3,2,1,0, 3,3,3,3
	dc 3,3,3,1, 3,1,0,0, 3,3,3,3
	dc 3,3,3,1, 2,0,0,0, 3,3,3,3
	dc 0,0,0,0, 1,0,0,0, 0,0,0,0
	dc 0,0,0,0, 0,0,0,0, 0,0,0,0

.cgbfade
	dc 3,3,3,3, 3,3,3,3, 3,3,3,3
	dc 3,3,3,2, 3,3,3,2, 3,3,3,2
	dc 3,3,2,1, 3,3,2,1, 3,3,2,1
	dc 3,2,1,0, 3,2,1,0, 3,2,1,0
	dc 2,1,0,0, 2,1,0,0, 2,1,0,0
	dc 1,0,0,0, 1,0,0,0, 1,0,0,0
	dc 0,0,0,0, 0,0,0,0, 0,0,0,0
