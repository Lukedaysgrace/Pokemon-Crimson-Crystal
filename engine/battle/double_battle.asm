; Double battles: battler slots, the working pair, and the doubles turn loop.
; Design: docs/double-battles.md. Everything here is reached only when
; wDoubleBattle is nonzero; singles never execute any of it.

SECTION "Double Battle Engine", ROMX

INCLUDE "data/battle/double_battler_vars.asm"

; ---------------------------------------------------------------------------
; Battle start: is this a double battle?

DB_BattleStartFlags::
; Called from ClearBattleRAM, right after the battle state was zeroed.
; Consumes the one-shot request (script command / trainer table / tester).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBNextBattleDouble)
	ldh [rSVBK], a
	ld a, [wDBNextBattleDouble]
	ld b, a
	xor a
	ld [wDBNextBattleDouble], a
	pop af
	ldh [rSVBK], a
	ld a, b
	and a
	jr nz, .requested
	call DB_IsTableDoubleTrainer
	jr nc, .singles
.requested
	; trainer battles only (wild Pokemon always come one at a time); never
	; in link, Battle Tower, Safari, Contest, tutorial or debug battles
	ld a, [wOtherTrainerClass]
	and a
	jr z, .singles
	ld a, [wLinkMode]
	and a
	jr nz, .singles
	ld a, [wInBattleTowerBattle]
	bit 0, a
	jr nz, .singles
	ld a, [wBattleType]
	cp BATTLETYPE_SAFARI
	jr z, .singles
	cp BATTLETYPE_CONTEST
	jr z, .singles
	cp BATTLETYPE_TUTORIAL
	jr z, .singles
	cp BATTLETYPE_DEBUG
	jr z, .singles
	ld a, 1
	ld [wDoubleBattle], a
	ret
.singles
	xor a
	ld [wDoubleBattle], a
	; one-shot extras only apply to a double battle
	jp DB_ClearPendingExtras

DB_ClearPendingExtras::
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBTagSplit)
	ldh [rSVBK], a
	xor a
	ld [wDBTagSplit], a
	ld [wDBTagTrainerClass], a
	ld [wDBTagTrainerID], a
	ld [wDBTagWinText], a
	ld [wDBTagWinText + 1], a
	ld [wDBTagWinTextBank], a
	pop af
	ldh [rSVBK], a
	ret

DB_IsTableDoubleTrainer:
; carry if the trainer about to be fought is of a class in DoubleBattleClasses
; or is listed in DoubleBattleTrainers
	ld a, [wOtherTrainerClass]
	and a
	ret z ; wild (nc)
	ld b, a
	ld hl, DoubleBattleClasses
.class_loop
	ld a, [hli]
	cp -1
	jr z, .by_id
	cp b
	jr nz, .class_loop
	scf
	ret
.by_id
	ld a, [wOtherTrainerID]
	ld c, a
	ld hl, DoubleBattleTrainers
.loop
	ld a, [hli]
	cp -1
	jr z, .no
	cp b
	ld a, [hli]
	jr nz, .loop
	cp c
	jr nz, .loop
	scf
	ret
.no
	and a
	ret

INCLUDE "data/trainers/double_battles.asm"

; ---------------------------------------------------------------------------
; Script hooks (callasm; see the doublebattle/tagbattle macros)

ScriptRequestDoubleBattle::
	ld a, 1
	ld b, a
	ld hl, wDBNextBattleDouble
	jr DB_PokeBank5

ScriptSetTagTrainerClass::
	ld a, [wScriptVar]
	ld b, a
	ld hl, wDBTagTrainerClass
	call DB_PokeBank5
	jr ScriptRequestDoubleBattle

ScriptSetTagWinText::
; tagwintext: the text pointer follows the callasm in the script; the text
; is in the script's bank
	ld a, [wScriptBank]
	ld b, a
	ld hl, wDBTagWinTextBank
	call DB_PokeBank5
	call GetScriptByte
	ld b, a
	ld hl, wDBTagWinText
	call DB_PokeBank5
	call GetScriptByte
	ld b, a
	ld hl, wDBTagWinText + 1
	jr DB_PokeBank5

ScriptSetTagTrainerID::
	ld a, [wScriptVar]
	ld b, a
	ld hl, wDBTagTrainerID
DB_PokeBank5:
; [hl] (WRAMX bank 5) = b
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBNextBattleDouble)
	ldh [rSVBK], a
	ld [hl], b
	pop af
	ldh [rSVBK], a
	ret

DB_PeekBank5:
; a = [hl] (WRAMX bank 5)
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBNextBattleDouble)
	ldh [rSVBK], a
	ld b, [hl]
	pop af
	ldh [rSVBK], a
	ld a, b
	ret

; ---------------------------------------------------------------------------
; Tag battles: two trainers, one team each

