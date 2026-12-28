; Dynamic OBJ palettes for the overworld. Each map object asks for a color set
; (OBJECT_PALETTE: PAL_OW_* or OBJCOLOR_*). The sets that are on screen share the
; eight OBJ palettes, and stay where they are for as long as they are needed.

DEF OBJCOLOR_LIT_F EQU 7 ; the same set, lit by a streetlight in Goldenrod
DEF OBJCOLOR_LIT   EQU 1 << OBJCOLOR_LIT_F
DEF OBJCOLOR_NONE  EQU $7f

; Set in OBJECT_COLOR_SLOT once it's valid. It ends up in the OAM, but only does
; something on DMG.
DEF OBJECT_COLOR_SLOT_VALID EQU OBP_NUM

DEF ANY_MAP EQU -1 ; in MapObjectColors

; wObjPaletteUse, and which color sets get a palette first
	const_def
	const OBJPAL_FREE
	const OBJPAL_LIT
	const OBJPAL_SPECIAL ; OBJCOLOR_*
	const OBJPAL_BASIC   ; PAL_OW_*
	const OBJPAL_FIXED

UpdateObjectPalettes::
; Find the color set of each object on screen, and hand out the OBJ palettes
; again if any changed. Return carry if the palettes must be sent with the OAM.
	ld hl, wObjColorsChanged
	ld a, [hl]
	ld [hl], FALSE
	ld d, a
	ldh a, [hCurWeather]
	ld hl, wObjColorsWeather
	cp [hl]
	jr z, .same_weather
	ld [hl], a
	inc d
.same_weather
	ld bc, wObjectStructs
	ld e, NUM_OBJECT_STRUCTS
.loop
	push de
	call GetObjectColorKey
	pop de
	and a
	jr z, .got_key
	ld hl, OBJECT_COLOR_SLOT
	add hl, bc
	bit OAM_OBP_NUM, [hl]
	jr nz, .got_key
	ld d, TRUE ; a new object
.got_key
	push bc
	push de
	ld b, a
	ld d, 0
	ld hl, wObjColorKeys - 1
	add hl, de
	pop de
	ldh a, [rSVBK]
	ld c, a
	ld a, BANK(wObjColorKeys)
	ldh [rSVBK], a
	ld a, [hl]
	cp b
	ld [hl], b
	ld a, c
	ldh [rSVBK], a
	pop bc
	jr z, .next
	ld d, TRUE
.next
	ld hl, OBJECT_STRUCT_LENGTH
	add hl, bc
	ld b, h
	ld c, l
	dec e
	jr nz, .loop
	ld a, d
	and a
	ret z ; no carry
	call AssignObjectPalettes
	scf
	ret

HoldObjectPalettes::
; Load the PAL_OW_* colors into the OBJ palettes in bit mask a, for sprites that
; aren't map objects. Then draw the map objects with what is left.
	ld hl, wObjColorsHeld
	or [hl]
	ld [hl], a
	ld a, TRUE
	ld [wObjColorsChanged], a
	farcall _UpdateSprites
	ret

HoldObjectPalettesNoRedraw::
; The same, while the map objects are hidden.
	ld hl, wObjColorsHeld
	or [hl]
	ld [hl], a
	call AssignObjectPalettes
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

ReleaseObjectPalettes::
; The held palettes may have been recolored, so load them again if needed.
	ld hl, wObjColorsHeld
	ld b, [hl]
	xor a
	ld [hl], a
	inc a
	ld [wObjColorsChanged], a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wObjPaletteColors)
	ldh [rSVBK], a
	ld hl, wObjPaletteColors
.loop
	srl b
	jr nc, .next
	ld [hl], OBJCOLOR_NONE
.next
	inc hl
	ld a, b
	and a
	jr nz, .loop
	pop af
	ldh [rSVBK], a
	ret

ReloadObjectPalettes::
; Load the colors of all sets again (from LoadMapPals).
	ld a, TRUE
	ld [wObjColorsChanged], a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wObjPaletteColors)
	ldh [rSVBK], a
	xor a
	ld [wObjPalettesShown], a ; what is on screen changes later
	ld e, 0
.loop
	call LoadObjectPalette
	inc e
	ld a, e
	cp 8
	jr c, .loop
	pop af
	ldh [rSVBK], a
	ret

DropFollowerPalette::
; The follower's colors changed.
	ld a, TRUE
	ld [wObjColorsChanged], a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wObjPaletteColors)
	ldh [rSVBK], a
	ld hl, wObjPaletteColors
	ld c, 8
