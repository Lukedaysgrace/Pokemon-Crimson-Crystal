; Daily overworld weather.
; Each day picks four Johto and four Kanto areas: 25% overcast, 31% rain,
; 12.5% thunderstorm, 31% harsh sunlight. All others are sunny. Nearby maps
; share an area.

_SetCurrentWeather::
	; Keep the particles moving across map connections.
	call SelectCurrentWeather
	ldh [hCurWeather], a
	; the player has just been placed, and stands still
	call SetPondCamera
	jp LoadWeatherGraphics

SelectCurrentWeather:
; Return this map's weather in a, without changing hCurWeather.

	; Check these caves before the outdoor check below.
	ld hl, SilverCaveIndoorSnowMaps
	call IsCurrentMapInWeatherArea
	jr nz, .not_indoor_snow
	ld a, OW_WEATHER_SNOW
	ret
.not_indoor_snow
	; Ilex Forest is a cave too, but it can rain there.
	ld a, [wMapGroup]
	cp GROUP_ILEX_FOREST
	jr nz, .not_ilex_forest
	ld a, [wMapNumber]
	cp MAP_ILEX_FOREST
	jr nz, .not_ilex_forest
	call EnsureDailyWeather
	ld a, [wWeatherDailyExtra]
	bit WEATHER_DAILY_ILEX_RAIN_F, a
	ld a, OW_WEATHER_RAIN
	ret nz
	xor a ; OW_WEATHER_NONE
	ret
.not_ilex_forest

	; Weather is an outdoor effect only.
	ld a, [wEnvironment]
	cp TOWN
	jr z, .outdoors
	cp ROUTE
	jr z, .outdoors
	xor a ; OW_WEATHER_NONE
	ret

.outdoors
	call EnsureDailyWeather

	call CheckViridianForestWeather
	jr c, .gate
	call CheckCherrygroveWeather
	jr c, .gate
	call CheckLakeOfRageWeather
	jr c, .gate
	; Before Olivine's, which Routes 38 and 39 share on days without sand.
	call CheckSandstormWeather
	jr c, .gate
	call CheckOlivineWeather
	jr c, .gate
	call CheckAzaleaWeather
	jr c, .gate
	call CheckSnowWeather
	jr c, .gate
	call CheckGenericDailyWeather
	jr c, .gate

	xor a ; OW_WEATHER_NONE
	ret

.gate
	; Harsh sunlight only shows by day, as its tint doesn't suit the night
	; palette. The daily roll doesn't change.
	cp OW_WEATHER_HARSH_SUN
	ret nz
	call IsHarshSunAllowed
	ld a, OW_WEATHER_HARSH_SUN
	ret c
	xor a ; OW_WEATHER_NONE
	ret

IsHarshSunAllowed:
; Carry if harsh sunlight can show at this time of day. Clobbers a.
	ld a, [wTimeOfDay]
	cp NITE_F
	ret

RefreshTimeGatedWeather::
; Called when the time of day changes. Swap harsh and plain sunlight if
; needed; neither has particles.
; Carry if the palettes must be rebuilt.
	ldh a, [hCurWeather]
	cp OW_WEATHER_OVERCAST
	jr nc, .unchanged ; rain, snow, sand and blossoms have particles loaded
	call SelectCurrentWeather
	cp OW_WEATHER_OVERCAST
	jr nc, .unchanged ; a new day, so wait for the next map load
	; SelectCurrentWeather clobbers b.
	ld b, a
	ldh a, [hCurWeather]
	cp b
	jr z, .unchanged
	ld a, b
	ldh [hCurWeather], a
	scf
	ret
.unchanged
	and a
	ret

EnsureDailyWeather:
	ld hl, wWeatherDailyFlags
	bit WEATHER_DAILY_VALID_F, [hl]
	jr z, GenerateDailyWeather
	ld a, [wCurDay]
	ld b, a
	ld a, [wWeatherRandomDay]
	cp b
	ret z
	; fallthrough

GenerateDailyWeather:
	ld a, [wCurDay]
	ld [wWeatherRandomDay], a

	; Kanto's area IDs follow Johto's.
	ld hl, wWeatherDailyJohto1
	lb bc, NUM_JOHTO_WEATHER_AREAS, 0
	call .RollFourAreas
	ld hl, wWeatherDailyKanto1
	lb bc, NUM_KANTO_WEATHER_AREAS, NUM_JOHTO_WEATHER_AREAS
	call .RollFourAreas

	; Climate-specific conditions are also rolled once for the whole day,
	; never when entering an individual map.
	ld b, 1 << WEATHER_DAILY_VALID_F
	call Random
	cp 26 ; 10% sand at the Ruins of Alph
	jr c, .ruins_sand
	cp 64 ; another 15% on rocky Routes 45 and 46
	jr c, .route_45_sand
	cp 102 ; another 15% on Routes 38 and 39
	jr nc, .no_sand
	set WEATHER_DAILY_ROUTE_38_SAND_F, b
	jr .no_sand
.route_45_sand
	set WEATHER_DAILY_ROUTE_45_SAND_F, b
	jr .no_sand
.ruins_sand
	set WEATHER_DAILY_RUINS_SAND_F, b
.no_sand

	; Kanto sand mirrors the Johto roll on its own exposed rocky terrain.
	call Random
	cp 26 ; 10% on Routes 3 and 4
	jr c, .route_3_sand
	cp 64 ; another 15% on Routes 9 and 10
	jr c, .route_9_sand
	cp 102 ; another 15% on Routes 22 and 23
	jr nc, .no_kanto_sand
	set WEATHER_DAILY_ROUTE_22_SAND_F, b
	jr .no_kanto_sand
.route_9_sand
	set WEATHER_DAILY_ROUTE_9_SAND_F, b
	jr .no_kanto_sand
.route_3_sand
	set WEATHER_DAILY_ROUTE_3_SAND_F, b
.no_kanto_sand

	call Random
	cp 26 ; 10% cherry blossoms after the early-game guarantee
	jr nc, .no_blossoms
	set WEATHER_DAILY_CHERRYGROVE_BLOSSOMS_F, b
.no_blossoms
	ld a, b
	ld [wWeatherDailyFlags], a

	; The Olivine coast is stormier than the daily areas.
	call Random
	ld b, OW_WEATHER_THUNDERSTORM
	cp 64 ; 25%
	jr c, .got_olivine
	ld b, OW_WEATHER_OVERCAST
	cp 90 ; next 10%
	jr c, .got_olivine
	ld b, OW_WEATHER_RAIN
	cp 122 ; next 12.5%
	jr c, .got_olivine
	ld b, OW_WEATHER_HARSH_SUN
	cp 154 ; next 12.5%, the same as rain
	jr c, .got_olivine
	ld b, OW_WEATHER_NONE ; remaining 40%
.got_olivine

	; Azalea has the same chances as a daily area, without taking up one of
	; the four places.
	call Random
	ld c, OW_WEATHER_OVERCAST << WEATHER_DAILY_AZALEA_SHIFT
	cp 26 ; 10%
	jr c, .got_azalea
	ld c, OW_WEATHER_RAIN << WEATHER_DAILY_AZALEA_SHIFT
	cp 58 ; next 12.5%
	jr c, .got_azalea
	ld c, OW_WEATHER_HARSH_SUN << WEATHER_DAILY_AZALEA_SHIFT
	cp 90 ; next 12.5%, the same as rain
	jr c, .got_azalea
	ld c, OW_WEATHER_THUNDERSTORM << WEATHER_DAILY_AZALEA_SHIFT
	cp 103 ; next 5%
	jr c, .got_azalea
	ld c, OW_WEATHER_NONE << WEATHER_DAILY_AZALEA_SHIFT ; remaining 60%
.got_azalea
	ld a, b
	or c
	ld b, a

	call Random
	cp 16 ; 6% rain in Ilex Forest
	jr nc, .dry_ilex_forest
	set WEATHER_DAILY_ILEX_RAIN_F, b
.dry_ilex_forest
	ld a, b
	ld [wWeatherDailyExtra], a
	ret

.RollFourAreas:
; Fill hl with four distinct areas. b = number of areas, c = first area ID.
	ld d, 0
.roll
	ld a, b
	push de
	call .RollAreaAndIntensity
	pop de
	add c
	ld e, a
	; roll again if one of the d areas before it is the same
	push hl
	ld a, d
	and a
	jr z, .distinct
	push de
.compare
	dec hl
	ld a, [hl]
	xor e
	and WEATHER_AREA_MASK
	jr z, .same
	dec d
	jr nz, .compare
	pop de
.distinct
	pop hl
	ld [hl], e
	inc hl
	inc d
	ld a, d
	cp 4
	jr nz, .roll
	ret
.same
	pop de
	pop hl
	jr .roll

.RollAreaAndIntensity:
; Input:  a = number of areas
; Output: a = area id in bits 0-5, intensity in bits 6-7
	push hl
	call RandomRange
	ld e, a
	ld d, WEATHER_INTENSITY_OVERCAST
	call Random
	cp 64 ; 25%
	jr c, .got_intensity
	ld d, WEATHER_INTENSITY_RAIN
	cp 144 ; next 31%
	jr c, .got_intensity
	ld d, WEATHER_INTENSITY_THUNDER
	cp 176 ; next 12.5%
	jr c, .got_intensity
	ld d, WEATHER_INTENSITY_HARSH_SUN ; remaining 31%, the same as rain
.got_intensity
	ld a, e
	or d
	pop hl
	ret

CheckViridianForestWeather:
	ld a, [wMapGroup]
	cp GROUP_VIRIDIAN_FOREST
	jr nz, .not_forest
	ld a, [wMapNumber]
	cp MAP_VIRIDIAN_FOREST
	jr nz, .not_forest
	; It rains on the same days as in Viridian City, and is clear on the others.
	ld hl, wWeatherDailyKanto1
	ld b, NUM_DAILY_WEATHER_AREAS_PER_REGION
.loop
	ld a, [hli]
	cp WEATHER_INTENSITY_RAIN | WEATHER_AREA_VIRIDIAN
	jr z, .rain
	dec b
	jr nz, .loop
	xor a ; OW_WEATHER_NONE
	scf
	ret
.rain
	ld a, OW_WEATHER_RAIN
	scf
	ret
.not_forest
	and a
	ret

CheckCherrygroveWeather:
	ld hl, CherrygroveWeatherMaps
	call IsCurrentMapInWeatherArea
	jr nz, .no

	; Blossoms are guaranteed until the Mystery Egg is delivered to Elm.
	ld de, EVENT_GAVE_MYSTERY_EGG_TO_ELM
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	jr z, .blossoms

	ld hl, wWeatherDailyFlags
	bit WEATHER_DAILY_CHERRYGROVE_BLOSSOMS_F, [hl]
	jr z, .no
