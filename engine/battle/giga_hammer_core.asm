; Giga Hammer-style battle commands (Battle Core bank) - keeps Effect Commands bank under its limit.

BattleGigaHammer_CheckCore:
	ldh a, [hBattleTurn]
	ld b, a
	and a
	ld hl, wPlayerGigaHammerLock
	jr z, .got_lock
	ld hl, wEnemyGigaHammerLock
.got_lock
	ld a, [hl]
	and a
	ret z
	ld c, a
	ld a, b
	and a
	ld a, [wPlayerMoveStruct + MOVE_ANIM]
	jr z, .got_move
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
.got_move
	cp c
	ret nz
	ld a, b
	and a
	jr nz, .no_repick
	ld a, 1
	ld [wPlayerMustRechooseMove], a
.no_repick
	call BattleGigaHammer_ApplyFailAnimAndText
	callfar EndMoveEffect
	ret

BattleGigaHammer_ApplyFailAnimAndText:
	callfar AnimateFailedMove
	ld hl, ButItFailedText
	jp StdBattleTextbox

BattleGigaHammer_SetLockCore:
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy
	ld hl, wPlayerGigaHammerLock
	ld a, [wPlayerMoveStruct + MOVE_ANIM]
	jr .set
.enemy
	ld hl, wEnemyGigaHammerLock
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
.set
	ld [hl], a
	ret

ApplyOverworldBattleWeather:
; Start the battle with the overworld weather: rain, sandstorm, snow (hail) or
; harsh sun. Ordinary sunny and overcast days are neutral.
	ld a, [wLinkMode]
	and a
	ret nz
	ldh a, [hCurWeather]
	cp OW_WEATHER_RAIN
	jr z, .rain
	cp OW_WEATHER_THUNDERSTORM
	jr z, .rain
	cp OW_WEATHER_SNOW
	jr z, .hail
	cp OW_WEATHER_SANDSTORM
	jr z, .sandstorm
	cp OW_WEATHER_HARSH_SUN
	ret nz ; plain sunny, overcast and cherry blossoms stay neutral
	ld a, WEATHER_SUN
	ld de, ANIM_INTRO_SUN
	ld hl, SunGotBrightText
	jr .apply
.rain
	ld a, WEATHER_RAIN
	ld de, ANIM_INTRO_RAIN
	ld hl, DownpourText
	jr .apply
.hail
	ld a, WEATHER_HAIL
	ld de, ANIM_INTRO_HAIL
	ld hl, ItStartedToHailText
	jr .apply
.sandstorm
	ld a, WEATHER_SANDSTORM
	ld de, ANIM_INTRO_SANDSTORM
	ld hl, SandstormBrewedText
.apply
	; farcall clobbers a and hl, so pass the weather in b.
	ld b, a
	push hl
	farcall SetBattleWeatherFromB
	pop hl
	ld a, 255 ; effectively lasts the whole battle
	ld [wWeatherCount], a
	push de
	call StdBattleTextbox
	pop de
	; Play the weather animation. The ANIM_INTRO_* IDs don't touch the HUDs, which
	; have no data yet.
	farcall CheckBattleScene
	ret c ; respect the "battle scene off" option
	xor a
	ldh [hBattleTurn], a
	ld [wNumHits], a
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	call WaitBGMap
	predef PlayBattleAnim
	ret
