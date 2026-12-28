; The Safari Zone game, as in Red/Blue: pay to get Safari Balls and a step
; limit.

DEF SAFARI_ZONE_BALL_COUNT EQU 30
DEF SAFARI_ZONE_STEP_COUNT EQU 500 ; Red/Blue's allowance

StartSafariGame::
; Called when entering the Safari Zone. Does nothing if a game is already
; running.
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_SAFARI_GAME_F, [hl]
	ret nz
	set STATUSFLAGS2_SAFARI_GAME_F, [hl]
	; Without the fee, the player gets no balls or steps, so DoSafariStep ends the
	; game.
	ld de, EVENT_PAID_SAFARI_ZONE_FEE
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	jr z, .not_paid
	ld a, SAFARI_ZONE_BALL_COUNT
	ld [wSafariBallsRemaining], a
	; big endian, so PrintNum can read it straight out of WRAM
	ld a, HIGH(SAFARI_ZONE_STEP_COUNT)
	ld [wSafariStepsRemaining], a
	ld a, LOW(SAFARI_ZONE_STEP_COUNT)
	ld [wSafariStepsRemaining + 1], a
	ret

.not_paid
	xor a
	ld [wSafariBallsRemaining], a
	ld [wSafariStepsRemaining], a
	ld [wSafariStepsRemaining + 1], a
	ret

EndSafariGame::
; special. The officer takes back whatever balls are left over.
	ld hl, wStatusFlags2
	res STATUSFLAGS2_SAFARI_GAME_F, [hl]
	xor a
	ld [wSafariBallsRemaining], a
	ld [wSafariStepsRemaining], a
	ld [wSafariStepsRemaining + 1], a
	ret

DoSafariStep::
; Called from CountStep. Returns carry (and queues the announcement
; script) on the step that uses up the allowance.
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_SAFARI_GAME_F, [hl]
	jr z, .not_counting

	; Only count steps in the Safari Zone. Leaving in any other way ends the game.
	assert GROUP_SAFARI_ZONE == GROUP_SAFARI_ZONE_NORTH
	ld a, [wMapGroup]
	cp GROUP_SAFARI_ZONE
	jr nz, .left_the_zone
	ld a, [wMapNumber]
	cp MAP_SAFARI_ZONE
	jr z, .in_the_zone
	cp MAP_SAFARI_ZONE_NORTH
	jr nz, .left_the_zone
.in_the_zone

	; Out of balls is game over too, wherever they were spent.
	ld a, [wSafariBallsRemaining]
	and a
	jr z, .out_of_balls

	ld hl, wSafariStepsRemaining
	ld a, [hli]
	or [hl]
	jr z, .not_counting ; already spent; the script is on its way

	ld a, [hl] ; low byte
	sub 1
	ld [hld], a
	jr nc, .no_borrow
	dec [hl]
.no_borrow

	ld a, [hli]
	or [hl]
	jr nz, .not_counting

	ld a, BANK(SafariZoneTimesUpScript)
	ld hl, SafariZoneTimesUpScript
	call CallScript
	scf
	ret

.left_the_zone
	call EndSafariGame

.not_counting
	and a
	ret

.out_of_balls
	; this game was never paid for
	ld hl, wSafariStepsRemaining
	ld a, [hli]
	or [hl]
	ld hl, SafariZoneOutOfBallsScript
	jr nz, .call_script
	ld hl, SafariZoneNotPaidScript
.call_script
	ld a, BANK(SafariZoneOutOfBallsScript)
	call CallScript
	scf
	ret

SafariZoneBattleScript::
	loadvar VAR_BATTLETYPE, BATTLETYPE_SAFARI
	randomwildmon
	startbattle
	reloadmapafterbattle
SafariZoneCheckBallsScript::
	readmem wSafariBallsRemaining
	iffalse SafariZoneOutOfBallsScript
	end

SafariZoneTimesUpScript::
	playsound SFX_ELEVATOR_END
	opentext
	writetext SafariZoneTimesUpText
	waitbutton
	sjump SafariZoneReturnToGateScript

SafariZoneOutOfBallsScript::
; The battle already announced that the balls ran out.
	playsound SFX_ELEVATOR_END
	opentext
	writetext SafariZoneGameOverText
	waitbutton
	sjump SafariZoneReturnToGateScript

SafariZoneNotPaidScript:
	playsound SFX_ELEVATOR_END
	opentext
	writetext SafariZoneNotPaidText
	waitbutton
	; fallthrough

SafariZoneReturnToGateScript:
	closetext
	special EndSafariGame
	warpfacing DOWN, SAFARI_ZONE_LOBBY, 9, 2
	end

SafariZoneTimesUpText:
	text "PA: Ding-dong!"

	para "Time's up!"

	para "PA: Your SAFARI"
	line "GAME is over!"
	done

SafariZoneGameOverText:
	text "PA: Your SAFARI"
	line "GAME is over!"
	done

SafariZoneNotPaidText:
	text "PA: Ding-dong!"

	para "Please pay the"
	line "entry fee at the"
	cont "gate before going"
	cont "into the SAFARI"
	cont "ZONE!"
	done
