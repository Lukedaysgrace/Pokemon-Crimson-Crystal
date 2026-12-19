; Every per-battler variable of the battle engine, as a Player/Enemy pair.
;
; This table is the definition of "one battler" for double battles: loading a
; battler into a working area copies exactly these bytes, in this order, out of
; its wDBBattlers block. Anything per-battler that is missing here leaks between
; the two battlers of a side, so when you add a new wPlayerX/wEnemyX pair to the
; engine, add it here too (side- or field-wide state belongs in DBSideVars).
;
;   dbvar  NAME, player_label, enemy_label, size  ; both areas
;   dbvarp NAME, player_label, size               ; player area only
;   dbvare NAME, enemy_label, size                ; enemy area only
;   dbbit  NAME, label, player_mask, enemy_mask   ; one flag bit per side
;
; Each line also defines DBB_<NAME>, the field's offset in a block.

DB_CUR_OFFSET = 0

dbvar: MACRO
	db BANK(\2)
	dw \2
	db BANK(\3)
	dw \3
	db \4
DBB_\1 EQU DB_CUR_OFFSET
DB_CUR_OFFSET = DB_CUR_OFFSET + (\4)
ENDM

dbvarp: MACRO
	db BANK(\2)
	dw \2
	db 0
	dw 0
	db \3
DBB_\1 EQU DB_CUR_OFFSET
DB_CUR_OFFSET = DB_CUR_OFFSET + (\3)
ENDM

dbvare: MACRO
	db 0
	dw 0
	db BANK(\2)
	dw \2
	db \3
DBB_\1 EQU DB_CUR_OFFSET
DB_CUR_OFFSET = DB_CUR_OFFSET + (\3)
ENDM

