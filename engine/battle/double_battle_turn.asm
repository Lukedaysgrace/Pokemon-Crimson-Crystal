; Double battles: battle start, the turn loop, action ordering and execution,
; faints, end of turn and replacements. See docs/double-battles.md section 3.

; (same section as engine/battle/double_battle.asm: plain calls between the files)

; ---------------------------------------------------------------------------
; Per-position array helpers (bank 5 arrays indexed by position)

DB_GetAction:
; a = position -> a = wDBAction[position]
	push hl
	ld hl, wDBAction
	call DB_ReadVar
	pop hl
	ret

DB_SetAction:
; a = position, b = action
	push hl
	ld hl, wDBAction
	call DB_WriteVar
	pop hl
	ret

DB_SetActive:
; a = position, b = 0/1
	push hl
	ld hl, wDBActive
	call DB_WriteVar
	pop hl
	ret

DB_GetPartyIndex::
; a = position -> a = its party index (block). Stores loaded battlers first.
	push bc
	push af
	call DB_StoreLoaded
	pop af
	ld c, DBB_PARTY_INDEX
	call DB_ReadBlockByte
	pop bc
	ret

DB_GetHPNonzero::
; a = position -> nz if its block HP is nonzero (call DB_StoreLoaded first)
	push bc
	push af
	ld c, DBB_MON + DB_MON_HP
	call DB_ReadBlockByte
	ld b, a
	pop af
	push bc
	ld c, DBB_MON + DB_MON_HP + 1
	call DB_ReadBlockByte
	pop bc
	or b
	pop bc
	ret

DB_PlayerSideFarcall:
; Run the farcall at a:hl with hBattleTurn already set by DB_LoadPair.
	rst FarCall
	ret

DB_ForEachPair::
; Farcall a:hl once for each pair of facing positions (0/1, then 2/3) that
; holds at least one battler, with that pair loaded. Fainted or empty
; positions load as HP 0 placeholders, which every end-of-turn routine skips.
; Faints are resolved after each call.
	ld [wDBPairBank], a
	ld a, l
	ld [wDBPairAddr], a
	ld a, h
	ld [wDBPairAddr + 1], a
	xor a
.loop
	ld [wDBPairIndex], a
	call DB_IsActive
	jr nz, .run
	ld a, [wDBPairIndex]
	inc a
	call DB_IsActive
	jr z, .next
.run
	ld a, [wBattleEnded]
	and a
	ret nz
	ld a, [wDBPairIndex]
	call DB_LoadNaturalPair
	ld a, [wDBPairAddr]
	ld l, a
	ld a, [wDBPairAddr + 1]
	ld h, a
	ld a, [wDBPairBank]
	rst FarCall
	call DB_CheckAllFaints
.next
	ld a, [wDBPairIndex]
	add 2
	cp NUM_DB_POSITIONS
	jr c, .loop
	ret

DB_LoadNaturalPair:
; a = 0 or 2: load positions a and a+1
	ld b, a
	inc a
	ld c, a
	jp DB_LoadPair

DB_LoadSelf::
; a = position: load it as the user with any foe opposite
	ld b, a
	ld c, DB_NO_POSITION
	jp DB_LoadPair

; ---------------------------------------------------------------------------
; Battle start

DoDoubleBattle::
; Entered from DoBattle (Battle Core) when wDoubleBattle is set.
	call DB_InitBattlers
	call DB_StoreLoaded
	call DB_GfxInitScreen
	call DB_IntroEntryEffects
	call DB_CheckAllFaints
	ld a, [wBattleEnded]
	and a
	jr nz, .done
	call DB_TurnLoop
.done
	jp DB_FinishBattle

DB_InitBattlers:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBBattlers)
	ldh [rSVBK], a
	ld hl, wDBBattlers
	ld bc, wDBScratch + 32 - wDBBattlers
	xor a
	call ByteFill
	ld hl, wDBTarget
	ld bc, NUM_DB_POSITIONS
	ld a, DB_NO_POSITION
	call ByteFill
	ld hl, wDBSeedSrc
	ld bc, wDBFutureSource + NUM_DB_POSITIONS - wDBSeedSrc
	ld a, DB_NO_POSITION
	call ByteFill
	pop af
	ldh [rSVBK], a
	ld a, DB_NO_POSITION
	ld [wDBLoadedPlayer], a
	ld [wDBLoadedEnemy], a
	ld [wDBActing], a
	xor a
	ld [wDBMirror], a
	ld [wDBSpread], a
	ld [wDBSpreadHit], a
	ld a, 1
	ld [wBattleHasJustStarted], a

	; player side: the first two Pokemon able to battle
	ld a, DB_PLAYER_LEFT
	call DB_FindPlayerReserve
	jr c, .enemy
	ld [wCurPartyMon], a
	ld a, DB_PLAYER_LEFT
	call DB_SetupPlayerBattler
	ld a, DB_PLAYER_RIGHT
	call DB_FindPlayerReserve
	jr c, .enemy
	ld [wCurPartyMon], a
	ld a, DB_PLAYER_RIGHT
	call DB_SetupPlayerBattler

.enemy
	ld a, [wBattleMode]
	dec a
	jr nz, .trainer
	; wild: InitEnemyWildmon already built the left wild Pokemon
	ld c, 1
	call DB_UnloadArea
	ld a, DB_ENEMY_LEFT
	ld [wDBLoadedEnemy], a
	ld b, 1
	call DB_SetActive
	ld a, 1
	ld [wEnemyFirstImpressionFresh], a
	ld a, DB_ENEMY_LEFT
	jp DB_InitEnemyParticipants ; (unused: doubles are trainer-only)

.trainer
	ld a, DB_ENEMY_LEFT
	call DB_FindEnemyReserve
	jr c, .right
	ld a, DB_ENEMY_LEFT
	call DB_SetupEnemyBattler
.right
	ld a, DB_ENEMY_RIGHT
	call DB_FindEnemyReserve
	ret c
	ld a, DB_ENEMY_RIGHT
	jp DB_SetupEnemyBattler

DB_SetupPlayerBattler:
; a = position, [wCurPartyMon] = party index. Builds the battler in the
; player area (left loaded there).
	push af
	call DB_Unmirror
	ld c, 0
	call DB_UnloadArea
	; As in singles, the newcomer takes over from whoever held this position,
	; so what belongs to the position (a pending Wish) carries over. The area
	; may have held the partner, whose state must not be inherited.
	pop af
	push af
	ld c, 0
	call DB_LoadToArea
	ld a, [wCurPartyMon]
	ld [wCurBattleMon], a
	farcall InitBattleMon
	farcall ResetPlayerStatLevels
	farcall NewBattleMonStatus
	xor a
	ld [wPlayerIsSwitching], a
	ld [wPlayerSubstituteHP], a
	ld [wPlayerTrappingMove], a
	ld [wPlayerWrapCount], a
	ld [wPlayerCharging], a
	ld [wPlayerTauntCount], a
	ld [wPlayerYawnCount], a
	ld [wCurMoveNum], a
	ld [wCurPlayerMove], a
	pop af
	ld [wDBLoadedPlayer], a
	farcall_a DB_ClearLinks
	ld a, [wDBLoadedPlayer]
	ld b, 1
	call DB_SetActive
	ld c, 0
	call DB_ApplyBaton
	; this battler now faces every active foe
	ld a, [wCurBattleMon]
	jp DB_AddParticipantAll

DB_SetupEnemyBattler:
; a = position, b = OT party index. Builds the battler in the enemy area.
	push af
	push bc
	call DB_Unmirror
	ld c, 1
	call DB_UnloadArea
	pop bc
	pop af
	push af
	push bc
	ld c, 1
	call DB_LoadToArea ; (see DB_SetupPlayerBattler)
	pop bc
	farcall LoadEnemyMonToSwitchTo
	ld a, [wCurPartyMon]
	ld [wCurOTMon], a
	farcall NewEnemyMonStatus
	farcall ResetEnemyStatLevels
	farcall ToxicRestoreEnemy_Core
	xor a
	ld [wEnemyIsSwitching], a
	ld [wEnemySubstituteHP], a
	ld [wEnemyTrappingMove], a
	ld [wEnemyWrapCount], a
	ld [wEnemyCharging], a
	ld [wEnemyTauntCount], a
	ld [wEnemyYawnCount], a
	ld [wCurEnemyMove], a
	ld [wCurEnemyMoveNum], a
	pop af
	ld [wDBLoadedEnemy], a
	push af
	farcall_a DB_ClearLinks
	ld a, [wDBLoadedEnemy]
	ld b, 1
	call DB_SetActive
	ld c, 1
	call DB_ApplyBaton
	pop af
	jp DB_InitEnemyParticipants

DB_FindPlayerReserve::
; a = position about to be filled -> a = party index of a Pokemon able to
; battle that isn't on the field; carry if there is none.
	ld [wDBTmpPos], a
	call DB_StoreLoaded
	xor a
.loop
	ld [wDBReserveIndex], a
	ld hl, wPartyCount
	cp [hl]
	jr nc, .none
	ld c, a
	farcall CheckPlayerPartySlotForBattle
	jr z, .next
	; skip the battlers already out (both player positions)
	ld a, DB_PLAYER_LEFT
	call .is_out
	jr z, .next
	ld a, DB_PLAYER_RIGHT
	call .is_out
	jr z, .next
	ld a, [wDBReserveIndex]
	and a
	ret
.next
	ld a, [wDBReserveIndex]
	inc a
	jr .loop
.none
	scf
	ret

.is_out
; z if position a is active and holds the index (the position being filled
; counts too: a Pokemon switching out can't come back in)
	ld b, a
	call DB_IsActive
	jr z, .not_out
	ld a, b
	ld c, DBB_PARTY_INDEX
	call DB_ReadBlockByte
	ld b, a
	ld a, [wDBReserveIndex]
	cp b
	ret
.not_out
	or 1
	ret

DB_FindEnemyReserve::
; a = enemy position -> b = OT party index of a Pokemon that can come in;
; carry if none. Tag battles: each trainer only sends from its own team.
	ld [wDBTmpPos], a
	call DB_StoreLoaded
	ld a, [wBattleMode]
	dec a
	jr z, .none ; wild Pokemon have no reserves
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBTagSplit)
	ldh [rSVBK], a
	ld a, [wDBTagSplit]
	ld e, a
	pop af
	ldh [rSVBK], a
	; d = first index, e = end
	ld d, 0
	ld a, e
	and a
	jr z, .whole_party
	ld a, [wDBTmpPos]
	cp DB_ENEMY_LEFT
	jr z, .range_done ; 0 .. split
	ld d, e
.whole_party
	ld a, [wOTPartyCount]
	ld e, a
.range_done
	ld a, d
