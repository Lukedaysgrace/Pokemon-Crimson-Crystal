; Double battles: target selection, AI targeting, and damage helpers.

; (same section as engine/battle/double_battle.asm)

DB_ApplySpreadReduction::
; wCurDamage *= 3/4 (a spread move hitting more than one target), rounded as
; Gen 5+ does (nearest, halves down): (3 * damage + 1) / 4, 17-bit safe.
; Nonzero damage stays at least 1.
	ld hl, wCurDamage
	ld a, [hli]
	ld l, [hl]
	ld h, a
	or l
	ret z
	ld b, 0
	ld d, h
	ld e, l
	add hl, hl
	rl b
	add hl, de
	jr nc, .no_carry
	inc b
.no_carry
	inc hl
	ld a, h
	or l
	jr nz, .shift
	inc b
.shift
	srl b
	rr h
	rr l
	srl b
	rr h
	rr l
	ld a, h
	ld [wCurDamage], a
	ld a, l
	ld [wCurDamage + 1], a
	ret

DB_NeedsTargetChoice:
; a = TARGET_* -> nz if the player picks a target for it
	cp TARGET_SELECTED
	jr z, .yes
	cp TARGET_FOE_ONLY
	jr z, .yes
	cp TARGET_USER_OR_ALLY
	jr z, .yes
	xor a
	ret
.yes
	or 1
	ret

DB_DefaultTarget::
; a = user position -> a = the foe straight across, else the other foe,
; else $ff
	xor 1
	ld b, a
	call DB_IsActive
	ld a, b
	ret nz
	xor 2
	ld b, a
	call DB_IsActive
	ld a, b
	ret nz
	ld a, DB_NO_POSITION
	ret

DB_ChooseTarget::
; a = player position choosing; its move is loaded (wCurPlayerMove).
; Records wDBTarget. Carry = backed out to the menu.
	ld [wDBCursorPos], a
	ld a, [wCurPlayerMove]
	and a
	jr z, .auto
	call DB_GetMoveTarget
	ld [wDBTargetCat], a
	call DB_NeedsTargetChoice
	jr z, .auto
IF DEF(DEBUG_BATTLE)
	ldh a, [hDebugActive]
	and a
	jr z, .ui
	farcall DebugChooseDoubleTarget ; a = position or $ff
	cp DB_NO_POSITION
	jr nz, .store
	jr .default
.ui
ENDC
	ld a, [wDBCursorPos]
	call DB_TargetSelectUI ; a = target, carry = cancel
	ret c
	jr .store
.default
	ld a, [wDBTargetCat]
	cp TARGET_USER_OR_ALLY
	ld a, [wDBCursorPos]
	jr z, .store
	call DB_DefaultTarget
	jr .store
.auto
	ld a, DB_NO_POSITION
.store
	ld b, a
	ld a, [wDBSelecting]
	ld hl, wDBTarget
	call DB_WriteVar
	and a
	ret

; ---------------------------------------------------------------------------
; AI

DB_AIChooseTarget::
; a = enemy position -> c = the player position it aims at.
; Scores each active foe with the ordinary AI and keeps the better one; the
; chosen move is re-picked against that foe by the caller.
	ld [wDBAIBestScore], a
	ld b, a
	xor 1
	ld c, a ; foe across
	call DB_IsActive
	jr nz, .have_across
	ld a, c
	xor 2
	ld c, a
	ret
.have_across
	ld a, c
	xor 2
	call DB_IsActive
	ret z ; only one foe
	; wild Pokemon pick a foe at random
	ld a, [wBattleMode]
	dec a
	jr nz, .score
	call BattleRandom
	and 2
	xor c
	ld c, a
	ret
.score
	; best (lowest) AI score against each foe
	ld a, [wDBAIBestScore]
	ld b, a
	push bc
	call DB_LoadPair
	farcall AIChooseMove
	call DB_AIBestScore
	ld [wDBAIBestPos], a
	pop bc
	ld a, c
	xor 2
	ld c, a
	push bc
	call DB_LoadPair
	farcall AIChooseMove
	call DB_AIBestScore
	pop bc
	ld hl, wDBAIBestPos
	cp [hl]
	ret c ; the second foe scores better
	jr nz, .first
	; equal: pick at random
	call BattleRandom
	and 1
	ret z