.loop
	ld a, [hl]
	and OBJCOLOR_MASK
	cp OBJCOLOR_FOLLOWER
	jr nz, .next
	ld [hl], OBJCOLOR_NONE
.next
	inc hl
	dec c
	jr nz, .loop
	pop af
	ldh [rSVBK], a
	ret

GetObjectPaletteOfColor::
; Return the OBJ palette with color set c in c, and carry if it isn't loaded.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wObjPaletteColors)
	ldh [rSVBK], a
	ld a, c
	call FindObjectColor
	ld c, e
	ccf
	pop de
	ld a, d
	ldh [rSVBK], a
	ret

GetMapObjectColorSet::
; c = PAL_OW_* or OBJCOLOR_* of an object on this map. Return its color set in c.
	ld hl, MapObjectColors
	ld a, [wMapGroup]
	ld d, a
	ld a, [wMapNumber]
	ld e, a
.loop
	ld a, [hli]
	cp -1
	ret z
	cp d
	ld a, [hli]
	ld b, a
	jr nz, .next
	ld a, b
	cp ANY_MAP
	jr z, .this_map
	cp e
	jr nz, .next
.this_map
	ld a, [hl]
	cp c
	jr nz, .next
	inc hl
	ld c, [hl]
	ret
.next
	inc hl
	inc hl
	jr .loop

GetObjectColorKey:
; Return 0 in a if object bc isn't on screen. Otherwise return its color set
; + 1, with OBJCOLOR_LIT if it's lit. Preserves bc.
	call DoesObjectHaveASprite
	ret z ; a = 0
	ld hl, OBJECT_FACING_STEP
	add hl, bc
	ld a, [hl]
	cp STANDING
	jr z, .hidden
	; the same position as in InitSprites
	ld hl, OBJECT_SPRITE_X
	add hl, bc
	ld a, [hl]
	ld hl, OBJECT_SPRITE_X_OFFSET
	add hl, bc
	add [hl]
	add 8
	ld hl, wPlayerBGMapOffsetX
	add [hl]
	ldh [hFFBF], a
	cp SCREEN_WIDTH_PX + TILE_WIDTH
	jr nc, .hidden
	ld hl, OBJECT_SPRITE_Y
	add hl, bc
	ld a, [hl]
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	add [hl]
	add 12
	ld hl, wPlayerBGMapOffsetY
	add [hl]
	ldh [hFFC0], a
	cp SCREEN_HEIGHT_PX + 2 * TILE_WIDTH
	jr nc, .hidden
	farcall IsObjectInStreetlight
	ld a, 0
	jr nc, .not_lit
	ld a, OBJCOLOR_LIT
.not_lit
	ld d, a
	ld hl, OBJECT_PALETTE
	add hl, bc
	ld a, [hl]
	and OBJCOLOR_MASK
	inc a
	or d
	ret
.hidden
	xor a
	ret

AssignObjectPalettes:
; Give every color set in wObjColorKeys an OBJ palette, and note them in the
; OBJECT_COLOR_SLOTs.
	xor a
	ldh [hCGBPalUpdate], a ; they go out with the new OAM
	call ListNeededObjectColors
	ldh a, [rSVBK]
	push af
	ld a, BANK(wObjPaletteColors)
	ldh [rSVBK], a
	call AreObjectPalettesShown
	; Start with the ones that can't move.
	ld e, 0
.fixed
	ld d, 0
	ld hl, wObjPaletteUse
	add hl, de
	ld [hl], OBJPAL_FREE
	ld hl, wObjPaletteFixed
	add hl, de
	ld a, [hl]
	cp OBJCOLOR_NONE
	jr z, .next_fixed
	ld hl, wObjPaletteUse
	add hl, de
	ld [hl], OBJPAL_FIXED
	ld hl, wObjPaletteColors
	add hl, de
	cp [hl]
	jr z, .next_fixed
	ld [hl], a
	call LoadObjectPalette
.next_fixed
	inc e
	ld a, e
	cp 8
	jr c, .fixed

	; Keep those that are loaded already.
	ld hl, wObjColorsNeeded
.keep
	ld a, [hli]
	cp OBJCOLOR_NONE
	jr z, .kept
	push hl
	ld c, a
	call FindObjectColor
	jr nc, .not_loaded
	call UseObjectPalette
.not_loaded
	pop hl
	jr .keep