.loop
	ld [wDBReserveIndex], a
	cp e
	jr nc, .none
	push de
	ld hl, wOTPartyMon1HP
	call GetPartyLocation
	ld a, [hli]
	or [hl]
	jr z, .next
	; not already out on either enemy position (this one too: a Pokemon
	; switching out can't come back in)
	ld a, [wDBTmpPos]
	xor 2
	call .is_out
	jr z, .next
	ld a, [wDBTmpPos]
	call .is_out
	jr z, .next
.found
	pop de
	ld a, [wDBReserveIndex]
	ld b, a
	and a
	ret
.next
	pop de
	ld a, [wDBReserveIndex]
	inc a
	jr .loop
.none
	scf
	ret

.is_out
; z if position a is active and holds [wDBReserveIndex]
	ld b, a
	call DB_IsActive
	jr z, .not_out
	ld a, b
	ld c, DBB_PARTY_INDEX
	call DB_ReadBlockByte
	ld b, a
	ld a, [wDBReserveIndex]
	cp b
	ret
.not_out
	or 1
	ret

; ---------------------------------------------------------------------------
; Experience participants: a player Pokemon earns EXP for every foe it was on
; the field with.

DB_InitEnemyParticipants:
; a = enemy position: participants = the active player battlers
	srl a
	ld [wDBTmpIndex], a
	call DB_StoreLoaded
	ld e, 0
	ld a, DB_PLAYER_LEFT
	call .add
	ld a, DB_PLAYER_RIGHT
	call .add
	ld a, [wDBTmpIndex]
	ld b, e
	push bc
	ld hl, wDBParticipants
	call DB_WriteVar
	pop bc
	ld a, [wDBTmpIndex]
	ld hl, wDBParticipantsAll
	jp DB_WriteVar
.add
	ld b, a
	call DB_IsActive
	ret z
	ld a, b
	ld c, DBB_PARTY_INDEX
	call DB_ReadBlockByte
	call DB_PartyBit
	or e
	ld e, a
	ret

DB_PartyBit:
; a = party index -> a = 1 << a
	ld b, a
	ld a, 1
	inc b
.loop
	dec b
	ret z
	add a
	jr .loop

DB_AddParticipantAll:
; a = player party index: mark it as a participant against both foes
	call DB_PartyBit
	ld e, a
	xor a
.loop
	push af
	ld hl, wDBParticipants
	call DB_ReadVar
	or e
	ld b, a
	pop af
	push af
	ld hl, wDBParticipants
	call DB_WriteVar
	pop af
	push af
	ld hl, wDBParticipantsAll
	call DB_ReadVar
	or e
	ld b, a
	pop af
	push af
	ld hl, wDBParticipantsAll
	call DB_WriteVar
	pop af
	inc a
	cp 2
	jr c, .loop
	ret

DB_RemoveParticipant:
; a = player party index: it fainted, so it no longer earns EXP
	call DB_PartyBit
	cpl
	ld e, a
	xor a
.loop
	push af
	ld hl, wDBParticipants
	call DB_ReadVar
	and e
	ld b, a
	pop af
	push af
	ld hl, wDBParticipants
	call DB_WriteVar
	pop af
	inc a
	cp 2
	jr c, .loop
	ret

; ---------------------------------------------------------------------------
; Entry effects (hazards and entry abilities)

DB_IntroEntryEffects:
; Every battler's entry abilities at battle start, fastest first.
	call DB_SpeedOrder
	ld hl, wDBOrder
	ld de, wDBSendQueue
	ld bc, NUM_DB_POSITIONS
	ld a, BANK(wDBOrder)
	call FarCopyWRAM
	jp DB_RunSendQueue

DB_SortSendQueue:
; Pokemon sent out together: their entry effects run fastest first.
	ld a, [wDBQueueLen]
	cp 2
	ret c
	; e = the queued positions, a bit each
	ld e, 0
	ld c, 0
.collect
	ld a, c
	ld hl, wDBSendQueue
	call DB_ReadVar
	call DB_PartyBit
	or e
	ld e, a
	inc c
	ld a, [wDBQueueLen]
	cp c
	jr nz, .collect
	push de
	call DB_SpeedOrder
	pop de
	; the queue again, in that order
	ld d, 0
	ld c, 0
.sort
	ld a, c
	ld hl, wDBOrder
	call DB_ReadVar
	cp DB_NO_POSITION
	ret z
	push af
	call DB_PartyBit
	pop hl
	and e
	jr z, .next
	ld b, h ; the position
	ld a, d
	ld hl, wDBSendQueue
	call DB_WriteVar
	inc d
.next
	inc c
	ld a, c
	cp NUM_DB_POSITIONS
	jr c, .sort
	ret

DB_RunSendQueue:
; Run entry effects for each position in wDBSendQueue ($ff-terminated).
	xor a
.loop
	ld [wDBTmpIndex], a
	cp NUM_DB_POSITIONS
	ret nc
	ld hl, wDBSendQueue
	call DB_ReadVar
	cp DB_NO_POSITION
	ret z
	ld b, a
	call DB_IsActive
	jr z, .next
	ld a, b
	call DB_RunEntry
	ld a, [wBattleEnded]
	and a
	ret nz
.next
	ld a, [wDBTmpIndex]
	inc a
	jr .loop

DB_RunEntry::
; a = position: its hazards and entry abilities. The ability itself visits
; each foe when appropriate, including when triggered outside send-out.
	ld [wDBTmpPos], a
	call DB_AnyFoeOf
	ld c, a
	ld a, [wDBTmpPos]
	ld b, a
	call DB_LoadPair
	; a player entrant holding Amulet Coin arms the prize bonus (as singles'
	; send-out does)
	ld a, [wDBTmpPos]
	and 1
	jr nz, .not_player
	farcall CheckAmuletCoin_Core
.not_player
	ld a, [wDBTmpIndex]
	push af
	farcall SpikesDamageAndEntryAbilities
	pop af
	ld [wDBTmpIndex], a
	ret

; ---------------------------------------------------------------------------
; The turn loop

DB_TurnLoop:
.loop
IF DEF(DEBUG_BATTLE)
	call DB_DebugAnimSweep
	ld a, DB_PLAYER_LEFT
	call DB_LoadNaturalPair
	call DB_StoreLoaded
	farcall DebugBattleTurnHook
	ret c
ENDC
	call DB_StartOfTurn
	ld a, [wBattleEnded]
	and a
	ret nz
	call DB_SelectPlayerActions
	ret c
	ld a, [wBattleEnded]
	and a
	ret nz
	call DB_SelectEnemyActions
	call DB_ComputeOrder
	call DB_ExecuteActions
	ld a, [wBattleEnded]
	and a
	ret nz
	call DB_EndOfTurn
	ld a, [wBattleEnded]
	and a
	ret nz
	call DB_Replacements
	ld a, [wBattleEnded]
	and a
	ret nz
	jr .loop

IF DEF(DEBUG_BATTLE)
DB_DebugAnimSweep:
; Debug ROM, harness-driven (tools/battletest/anim_sweep.py): play every
; move's animation from wDBSweepMove to wDBSweepEnd for each user/target
; pair in DB_SweepCombos, stopping at DB_DebugSweepCheck.hook after each so
; the harness can compare the screen with the one before.
	ld hl, wDBSweepActive
	call DB_PeekBank5
	and a
	ret z
	call DB_StoreLoaded
	ld a, $ff
	call DB_DebugSweepCheck ; the baseline
.move
	; done when move > end
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBSweepMove)
	ldh [rSVBK], a
	ld hl, wDBSweepMove
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld hl, wDBSweepEnd
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop af
	ldh [rSVBK], a
	; hl - de < 0 -> done
	ld a, l
	sub e
	ld a, h
	sbc d
	jr c, .done
	xor a
.combo
	push af
	add a
	ld c, a
	ld b, 0
	ld hl, DB_SweepCombos
	add hl, bc
	ld a, [hli]
	ld b, a
	ld c, [hl]
	call DB_LoadPair
	xor a
	ld [wNumHits], a
	ld [wBattleAnimParam], a
	ld [wKickCounter], a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBSweepMove)
	ldh [rSVBK], a
	ld a, [wDBSweepMove]
	ld e, a
	ld a, [wDBSweepMove + 1]
	ld d, a
	pop af
	ldh [rSVBK], a
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	farcall PlayBattleAnim
	pop af
	push af
	call DB_DebugSweepCheck
	call DB_StoreLoaded
	call DB_GfxRedrawField ; undo whatever the animation left
	pop af
	inc a
	cp (DB_SweepCombos.end - DB_SweepCombos) / 2
	jr c, .combo
	; next move
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBSweepMove)
	ldh [rSVBK], a
	ld hl, wDBSweepMove
	inc [hl]
	jr nz, .no_carry
	inc hl
	inc [hl]
.no_carry
	pop af
	ldh [rSVBK], a
	jp .move
.done
	xor a
	ld b, a
	ld hl, wDBSweepActive
	call DB_PokeBank5
	ld a, $fe
	jp DB_DebugSweepCheck

; Script tests (tools/battletest/doubles_script_test.py queues these from the
; overworld): the doublebattle / tagbattle / tagwintext macros as a map
; script would use them.
DebugDoublesScript::
	givepoke MEWTWO, 100
	givepoke MEW, 100
	doublebattle
	loadtrainer SCHOOLBOY, JACK1
	startbattle
	reloadmapafterbattle
	end

; No doublebattle command: TWINS is in DoubleBattleClasses.
DebugTwinsScript::
	givepoke MEWTWO, 100
	givepoke MEW, 100
	loadtrainer TWINS, AMYANDMAY1
	startbattle
	reloadmapafterbattle
	end

DebugTagScript::
	givepoke MEWTWO, 100
	givepoke MEW, 100
	tagbattle YOUNGSTER, MIKEY
	tagwintext .MikeyBeaten
	loadtrainer SCHOOLBOY, JACK1
	startbattle
	reloadmapafterbattle
	end

.MikeyBeaten:
	text "MIKEY: Aww, we"
	line "lost together!"
	prompt

DB_DebugSweepCheck:
; a = combo index ($ff baseline, $fe done)
	ld b, a
	ld hl, wDBSweepCombo
	call DB_PokeBank5
	ld c, 10
	call DelayFrames
.hook
	ret

DB_SweepCombos:
; user, target
	db DB_PLAYER_LEFT,  DB_ENEMY_LEFT
	db DB_PLAYER_LEFT,  DB_ENEMY_RIGHT
	db DB_PLAYER_RIGHT, DB_ENEMY_LEFT
	db DB_PLAYER_RIGHT, DB_ENEMY_RIGHT
	db DB_ENEMY_LEFT,   DB_PLAYER_LEFT
	db DB_ENEMY_LEFT,   DB_PLAYER_RIGHT
	db DB_ENEMY_RIGHT,  DB_PLAYER_LEFT
	db DB_ENEMY_RIGHT,  DB_PLAYER_RIGHT
	db DB_PLAYER_LEFT,  DB_PLAYER_RIGHT
	db DB_PLAYER_RIGHT, DB_PLAYER_LEFT
	db DB_ENEMY_LEFT,   DB_ENEMY_RIGHT
	db DB_ENEMY_RIGHT,  DB_ENEMY_LEFT
.end
ENDC

DB_FinishBattle:
; Leave the leftmost active battlers loaded for the post-battle code.
	call DB_Unmirror
	call DB_StoreLoaded
	ld a, DB_PLAYER_LEFT
	call DB_IsActive
	ld b, DB_PLAYER_LEFT
	jr nz, .got_player
	ld b, DB_PLAYER_RIGHT
.got_player
	ld a, DB_ENEMY_LEFT
	call DB_IsActive
	ld c, DB_ENEMY_LEFT
	jr nz, .got_enemy
	ld c, DB_ENEMY_RIGHT
.got_enemy
	call DB_LoadPair
	call DB_StoreLoaded
	xor a
	ld [wDBSpread], a
	ld [wDBSpreadHit], a
	jp DB_ClearPendingExtras ; one-shot staging is spent

DB_StartOfTurn:
	xor a
	ld [wBattleHasJustStarted], a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ld [wCriticalHit], a
	ld [wAISabrinaRead], a
	ld [wForcedSwitch], a
	; per-battler resets, done in the blocks
	call DB_UnloadAll
	call DB_ValidateBinds
	farcall DB_ValidateLinks
	xor a
.reset
	ld [wDBTmpIndex], a
	ld b, 0
	ld hl, wDBActed
	call DB_WriteVar
	ld c, DBB_IS_SWITCHING
	call DB_WriteBlockByte
	ld c, DBB_JUST_FROZEN
	call DB_WriteBlockByte
	ld c, DBB_SUBSTATUS + 2 ; SubStatus3
	call DB_ReadBlockByte
	res SUBSTATUS_FLINCHED, a
	ld b, a
	ld a, [wDBTmpIndex]
	call DB_WriteBlockByte
	; Bide remembers the last direct attacker across both storage turns.
	; Counter and Mirror Coat still clear their damage history below.
	bit SUBSTATUS_BIDE, b
	jr nz, .keep_source
	ld b, DB_NO_POSITION
	ld hl, wDBCounterSrc
	call DB_WriteVar
.keep_source
	ld b, DBACTION_NONE
	call DB_SetAction
	ld a, [wDBTmpIndex]
	inc a
	cp NUM_DB_POSITIONS
	jr c, .reset
	; per-pair start-of-turn upkeep
	ld a, BANK(PromoteCudChewFlags)
	ld hl, PromoteCudChewFlags
	call DB_ForEachPair
	ld a, BANK(ResetCounterHitHistory_Core)
	ld hl, ResetCounterHitHistory_Core
	call DB_ForEachPair
	ld a, BANK(HandleBerserkGene)
	ld hl, HandleBerserkGene
	jp DB_ForEachPair

; ---------------------------------------------------------------------------
; Action selection

DB_SelectPlayerActions:
; Returns carry if the battle ended during selection (ran away, ...).
	ld a, DB_PLAYER_LEFT
	call .one
	ret c
	ld a, DB_PLAYER_RIGHT
.one
	ld [wDBSelecting], a
	call DB_IsActive
	ret z ; nc
	ld a, [wDBSelecting]
	call DB_AnyFoeOf
	cp DB_NO_POSITION
	ret z
	ld c, a
	ld a, [wDBSelecting]
	ld b, a
	call DB_LoadPair
	call DB_GfxShowSelecting
.menu
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	farcall CheckPlayerLockedIn
	jr c, .parse
IF DEF(DEBUG_BATTLE)
	ldh a, [hDebugActive]
	and a
	jr nz, .parse
ENDC
	farcall BattleMenu
	jr c, .quit
	ld a, [wBattleEnded]
	and a
	jr nz, .quit
.parse
	farcall ParsePlayerAction
	jr nz, .menu
	ld a, [wBattleEnded]
	and a
	jr nz, .quit
	ld a, [wBattlePlayerAction]
	cp BATTLEPLAYERACTION_SWITCH
	jr z, .switch
	and a
	jr nz, .item
	; a move: choose its target (a locked or charging move keeps the one it
	; started with)
	farcall CheckPlayerLockedIn
	jr c, .keep_target
	ld a, [wDBSelecting]
	call DB_ChooseTarget
	jr c, .menu ; backed out
.keep_target
	ld a, [wDBSelecting]
	ld b, DBACTION_MOVE
	call DB_SetAction
	call DB_GfxHideSelecting
	and a
	ret
.switch
	ld a, [wDBSelecting]
	ld b, DBACTION_SWITCH
	call DB_SetAction
	jr .chosen
.item
	ld a, [wDBSelecting]
	ld b, DBACTION_ITEM
	call DB_SetAction
.chosen
	call DB_GfxHideSelecting
	and a
	ret
.quit
	call DB_GfxHideSelecting
	scf
	ret

DB_RecordPlayerSwitch::
; Farcalled from PlayerSwitch: in doubles a chosen switch happens when the
; action resolves, not from the menu. Undo the menu's wCurBattleMon write.
	ld a, [wCurPartyMon]
	ld b, a
	ld a, [wDBSelecting]
	ld hl, wDBActionParam
	call DB_WriteVar
	ld a, [wDBSelecting]
	ld c, DBB_PARTY_INDEX
	call DB_ReadBlockByte
	ld [wCurBattleMon], a
	ld a, BATTLEPLAYERACTION_SWITCH
	ld [wBattlePlayerAction], a
	ret

