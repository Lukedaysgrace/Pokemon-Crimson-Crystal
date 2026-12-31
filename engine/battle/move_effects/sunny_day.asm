BattleCommand_StartSun:
; startsun
	ld a, [wBattleWeather]
	and WEATHER_TYPE_MASK
	cp WEATHER_SUN
	jp z, WeatherMoveFailed

	ld b, WEATHER_SUN
	farcall SetBattleWeatherFromB
	ld b, WEATHER_SUN
	farcall SetWeatherDurationFromUserItem
	call AnimateCurrentMove
	ld hl, SunGotBrightText
	jp StdBattleTextbox
