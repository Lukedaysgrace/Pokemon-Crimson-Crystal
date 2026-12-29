; The fishing line and its bobber, over clear water (the glassy ponds,
; engine/tilesets/glassy_pond.asm). Used by the fishing scripts
; (engine/events/overworld.asm).
; Art: gfx/overworld/fishing_bobber.png.
; While VRAMSTATE_FISHING_F is set, the weather and the clouds keep moving, and
; OBJ palette 7 has the line's colors.

; wFishingLineState
	const_def
	const FISHING_LINE_NONE   ; not cast yet, or reeled in
	const FISHING_LINE_CAST   ; flying to the water, in pose wFishingLinePose
	const FISHING_LINE_SPLASH ; just hit the water
	const FISHING_LINE_WAIT   ; floating
	const FISHING_LINE_BITE   ; being pulled under

; wFishingLineView: the player's direction (OW_* / 4), or up or down with the line
; on the other side of the rod
	const_def
	const FISHING_VIEW_DOWN
	const FISHING_VIEW_UP
	const FISHING_VIEW_LEFT ; mirrors right
	const FISHING_VIEW_RIGHT
	const FISHING_VIEW_DOWN_MIRRORED
	const FISHING_VIEW_UP_MIRRORED
	const FISHING_VIEW_DOWN_SHORT ; not as far out
	const FISHING_VIEW_DOWN_SHORT_MIRRORED

DEF FISHING_POSE_FRAMES   EQU 5  ; for each pose of the cast
DEF FISHING_RIPPLE_PERIOD EQU 128 ; a floating bobber makes a ring this often

; The player's walking frames aren't needed while fishing, and putting the rod
; away loads them again. These are in VRAM bank 1.
DEF FISHING_LANDED_TILES EQU 3
DEF FISHING_FLYING_TILES EQU 6
DEF NUM_FISHING_RINGS    EQU 5
DEF NUM_FISHING_SPLASHES EQU 2
DEF FISHING_SPLASH_FRAMES EQU NUM_FISHING_RINGS * 8
DEF FISHING_TILE_LANDED   EQU $80 ; the line in the water
DEF FISHING_TILE_FLOATING EQU FISHING_TILE_LANDED + FISHING_LANDED_TILES ; bobber
DEF FISHING_TILE_SUNK     EQU FISHING_TILE_FLOATING + 1
; for the cast:
DEF FISHING_TILE_BOBBER   EQU FISHING_TILE_SUNK + 1
DEF FISHING_TILE_FLYING   EQU FISHING_TILE_BOBBER + 1 ; line
; and after it, in the same place:
DEF FISHING_TILE_RINGS    EQU FISHING_TILE_SUNK + 1 ; the top left quarter of each
DEF FISHING_TILE_SPLASH   EQU FISHING_TILE_RINGS + NUM_FISHING_RINGS ; the left half
	assert FISHING_TILE_FLYING + FISHING_FLYING_TILES <= FISHING_TILE_LANDED + 12, "the player only has 12 walking tiles"
	assert FISHING_TILE_SPLASH + NUM_FISHING_SPLASHES <= FISHING_TILE_LANDED + 12, "the player only has 12 walking tiles"

StartFishing::
; Before the player takes out the rod, or casts it again.
	ld hl, wVramState
	res VRAMSTATE_FISHING_F, [hl]
	ld a, FISHING_LINE_NONE
	call SetFishingLineState
	farcall IsGlassyPondMap
	ret nc
	ld hl, wVramState
	set VRAMSTATE_FISHING_F, [hl]
	ld a, TRUE
	ld [wObjColorsChanged], a
	ret