DB_LoadTagPartner::
; Farcalled from InitEnemyTrainer after the first trainer's party was read.
; Appends the partner's team: the first trainer keeps up to three Pokemon
; (OT slots 0..split-1, sent to the left), the partner fills the rest.
	ld a, [wDoubleBattle]
	and a
	ret z
	ld hl, wDBTagTrainerClass
	call DB_PeekBank5
	and a
	ret z
	; save the first team
	ld hl, wOTPartyCount
	ld de, wDBTagSaveCount
	ld bc, 1 + PARTY_LENGTH
	ld a, BANK(wDBTagSaveCount)
	call DB_CopyToBank5
	ld hl, wOTPartyMons
	ld de, wDBTagSaveMons
	ld bc, PARTY_LENGTH * PARTYMON_STRUCT_LENGTH
	call DB_CopyToBank5
	ld hl, wOTPartyMonOT
	ld de, wDBTagSaveOTs
	ld bc, PARTY_LENGTH * NAME_LENGTH
	call DB_CopyToBank5
	ld hl, wOTPartyMonNicknames
	ld de, wDBTagSaveNicks
	ld bc, PARTY_LENGTH * MON_NAME_LENGTH
	call DB_CopyToBank5
	ld hl, wOTPlayerName
	ld de, wDBTagNameA
	ld bc, NAME_LENGTH
	call DB_CopyToBank5
	ld hl, wOTClassName
	ld de, wDBTagClassA
	ld bc, TRAINER_CLASS_NAME_LENGTH
	call DB_CopyToBank5
	ld hl, wBattleReward
	ld de, wDBTagRewardA
	ld bc, 3
	call DB_CopyToBank5
	; read the partner's team
	ld a, [wOtherTrainerClass]
	push af
	ld a, [wOtherTrainerID]
	push af
	ld hl, wDBTagTrainerClass
	call DB_PeekBank5
	ld [wOtherTrainerClass], a
	ld hl, wDBTagTrainerID
	call DB_PeekBank5
	ld [wOtherTrainerID], a
	farcall ReadTrainerParty
	; keep the partner's names, put the first trainer's back
	ld hl, wOTPlayerName
	ld de, wDBTagNameB
	ld bc, NAME_LENGTH
	call DB_CopyToBank5
	ld a, [wOtherTrainerClass]
	ld c, a
	farcall GetTrainerClassName ; -> wStringBuffer1
	ld hl, wStringBuffer1
	ld de, wDBTagClassB
	ld bc, TRAINER_CLASS_NAME_LENGTH
	call DB_CopyToBank5
	call DB_TagNamesA
	call DB_TagReward
	; the partner's own items and AI flags (DB_TagAIOwner swaps them in)
	ld hl, wDBTagTrainerClass
	call DB_PeekBank5
	dec a
	ld hl, TrainerClassAttributes
	ld bc, NUM_TRAINER_ATTRIBUTES
	call AddNTimes
	push hl
	ld de, wDBGfxTmp
	ld bc, 2
	ld a, BANK(TrainerClassAttributes)
	call FarCopyBytes
	pop hl
	ld bc, TRNATTR_AI_MOVE_WEIGHTS
	add hl, bc
	ld de, wDBGfxTmp + 2
	ld bc, 2
	ld a, BANK(TrainerClassAttributes)
	call FarCopyBytes
	ld hl, wDBGfxTmp
	ld de, wDBTagAIState
	ld bc, 4
	call DB_CopyToBank5
	pop af
	ld [wOtherTrainerID], a
	pop af
	ld [wOtherTrainerClass], a
	; kA = min(first count, 3), kB = min(partner count, 6 - kA)
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBTagSaveCount)
	ldh [rSVBK], a
	ld a, [wDBTagSaveCount]
	ld b, a
	pop af
	ldh [rSVBK], a
	ld a, b
	cp 3
	jr c, .ka
	ld a, 3
.ka
	ld [wDBGfxTmp], a ; kA
	ld b, a
	ld a, PARTY_LENGTH
	sub b
	ld b, a
	ld a, [wOTPartyCount]
	cp b
	jr c, .kb
	ld a, b
.kb
	ld [wDBGfxTmp + 1], a ; kB
	; move the partner's mons up by kA, last first
	ld c, a
.move
	ld a, c
	and a
	jr z, .moved
	dec c
	push bc
	ld a, c
	call .move_slot
	pop bc
	jr .move
.moved
	; the first team into slots 0..kA-1
	ld a, [wDBGfxTmp]
	ld c, a
.restore
	ld a, c
	and a
	jr z, .restored
	dec c
	push bc
	ld a, c
	call .restore_slot
	pop bc
	jr .restore
.restored
	ld a, [wDBGfxTmp]
	ld b, a
	ld a, [wDBGfxTmp + 1]
	add b
	ld [wOTPartyCount], a
	ld hl, wOTPartySpecies
	ld c, a
	ld b, 0
	add hl, bc
	ld [hl], -1
	ld a, [wDBGfxTmp]
	ld b, a
	ld hl, wDBTagSplit
	jp DB_PokeBank5

.move_slot
; partner slot a -> slot a + kA (species, struct, OT, nickname)
	ld e, a ; source
	ld a, [wDBGfxTmp]
	add e
	ld d, a ; destination
	ld hl, wOTPartySpecies
	ld bc, 1
	call DB_CopyEntry
	ld hl, wOTPartyMon1
	ld bc, PARTYMON_STRUCT_LENGTH
	call DB_CopyEntry
	ld hl, wOTPartyMonOT
	ld bc, NAME_LENGTH
	call DB_CopyEntry
	ld hl, wOTPartyMonNicknames
	ld bc, MON_NAME_LENGTH
	jp DB_CopyEntry