.kept

	; Load the others, the most important ones first. Lit sets can push each
	; other out, so go over them again.
	ld b, OBJPAL_BASIC
	call .place
	ld b, OBJPAL_SPECIAL
	call .place
	ld b, OBJPAL_LIT
	call .place
	ld b, OBJPAL_LIT
	call .place
	call SetObjectColorSlots
	ld a, [wObjPalettesShown]
	and a
	call nz, .weather_colors
	pop af
	ldh [rSVBK], a
	ret

.weather_colors
	farcall ApplyWeatherObjectColors
	ret

.place
	ld hl, wObjColorsNeeded
.place_loop
	ld a, [hli]
	cp OBJCOLOR_NONE
	ret z
	ld c, a
	call GetObjectColorUse
	cp b
	jr nz, .place_loop
	push hl
	push bc
	call PlaceObjectColor
	pop bc
	pop hl
	jr .place_loop

ListNeededObjectColors:
; Fill wObjColorsNeeded and wObjPaletteFixed.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wObjColorsNeeded)
	ldh [rSVBK], a
	ld de, NUM_OBJECT_STRUCTS << 8 ; objects left, how many in the list
.object
	push de
	ld e, d
	ld d, 0
	ld hl, wObjColorKeys - 1
	add hl, de
	pop de
	ld a, [hl]
	and a
	jr z, .next_object
	dec a
	; skip it if it's in the list
	ld c, a
	ld hl, wObjColorsNeeded
	ld b, e
	inc b
	jr .check
.compare
	ld a, [hli]
	cp c
	jr z, .next_object
.check
	dec b
	jr nz, .compare
	ld [hl], c
	inc e
.next_object
	dec d
	jr nz, .object

	pop af
	push af
	ldh [rSVBK], a
	push de
	call .FixedPalettes ; b = mask, c = set in palette 4, d = set in palette 7
	ld a, BANK(wObjColorsNeeded)
	ldh [rSVBK], a
	ld hl, wObjPaletteFixed
	ld e, 0
.fixed
	ld a, OBJCOLOR_NONE
	srl b
	jr nc, .got_fixed
	ld a, e
	cp PAL_OW_PINK
	jr nz, .not_pink
	ld a, c
.not_pink
	cp PAL_OW_ROCK
	jr nz, .got_fixed
	ld a, d
.got_fixed
	ld [hli], a
	inc e
	ld a, e
	cp 8
	jr c, .fixed
	pop de
	ld d, 0
	ld hl, wObjColorsNeeded
	add hl, de
	ld [hl], OBJCOLOR_NONE
	pop af
	ldh [rSVBK], a
	ret

.FixedPalettes:
; What sprites besides the map objects need.
	ld a, [wObjColorsHeld]
	ld b, a
	ld c, PAL_OW_PINK
	ld d, PAL_OW_ROCK
	ldh a, [hCurWeather]
	cp OW_WEATHER_RAIN
	jr z, .silver
	cp OW_WEATHER_THUNDERSTORM
	jr z, .silver
	cp OW_WEATHER_SNOW
	jr nz, .not_silver
.silver
	set PAL_OW_SILVER, b
.not_silver
	cp OW_WEATHER_SANDSTORM
	jr nz, .not_sand
	set PAL_OW_BROWN, b
.not_sand
	cp OW_WEATHER_CHERRY_BLOSSOMS
	jr z, .weather_pink
	push bc
	push de
	farcall IsGlassyPondMap ; the clouds' reflections
	pop de
	pop bc
	jr nc, .not_pond
.weather_pink
	set PAL_OW_PINK, b
	ld c, OBJCOLOR_WEATHER
.not_pond
	; the fishing line (RenderFishingLine)
	ld a, [wVramState]
	bit VRAMSTATE_FISHING_F, a
	jr z, .not_fishing
	set PAL_OW_ROCK, b
	ld d, OBJCOLOR_FISHING_LINE
	ret
.not_fishing
	; the cushions in front of people in Shucks (RenderShucksCushions)
	ld a, [wMapGroup]
	cp GROUP_SHUCKS
	ret nz
	ld a, [wMapNumber]
	cp MAP_SHUCKS
	ret nz
	set PAL_OW_ROCK, b
	ld d, OBJCOLOR_SHUCKS_CUSHION
	ret

GetObjectColorUse:
; a = OBJPAL_* for color set a
	bit OBJCOLOR_LIT_F, a
	ld a, OBJPAL_LIT
	ret nz
	ld a, c
	cp OBJCOLOR_WIMPOD
	ld a, OBJPAL_BASIC
	ret c
	ld a, OBJPAL_SPECIAL
	ret