.blossoms
	ld a, OW_WEATHER_CHERRY_BLOSSOMS
	scf
	ret
.no
	and a
	ret

CheckLakeOfRageWeather:
	ld hl, LakeOfRageWeatherMaps
	call IsCurrentMapInWeatherArea
	jr nz, .no

	; The entire Lake of Rage area is permanently stormy.
	ld a, OW_WEATHER_THUNDERSTORM
	scf
	ret
.no
	and a
	ret

CheckOlivineWeather:
	ld hl, OlivineWeatherMaps
	call IsCurrentMapInWeatherArea
	jr nz, .no
	; Rolled on its own, so it isn't in the daily pool.
	ld a, [wWeatherDailyExtra]
	and WEATHER_DAILY_OLIVINE_MASK
	scf
	ret
.no
	and a
	ret

CheckAzaleaWeather:
	ld hl, AzaleaWeatherMaps
	call IsCurrentMapInWeatherArea
	jr nz, .no
	ld a, [wWeatherDailyExtra]
	rept WEATHER_DAILY_AZALEA_SHIFT
	rrca
	endr
	and NUM_OW_WEATHERS - 1
	assert NUM_OW_WEATHERS == 8
	scf
	ret
.no
	and a
	ret

CheckSnowWeather:
	; The high approach to Mt. Silver is permanently snowy.
	ld hl, SilverCaveSnowMaps
	call IsCurrentMapInWeatherArea
	jr z, .snow

	; Mahogany, Route 42, and Route 44 are permanently snowy.
	ld hl, MahoganySnowMaps
	call IsCurrentMapInWeatherArea
	jr nz, .no
.snow
	ld a, OW_WEATHER_SNOW
	scf
	ret
.no
	and a
	ret

CheckSandstormWeather:
; Sand is restricted to exposed rocky/dirt terrain.
	ld a, [wWeatherDailyFlags]
	ld d, a
	ld hl, .Areas
.loop
	ld a, [hli]
	and a
	ret z
	and d
	jr z, .next
	push hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call IsCurrentMapInWeatherArea
	pop hl
	jr z, .sand
.next
	inc hl
	inc hl
	jr .loop
.sand
	ld a, OW_WEATHER_SANDSTORM
	scf
	ret

.Areas:
	dbw 1 << WEATHER_DAILY_ROUTE_45_SAND_F, Route45SandMaps
	dbw 1 << WEATHER_DAILY_ROUTE_38_SAND_F, Route38SandMaps
	dbw 1 << WEATHER_DAILY_RUINS_SAND_F, RuinsSandMaps
	dbw 1 << WEATHER_DAILY_ROUTE_3_SAND_F, Route3SandMaps
	dbw 1 << WEATHER_DAILY_ROUTE_9_SAND_F, Route9SandMaps
	dbw 1 << WEATHER_DAILY_ROUTE_22_SAND_F, Route22SandMaps
	db 0

CheckGenericDailyWeather:
	ld hl, wWeatherDailySelections
	ld e, NUM_DAILY_WEATHER_AREAS_PER_REGION * 2
.loop
	ld a, [hli]
	ld d, a
	and WEATHER_AREA_MASK
	push hl
	call GetWeatherAreaPointer
	call IsCurrentMapInWeatherArea
	pop hl
	jr z, .found
	dec e
	jr nz, .loop
	and a
	ret

.found
	ld a, d
	and WEATHER_INTENSITY_MASK
	jr z, .overcast
	cp WEATHER_INTENSITY_RAIN
	jr z, .rain
	cp WEATHER_INTENSITY_THUNDER
	jr z, .thunderstorm
	ld a, OW_WEATHER_HARSH_SUN
	scf
	ret
.thunderstorm
	ld a, OW_WEATHER_THUNDERSTORM
	scf
	ret
.rain
	ld a, OW_WEATHER_RAIN
	scf
	ret
.overcast
	ld a, OW_WEATHER_OVERCAST
	scf
	ret

GetWeatherAreaPointer:
	add a
	ld c, a
	ld b, 0
	ld hl, WeatherAreaPointers
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

IsCurrentMapInWeatherArea:
; Input: hl = group/map pairs terminated by -1
; Output: z if the current map is in the area
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
.loop
	ld a, [hli]
	cp -1
	jr z, .not_found
	cp b
	jr nz, .next
	ld a, [hli]
	cp c
	ret z
	jr .loop
.next
	inc hl
	jr .loop
.not_found
	ld a, 1
	and a
	ret


; Particle graphics and animation

LoadWeatherGraphics::
	ld a, [wMapTileset]
	cp TILESET_SHUCKS
	jr nz, .weather
	ld de, ShucksCushionGFX
	ld c, 1
	jr .load
.weather
	ldh a, [hCurWeather]
	cp OW_WEATHER_RAIN
	jr z, .rain
	cp OW_WEATHER_THUNDERSTORM
	jr z, .rain
	cp OW_WEATHER_SNOW
	jr z, .snow
	cp OW_WEATHER_SANDSTORM
	jr z, .sand
	cp OW_WEATHER_CHERRY_BLOSSOMS
	jr z, .blossoms
	call PondReflectionsShowing
	ret nc
	farcall LoadPondSkyTiles
	ret

.rain
	ld de, RainWeatherGFX
	ld c, (RainRingGFXEnd - RainWeatherGFX) / LEN_2BPP_TILE ; drop, splash and ring frames
	jr .load
.snow
	ld de, SnowWeatherGFX
	ld c, 1
	jr .load
.sand
	ld de, SandWeatherGFX
	ld c, 1
	jr .load
.blossoms
	ld de, CherryBlossomWeatherGFX
	ld c, NUM_PETAL_FRAMES
.load
	ldh a, [rVBK]
	push af
	ld a, 1
	ldh [rVBK], a
	ld hl, vTiles0 tile WEATHER_TILE
	ld b, BANK(RainWeatherGFX)
	call Get2bpp
	pop af
	ldh [rVBK], a
	ret

AnimateWeatherOnIdle::
; Keep weather and animated NPCs moving during text boxes, at most once per
; frame. Does nothing on full-screen interfaces.
; Preserves bc and de.
	push bc
	push de
	; The variables below are in WRAM bank 1, so skip if another bank is selected.
	ldh a, [rSVBK]
	and %111
	cp 2
	jr nc, .done
	ld a, [wVramState]
	; The start menu pauses the weather.
	bit VRAMSTATE_SUPPRESS_WEATHER_F, a
	jr nz, .done
	bit 0, a
	jr z, .done
	bit VRAMSTATE_FISHING_F, a
	jr nz, .may_take_oam_lock
	ld b, a
	ldh a, [hCurWeather]
	cp OW_WEATHER_RAIN
	ld a, b
	jr nc, .check_window
	; Cloud reflections keep drifting across a glassy pond too.
	call PondReflectionsShowing
	ld a, b
	jr c, .check_window
	bit VRAMSTATE_SPEECH_TEXTBOX_F, a
	jr z, .done
	ld a, [wMapGroup]
	cp GROUP_SHUCKS
	jr nz, .done
	ld a, [wMapNumber]
	cp MAP_SHUCKS
	jr nz, .done
	jr .may_take_oam_lock
.check_window
	; Only run during a conversation, or in the overworld with no window open.
	bit VRAMSTATE_SPEECH_TEXTBOX_F, a
	jr nz, .may_take_oam_lock
	bit 6, a
	jr nz, .done
	ldh a, [hOAMUpdate]
	and a
	jr nz, .done
.may_take_oam_lock
	; Conversations block OAM updates, so allow them for this frame. The callers
	; restore the flag themselves.
	ldh a, [hVBlankCounter]
	ld b, a
	ldh a, [hWeatherIdleFrame]
	cp b
	jr z, .done ; already ran this frame
	ld a, b
	ldh [hWeatherIdleFrame], a
; WaitPressAorB_BlinkCursor keeps its state in these two, and
; Function55e0 uses them as scratch, so preserve them.
	ldh a, [hMapObjectIndexBuffer]
	push af
	ldh a, [hObjectStructIndexBuffer]
	push af
	; Sprite loaders need these values across frame waits.
	ldh a, [hUsedSpriteIndex]
	push af
	ldh a, [hUsedSpriteTile]
	push af
	call UpdateSprites
	pop af
	ldh [hUsedSpriteTile], a
	pop af
	ldh [hUsedSpriteIndex], a
	pop af
	ldh [hObjectStructIndexBuffer], a
	pop af
	ldh [hMapObjectIndexBuffer], a
; Text waits block OAM updates, so allow this frame's.
	xor a
	ldh [hOAMUpdate], a
.done
	pop de
	pop bc
	ret

PetalsDrawInFront:
; Carry if petals are drawn in front of the objects this frame. With a reduced
; sprite budget, they go behind.
	ldh a, [hCurWeather]
	cp OW_WEATHER_CHERRY_BLOSSOMS
	jr nz, .behind
	ld a, [wVramState]
	bit 1, a
	jr nz, .behind
	scf
	ret
.behind
	and a
	ret

DoOverworldWeatherInFront::
; Called before InitSprites. Only petals are drawn here.
	call PetalsDrawInFront
	ret nc
	jr _DoOverworldWeather

DoOverworldWeather::
; Called after InitSprites, for every weather that layers behind the map.
	ld a, [wMapTileset]
	cp TILESET_SHUCKS
	jp z, RenderShucksCushions
	ld a, [wVramState]
	bit VRAMSTATE_FISHING_F, a
	jr z, .not_fishing
	farcall RenderFishingLine
.not_fishing
	call PetalsDrawInFront
	ret c
_DoOverworldWeather:
	ld a, [wVramState]
	bit VRAMSTATE_SUPPRESS_WEATHER_F, a
	ret nz
	; Particles would cover a window, so stop if there is one. The speech text box
	; is fine, as they are clipped above it.
	bit 6, a
	jr z, .visible
	bit VRAMSTATE_FISHING_F, a
	jr nz, .visible ; AppendWeatherParticle leaves out its text and menu
	bit VRAMSTATE_SPEECH_TEXTBOX_F, a
	ret z
	ld a, [wWindowStackSize]
	and a
	ret nz ; another menu is open
.visible

	; Independent screen-width and screen-height timers avoid positional
	; jumps while particles wrap around the display.
	ldh a, [hCurWeather]
	cp OW_WEATHER_CHERRY_BLOSSOMS
	jr z, .petal_timers

	ldh a, [hWeatherXTimer]
	inc a
	cp SCREEN_WIDTH_PX
	jr c, .store_x
	xor a
.store_x
	ldh [hWeatherXTimer], a

	ldh a, [hWeatherYTimer]
	inc a
	cp SCREEN_HEIGHT_PX
	jr c, .store_y
	xor a