DB_IsPartnerSlot::
; Farcalled from TryPlayerSwitch: carry if [wCurPartyMon] is the partner of
; the battler choosing (it's already out), or the partner already chose to
; switch to it this turn.
	ld a, [wDBSelecting]
	xor 2
	ld b, a
	call DB_IsActive
	jr z, .check_pending
	ld a, b
	call DB_GetPartyIndex
	ld c, a
	ld a, [wCurPartyMon]
	cp c
	jr z, .yes
.check_pending
	ld a, b
	call DB_GetAction
	cp DBACTION_SWITCH
	jr nz, .no
	ld a, b
	ld hl, wDBActionParam
	call DB_ReadVar
	ld c, a
	ld a, [wCurPartyMon]
	cp c
	jr z, .yes
.no
	and a
	ret
.yes
	scf
	ret

DB_SelectEnemyActions:
	ld a, DB_ENEMY_LEFT
	call .one
	ld a, DB_ENEMY_RIGHT
.one
	ld [wDBTmpPos], a
	call DB_IsActive
	ret z
	; in a tag battle each trainer decides with its own class, items and AI
	ld a, [wDBTmpPos]
	call DB_TagAIOwner
	call .select
	jp DB_TagAIOwnerEnd
.select
	ld a, [wDBTmpPos]
	call DB_AIChooseTarget ; c = target
	ld a, [wDBTmpPos]
	ld b, a
	push bc
	call DB_LoadPair
	farcall AIChooseMove
	call DB_AIAdjustForDoubles
	farcall ParseEnemyAction
	pop bc
	call DB_EnemyLockedIn
	jr c, .keep_target ; keeps the target it started with
	ld a, [wDBTmpPos]
	ld hl, wDBTarget
	ld b, c
	call DB_WriteVar
.keep_target
	ld a, [wDBTmpPos]
	ld b, DBACTION_MOVE
	call DB_SetAction
	; trainers may switch or use an item instead (their singles AI)
	ld a, [wDBTmpPos]
	jp DB_AISwitchOrItem

DB_EnemyLockedIn:
; carry if the loaded enemy is mid Rollout, rampage, Bide or a charged move
	ld a, [wEnemySubStatus1]
	bit SUBSTATUS_ROLLOUT, a
	jr nz, .yes
	ld a, [wEnemySubStatus3]
	and 1 << SUBSTATUS_CHARGED | 1 << SUBSTATUS_RAMPAGE | 1 << SUBSTATUS_BIDE
	ret z
.yes
	scf
	ret

; ---------------------------------------------------------------------------
; Ordering

DB_SpeedOrder:
; wDBOrder = active positions, fastest first (Trick Room reverses).
	ld a, 1
	ld [wDBSortMode], a ; ignore action class
	call DB_ComputeKeys
	jp DB_SortOrder

DB_ComputeOrder:
	xor a
	ld [wDBSortMode], a
	call DB_ComputeKeys
	jp DB_SortOrder

DB_RefreshMoveOrder:
; Gen 8+: update Speed between actions, keeping the original priority
; brackets, Quick Claw rolls and selected-move context. Include battlers
; that already acted in the Speed cache for Lightning Rod / Storm Drain.
	ld a, [wDBExecIndex]
	inc a
	ld hl, wDBOrderCount
	cp [hl]
	ret nc
	ld hl, wDBOrder
	call DB_ReadVar
	call DB_GetAction
	cp DBACTION_MOVE
	ret nz
	ld a, 1
	ld [wDBSortMode], a
	call DB_ComputeKeys
	xor a
	ld [wDBSortMode], a
	ld a, [wDBExecIndex]
	inc a
	ld d, a
	jp DB_SortOrder.pending

; key layout in wDBScratch: +0 class[4], +4 priority[4], +8 speed hi[4],
; +12 speed lo[4], +16 quick[4]

DB_ComputeKeys:
	xor a
.pairs
	ld [wDBTmpIndex], a
	ld b, a
	call DB_IsActive
	jr nz, .load
	ld a, b
	inc a
	call DB_IsActive
	jp z, .next_pair
.load
	ld a, [wDBTmpIndex]
	call DB_LoadNaturalPair
	ld a, [wDBSortMode]
	and a
	jr nz, .speed
	; Priority shields and Prankster immunity need the original action,
	; even if the ability or move changes before this battler acts.
	farcall CaptureBattleActionContext
	farcall AbilityCompareMovePriority ; b = player priority, d = enemy priority
	ld a, [wDBTmpIndex]
	ld hl, wDBScratch + 4
	push de
	call DB_WriteVar ; player position's priority
	pop de
	ld a, [wDBTmpIndex]
	inc a
	ld b, d
	ld hl, wDBScratch + 4
	call DB_WriteVar
.speed
	farcall GetBattleEffectiveSpeeds ; hl = player, de = enemy
	push de
	push hl
	ld a, [wDBTmpIndex]
	ld b, h
	ld hl, wDBScratch + 8
	call DB_WriteVar
	pop hl
	ld a, [wDBTmpIndex]
	ld b, l
	ld hl, wDBScratch + 12
	call DB_WriteVar
	pop de
	ld a, [wDBTmpIndex]
	inc a
	ld b, d
	ld hl, wDBScratch + 8
	call DB_WriteVar
	ld a, [wDBTmpIndex]
	inc a
	ld b, e
	ld hl, wDBScratch + 12
	call DB_WriteVar
	ld a, [wDBSortMode]
	and a
	jr nz, .next_pair
	; Quick Claw rolls, one per battler
	call SetPlayerTurn
	call .quick
	ld a, [wDBTmpIndex]
	ld hl, wDBScratch + 16
	call DB_WriteVar
	call SetEnemyTurn
	call .quick
	ld a, [wDBTmpIndex]
	inc a
	ld hl, wDBScratch + 16
	call DB_WriteVar
.next_pair
	ld a, [wDBTmpIndex]
	add 2
	cp NUM_DB_POSITIONS
	jp c, .pairs
	ld a, [wDBSortMode]
	and a
	ret nz
	; action classes
	xor a
.classes
	ld [wDBTmpIndex], a
	call DB_GetAction
	ld b, 0 ; switches first
	cp DBACTION_SWITCH
	jr z, .got_class
	inc b ; then items
	cp DBACTION_ITEM
	jr z, .got_class
	inc b ; then moves
.got_class
	ld a, [wDBTmpIndex]
	ld hl, wDBScratch
	call DB_WriteVar
	ld a, [wDBTmpIndex]
	inc a
	cp NUM_DB_POSITIONS
	jr c, .classes
	ret

.quick
; b = 1 if the turn holder's Quick Claw activates this turn
	callfar GetUserItem
	ld a, b
	ld b, 0
	cp HELD_QUICK_CLAW
	ret nz
	call BattleRandom
	cp c
	ret nc
	inc b
	ret

DB_SortOrder:
; Fill wDBOrder with the active positions, then insertion-sort them.
	ld de, 0 ; d = count, e = position
.fill
	ld a, e
	call DB_IsActive
	jr z, .skip
	ld a, d
	ld b, e
	ld hl, wDBOrder
	push de
	call DB_WriteVar
	pop de
	inc d
.skip
	inc e
	ld a, e
	cp NUM_DB_POSITIONS
	jr c, .fill
	ld a, d
	ld [wDBOrderCount], a
.pad
	ld a, d
	cp NUM_DB_POSITIONS
	jr nc, .sort
	ld b, DB_NO_POSITION
	ld hl, wDBOrder
	push de
	call DB_WriteVar
	pop de
	inc d
	jr .pad
.sort
	ld d, 0
.pending
	; Insertion sort only the pending suffix starting at index d.
	ld a, d
	inc a
.outer
	ld [wDBTmpPos], a
	ld hl, wDBOrderCount
	cp [hl]
	ret nc
	ld e, a ; j
.inner
	ld a, e
	cp d
	jr z, .next_outer
	; compare order[j-1] vs order[j]: swap if order[j] goes first
	dec a
	ld hl, wDBOrder
	call DB_ReadVar
	ld c, a ; earlier
	ld a, e
	ld hl, wDBOrder
	call DB_ReadVar
	ld b, a ; later
	push de
	call DB_GoesFirst ; carry if b goes before c
	pop de
	jr nc, .next_outer
	; swap
	ld a, e
	push bc
	ld b, c
	ld hl, wDBOrder
	call DB_WriteVar
	pop bc
	ld a, e
	dec a
	ld hl, wDBOrder
	call DB_WriteVar
	dec e
	jr .inner
.next_outer
	ld a, [wDBTmpPos]
	inc a
	jr .outer

DB_CompareRedirectSpeed:
	push de
	call .compare
	pop de
	ret
.compare
	push bc
	jr DB_GoesFirst.speed

DB_GoesFirst:
; b, c = positions. Carry if b acts before c.
	push bc
	ld a, [wDBSortMode]
	and a
	jr nz, .speed
	; action class: lower first
	ld a, b
	ld hl, wDBScratch
	call DB_ReadVar
	ld d, a
	ld a, c
	ld hl, wDBScratch
	call DB_ReadVar
	cp d
	jr nz, .decided_rev ; carry if c's class < b's -> c first... (see below)
	; both switch/item: by speed
	ld a, d
	cp 2
	jr c, .speed
	; moves: priority bracket, higher first
	ld a, b
	ld hl, wDBScratch + 4
	call DB_ReadVar
	ld d, a
	ld a, c
	ld hl, wDBScratch + 4
	call DB_ReadVar
	cp d
	jr nz, .decided_fwd
	; Quick Claw within the bracket
	ld a, b
	ld hl, wDBScratch + 16
	call DB_ReadVar
	ld d, a
	ld a, c
	ld hl, wDBScratch + 16
	call DB_ReadVar
	cp d
	jr nz, .decided_fwd
.speed
	ld a, b
	ld hl, wDBScratch + 8
	call DB_ReadVar
	ld d, a
	ld a, c
	ld hl, wDBScratch + 8
	call DB_ReadVar
	cp d
	jr nz, .speed_decided
	ld a, b
	ld hl, wDBScratch + 12
	call DB_ReadVar
	ld d, a
	ld a, c
	ld hl, wDBScratch + 12
	call DB_ReadVar
	cp d
	jr nz, .speed_decided
	; tie: coin flip
	pop bc
	call BattleRandom
	rra
	ret
.speed_decided
	; carry here = c's speed < b's speed = b faster
	push af
	ld a, [wTrickRoomTimer]
	and a
	jr z, .no_trick_room
	pop af
	ccf ; Trick Room: slower first
	jr .done
.no_trick_room
	pop af
	jr .done
.decided_fwd
	; a = c's value, d = b's: carry if c's < b's, i.e. b's is higher -> b first
	jr .done
.decided_rev
	; carry if c's class < b's class -> c first: b first is the opposite
	ccf
.done
	pop bc
	ret

; ---------------------------------------------------------------------------
; Executing actions

DB_ExecuteActions:
	; items were used while choosing: those battlers have acted already
	xor a
.items
	ld [wDBTmpIndex], a
	call DB_GetAction
	cp DBACTION_ITEM
	jr nz, .no_item
	ld a, [wDBTmpIndex]
	ld b, 1
	ld hl, wDBActed
	call DB_WriteVar
.no_item
	ld a, [wDBTmpIndex]
	inc a
	cp NUM_DB_POSITIONS
	jr c, .items
	xor a
.loop
	ld [wDBExecIndex], a
	cp NUM_DB_POSITIONS
	jr nc, .done
	ld hl, wDBOrder
	call DB_ReadVar
	cp DB_NO_POSITION
	jr z, .done
	ld [wDBActing], a
	call DB_IsActive
	jr z, .next
	ld a, [wDBActing]
	call DB_GetAction
	cp DBACTION_SWITCH
	jr z, .switch
	cp DBACTION_MOVE
	jr nz, .next
	ld a, [wDBActing]
	call DB_DoMove
	jr .after
.switch
	ld a, [wDBActing]
	call DB_PursuitIntercept ; carry: it fainted or the battle ended
	jr c, .after
	ld a, [wDBActing]
	and 1
	ld a, [wDBActing]
	jr nz, .enemy_switch
	call DB_DoSwitch
	jr .after
.enemy_switch
	call DB_DoEnemySwitch
.after
	call DB_CheckAllFaints
	ld a, [wBattleEnded]
	and a
	jr nz, .done
	call DB_UnloadAll
	farcall DB_ValidateLinks ; whoever left or fainted lets go
.next
	; this position's turn is over (it moved, switched, couldn't, or left)
	ld a, [wDBActing]
	ld b, 1
	ld hl, wDBActed
	call DB_WriteVar
	call DB_RefreshMoveOrder
	ld a, [wDBExecIndex]
	inc a
	jr .loop
.done
	ld a, DB_NO_POSITION
	ld [wDBActing], a
	ret

DB_PursuitIntercept:
; a = position about to switch out by choice. As in Gen 4+, each foe that
; chose Pursuit and hasn't acted hits it first, at double power with no
; accuracy roll, and its turn is spent. Carry if the switch is off: the
; Pokemon fainted or the battle ended.
	ld [wDBPursuitPos], a
	xor 1
	call .try
	jr c, .done
	ld a, [wDBPursuitPos]
	xor 3
	call .try
.done
	ld a, [wDBPursuitPos]
	ld [wDBActing], a
	ret

.try
	ld b, a
	call DB_IsActive
	jp z, .no
	ld a, b
	call DB_GetAction
	cp DBACTION_MOVE
	jr nz, .no
	ld a, b
	ld hl, wDBActed
	call DB_ReadVar
	and a
	jr nz, .no
	push bc
	call DB_StoreLoaded
	pop bc
	ld a, b
	ld c, DBB_CUR_MOVE
	call DB_ReadBlockByte
	push bc
	call GetMoveIndexFromID
	pop bc
	ld a, h
	cp HIGH(PURSUIT)
	jr nz, .no
	ld a, l
	cp LOW(PURSUIT)
	jr nz, .no
	; Gen 4+: Pursuit catches any adjacent foe that switches out, whichever
	; foe was chosen. Aim it at the leaving Pokemon.
	ld a, [wDBPursuitPos]
	ld c, a
	ld a, b
	push af
	ld b, c
	ld hl, wDBTarget
	call DB_WriteVar
	call DB_UnloadAll
	ld a, [wDBPursuitPos]
	ld c, DBB_IS_SWITCHING
	call DB_ReadBlockByte
	push af
	ld b, SWITCH_MANUAL
	ld a, [wDBPursuitPos]
	call DB_WriteBlockByte
	pop af
	ld e, a ; its old value
	pop af ; the Pursuit user
	push de
	ld [wDBActing], a
	push af
	call DB_DoMove
	pop af
	ld b, 1
	ld hl, wDBActed
	call DB_WriteVar
	ld b, DBACTION_NONE
	call DB_SetAction
	call DB_UnloadAll
	pop de
	ld b, e
	ld a, [wDBPursuitPos]
	ld c, DBB_IS_SWITCHING
	call DB_WriteBlockByte
	call DB_CheckAllFaints
	ld a, [wBattleEnded]
	and a
	jr nz, .off
	ld a, [wDBPursuitPos]
	call DB_IsActive
	jr z, .off
