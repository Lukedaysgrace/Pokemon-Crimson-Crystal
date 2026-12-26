; Teaches a few battle moves to compatible mons.
UtilityMoveTutor:
	ld hl, UtilityMoveTutorIntroText
	call MoveTutorShared_RemindStart
	jp c, MoveTutorShared_Cancelled
	ld hl, MoveTutorShared_WhichMonText
	call MoveTutorShared_SelectMon
	jp c, MoveTutorShared_Cancelled
	call UtilityMoveTutor_GetTeachableMoves
	ld hl, MoveReminder_NoMovesText
	jp z, MoveTutorShared_PrintCancelled
	ld hl, MoveReminder_WhichMoveText
	jp MoveTutorShared_TeachMove

UtilityMoveTutor_GetTeachableMoves:
	call MoveTutorShared_InitList
	ld a, [wCurPartySpecies]
	call GetPokemonIndexFromID
	dec hl
	ld de, UtilityTutorCompatibility
	add hl, de
	ld a, [hl]
	ld hl, UtilityTutorMoves

.loop_moves
	push af ; compatibility bits
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	or c
	jr z, .done_moves
	pop af
	push af
	bit 0, a
	jr z, .next_move
	push hl
	call MoveTutorShared_CheckAlreadyInList
	jr c, .skip_move
	call MoveTutorShared_CheckPokemonAlreadyKnowsMove
	jr c, .skip_move
	call MoveTutorShared_AddMoveToList
.skip_move
	pop hl
.next_move
	pop af
	srl a
	jr .loop_moves

.done_moves
	pop af
	ld a, [wMoveReminderMoveList]
	and a
	ret

UtilityTutorMoves:
	dw SUBSTITUTE, SLEEP_TALK, REFLECT, LIGHT_SCREEN, THUNDER_WAVE
	dw 0

INCLUDE "data/pokemon/utility_tutor.asm"

UtilityMoveTutorIntroText:
	text "I teach useful"
	line "battle moves!"

	para "Try SUBSTITUTE or"
	line "SLEEP TALK, or a"
	cont "move that supports"
	cont "your team."

	para "My fee is ¥1000."
	line "Interested?"
	done