.store_y
	ldh [hWeatherYTimer], a
	jr .particles

.petal_timers
; Petal timers: each moves one pixel at a time, and no two on the same frame,
; so petals using two never jump.
; All patterns repeat within the VBlank counter's 256 frames.
	ldh a, [hVBlankCounter]
	ld b, a
	and PETAL_FALL_PERIOD - 1
	jr nz, .no_slow_fall_step
	ldh a, [hWeatherYTimer]
	inc a
	cp SCREEN_HEIGHT_PX
	jr c, .store_slow_fall
	xor a
.store_slow_fall
	ldh [hWeatherYTimer], a
.no_slow_fall_step
	bit 0, b ; the odd frames, which the slow timer always skips
	jr z, .no_mid_fall_step
	ldh a, [hPetalFallTimerB]
	inc a
	cp SCREEN_HEIGHT_PX
	jr c, .store_mid_fall
	xor a
.store_mid_fall
	ldh [hPetalFallTimerB], a
.no_mid_fall_step
	ld a, b
	and PETAL_DRIFT_PERIOD - 1
	ld e, a
	ld d, 0
	ld hl, PetalDriftPattern
	add hl, de
	ld b, [hl]
	bit PETAL_DRIFT_STEP_A_F, b
	jr z, .no_drift_step
	ldh a, [hWeatherXTimer]
	inc a
	cp SCREEN_WIDTH_PX
	jr c, .store_drift
	xor a
.store_drift
	ldh [hWeatherXTimer], a
.no_drift_step
	bit PETAL_DRIFT_STEP_B_F, b
	jr z, .particles
	ldh a, [hPetalDriftTimerB]
	inc a
	cp SCREEN_WIDTH_PX
	jr c, .store_wide_drift
	xor a
.store_wide_drift
	ldh [hPetalDriftTimerB], a

.particles
	ldh a, [hCurWeather]
	cp OW_WEATHER_RAIN
	; None, harsh sun and overcast have no particles, but under a clear sky a
	; glassy pond mirrors the clouds.
	jp c, RenderPondReflections
	jr z, RenderRain
	cp OW_WEATHER_THUNDERSTORM
	jr z, .thunderstorm
	cp OW_WEATHER_SNOW
	jp z, RenderSnow
	cp OW_WEATHER_SANDSTORM
	jp z, RenderSandstorm
	jp RenderCherryBlossoms

.thunderstorm
	; Roll for lightning (12.5%) each time the timer wraps, about every 19
	; seconds.
	ldh a, [hWeatherYTimer]
	and a
	jr nz, RenderRain
	call Random
	cp 32
	call c, WeatherLightning
	jr RenderRain

; Each drop falls through a 32-pixel cell, splashes at a line based on its X
; seed, then disappears until the cell wraps.
DEF RAIN_SPLASH_CELL EQU 32
DEF RAIN_SPEED EQU 2
; Lengths of a splash frame and of the pause after it.
DEF RAIN_SPLASH_FRAME_PHASES EQU 8
DEF RAIN_GONE_PHASES EQU 8
; On water, a drop makes a ring instead of both.
DEF NUM_RAIN_SPLASH_FRAMES EQU 1
DEF RAIN_SPLASH_PHASES EQU NUM_RAIN_SPLASH_FRAMES * RAIN_SPLASH_FRAME_PHASES
DEF RAIN_RING_TILE EQU WEATHER_TILE + 1 + NUM_RAIN_SPLASH_FRAMES

RenderRain:
	ld a, [wPlayerStepFlags]
	and a
	call z, SetPondCamera
	call SetPondBase
	ld hl, WeatherParticleSeeds
	ld e, 20 ; rain has four extra drops
.loop
	; x = seed - RAIN_SPEED * horizontal timer. Matches the fall speed, so
	; splashes stay where the drop landed.
	ldh a, [hWeatherXTimer]
	ld b, a
	ld a, SCREEN_WIDTH_PX
	sub b
	ld b, a ; b = SCREEN_WIDTH_PX - horizontal timer
	ld a, [hli] ; seed x
	ld d, a ; fixed per-particle salt for splash position and timing
	rept RAIN_SPEED
	add b
	call WrapWeatherX
	endr
	add TILE_WIDTH
	ld c, a ; c = moving OAM x

	; y = seed + RAIN_SPEED * vertical timer (mod screen height)
	ld a, [hli] ; seed y
	ld b, a
	rept RAIN_SPEED
	ldh a, [hWeatherYTimer]
	add b
	call WrapWeatherY
	ld b, a
	endr
	; b = on-screen y (0 .. SCREEN_HEIGHT_PX - 1)

	; Phase 0 is the impact, offset by the X seed.
	ld a, b
	add d
	and RAIN_SPLASH_CELL - 1
	cp RAIN_SPLASH_PHASES + RAIN_GONE_PHASES
	jr nc, .falling

	; Keep the splash on the impact line while it animates.
	ld d, a ; d = phase
	ld a, c
	add d
	ld c, a ; pinned OAM x = moving x + phase
	ld a, b
	sub d
	add 2 * TILE_WIDTH
	ld b, a ; pinned OAM y = band's top line
	call DoesDropHitWater
	jr nc, .ground
	ld a, RAIN_RING_TILE
	jr .got_tile
.ground
	ld a, d
	cp RAIN_SPLASH_PHASES
	jr nc, .next ; already splashed: the drop is spent until it re-seeds
	ld a, WEATHER_TILE + 1
.got_tile
	; tile for this frame
	srl d
	srl d
	srl d
	add d
	ld d, VRAM_BANK_1 | PAL_OW_SILVER
	call AppendWeatherParticle
	ret c
	jr .next

.falling
	; Still on its way down: draw the streak at its moving position.
	ld a, b
	add 2 * TILE_WIDTH
	ld b, a ; OAM y
	ld d, VRAM_BANK_1 | PAL_OW_SILVER
	ld a, WEATHER_TILE
	call AppendWeatherParticle
	ret c
.next
	dec e
	jp nz, .loop
	ret

DoesDropHitWater:
; Carry if a ring at OAM y b, x c is all on water. Preserves bc, de and hl.
	push hl
	push de
	push bc
	inc b
	inc b
	inc c
	call IsWaterAtPoint
	pop bc
	push bc
	jr nc, .done
	ld a, b
	add TILE_WIDTH - 2
	ld b, a
	ld a, c
	add TILE_WIDTH - 2
	ld c, a
	call IsWaterAtPoint
.done
	pop bc
	pop de
	pop hl
	ret

IsWaterOnScreen::
; Carry if the map has water at OAM y b, x c, where a sprite's top left pixel
; would be. Only while the player stands still.
	push bc
	call SetPondCamera
	call SetPondBase
	pop bc
	; fallthrough

IsWaterAtPoint:
; The same, once SetPondBase has run this frame. On any map, not just at ponds.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wGlassyPondBaseX)
	ldh [rSVBK], a
	; de, bc = map pixel y, x, plus 64: the block buffer starts further out
	ld hl, wGlassyPondBaseY
	ld a, b
	call .MapPixel
	push de
	ld hl, wGlassyPondBaseX
	ld a, c
	call .MapPixel
	ld b, d
	ld c, e
	pop de
	pop af
	ldh [rSVBK], a

	; which of the block's 16 tiles
	ld a, e
	and %11000
	srl a
	ld h, a
	ld a, c
	and %11000
	rrca
	rrca
	rrca
	add h
	push af
	; de, bc / 16 = its square on the map
	ld a, e
	and $f0
	or d
	swap a
	ld e, a
	ld a, c
	and $f0
	or b
	swap a
	ld d, a
	call GetBlockLocation
	ld l, [hl]
	ld h, 0
rept 4
	add hl, hl
endr
	pop af
	ld c, a
	ld b, 0
	add hl, bc
	ld d, h
	ld e, l ; de = the tile's place in the blocks
	ld a, [wTilesetAttributesAddress]
	ld c, a
	ld a, [wTilesetAttributesAddress + 1]
	ld b, a
	add hl, bc
	ld a, [wTilesetAttributesBank]
	call GetFarByte
	and VRAM_BANK_1 | PALETTE_MASK
	ld b, a
	and PALETTE_MASK
	cp PAL_BG_WATER
	jr nz, .not_water
	; Waterfalls, buoys, the foam on a beach and snowy trees use that palette
	; too, but nothing that can be surfed on except water.
	push bc
	; the collisions are for each 2x2 tiles: block * 4 + row / 2 * 2 + column / 2
	ld h, d
	ld l, e
	srl h
	rr l
	srl h
	rr l
	ld a, l
	and %11111100
	ld l, a
	bit 3, e
	jr z, .upper
	set 1, l
.upper
	bit 1, e
	jr z, .left
	inc l
.left
	ld a, [wTilesetCollisionAddress]
	ld c, a
	ld a, [wTilesetCollisionAddress + 1]
	ld b, a
	add hl, bc
	ld a, [wTilesetCollisionBank]
	call GetFarByte
	pop bc
	cp COLL_WATER
	jr z, .water
	; Fountains and the National Park's ponds can't be surfed on.
	bit OAM_TILE_BANK, b
	jr nz, .not_water
	ld h, d
	ld l, e
	ld a, [wTilesetBlocksAddress]
	ld c, a
	ld a, [wTilesetBlocksAddress + 1]
	ld b, a
	add hl, bc
	ld a, [wTilesetBlocksBank]
	call GetFarByte
	cp $14 ; the water tile of every tileset
	jr z, .water
.not_water
	and a
	ret
.water
	scf
	ret

.MapPixel:
; de = a + 64 - [hl]
	add 64
	sub [hl]
	ld e, a
	inc hl
	ld a, 0
	sbc [hl]
	ld d, a
	ret

RenderSnow:
	ld hl, WeatherParticleSeeds
	ld e, 16
.loop
	; Small eight-pixel horizontal drift, one-pixel vertical fall.
	ld a, [hli]
	ld c, a
	ldh a, [hWeatherXTimer]
	and 7
	add c
	call WrapWeatherX
	add TILE_WIDTH
	ld c, a
	ld a, [hli]
	ld b, a
	ldh a, [hWeatherYTimer]
	add b
	call WrapWeatherY
	add 2 * TILE_WIDTH
	ld b, a
	ld d, VRAM_BANK_1 | PAL_OW_SILVER
	ld a, WEATHER_TILE
	call AppendWeatherParticle
	ret c
	dec e
	jr nz, .loop
	ret

RenderSandstorm:
	ld hl, WeatherParticleSeeds
	ld e, 16
