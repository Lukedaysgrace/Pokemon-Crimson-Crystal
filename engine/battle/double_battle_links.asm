; Double battles: effects that tie one battler to another. Attract, Lock-On
; and Mean Look/Jaw Lock keep only a flag in the substatus bytes, which in
; singles can only mean "the other Pokemon". In doubles the source is kept
; here too, so the effect applies to (and ends with) the right battler.
;
; wDBLoveSrc / wDBAimSrc / wDBTrapSrc: index = the position affected, value =
; the position responsible ($ff = nobody). The array of the sources' party
; slots follows each one, so a replacement doesn't take the effect over.
;
; The flags themselves stay where singles keep them: SUBSTATUS_IN_LOVE and
; SUBSTATUS_LOCK_ON on the affected battler, SUBSTATUS_CANT_RUN on the user
; of the trapping move ("my opponent can't escape").

SECTION "Double Battle Links", ROMX

DBLink_Turn:
; b = the area of the battler whose turn it is
	ldh a, [hBattleTurn]
	ld b, a
	ret

DBLink_Entry:
; b = the source's area (0 player, 1 enemy), hl = a source array
; -> hl = the entry of the battler in the other area, d = the source's
; position, e = its party slot. Carry if nobody is in the other area.
	ld a, [wDBLoadedPlayer]
	ld d, a
	ld a, [wDBLoadedEnemy]
	ld e, a
	ld a, b
	and a
	ld a, [wCurBattleMon]
	jr z, .got_slot
	ld a, d
	ld d, e
	ld e, a
	ld a, [wCurOTMon]
.got_slot
	push af
	ld a, e
	cp NUM_DB_POSITIONS
	jr nc, .nobody
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	pop af
	ld e, a
	and a
	ret
.nobody
	pop af
	scf
	ret

DBLink_Note:
; The turn holder is now the source of hl's effect on its opponent.
; Preserves bc and de.
	ld a, [wDoubleBattle]
	and a
	ret z
	push bc
	push de
	call DBLink_Turn
	call DBLink_Entry
	jr c, .done
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBLoveSrc)
	ldh [rSVBK], a
	ld [hl], d
	ld bc, NUM_DB_POSITIONS
	add hl, bc
	ld [hl], e
	pop af
	ldh [rSVBK], a
.done
	pop de
	pop bc
	ret

DBLink_IsSource:
; b = an area, hl = a source array -> z if the battler there is the source of
; the effect on its opponent. Always z in singles. Preserves bc and de.
	ld a, [wDoubleBattle]
	and a
	ret z
	push bc
	push de
	call DBLink_Entry
	jr c, .no
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBLoveSrc)
	ldh [rSVBK], a
	ld a, [hl]
	ld bc, NUM_DB_POSITIONS
	add hl, bc
	ld b, [hl]
	ld c, a
	pop af
	ldh [rSVBK], a
	ld a, c
	cp d
	jr nz, .no
	ld a, b
	cp e
	jr .done
.no
	or 1
.done
	pop de
	pop bc
	ret

DB_InfatuateOpponent::
; The turn holder's opponent falls for it.
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVarAddr
	set SUBSTATUS_IN_LOVE, [hl]
	ld hl, wDBLoveSrc
	jr DBLink_Note

DB_AimAtOpponent::
; Lock-On, Mind Reader
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVarAddr
	set SUBSTATUS_LOCK_ON, [hl]
	ld hl, wDBAimSrc
	jr DBLink_Note

DB_TrapOpponent::
; Mean Look, Jaw Lock: the turn holder's opponent
; can't escape it. Carry if that was already so.
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVarAddr
	bit SUBSTATUS_CANT_RUN, [hl]
	jr z, .trap
	; doubles: the flag may stand for the other foe
	push hl
	push bc
	call DBLink_Turn
	ld hl, wDBTrapSrc
	call DBLink_IsSource
	pop bc
	pop hl
	scf
	ret z
.trap
	set SUBSTATUS_CANT_RUN, [hl]
	ld hl, wDBTrapSrc
	call DBLink_Note
	and a
	ret

DB_AimedAtOpponent::
; z if the turn holder has taken aim at its opponent. Preserves bc and de.
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVar
	cpl
	and 1 << SUBSTATUS_LOCK_ON
	ret nz
	push bc
	call DBLink_Turn
	ld hl, wDBAimSrc
	call DBLink_IsSource
	pop bc
	ret