FindObjectColor:
; Return the OBJ palette with color set a in e, and carry if there is one.
; Preserves bc.
	ld hl, wObjPaletteColors
	lb de, 8, 0
.loop
	cp [hl]
	jr z, .found
	inc hl
	inc e
	dec d
	jr nz, .loop
	and a
	ret
.found
	scf
	ret

UseObjectPalette:
; Mark OBJ palette e as in use for color set c.
	ld d, 0
	ld hl, wObjPaletteUse
	add hl, de
	ld a, c
	call GetObjectColorUse
	cp [hl]
	ret c ; it can't be moved
	ld [hl], a
	ret

PlaceObjectColor:
; Load color set c, unless it already is. Take the least important OBJ palette
; if there is no free one. A lit set can use the normal one instead.
	ld a, c
	call FindObjectColor
	jr c, UseObjectPalette
	ld a, c
	call GetObjectColorUse
	ld b, a
	; find a palette with a use below b, the lowest one if possible
	ld d, OBJPAL_FREE
.use
	ld hl, wObjPaletteUse
	ld e, 0
.palette
	ld a, [hli]
	cp d
	jr z, .got_palette
	inc e
	ld a, e
	cp 8
	jr c, .palette
	inc d
	ld a, d
	cp b
	jr c, .use
	; no room
	bit OBJCOLOR_LIT_F, c
	ret z
	res OBJCOLOR_LIT_F, c
	jr PlaceObjectColor

.got_palette
	ld d, 0
	ld hl, wObjPaletteColors
	add hl, de
	ld [hl], c
	call UseObjectPalette
	; fallthrough

LoadObjectPalette:
; Load the colors of OBJ palette e. Preserves bc and de.
	push bc
	push de
	ld d, 0
	ld hl, wObjPaletteColors
	add hl, de
	ld a, [hl]
	cp OBJCOLOR_NONE
	jr z, .done
	push af
	and OBJCOLOR_MASK
	call GetObjectColors
	pop af
	bit OBJCOLOR_LIT_F, a
	call nz, LightObjectColors
	pop de
	push de
	ld hl, wOBPals1
	call .copy
	ld a, [wObjPalettesShown]
	and a
	ld hl, wOBPals2
	call nz, .copy
.done
	pop de
	pop bc
	ret

.copy
	ld a, e
	add a
	add a
	add a
	ld c, a
	ld b, 0
	add hl, bc
	push de
	ld de, wObjColorBuffer
	ld c, 1 palettes
.copy_loop
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .copy_loop
	pop de
	ret

AreObjectPalettesShown:
; The palettes on screen can't change during a fade or while it's blank. The
; text palette's first and last color tell.
	ld hl, wBGPals1 palette PAL_BG_TEXT
	ld de, wBGPals2 palette PAL_BG_TEXT
	call .compare
	jr nz, .no
	ld hl, wBGPals1 palette PAL_BG_TEXT color 3
	ld de, wBGPals2 palette PAL_BG_TEXT color 3
	call .compare
	jr nz, .no
	ld a, TRUE
	jr .done
.no
	xor a
.done
	ld [wObjPalettesShown], a
	ret

.compare
	ld a, [de]
	cp [hl]
	ret nz
	inc hl
	inc de
	ld a, [de]
	cp [hl]
	ret

GetObjectColors:
; Copy color set a to wObjColorBuffer. Clobbers everything.
	cp OBJCOLOR_WEATHER
	jr nz, .not_weather
	ld a, PAL_OW_PINK
.not_weather
	ld c, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wTimeOfDayPal)
	ldh [rSVBK], a
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	ld b, a
	push bc
	call GetMapTimeOfDay
	pop bc
	bit IN_DARKNESS_F, a
	jr z, .light
	ld a, [wStatusFlags]
	bit STATUSFLAGS_FLASH_F, a
	jr nz, .light
	; Flash hasn't been used in this cave.
	call GetBasicObjectColor
	ld hl, NPCDarknessPalette
	ld b, 0
	call .Palette
	ld a, BANK(NPCDarknessPalette)
	jr .copy

.light
	ld a, c
	cp OBJCOLOR_WIMPOD
	jr nc, .special
	ld hl, MapObjectPals
	call .Palette
	ld a, BANK(MapObjectPals)
	jr .copy