.loop
	; Fast diagonal movement across exposed rocky ground.
	ld a, [hli]
	ld c, a
	rept 4
	ldh a, [hWeatherXTimer]
	add c
	call WrapWeatherX
	ld c, a
	endr
	ld a, c
	add TILE_WIDTH
	ld c, a
	ld a, [hli]
	ld b, a
	rept 2
	ldh a, [hWeatherYTimer]
	add b
	call WrapWeatherY
	ld b, a
	endr
	ld a, b
	add 2 * TILE_WIDTH
	ld b, a
	ld d, VRAM_BANK_1 | PAL_OW_BROWN
	ld a, WEATHER_TILE
	call AppendWeatherParticle
	ret c
	dec e
	jr nz, .loop
	ret

RenderCherryBlossoms:
; The params byte picks the timers a petal uses, for varied speeds and angles.
	ld hl, CherryBlossomSeeds
.loop
	ld a, [hli] ; params
	ld c, a

	; y = seed + the fall timers used
	ld a, [hli] ; seed y
	ld b, a
	bit PETAL_FALL_2_F, c
	jr z, .add_slow_fall
	ldh a, [hPetalFallTimerB]
	add b
	call WrapWeatherY
	ld b, a
	bit PETAL_FALL_3_F, c
	jr z, .fall_done
.add_slow_fall
	ldh a, [hWeatherYTimer]
	add b
	call WrapWeatherY
	ld b, a
.fall_done
	ld a, b
	add 2 * TILE_WIDTH
	ld b, a

	; Params bits 0-1 offset the rotation, and another bit reverses it.
	ldh a, [hVBlankCounter]
rept 3 ; / PETAL_SPIN_FRAMES
	rrca
endr
	bit PETAL_REVERSE_F, c
	jr z, .tumble_forward
	cpl ; walks the frames backwards through the cycle
.tumble_forward
	add c ; only the phase bits survive the mask below
	and NUM_PETAL_FRAMES - 1
	add WEATHER_TILE
	push af ; the tile, while c is still the params byte

	; x = seed - the drift timers used
	ld a, [hli] ; seed x
	ld e, a
	ldh a, [hWeatherXTimer]
	ld d, a
	ld a, SCREEN_WIDTH_PX
	sub d
	add e
	call WrapWeatherX
	ld e, a
	bit PETAL_DRIFT_2_F, c
	jr z, .no_wider_drift
	ldh a, [hPetalDriftTimerB]
	ld d, a
	ld a, SCREEN_WIDTH_PX
	sub d
	add e
	call WrapWeatherX
	ld e, a
.no_wider_drift
	ld a, e
	add TILE_WIDTH
	ld c, a

	pop af ; tile
	ld d, VRAM_BANK_1 | PAL_OW_PINK
	call AppendWeatherParticle
	ret c
	ld a, l
	cp LOW(CherryBlossomSeedsEnd)
	jr nz, .loop
	ret

WrapWeatherX:
; Correct the discarded 256 when the caller's addition overflowed.
	jr nc, .in_range
	add 256 - SCREEN_WIDTH_PX
.in_range
	cp SCREEN_WIDTH_PX
	ret c
	sub SCREEN_WIDTH_PX
	ret

WrapWeatherY:
	jr nc, .in_range
	add 256 - SCREEN_HEIGHT_PX
.in_range
	cp SCREEN_HEIGHT_PX
	ret c
	sub SCREEN_HEIGHT_PX
	ret

; Cloud reflections on glassy ponds (engine/tilesets/glassy_pond.asm).
; Each pond has a repeating schedule of clouds crossing a lane
; (data/maps/glassy_pond_clouds.asm).
; They are drawn behind the background, so they only show on color 0, the open
; water. Columns that would pass the banks are left out.
; SetPondCamera keeps them fixed to the map while the screen scrolls.
DEF POND_CLOUD_TICK_FRAMES EQU 4
DEF POND_CLOUD_CYCLE_MINUTES EQU 6
DEF POND_CLOUD_CYCLE EQU POND_CLOUD_CYCLE_MINUTES * 60 * 60 / POND_CLOUD_TICK_FRAMES ; ticks
DEF POND_CLOUD_MAX_TICKS EQU 512 ; no pass is longer than this
DEF POND_CLOUD_FLIP EQU 1 << 7 ; in the speed byte
DEF POND_CLOUD_SPEED_MASK EQU %11111 ; pixels every 16 ticks
	assert 60 % POND_CLOUD_CYCLE_MINUTES == 0, "the cloud schedule must line up again every hour"
	assert POND_CLOUD_MAX_TICKS == $200

PondReflectionsShowing:
; Carry if this is a glassy pond with a clear sky. Preserves bc and de.
	ldh a, [hCurWeather]
	cp OW_WEATHER_OVERCAST
	ret nc
	farcall IsGlassyPondMap
	ret

RenderPondReflections:
	call PondReflectionsShowing
	ret nc
	ld a, [wPlayerStepFlags]
	and a
	call z, SetPondCamera
	call SetPondBase
	; Draw what has its tiles in VRAM (see AnimatePondSky), if it's the right one.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPondSky)
	ldh [rSVBK], a
	ld a, [wPondSky]
	ld b, a
	pop af
	ldh [rSVBK], a
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	cp NITE_F
	jr nz, .day
	ld a, b
	cp POND_SKY_CLOUDS
	ret z
	jp RenderPondStars
.day
	ld a, b
	cp POND_SKY_CLOUDS
	ret nz
	ld hl, PondCloudLanes
	call GetPondTable
	ret nc
	push hl
	call GetPondCloudTicks
	pop hl
.pass
; pond_cloud: dw start tick, dw lane left edge x, dw cloud top y,
; db lane width, db speed (| POND_CLOUD_FLIP)
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	and c
	inc a
	ret z ; dw -1: end
	push de
	push hl
	; ticks since this pass started
	ld a, e
	sub c
	ld l, a
	ld a, d
	sbc b
	ld h, a
	jr nc, .got_ticks
	ld bc, POND_CLOUD_CYCLE
	add hl, bc ; it started before the cycle came round
.got_ticks
	ld a, h
	cp HIGH(POND_CLOUD_MAX_TICKS)
	jr nc, .next ; long gone, or yet to come
	ld b, h
	ld c, l
	pop hl
	push hl
	ld de, 5
	add hl, de
	ld a, [hl]
	and POND_CLOUD_SPEED_MASK
	ld hl, 0
.speed
	add hl, bc
	dec a
	jr nz, .speed
	; position along the lane = ticks * speed / 16
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	ld a, h
	and a
	jr nz, .next
	ld e, l
	pop hl
	push hl
	inc hl
	inc hl
	inc hl
	inc hl
	ld d, [hl] ; lane width
	ld a, d
	sub TILE_WIDTH
	cp e
	jr c, .next ; gone under the right bank
	pop hl
	push hl
	call .Place
	pop hl
	push hl
	ld de, 5
	add hl, de
	ld a, [hl]
	call .Draw
.next
	pop hl
	ld de, 6
	add hl, de
	pop de
	jr .pass

.Place:
; hl = lane left edge x, cloud top y; d = lane width, e = position.
; Returns the OAM x of both columns in hFFBF and hFFC0, and the OAM y of both
; rows in hFFC1 and hFFC2 (0 = hidden).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wGlassyPondBaseX)
	ldh [rSVBK], a
	ld a, [hli]
	add e
	ld c, a
	ld a, [hli]
	adc 0
	ld b, a
	push hl
	ld hl, -4
	add hl, bc
	ld a, [wGlassyPondBaseX]
	ld c, a
	ld a, [wGlassyPondBaseX + 1]
	ld b, a
	add hl, bc ; OAM x of the left column
	xor a
	ldh [hFFBF], a
	ldh [hFFC0], a
	ld a, e
	cp 4
	jr c, .no_left ; still reaching out past the left bank
	call .OnScreenX
	ldh [hFFBF], a
.no_left
	ld bc, TILE_WIDTH
	add hl, bc
	ld a, d
	sub 12
	cp e
	jr c, .no_right ; reaching out past the right bank
	call .OnScreenX
	ldh [hFFC0], a
.no_right
	pop hl
	ld a, [hli]
	ld c, a
	ld b, [hl]
	ld a, [wGlassyPondBaseY]
	add c
	ld l, a
	ld a, [wGlassyPondBaseY + 1]
	adc b
	ld h, a ; OAM y of the top row
	call .OnScreenY
	ldh [hFFC1], a
	ld bc, TILE_WIDTH
	add hl, bc
	call .OnScreenY
	ldh [hFFC2], a
	pop af
	ldh [rSVBK], a
	ret

.OnScreenX:
; a = l if OAM x hl is on screen, else 0
	ld a, h
	and a
	jr nz, .off
	ld a, l
	cp SCREEN_WIDTH_PX + TILE_WIDTH
	ret c
.off
	xor a
	ret

.OnScreenY:
; a = l if OAM y hl is on screen, else 0
	ld a, h
	and a
	jr nz, .off
	ld a, l
	cp SCREEN_HEIGHT_PX + 2 * TILE_WIDTH
	jr nc, .off
	cp TILE_WIDTH + 1
	jr c, .off
	ret

.Draw:
; a = speed byte: POND_CLOUD_FLIP mirrors the cloud
	ld e, VRAM_BANK_1 | PAL_OW_PINK | PRIORITY
	and POND_CLOUD_FLIP
	jr z, .facing
	ld e, VRAM_BANK_1 | PAL_OW_PINK | PRIORITY | X_FLIP
	ld a, 1 ; the columns swap tiles
.facing
	push af
	ldh a, [hFFC1]
	ld b, a
	ldh a, [hFFBF]
	ld c, a
	pop af
	push af
	add WEATHER_TILE ; top left
	call .Piece
	ldh a, [hFFC0]
	ld c, a
	pop af
	push af
	xor 1
	add WEATHER_TILE ; top right
	call .Piece
	ldh a, [hFFC2]
	ld b, a
	ldh a, [hFFBF]
	ld c, a
	pop af
	push af
	add WEATHER_TILE + 2 ; bottom left
	call .Piece
	ldh a, [hFFC0]
	ld c, a
	pop af
	xor 1
	add WEATHER_TILE + 2 ; bottom right
	; fallthrough
.Piece:
; tile a at OAM y b, x c with attributes e, unless y or x is 0
	ld d, a
	ld a, b
	and a
	ret z
	ld a, c
	and a
	ret z
	ld a, d
	ld d, e
	jp AppendWeatherParticle

; The cushion crosses into the BG tiles containing the wooden legs.
; Use one idle weather tile behind the patrons for the shaded upholstery.
ShucksCushionGFX:
	dw `00112200
	dw `11122222
	dw `12222222
	dw `22222223
	dw `32222333
	dw `00333300
	dw 0, 0