.first
	ld a, c
	xor 2
	ld c, a
	ret

; ---------------------------------------------------------------------------
; Trainer AI: switching, items, replacements

DB_AISwitchOrItem:
; a = enemy position, loaded against its chosen foe with its move chosen.
; Runs the trainer's singles switch/item AI. An item is used right away
; (before anyone moves, as items go first); a switch becomes the battler's
; action for this turn.
	ld [wDBAIPos], a
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	ret nz
	xor a
	ld [wDBAISwitched], a
	call DB_CheckEnemyTrapped ; by either player battler (the singles AI sees one)
	sbc a
	ld [wDBAITrapped], a
	call DB_AIHideExcluded
	; (DB_SelectEnemyActions made this battler's trainer the AI owner)
	ld a, 1
	ld [wDBAIDeciding], a
	farcall AI_SwitchOrTryItem
	push af
	xor a
	ld [wDBAIDeciding], a
	call DB_AIRestoreExcluded
	pop af
	ret nc ; keeps its move
	ld a, [wDBAISwitched]
	and a
	ret nz ; switching (action set by DB_AISwitchHook), or a switch fell through
	; an item was used: that was its turn
	ld a, [wDBAIPos]
	ld b, DBACTION_ITEM
	jp DB_SetAction

DB_LiveAbilityAt:
; a = position -> a = its ability if it is on the field with HP left, else 0.
; Uses the loaded copy for a battler in a working area. Preserves bc/de/hl.
	push hl
	push bc
	ld b, a
	call DB_IsActive
	jr z, .none
	ld a, [wDBLoadedPlayer]
	cp b
	jr z, .player
	ld a, [wDBLoadedEnemy]
	cp b
	jr z, .enemy
	ld a, b
	call DB_GetHPNonzero
	jr z, .none
	ld a, b
	ld c, DBB_ABILITY
	call DB_ReadBlockByte
	jr .done
.player
	ld a, [wBattleMonHP]
	ld h, a
	ld a, [wBattleMonHP + 1]
	or h
	jr z, .none
	ld a, [wPlayerAbility]
	jr .done
.enemy
	ld a, [wEnemyMonHP]
	ld h, a
	ld a, [wEnemyMonHP + 1]
	or h
	jr z, .none
	ld a, [wEnemyAbility]
	jr .done
.none
	xor a
.done
	pop bc
	pop hl
	ret

DB_OtherGasOnField::
; Carry if a battler outside the working pair is on the field with
; Neutralizing Gas (the pair's own Gas is checked by the singles code).
	ld a, [wDoubleBattle]
	and a
	ret z
	ld c, 0
.loop
	ld a, [wDBLoadedPlayer]
	cp c
	jr z, .next
	ld a, [wDBLoadedEnemy]
	cp c
	jr z, .next
	ld a, c
	call DB_LiveAbilityAt
	cp NEUTRALIZING_GAS
	jr nz, .next
	scf
	ret
.next
	inc c
	ld a, c
	cp NUM_DB_POSITIONS
	jr c, .loop
	and a
	ret

DB_FieldCloudNine::
; Carry if any battler on the field has a working Cloud Nine (alive, and no
; other battler's Neutralizing Gas suppresses it).
	ld c, 0
.loop
	ld a, c
	call DB_LiveAbilityAt
	cp CLOUD_NINE
	jr nz, .next
	; suppressed by someone else's Neutralizing Gas?
	ld b, 0
.gas
	ld a, b
	cp c
	jr z, .gas_next
	call DB_LiveAbilityAt
	cp NEUTRALIZING_GAS
	jr z, .next
.gas_next
	inc b
	ld a, b
	cp NUM_DB_POSITIONS
	jr c, .gas
	scf
	ret
.next
	inc c
	ld a, c
	cp NUM_DB_POSITIONS
	jr c, .loop
	and a
	ret

DB_CheckPlayerTrapped::
; CheckPlayerIsTrapped in doubles: the player battler in the player area
; can't leave if either foe traps it. Carry if trapped. The pair is put back.
	ld a, [wDBLoadedPlayer]
	ld [wDBTrapUser], a
	ld a, [wDBLoadedEnemy]
	ld [wDBTrapFoe], a
	ld a, DB_ENEMY_LEFT
	call .try
	jr c, .trapped
	ld a, DB_ENEMY_RIGHT
	call .try
	jr c, .trapped
	call DB_TrapRestorePair
	and a
	ret
.trapped
	call DB_TrapRestorePair
	scf
	ret
.try
	ld [wDBTrapCheck], a
	call DB_IsActive
	ret z ; (nc)
	call DB_StoreLoaded
	ld a, [wDBTrapUser]
	ld b, a
	ld a, [wDBTrapCheck]
	ld c, a
	call DB_LoadPair
	farcall CheckPlayerIsTrapped_One
	ret

DB_CheckEnemyTrapped:
; Before the singles switch AI: carry if either player battler traps the
; enemy battler at [wDBAIPos]. The pair is put back.
	ld a, [wDBLoadedEnemy]
	ld [wDBTrapUser], a
	ld a, [wDBLoadedPlayer]
	ld [wDBTrapFoe], a
	ld a, DB_PLAYER_LEFT
	call .try
	jr c, .trapped
	ld a, DB_PLAYER_RIGHT
	call .try
	jr c, .trapped
	call .restore
	and a
	ret
.trapped
	call .restore
	scf
	ret
.try
	ld [wDBTrapCheck], a
	call DB_IsActive
	ret z
	call DB_StoreLoaded
	ld a, [wDBTrapUser]
	ld b, a
	ld a, [wDBTrapCheck]
	ld c, a
	call DB_LoadPair
	farcall AI_EnemyIsTrapped
	ret
.restore
	call DB_StoreLoaded
	ld a, [wDBTrapUser]
	ld b, a
	ld a, [wDBTrapFoe]
	ld c, a
	jp DB_LoadPair

DB_TrapRestorePair:
	call DB_StoreLoaded
	ld a, [wDBTrapUser]
	ld b, a
	ld a, [wDBTrapFoe]
	ld c, a
	jp DB_LoadPair

DB_AISwitchHook::
; Farcalled at the top of AI_Switch. Doubles: record the switch (into
; [wEnemySwitchMonIndex], or the first healthy reserve) as this battler's
; action instead of switching now. Carry = handled.
	ld a, [wDBAIDeciding]
	and a
	ret z ; (other switches - Baton Pass, U-turn... - go their own way)
	ld a, [wDBAITrapped]
	and a
	jr nz, .none ; a player battler traps it: keep the chosen move
	ld a, [wEnemySwitchMonIndex]
	ld b, a
	xor a
	ld [wEnemySwitchMonIndex], a
	ld a, b
	and a
	jr z, .first_reserve
	dec a
	call DB_AIValidSlot
	jr nc, .record
.first_reserve
	ld a, -1
.scan
	inc a
	ld hl, wOTPartyCount
	cp [hl]
	jr nc, .none
	push af
	call DB_AIValidSlot
	pop bc
	ld a, b
	jr c, .scan
.record
	ld b, a
	ld a, [wDBAIPos]
	ld hl, wDBActionParam
	call DB_WriteVar
	ld b, DBACTION_SWITCH
	call DB_SetAction
	ld a, 1
	ld [wDBAISwitched], a
	scf
	ret
.none
	; nothing can come in after all: keep the chosen move
	ld a, $ff
	ld [wDBAISwitched], a
	and a
	ret

DB_AIValidSlot:
; a = OT party slot: carry if it can't come in (out of range of the party,
; fainted or hidden from this battler, or the one already out)
	push hl
	push bc
	ld hl, wOTPartyCount
	cp [hl]
	jr nc, .bad
	ld b, a
	ld a, [wCurOTMon]
	cp b
	jr z, .bad
	ld a, b
	push bc
	ld hl, wOTPartyMon1HP
	call GetPartyLocation
	pop bc
	ld a, [hli]
	or [hl]
	jr z, .bad
	ld a, b
	pop bc
	pop hl
	and a
	ret
.bad
	pop bc
	pop hl
	scf
	ret

DB_PickEnemyReplacement:
; a = empty enemy position -> b = the OT party slot to send in, chosen by
; the trainer's own replacement logic (elite trainers' full scoring, others
; the singles type-matchup pick); carry if there is none.
	ld [wDBAIPos], a
	call DB_TagAIOwner ; the partner picks its own replacements
	call .pick
	push af
	push bc
	call DB_TagAIOwnerEnd
	pop bc
	pop af
	ret

.pick
	ld a, [wDBAIPos]
	call DB_FindEnemyReserve ; b = first available (fallback)
	ret c
	push bc
	ld a, [wDBAIPos]
	call DB_AnyFoeOf
	cp DB_NO_POSITION
	jr z, .fallback
	; the fainted battler in the enemy area, a live foe opposite
	ld c, a
	ld a, [wDBAIPos]
	ld b, a
	call DB_LoadPair
	call DB_AIHideExcluded
	xor a
	ld [wEnemySwitchMonIndex], a
	farcall AIPickPostKOSwitchIn
	ld a, [wEnemySwitchMonIndex]
	and a
	jr nz, .got
	farcall AIPickReplacementByMatchup
	ld a, [wEnemySwitchMonIndex]
	and a
	jr z, .fallback_restore
.got
	dec a
	call DB_AIValidSlot
	push af
	xor a
	ld [wEnemySwitchMonIndex], a
	call DB_AIRestoreExcluded
	pop af
	jr c, .fallback
	pop bc
	ld b, a
	and a
	ret
.fallback_restore
	call DB_AIRestoreExcluded
.fallback
	pop bc
	and a
	ret

DB_AIHideExcluded:
; Hide (HP 0) the OT party slots the battler at [wDBAIPos] may not bring in:
; the other trainer's in a tag battle, its partner's active Pokemon, and the
; one its partner chose to switch to this turn.
	xor a
	ld [wDBHiddenMask], a
	ld c, 0
.slot
	ld a, [wOTPartyCount]
	cp c
	ret z
	ret c
	ld a, c
	call DB_AIExcluded
	jr nc, .next
	ld a, c
	ld hl, wOTPartyMon1HP
	push bc
	call GetPartyLocation
	pop bc
	ld a, [hli]
	ld d, a
	ld a, [hld]
	ld e, a
	or d
	jr z, .next ; already 0
	xor a
	ld [hli], a
	ld [hl], a
	; remember it (WRAMX bank 5)
	push bc
	ld a, c
	add a
	ld c, a
	ld b, 0
	ld hl, wDBHiddenHP
	add hl, bc
	ldh a, [rSVBK]
	ld b, a
	ld a, BANK(wDBHiddenHP)
	ldh [rSVBK], a
	ld [hl], d
	inc hl
	ld [hl], e
	ld a, b
	ldh [rSVBK], a
	pop bc
	; mask bit
	ld a, c
	call DB_SlotBit
	ld hl, wDBHiddenMask
	or [hl]
	ld [hl], a
.next
	inc c
	jr .slot

DB_AIRestoreExcluded:
	ld c, 0
.slot
	ld a, c
	cp PARTY_LENGTH
	ret nc
	call DB_SlotBit
	ld hl, wDBHiddenMask
	and [hl]
	jr z, .next
	push bc
	ld a, c
	add a
	ld e, a
	ld d, 0
	ld hl, wDBHiddenHP
	add hl, de
	ldh a, [rSVBK]
	ld b, a
	ld a, BANK(wDBHiddenHP)
	ldh [rSVBK], a
	ld d, [hl]
	inc hl
	ld e, [hl]
	ld a, b
	ldh [rSVBK], a
	pop bc
	ld a, c
	ld hl, wOTPartyMon1HP
	push bc
	call GetPartyLocation
	pop bc
	ld [hl], d
	inc hl
	ld [hl], e
.next
	inc c
	jr .slot
	; (mask left as is; cleared by the next hide)

DB_SlotBit:
; a = 0-7 -> a = 1 << a
	push bc
	ld b, a
	ld a, 1
	inc b
.shift
	dec b
	jr z, .done
	add a
	jr .shift
.done
	pop bc
	ret

DB_AIExcluded:
; a = OT slot, [wDBAIPos] = the battler: carry if excluded
	push bc
	ld c, a
	; the partner's active Pokemon
	ld a, [wDBAIPos]
	xor 2
	ld b, a
	call DB_IsActive
	jr z, .no_partner
	ld a, b
	push bc
	ld c, DBB_PARTY_INDEX
	call DB_ReadBlockByte
	pop bc
	cp c
	jr z, .yes
.no_partner
	; the reserve the partner is about to switch to
	ld a, b
	ld hl, wDBActed
	call DB_ReadVar
	and a
	jr nz, .no_switch
	ld a, b
	call DB_GetAction
	cp DBACTION_SWITCH
	jr nz, .no_switch
	ld a, b
	ld hl, wDBActionParam
	call DB_ReadVar
	cp c
	jr z, .yes
.no_switch
	; tag battle: the other trainer's team
	push bc
	ld hl, wDBTagSplit
	call DB_PeekBank5
	pop bc
	and a
	jr z, .no
	ld b, a ; split
	ld a, [wDBAIPos]
	cp DB_ENEMY_LEFT
	ld a, c
	jr nz, .right
	cp b
	jr nc, .yes ; the partner's slots
	jr .no
.right
	cp b
	jr c, .yes ; the first trainer's slots
.no
	pop bc
	and a
	ret
.yes
	pop bc
	scf
	ret

DB_AISaveScores::
; Farcalled from AIChooseMove once every layer has scored (wBuffer1..4).
	ld a, [wDoubleBattle]
	and a
	ret z
	push bc
	push de
	ld hl, wBuffer1
	ld de, wDBAIScores
	ld c, NUM_MOVES
.save
	ld a, [hli]
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBAIScores)
	ldh [rSVBK], a
	ld a, b
	ld [de], a
	pop af
	ldh [rSVBK], a
	inc de
	dec c
	jr nz, .save
	pop de
	pop bc
	ret