DB_SpendAim::
; nz if the turn holder had taken aim at its opponent: that is now used up.
	call DB_AimedAtOpponent
	jr nz, .no
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVarAddr
	res SUBSTATUS_LOCK_ON, [hl]
	or 1
	ret
.no
	xor a
	ret

DB_EnemyHoldsPlayer::
; nz if the enemy area's battler used a trapping move on the player area's.
; Preserves bc and de.
	ld a, [wEnemySubStatus5]
	push bc
	ld b, 1
	jr DBLink_Holds

DB_PlayerHoldsEnemy::
; The reverse.
	ld a, [wPlayerSubStatus5]
	push bc
	ld b, 0
DBLink_Holds:
	bit SUBSTATUS_CANT_RUN, a
	jr z, .no
	ld hl, wDBTrapSrc
	call DBLink_IsSource
	jr nz, .no
	pop bc
	or 1
	ret
.no
	pop bc
	xor a
	ret

DB_ClearLinks::
; a = position: a new battler is there, free of these effects.
	push bc
	push hl
	ld c, a
	ld b, 0
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBLoveSrc)
	ldh [rSVBK], a
	ld a, DB_NO_POSITION
	ld hl, wDBLoveSrc
	add hl, bc
	ld [hl], a
	ld hl, wDBAimSrc
	add hl, bc
	ld [hl], a
	ld hl, wDBTrapSrc
	add hl, bc
	ld [hl], a
	pop af
	ldh [rSVBK], a
	pop hl
	pop bc
	ret

DB_ValidateLinks::
; Attraction, aim and escape prevention end when their source leaves the
; field or faints. The blocks must be current with nobody loaded.
	ld d, 0
.loop
	ld hl, wDBLoveSrc
	call .source_gone
	ld c, DBB_SUBSTATUS ; SubStatus1
	ld e, $ff ^ (1 << SUBSTATUS_IN_LOVE)
	call c, .clear
	ld hl, wDBAimSrc
	call .source_gone
	ld c, DBB_SUBSTATUS + 4 ; SubStatus5
	ld e, $ff ^ (1 << SUBSTATUS_LOCK_ON)
	call c, .clear
	ld hl, wDBTrapSrc
	call .source_gone
	inc d
	ld a, d
	cp NUM_DB_POSITIONS
	jr c, .loop
	ret

.clear
; and byte c of battler d's block with e
	ld a, d
	farcall_a DB_ReadBlockByte
	ld b, a
	and e
	cp b
	ret z
	ld b, a
	ld a, d
	farcall_a DB_WriteBlockByte
	ret

.source_gone
; hl = a source array: carry if battler d's source isn't on the field any
; more, which also forgets it.
	push de
	ld e, d
	ld d, 0
	add hl, de
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBLoveSrc)
	ldh [rSVBK], a
	ld b, [hl]
	push hl
	ld de, NUM_DB_POSITIONS
	add hl, de
	ld c, [hl]
	pop hl
	pop af
	ldh [rSVBK], a
	pop de
	ld a, b
	cp DB_NO_POSITION
	scf
	ret z
	push hl
	push bc
	farcall_a DB_LiveAt
	pop bc
	jr z, .gone
	ld a, b
	push bc
	ld c, DBB_PARTY_INDEX
	farcall_a DB_ReadBlockByte
	pop bc
	cp c
	jr nz, .gone
	pop hl
	and a
	ret
.gone
	pop hl
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBLoveSrc)
	ldh [rSVBK], a
	ld [hl], DB_NO_POSITION
	pop af
	ldh [rSVBK], a
	scf
	ret

DB_BufferLoveSource::
; InLoveWithText, doubles: the name (with "Enemy" if it is a foe) of the
; Pokemon the turn holder is infatuated with -> wBattleDynamicNameBuffer.
; It may not be the one the turn holder is aiming at.
	farcall DB_UserPosition
	ld c, a
	ld b, 0
	ld hl, wDBLoveSrc
	add hl, bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBLoveSrc)
	ldh [rSVBK], a
	ld c, [hl]
	pop af
	ldh [rSVBK], a
	ld a, c
	cp NUM_DB_POSITIONS
	jr c, .got_source
	farcall DB_TargetPosition
	ld c, a
.got_source
	ld de, wBattleDynamicNameBuffer
	bit 0, c
	jr z, .name
	ld hl, .Enemy