CastFishingLine::
; Animate the cast. wScriptVar = TRUE if there is a line: only on clear water,
; if there is room for the bobber.
	xor a ; FALSE
	ld [wScriptVar], a
	ld hl, wVramState
	bit VRAMSTATE_FISHING_F, [hl]
	ret z
	res VRAMSTATE_TEXTBOX_DRAWN_F, [hl] ; after "Keep fishing?"
	ld a, [wPlayerDirection]
	and %1100
	rrca
	rrca
	call SetFishingView
	call DoesBobberLandInWater
	jr c, .water
	; try the other side of the rod
	call GetFishingView
	cp FISHING_VIEW_LEFT
	ret nc
	add FISHING_VIEW_DOWN_MIRRORED
	call SetFishingView
	call DoesBobberLandInWater
	jr c, .water
	; there may be a bank right behind it: try closer to the player
	call GetFishingView
	cp FISHING_VIEW_DOWN_MIRRORED
	ret nz
	ld a, FISHING_VIEW_DOWN_SHORT
	call SetFishingView
	call DoesBobberLandInWater
	jr c, .water
	ld a, FISHING_VIEW_DOWN_SHORT_MIRRORED
	call SetFishingView
	call DoesBobberLandInWater
	ret nc

.water
	call GetFishingView
	ld e, a
	ld d, 0
	ld hl, .Rows
	add hl, de
	ld a, [hl]
	ld hl, FishingLineGFX
	ld bc, (FISHING_LANDED_TILES + FISHING_FLYING_TILES) tiles
	call AddNTimes
	ld d, h
	ld e, l
	push de
	ld hl, vTiles0 tile FISHING_TILE_LANDED
	ld c, FISHING_LANDED_TILES
	call LoadFishingTiles
	pop de
	ld hl, FISHING_LANDED_TILES tiles
	add hl, de
	ld d, h
	ld e, l
	ld hl, vTiles0 tile FISHING_TILE_FLYING
	ld c, FISHING_FLYING_TILES
	call LoadFishingTiles
	ld de, FishingBobberGFX
	ld hl, vTiles0 tile FISHING_TILE_FLOATING
	ld c, 3
	call LoadFishingTiles

	xor a
.pose
	push af
	ld b, a
	ld a, FISHING_LINE_CAST
	call SetFishingLinePose
	ld c, FISHING_POSE_FRAMES
	pop af
	push af
	cp NUM_FISHING_POSES - 1
	jr nz, .wait
	ld c, 1 ; it hits the water
.wait
	call WeatherDelayFrames
	pop af
	inc a
	cp NUM_FISHING_POSES
	jr c, .pose

	ld de, FishingBobberGFX + 3 tiles
	ld hl, vTiles0 tile FISHING_TILE_RINGS
	ld c, NUM_FISHING_RINGS + NUM_FISHING_SPLASHES
	call LoadFishingTiles
	ld a, FISHING_LINE_SPLASH
	call SetFishingLineState
	ld a, TRUE
	ld [wScriptVar], a
	ret

.Rows:
; of FishingLineGFX, for each FISHING_VIEW_*
	db 0, 1, 2, 2, 0, 1, 3, 3

FishingLineBite::
	ld a, FISHING_LINE_BITE
	jr ChangeFishingLineState

ReelInFishingLine::
	ld a, FISHING_LINE_NONE
ChangeFishingLineState:
; Set state a, if there is a line.
	ld hl, wVramState
	bit VRAMSTATE_FISHING_F, [hl]
	ret z
	ld c, a
	call GetFishingLineState
	ld a, d
	and a
	ret z
	ld a, c
	jr SetFishingLineState

FishingTextOpens::
; Keep the line and the weather above the text box.
	ld hl, wVramState
	bit VRAMSTATE_FISHING_F, [hl]
	ret z
	set VRAMSTATE_TEXTBOX_DRAWN_F, [hl] ; until CloseText
	ret

StopFishing::
; Once the text box is closed.
	ld hl, wVramState
	bit VRAMSTATE_FISHING_F, [hl]
	ret z
	res VRAMSTATE_FISHING_F, [hl]
	ld a, TRUE
	ld [wObjColorsChanged], a
	ret

SetFishingLineState:
; Preserves bc and de.
	push bc
	ld b, NUM_FISHING_POSES - 1
	call SetFishingLinePose
	pop bc
	ret

SetFishingLinePose:
; a = state, b = pose. Restarts the timer. Preserves de.
	ld c, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFishingLineState)
	ldh [rSVBK], a
	ld hl, wFishingLineState
	ld a, c
	ld [hli], a
	assert wFishingLineState + 1 == wFishingLinePose
	ld a, b
	ld [hli], a
	assert wFishingLinePose + 1 == wFishingLineStart
	ldh a, [hVBlankCounter]
	ld [hl], a
	pop af
	ldh [rSVBK], a
	ret