RenderShucksCushions:
	ld a, [wPlayerStepFlags]
	and a
	call z, SetPondCamera
	call SetPondBase
	ldh a, [rSVBK]
	push af
	ld a, BANK(wGlassyPondBaseX)
	ldh [rSVBK], a
	ld hl, wGlassyPondBaseY
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, 4 * 16 + 5
	add hl, de
	call RenderPondReflections.OnScreenY
	ld b, a
	ld hl, wGlassyPondBaseX
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop af
	ldh [rSVBK], a
	ld a, b
	and a
	ret z
	; Start with the empty stool on the right, then x = 5, 3, 1.
	ld de, 7 * 16 + 4
	add hl, de
	; Even the rightmost stool is within 256 pixels of the left edge
	; at the western map boundary. A negative position is offscreen.
	ld a, h
	and a
	ret nz
	ld e, 4
.loop
	ld a, l
	and a
	ret z
	cp SCREEN_WIDTH_PX + TILE_WIDTH
	jr nc, .next
	ld c, a
	ld a, [wVramState]
	bit 6, a
	jr z, .draw
	push hl
	push bc
	call .CheckWindow
	pop bc
	pop hl
	jr nc, .next
.draw
	ld d, VRAM_BANK_1 | PAL_OW_ROCK
	ld a, WEATHER_TILE
	call AppendWeatherParticle
	ret c
.next
	ld a, l
	sub 32
	ret c
	ld l, a
	dec e
	jr nz, .loop
	ret

.CheckWindow:
; Like map objects, don't draw over text or menus. The stool spans two
; columns and two rows in the stationary window tilemap.
	ld a, c
	sub TILE_WIDTH + 4
	srl a
	srl a
	srl a
	ld c, a
	ld a, b
	sub 2 * TILE_WIDTH + 5
	srl a
	srl a
	srl a
	ld b, a
	call Coord2Tile
	call .CheckRow
	ret nc
	ld bc, SCREEN_WIDTH - 1
	add hl, bc
.CheckRow:
	ld a, [hli]
	cp FIRST_REGULAR_TEXT_CHAR
	ret nc
	ld a, [hl]
	cp FIRST_REGULAR_TEXT_CHAR
	ret

; The stars that glassy ponds reflect at night
; (data/maps/glassy_pond_stars.asm). They are behind the background too.
DEF POND_STAR_FLARES EQU 1 << 7 ; sparkles now and then
DEF POND_STAR_FADES  EQU 1 << 6 ; is faint at times
DEF POND_STAR_PHASE_MASK EQU %111111
DEF POND_STAR_DOT_TILE     EQU WEATHER_TILE
DEF POND_STAR_FAINT_TILE   EQU WEATHER_TILE + 1
DEF POND_STAR_SPARKLE_TILE EQU WEATHER_TILE + 2 ; small, large

RenderPondStars:
; b = wPondSky. SetPondBase has run.
	push bc
	call GetPondCloudTicks
	ld a, e
	pop bc
	push af
	push bc
	; hFFBF-hFFC2 = wGlassyPondBaseX, wGlassyPondBaseY
	ldh a, [rSVBK]
	push af
	ld a, BANK(wGlassyPondBaseX)
	ldh [rSVBK], a
	ld hl, wGlassyPondBaseX
	ld a, [hli]
	ldh [hFFBF], a
	ld a, [hli]
	ldh [hFFC0], a
	ld a, [hli]
	ldh [hFFC1], a
	ld a, [hl]
	ldh [hFFC2], a
	pop af
	ldh [rSVBK], a
	pop bc
	push bc
	ld a, b
	cp POND_SKY_SHOOTING_STAR
	call z, RenderShootingStar
	call TryShootingStar
	ld hl, PondStars
	call GetPondTable
	pop bc
	pop de ; d = ticks
	ret nc
	ld e, b ; wPondSky
.star
; pond_star: dw x, dw y, db kind | phase
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	and c
	inc a
	ret z ; dw -1: end
	ldh a, [hFFBF]
	add c
	ld c, a
	ldh a, [hFFC0]
	adc b
	ld b, a ; bc = OAM x
	ldh a, [hFFC1]
	add [hl]
	inc hl
	push af
	ldh a, [hFFC2]
	jr nc, .no_carry
	inc a
.no_carry
	add [hl]
	inc hl
	jr nz, .off_screen
	; b = the high byte of the OAM x
	ld a, b
	and a
	jr nz, .off_screen
	ld a, c
	cp SCREEN_WIDTH_PX + TILE_WIDTH
	jr nc, .off_screen
	pop af
	cp SCREEN_HEIGHT_PX + 2 * TILE_WIDTH
	jr nc, .next
	cp TILE_WIDTH + 1
	jr c, .next
	ld b, a ; OAM y
	call .GetTile
	jr c, .next
	push de
	ld d, VRAM_BANK_1 | PAL_OW_PINK | PRIORITY
	call AppendWeatherParticle
	pop de
	ret c
.next
	inc hl
	jr .star
.off_screen
	pop af
	jr .next

.GetTile:
; a = the tile for the star at hl, or carry to leave it out this frame
	bit 7, [hl]
	jr nz, .flares
	bit 6, [hl]
	ld a, POND_STAR_DOT_TILE
	ret z
	; Faint for a third of the time.
	call .GetTime
	add a ; 64 ticks
	cp 88
	ld a, POND_STAR_DOT_TILE
	ret nc
	ld a, e
	cp POND_SKY_SHOOTING_STAR
	jr z, .flicker
	and a
	ld a, POND_STAR_FAINT_TILE
	ret
.flicker
	; Its tile isn't loaded, but half the frames look faint too.
	ldh a, [hVBlankCounter]
	rrca
	ld a, POND_STAR_DOT_TILE
	ret
.flares
	ld a, e
	cp POND_SKY_SHOOTING_STAR
	ld a, POND_STAR_DOT_TILE
	jr z, .no_carry_return
	call .GetTime
	cp .FlareTilesEnd - .FlareTiles
	ld a, POND_STAR_DOT_TILE
	ret nc
	call .GetTime
	push hl
	add LOW(.FlareTiles)
	ld l, a
	adc HIGH(.FlareTiles)
	sub l
	ld h, a
	ld a, [hl]
	pop hl
.no_carry_return
	and a
	ret

.GetTime:
; a = ticks into the star's cycle of 128
	ld a, [hl]
	and POND_STAR_PHASE_MASK
	add a
	add d
	and %1111111
	ret

.FlareTiles:
; for each tick (4 frames)
	db POND_STAR_SPARKLE_TILE
	db POND_STAR_SPARKLE_TILE + 1
	db POND_STAR_SPARKLE_TILE + 1
	db POND_STAR_SPARKLE_TILE + 1
	db POND_STAR_SPARKLE_TILE
.FlareTilesEnd:

; Very rarely, a shooting star crosses Gramps' lake on Route 45: down and to the
; left, two pixels a frame, from one bank to the other. The shadows of the banks
; hide where it comes from and goes.
; Once in 5 minutes or so, and never within 2 minutes of the last one.
DEF SHOOTING_STAR_REST EQU 28 ; times 256 frames, at most SHOOTING_STAR_REST_MASK
DEF SHOOTING_STAR_REST_MASK EQU (1 << 7) - 1
DEF SHOOTING_STAR_CHANCE EQU 6 ; out of 256, every 256 frames after that
DEF SHOOTING_STAR_LEFT   EQU 21 * TILE_WIDTH ; the shadows at either end (map x)
DEF SHOOTING_STAR_RIGHT  EQU 30 * TILE_WIDTH
DEF SHOOTING_STAR_TOP    EQU 157 * TILE_WIDTH ; the one at the top (map y)
DEF SHOOTING_STAR_START_X EQU SHOOTING_STAR_RIGHT + TILE_WIDTH
DEF SHOOTING_STAR_START_Y EQU SHOOTING_STAR_TOP + 1
DEF SHOOTING_STAR_TILE EQU WEATHER_TILE + 1 ; head, two pieces of the tail
DEF SHOOTING_STAR_FRAMES EQU (SHOOTING_STAR_START_X + 3 * TILE_WIDTH - SHOOTING_STAR_LEFT) / 2 + 24 ; with the dust

TryShootingStar:
; Roll for a shooting star each time hVBlankCounter wraps.
	ld a, [wMapGroup]
	cp GROUP_ROUTE_45
	ret nz
	ld a, [wMapNumber]
	cp MAP_ROUTE_45
	ret nz
	ldh a, [hVBlankCounter]
	and 1 << 7
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wShootingStarClock)
	ldh [rSVBK], a
	ld hl, wShootingStarClock
	ld c, [hl]
	ld a, c
	and SHOOTING_STAR_REST_MASK
	or b
	ld [hl], a
	ld a, c
	cp 1 << 7
	jr c, .no_roll ; it didn't wrap
	bit 7, b
	jr nz, .no_roll ; it didn't wrap
	; There's always a while between two of them.
	and SHOOTING_STAR_REST_MASK
	jr z, .rested
	dec [hl]
.no_roll
	pop af
	ldh [rSVBK], a
	ret

.rested
	ld a, [wShootingStarState]
	ld l, a
	pop af
	ldh [rSVBK], a
	ld a, l
	and a
	ret nz ; there is one already
	; Only if there's someone to see it: the middle of the lake must be on screen.
	ldh a, [hFFC1]
	add LOW(SHOOTING_STAR_TOP + 24)
	ld l, a
	ldh a, [hFFC2]
	adc HIGH(SHOOTING_STAR_TOP + 24)
	ret nz
	ld a, l
	cp SCREEN_HEIGHT_PX
	ret nc
	ldh a, [hFFBF]
	add LOW((SHOOTING_STAR_LEFT + SHOOTING_STAR_RIGHT) / 2)
	ld l, a
	ldh a, [hFFC0]
	adc HIGH((SHOOTING_STAR_LEFT + SHOOTING_STAR_RIGHT) / 2)
	ret nz
	ld a, l
	cp SCREEN_WIDTH_PX
	ret nc
	call Random
	cp SHOOTING_STAR_CHANCE
	ret nc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wShootingStarClock)
	ldh [rSVBK], a
	ld a, SHOOTING_STAR_REST ; hVBlankCounter just wrapped, so bit 7 is clear
	ld [wShootingStarClock], a
	pop af
	ldh [rSVBK], a
	; fallthrough

StartShootingStar::
; It starts once AnimatePondSky has loaded its tiles.
	ld b, SHOOTING_STAR_WAITING
SetShootingStarState:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wShootingStarState)
	ldh [rSVBK], a
	ld a, b
	ld [wShootingStarState], a
	pop af
	ldh [rSVBK], a
	ret