DB_AIScore:
; a = move slot -> a = its raw AI score (lower is better)
	push hl
	push bc
	ld c, a
	ld b, 0
	ld hl, wDBAIScores
	add hl, bc
	ldh a, [rSVBK]
	ld b, a
	ld a, BANK(wDBAIScores)
	ldh [rSVBK], a
	ld c, [hl]
	ld a, b
	ldh [rSVBK], a
	ld a, c
	pop bc
	pop hl
	ret

DB_AIBestScore:
; a = lowest raw AI score of the last AIChooseMove
	push bc
	xor a
	call DB_AIScore
	ld b, a
	ld c, 1
.loop
	ld a, c
	call DB_AIScore
	cp b
	jr nc, .keep
	ld b, a
.keep
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .loop
	ld a, b
	pop bc
	ret

DB_AIAdjustForDoubles::
; After AIChooseMove (enemy user loaded with its chosen foe): a move that
; also hits the partner (Earthquake, Surf, Explosion...) is swapped for the
; best move that doesn't, unless that one scores clearly worse. A partner
; that is immune to the move's type is not at risk.
	ld a, [wBattleMode]
	dec a
	ret z ; wild Pokemon don't plan
	ld a, [wCurEnemyMove]
	call DB_AIHitsAlly
	ret nc
	ld a, [wCurEnemyMoveNum]
	call DB_AIScore
	add DB_AI_ALLY_TOLERANCE
	jr nc, .limit_ok
	ld a, $ff
