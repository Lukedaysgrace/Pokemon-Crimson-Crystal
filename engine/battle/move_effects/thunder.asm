BattleCommand_ThunderAccuracy:
; thunderaccuracy

	; Thunder and Hurricane: 50% accuracy in sun, 100% in rain. The move
	; struct is type, category, accuracy - skip the category byte (writing
	; it there used to turn the move's category into $80/$ff instead).
	farcall GetUserMoveWeather_b
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVarAddr
	inc hl ; category
	inc hl ; accuracy
	ld a, b
	cp WEATHER_RAIN
	jr z, .rain
	cp WEATHER_SUN
	ret nz
	ld [hl], 50 percent + 1
	ret

.rain
	; Redundant with CheckHit guranteeing hit
	ld [hl], 100 percent
	ret