.restore_slot
; saved first-team slot a -> slot a
	ld [wDBGfxTmp + 2], a
	ld hl, wDBTagSaveSpecies
	ld de, wOTPartySpecies
	ld bc, 1
	call .restore_entry
	ld hl, wDBTagSaveMons
	ld de, wOTPartyMon1
	ld bc, PARTYMON_STRUCT_LENGTH
	call .restore_entry
	ld hl, wDBTagSaveOTs
	ld de, wOTPartyMonOT
	ld bc, NAME_LENGTH
	call .restore_entry
	ld hl, wDBTagSaveNicks
	ld de, wOTPartyMonNicknames
	ld bc, MON_NAME_LENGTH
.restore_entry
; hl = saved list (bank 5), de = OT list, bc = entry size; entry [wDBGfxTmp + 2]
	push bc
	push de
	ld a, [wDBGfxTmp + 2]
	call AddNTimes ; hl = saved entry
	pop de
	pop bc
	push hl
	push bc
	ld h, d
	ld l, e
	ld a, [wDBGfxTmp + 2]
	call AddNTimes
	ld d, h
	ld e, l ; de = OT entry
	pop bc
	pop hl
	jp DB_CopyFromBank5

DB_TagReward:
; Prize money: the first trainer's (saved) + the partner's own (its class's
; base reward x the level of its last Pokemon, [wCurPartyLevel] after its
; party was read). [wOtherTrainerClass] = the partner's class.
	ld a, [wOtherTrainerClass]
	dec a
	ld hl, TrainerClassAttributes + TRNATTR_BASEMONEY
	ld bc, NUM_TRAINER_ATTRIBUTES
	call AddNTimes
	ld a, BANK(TrainerClassAttributes)
	call GetFarByte
	ldh [hMultiplicand + 2], a
	xor a
	ldh [hMultiplicand + 0], a
	ldh [hMultiplicand + 1], a
	ld a, [wCurPartyLevel]
	ldh [hMultiplier], a
	call Multiply
	; + the first trainer's
	ld hl, wDBTagRewardA
	ld de, wBattleReward
	ld bc, 3
	call DB_CopyFromBank5
	ld hl, wBattleReward + 2
	ldh a, [hProduct + 3]
	add [hl]
	ld [hld], a
	ldh a, [hProduct + 2]
	adc [hl]
	ld [hld], a
	ld a, 0
	adc [hl]
	ld [hl], a
	ret

DB_TagWinTexts::
; Farcalled from WinTrainerBattle after the first trainer's texts: the tag
; partner is defeated too, and says its own line if the script gave one
; (tagwintext).
	ld a, [wDoubleBattle]
	and a
	ret z
	call DB_IsTag
	ret z
	ld a, 1
	call DB_TagUseNames
	ld hl, DBText_EnemyWasDefeated
	call BattleTextbox
IF DEF(DEBUG_BATTLE)
	ldh a, [hDebugActive]
	and a
	jr nz, .done ; generated battles have no script texts
ENDC
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBTagWinText)
	ldh [rSVBK], a
	ld a, [wDBTagWinText]
	ld l, a
	ld a, [wDBTagWinText + 1]
	ld h, a
	ld a, [wDBTagWinTextBank]
	ld b, a
	pop af
	ldh [rSVBK], a
	ld a, h
	or l
	jr z, .done
	ld a, b
	call FarPrintText
	call WaitBGMap
	call WaitPressAorB_BlinkCursor
.done
	xor a
	jp DB_TagUseNames

DBText_EnemyWasDefeated:
	text "<ENEMY>"
	line "was defeated!"
	prompt

DB_IsTag::
; nz if this is a tag battle (two trainers)
	ld hl, wDBTagSplit
	call DB_PeekBank5
	and a
	ret

DB_TagAIOwner::
; a = enemy position about to run trainer AI (move, target, switch, item or
; replacement choice). In a tag battle the right-hand position decides as the
; partner: its class, ID and names, and its own items and AI flags. Always
; pair with DB_TagAIOwnerEnd.
	cp DB_ENEMY_RIGHT
	ret nz
	call DB_IsTag
	ret z
	ld a, [wDBTagUsingB]
	and a
	ret nz
	ld a, 1
	call DB_TagUseNames
	jr DB_TagSwapAIState

DB_TagAIOwnerEnd::
; back to the first trainer (harmless if DB_TagAIOwner did nothing)
	call DB_IsTag
	ret z
	ld a, [wDBTagUsingB]
	and a
	ret z
	xor a
	call DB_TagUseNames
DB_TagSwapAIState:
	ld de, wDBTagAIState
	ld hl, wEnemyTrainerItem1
	call .swap
	ld hl, wEnemyTrainerItem2
	call .swap
	ld hl, wEnemyTrainerAIFlags
	call .swap
	ld hl, wEnemyTrainerAIFlags + 1
.swap
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBTagAIState)
	ldh [rSVBK], a
	ld a, [de]
	ld b, [hl]
	ld [hl], a
	ld a, b
	ld [de], a
	inc de
	pop af
	ldh [rSVBK], a
	ret