RenderShootingStar:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wShootingStarState)
	ldh [rSVBK], a
	ld a, [wShootingStarState]
	ld b, a
	ld a, [wShootingStarStart]
	ld c, a
	pop af
	ldh [rSVBK], a
	ld a, b
	cp SHOOTING_STAR_FLYING
	ret nz
	ldh a, [hVBlankCounter]
	sub c
	ld e, a ; frames
	cp SHOOTING_STAR_FRAMES
	jr c, .fly
	ld b, SHOOTING_STAR_NONE
	jr SetShootingStarState

.fly
	; its head, then the tail behind it
	ld d, SHOOTING_STAR_TILE
	xor a
.part
	push af
	; frames ago that the head was here
	add a
	add a
	ld b, a
	ld a, e
	sub b
	jr c, .not_yet
	call .Draw
.not_yet
	pop af
	inc d
	inc a
	cp 3
	jr c, .part

	; specks of dust stay behind for a moment
	ld hl, .Dust
	ld d, POND_STAR_DOT_TILE
.dust
	ld a, [hli]
	cp -1
	ret z
	ld b, a ; when the head was here
	ld c, [hl] ; how far up or down it is
	inc hl
	ld a, e
	sub b
	sub 6
	jr c, .dust
	cp 26
	jr nc, .dust
	; it flickers: a faint dot
	add b
	rrca
	jr c, .dust
	ld a, b
	push hl
	ld h, c
	call .DrawAt
	pop hl
	jr .dust

.Dust:
; frame, offset
	db 11, -3
	db 18,  2
	db 25, -3
	db 32,  2
	db -1

.Draw:
; Tile d where the head was after a frames
	ld h, 0
.DrawAt:
; h = offset down
	push de
	push hl
	ld e, a
	; map x = start - 2 * a. It must be on the water or its shadows.
	ld a, SHOOTING_STAR_START_X
	assert SHOOTING_STAR_START_X < $100
	sub e
	sub e
	cp SHOOTING_STAR_LEFT
	jr c, .hidden
	cp SHOOTING_STAR_RIGHT - TILE_WIDTH + 1
	jr nc, .hidden
	ld c, a
	ldh a, [hFFBF]
	add c
	ld c, a
	ldh a, [hFFC0]
	adc 0
	jr nz, .hidden
	ld a, c
	cp SCREEN_WIDTH_PX + TILE_WIDTH
	jr nc, .hidden
	; map y = start + a + offset
	pop hl
	push hl
	ld a, h
	add e
	assert SHOOTING_STAR_START_Y - 3 >= 0
	ld l, a
	ld h, 0
	push bc
	ld bc, SHOOTING_STAR_START_Y
	add hl, bc
	ldh a, [hFFC1]
	ld c, a
	ldh a, [hFFC2]
	ld b, a
	add hl, bc
	pop bc
	ld a, h
	and a
	jr nz, .hidden
	ld a, l
	cp SCREEN_HEIGHT_PX + 2 * TILE_WIDTH
	jr nc, .hidden
	ld b, a
	ld a, d
	ld d, VRAM_BANK_1 | PAL_OW_PINK | PRIORITY
	call AppendWeatherParticle
.hidden
	pop hl
	pop de
	ret

SetPondCamera:
; wGlassyPondCamera = wPlayerBGMapOffset + 16 * wX/YCoord. Call only while
; the player stands still (see above).
	ld a, [wXCoord]
	swap a
	and $f0
	ld b, a
	ld a, [wPlayerBGMapOffsetX]
	add b
	ld b, a
	ld a, [wYCoord]
	swap a
	and $f0
	ld c, a
	ld a, [wPlayerBGMapOffsetY]
	add c
	ld c, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wGlassyPondCamera)
	ldh [rSVBK], a
	ld a, b
	ld [wGlassyPondCamera], a
	ld a, c
	ld [wGlassyPondCamera + 1], a
	pop af
	ldh [rSVBK], a
	ret

SetPondBase:
; wGlassyPondBaseX/Y = OAM x and y of map pixel (0, 0) this frame
	ldh a, [rSVBK]
	push af
	ld a, [wXCoord]
	ld d, a
	ld a, [wPlayerBGMapOffsetX]
	ld e, a
	push de
	ld a, [wYCoord]
	ld d, a
	ld a, [wPlayerBGMapOffsetY]
	ld e, a
	ld a, BANK(wGlassyPondCamera)
	ldh [rSVBK], a
	ld a, [wGlassyPondCamera + 1]
	ld c, a
	ld b, 64 + 2 * TILE_WIDTH ; OAM y of the top of the player's square
	call .Axis
	ld a, l
	ld [wGlassyPondBaseY], a
	ld a, h
	ld [wGlassyPondBaseY + 1], a
	pop de
	ld a, [wGlassyPondCamera]
	ld c, a
	ld b, 64 + TILE_WIDTH ; OAM x of the left of the player's square
	call .Axis
	ld a, l
	ld [wGlassyPondBaseX], a
	ld a, h
	ld [wGlassyPondBaseX + 1], a
	pop af
	ldh [rSVBK], a
	ret

.Axis:
; hl = b + (e + 16 * d - c) - 16 * d, with a signed difference
	ld a, d
	swap a
	and $f0
	add e
	sub c
	ld l, a
	ld h, 0
	bit 7, a
	jr z, .add_player
	dec h
.add_player
	ld a, l
	add b
	ld l, a
	ld a, h
	adc 0
	ld h, a
	ld a, d
	swap a
	ld d, a
	and $0f
	ld e, a ; high byte of 16 * coord
	ld a, d
	and $f0 ; low byte
	ld d, a
	ld a, l
	sub d
	ld l, a
	ld a, h
	sbc e
	ld h, a
	ret

GetPondCloudTicks:
; de = ticks into the cloud cycle, from the game clock
	ld a, [wGameTimeMinutes]
.minutes
	sub POND_CLOUD_CYCLE_MINUTES
	jr nc, .minutes
	add POND_CLOUD_CYCLE_MINUTES
	ld l, a
	ld h, 0
	ld d, h
	ld e, l
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl ; * 16
	ld a, l
	sub e
	ld l, a
	ld a, h
	sbc d
	ld h, a ; * 15
	add hl, hl
	add hl, hl ; * 60
	ld a, [wGameTimeSeconds]
	ld e, a
	ld d, 0
	add hl, de ; seconds into the cycle
	ld d, h
	ld e, l
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld a, l
	sub e
	ld l, a
	ld a, h
	sbc d
	ld h, a ; * 15 ticks a second
	ld a, [wGameTimeFrames]
	srl a
	srl a ; / POND_CLOUD_TICK_FRAMES
	ld e, a
	ld d, 0
	add hl, de
	ld d, h
	ld e, l
	ret
	assert POND_CLOUD_TICK_FRAMES == 4 && 60 / POND_CLOUD_TICK_FRAMES == 15

GetPondTable:
; hl = this map's entry in table hl, with carry, if it has one
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
.loop
	ld a, [hli]
	cp -1
	ret z ; nc
	cp b
	ld a, [hli]
	jr nz, .skip
	cp c
	jr nz, .skip
	ld a, [hli]
	ld h, [hl]
	ld l, a
	scf
	ret
.skip
	inc hl
	inc hl
	jr .loop

ApplyPondCloudPalette:
; Use the pink OBJ palette for the reflections (see OBJCOLOR_WEATHER).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wTimeOfDayPal)
	ldh [rSVBK], a
	call PondReflectionsShowing
	jr nc, .done
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	ld b, a
	add a
	add b
	add a ; 3 colours a time of day
	ld e, a
	ld d, 0
	ld hl, PondSkyPals
	add hl, de
	ld a, BANK(wOBPals2)
	ldh [rSVBK], a
	ld de, wOBPals2 + PAL_OW_PINK * PALETTE_SIZE + 1 * PAL_COLOR_SIZE
	ld c, 3 * PAL_COLOR_SIZE
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .loop
.done
	pop af
	ldh [rSVBK], a
	ret

PondSkyPals:
; clouds: lit rim, body, shaded underside (it shows on top: it is a reflection)
; stars: bright, soft, faint
	RGB 28, 31, 27,  26, 26, 31,  22, 22, 31 ; morn
	RGB 27, 31, 27,  26, 26, 31,  22, 22, 31 ; day
	RGB 30, 30, 31,  21, 21, 30,  15, 15, 26 ; nite
	RGB 31, 26, 22,  27, 21, 26,  22, 17, 25 ; dusk

MACRO pond_cloud
; start tick, lane left edge x, cloud top y, lane width, speed (| POND_CLOUD_FLIP)
	assert (\1) < POND_CLOUD_CYCLE
	assert 12 <= (\4) && (\4) < 256
	assert ((\5) & POND_CLOUD_SPEED_MASK) != 0
	assert ((\4) - 8) * 16 / ((\5) & POND_CLOUD_SPEED_MASK) < POND_CLOUD_MAX_TICKS, "pond_cloud: too slow for its lane"
	dw \1, \2, \3
	db \4, \5
ENDM

INCLUDE "data/maps/glassy_pond_clouds.asm"

MACRO pond_star
; x, y of its center on the map, POND_STAR_* | phase (0-63)
	dw (\1) - 3, (\2) - 3
	db \3
ENDM

INCLUDE "data/maps/glassy_pond_stars.asm"

AppendWeatherParticle:
; a = tile, b = OAM y, c = OAM x, d = attributes
; Carry if the OAM budget is used up. Preserves hl.
	push hl
	push af ; stash the tile id for the write below

; Skip particles that would cover the speech text box. No carry, so the others
; are still drawn.
	ld a, [wVramState]
	bit VRAMSTATE_TEXTBOX_DRAWN_F, a
	jr z, .not_behind_textbox
	ld a, b
	cp SPEECH_TEXTBOX_CLIP_Y
	jr nc, .clipped
.not_behind_textbox

; Same for "Keep fishing?"'s yes/no box.
	ld a, [wVramState]
	bit VRAMSTATE_FISHING_F, a
	jr z, .no_yes_no_box
	ld a, [wWindowStackSize]
	and a
	jr z, .no_yes_no_box
	ld a, c
	cp YES_NO_BOX_CLIP_X
	jr c, .no_yes_no_box
	ld a, b
	cp YES_NO_BOX_CLIP_Y
	jr nc, .clipped
.no_yes_no_box

; Same for the map name sign.
	ld a, [wLandmarkSignTimer]
	and a
	jr z, .no_location_sign
	ldh a, [hWY]
	cp MAP_NAME_SIGN_WINDOW_Y
	jr nz, .no_location_sign
	ld a, b
	cp MAP_NAME_SIGN_CLIP_Y
	jr nc, .clipped