DBBattlerVars:
; the battle struct first, so DBB_MON + MON_* style offsets stay readable
	dbvar MON,              wBattleMon,              wEnemyMon,              DB_BATTLE_STRUCT_LENGTH
	dbvar NICK,             wBattleMonNick,          wEnemyMonNick,          MON_NAME_LENGTH
	dbvar PARTY_INDEX,      wCurBattleMon,           wCurOTMon,              1
	dbvar TEMP_SPECIES,     wTempBattleMonSpecies,   wTempEnemyMonSpecies,   1
	dbvar MOVE_STRUCT,      wPlayerMoveStruct,       wEnemyMoveStruct,       MOVE_LENGTH
	dbvar SUBSTATUS,        wPlayerSubStatus1,       wEnemySubStatus1,       5
	; Rollout, Confuse, Toxic, Disable, Encore, Perish, Fury Cutter, Protect
	dbvar COUNTS,           wPlayerRolloutCount,     wEnemyRolloutCount,     8
	dbvar ABILITY,          wPlayerAbility,          wEnemyAbility,          1
	dbvar DAMAGE_TAKEN,     wPlayerDamageTaken,      wEnemyDamageTaken,      2
	dbvar STATS,            wPlayerStats,            wEnemyStats,            NUM_BATTLE_STATS * 2
	dbvar STAT_LEVELS,      wPlayerStatLevels,       wEnemyStatLevels,       NUM_LEVEL_STATS
	dbvar TURNS_TAKEN,      wPlayerTurnsTaken,       wEnemyTurnsTaken,       1
	dbvar SUB_HP,           wPlayerSubstituteHP,     wEnemySubstituteHP,     1
	dbvar CHOICE_LOCK,      wPlayerChoiceLockedMove, wEnemyChoiceLockedMove, 1
	dbvar CUR_MOVE,         wCurPlayerMove,          wCurEnemyMove,          1
	dbvar CUR_MOVE_NUM,     wCurMoveNum,             wCurEnemyMoveNum,       1
	dbvar DISABLED_MOVE,    wDisabledMove,           wEnemyDisabledMove,     1
	dbvar LAST_COUNTER_MOVE, wLastPlayerCounterMove, wLastEnemyCounterMove,  1
	dbvar LAST_MOVE,        wLastPlayerMove,         wLastEnemyMove,         1
	dbvar MINIMIZED,        wPlayerMinimized,        wEnemyMinimized,        1
	dbvar IS_SWITCHING,     wPlayerIsSwitching,      wEnemyIsSwitching,      1
	dbvar GIGA_LOCK,        wPlayerGigaHammerLock,   wEnemyGigaHammerLock,   1
	dbvar FIRST_IMPRESSION, wPlayerFirstImpressionFresh, wEnemyFirstImpressionFresh, 1
	dbvar GLAIVE_RUSH,      wPlayerGlaiveRush,       wEnemyGlaiveRush,       1
	dbvar RAGE_FIST_HITS,   wPlayerRageFistHits,     wEnemyRageFistHits,     1
	dbvar FUTURE_COUNT,     wPlayerFutureSightCount, wEnemyFutureSightCount, 1
	dbvar FUTURE_DAMAGE,    wPlayerFutureSightDamage, wEnemyFutureSightDamage, 2
	dbvar RAGE_COUNTER,     wPlayerRageCounter,      wEnemyRageCounter,      1
	dbvar TRAPPING_MOVE,    wPlayerTrappingMove,     wEnemyTrappingMove,     1
	dbvar WRAP_COUNT,       wPlayerWrapCount,        wEnemyWrapCount,        1
	dbvar CHARGING,         wPlayerCharging,         wEnemyCharging,         1
	dbvar JUST_FROZEN,      wPlayerJustGotFrozen,    wEnemyJustGotFrozen,    1
	dbvar TAUNT,            wPlayerTauntCount,       wEnemyTauntCount,       1
	dbvar YAWN,             wPlayerYawnCount,        wEnemyYawnCount,        1
	dbvar WISH_COUNT,       wPlayerWishCount,        wEnemyWishCount,        1
	dbvar WISH_HP,          wPlayerWishHP,           wEnemyWishHP,           2
	dbvar METRONOME_MOVE,   wPlayerMetronomeMove,    wEnemyMetronomeMove,    1
	dbvar METRONOME_COUNT,  wPlayerMetronomeCount,   wEnemyMetronomeCount,   1
	dbvar ITEM_SWITCH,      wPlayerItemSwitchPending, wEnemyItemSwitchPending, 1
	dbvar METRONOME_LANDED, wPlayerMetronomeLanded,  wEnemyMetronomeLanded,  1
	dbvar HP_PAL,           wPlayerHPPal,            wEnemyHPPal,            1
	; WRAMX bank 2
	dbvar ITEM_STATE,       wPlayerItemStateFlags,   wEnemyItemStateFlags,   1
	dbvar CONSUMED_ITEM,    wPlayerConsumedItem,     wEnemyConsumedItem,     1
	dbvar ILLUSION_SLOT,    wPlayerIllusionSlot,     wEnemyIllusionSlot,     1
	dbvar BLADE_FORM,       wPlayerBladeForm,        wEnemyBladeForm,        1
	dbvar LAST_MOVE_TYPE,   wPlayerLastMoveType,     wEnemyLastMoveType,     1
	dbvar ACTION_MOVE,      wPlayerActionMove,       wEnemyActionMove,       1
	dbvar ACTION_ABILITY,   wPlayerActionAbility,    wEnemyActionAbility,    1
	dbvar COUNTER_HIT,      wPlayerCounterHit,       wEnemyCounterHit,       3
	; each Supreme Overlord holder keeps the faint count from its own entry
	dbvar SUPREME_FALLEN,   wPlayerSupremeFallen,    wEnemySupremeFallen,    1
	; one side only
	dbvarp USED_MOVES,      wPlayerUsedMoves,        NUM_MOVES
	dbvare MON_EXTRA,       wEnemyMonBaseStats,      8
	dbvare BACKUP_DVS,      wEnemyBackupDVs,         2
	db -1 ; end

DB_VARS_SIZE EQU DB_CUR_OFFSET

; bit-per-side flags, one byte each in the block after DB_VARS_SIZE
dbbit: MACRO
	db BANK(\2)
	dw \2
	db \3, \4
