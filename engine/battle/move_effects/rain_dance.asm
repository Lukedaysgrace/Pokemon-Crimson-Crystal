BattleCommand_StartRain:
; startrain
	ld a, [wBattleWeather]
	and WEATHER_TYPE_MASK
	cp WEATHER_RAIN
	jp z, WeatherMoveFailed

	ld b, WEATHER_RAIN
	farcall SetBattleWeatherFromB
	ld b, WEATHER_RAIN
	farcall SetWeatherDurationFromUserItem
	call AnimateCurrentMove
	ld hl, DownpourText
	jp StdBattleTextbox