.prefix
	ld a, [hli]
	cp "@"
	jr z, .name
	ld [de], a
	inc de
	jr .prefix
.name
	ld b, c ; position
	ld c, DBB_NICK
.char
	ld a, b
	farcall_a DB_ReadBlockByte
	ld [de], a
	inc de
	inc c
	cp "@"
	ret z
	ld a, c
	cp DBB_NICK + MON_NAME_LENGTH
	jr c, .char
	dec de
	ld a, "@"
	ld [de], a
	ret

.Enemy:
	db "Enemy @"

DB_SyncLearnedMoves::
; LearnMove, in battle: [wCurPartyMon]'s party moves changed and it isn't the
; battler in the player area. If it is the other player battler of a double
; battle, give its block the new moves and PP, or it would go on with the
; old move (and spend the new one's PP).
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, [wDBLoadedPlayer]
	xor 2
	cp NUM_DB_POSITIONS
	ret nc
	ld d, a ; the other player position
	farcall_a DB_IsActive
	ret z
	ld a, d
	ld c, DBB_PARTY_INDEX
	farcall_a DB_ReadBlockByte
	ld hl, wCurPartyMon
	cp [hl]
	ret nz
	ld a, d
	ld c, DBB_SUBSTATUS + 4 ; SubStatus5
	farcall_a DB_ReadBlockByte
	bit SUBSTATUS_TRANSFORMED, a
	ret nz
	ld hl, wPartyMon1Moves
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld c, DBB_MON + DB_MON_MOVES
	call .copy
	ld hl, wPartyMon1PP
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld c, DBB_MON + DB_MON_PP
	call .copy
	; a forgotten move is no longer disabled
	ld a, d
	ld c, DBB_DISABLED_MOVE
	farcall_a DB_ReadBlockByte
	and a
	ret z
	ld b, a
	ld hl, wPartyMon1Moves
	ld a, [wCurPartyMon]
	push bc
	call GetPartyLocation
	pop bc
	ld c, NUM_MOVES
.find
	ld a, [hli]
	cp b
	ret z
	dec c
	jr nz, .find
	ld b, 0
	ld a, d
	ld c, DBB_DISABLED_MOVE
	farcall_a DB_WriteBlockByte
	ld a, d
	ld c, DBB_COUNTS + (wPlayerDisableCount - wPlayerRolloutCount)
	farcall_a DB_WriteBlockByte
	ret

.copy
; NUM_MOVES bytes from hl to battler d's block at offset c
	ld e, NUM_MOVES
.byte
	ld b, [hl]
	inc hl
	push hl
	ld a, d
	farcall_a DB_WriteBlockByte
	pop hl
	inc c
	dec e
	jr nz, .byte
	ret

DB_FaceWebSetter::
; a = party slot + 1 of whoever set the web the turn holder just entered
; ($ff = unknown). Doubles: make the setter the opponent if it is still on
; the field, so Mirror Armor can send the Speed drop back to it from either
; position. Preserves a.
	push af
	ld b, a
	ld a, [wDoubleBattle]
	and a
	jr z, .done
	farcall DB_HookUserPos
	ld d, a ; the entrant
	xor 1
	ld c, a ; the foe opposite...
	call .is_setter
	jr z, .face
	ld a, c
	xor 2 ; ...and the other one
	ld c, a
	call .is_setter
	jr nz, .done
.face
	ld b, d
	farcall DB_LoadPair
.done
	pop af
	ret

.is_setter
; z if the battler at position c is in party slot b - 1. Preserves bc and de.
	push de
	push bc
	ld a, c
	farcall_a DB_LiveAt
	pop bc
	jr z, .no
	ld a, c
	farcall_a DB_GetPartyIndex
	inc a
	cp b
	pop de
	ret
.no
	pop de
	or 1
	ret

DB_BenchHook::
; For "is there anyone else to send out?" checks. e = area (0 player, 1
; enemy). Doubles: carry, with nz and c = a party slot if the battler there
; has somebody to be replaced by. Its partner on the field doesn't count, nor
; does the other trainer's team.
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, [wDBLoadedPlayer]
	dec e
	jr nz, .got_position
	ld a, [wDBLoadedEnemy]
.got_position
	cp NUM_DB_POSITIONS
	jr nc, .none
	farcall_a DB_HookHasReserve
	jr c, .none
	ld a, [wDBReserveIndex]
	ld c, a
	or 1
	scf
	ret
.none
	xor a
	scf
	ret