DB_AIOwnTeam::
; d = OT party count -> e = first slot, d = number of slots of the team that
; the battler at [wDBAIPos] belongs to (a tag battle splits the party).
	ld e, 0
	ld hl, wDBTagSplit
	call DB_PeekBank5
	and a
	ret z
	ld b, a
	ld a, [wDBAIPos]
	cp DB_ENEMY_LEFT
	jr nz, .right
	ld d, b
	ret
.right
	ld e, b
	ld a, d
	sub b
	ld d, a
	ret

DB_TagUseNames::
; a = 1: the partner speaks next (<ENEMY> prints its class and name);
; a = 0: back to the first trainer. Always pair 1 with 0.
	ld [wDBTagUsingB], a
	and a
	jr nz, DB_TagNamesB
	; restore the first trainer's ids
	ld hl, wDBTagIDsA
	ld de, wDBGfxTmp
	ld bc, 3
	call DB_CopyFromBank5
	ld a, [wDBGfxTmp]
	ld [wTrainerClass], a
	ld a, [wDBGfxTmp + 1]
	ld [wOtherTrainerClass], a
	ld a, [wDBGfxTmp + 2]
	ld [wOtherTrainerID], a
DB_TagNamesA:
	ld hl, wDBTagNameA
	ld de, wDBTagClassA
	jr DB_TagNamesCopy
DB_TagNamesB:
	ld a, [wTrainerClass]
	ld [wDBGfxTmp], a
	ld a, [wOtherTrainerClass]
	ld [wDBGfxTmp + 1], a
	ld a, [wOtherTrainerID]
	ld [wDBGfxTmp + 2], a
	ld hl, wDBGfxTmp
	ld de, wDBTagIDsA
	ld bc, 3
	call DB_CopyToBank5
	ld hl, wDBTagTrainerClass
	call DB_PeekBank5
	ld [wTrainerClass], a
	ld [wOtherTrainerClass], a
	ld hl, wDBTagTrainerID
	call DB_PeekBank5
	ld [wOtherTrainerID], a
	ld hl, wDBTagNameB
	ld de, wDBTagClassB
DB_TagNamesCopy:
	push de
	ld de, wOTPlayerName
	ld bc, NAME_LENGTH
	call DB_CopyFromBank5
	pop hl
	ld de, wOTClassName
	ld bc, TRAINER_CLASS_NAME_LENGTH
	jp DB_CopyFromBank5

DB_CopyEntry:
; list hl, entry size bc: copy entry e over entry d (same WRAM bank).
; Preserves de.
	push de
	push bc
	push hl
	ld a, e
	call AddNTimes ; hl = source entry
	ld a, l
	ld [wDBMaxHPTmp], a
	ld a, h
	ld [wDBMaxHPTmp + 1], a
	pop hl
	pop bc
	pop de
	push de
	push bc
	ld a, d
	call AddNTimes ; hl = destination entry
	ld d, h
	ld e, l
	ld a, [wDBMaxHPTmp]
	ld l, a
	ld a, [wDBMaxHPTmp + 1]
	ld h, a
	pop bc
	call CopyBytes
	pop de
	ret

DB_CopyFromBank5:
; bc bytes from hl (WRAMX bank 5) to de (WRAM0 / the current bank)
.loop
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBTagSaveCount)
	ldh [rSVBK], a
	ld a, [hli]
	ld [wDBGfxTmp + 3], a
	pop af
	ldh [rSVBK], a
	ld a, [wDBGfxTmp + 3]
	ld [de], a
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ret

DB_CopyToBank5:
; bc bytes from hl (WRAM0/1) to de (the tag save buffers' WRAMX bank)
	push af
.loop
	ld a, [hli]
	push hl
	push af
	ldh a, [rSVBK]
	ld h, a
	ld a, BANK(wDBTagSaveCount)
	ldh [rSVBK], a
	pop af
	ld [de], a
	ld a, h
	ldh [rSVBK], a
	pop hl
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .loop
	pop af
	ret

; ---------------------------------------------------------------------------
; Small helpers

DB_IsDouble::
; nz if the current battle is a double battle (wBattleMode must be set).
	ld a, [wBattleMode]
	and a
	ret z
	ld a, [wDoubleBattle]
	and a
	ret

DB_GetBlock::
; a = position -> hl = its block in wDBBattlers (WRAMX bank 5).
	push bc
	ld hl, wDBBattlers
	ld bc, DB_BATTLER_BLOCK_SIZE
	call AddNTimes
	pop bc
	ret

DB_ReadBlockByte::
; a = position, c = DBB_* offset -> a = that byte of the block.
; Reads the block, so callers holding a loaded battler must DB_StoreLoaded first.
	push hl
	push bc
	call DB_GetBlock
	ld b, 0
	add hl, bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBBattlers)
	ldh [rSVBK], a
	ld c, [hl]
	pop af
	ldh [rSVBK], a
	ld a, c
	pop bc
	pop hl
	ret

