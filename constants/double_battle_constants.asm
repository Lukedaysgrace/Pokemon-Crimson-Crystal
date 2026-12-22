; Double battles (engine/battle/double_battle.asm, docs/double-battles.md)

; battler positions: side = position & 1, partner = position ^ 2
	const_def
	const DB_PLAYER_LEFT  ; 0
	const DB_ENEMY_LEFT   ; 1
	const DB_PLAYER_RIGHT ; 2
	const DB_ENEMY_RIGHT  ; 3
NUM_DB_POSITIONS EQU const_value
DB_NO_POSITION EQU $ff

; switches requested by moves (wDBPendKind), carried out after the move
DB_PEND_NONE  EQU 0
DB_PEND_PIVOT EQU 1 ; U-turn, Volt Switch, Flip Turn: the user leaves
DB_PEND_BATON EQU 2 ; Baton Pass: the user leaves, its boosts stay
DB_PEND_DRAG  EQU 3 ; Roar, Whirlwind, Dragon Tail, Circle Throw: the target is dragged out

; saved state per battler (data/battle/double_battler_vars.asm); asserted
DB_BATTLER_BLOCK_SIZE EQU 232
; side state exchanged while a pair is mirrored; asserted
DB_SIDE_STATE_SIZE EQU 48
; battle_struct length (macros/wram.asm); asserted at link time
DB_BATTLE_STRUCT_LENGTH EQU 34

; wDBMirror bits
DB_MIRROR_PLAYER_AREA_F EQU 0 ; the player working area holds an enemy-side mon
DB_MIRROR_ENEMY_AREA_F  EQU 1 ; the enemy working area holds a player-side mon

; wDBAction values
	const_def
	const DBACTION_NONE   ; 0: empty position or no action this turn
	const DBACTION_MOVE   ; 1
	const DBACTION_SWITCH ; 2: param = party slot
	const DBACTION_ITEM   ; 3: already resolved during selection
	const DBACTION_RUN    ; 4
	const DBACTION_RECHARGE ; 5: locked/recharging: the engine picks the move

; move target categories (data/moves/double_targets.asm)
	const_def
	const TARGET_SELECTED     ; 0: one adjacent battler, chosen (foe by default)
	const TARGET_FOE_ONLY     ; 1: one foe, chosen
	const TARGET_ALLY         ; 2: the partner only
	const TARGET_USER_OR_ALLY ; 3: user or partner, chosen
	const TARGET_USER         ; 4: the user
	const TARGET_BOTH_FOES    ; 5: every foe on the field (spread)
	const TARGET_ALL_OTHERS   ; 6: every battler but the user (spread)
	const TARGET_ALL          ; 7: every battler (spread, includes user)
	const TARGET_USER_SIDE    ; 8: the user's side
	const TARGET_FOE_SIDE     ; 9: the foes' side
	const TARGET_FIELD        ; 10: the whole field
	const TARGET_RANDOM_FOE   ; 11: a random foe (rampage moves)
NUM_TARGET_CATEGORIES EQU const_value

; wDBSpread: both cases use the per-target loop and pay recoil once.
DB_SPREAD_NORMAL EQU 1 ; one animation and 3/4 damage
DB_SPREAD_DARTS  EQU 2 ; separate full-power Dragon Darts hits
DB_SPREAD_DARTS_RETRY EQU 3 ; a missed second dart goes into the first foe
DB_SPREAD_NUMERATOR EQU 3
DB_SPREAD_DENOMINATOR EQU 4

; wDBMoveEndPending: what a spread move's user is still due once its last
; target was hit. In singles these follow the only hit at once.
DB_MOVEEND_LIFE_ORB_F EQU 0 ; Life Orb recoil
DB_MOVEEND_SPRAY_F    EQU 1 ; Throat Spray (it must not boost the later hits)
DB_MOVEEND_KO         EQU $10 ; added per target knocked out (Moxie)

; wDBSourcePass is normally 1 for a residual effect. A delayed hit may
; need a working area even though its original user is no longer out.
DB_FUTURE_NO_USER EQU 2

; battle_struct field offsets inside a block's DBB_MON (link-time asserted)
DB_MON_SPECIES EQU 0
DB_MON_ITEM    EQU 1
DB_MON_MOVES   EQU 2
DB_MON_PP      EQU 8
DB_MON_LEVEL   EQU 13
DB_MON_STATUS  EQU 16
DB_MON_HP      EQU 18
DB_MON_MAXHP   EQU 20
DB_MON_DEFENSE EQU 24
DB_MON_SPCLDEF EQU 30
DB_MON_TYPE1   EQU 32
DB_MON_TYPE2   EQU 33

