BattleCommand_Spikes:
; spikes
; Up to three layers. SCREENS_SPIKES stays set while there are any.

	ld hl, wEnemyScreens
	ld de, wEnemySpikesLayers
	ldh a, [hBattleTurn]
	and a
	jr z, .got_side
	ld hl, wPlayerScreens
	ld de, wPlayerSpikesLayers
.got_side

; Fails at three layers.

	ld a, [de]
	cp 3
	jr nc, .failed

	inc a
	ld [de], a
	set SCREENS_SPIKES, [hl]

	call AnimateCurrentMove

	ld hl, SpikesText
	jp StdBattleTextbox

.failed
	jp FailMove
