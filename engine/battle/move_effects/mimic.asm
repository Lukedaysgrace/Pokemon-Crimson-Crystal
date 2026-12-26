BattleCommand_Mimic:
; mimic
; As in Gen 1: pick any of the target's moves from a menu (random for the AI
; and in link battles).
; It lasts until the user switches out, uses Mimic's PP and never misses.

	call ClearLastMove
	call BattleCommand_MoveDelay

; hl = start of the user's battle moveset, c = slot the user selected
	ld hl, wBattleMonMoves
	ld a, [wCurMoveNum]
	ld c, a
	ldh a, [hBattleTurn]
	and a
	jr z, .got_user_moves
	ld hl, wEnemyMonMoves
	ld a, [wCurEnemyMoveNum]
	ld c, a
.got_user_moves
	push hl
	ld hl, MIMIC
	call GetMoveIDFromIndex
	pop hl
	ld b, a

; Use the slot that was selected, or the first one with Mimic.
	ld a, c
	cp NUM_MOVES
	jr nc, .search_mimic
	push hl
	ld e, c
	ld d, 0
	add hl, de
	ld a, [hl]
	cp b
	jr nz, .not_cur_slot
	pop de ; discard start of moveset
	jr .found_mimic
.not_cur_slot
	pop hl
.search_mimic
	ld c, NUM_MOVES
.find_mimic
	ld a, [hli]
	cp b
	jr z, .found_mimic_inc
	dec c
	jr nz, .find_mimic
	jp FailMimic ; the user doesn't know Mimic
.found_mimic_inc
	dec hl
.found_mimic
; hl = Mimic slot in the user's battle moveset
	push hl
	call .ChooseMove ; a = move ID to copy
	pop hl
	and a
	jp z, FailMimic
	ld b, a
; Sketch would permanently overwrite Mimic's party slot.
	push bc
	ld bc, STRUGGLE
	call CompareMove
	pop bc
	jp z, FailMimic
	ld a, b
	push bc
	ld bc, SKETCH
	call CompareMove
	pop bc
	jp z, FailMimic

	ld a, b
	ld [hl], a
	ld [wNamedObjectIndexBuffer], a
	call GetMoveName
	call AnimateCurrentMove
	ld hl, LearnedMoveText
	jp StdBattleTextbox

.ChooseMove:
; Return the move ID to copy in a.
	ldh a, [hBattleTurn]
	and a
	jr nz, .random_from_player
	ld a, [wLinkMode]
	and a
	jr nz, .random_from_enemy
IF DEF(DEBUG_BATTLE)
; Battle tester: copy the first move without the menu.
	ldh a, [hDebugActive]
	and a
	jr z, .no_debug_auto
	ld a, [wEnemyMonMoves]
	ret
.no_debug_auto
ENDC

; Player: pick one of the foe's moves from the move menu.
	call LoadTileMapToTempTileMap
	ld a, 1 ; enemy moves menu
	ld [wMoveSelectionMenuType], a
	farcall MoveSelectionScreen
	xor a
	ld [wMoveSelectionMenuType], a
	call Call_LoadTempTileMapToTileMap
	call SetPlayerTurn
	ld a, [wMenuCursorY]
	cp NUM_MOVES
	jr c, .menu_slot_ok
	xor a
.menu_slot_ok
	ld c, a
	ld b, 0
	ld hl, wEnemyMonMoves
	add hl, bc
	ld a, [hl]
	ret

.random_from_enemy
	ld hl, wEnemyMonMoves
	jr .random

.random_from_player
	ld hl, wBattleMonMoves
.random
; The target always knows at least one move.
	call BattleRandom
	and NUM_MOVES - 1
	ld c, a
	ld b, 0
	push hl
	add hl, bc
	ld a, [hl]
	pop hl
	and a
	jr z, .random
	ret