DBB_\1 EQU DB_CUR_OFFSET
DB_CUR_OFFSET = DB_CUR_OFFSET + (1)
ENDM

DBBattlerBits:
	dbbit BUNKER,       wBunkerFlags,      1 << 0, 1 << 1
	dbbit KINGS_SHIELD, wKingsShieldFlags, 1 << 0, 1 << 1
	db -1 ; end

; link-time checks of the hardcoded lengths above
assert wEnemyMonEnd - wEnemyMonBaseStats == 8, "enemy mon extra data size changed"
assert wBattleMonStructEnd - wBattleMon == DB_BATTLE_STRUCT_LENGTH, "battle_struct size changed"
assert wEnemyMonStructEnd - wEnemyMon == DB_BATTLE_STRUCT_LENGTH, "battle_struct size changed"
assert wBattleMonItem - wBattleMon == DB_MON_ITEM
assert wBattleMonMoves - wBattleMon == DB_MON_MOVES
assert wBattleMonPP - wBattleMon == DB_MON_PP
assert wBattleMonLevel - wBattleMon == DB_MON_LEVEL
assert wBattleMonStatus - wBattleMon == DB_MON_STATUS
assert wBattleMonHP - wBattleMon == DB_MON_HP
assert wBattleMonMaxHP - wBattleMon == DB_MON_MAXHP
assert wBattleMonDefense - wBattleMon == DB_MON_DEFENSE
assert wBattleMonSpclDef - wBattleMon == DB_MON_SPCLDEF
assert wBattleMonType1 - wBattleMon == DB_MON_TYPE1
assert wEnemyMonHP - wEnemyMon == DB_MON_HP
assert wPlayerProtectCount - wPlayerRolloutCount == 7, "battler count bytes moved"
assert wEnemyProtectCount - wEnemyRolloutCount == 7, "battler count bytes moved"
assert wPlayerReflectCount - wPlayerSafeguardCount == 2, "screen counts moved"
assert wEnemyReflectCount - wEnemySafeguardCount == 2, "screen counts moved"

assert DB_CUR_OFFSET <= DB_BATTLER_BLOCK_SIZE, "a battler block outgrew DB_BATTLER_BLOCK_SIZE"
DBB_SIZE_USED EQU DB_CUR_OFFSET

; ---------------------------------------------------------------------------
; Side state: exchanged between the working areas while a pair is mirrored
; (an ally-targeting action). Same entry layout as dbvar.

DB_SIDE_OFFSET = 0

dbside: MACRO
	db BANK(\1)
	dw \1
	db BANK(\2)
	dw \2
	db \3
DB_SIDE_OFFSET = DB_SIDE_OFFSET + (\3)
ENDM

DBSideVars:
	dbside wPlayerScreens,          wEnemyScreens,          1
	dbside wPlayerSafeguardCount,   wEnemySafeguardCount,   3 ; Safeguard, Light Screen, Reflect
	dbside wPlayerToxicSlots,       wEnemyToxicSlots,       1
	dbside wPlayerSpikesLayers,     wEnemySpikesLayers,     1
	dbside wPlayerSpiderWeb,        wEnemySpiderWeb,        1
	dbside wPlayerStickyWebSource,  wEnemyStickyWebSource,  1
	dbside wPlayerSpiderWebSource,  wEnemySpiderWebSource,  1
	dbside wDisguiseBusted,         wDisguiseBustedEnemy,   1 ; party-slot bits (guard bits restored too)
	dbside wPlayerRecycleItems,     wEnemyRecycleItems,     PARTY_LENGTH
	dbside wPlayerSyrupUsedFlags,   wEnemySyrupUsedFlags,   1
	dbside wPlayerFaintCount,       wEnemyFaintCount,       1
	dbside wPlayerFaintCounted,     wEnemyFaintCounted,     1
	dbside wPlayerRageFistHistory,  wEnemyRageFistHistory,  PARTY_LENGTH
	db -1 ; end

assert DB_SIDE_OFFSET <= DB_SIDE_STATE_SIZE, "side state outgrew DB_SIDE_STATE_SIZE"