.no
	and a
	ret
.off
	scf
	ret

DB_DoMove:
; a = acting position. Resolve targets and run the move once per target.
	ld [wDBTmpPos], a
	call DB_BuildTargets ; wDBTargets, wDBNumTargets; carry = no target
	jr nc, .has_targets
	call DB_NoTarget
	jp .finish
.has_targets
	xor a
	ld [wDBSpreadHit], a
	ld [wDBSpreadParam], a
	ld [wDBSpreadAnimated], a
.target_loop
	ld a, [wDBSpreadHit]
	ld hl, wDBTargets
	call DB_ReadVar
	ld c, a
	ld a, [wDBTmpPos]
	ld b, a
	call DB_LoadPair
	call DB_SetOrderForTarget
	ld a, [wDBSpreadHit]
	and a
	jr z, .first_target
	; Later targets share one turn check, text and PP charge, but each
	; gets a fresh accuracy roll and damage calculation.
	ld a, 1
	ld [wSkipCheckTurnOnce], a
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ld [wKickCounter], a
	ld [wAlreadyFailed], a
	ld [wCriticalHit], a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ld a, EFFECTIVE
	ld [wTypeModifier], a
	jr .run
.first_target
	farcall EndUserDestinyBond
.run
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy_turn
	xor a ; BATTLEPLAYERACTION_USEMOVE
	ld [wBattlePlayerAction], a
	callfar DoPlayerTurn
	jr .ran
.enemy_turn
	callfar DoEnemyTurn
.ran
	xor a
	ld [wSkipCheckTurnOnce], a
	ld [wPlayerMustRechooseMove], a
	ld a, [wBattleEnded]
	and a
	jr nz, .finish
	call DB_DartsMissRedirect
	jp c, .target_loop
	ld a, [wDBSpreadHit]
	and a
	jr nz, .next_target
	; first target: stop if the user couldn't move or is charging up
	ld a, [wDBMoveBlocked]
	and a
	jr nz, .post
	; Dragon Darts is a sequence of hits. Destiny Bond on the first
	; target can knock the user out before it fires the second dart.
	ld a, [wDBSpread]
	cp DB_SPREAD_DARTS
	jr nz, .check_charge
	farcall UserHasFainted
	jr z, .post
.check_charge
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVar
	and 1 << SUBSTATUS_CHARGED
	jr nz, .post
.next_target
	ld a, [wDBSpreadHit]
	inc a
	ld [wDBSpreadHit], a
	ld hl, wDBNumTargets
	cp [hl]
	jp c, .target_loop
.post
	; once-per-move user effects of a spread move (Life Orb, Moxie...)
	xor a
	ld [wDBSpread], a
	ld a, [wDBMoveEndPending]
	and a
	jr z, .none_pending
	ld b, a
	xor a
	ld [wDBMoveEndPending], a
	farcall RunSpreadMoveEnd
.none_pending
	farcall RunPostActionAbilityUpdates
.finish
	xor a
	ld [wDBSpread], a
	ld [wDBSpreadHit], a
	ld [wDBSpreadParam], a
	ld [wDBSpreadAnimated], a
	ld [wDBMoveEndPending], a
	jp DB_RunPendingSwitch

DB_DartsMissRedirect:
; Dragon Darts judges accuracy for both foes at once: if either would be
; missed, both darts go into the other one. The first dart missed: the
; second foe takes a normal two-hit move. The second dart missed: it goes
; into the first foe instead (no new accuracy roll), if that one stands.
; Carry: run the current target index again.
	ld a, [wDBSpread]
	cp DB_SPREAD_DARTS
	jr nz, .no
	ld a, [wAttackMissed]
	and a
	jr z, .no
	ld a, [wDBSpreadHit]
	and a
	jr nz, .second
	xor a
	ld [wDBSpread], a
.no
	and a
	ret
.second
	xor a
	ld hl, wDBTargets
	call DB_ReadVar
	ld b, a
	call DB_GetHPNonzero ; its block is current: it left the working area
	jr z, .no
	ld a, 1
	ld hl, wDBTargets
	call DB_WriteVar
	ld a, DB_SPREAD_DARTS_RETRY
	ld [wDBSpread], a
	scf
	ret

DB_SetOrderForTarget:
; Singles code asks "did the opponent go first?" (wEnemyGoesFirst against
; hBattleTurn): Sucker Punch, flinching, Taunt/Encore length...
; In doubles that means "has this target acted this turn?".
	ld a, [wDBTmpTarget]
	cp DB_NO_POSITION
	ld b, 0
	jr z, .got
	ld hl, wDBActed
	call DB_ReadVar
	and a
	jr z, .got
	ld b, 1
.got
	ldh a, [hBattleTurn]
	xor b
	ld [wEnemyGoesFirst], a
	ret

DB_UserActsLast::
; Protect and Analytic: carry if no other battler still has a move queued.
; Preserves de.
	ld a, [wDBActing]
	ld b, a
	ld c, 0
.loop
	ld a, c
	cp b
	jr z, .next
	call DB_IsActive
	jr z, .next
	ld a, c
	call DB_GetAction
	cp DBACTION_MOVE
	jr nz, .next
	ld a, c
	ld hl, wDBActed
	call DB_ReadVar
	and a
	ret z ; (nc) someone still has to act
.next
	inc c
	ld a, c
	cp NUM_DB_POSITIONS
	jr c, .loop
	scf
	ret

DB_NoteCounterHit::
; RecordCounterHit_Core, doubles: the battler hit (the opponent of the turn
; holder) remembers who hit it, for Counter and Mirror Coat. Preserves all.
	push af
	push bc
	push hl
	ld hl, wDBCounterSrc
	jr DB_NoteSource

DB_NoteSeedSrc::
; Leech Seed hit: the seeded battler remembers the seeder's position.
	push af
	push bc
	push hl
	ld hl, wDBSeedSrc
	jr DB_NoteSource

DB_NoteWrapSrc::
; A binding move took hold: the bound battler remembers who binds it (and
; that battler's party index, so a replacement in that position doesn't).
	push af
	push bc
	push hl
	ld a, [wDoubleBattle]
	and a
	jr z, DB_NoteSource.done
	ldh a, [hBattleTurn]
	and a
	ld a, [wDBLoadedPlayer]
	ld b, a
	ld a, [wDBLoadedEnemy]
	ld c, a
	jr z, .player_user
	ld a, b
	ld b, c
	ld c, a
.player_user
	; b = binder, c = bound
	ld a, c
	cp DB_NO_POSITION
	jr z, DB_NoteSource.done
	ld hl, wDBWrapSrc
	call DB_WriteVar
	; the binder's party index, from its working area
	ldh a, [hBattleTurn]
	and a
	ld a, [wCurBattleMon]
	jr z, .got_index
	ld a, [wCurOTMon]
.got_index
	ld b, a
	ld a, c
	ld hl, wDBWrapSrcIdx
	call DB_WriteVar
	jr DB_NoteSource.done

DB_NoteSource:
; hl = per-position array: [victim] = attacker, victim = the turn holder's
; opponent. (Pushed af, bc, hl.)
	ld a, [wDoubleBattle]
	and a
	jr z, .done
	ld a, [wDBLoadedPlayer]
	ld b, a
	ld a, [wDBLoadedEnemy]
	ld c, a
	ldh a, [hBattleTurn]
	and a
	jr z, .got
	ld a, b ; enemy turn: the victim is in the player area
	ld b, c
	ld c, a
.got
	; b = attacker, c = victim
	ld a, c
	cp DB_NO_POSITION
	jr z, .done
	call DB_WriteVar
.done
	pop hl
	pop bc
	pop af
	ret

DB_CounterSource:
; DB_BuildTargets: Counter and Mirror Coat hit whichever foe last hit the
; user directly this turn. carry, a = that position, if there is one.
	ldh a, [hBattleTurn]
	and a
	ld a, [wCurPlayerMove]
	jr z, .got_move
	ld a, [wCurEnemyMove]
.got_move
	ld l, a
	ld a, MOVE_EFFECT
	call GetMoveAttribute
	cp EFFECT_COUNTER
	jr z, .counter
	cp EFFECT_MIRROR_COAT
	jr nz, .no
.counter
	ld a, [wDBTmpUser]
	ld hl, wDBCounterSrc
	call DB_ReadVar
	cp DB_NO_POSITION
	jr z, .no
	ld b, a
	ld a, [wDBTmpUser]
	xor b
	and 1
	jr z, .no ; an ally (only foes are countered)
	ld a, b
	call DB_IsActive
	jr z, .no
	ld a, b
	scf
	ret
.no
	and a
	ret

DB_CounterMatchesTarget::
; An invalid source falls back to ordinary targeting for the failure
; animation. Never reflect friendly fire or a departed foe's damage there.
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, [wDBMirror]
	and a
	ret nz
	call DB_UserPosition
	ld hl, wDBCounterSrc
	call DB_ReadVar
	ld b, a
	call DB_TargetPosition
	cp b
	ret

DB_NoTarget:
; The move had nobody left to hit. As in Gen 5+, a freshly chosen move still
; spends its PP; a later turn of a locked or charging move doesn't. Either way
; the charge, semi-invulnerable or Rollout/rampage lock ends here, so a Fly
; user isn't left in the air.
	ld a, [wDBTmpPos]
	call DB_LoadSelf
	farcall EndUserDestinyBond
	; It may not get as far as missing its target: recharging, sleep,
	; flinching, confusion and paralysis come first, as always.
	xor a
	ld [wTurnEnded], a
	farcall CheckTurn
	ld a, [wTurnEnded]
	and a
	jr z, .can_move
	farcall ModernMetronomeLostTurn_Core
	ret
.can_move
	call DB_NoTargetUnlock ; nz: was a continuing move
	call z, DB_NoTargetSpendPP
	ld hl, DBText_NoTarget
	jp BattleTextbox

DB_NoTargetUnlock:
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVarAddr
	ld a, [hl]
	and 1 << SUBSTATUS_CHARGED | 1 << SUBSTATUS_RAMPAGE | 1 << SUBSTATUS_BIDE
	ld b, a
	ld a, [hl]
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	ld c, a
	ld a, [hl]
	and ~(1 << SUBSTATUS_CHARGED | 1 << SUBSTATUS_RAMPAGE | 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND)
	ld [hl], a
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	bit SUBSTATUS_ROLLOUT, [hl]
	res SUBSTATUS_ROLLOUT, [hl]
	jr z, .no_rollout
	set 0, b
.no_rollout
	ldh a, [hBattleTurn]
	and a
	ld hl, wPlayerRolloutCount
	ld de, wPlayerCharging
	jr z, .got
	ld hl, wEnemyRolloutCount
	ld de, wEnemyCharging
.got
	xor a
	ld [de], a
	bit 0, b
	jr z, .keep_count
	ld [hl], a
.keep_count
	; reappear if it was flying or underground
	ld a, c
	and a
	jr z, .done
	push bc
	ld a, [wDBTmpPos]
	call DB_PlacePic
	call WaitBGMap2
	pop bc
.done
	ld a, b
	and a
	ret

DB_NoTargetSpendPP:
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	and a
	ret z
	call GetMoveIndexFromID
	ld a, h
	cp HIGH(STRUGGLE)
	jr nz, .not_struggle
	ld a, l
	cp LOW(STRUGGLE)
	ret z
.not_struggle
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonPP
	ld a, [wCurMoveNum]
	jr z, .got_live
	ld hl, wEnemyMonPP
	ld a, [wCurEnemyMoveNum]
.got_live
	ld c, a
	ld b, 0
	push bc
	add hl, bc
	call .spend
	pop bc
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVar
	bit SUBSTATUS_TRANSFORMED, a
	ret nz
	ldh a, [hBattleTurn]
	and a
	ld hl, wPartyMon1PP
	ld a, [wCurBattleMon]
	jr z, .got_party
	ld hl, wOTPartyMon1PP
	ld a, [wCurOTMon]
.got_party
	push bc
	call GetPartyLocation
	pop bc
	add hl, bc
.spend
	ld a, [hl]
	and PP_MASK
	ret z
	dec [hl]
	ret

DBText_NoTarget:
	text "<USER>"
	line "has no target!"
	prompt

DB_GetMoveTarget::
; a = runtime move id -> a = TARGET_* for it
	push hl
	push bc
	call GetMoveIndexFromID
	ld a, h
	cp HIGH(CURSE)
	jr nz, .table
	ld a, l
	cp LOW(CURSE)
	jr nz, .table
	; Evaluate at both selection and execution in case the type changed.
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonType1
	jr z, .types
	ld hl, wEnemyMonType1
.types
	ld a, [hli]
	cp GHOST
	jr z, .ghost
	ld a, [hl]
	cp GHOST
	ld a, TARGET_USER
	jr nz, .done
.ghost
	ld a, TARGET_FOE_ONLY
	jr .done
.table
	ld bc, DoubleMoveTargets
	add hl, bc
	ld a, BANK(DoubleMoveTargets)
	call GetFarByte
.done
	pop bc
	pop hl
	ret

