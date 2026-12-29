; Overworld weather types (hCurWeather)
; Order matters: everything below OW_WEATHER_RAIN has no particles, and cherry
; blossoms are the last case.
	const_def
	const OW_WEATHER_NONE     ; plain sunny: no tint, no battle weather
	const OW_WEATHER_HARSH_SUN ; daytime only; falls back to NONE at night
	const OW_WEATHER_OVERCAST
	const OW_WEATHER_RAIN
	const OW_WEATHER_THUNDERSTORM
	const OW_WEATHER_SNOW
	const OW_WEATHER_SANDSTORM
	const OW_WEATHER_CHERRY_BLOSSOMS
DEF NUM_OW_WEATHERS EQU const_value

; wVramState
; Hide the particles without changing the weather.
DEF VRAMSTATE_SUPPRESS_WEATHER_F EQU 2

; Only the speech text box is open (OpenText to CloseText), so weather
; continues above it.
DEF VRAMSTATE_SPEECH_TEXTBOX_F EQU 3

; The text box is on screen, so particles are clipped. CloseText clears this
; before the bit above.
DEF VRAMSTATE_TEXTBOX_DRAWN_F EQU 4

; The player is fishing in clear water (StartFishing to StopFishing), so weather
; continues, and the fishing line is drawn.
DEF VRAMSTATE_FISHING_F EQU 5

; Low six bits: area. High two bits: intensity if overcast.
DEF WEATHER_AREA_MASK            EQU %00111111
DEF WEATHER_INTENSITY_MASK       EQU %11000000
DEF WEATHER_INTENSITY_OVERCAST   EQU %00000000
DEF WEATHER_INTENSITY_RAIN       EQU %01000000
DEF WEATHER_INTENSITY_THUNDER    EQU %10000000
DEF WEATHER_INTENSITY_HARSH_SUN  EQU %11000000
DEF NUM_DAILY_WEATHER_AREAS_PER_REGION EQU 4

; wWeatherDailyFlags
	const_def
	const WEATHER_DAILY_ROUTE_45_SAND_F
	const WEATHER_DAILY_RUINS_SAND_F
	const WEATHER_DAILY_CHERRYGROVE_BLOSSOMS_F
	const WEATHER_DAILY_ROUTE_38_SAND_F
	const WEATHER_DAILY_ROUTE_3_SAND_F
	const WEATHER_DAILY_ROUTE_9_SAND_F
	const WEATHER_DAILY_ROUTE_22_SAND_F
	const WEATHER_DAILY_VALID_F ; raw-day cache; old saves leave this bit clear

; wWeatherDailyExtra
DEF WEATHER_DAILY_OLIVINE_MASK EQU %00000111 ; OW_WEATHER_*
	assert NUM_OW_WEATHERS - 1 <= WEATHER_DAILY_OLIVINE_MASK
DEF WEATHER_DAILY_AZALEA_SHIFT EQU 3
DEF WEATHER_DAILY_ILEX_RAIN_F  EQU 7

; Cherry blossom petals. PETAL_SPIN_FRAMES, PETAL_FALL_PERIOD and
; PETAL_DRIFT_PERIOD must be powers of two.
; Timers:
; hWeatherYTimer     slow fall, every PETAL_FALL_PERIOD frames
; hPetalFallTimerB   medium fall, on the frames in between (fast petals use
; both)
; hWeatherXTimer     drift, PETAL_DRIFT_STEPS of every PETAL_DRIFT_PERIOD
; frames
; hPetalDriftTimerB  extra drift, also in between
DEF NUM_PETAL_FRAMES    EQU 4
DEF PETAL_SPIN_FRAMES   EQU 8
DEF PETAL_FALL_PERIOD   EQU 4
DEF PETAL_DRIFT_PERIOD  EQU 64
DEF PETAL_DRIFT_STEPS   EQU 7 ; per drift timer; wide petals read two of them

; Which timer a frame of PetalDriftPattern steps.
DEF PETAL_DRIFT_STEP_A_F EQU 0 ; hWeatherXTimer, read by every petal
DEF PETAL_DRIFT_STEP_B_F EQU 1 ; hPetalDriftTimerB, read only by wide drifters

; Params byte of CherryBlossomSeeds. Bits 0-1 offset the rotation, the others
; pick the timers.
	const_def 2
	const PETAL_FALL_2_F  ; medium instead of slow fall
	const PETAL_FALL_3_F  ; with FALL_2: fast fall
	const PETAL_DRIFT_2_F ; also reads the second drift timer, leaning it over
	const PETAL_REVERSE_F ; tumbles backwards

; Harsh sunlight's tint, for the day and morning palettes.
; Highlights (color 0) move toward white, other colors lose blue and a little
; green.
; These are shift counts, so lower is stronger. Check water when changing
; SUN_SHADOW_BLUE_SHIFT.
DEF SUN_HILIGHT_LIFT_SHIFT  EQU 2 ; highlights gain 1/4 of their headroom
DEF SUN_HILIGHT_RED_SHIFT   EQU 3 ; and red gains another 1/8 on top of that
DEF SUN_SHADOW_BLUE_SHIFT   EQU 2 ; midtones and shadows give up 1/4 blue
DEF SUN_SHADOW_GREEN_SHIFT  EQU 4 ; and 1/16 green

; VRAM bank 1 tiles for weather particles. $f8-$ff are for emotes.
DEF WEATHER_TILE EQU $f4

; What glassy ponds reflect under a clear sky (wPondSky: whose tiles are loaded)
	const_def
	const POND_SKY_CLOUDS
	const POND_SKY_STARS
	const POND_SKY_SHOOTING_STAR ; stars that don't sparkle, to make room for it
DEF NUM_POND_SKY_TILES EQU 4

; wShootingStarState
	const_def
	const SHOOTING_STAR_NONE
	const SHOOTING_STAR_WAITING ; for its tiles
	const SHOOTING_STAR_FLYING