.special
	cp OBJCOLOR_FOLLOWER
	jr z, .follower
	cp OBJCOLOR_FISHING_LINE
	ld hl, FishingLineColors
	jr z, .time_of_day
	call .Entry
	inc hl
.time_of_day
	ld a, b
	add a
	add a
	add a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, BANK(ObjectColorSets)
	jr .copy

.follower
	farcall FollowerGetColors ; bc, de = colors 1 and 2
	pop af
	ldh [rSVBK], a
	ld hl, wObjColorBuffer + 1 * PAL_COLOR_SIZE
	ld a, b
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	xor a ; black
	ld [hli], a
	ld [hl], a
	ret

.copy
	ld e, a
	pop af
	ldh [rSVBK], a
	ld a, e
	ld de, wObjColorBuffer
	ld bc, 1 palettes
	jp FarCopyBytes

.Palette:
; hl += 8 palettes * b + 1 palettes * c
	ld a, b
	add a
	add a
	add a
	add c
	ld c, a
	ld b, 0
rept 3
	sla c
	rl b
endr
	add hl, bc
	ret

.Entry:
; hl = ObjectColorSets entry of set c. Preserves b.
	push bc
	ld a, c
	sub OBJCOLOR_WIMPOD
	ld hl, ObjectColorSets
	ld bc, OBJECT_COLOR_LENGTH
	call AddNTimes
	pop bc
	ret

GetBasicObjectColor:
; Return the PAL_OW_* that is closest to color set c in c. Preserves b.
	ld a, c
	cp OBJCOLOR_WIMPOD
	ret c
	cp OBJCOLOR_FISHING_LINE
	jr z, .fishing_line
	cp OBJCOLOR_WEATHER
	jr z, .weather
	jr nc, .follower
	call GetObjectColors.Entry
	ld c, [hl]
	ret
.weather
	ld c, PAL_OW_PINK
	ret
.fishing_line
	ld c, PAL_OW_RED
	ret
.follower
	push bc
	farcall FollowerGetClosestPalette
	pop bc
	ld c, a
	ret

LightObjectColors:
; Make colors 1 and 2 of wObjColorBuffer brighter.
	ld hl, wObjColorBuffer + 1 * PAL_COLOR_SIZE
	call .Color
	; fallthrough
.Color:
	ld a, [hli]
	ld c, a
	ld a, [hld]
	ld b, a
	push hl
	farcall BrightenGoldenrodStreetlightColor
	pop hl
	ld a, c
	ld [hli], a
	ld a, b
	ld [hli], a
	ret

SetObjectColorSlots:
; Note the OBJ palettes in the object structs. wObjPaletteColors' bank must be
; selected.
	ld bc, wObjectStructs
	ld e, NUM_OBJECT_STRUCTS
.object
	push de
	ld d, 0
	ld hl, wObjColorKeys - 1
	add hl, de
	ld a, [hl]
	and a
	jr z, .next
	dec a
	push bc
	ld c, a
	call FindObjectColor
	jr c, .found
	bit OBJCOLOR_LIT_F, c
	jr z, .closest
	res OBJCOLOR_LIT_F, c
	ld a, c
	call FindObjectColor
	jr c, .found
.closest
	; No room for its own colors. Use the closest ones.
	call .SelectObjects
	call GetBasicObjectColor
	call .SelectPalettes
	ld a, c
	call FindObjectColor
	jr c, .found
	ld e, c
.found
	pop bc
	ld hl, OBJECT_COLOR_SLOT
	add hl, bc
	call .SelectObjects
	ld a, e
	or OBJECT_COLOR_SLOT_VALID
	ld [hl], a
	call .SelectPalettes
.next
	ld hl, OBJECT_STRUCT_LENGTH
	add hl, bc
	ld b, h
	ld c, l
	pop de
	dec e
	jr nz, .object

	; the sign's blinking writes to the palette itself
	ld a, OBJCOLOR_SHUCKLE_SIGN
	call FindObjectColor
	jr c, .got_sign
	ld e, -1
.got_sign
	call .SelectObjects
	ld a, e
	ld [wShuckleSignPalette], a
	; fallthrough

.SelectPalettes:
	push af
	ld a, BANK(wObjPaletteColors)
	ldh [rSVBK], a
	pop af
	ret

.SelectObjects:
	push af
	ld a, BANK(wObjectStructs)
	ldh [rSVBK], a
	pop af
	ret

INCLUDE "data/sprites/object_colors.asm"