DB_ReflectToPartner::
; Magic Bounce has already resolved against the original attacker. A
; both-foes move can have two return targets even if only one foe was
; left to receive it. Side hazards and single-target moves stop here.
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	call DB_GetMoveTarget
	cp TARGET_BOTH_FOES
	ret nz
	call DB_TargetPosition
	xor 2
	ld b, a
	call DB_IsActive
	ret z
	; Only change the receiving area. Preserve the original move's
	; target list and position in it while executing the extra hit.
	ld a, b
	and 1
	ld c, a
	push bc
	ld a, b
	call DB_EnsureInArea
	ld a, [wDBSpreadHit]
	push af
	ld a, 1
	ld [wDBSpreadHit], a
	xor a
	ld [wAttackMissed], a
	ld [wEffectFailed], a
	ld [wAlreadyFailed], a
	ld [wKickCounter], a
	farcall DoMove
	pop af
	ld [wDBSpreadHit], a
	pop bc
	ld a, b
	xor 2
	jp DB_EnsureInArea

DB_BuildTargets:
; a = user position. Fills wDBTargets ($ff-terminated) and wDBNumTargets,
; sets wDBSpread for a spread move with more than one target.
; Carry if a move that needs a target has none.
	ld [wDBTmpUser], a
	xor a
	ld [wDBNumTargets], a
	ld [wDBSpread], a
	ld a, [wDBTmpUser]
	call DB_LoadSelf
	ld hl, wCurPlayerMove
	ldh a, [hBattleTurn]
	and a
	jr z, .got_move
	ld hl, wCurEnemyMove
.got_move
	ld a, [hl]
	and a
	jp z, .one_foe
	inc a
	jp z, .one_foe ; $ff: recharging
	dec a
	call DB_GetMoveTarget
	cp TARGET_USER
	jp z, .user
	cp TARGET_USER_SIDE
	jp z, .no_target_needed
	cp TARGET_FOE_SIDE
	jp z, .foe_side
	cp TARGET_FIELD
	jp z, .no_target_needed
	cp TARGET_BOTH_FOES
	jp z, .both_foes
	cp TARGET_ALL_OTHERS
	jp z, .all_others
	cp TARGET_ALL
	jp z, .all_others
	cp TARGET_RANDOM_FOE
	jp z, .random_foe
	cp TARGET_ALLY
	jr z, .ally
	cp TARGET_FOE_ONLY
	jr nz, .selected
	; A Ghost's Curse with no valid foe selection picks a random foe.
	ld a, [wDBTmpUser]
	ld hl, wDBTarget
	call DB_ReadVar
	cp DB_NO_POSITION
	jr z, .random_foe
	ld b, a
	ld a, [wDBTmpUser]
	xor b
	and 1
	jr z, .random_foe
.selected
	call DB_CounterSource
	jp c, .add_one
	; chosen target
	ld a, [wDBTmpUser]
	ld hl, wDBTarget
	call DB_ReadVar
	cp DB_NO_POSITION
	jr z, .one_foe
	ld b, a
	ld a, [wDBTmpUser]
	xor b
	and 1
	jr z, .chosen_ally
	; a foe: retarget to the other foe if it's gone
	ld a, b
	call DB_IsActive
	jr nz, .foe_found
	jr .one_foe
.chosen_ally
	ld a, b
	call DB_IsActive
	jp z, .none
	ld a, b
	call DB_Redirect
	jp .add_one
.ally
	ld a, [wDBTmpUser]
	xor 2
	ld b, a
	call DB_IsActive
	jp z, .none
	ld a, b
	jp .add_one

.one_foe
	; the foe across, else the other one
	ld a, [wDBTmpUser]
	xor 1
	ld b, a
	call DB_IsActive
	jr nz, .foe_found
	ld a, b
	xor 2
	ld b, a
	call DB_IsActive
	jp z, .none
.foe_found
	call DB_ResolveFoeTarget
	jr .add_one

.random_foe
	call BattleRandom
	and 2
	ld b, a
	ld a, [wDBTmpUser]
	xor 1
	xor b
	ld b, a
	call DB_IsActive
	jr nz, .foe_found
	ld a, b
	xor 2
	ld b, a
	call DB_IsActive
	jr nz, .foe_found
	jr .none

.both_foes
	ld a, [wDBTmpUser]
	xor 1
	call .add_if_active
	ld a, [wDBTmpUser]
	xor 3
	call .add_if_active
	jr .spread_done
.all_others
	ld a, [wDBTmpUser]
	xor 1
	call .add_if_active
	ld a, [wDBTmpUser]
	xor 3
	call .add_if_active
	ld a, [wDBTmpUser]
	xor 2
	call .add_if_active
.spread_done
	ld a, [wDBNumTargets]
	and a
	jr z, .none
	cp 2
	jr c, .terminate
	ld a, DB_SPREAD_NORMAL
	ld [wDBSpread], a
	jr .terminate

.foe_side
	; A hazard is one action against the whole side. Load a reachable
	; Magic Bounce holder so the normal reflection command can handle it
	; (including Mold Breaker and Neutralizing Gas) exactly once.
	call DB_StoreLoaded
	ld a, [wDBTmpUser]
	and 1
	xor 1
	call .can_reflect
	jr z, .add_one
	xor 2
	call .can_reflect
	jr z, .add_one
.no_target_needed
	; the move acts on the user, a side or the field: run it once
	ld a, [wDBTmpUser]
	call DB_AnyFoeOf
	; (a foe or $ff: DB_LoadPair keeps a placeholder opposite)
.add_one
	call .add
.terminate
	ld a, [wDBNumTargets]
	ld b, DB_NO_POSITION
	ld hl, wDBTargets
	call DB_WriteVar
	and a
	ret
.none
	scf
	ret

.user
	; Bide needs no cursor, but releases at the last battler to hit
	; the user, even a partner. With no source, use the normal fallback.
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVar
	bit SUBSTATUS_BIDE, a
	jr z, .no_target_needed
	ld a, [wDBTmpUser]
	ld hl, wDBCounterSrc
	call DB_ReadVar
	cp DB_NO_POSITION
	jr z, .no_target_needed
	ld b, a
	call DB_IsActive
	ld a, b
	jr nz, .add_one
	jr .no_target_needed

.can_reflect
	; Preserve the candidate position in a and return z if eligible.
	ld b, a
	call DB_LiveAbilityAt
	cp MAGIC_BOUNCE
	ld a, b
	ret nz
	ld c, DBB_SUBSTATUS + 2
	call DB_ReadBlockByte
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	ld a, b
	ret

.add_if_active
	ld b, a
	call DB_IsActive
	ret z
	ld a, b
.add
	ld b, a
	ld a, [wDBNumTargets]
	ld hl, wDBTargets
	call DB_WriteVar
	ld hl, wDBNumTargets
	inc [hl]
	ret

DB_Redirect:
; Choose the fastest eligible Lightning Rod / Storm Drain holder, including
; the intended target and the user's partner. Ignore move priority and items
; that only change the ordering of actions within a priority bracket.
	ld [wDBTmpTarget], a
	; Earlier actions may have changed the weather or the user's ability
	; since selection. Resolve the move type as it will be used this turn.
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	and a
	jr z, .keep
	inc a
	jr z, .keep
	farcall UpdateMoveData
	ld hl, wPlayerMoveStructType
	ldh a, [hBattleTurn]
	and a
	jr z, .got_type
	ld hl, wEnemyMoveStructType
.got_type
	ld a, [hl]
	ld e, LIGHTNING_ROD
	cp ELECTRIC
	jr z, .check
	ld e, STORM_DRAIN
	cp WATER
	jr nz, .keep
.check
	push de
	call DB_StoreLoaded
	farcall GetTrueUserAbility
	pop de
	cp MOLD_BREAKER
	jr z, .keep
	ld c, DB_NO_POSITION
	ld b, 0
.loop
	ld a, [wDBTmpUser]
	cp b
	jr z, .next
	ld a, b
	call DB_EffectiveAbilityAt ; includes field-wide Gas suppression
	cp e
	jr nz, .next
	ld a, c
	cp DB_NO_POSITION
	jr z, .choose
	call DB_CompareRedirectSpeed
	jr nc, .next
.choose
	ld c, b
.next
	inc b
	ld a, b
	cp NUM_DB_POSITIONS
	jr c, .loop
	ld a, c
	cp DB_NO_POSITION
	ret nz
.keep
	ld a, [wDBTmpTarget]
	ret

; ---------------------------------------------------------------------------
; Switching in doubles

DB_DoSwitch:
; a = position switching out; its party slot is in wDBActionParam.
	ld [wDBTmpPos], a
	ld hl, wDBActionParam
	call DB_ReadVar
	ld [wCurPartyMon], a
	; still able to come in? (it could have been sent in by the partner)
	ld c, a
	farcall CheckPlayerPartySlotForBattle
	ret z
	ld a, [wDBTmpPos]
	call DB_LoadSelf
	farcall WithdrawMonText
	ld hl, wPlayerSubStatus4
	res SUBSTATUS_RAGE, [hl]
	; Natural Cure / Regenerator write the party struct: sync it first, and
	; take the result back so the coming unload keeps it
	ld c, 0
	call DB_PartySyncArea
	call DB_PlayerSwitchOutAbilities
	ld c, 0
	call DB_PullHPStatus
	call DB_StoreLoaded
	ld a, [wDBTmpPos]
	call DB_GfxWithdraw
	ld a, [wDBTmpPos]
	ld hl, wDBActionParam
	call DB_ReadVar
	ld [wCurPartyMon], a
	ld a, [wDBTmpPos]
	jp DB_SendOutPlayer

DB_PlayerSwitchOutAbilities:
	; The menu's last selection may have been for the other position. Pivots
	; and forced switches can also reach here without any menu selection.
	ld a, [wCurBattleMon]
	ld [wLastPlayerMon], a
	farcall RunPlayerSwitchOutAbilities
	ret