GetFishingLineState:
; d = state, b = pose, e = frames since it was set (mod 256). Preserves c.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wFishingLineState)
	ldh [rSVBK], a
	ld hl, wFishingLineState
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld b, a
	ldh a, [hVBlankCounter]
	sub [hl]
	ld e, a
	pop af
	ldh [rSVBK], a
	ret

GetFishingView:
; Return FISHING_VIEW_* in a. Preserves bc, de and hl.
	push bc
	ldh a, [rSVBK]
	ld b, a
	ld a, BANK(wFishingLineView)
	ldh [rSVBK], a
	ld a, [wFishingLineView]
	ld c, a
	ld a, b
	ldh [rSVBK], a
	ld a, c
	pop bc
	ret

SetFishingView:
	ld c, a
	ldh a, [rSVBK]
	ld b, a
	ld a, BANK(wFishingLineView)
	ldh [rSVBK], a
	ld a, c
	ld [wFishingLineView], a
	ld a, b
	ldh [rSVBK], a
	ret

DoesBobberLandInWater:
; Carry if there is water where the bobber would land.
	call GetFishingRingCenter
	call GetFishingOrigin
	ldh a, [hFFC0]
	add b
	ld b, a
	ldh a, [hFFBF]
	add c
	ld c, a
	farcall IsWaterOnScreen
	ret

GetFishingRingCenter:
; b, c = y, x of the rings, from the player's sprite. Preserves de.
	push de
	call GetFishingView
	add a
	ld e, a
	ld d, 0
	ld hl, FishingRingCenters
	add hl, de
	ld a, [hli]
	ld b, a
	ld c, [hl]
	pop de
	ret

GetFishingOrigin:
; hFFC0, hFFBF = OAM y, x of the player's sprite, as in InitSprites. The line
; stays still when a bite shakes the player.
	ld a, [wPlayerSpriteY]
	add 12
	ld hl, wPlayerBGMapOffsetY
	add [hl]
	ldh [hFFC0], a
	ld a, [wPlayerSpriteX]
	add 8
	ld hl, wPlayerBGMapOffsetX
	add [hl]
	ldh [hFFBF], a
	ret

LoadFishingTiles:
; Load c tiles from de to hl in VRAM bank 1.
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld b, BANK(FishingLineGFX)
	assert BANK(FishingLineGFX) == BANK(FishingBobberGFX)
	call Get2bpp
	pop af
	ldh [rVBK], a
	ret

RenderFishingLine::
; Called after InitSprites while VRAMSTATE_FISHING_F is set.
	call GetFishingLineState
	ld a, d
	and a ; FISHING_LINE_NONE
	ret z
	cp FISHING_LINE_SPLASH
	jr nz, .got_state
	ld a, e
	cp FISHING_SPLASH_FRAMES
	jr c, .got_state
	push bc
	ld a, FISHING_LINE_WAIT
	call SetFishingLineState
	pop bc
	lb de, FISHING_LINE_WAIT, 0
.got_state
	push bc
	push de
	call GetFishingOrigin
	pop de
	pop bc
	push de
	call .Line
	pop de
	; fallthrough

; the rings around the bobber
	ld a, d
	cp FISHING_LINE_CAST
	ret z
	cp FISHING_LINE_WAIT
	ld a, e
	jr c, .splash
	jr z, .wait
; one after the other during a bite
	and 4 * 8 - 1
.splash
	ld e, a
	cp NUM_FISHING_SPLASHES * 8
	push de
	call c, .Splash
	pop de
	ld a, e
	jr .ring
.wait
	and FISHING_RIPPLE_PERIOD - 1
	sub FISHING_RIPPLE_PERIOD / 2
	ret c
	cp NUM_FISHING_RINGS * 8
	ret nc
.ring
	rrca
	rrca
	rrca
	and %11111
	add FISHING_TILE_RINGS
	ld d, a
	call GetFishingRingCenter
	ld e, VRAM_BANK_1 | PAL_OW_ROCK | Y_FLIP
	call .Halves ; below the center
	ld a, b
	sub TILE_WIDTH
	ld b, a
	ld e, VRAM_BANK_1 | PAL_OW_ROCK
	; fallthrough

