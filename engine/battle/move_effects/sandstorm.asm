BattleCommand_StartSandstorm:
; startsandstorm

	ld a, [wBattleWeather]
	and WEATHER_TYPE_MASK
	cp WEATHER_SANDSTORM
	jr z, WeatherMoveFailed

	ld b, WEATHER_SANDSTORM
	farcall SetBattleWeatherFromB
	ld b, WEATHER_SANDSTORM
	farcall SetWeatherDurationFromUserItem
	call AnimateCurrentMove
	ld hl, SandstormBrewedText
	jp StdBattleTextbox

WeatherMoveFailed:
; It's already like that outside.
	call AnimateFailedMove
	jp PrintButItFailed