; ---------------------------------------------------------------------------
; Switches asked for by moves. The move only records the request (the hooks
; below, farcalled from the move's effect command); the switch itself runs
; once the move is over, with the doubles presentation.

DB_HookUserPos:
; -> a = the position of the move's user (the battle turn holder)
	ldh a, [hBattleTurn]
	and a
	ld a, [wDBLoadedPlayer]
	ret z
	ld a, [wDBLoadedEnemy]
	ret

DB_HookHasReserve:
; a = position -> carry if its side has nobody to bring in there
	ld b, a
	ld a, [wDBTmpPos]
	push af
	ld a, b
	and 1
	ld a, b
	jr nz, .enemy
	call DB_FindPlayerReserve
	jr .done
.enemy
	call DB_FindEnemyReserve
.done
	pop bc
	ld a, b
	ld [wDBTmpPos], a ; (the acting position, still in use by DB_DoMove)
	ret

DB_PivotHook::
; U-turn / Volt Switch / Flip Turn hit: carry = doubles (handled).
	ld a, [wDoubleBattle]
	and a
	ret z
	call DB_HookUserPos
	ld [wDBPendPos], a
	call .user_alive
	jr z, .done
	ld a, [wDBPendPos]
	call DB_HookHasReserve
	jr c, .done
	ld a, DB_PEND_PIVOT
	ld [wDBPendKind], a
.done
	scf
	ret

.user_alive
; nz if the user still has HP (recoil or Rough Skin can KO it first)
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonHP
	jr z, .hp
	ld hl, wEnemyMonHP
.hp
	ld a, [hli]
	or [hl]
	ret

DB_BatonPassHook::
; nc = singles; carry + z = nothing to pass to; carry + nz = pass after the move
	ld a, [wDoubleBattle]
	and a
	ret z
	call DB_HookUserPos
	ld [wDBPendPos], a
	call DB_HookHasReserve
	jr c, .fail
	ld a, DB_PEND_BATON
	ld [wDBPendKind], a
	or 1
	scf
	ret
.fail
	xor a
	scf
	ret

DB_ForceSwitchHook::
; Roar, Whirlwind, Dragon Tail, Circle Throw. nc = singles; carry + z = the
; target has no reserve (fail); carry + nz = dragged out after the move.
	ld a, [wDoubleBattle]
	and a
	ret z
	ldh a, [hBattleTurn]
	and a
	ld a, [wDBLoadedEnemy]
	jr z, .got
	ld a, [wDBLoadedPlayer]
.got
	cp DB_NO_POSITION
	jr z, .fail
	ld [wDBPendPos], a
	call DB_HookHasReserve
	jr c, .fail
	ld a, DB_PEND_DRAG
	ld [wDBPendKind], a
	or 1
	scf
	ret
.fail
	xor a
	scf
	ret

DB_RunPendingSwitch:
; After a move: carry out the switch it asked for, if any.
	ld a, [wDBPendKind]
	and a
	ret z
	ld b, a
	xor a
	ld [wDBPendKind], a
	ld a, [wDBPendPos]
	ld [wDBTmpPos], a
	push bc
	call DB_StoreLoaded
	ld a, [wDBTmpPos]
	call DB_LiveAt
	pop bc
	ret z ; fainted meanwhile
	ld a, b
	cp DB_PEND_DRAG
	jp z, .drag
	cp DB_PEND_BATON
	jr nz, .chosen
	; Baton Pass: keep the passer's boosts and passable states for the
	; incoming battler (DB_ApplyBaton, at its setup)
	ld a, [wDBTmpPos]
	call DB_LoadSelf
	ld a, [wDBTmpPos]
	and 1
	ld hl, wPlayerStatLevels
	ld de, wPlayerSubStatus1
	ld bc, wPlayerSubstituteHP
	jr z, .save
	ld hl, wEnemyStatLevels
	ld de, wEnemySubStatus1
	ld bc, wEnemySubstituteHP
.save
	push bc
	push de
	ld de, wDBBatonBuf
	ld bc, 8
	call CopyBytes
	pop hl
	ld bc, 5
	call CopyBytes
	pop hl
	ld a, [hl]
	ld [de], a
	ld a, 1
	ld [wDBBatonArmed], a
.chosen
	; the user's side picks who comes in
	ld a, [wDBTmpPos]
	and 1
	jr nz, .enemy_pick
	ld a, [wDBTmpPos]
	call DB_FindPlayerReserve
	jr c, .cancel
	call DB_PlayerPickReplacement ; [wCurPartyMon]
	ld a, [wCurPartyMon]
	ld b, a
	ld a, [wDBTmpPos]
	ld hl, wDBActionParam
	call DB_WriteVar
	jp DB_DoSwitch
.enemy_pick
	ld a, [wDBTmpPos]
	call DB_PickEnemyReplacement
	jr c, .cancel
	ld a, [wDBPendPos]
	ld hl, wDBActionParam
	call DB_WriteVar
	jp DB_DoEnemySwitch
.cancel
	xor a
	ld [wDBBatonArmed], a
	ret

.drag
	; a random reserve is dragged in; it doesn't act this turn
	ld a, [wDBTmpPos]
	call DB_RandomReserve
	ret c
	ld [wDBTmpIndex], a
	ld a, [wDBTmpPos]
	call DB_LoadSelf
	; forced out still counts as leaving (Natural Cure, Regenerator)
	ld a, [wDBTmpPos]
	and 1
	ld c, a
	push bc
	call DB_PartySyncArea
	pop bc
	push bc
	ld a, c
	and a
	jr nz, .enemy_out
	call DB_PlayerSwitchOutAbilities
	jr .out_done
.enemy_out
	farcall RunEnemySwitchOutAbilities
.out_done
	pop bc
	call DB_PullHPStatus
	call DB_StoreLoaded
	ld a, [wDBTmpPos]
	call DB_GfxWithdraw
	ld a, 1
	ld [wDBQuietSendOut], a
	ld a, [wDBTmpPos]
	and 1
	jr nz, .enemy_in
	ld a, [wDBTmpIndex]
	ld [wCurPartyMon], a
	ld a, [wDBTmpPos]
	call DB_SendOutPlayer
	jr .in_done
.enemy_in
	ld a, [wDBTmpIndex]
	ld b, a
	ld a, [wDBTmpPos]
	call DB_SendOutEnemy
.in_done
	xor a
	ld [wDBQuietSendOut], a
	ld a, [wDBPendPos]
	ld [wDBTmpPos], a
	call DB_LoadSelf
	ld a, [wDBTmpPos]
	and 1
	ldh [hBattleTurn], a
	ld hl, DraggedOutText
	call StdBattleTextbox
	ld a, [wDBTmpPos]
	ld b, DBACTION_NONE
	jp DB_SetAction

DB_RandomReserve:
; a = position -> a = a random party slot that can come in there; carry if none
	ld [wDBTmpPos], a
	ld c, 32 ; tries before taking the first available
.try
	push bc
	call BattleRandom
	and 7
	ld [wDBTmpIndex], a
	call .valid
	pop bc
	ld a, [wDBTmpIndex]
	ret nc
	dec c
	jr nz, .try
	ld a, [wDBTmpPos]
	and 1
	ld a, [wDBTmpPos]
	jr nz, .enemy_first
	jp DB_FindPlayerReserve
.enemy_first
	call DB_FindEnemyReserve
	ld a, b
	ret

.valid
; [wDBTmpIndex] = slot: carry if it can't come in at [wDBTmpPos]
	ld a, [wDBTmpPos]
	and 1
	jr nz, .enemy
	ld a, [wDBTmpIndex]
	ld hl, wPartyCount
	cp [hl]
	jr nc, .no
	ld c, a
	farcall CheckPlayerPartySlotForBattle
	jr z, .no
	ld a, DB_PLAYER_LEFT
	call .out
	jr z, .no
	ld a, DB_PLAYER_RIGHT
	call .out
	jr z, .no
	and a
	ret
.enemy
	ld a, [wDBTmpPos]
	ld [wDBAIPos], a
	ld a, [wDBTmpIndex]
	call DB_AIExcluded ; the other trainer's team, the partner's Pokemon
	jr c, .no
	ld a, [wDBTmpIndex]
	ld hl, wOTPartyCount
	cp [hl]
	jr nc, .no
	ld hl, wOTPartyMon1HP
	call GetPartyLocation
	ld a, [hli]
	or [hl]
	jr z, .no
	ld a, [wDBTmpPos]
	call .out
	jr z, .no
	and a
	ret
.no
	scf
	ret
.out
; z if position a is active with the slot [wDBTmpIndex]
	ld b, a
	call DB_IsActive
	jr z, .not
	ld a, b
	ld c, DBB_PARTY_INDEX
	call DB_ReadBlockByte
	ld b, a
	ld a, [wDBTmpIndex]
	cp b
	ret
.not
	or 1
	ret

DB_ApplyBaton:
; c = area (0 player, 1 enemy), the new battler just set up there: give it
; the Baton Pass state saved by DB_RunPendingSwitch, if any.
	ld a, [wDBBatonArmed]
	and a
	ret z
	xor a
	ld [wDBBatonArmed], a
	ld a, c
	and a
	ld de, wPlayerStatLevels
	ld hl, wPlayerSubStatus1
	ld bc, wPlayerSubstituteHP
	jr z, .copy
	ld de, wEnemyStatLevels
	ld hl, wEnemySubStatus1
	ld bc, wEnemySubstituteHP
.copy
	ld [wApplyStatLevelMultipliersToEnemy], a
	push af
	push bc
	push hl
	ld hl, wDBBatonBuf
	ld bc, 8
	call CopyBytes
	pop de
	ld bc, 5
	call CopyBytes
	pop de
	ld a, [hl]
	ld [de], a
	; rebuild the stats from the passed stages, then the status penalties
	ldh a, [hBattleTurn]
	push af
	farcall ApplyStatLevelMultiplierOnAllStats
	pop af
	ldh [hBattleTurn], a
	pop af
	push af
	and a
	jr nz, .enemy_status
	farcall ApplyStatusEffectOnPlayerStats
	jr .status_done
.enemy_status
	farcall ApplyStatusEffectOnEnemyStats
.status_done
	pop af
	ldh [hBattleTurn], a ; (that sets the turn; leave it on the side set up)
	ret

DB_DoEnemySwitch:
; a = enemy position switching out (AI choice); party slot in wDBActionParam.
	ld [wDBTmpPos], a
	ld hl, wDBActionParam
	call DB_ReadVar
	ld [wDBTmpIndex], a
	; still able to come in? (alive, not on the field)
	ld hl, wOTPartyMon1HP
	call GetPartyLocation
	ld a, [hli]
	or [hl]
	ret z
	ld a, [wDBTmpPos]
	xor 2
	ld b, a
	call DB_IsActive
	jr z, .free
	ld a, b
	ld c, DBB_PARTY_INDEX
	call DB_ReadBlockByte
	ld b, a
	ld a, [wDBTmpIndex]
	cp b
	ret z
.free
	; (keep the position and slot safe from the routines below)
	ld a, [wDBTmpPos]
	ld b, a
	ld a, [wDBTmpIndex]
	ld c, a
	push bc
	ld a, [wDBTmpPos]
	call DB_LoadSelf
	; "<TRAINER> withdrew <MON>!"
	ld a, [wDBTmpPos]
	call DB_TagSpeaker
	ld hl, DBText_EnemyWithdrew
	call BattleTextbox
	xor a
	call DB_TagUseNamesIfTag
	ld hl, wEnemySubStatus4
	res SUBSTATUS_RAGE, [hl]
	ld c, 1
	call DB_PartySyncArea
	farcall RunEnemySwitchOutAbilities
	ld c, 1
	call DB_PullHPStatus
	call DB_StoreLoaded
	pop bc
	push bc
	ld a, b
	call DB_GfxWithdraw
	pop bc
	ld a, b
	ld b, c
	jp DB_SendOutEnemy

DBText_EnemyWithdrew:
	text_far Text_EnemyWithdrew
	text_end

DB_TagSpeaker:
; a = enemy position: in a tag battle the right side's texts name the partner
	cp DB_ENEMY_RIGHT
	ret nz
	call DB_IsTag
	ret z
	ld a, 1
	jp DB_TagUseNames

DB_TagUseNamesIfTag:
; undo DB_TagSpeaker (harmless if it did nothing)
	call DB_IsTag
	ret z
	ld a, [wDBTagUsingB]
	and a
	ret z
	xor a
	jp DB_TagUseNames

DB_LoadActivePartyMon::
; Bag items (IsItemUsedOnBattleMon): a = player party index the item is used
; on. If another active player position holds it, load that position into
; the player area, so the item treats it as the battle mon (HP, status,
; confusion, stat drops, PP) like singles. carry if it is now loaded.
	ld [wDBTmpIndex], a
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, DB_PLAYER_LEFT
	call .try
	ret c
	ld a, DB_PLAYER_RIGHT
.try
	ld [wDBTmpPos], a
	call DB_IsActive
	ret z ; (nc)
	ld a, [wDBTmpPos]
	ld c, DBB_PARTY_INDEX
	call DB_ReadBlockByte
	ld b, a
	ld a, [wDBTmpIndex]
	cp b
	jr nz, .no
	call DB_StoreLoaded
	ld a, [wDBTmpPos]
	call DB_LoadSelf
	scf
	ret
.no
	and a
	ret

DB_AfterBagItem::
; Back from a bag item used while choosing: the battler choosing and a foe
; are the working pair again (an item may have loaded its partner).
	ld a, [wDBScreenActive]
	and a
	ret z
	call DB_StoreLoaded
	ld a, [wDBSelecting]
	call DB_AnyFoeOf
	ld c, a
	ld a, [wDBSelecting]
	ld b, a
	jp DB_LoadPair

DB_PullHPStatus:
; c = area: reload the loaded battler's HP and status from its party struct
; (after something healed it there)
	ld a, c
	and a
	jr nz, .enemy
	ld a, [wCurBattleMon]
	ld hl, wPartyMon1HP
	call GetPartyLocation
	ld a, [hli]
	ld [wBattleMonHP], a
	ld a, [hl]
	ld [wBattleMonHP + 1], a
	ld a, [wCurBattleMon]
	ld hl, wPartyMon1Status
	call GetPartyLocation
	ld a, [hl]
	ld [wBattleMonStatus], a
	ret
.enemy
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1HP
	call GetPartyLocation
	ld a, [hli]
	ld [wEnemyMonHP], a
	ld a, [hl]
	ld [wEnemyMonHP + 1], a
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1Status
	call GetPartyLocation
	ld a, [hl]
	ld [wEnemyMonStatus], a
	ret

DB_SendOutPlayer::
; a = position, [wCurPartyMon] = party slot: bring it in with its
; presentation, hazards and entry abilities.
	push af
	call DB_SetupPlayerBattler
	ld a, SWITCH_ENTERED
	ld [wPlayerIsSwitching], a
	pop af
	push af
	call DB_StoreLoaded
	ld a, [wDBQuietSendOut]
	and a
	jr nz, .quiet
	farcall SendOutMonText
.quiet
	pop af
	push af
	call DB_GfxSendOut
	pop af
	jp DB_RunEntry

DB_EnemySentOutText::
; a = enemy position: "<TRAINER> sent out <MON>!" naming the tag partner for
; the right side of a tag battle
	ld b, a
	ld a, [wDBQuietSendOut]
	and a
	ret nz ; dragged in: the caller says so
	ld a, b
	push af
	call DB_IsTag
	jr z, .one_trainer
	pop af
	push af
	cp DB_ENEMY_RIGHT
	jr nz, .one_trainer
	ld a, 1
	call DB_TagUseNames
	farcall Function_BattleTextEnemySentOut
	xor a
	call DB_TagUseNames
	pop af
	ret
.one_trainer
	farcall Function_BattleTextEnemySentOut
	pop af
	ret

DB_SendOutEnemy:
; a = enemy position, b = OT party slot
	push af
	call DB_SetupEnemyBattler
	pop af
	push af
	call DB_StoreLoaded
	ld a, [wDBTmpPos]
	push af
	ld hl, sp + 3 ; the position pushed first
	ld a, [hl]
	call DB_EnemySentOutText
	pop af
	ld [wDBTmpPos], a
	pop af
	push af
	call DB_GfxSendOut
	pop af
	jp DB_RunEntry

; ---------------------------------------------------------------------------
; Fainting

DB_CheckAllFaints::
; Resolve every battler whose HP has reached 0. Safe to call from anywhere
; the working pair may change: the doubles temporaries are preserved.
	ld a, [wDBTmpPos]
	push af
	ld a, [wDBTmpIndex]
	push af
	ld a, [wDBTmpUser]
	push af
	ld a, [wDBTmpTarget]
	push af
	call DB_Unmirror
	call DB_StoreLoaded
	; Every battler at 0 HP faints first (text, EXP, party records), then the
	; battle's outcome is decided once: a spread move or end-of-turn damage
	; can down several at the same time.
	xor a
	ld [wDBFaintScanHits], a
.loop
	ld [wDBTmpIndex], a
	call DB_IsActive
	jr z, .next
	ld a, [wDBTmpIndex]
	call DB_GetHPNonzero
	jr nz, .next
	ld a, [wDBTmpIndex]
	call DB_HandleFaint
	ld a, 1
	ld [wDBFaintScanHits], a
.next
	ld a, [wDBTmpIndex]
	inc a
	cp NUM_DB_POSITIONS
	jr c, .loop
	ld a, [wDBFaintScanHits]
	and a
	call nz, DB_ResolveOutcome
	pop af
	ld [wDBTmpTarget], a
	pop af
	ld [wDBTmpUser], a
	pop af
	ld [wDBTmpIndex], a
	pop af
	ld [wDBTmpPos], a
	ret

DB_FaintFromEngine::
; The singles faint handlers return at once in doubles (Battle Core hooks):
; the doubles loop resolves faints at safe points between engine calls.
	ret

DB_HandleFaint:
; a = position whose HP reached 0
	ld [wDBTmpPos], a
	and 1
	jp nz, .enemy

	; --- player side
	ld a, [wDBTmpPos]
	call DB_LoadSelf
	farcall RunFaintAbilities
	farcall StopDangerSound
	call WaitSFX
	ld a, $f0
	ld [wCryTracks], a
	ld a, [wBattleMonSpecies]
	call PlayStereoCry
	ld a, [wDBTmpPos]
	call DB_GfxFaint
	ld hl, BattleText_MonFainted
	call StdBattleTextbox
	ld a, [wCurBattleMon]
	call DB_RemoveParticipant
	farcall UpdateFaintedPlayerMon
	jp .mark_fainted

.enemy
	ld a, [wDBTmpPos]
	call DB_LoadSelf
	farcall RunFaintAbilities
	call WaitSFX
	ld de, SFX_KINESIS
	call PlaySFX
	ld a, [wDBTmpPos]
	call DB_GfxFaint
	ld de, SFX_FAINT
	call PlaySFX
	ld hl, BattleText_EnemyMonFainted
	call StdBattleTextbox
	call DB_GiveExperience
	; (fall through)

.mark_fainted
	ld a, [wDBTmpPos]
	and 1
	farcall_a DB_RecordFaint_Core ; the side's faint history, once per faint
	ld a, [wDBTmpPos]
	ld b, 0
	call DB_SetActive
	ld a, [wDBTmpPos]
	ld b, 1
	ld hl, wDBFaintedThisTurn
	jp DB_WriteVar

DB_ResolveOutcome:
; After faints: the player loses when no battler and no reserve is left
; (also when the foes are all down at the same time, as in singles), and
; wins when the trainer has no Pokemon left (a wild battle: both foes gone).
	xor a ; DB_PLAYER_LEFT
	ld [wDBTmpPos], a
	call DB_SideHasBattler
	jr nz, .player_ok
	xor a
	call DB_FindPlayerReserve
	jr nc, .player_ok
	call DB_StoreLoaded
	farcall DB_GfxEndScreen
	farcall LostBattle
	ret
.player_ok
	ld a, [wBattleMode]
	dec a
	jr z, .wild
	farcall CheckEnemyTrainerDefeated
	ret nz
	call DB_StoreLoaded
	farcall DB_GfxEndScreen
	farcall WinTrainerBattle
	ret
.wild
	ld a, DB_ENEMY_LEFT
	call DB_IsActive
	ret nz
	ld a, DB_ENEMY_RIGHT
	call DB_IsActive
	ret nz
	ld a, 1
	ld [wBattleEnded], a
	ret

DB_SideHasBattler:
; [wDBTmpPos]'s side: nz if any position on it is still active
	ld a, [wDBTmpPos]
	and 1
	ld b, a
	call DB_IsActive
	ret nz
	ld a, b
	add 2
	jp DB_IsActive

DB_GiveExperience:
; The fainted enemy at [wDBTmpPos] is loaded. Award EXP to its participants
; (UpdateBattleStateAndExperienceAfterEnemyFaint, per enemy position).
	ld a, [wBattleMode]
	dec a
	jr z, .wild
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1HP
	call GetPartyLocation
	xor a
	ld [hli], a
	ld [hl], a
.wild
	ld hl, wPlayerSubStatus3
	res SUBSTATUS_IN_LOOP, [hl]
	xor a
	ld hl, wEnemyDamageTaken
	ld [hli], a
	ld [hl], a
	farcall CheckPlayerPartyForFitMon
	ld a, d
	and a
	ret z
	ld a, [wBattleMode]
	dec a
	jr nz, .not_wild_win
	; the last wild Pokemon down: victory music
	ld a, [wDBTmpPos]
	xor 2
	call DB_IsActive
	jr nz, .not_wild_win
	farcall PlayVictoryMusic
.not_wild_win
	ld a, [wBattleResult]
	and BATTLERESULT_BITMASK
	ld [wBattleResult], a ; WIN
	; this enemy's participants
	ld a, [wDBTmpPos]
	srl a
	push af
	ld hl, wDBParticipants
	call DB_ReadVar
	ld [wBattleParticipantsNotFainted], a
	pop af
	ld hl, wDBParticipantsAll
	call DB_ReadVar
	ld [wBattleParticipantsIncludingFainted], a
	; have an active player battler loaded for level-up refreshes
	call DB_RecordPlayerLevels
	ld a, DB_PLAYER_LEFT
	call DB_IsActive
	ld b, DB_PLAYER_LEFT
	jr nz, .got_player
	ld b, DB_PLAYER_RIGHT
.got_player
	ld a, [wDBTmpPos]
	ld c, a
	call DB_LoadPair
	farcall IsAnyMonHoldingExpShare
	jr z, .skip_halve
	ld hl, wEnemyMonBaseStats
	ld b, wEnemyMonShinyGenderFlags - wEnemyMonBaseStats
.halve
	srl [hl]
	inc hl
	dec b
	jr nz, .halve
.skip_halve
	ld hl, wEnemyMonBaseStats
	ld de, wBackupEnemyMonBaseStats
	ld bc, wEnemyMonShinyGenderFlags - wEnemyMonBaseStats
	call CopyBytes
	xor a
	ld [wGivingExperienceToExpShareHolders], a
	farcall GiveExperiencePoints
	farcall IsAnyMonHoldingExpShare
	jr z, .refresh
	ld a, [wBattleParticipantsNotFainted]
	push af
	ld a, d
	ld [wBattleParticipantsNotFainted], a
	ld hl, wBackupEnemyMonBaseStats
	ld de, wEnemyMonBaseStats
	ld bc, wEnemyMonShinyGenderFlags - wEnemyMonBaseStats
	call CopyBytes
	ld a, 1
	ld [wGivingExperienceToExpShareHolders], a
	farcall GiveExperiencePoints
	pop af
	ld [wBattleParticipantsNotFainted], a
.refresh
	jp DB_RefreshLeveledBattlers

DB_RecordPlayerLevels:
	call DB_StoreLoaded
	ld a, DB_PLAYER_LEFT
	call .one
	ld a, DB_PLAYER_RIGHT
.one
	ld b, a
	call DB_IsActive
	ret z
	ld a, b
	ld c, DBB_PARTY_INDEX
	call DB_ReadBlockByte
	push bc
	ld hl, wPartyMon1Level
	call GetPartyLocation
	ld a, [hl]
	pop bc
	push af
	ld a, b
	srl a
	pop bc
	ld hl, wDBLevels
	jp DB_WriteVar

DB_RefreshLeveledBattlers:
; GiveExperiencePoints only refreshes the battler in the player area. Bring
; the other active player battler's level, HP and stats up to date too.
	ld a, [wDBLoadedPlayer]
	xor 2
	ld [wDBTmpUser], a
	call DB_IsActive
	ret z
	call DB_StoreLoaded
	ld a, [wDBTmpUser]
	ld c, DBB_PARTY_INDEX
	call DB_ReadBlockByte
	ld hl, wPartyMon1Level
	call GetPartyLocation
	ld b, [hl]
	ld a, [wDBTmpUser]
	srl a
	push bc
	ld hl, wDBLevels
	call DB_ReadVar
	pop bc
	cp b
	ret z
	; it leveled up: load it and copy the party's numbers in
	ld a, [wDBTmpUser]
	ld b, a
	ld a, [wDBLoadedEnemy]
	ld c, a
	call DB_LoadPair
	ld a, [wCurBattleMon]
	ld hl, wPartyMon1Level
	call GetPartyLocation
	ld a, [hl]
	ld [wBattleMonLevel], a
	ld a, [wCurBattleMon]
	ld hl, wPartyMon1HP
	call GetPartyLocation
	ld de, wBattleMonHP
	ld bc, 4 ; HP, MaxHP
	call CopyBytes
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr nz, .transformed
	ld a, [wCurBattleMon]
	ld hl, wPartyMon1Attack
	call GetPartyLocation
	push hl
	ld de, wBattleMonAttack
	ld bc, NUM_BATTLE_STATS * 2
	call CopyBytes
	pop hl
	ld de, wPlayerStats
	ld bc, NUM_BATTLE_STATS * 2
	call CopyBytes
	xor a ; FALSE
	ld [wApplyStatLevelMultipliersToEnemy], a
	farcall ApplyStatLevelMultiplierOnAllStats
	callfar ApplyStatusEffectOnPlayerStats
.transformed
	call DB_StoreLoaded
	ld a, [wDBTmpUser]
	jp DB_GfxDrawHUD

; ---------------------------------------------------------------------------
; End of turn

DB_EndOfTurn:
	; weather turns and message: once
	ld a, DB_PLAYER_LEFT
	call DB_LoadNaturalPair
	farcall HandleWeather
	call .ended
	ret nz
	farcall PlayPerTurnWeatherAnim ; (rain, sun) once, not once per pair
	ld hl, .PairRoutines1
	call .run_list
	ret nz
	; Future Sight lands on its chosen position
	call DB_FutureSightPass
	call .ended
	ret nz
	ld hl, .PairRoutines1b
	call .run_list
	ret nz
	; Keep the singles stage order. Seed can save its source from poison,
	; and binding ends if its source faints to a status condition.
	xor a ; seed
	call DB_SourceResiduals
	ret nz
	ld a, BANK(HandleResidualDamageBoth)
	ld hl, HandleResidualDamageBoth
	call DB_ForEachPair
	call .ended
	ret nz
	ld a, 1 ; binding
	call DB_SourceResiduals
	call .ended
	ret nz
	ld hl, .PairRoutines1c
	call .run_list
	ret nz
	; Trick Room: once
	farcall HandleTrickRoom
	ld hl, .PairRoutines2
	call .run_list
	ret nz
	; Safeguard and screens: once, both sides
	farcall HandleSafeguard
	farcall HandleScreens
	ld hl, .PairRoutines3
	call .run_list
	ret nz
	call DB_CheckAllFaints
	call .ended
	ret nz
	ld a, BANK(HandleEncore)
	ld hl, HandleEncore
	call DB_ForEachPair
	; Protect and Endure last the whole turn in doubles
	call DB_UnloadAll
	xor a
.protect
	ld [wDBTmpIndex], a
	ld c, DBB_SUBSTATUS ; SubStatus1
	call DB_ReadBlockByte
	res SUBSTATUS_PROTECT, a
	res SUBSTATUS_ENDURE, a
	ld b, a
	ld a, [wDBTmpIndex]
	call DB_WriteBlockByte
	ld a, [wDBTmpIndex]
	inc a
	cp NUM_DB_POSITIONS
	jr c, .protect
	ld a, DB_PLAYER_LEFT
	call DB_LoadNaturalPair
	call DB_GfxDrawAllHUDs
	call LoadTileMapToTempTileMap
	xor a
	ret

.ended
	ld a, [wBattleEnded]
	and a
	ret

.run_list
; hl = list of far routines (bank, address), 0-terminated. nz = battle over.
	ld a, [hli]
	and a
	ret z
	ld b, a
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	push hl
	ld l, e
	ld h, d
	ld a, b
	call DB_ForEachPair
	pop hl
	ld a, [wBattleEnded]
	and a
	ret nz
	jr .run_list

.PairRoutines1:
	dba RunFaintAbilities
	dba RunWeatherResidualAbilitiesBoth
	db 0
.PairRoutines1b:
	dba RunFaintAbilities
	dba HandleWishBoth_Core
	dba HandleStatusCureAbilitiesAndLeftovers
	db 0
.PairRoutines1c:
	dba HandleNewEndTurnEffects_Core
	dba HandlePerishSong
	dba RunFaintAbilities
	db 0
.PairRoutines2:
	dba RunEndTurnAbilitiesBoth
	dba RunFaintAbilities
	dba HandleMysteryberry
	dba HandleRoost
	db 0
.PairRoutines3:
	dba HandleStatBoostingHeldItems
	dba HandleHealingItems
	dba HandleStatusOrbs_Core
	db 0

; ---------------------------------------------------------------------------
; Replacements at the end of the turn

DB_HealBellPartner::
; Heal Bell / Aromatherapy in doubles: the user's partner on the field is
; cured like the user (its party record already was).
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, [wDBActing]
	cp DB_NO_POSITION
	ret z
	ld [wDBSrcPos], a
	xor 2
	call DB_IsActive
	ret z
	call DB_StoreLoaded
	ld a, [wDBSrcPos]
	xor 2
	call DB_LoadSelf
	farcall HealBellCureActive
	farcall UpdateBattleHuds
	call DB_StoreLoaded
	ld a, [wDBSrcPos]
	jp DB_LoadSelf

OppMistSide::
; nz if Mist protects the turn holder's opponent: its own, or (doubles) its
; partner's on the field.
	ld a, BATTLE_VARS_SUBSTATUS4_OPP
	call GetBattleVar
	bit SUBSTATUS_MIST, a
	ret nz
	ld a, [wDoubleBattle]
	and a
	ret z
	ldh a, [hBattleTurn]
	and a
	ld a, [wDBLoadedEnemy]
	jr z, .got
	ld a, [wDBLoadedPlayer]
.got
	cp DB_NO_POSITION
	jr z, .none
	xor 2
	ld b, a
	call DB_IsActive
	jr z, .none
	ld a, b
	ld c, DBB_SUBSTATUS + 3 ; SubStatus4
	call DB_ReadBlockByte
	bit SUBSTATUS_MIST, a
	ret
.none
	xor a
	ret

DB_LiveAt:
; a = position -> nz if a battler holds it with HP left (blocks current).
	cp DB_NO_POSITION
	jr z, .no
	push af
	call DB_IsActive
	jr z, .pop_no
	pop af
	jp DB_GetHPNonzero
.pop_no
	pop af
.no
	xor a
	ret

DB_ValidateBinds:
; Binding ends once its source has left the field (or fainted): its
; position empty or holding another Pokemon. Blocks must be current.
	xor a
.loop
	ld [wDBSrcPos], a
	ld c, DBB_WRAP_COUNT
	call DB_ReadBlockByte
	and a
	jr z, .next
	ld a, [wDBSrcPos]
	ld hl, wDBWrapSrc
	call DB_ReadVar
	ld b, a
	call DB_LiveAt
	jr z, .release
	ld a, b
	call DB_GetPartyIndex
	ld c, a
	ld a, [wDBSrcPos]
	ld hl, wDBWrapSrcIdx
	call DB_ReadVar
	cp c
	jr z, .next
.release
	ld a, [wDBSrcPos]
	ld c, DBB_WRAP_COUNT
	ld b, 0
	call DB_WriteBlockByte
.next
	ld a, [wDBSrcPos]
	inc a
	cp NUM_DB_POSITIONS
	jr c, .loop
	ret

DB_SourceResiduals:
; a = 0 for Leech Seed, 1 for binding. Load the actual source and victim.
; The seeder's replacement can receive healing. A binder must still be out.
	push af
	call DB_UnloadAll
	pop af
	and a
	push af
	call nz, DB_ValidateBinds
	pop de ; d = stage
	xor a
.loop
	ld [wDBSrcPos], a
	push de
	call DB_StoreLoaded
	ld a, [wDBSrcPos]
	call DB_LiveAt
	pop de
	jr z, .next
	ld a, d
	and a
	jr nz, .wrap
.seed
	ld a, [wDBSrcPos]
	ld c, DBB_SUBSTATUS + 3 ; SubStatus4
	call DB_ReadBlockByte
	bit SUBSTATUS_LEECH_SEED, a
	jr z, .next
	ld a, [wDBSrcPos]
	ld hl, wDBSeedSrc
	jr .source
.wrap
	ld a, [wDBSrcPos]
	ld c, DBB_WRAP_COUNT
	call DB_ReadBlockByte
	and a
	jr z, .next
	ld a, [wDBSrcPos]
	ld hl, wDBWrapSrc
.source
	call DB_ReadVar
	ld c, a
	call DB_LiveAt
	jr z, .next
	ld a, [wDBSrcPos]
	ld b, a
	push de
	ld a, d
	and a
	ld hl, ResidualLeechSeed
	ld a, BANK(ResidualLeechSeed)
	jr z, .dispatch
	ld hl, HandleWrap
	ld a, BANK(HandleWrap)
.dispatch
	call .run
	pop de
	ret nz
.next
	ld a, [wDBSrcPos]
	inc a
	cp NUM_DB_POSITIONS
	jr c, .loop
	xor a
	ret

.run
; b = victim, c = source, a:hl = the singles residual (victim's turn).
; nz if the battle ended.
	push af
	push hl
	call DB_LoadPair
	pop hl
	pop af
	push af
	ld a, 1
	ld [wDBSourcePass], a
	pop af
	rst FarCall
	xor a
	ld [wDBSourcePass], a
	farcall UpdateBattleHuds
	call DB_CheckAllFaints
	ld a, [wBattleEnded]
	and a
	ret

DB_FutureSightPending::
; AI_Redundant: the player position currently being scored.
	ld a, [wDBLoadedPlayer]
	ld hl, wDBFutureTurns
	call DB_ReadVar
	and a
	ret

DB_ScheduleFutureSight::
; One pending hit per target position. Keep its damage independent of
; both working areas so switching or losing the caster can't erase it.
	call DB_TargetPosition
	ld c, a
	ld hl, wDBFutureTurns
	call DB_ReadVar
	and a
	scf
	ret nz
	ld a, c
	ld b, 3
	call DB_WriteVar
	call DB_UserPosition
	ld b, a
	ld a, c
	ld hl, wDBFutureSource
	call DB_WriteVar
	ldh a, [hBattleTurn]
	and a
	ld a, [wCurBattleMon]
	jr z, .party
	ld a, [wCurOTMon]
.party
	ld b, a
	ld a, c
	ld hl, wDBFutureParty
	call DB_WriteVar
	ld a, [wCurDamage]
	ld b, a
	ld a, c
	ld hl, wDBFutureDamageHi
	call DB_WriteVar
	ld a, [wCurDamage + 1]
	ld b, a
	ld a, c
	ld hl, wDBFutureDamageLo
	call DB_WriteVar
	and a
	ret

DB_FutureSightPass:
; Count the turn of use and two further turns. An empty position on
; the due turn consumes the strike without redirecting it.
	call DB_UnloadAll
	xor a
.loop
	ld [wDBSrcPos], a
	ld hl, wDBFutureTurns
	call DB_ReadVar
	and a
	jp z, .next
	dec a
	ld b, a
	ld a, [wDBSrcPos]
	call DB_WriteVar
	jp nz, .next
	call DB_StoreLoaded
	ld a, [wDBSrcPos]
	call DB_LiveAt
	jr z, .next
	ld a, [wDBSrcPos]
	ld hl, wDBFutureSource
	call DB_ReadVar
	ld b, a
	; Look for the actual caster, including a return in the other slot.
	call .is_caster
	jr z, .caster
	ld a, b
	xor 2
	ld b, a
	call .is_caster
	jr z, .caster
	; Use a live working area for the animation when the caster is gone.
	ld a, [wDBSrcPos]
	call DB_AnyFoeOf
	cp DB_NO_POSITION
	jr z, .next
	ld b, a
	ld a, DB_FUTURE_NO_USER
	jr .got_source
.caster
	ld a, 1
.got_source
	ld [wDBSourcePass], a
	ld a, [wDBSrcPos]
	ld c, a
	call DB_LoadPair
	; Feed the pending hit to the normal strike script on its final tick.
	ld hl, wPlayerFutureSightCount
	ld de, wPlayerFutureSightDamage
	ldh a, [hBattleTurn]
	and a
	jr z, .strike
	ld hl, wEnemyFutureSightCount
	ld de, wEnemyFutureSightDamage
.strike
	ld [hl], 2
	ld a, [wDBSrcPos]
	ld hl, wDBFutureDamageHi
	call DB_ReadVar
	ld [de], a
	inc de
	ld a, [wDBSrcPos]
	ld hl, wDBFutureDamageLo
	call DB_ReadVar
	ld [de], a
	farcall HandleFutureSightUser
	xor a
	ld [wDBSourcePass], a
	call DB_CheckAllFaints
	ld a, [wBattleEnded]
	and a
	ret nz
.next
	ld a, [wDBSrcPos]
	inc a
	cp NUM_DB_POSITIONS
	jp c, .loop
	ret

.is_caster
	ld a, [wDBSrcPos]
	cp b
	jr z, .absent ; never load one battler into both areas
	ld a, b
	call DB_LiveAt
	jr z, .absent
	ld c, DBB_PARTY_INDEX
	ld a, b
	call DB_ReadBlockByte
	ld c, a
	ld a, [wDBSrcPos]
	ld hl, wDBFutureParty
	call DB_ReadVar
	cp c
	ret
.absent
	or 1
	ret

DB_Replacements:
	xor a
	ld [wDBQueueLen], a
	ld b, DB_NO_POSITION
	ld hl, wDBSendQueue
	call DB_WriteVar
	xor a
.loop
	ld [wDBTmpPos], a
	call DB_IsActive
	jr nz, .next
	ld a, [wDBTmpPos]
	and 1
	jr nz, .enemy
	ld a, [wDBTmpPos]
	call DB_FindPlayerReserve
	jr c, .next
	call DB_PlayerPickReplacement ; [wCurPartyMon]
	ld a, [wDBTmpPos]
	push af
	call DB_SetupPlayerBattler
	ld a, SWITCH_ENTERED
	ld [wPlayerIsSwitching], a
	call DB_StoreLoaded
	farcall SendOutMonText
	pop af
	ld [wDBTmpPos], a
	call DB_GfxSendOut
	jr .queued
.enemy
	ld a, [wDBTmpPos]
	call DB_PickEnemyReplacement
	jr c, .next
	ld a, [wDBTmpPos]
	push af
	call DB_SetupEnemyBattler
	call DB_StoreLoaded
	pop af
	push af
	call DB_EnemySentOutText
	pop af
	ld [wDBTmpPos], a
	call DB_GfxSendOut
.queued
	ld a, [wDBTmpPos]
	ld b, a
	ld a, [wDBQueueLen]
	ld hl, wDBSendQueue
	call DB_WriteVar
	inc a
	ld [wDBQueueLen], a ; (DB_WriteVar preserves a)
	ld b, DB_NO_POSITION
	ld hl, wDBSendQueue
	call DB_WriteVar
.next
	ld a, [wDBTmpPos]
	inc a
	cp NUM_DB_POSITIONS
	jr c, .loop
	; clear this turn's faint marks, then entry effects for the newcomers
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBFaintedThisTurn)
	ldh [rSVBK], a
	xor a
	ld hl, wDBFaintedThisTurn
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	pop af
	ldh [rSVBK], a
	call DB_SortSendQueue
	call DB_RunSendQueue
	call DB_CheckAllFaints
	ld a, [wBattleEnded]
	and a
	ret nz
	; a newcomer can faint on entry (Spikes...): refill again while any
	; position was filled this round (each round uses up a reserve)
	ld a, [wDBQueueLen]
	and a
	jp nz, DB_Replacements
	ret

DB_PlayerPickReplacement:
; [wDBTmpPos] = empty player position. Sets [wCurPartyMon].
IF DEF(DEBUG_BATTLE)
	ldh a, [hDebugActive]
	and a
	jr z, .menu
	ld a, [wDBTmpPos]
	call DB_FindPlayerReserve
	ld [wCurPartyMon], a
	ret
.menu
ENDC
	ld a, [wDBTmpPos]
	ld [wDBSelecting], a
	farcall EmptyBattleTextbox
	call LoadStandardMenuHeader
	ld a, 1 ; a full-screen menu, not the field
	ld [wDBFullMenu], a
	farcall SetUpBattlePartyMenu_NoLoop
.pick
	farcall ForcePickPartyMonInBattle
	; refuse a Pokemon that's already out: the partner, or this position's
	; own occupant when it is leaving alive (U-turn, Baton Pass...)
	ld a, [wCurPartyMon]
	ld b, a
	ld a, [wDBTmpPos]
	call .is_out
	jr z, .refuse
	ld a, [wDBTmpPos]
	xor 2
	call .is_out
	jr z, .refuse
	; ...or the one the partner is about to switch in this turn
	ld a, [wDBTmpPos]
	xor 2
	ld hl, wDBActed
	call DB_ReadVar
	and a
	jr nz, .ok
	ld a, [wDBTmpPos]
	xor 2
	call DB_GetAction
	cp DBACTION_SWITCH
	jr nz, .ok
	ld a, [wDBTmpPos]
	xor 2
	ld hl, wDBActionParam
	call DB_ReadVar
	cp b
	jr nz, .ok
.refuse
	ld hl, BattleText_MonIsAlreadyOut
	call StdBattleTextbox
	jr .pick
.is_out
; a = position -> z if a battler holds it and it is party mon b
	push af
	call DB_IsActive
	jr z, .not_out
	pop af
	call DB_GetPartyIndex
	cp b
	ret
.not_out
	pop af
	or 1
	ret
.ok
	xor a
	ld [wDBFullMenu], a
	call ClearSprites
	call ClearPalettes
	call DelayFrame
	farcall _LoadHPBar
	call CloseWindow
	; the screen stays blank until the redraw is complete (it turns the
	; palettes back on itself)
	jp DB_GfxRedrawField

DB_RebuildCalledTargets::
; Sleep Talk, Metronome and Mirror Move have replaced the move in the
; working area. Resolve its actual targets before the nested DoMove starts.
; The outer DB_DoMove will continue with the remaining targets as usual.
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, [wDBSpreadHit]
	and a
	ret nz
	; Mirror Move sends the copied move back at the Pokemon it copied
	; (Gen 5+). Metronome and Sleep Talk aim at a random foe.
	farcall GetUserActionMoveContext ; b = the move originally chosen
	ld a, b
	ld bc, MIRROR_MOVE
	farcall_a CompareMove
	jr nz, .random_foe
	call DB_TargetPosition
	ld b, a
	jr .set_target
.random_foe
	call BattleRandom
	and 2
	ld b, a
	ld a, [wDBActing]
	xor 1
	xor b
	ld b, a
.set_target
	ld a, [wDBActing]
	ld hl, wDBTarget
	call DB_WriteVar
	call DB_BuildTargets
	ret c ; the called move needs a target but none is available
	xor a
	ld hl, wDBTargets
	call DB_ReadVar
	ld c, a
	ld a, [wDBActing]
	ld b, a
	call DB_LoadPair
	jp DB_SetOrderForTarget ; clears carry

DB_ResolveFoeTarget:
; b = selected foe. Normally just return the redirected target in a.
; Dragon Darts splits only when both foes can be hit. An ally selected
; explicitly never comes through here and keeps the ordinary double hit.
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	and a
	jr z, .normal
	cp $ff
	jr z, .normal
	push bc
	ld bc, DRAGON_DARTS
	farcall_a CompareMove
	pop bc
	jr z, .darts
.normal
	ld a, b
	jp DB_Redirect
.darts
	ld a, b
	xor 2
	call DB_IsActive
	ld a, b
	ret z
	xor 2
	call .unreachable
	ld a, b
	ret nz ; both shots into the original target
	call .unreachable
	ld a, b
	jr nz, .other ; both shots into its partner
	push bc
	call DB_BuildTargets.add
	pop bc
	ld a, DB_SPREAD_DARTS
	ld [wDBSpread], a
.other
	ld a, b
	xor 2
	ret

.unreachable
	; Check the current types and volatile state, without consuming a
	; Lock-On, triggering a protective move, or damaging a Substitute.
	push bc
	ld c, a
	ld a, [wDBTmpUser]
	ld b, a
	call DB_LoadPair
	ld a, FAIRY
	farcall_a OpponentIsType
	jr z, .blocked
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVar
	bit SUBSTATUS_PROTECT, a
	jr nz, .blocked
	farcall DB_AimedAtOpponent
	jr z, .reachable
	farcall SemiInvulnerableMiss_Core ; includes No Guard and Gas
	pop bc
	ret
.blocked
	pop bc
	or 1
	ret
.reachable
	pop bc
	xor a
	ret