.no_location_sign

	ld a, [wVramState]
	bit 1, a
	jr z, .full_budget
	ldh a, [hUsedSpriteIndex]
	cp 28 * SPRITEOAMSTRUCT_LENGTH
	jr nc, .full
	jr .append
.full_budget
	ldh a, [hUsedSpriteIndex]
	cp LOW(wVirtualOAMEnd)
	jr nc, .full
.append
	ld l, a
	ld h, HIGH(wVirtualOAM)
	ld [hl], b
	inc l
	ld [hl], c
	inc l
	pop af ; a = tile id
	ld [hl], a
	inc l
	ld [hl], d
	inc l
	ld a, l
	ldh [hUsedSpriteIndex], a
	pop hl
	and a
	ret
.full
	pop af ; discard stashed tile id
	pop hl
	scf
	ret

.clipped
	pop af ; discard stashed tile id
	pop hl
	and a ; not out of OAM, just out of sight
	ret

WeatherLightning:
	push af
	push bc
	push de
	push hl

	ld de, SFX_THUNDER
	call PlaySFX

	ldh a, [hCGB]
	and a
	jr z, .dmg

	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals2)
	ldh [rSVBK], a
	ld hl, wBGPals2
	ld c, 8 palettes ; BG and OBJ buffers are contiguous
.white_loop
	ld a, LOW(PALRGB_WHITE)
	ld [hli], a
	ld a, HIGH(PALRGB_WHITE)
	ld [hli], a
	dec c
	jr nz, .white_loop
	pop af
	ldh [rSVBK], a
	ld a, 1
	ldh [hCGBPalUpdate], a
	jr .show

.dmg
	xor a ; all four shades map to white
	ldh [rBGP], a
	ldh [rOBP0], a
	ldh [rOBP1], a
.show
	call DelayFrame
	farcall _UpdateTimePals

	pop hl
	pop de
	pop bc
	pop af
	ret

ApplyWeatherTint::
; Darken the map's BG palettes to 75% for overcast, rain and thunderstorms, or
; brighten and warm them for harsh sunlight. Palette 7 is for text.
	push af
	push bc
	push de
	push hl

	ldh a, [hCGB]
	and a
	jp z, .done
	ldh a, [hCurWeather]
	cp OW_WEATHER_HARSH_SUN
	jr z, .tint_map
	cp OW_WEATHER_OVERCAST
	jp c, .done
	cp OW_WEATHER_CHERRY_BLOSSOMS
	jp z, .done
	cp OW_WEATHER_SNOW
	jp nc, .done
.tint_map

	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals2)
	ldh [rSVBK], a
	ld hl, wBGPals2
	ld c, 7 * NUM_PAL_COLORS
.color_loop
	ld a, [hli]
	ld e, a ; RGB555 low byte
	ld d, [hl] ; RGB555 high byte
	push bc

	; b = red, e = green, c = blue
	ld a, d
	srl a
	srl a
	and %00011111
	ld c, a
	ld a, e
	and %00011111
	ld b, a
	ld a, e
	and %11100000
	swap a
	srl a
	ld e, a
	ld a, d
	and %00000011
	add a
	add a
	add a
	or e
	ld e, a

	ldh a, [hCurWeather]
	cp OW_WEATHER_HARSH_SUN
	jp z, .sun_color

	; Overcast, rain, thunderstorm: every component gives up a quarter.
	ld a, c
	srl a
	srl a
	ld d, a
	ld a, c
	sub d
	ld c, a

	ld a, b
	srl a
	srl a
	ld d, a
	ld a, b
	sub d
	ld b, a

	ld a, e
	srl a
	srl a
	ld d, a
	ld a, e
	sub d
	ld e, a
	jp .repack

.sun_color
	; hl = this color's high byte. Its low bits tell which of the palette's four
	; colors it is. Color 0 is the highlight.
	ld a, l
	dec a
	and PALETTE_SIZE - 2
	jp nz, .sun_shadow

	; Highlight: move each channel part of the way to white, red the most.
	ld a, 31 ; a full RGB555 component
	sub b
	ld d, a
rept SUN_HILIGHT_RED_SHIFT
	srl d
endr
rept SUN_HILIGHT_LIFT_SHIFT
	srl a
endr
	add d
	add b
	ld b, a

	ld a, 31 ; a full RGB555 component
	sub e
rept SUN_HILIGHT_LIFT_SHIFT
	srl a
endr
	add e
	ld e, a

	ld a, 31 ; a full RGB555 component
	sub c
rept SUN_HILIGHT_LIFT_SHIFT
	srl a
endr
	add c
	ld c, a
	jp .repack

.sun_shadow
	; Other colors lose blue and a little green.
	ld a, c
rept SUN_SHADOW_BLUE_SHIFT
	srl a
endr
	ld d, a
	ld a, c
	sub d
	ld c, a

	ld a, e
rept SUN_SHADOW_GREEN_SHIFT
	srl a
endr
	ld d, a
	ld a, e
	sub d
	ld e, a

.repack
	; Reassemble the RGB555 color.
	ld a, e
	and %00000111
	swap a
	add a
	or b
	dec hl
	ld [hli], a
	ld a, e
	srl a
	srl a
	srl a
	ld b, a
	ld a, c
	add a
	add a
	or b
	ld [hli], a

	pop bc
	dec c
	; too far for jr
	jp nz, .color_loop

	pop af
	ldh [rSVBK], a
.done
	call ApplyWeatherObjectColors
	farcall ApplyGoldenrodStreetlightHeadPalette
	pop hl
	pop de
	pop bc
	pop af
	ret

ApplyWeatherObjectColors::
; Recolor the OBJ palettes that the weather and the glassy ponds' clouds use.
; object_palettes.asm keeps the right color sets in them.
	ldh a, [hCGB]
	and a
	ret z
	ldh a, [hCurWeather]
	cp OW_WEATHER_RAIN
	jr z, .rain
	cp OW_WEATHER_THUNDERSTORM
	jr z, .rain
	cp OW_WEATHER_CHERRY_BLOSSOMS
	jr nz, .ponds
	ld hl, wOBPals2 + PAL_OW_PINK * PALETTE_SIZE + 1 * PAL_COLOR_SIZE
	ld de, CherryBlossomPals
	ld c, 3 * PAL_COLOR_SIZE
	call .copy
	jr .ponds

.rain
	; Turn color 2 of the silver palette blue. Emotes only use colors 1 and 3.
	ld hl, wOBPals2 + PAL_OW_SILVER * PALETTE_SIZE + 2 * PAL_COLOR_SIZE
	ld de, .RainBlue
	ld c, 1 * PAL_COLOR_SIZE
	call .copy
.ponds
	jp ApplyPondCloudPalette

.copy
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals2)
	ldh [rSVBK], a
.loop
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .loop
	pop af
	ldh [rSVBK], a
	ret

.RainBlue:
	RGB 16, 22, 31 ; Polished raindrop blue

; .sun_color relies on this alignment.
ASSERT wBGPals2 % PALETTE_SIZE == 0, \
	"ApplyWeatherTint's harsh sun path needs wBGPals2 palette-aligned"

INCLUDE "data/maps/overcast_maps.asm"

; Starting positions on the screen. Rain also uses the last four.
WeatherParticleSeeds:
	db   4,  12
	db  24,  96
	db  43,  38
	db  62, 126
	db  81,  68
	db 101,  22
	db 123, 110
	db 146,  52
	db  15,  74
	db  34, 132
	db  55,   6
	db  72,  46
	db  92, 102
	db 113,  60
	db 135,  18
	db 152, 118
; Extra seeds read only while it rains.
	db  10,  84
	db  47,  16
	db  88, 138
	db 140,  34

; Petals: params (PETAL_*_F), y, x. Entries can be added freely. FALL_3 needs
; FALL_2.
CherryBlossomSeeds:
	db $02,  38,  82 ; fall x1, drift x1, forward, phase 2
	db $14,  12, 101 ; fall x2, drift x2, forward, phase 0
	db $0d, 137,  18 ; fall x3, drift x1, forward, phase 1
	db $25,  93,  40 ; fall x2, drift x1, reverse, phase 1
	db $3f,  54, 129 ; fall x3, drift x2, reverse, phase 3
	db $20,  15,  57 ; fall x1, drift x1, reverse, phase 0
	db $26, 136, 143 ; fall x2, drift x1, reverse, phase 2
	db $0f,  80, 109 ; fall x3, drift x1, forward, phase 3
	db $16,  23, 148 ; fall x2, drift x2, forward, phase 2
	db $30,  73,   5 ; fall x1, drift x2, reverse, phase 0
CherryBlossomSeedsEnd:
	assert CherryBlossomSeedsEnd - CherryBlossomSeeds < $100, "RenderCherryBlossoms ends its loop on the low byte of the table's end"

; Frames on which each drift timer moves by one pixel, evenly spread and never
; both at once. Each has PETAL_DRIFT_STEPS steps per PETAL_DRIFT_PERIOD.
DEF DRIFT_A EQU 1 << PETAL_DRIFT_STEP_A_F
DEF DRIFT_B EQU 1 << PETAL_DRIFT_STEP_B_F
PetalDriftPattern:
	db DRIFT_A, 0, 0, 0, DRIFT_B, 0, 0, 0, 0, DRIFT_A, 0, 0, 0, DRIFT_B, 0, 0
	db 0, 0, DRIFT_A, 0, 0, 0, DRIFT_B, 0, 0, 0, 0, DRIFT_A, 0, 0, 0, DRIFT_B
	db 0, 0, 0, 0, DRIFT_A, 0, 0, 0, DRIFT_B, 0, 0, 0, 0, DRIFT_A, 0, 0
	db 0, DRIFT_B, 0, 0, 0, 0, DRIFT_A, 0, 0, 0, DRIFT_B, 0, 0, 0, 0, 0
PetalDriftPatternEnd:
	PURGE DRIFT_A, DRIFT_B
	assert PetalDriftPatternEnd - PetalDriftPattern == PETAL_DRIFT_PERIOD, "PetalDriftPattern must have one entry per frame of PETAL_DRIFT_PERIOD"
; RenderCherryBlossoms relies on both being powers of two.
	assert PETAL_SPIN_FRAMES == 8, "RenderCherryBlossoms' rotate count must match PETAL_SPIN_FRAMES"
	assert PETAL_DRIFT_PERIOD & (PETAL_DRIFT_PERIOD - 1) == 0, "PETAL_DRIFT_PERIOD must be a power of two"
	assert NUM_PETAL_FRAMES & (NUM_PETAL_FRAMES - 1) == 0, "NUM_PETAL_FRAMES must be a power of two"

; Colors 1-3 of the pink OBJ palette while petals are falling.
CherryBlossomPals:
	RGB 31, 20, 23 ; lit rim
	RGB 30, 14, 18 ; body
	RGB 21, 05, 10 ; shaded trailing edge