.limit_ok
	ld [wDBAIWorstOK], a ; worst score worth switching to
	ld a, $ff
	ld [wDBAIAltScore], a ; best alternative so far
	ld [wDBAIAltSlot], a ; its slot
	ld c, 0
.slot
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	jr z, .next
	push bc
	call DB_AIHitsAlly
	pop bc
	jr c, .next
	ld hl, wEnemyMonPP
	ld b, 0
	add hl, bc
	ld a, [hl]
	and PP_MASK
	jr z, .next
	ld a, [wEnemyDisabledMove]
	ld b, a
	ld hl, wEnemyMonMoves
	push bc
	ld b, 0
	add hl, bc
	pop bc
	ld a, [hl]
	cp b
	jr z, .next
	ld a, c
	call DB_AIScore
	ld b, a
	ld a, [wDBAIWorstOK]
	cp b
	jr c, .next ; too much worse
	ld a, [wDBAIAltScore]
	cp b
	jr c, .next
	jr z, .next
	ld a, b
	ld [wDBAIAltScore], a
	ld a, c
	ld [wDBAIAltSlot], a
.next
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .slot
	ld a, [wDBAIAltSlot]
	cp NUM_MOVES
	ret nc ; nothing better: accept the friendly fire
	ld [wCurEnemyMoveNum], a
	ld c, a
	ld b, 0
	ld hl, wEnemyMonMoves
	add hl, bc
	ld a, [hl]
	ld [wCurEnemyMove], a
	ret