DB_WriteBlockByte::
; a = position, c = DBB_* offset, b = value. Preserves all registers.
	push af
	push hl
	push de
	push bc
	ld d, b
	call DB_GetBlock
	ld b, 0
	add hl, bc
	ldh a, [rSVBK]
	ld e, a
	ld a, BANK(wDBBattlers)
	ldh [rSVBK], a
	ld [hl], d
	ld a, e
	ldh [rSVBK], a
	pop bc
	pop de
	pop hl
	pop af
	ret

DB_ReadVar::
; a = index into the per-position arrays, hl = array (bank 5) -> a = value.
; Preserves everything else.
	push hl
	push bc
	ld c, a
	ld b, 0
	add hl, bc
	ldh a, [rSVBK]
	ld b, a
	ld a, BANK(wDBActive)
	ldh [rSVBK], a
	ld c, [hl]
	ld a, b
	ldh [rSVBK], a
	ld a, c
	pop bc
	pop hl
	ret

DB_WriteVar::
; a = index, hl = array (bank 5), b = value. Preserves all registers.
	push af
	push hl
	push de
	push bc
	ld c, a
	ld e, b
	ld b, 0
	add hl, bc
	ldh a, [rSVBK]
	ld d, a
	ld a, BANK(wDBActive)
	ldh [rSVBK], a
	ld [hl], e
	ld a, d
	ldh [rSVBK], a
	pop bc
	pop de
	pop hl
	pop af
	ret