CherryBlossomPalsEnd:
	assert CherryBlossomPalsEnd - CherryBlossomPals == 3 * PAL_COLOR_SIZE, "CherryBlossomPals must fill colors 1-3"

; Weather particles. Most use color 2, which ApplyWeatherTint recolors as
; needed.

; Falling raindrop. The Makefile converts all visible pixels to color 2.
RainWeatherGFX:
	INCBIN "gfx/overworld/rain.2bpp"
; Splash frames. Must follow RainWeatherGFX, as they are loaded together.
; Widen the PNG to add a frame, and raise NUM_RAIN_SPLASH_FRAMES.
RainSplashGFX:
	INCBIN "gfx/overworld/rain_splash.2bpp"
RainSplashGFXEnd:
	assert RainSplashGFXEnd - RainSplashGFX == NUM_RAIN_SPLASH_FRAMES * LEN_2BPP_TILE, "rain_splash.png must be NUM_RAIN_SPLASH_FRAMES 8x8 tiles wide"
; Rings on glassy ponds, loaded along with them.
RainRingGFX:
	INCBIN "gfx/overworld/rain_ripple.2bpp"
RainRingGFXEnd:
	assert RainRingGFXEnd - RainRingGFX == (RAIN_SPLASH_PHASES + RAIN_GONE_PHASES) / RAIN_SPLASH_FRAME_PHASES * LEN_2BPP_TILE, "rain_ripple.png must have a frame for each splash frame and the pause after them"
	assert RainSplashGFX - RainWeatherGFX == LEN_2BPP_TILE, "rain.png must be a single 8x8 tile"
; Splash frames plus the gone window must leave falling time in each cell.
	assert (RainSplashGFXEnd - RainSplashGFX) / LEN_2BPP_TILE * RAIN_SPLASH_FRAME_PHASES + RAIN_GONE_PHASES + 8 <= RAIN_SPLASH_CELL, "Too many rain_splash.png frames: drops need falling time inside each splash cell"
; They must fit between WEATHER_TILE and the emotes at $f8.
	assert RainRingGFXEnd - RainWeatherGFX <= ($f8 - WEATHER_TILE) * LEN_2BPP_TILE, "Rain splash frames overflow into the emote tiles at $f8"
SnowWeatherGFX:
	db $00, $00
	db $00, $00
	db $00, $10
	db $00, $38
	db $00, $10
	db $00, $00
	db $00, $00
	db $00, $00
SandWeatherGFX:
	db $00, $00
	db $00, $00
	db $00, $00
	db $00, $00
	db $00, $10
	db $00, $38
	db $00, $10
	db $00, $00
; Petal rotation, colored by CherryBlossomPals. To add frames, widen the PNG
; and raise NUM_PETAL_FRAMES.
CherryBlossomWeatherGFX:
	INCBIN "gfx/overworld/cherry_blossom.2bpp"
CherryBlossomWeatherGFXEnd:
	assert CherryBlossomWeatherGFXEnd - CherryBlossomWeatherGFX == NUM_PETAL_FRAMES * LEN_2BPP_TILE, "cherry_blossom.png must be NUM_PETAL_FRAMES 8x8 tiles wide"
	assert NUM_PETAL_FRAMES <= $f8 - WEATHER_TILE, "Cherry blossom frames overflow into the emote tiles at $f8"


; Keeps the music playing while graphics load with the LCD off.
SECTION "Sound Keepalive", ROMX

_StartSoundKeepalive::
; VBlank normally runs UpdateSound, but doesn't happen with the LCD off. Start
; a 4096 Hz timer instead, for _PollSoundKeepalive.
	push af
	ldh a, [rTAC]
	ldh [hSoundKeepaliveTac], a
	xor a
	ldh [rTMA], a
	ldh [rTIMA], a
	ldh [hSoundKeepaliveTima], a
	ldh [hSoundKeepaliveAccLo], a
	ldh [hSoundKeepaliveAccHi], a
	ld a, (1 << rTAC_ON) | rTAC_4096_HZ
	ldh [rTAC], a
	ld a, 1
	ldh [hSoundKeepaliveOn], a
	pop af
	ret

_PollSoundKeepalive::
; Update the music for the time that passed. Call at least every 60ms with the
; LCD off.
; Does nothing unless _StartSoundKeepalive is active. Preserves all registers.
	push af
	ldh a, [hSoundKeepaliveOn]
	and a
	jr z, .off
	push bc
	ldh a, [rTIMA]
	ld b, a
	ldh a, [hSoundKeepaliveTima]
	ld c, a
	ld a, b
	ldh [hSoundKeepaliveTima], a
	sub c ; a = ticks since the last call (mod 256)
	ld c, a
	ldh a, [hSoundKeepaliveAccLo]
	add c
	ldh [hSoundKeepaliveAccLo], a
	ldh a, [hSoundKeepaliveAccHi]
	adc 0
	ldh [hSoundKeepaliveAccHi], a
	; A music frame is 69 ticks, or 137 in double speed mode.
	ld b, 69
	ldh a, [hCGB]
	and a
	jr z, .loop
	ldh a, [rKEY1]
	bit 7, a
	jr z, .loop
	ld b, 137
.loop
	ldh a, [hSoundKeepaliveAccHi]
	and a
	jr nz, .tick
	ldh a, [hSoundKeepaliveAccLo]
	cp b
	jr c, .caught_up
.tick
	ldh a, [hSoundKeepaliveAccLo]
	sub b
	ldh [hSoundKeepaliveAccLo], a
	ldh a, [hSoundKeepaliveAccHi]
	sbc 0
	ldh [hSoundKeepaliveAccHi], a
	push bc
	call UpdateSound
	pop bc
	jr .loop
.caught_up
	pop bc
.off
	pop af
	ret

_StopSoundKeepalive::
; Final catch-up tick, then hand sound updates back to the VBlank interrupt.
	call _PollSoundKeepalive
	push af
	xor a
	ldh [hSoundKeepaliveOn], a
	ldh a, [hSoundKeepaliveTac]
	ldh [rTAC], a
	pop af
	ret

_DecompressTilesetGFX::
; Decompress the current map's tileset into wDecompressScratch.
; Safe with the LCD on; does not touch VRAM.
	ld hl, wTilesetAddress
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wTilesetBank]
	ld e, a

	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a

	ld a, e
	ld de, wDecompressScratch
	call FarDecompress
	call LoadRoute42ApricornTreeGFX

	pop af
	ldh [rSVBK], a
	ret

LoadRoute42ApricornTreeGFX:
; Route 42 draws its fruit trees as background tiles to save sprites,
; replacing tiles that only its apricorn blocks use.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMapGroup)
	ldh [rSVBK], a
	call CheckRoute42TilesetVariant
	jr nz, .other_map
	pop af
	ldh [rSVBK], a
	ld a, BANK(FruitTreeSpriteGFX)
	ld hl, FruitTreeSpriteGFX
	ld de, wDecompressScratch + $a0 tiles
	ld bc, 2 tiles
	call FarCopyBytes
	ld a, BANK(FruitTreeSpriteGFX)
	ld hl, FruitTreeSpriteGFX + 2 tiles
	ld de, wDecompressScratch + $b0 tiles
	ld bc, 2 tiles
	jp FarCopyBytes

.other_map
	pop af
	ldh [rSVBK], a
	ret

CheckRoute42TilesetVariant::
	ld a, [wMapGroup]
	cp GROUP_ROUTE_42
	ret nz
	ld a, [wMapNumber]
	cp MAP_ROUTE_42
	ret

LoadRoute42ApricornTreeBackgroundPalette:
; Route 42 has no yellow tiles, so its trees use that palette.
	call CheckRoute42TilesetVariant
	ret nz
	ld hl, wBGPals1 palette PAL_BG_WATER
	ld de, wBGPals1 palette PAL_BG_YELLOW
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	jp FarCopyWRAM

_CopyTilesetGFX::
; Copy the decompressed tileset from wDecompressScratch into VRAM.
; Requires the LCD to be off.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a

	ld a, HIGH(wDecompressScratch)
	ldh [rHDMA1], a
	ld a, LOW(wDecompressScratch)
	ldh [rHDMA2], a
	ld a, HIGH(vTiles2 - $8000)
	ldh [rHDMA3], a
	ld a, LOW(vTiles2)
	ldh [rHDMA4], a
	ld a, $7f tiles / 16 - 1 ; 127 blocks of 16 bytes
	ldh [rHDMA5], a ; general DMA: blocks until the copy completes

	ldh a, [rVBK]
	push af
	ld a, BANK(vTiles5)
	ldh [rVBK], a

	ld a, HIGH(wDecompressScratch + $80 tiles)
	ldh [rHDMA1], a
	ld a, LOW(wDecompressScratch + $80 tiles)
	ldh [rHDMA2], a
	ld a, HIGH(vTiles5 - $8000)
	ldh [rHDMA3], a
	ld a, LOW(vTiles5)
	ldh [rHDMA4], a
	ld a, $80 tiles / 16 - 1 ; 128 blocks of 16 bytes
	ldh [rHDMA5], a

	pop af
	ldh [rVBK], a

	pop af
	ldh [rSVBK], a

	call _PollSoundKeepalive

; These tilesets support dynamic per-mapgroup roof tiles.
	ld a, [wMapTileset]
	cp TILESET_JOHTO
	jr z, .load_roof
	cp TILESET_JOHTO_MODERN
	jr z, .load_roof
	cp TILESET_BATTLE_TOWER_OUTSIDE
	jr nz, .skip_roof

.load_roof
	farcall LoadMapGroupRoof

.skip_roof
	call RefreshGoldenrodStreetlightTiles
	; The tileset's own tiles were just loaded over the sea, so draw it again.
	farcall LoadOceanTiles
	farcall LoadGlassyPondTiles
	xor a
	ldh [hTileAnimFrame], a
	ret

_RebuildTimePalBuffers::
; CGB only. Rebuild the palettes from rBGP and rOBP0 and tint them for the
; weather.
; Hold the palette update until the tint is done, to avoid a bright flash.
	xor a
	ldh [hCGBPalUpdate], a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals2)
	ldh [rSVBK], a
	ld hl, wBGPals2
	ld de, wBGPals1
	ldh a, [rBGP]
	ld b, a
	ld c, 8
	call CopyPals
	ld hl, wOBPals2
	ld de, wOBPals1
	ldh a, [rOBP0]
	ld b, a
	ld c, 8
	call CopyPals
	pop af
	ldh [rSVBK], a
	farcall ApplyWeatherTint
	; The buffers are consistent again; let VBlank push them.
	farcall TrainerPortrait_ReapplyPalette
	ld a, 1
	ldh [hCGBPalUpdate], a
	ret