DB_AI_ALLY_TOLERANCE EQU 6

DB_AIHitsAlly:
; a = move id; enemy user loaded. Carry if the move hits the user's active
; partner and the partner isn't immune to it (type, or an absorbing ability).
	ld [wDBGfxTmp + 2], a
	call DB_GetMoveTarget
	cp TARGET_ALL_OTHERS
	jr z, .spread
	cp TARGET_ALL
	jr nz, .no
.spread
	ld a, [wDBLoadedEnemy]
	xor 2
	ld [wDBGfxTmp + 3], a
	call DB_IsActive
	jr z, .no
	; the move's type
	ld a, [wDBGfxTmp + 2]
	ld l, a
	ld a, MOVE_TYPE
	call GetMoveAttribute
	ld b, a
	; Gas can suppress the partner's immunity, and a Mold Breaker user
	; bypasses it even on a friendly hit. Type immunities still apply.
	ld a, [wDBLoadedEnemy]
	call DB_EffectiveAbilityAt
	cp MOLD_BREAKER
	jr z, .types
	ld a, [wDBGfxTmp + 3]
	call DB_EffectiveAbilityAt
	ld c, a
	ld hl, DB_AIAllyImmunities
.ability
	ld a, [hli]
	cp -1
	jr z, .types
	ld d, a ; ability
	ld a, [hli] ; type it absorbs
	ld e, a
	ld a, c
	cp d
	jr nz, .ability
	ld a, e
	cp b
	jr z, .no
	jr .ability
.types
	ld a, [wDBGfxTmp + 3]
	ld c, DBB_MON + DB_MON_TYPE1
	call DB_ReadBlockByte
	ld [wDBGfxTmp], a
	ld a, [wDBGfxTmp + 3]
	ld c, DBB_MON + DB_MON_TYPE2
	call DB_ReadBlockByte
	ld [wDBGfxTmp + 1], a
	ld hl, wDBGfxTmp
	ld a, BANK(CheckTypeMatchupFar)
	ld de, CheckTypeMatchupFar
	call FarCall_de
	ld a, [wTypeMatchup]
	and a
	jr z, .no
	scf
	ret
.no
	and a
	ret

DB_AIAllyImmunities:
	db LEVITATE,      GROUND
	db VOLT_ABSORB,   ELECTRIC
	db LIGHTNING_ROD, ELECTRIC
	db MOTOR_DRIVE,   ELECTRIC
	db WATER_ABSORB,  WATER
	db STORM_DRAIN,   WATER
	db DRY_SKIN,      WATER
	db FLASH_FIRE,    FIRE
	db -1