DB_IsActive::
; a = position -> nz if a battler occupies it (and it hasn't fainted away).
	push hl
	ld hl, wDBActive
	call DB_ReadVar
	pop hl
	and a
	ret

DB_GetArea:
; a = position -> a = 0 if it naturally lives in the player area, 1 if enemy
	and 1
	ret

DB_UserPosition::
; Position in the user's working area, even if the pair is mirrored.
	ldh a, [hBattleTurn]
	and a
	ld a, [wDBLoadedPlayer]
	ret z
	ld a, [wDBLoadedEnemy]
	ret

DB_TargetPosition::
; Position in the opposite working area.
	ldh a, [hBattleTurn]
	and a
	ld a, [wDBLoadedEnemy]
	ret z
	ld a, [wDBLoadedPlayer]
	ret

DB_EffectiveAbilityAt::
; a = position -> a = live ability after field suppression. Preserves bc/de.
; Read the working copy when present, including during a hit on an ally.
	cp NUM_DB_POSITIONS
	jr nc, .none
	call DB_LiveAbilityAt
	and a
	ret z
	push bc
	ld b, a
	farcall_a GetAbilityFlags
	and ABILFLAG_NO_SUPPRESS
	jr nz, .active
	ld a, [wSelfdestructGasTurn]
	and a
	jr nz, .suppressed
	ld c, 0
.gas
	ld a, c
	call DB_LiveAbilityAt
	cp NEUTRALIZING_GAS
	jr z, .suppressed
	inc c
	ld a, c
	cp NUM_DB_POSITIONS
	jr c, .gas
.active
	ld a, b
	pop bc
	ret
.suppressed
	pop bc
.none
	xor a
	ret

DB_OtherFoeDefenses::
; Download: the target's partner's Defense in bc and Special Defense in de
; (with stat stages, as the loaded foe's), or 0 and 0 if nobody is there.
	call DB_TargetPosition
	xor 2
	ld h, a
	call DB_IsActive
	ld bc, 0
	ld d, b
	ld e, c
	ret z
	ld a, h
	call DB_GetHPNonzero
	ret z
	ld a, h
	ld c, DBB_MON + DB_MON_DEFENSE
	call DB_ReadBlockByte
	ld d, a
	ld a, h
	ld c, DBB_MON + DB_MON_DEFENSE + 1
	call DB_ReadBlockByte
	ld e, a
	push de
	ld a, h
	ld c, DBB_MON + DB_MON_SPCLDEF
	call DB_ReadBlockByte
	ld d, a
	ld a, h
	ld c, DBB_MON + DB_MON_SPCLDEF + 1
	call DB_ReadBlockByte
	ld e, a
	pop bc
	ret

DB_CopyBannerNick::
; Copy an off-pair holder's nickname without changing the loaded pair.
	call DB_GetBlock
	ld bc, DBB_NICK
	add hl, bc
	ld de, wStringBuffer2
	ld bc, MON_NAME_LENGTH
	jp DB_CopyFromBank5

; ---------------------------------------------------------------------------
; Transfer one battler between its block and a working area.
;
; a = position, [wDBTmpArea] = 0 player area / 1 enemy area,
; [wDBTmpDir] = 0 block -> area (load) / 1 area -> block (store)
; Preserves the caller's WRAM bank.

DB_Transfer:
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, b
	call DB_GetBlock ; hl = block
	ld de, DBBattlerVars
.entry
	ld a, [de]
	cp -1
	jr z, .bits
	; pick the half of the entry for the target area
	ld a, [wDBTmpArea]
	and a
	jr z, .got_half
	inc de
	inc de
	inc de
.got_half
	ld a, [de] ; area bank
	ld [wDBTmpBank], a
	inc de
	ld a, [de]
	ld c, a ; area address low
	inc de
	ld a, [de]
	ld b, a ; area address high
	inc de
	ld a, [wDBTmpArea]
	and a
	jr nz, .skip_other_half
	inc de
	inc de
	inc de
.skip_other_half
	ld a, [de] ; size
	inc de
	push de
	ld e, a
	; bc = area address, hl = block cursor, e = count
	ld a, b
	or c
	jr z, .no_area ; this field has no home in this area
.copy
	ld a, [wDBTmpDir]
	and a
	jr nz, .store_byte
	; load: block -> area
	ld a, BANK(wDBBattlers)
	ldh [rSVBK], a
	ld d, [hl]
	ld a, [wDBTmpBank]
	ldh [rSVBK], a
	ld a, d
	ld [bc], a
	jr .next_byte
.store_byte
	ld a, [wDBTmpBank]
	ldh [rSVBK], a
	ld a, [bc]
	ld d, a
	ld a, BANK(wDBBattlers)
	ldh [rSVBK], a
	ld [hl], d
.next_byte
	inc hl
	inc bc
	dec e
	jr nz, .copy
	pop de
	jr .entry

.no_area
	ld a, e
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	pop de
	jr .entry

.bits
	ld de, DBBattlerBits
.bit_entry
	ld a, [de]
	cp -1
	jr z, .done
	ld [wDBTmpBank], a
	inc de
	ld a, [de]
	ld c, a
	inc de
	ld a, [de]
	ld b, a
	inc de
	ld a, [wDBTmpArea]
	and a
	ld a, [de] ; player mask
	inc de
	jr z, .got_mask
	ld a, [de] ; enemy mask
.got_mask
	inc de
	push de
	ld e, a ; mask
	ld a, [wDBTmpDir]
	and a
	jr nz, .store_bit
	; load: block byte (0/1) -> set or clear the mask bit
	ld a, BANK(wDBBattlers)
	ldh [rSVBK], a
	ld d, [hl]
	ld a, [wDBTmpBank]
	ldh [rSVBK], a
	ld a, e
	cpl
	ld e, a
	ld a, [bc]
	and e
	ld [bc], a
	ld a, d
	and a
	jr z, .bit_next
	ld a, e
	cpl
	ld e, a
	ld a, [bc]
	or e
	ld [bc], a
	jr .bit_next
.store_bit
	ld a, [wDBTmpBank]
	ldh [rSVBK], a
	ld a, [bc]
	and e
	ld d, 0
	jr z, .write_bit
	inc d
.write_bit
	ld a, BANK(wDBBattlers)
	ldh [rSVBK], a
	ld [hl], d
.bit_next
	inc hl
	pop de
	jr .bit_entry

.done
	pop af
	ldh [rSVBK], a
	ret

DB_LoadToArea:
; a = position, c = area
	push af
	ld a, c
	ld [wDBTmpArea], a
	xor a
	ld [wDBTmpDir], a
	pop af
	jp DB_Transfer

DB_StoreFromArea:
; a = position, c = area
	push af
	ld a, c
	ld [wDBTmpArea], a
	ld a, 1
	ld [wDBTmpDir], a
	pop af
	jp DB_Transfer

; ---------------------------------------------------------------------------
; Side state exchange for mirrored pairs.

DB_SideCopy:
; [wDBTmpDir]: 0 = stash area c's side state, 1 = restore area c from the stash,
; 2 = copy the other area's side state into area c, 3 = snapshot area c's
; side state (as just copied), 4 = apply area c's changes since that snapshot
; to the other area (the same side's real state; bitwise, so changes the other
; area made meanwhile are kept).
	ldh a, [rSVBK]
	push af
	ld hl, wDBSideStash
	ld de, DBSideVars
.entry
	ld a, [de]
	cp -1
	jp z, .done
	push hl
	; this area's half -> wDBTmpBank/Addr; other half -> wDBTmpBank2/Addr2
	ld a, c
	and a
	jr z, .area_player
	inc de
	inc de
	inc de
	call .read_half ; enemy half = this area
	dec de
	dec de
	dec de
	dec de
	dec de
	dec de
	call .read_half_other ; player half = other area
	inc de
	inc de
	inc de
	jr .got
.area_player
	call .read_half
	call .read_half_other
.got
	ld a, [de] ; size
	inc de
	pop hl
	push de
	ld e, a
.copy
	ld a, [wDBTmpDir]
	and a
	jr z, .stash
	dec a
	jr z, .restore
	dec a
	jr z, .other_to_this
	dec a
	jr z, .snapshot
	; 4: merge
	call .read_this ; current value in this (mirrored) area
	ld b, a
	push hl
	push de
	ld de, wDBSideOrig - wDBSideStash
	add hl, de
	pop de
	ld a, BANK(wDBSideOrig)
	ldh [rSVBK], a
	ld a, [hl] ; the value when the mirror began
	xor b
	ld d, a ; bits the mirrored battler changed
	ld a, [wDBTmpBank2]
	ldh [rSVBK], a
	ld a, [wDBTmpAddr2]
	ld l, a
	ld a, [wDBTmpAddr2 + 1]
	ld h, a
	ld a, [hl]
	xor d
	ld [hli], a
	ld a, l
	ld [wDBTmpAddr2], a
	ld a, h
	ld [wDBTmpAddr2 + 1], a
	pop hl
	jr .next
.snapshot
	call .read_this
	ld b, a
	push hl
	push de
	ld de, wDBSideOrig - wDBSideStash
	add hl, de
	ld a, BANK(wDBSideOrig)
	ldh [rSVBK], a
	ld [hl], b
	pop de
	pop hl
	jr .next
.other_to_this
	; other area -> this area
	push de
	ld a, [wDBTmpBank2]
	ldh [rSVBK], a
	ld a, [wDBTmpAddr2]
	ld e, a
	ld a, [wDBTmpAddr2 + 1]
	ld d, a
	ld a, [de]
	inc de
	ld b, a
	ld a, e
	ld [wDBTmpAddr2], a
	ld a, d
	ld [wDBTmpAddr2 + 1], a
	pop de
	call .write_this
	jr .next
.stash
	call .read_this
	ld b, a
	ld a, BANK(wDBSideStash)
	ldh [rSVBK], a
	ld [hl], b
	jr .next
.restore
	ld a, BANK(wDBSideStash)
	ldh [rSVBK], a
	ld b, [hl]
	call .write_this
.next
	inc hl
	dec e
	jp nz, .copy
	pop de
	jp .entry
.done
	pop af
	ldh [rSVBK], a
	ret

.read_half:
	ld a, [de]
	ld [wDBTmpBank], a
	inc de
	ld a, [de]
	ld [wDBTmpAddr], a
	inc de
	ld a, [de]
	ld [wDBTmpAddr + 1], a
	inc de
	ret

.read_half_other:
	ld a, [de]
	ld [wDBTmpBank2], a
	inc de
	ld a, [de]
	ld [wDBTmpAddr2], a
	inc de
	ld a, [de]
	ld [wDBTmpAddr2 + 1], a
	inc de
	ret

.read_this:
; a = byte at this area's cursor, cursor advances
	push de
	ld a, [wDBTmpBank]
	ldh [rSVBK], a
	ld a, [wDBTmpAddr]
	ld e, a
	ld a, [wDBTmpAddr + 1]
	ld d, a
	ld a, [de]
	inc de
	push af
	ld a, e
	ld [wDBTmpAddr], a
	ld a, d
	ld [wDBTmpAddr + 1], a
	pop af
	pop de
	ret

.write_this:
; b = byte for this area's cursor, cursor advances
	push de
	ld a, [wDBTmpBank]
	ldh [rSVBK], a
	ld a, [wDBTmpAddr]
	ld e, a
	ld a, [wDBTmpAddr + 1]
	ld d, a
	ld a, b
	ld [de], a
	inc de
	ld a, e
	ld [wDBTmpAddr], a
	ld a, d
	ld [wDBTmpAddr + 1], a
	pop de
	ret

; ---------------------------------------------------------------------------
; The working pair

DB_AreaHoldsPlayerMon::
; a = working area (0 player, 1 enemy) -> a = 1 and nz if the battler there
; belongs to the player, else a = 0 and z. Double battles mirror an ally
; target into the other area (wDBMirror); singles never do.
; Preserves bc, de and hl. (Farcall it with farcall_a.)
	push bc
	ld c, a
	ld a, [wDBMirror]
	bit 0, c
	jr z, .got_bit
	rra ; the enemy area's flag is bit 1
.got_bit
	and 1
	xor c
	xor 1 ; player mon = (area is the player's) xor (area mirrored)
	pop bc
	ret

DB_PartySyncArea:
; c = area: write the battler loaded in that area back into its party struct,
; unless the area is mirrored (it then holds the other side's mon) or the
; position is unoccupied. An empty position loads as a 0 HP placeholder whose
; party index is meaningless (0 = the first party member), and a fainted one
; committed its party record when it fainted (DB_HandleFaint).
	ld a, c
	and a
	jr nz, .enemy
	ld a, [wDBMirror]
	bit DB_MIRROR_PLAYER_AREA_F, a
	ret nz
	ld a, [wDBLoadedPlayer]
	cp DB_NO_POSITION
	ret z
	call DB_IsActive
	ret z
	push bc
	call UpdateBattleMonInParty
	pop bc
	ret
.enemy
	ld a, [wDBMirror]
	bit DB_MIRROR_ENEMY_AREA_F, a
	ret nz
	ld a, [wDBLoadedEnemy]
	cp DB_NO_POSITION
	ret z
	call DB_IsActive
	ret z
	push bc
	call UpdateEnemyMonInParty
	pop bc
	ret

DB_UnloadArea:
; c = area: store whatever battler is loaded there and mark the area empty.
	push bc
	call DB_PartySyncArea
	pop bc
	ld a, c
	and a
	ld a, [wDBLoadedPlayer]
	jr z, .got
	ld a, [wDBLoadedEnemy]
.got
	cp DB_NO_POSITION
	ret z
	push bc
	call DB_StoreFromArea
	pop bc
	ld a, DB_NO_POSITION
	call DB_SetLoaded
	ret

DB_SetLoaded:
; c = area, a = position
	push af
	ld a, c
	and a
	jr nz, .enemy
	pop af
	ld [wDBLoadedPlayer], a
	ret
.enemy
	pop af
	ld [wDBLoadedEnemy], a
	ret

DB_Unmirror::
; Undo a mirrored pair: put back each mirrored area's own side state.
	ld a, [wDBMirror]
	and a
	ret z
	bit DB_MIRROR_PLAYER_AREA_F, a
	jr z, .enemy_area
	ld c, 0
	call DB_UnloadArea
	ld c, 0
	ld a, 4
	ld [wDBTmpDir], a
	call DB_SideCopy ; what the mirrored battler changed goes to its side
	ld c, 0
	ld a, 1
	ld [wDBTmpDir], a
	call DB_SideCopy ; restore the player area's side state
.enemy_area
	ld a, [wDBMirror]
	bit DB_MIRROR_ENEMY_AREA_F, a
	jr z, .done
	ld c, 1
	call DB_UnloadArea
	ld c, 1
	ld a, 4
	ld [wDBTmpDir], a
	call DB_SideCopy
	ld c, 1
	ld a, 1
	ld [wDBTmpDir], a
	call DB_SideCopy
.done
	xor a
	ld [wDBMirror], a
	ret

DB_StoreLoaded::
; Write both loaded battlers back to their blocks (and parties) without
; unloading them. Doubles UI reads blocks, so call this before drawing.
	ld c, 0
	call DB_PartySyncArea
	ld a, [wDBLoadedPlayer]
	cp DB_NO_POSITION
	jr z, .enemy
	ld c, 0
	call DB_StoreFromArea
.enemy
	ld c, 1
	call DB_PartySyncArea
	ld a, [wDBLoadedEnemy]
	cp DB_NO_POSITION
	ret z
	ld c, 1
	jp DB_StoreFromArea

DB_UnloadAll::
	call DB_Unmirror
	ld c, 0
	call DB_UnloadArea
	ld c, 1
	jp DB_UnloadArea

DB_EnsureInArea:
; a = position, c = area: make that battler the occupant of the area.
	push af
	ld a, c
	and a
	ld a, [wDBLoadedPlayer]
	jr z, .got
	ld a, [wDBLoadedEnemy]
.got
	ld b, a
	pop af
	cp b
	ret z
	push af
	push bc
	call DB_UnloadArea
	pop bc
	pop af
	push bc
	push af
	call DB_LoadToArea
	pop af
	pop bc
	jp DB_SetLoaded

DB_LoadPair::
; b = user position, c = target position ($ff = none). Loads both into the
; working areas and sets hBattleTurn so the user is the turn holder.
; A target on the user's own side is loaded mirrored (docs section 2.5).
	ld a, b
	ld [wDBTmpUser], a
	ld a, c
	ld [wDBTmpTarget], a
	call DB_Unmirror
	; the user goes into its own area
	ld a, [wDBTmpUser]
	and 1
	ld c, a
	ld a, [wDBTmpUser]
	call DB_EnsureInArea
	ld a, [wDBTmpTarget]
	cp DB_NO_POSITION
	jr z, .no_target
	ld b, a
	ld a, [wDBTmpUser]
	xor b
	and 1
	jr z, .ally
	; natural pair: the target goes into its own area
	ld a, [wDBTmpTarget]
	and 1
	ld c, a
	ld a, [wDBTmpTarget]
	call DB_EnsureInArea
	jr .turn

.no_target
	; keep the opponent area's occupant; if it's empty, load any active foe
	ld a, [wDBTmpUser]
	and 1
	xor 1
	ld c, a
	and a
	ld a, [wDBLoadedPlayer]
	jr z, .got_opp
	ld a, [wDBLoadedEnemy]
.got_opp
	cp DB_NO_POSITION
	jr nz, .turn
	push bc
	ld a, [wDBTmpUser]
	call DB_AnyFoeOf
	pop bc
	cp DB_NO_POSITION
	jr z, .turn
	call DB_EnsureInArea
	jr .turn

.ally
	; the ally is loaded into the other area, which borrows the user's side state
	ld a, [wDBTmpUser]
	and 1
	xor 1
	ld c, a
	push bc
	call DB_UnloadArea
	pop bc
	xor a
	ld [wDBTmpDir], a
	push bc
	call DB_SideCopy ; stash the other area's own side state
	pop bc
	ld a, 2
	ld [wDBTmpDir], a
	push bc
	call DB_SideCopy ; copy the user's side state into it
	pop bc
	ld a, 3
	ld [wDBTmpDir], a
	push bc
	call DB_SideCopy ; remember it, to keep what the ally changes
	pop bc
	push bc
	ld a, [wDBTmpTarget]
	call DB_LoadToArea
	pop bc
	ld a, [wDBTmpTarget]
	call DB_SetLoaded
	ld a, c
	and a
	ld a, 1 << DB_MIRROR_PLAYER_AREA_F
	jr z, .set_mirror
	ld a, 1 << DB_MIRROR_ENEMY_AREA_F
.set_mirror
	ld [wDBMirror], a

.turn
	ld a, [wDBTmpUser]
	and 1
	ldh [hBattleTurn], a
	ret

DB_AnyFoeOf::
; a = position -> a = first active position on the other side, or $ff
	and 1
	xor 1
	ld b, a ; first candidate
	call DB_IsActive
	ld a, b
	ret nz
	add 2
	ld b, a
	call DB_IsActive
	ld a, b
	ret nz
	ld a, DB_NO_POSITION
	ret