.Halves:
; Tile d left of x c, and mirrored on the right. Preserves b, c and d.
	push bc
	ld a, c
	sub TILE_WIDTH
	ld c, a
	call .Sprite
	pop bc
	set OAM_X_FLIP, e
	jp .Sprite

.Splash:
; Drops fly up from the bobber.
	rrca
	rrca
	rrca
	and %11111
	add FISHING_TILE_SPLASH
	ld d, a
	call GetFishingRingCenter
	ld a, b
	sub TILE_WIDTH
	ld b, a
	ld e, VRAM_BANK_1 | PAL_OW_ROCK
	jr .Halves

.Line:
; b = pose, d = state, e = frames
	push de
	call GetFishingView
	add a
	add a
	assert NUM_FISHING_POSES == 4
	add b
	add a
	ld e, a
	ld d, 0
	ld hl, FishingLinePoses
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop de

	push hl
	ld a, [hli]
	ld c, [hl]
	ld h, a ; bobber y
	ld a, b
	cp NUM_FISHING_POSES - 1
	ld b, h
	ld a, FISHING_TILE_BOBBER
	jr c, .got_bobber
	ld a, d
	cp FISHING_LINE_WAIT
	jr z, .float
	cp FISHING_LINE_BITE
	jr z, .bite
	cp FISHING_LINE_CAST
	ld a, FISHING_TILE_SUNK
	jr z, .got_bobber
	; it goes under for a moment as it lands
	ld a, e
	cp 8
	ld a, FISHING_TILE_SUNK
	jr c, .got_bobber
	ld a, FISHING_TILE_FLOATING
	jr .got_bobber
.float
; one pixel up and down
	bit 5, e
	ld a, FISHING_TILE_FLOATING
	jr z, .got_bobber
	inc b
	jr .got_bobber
.bite
	bit 2, e
	ld a, FISHING_TILE_SUNK
	jr z, .got_bobber
	inc b
.got_bobber
	ld d, a
	call .GetAttributes
	call .Sprite
	pop hl

	inc hl
	inc hl
	ld a, [hli]
.sprites
	push af
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld d, a
	push hl
	call .Sprite
	pop hl
	pop af
	dec a
	jr nz, .sprites
	ret

.GetAttributes:
	call GetFishingView
	ld e, VRAM_BANK_1 | PAL_OW_ROCK
	cp FISHING_VIEW_LEFT
	ret c
	cp FISHING_VIEW_RIGHT
	ret z
	cp FISHING_VIEW_DOWN_SHORT
	ret z
	ld e, VRAM_BANK_1 | PAL_OW_ROCK | X_FLIP
	ret

.Sprite:
; Tile d at y b, x c from the player's sprite, with attributes e. Not over the
; text box. Preserves bc and de.
	ldh a, [hFFC0]
	add b
	ld h, a
	ld a, [wVramState]
	bit VRAMSTATE_TEXTBOX_DRAWN_F, a
	jr z, .no_textbox
	ld a, h
	cp SPEECH_TEXTBOX_CLIP_Y
	ret nc
.no_textbox
	ldh a, [hUsedSpriteIndex]
	cp LOW(wVirtualOAMEnd)
	ret nc
	ld l, a
	ld a, h
	ld h, HIGH(wVirtualOAM)
	ld [hli], a
	ldh a, [hFFBF]
	add c
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	ld a, l
	ldh [hUsedSpriteIndex], a
	ret

INCLUDE "data/sprites/fishing_line.asm"

FishingLineGFX:
; for each direction (down, up, right, not far down), the line in the water, then the cast
	INCBIN "gfx/overworld/fishing_line.2bpp"
	assert @ - FishingLineGFX == 4 * (FISHING_LANDED_TILES + FISHING_FLYING_TILES) tiles

FishingBobberGFX:
; floating, sunk, flying, rings, splashes
	INCBIN "gfx/overworld/fishing_bobber.2bpp"
	assert @ - FishingBobberGFX == (3 + NUM_FISHING_RINGS + NUM_FISHING_SPLASHES) tiles, "fishing_bobber.png has the wrong number of tiles"
