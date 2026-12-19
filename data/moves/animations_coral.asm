BattleAnim_ClearSmog_Coral:
	anim_3gfx ANIM_GFX_SMOKE_PUFF, ANIM_GFX_HAZE, ANIM_GFX_SPEED
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_GRAY
	anim_obp0 $54
	anim_sound 0, 1, SFX_MEGA_PUNCH
.loop
	anim_obj ANIM_OBJ_CORAL_CLEAR_SMOG, 64, 92, $0
	anim_wait 2
	anim_loop 3, .loop
	anim_wait 24
	anim_bgeffect ANIM_BG_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $4, $0
	anim_sound 0, 1, SFX_SWORDS_DANCE
.loop2
	anim_obj ANIM_OBJ_CORAL_CLEAR_SMOG_RISE, 132, 60, $20
	anim_wait 8
	anim_loop 5, .loop2
	anim_obj ANIM_OBJ_PULSING_SPARKLE_YFIX, 148, 32, $0
	anim_wait 8
	anim_obj ANIM_OBJ_PULSING_SPARKLE_YFIX, 116, 64, $0
	anim_wait 8
	anim_obj ANIM_OBJ_PULSING_SPARKLE_YFIX, 148, 64, $0
	anim_wait 8
	anim_obj ANIM_OBJ_PULSING_SPARKLE_YFIX, 116, 32, $0
	anim_wait 8
	anim_obj ANIM_OBJ_PULSING_SPARKLE_YFIX, 132, 48, $0
	anim_wait 24
	anim_ret

BattleAnim_ShockWave_Coral:
	anim_2gfx ANIM_GFX_CORAL_LIGHTNING, ANIM_GFX_CHARGE
	anim_bgeffect ANIM_BG_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_sound 0, 0, SFX_WARP_TO
	anim_obj ANIM_OBJ_ENERGY_ORB, 48, 88, $38
	anim_wait 4
	anim_obj ANIM_OBJ_ENERGY_ORB, 48, 88, $20
	anim_wait 4
	anim_obj ANIM_OBJ_ENERGY_ORB, 48, 88, $8
	anim_wait 4
	anim_obj ANIM_OBJ_ENERGY_ORB, 48, 88, $10
	anim_wait 4
	anim_obj ANIM_OBJ_ENERGY_ORB, 48, 88, $28
	anim_wait 4
	anim_obj ANIM_OBJ_ENERGY_ORB, 48, 88, $0
	anim_wait 4
	anim_obj ANIM_OBJ_ENERGY_ORB, 48, 88, $18
	anim_wait 4
	anim_obj ANIM_OBJ_ENERGY_ORB, 48, 88, $30
	anim_wait 4
.loop
	anim_sound 0, 0, SFX_ZAP_CANNON
	anim_obj ANIM_OBJ_CORAL_SHOCK_WAVE_UP, 48, 88, $30
	anim_wait 2
	anim_loop 5, .loop
	anim_wait 2
.loop2
	anim_sound 0, 0, SFX_ZAP_CANNON
	anim_obj ANIM_OBJ_CORAL_SHOCK_WAVE_DOWN, 64, 0, $10
	anim_wait 2
	anim_loop 5, .loop2
	anim_wait 2
.loop3
	anim_sound 0, 0, SFX_ZAP_CANNON
	anim_obj ANIM_OBJ_CORAL_SHOCK_WAVE_UP, 80, 72, $30
	anim_wait 2
	anim_loop 5, .loop3
	anim_wait 2
.loop4
	anim_sound 0, 0, SFX_ZAP_CANNON
	anim_obj ANIM_OBJ_CORAL_SHOCK_WAVE_DOWN, 96, 0, $10
	anim_wait 2
	anim_loop 5, .loop4
	anim_wait 2
.loop5
	anim_sound 0, 0, SFX_ZAP_CANNON
	anim_obj ANIM_OBJ_CORAL_SHOCK_WAVE_UP, 112, 72, $30
	anim_wait 2
	anim_loop 5, .loop5
	anim_wait 8
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $4, $2
	anim_sound 0, 1, SFX_THUNDER
	anim_obj ANIM_OBJ_CORAL_SHOCK_WAVE_STRIKE, 136, 0, $0
	anim_wait 6
	anim_obj ANIM_OBJ_CORAL_SHOCK_WAVE_THUNDER, 136, 68, $0
	anim_wait 48
	anim_ret

BattleAnim_RockWrecker_Coral:
	anim_3gfx ANIM_GFX_CORAL_ROCKS, ANIM_GFX_CORAL_HUGE_ROCK, ANIM_GFX_CORAL_WIND_BG
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_YELLOW
	anim_call BattleAnimSub_RockWreckerWind
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_GROW, 48, 96, $0
.loop
	anim_sound 0, 0, SFX_OUTRAGE
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_CHARGE, 48, 96, $38
	anim_wait 4
	anim_sound 0, 0, SFX_OUTRAGE
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_CHARGE, 48, 96, $20
	anim_wait 4
	anim_sound 0, 0, SFX_OUTRAGE
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_CHARGE, 48, 96, $8
	anim_wait 4
	anim_sound 0, 0, SFX_OUTRAGE
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_CHARGE, 48, 96, $10
	anim_wait 4
	anim_sound 0, 0, SFX_OUTRAGE
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_CHARGE, 48, 96, $28
	anim_wait 4
	anim_sound 0, 0, SFX_OUTRAGE
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_CHARGE, 48, 96, $0
	anim_wait 4
	anim_sound 0, 0, SFX_OUTRAGE
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_CHARGE, 48, 96, $18
	anim_wait 4
	anim_sound 0, 0, SFX_OUTRAGE
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_CHARGE, 48, 96, $30
	anim_wait 4
	anim_loop 4, .loop
	anim_sound 0, 0, SFX_OUTRAGE
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER, 48, 90, $1
	anim_wait 80
	anim_sound 0, 0, SFX_OUTRAGE
	anim_incobj 39
	anim_sound 0, 1, SFX_RAZOR_WIND
	anim_wait 10
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $8, $3
	anim_clearobjs
	anim_bgeffect ANIM_BG_SHAKE_SCREEN_X, $60, $4, $10
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_DEBRIS, 128, 64, $28
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_DEBRIS, 128, 64, $5c
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_DEBRIS, 128, 64, $10
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_DEBRIS, 128, 64, $e8
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_DEBRIS, 128, 64, $9c
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_DEBRIS, 128, 64, $d0
	anim_wait 6
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_DEBRIS, 128, 64, $1c
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_DEBRIS, 128, 64, $50
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_DEBRIS, 128, 64, $dc
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_DEBRIS, 128, 64, $90
	anim_wait 32
	anim_ret

BattleAnim_PsyshieldBash_Coral:
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_AURORA
	anim_bgeffect ANIM_BG_CYCLE_OBPALS_GRAY_AND_YELLOW_FULL_SHIFT, $0, $2, $0
	anim_call BattleAnim_TargetObj_1Row_Coral
	anim_bgp $1b
	anim_2gfx ANIM_GFX_CORAL_HIT_2, ANIM_GFX_CORAL_STARS
	anim_obj ANIM_OBJ_CORAL_PSYSHIELD_STARS, 80, 80, $0
	anim_obj ANIM_OBJ_CORAL_PSYSHIELD_STARS, 80, 80, $d
	anim_obj ANIM_OBJ_CORAL_PSYSHIELD_STARS, 80, 80, $1a
	anim_obj ANIM_OBJ_CORAL_PSYSHIELD_STARS, 80, 80, $27
	anim_obj ANIM_OBJ_CORAL_PSYSHIELD_STARS, 80, 80, $34
	anim_sound 0, 0, SFX_PROTECT
	anim_wait 64
	anim_clearobjs
	anim_jump BattleAnim_PsyshieldBash_Coral.hit
.hit
	anim_bgeffect ANIM_BG_TACKLE, $0, $1, $0
	anim_wait 12
	anim_bgeffect ANIM_BG_SHOW_MON, $0, $0, $0
	anim_wait 1
	anim_bgeffect ANIM_BG_SHOW_MON, $0, $1, $0
	anim_clearobjs
	anim_wait 1
	anim_bgeffect ANIM_BG_SHAKE_SCREEN_X, $14, $2, $0
	anim_sound 0, 0, SFX_KARATE_CHOP
	anim_obj ANIM_OBJ_HIT_YFIX, 136, 56, $0
.loop2
	anim_obj ANIM_OBJ_CORAL_PSYSHIELD_IMPACT, 136, 56, $5c
	anim_wait 2
	anim_obj ANIM_OBJ_CORAL_PSYSHIELD_IMPACT, 136, 56, $e8
	anim_wait 2
	anim_obj ANIM_OBJ_CORAL_PSYSHIELD_IMPACT, 136, 56, $d0
	anim_wait 2
	anim_obj ANIM_OBJ_CORAL_PSYSHIELD_IMPACT, 136, 56, $50
	anim_wait 2
	anim_loop 2, .loop2
	anim_wait 32
	anim_ret

BattleAnim_ElectroBall_Coral:
	anim_2gfx ANIM_GFX_LIGHTNING, ANIM_GFX_CHARGE
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_ZAP_CANNON
	anim_sound 0, 0, SFX_WARP_TO
	anim_obj ANIM_OBJ_ENERGY_ORB, 48, 92, $0
	anim_obj ANIM_OBJ_ENERGY_ORB, 48, 92, $10
	anim_obj ANIM_OBJ_ENERGY_ORB, 48, 92, $20
	anim_obj ANIM_OBJ_ENERGY_ORB, 48, 92, $30
	anim_wait 12
	anim_sound 0, 0, SFX_ZAP_CANNON
	anim_obj ANIM_OBJ_ZAP_CANNON, 48, 92, $2
	anim_wait 24
	anim_sound 0, 1, SFX_THUNDER
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $4, $2
	anim_obj ANIM_OBJ_THUNDER_WAVE, 136, 56, $0
	anim_wait 24
	anim_ret

BattleAnimSub_RockWreckerWind:
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_WIND, 8, 24, $10
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_WIND, 8, 48, $2
	anim_wait 4
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_WIND, 8, 56, $c
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_WIND, 8, 80, $4
	anim_obj ANIM_OBJ_CORAL_ROCK_WRECKER_WIND, 8, 104, $e
	anim_ret

BattleAnim_TargetObj_1Row_Coral:
	anim_battlergfx_2row
	anim_bgeffect ANIM_BG_BATTLEROBJ_1ROW, $0, $0, $0
	anim_wait 6
	anim_ret

BattleAnim_JawLock_Coral:
; Every set of jaws (top, bottom and both sides) snaps shut on the target at
; once, twice, with Crunch's crunch. The second bite clamps down and holds,
; then the jaws vanish and Block's X sign drops onto the target with the
; "wrong" buzzer: neither Pokemon is getting away now.
	anim_2gfx ANIM_GFX_CUT, ANIM_GFX_HIT
	anim_bgp $1b
	anim_obp0 $c0
	anim_bgeffect ANIM_BG_SHAKE_SCREEN_X, $30, $2, $0
	anim_obj ANIM_OBJ_JAW_LOCK_TOP, 136, 56, $a8
	anim_obj ANIM_OBJ_JAW_LOCK_BOTTOM, 136, 56, $28
	anim_obj ANIM_OBJ_JAW_LOCK_LEFT, 136, 56, $e0
	anim_obj ANIM_OBJ_JAW_LOCK_RIGHT, 136, 56, $60
	anim_wait 8
	anim_sound 0, 1, SFX_BITE
	anim_obj ANIM_OBJ_HIT_BIG_YFIX, 136, 48, $18
	anim_wait 20
	anim_sound 0, 1, SFX_BITE
	anim_obj ANIM_OBJ_HIT_BIG_YFIX, 136, 64, $18
	anim_wait 24
	anim_clearobjs
	anim_wait 1
	anim_bgp $e4
	anim_1gfx ANIM_GFX_X_SIGN
	anim_obj ANIM_OBJ_JAW_LOCK_X, 136, 48, $0
	anim_wait 12
	anim_sound 0, 1, SFX_WRONG
	anim_wait 112
	anim_ret

BattleAnim_DragonDarts_Coral:
; Ported from polishedcoral: two Dreepy darts streak into the target.
	anim_setobjpal PAL_BATTLE_OB_GREEN, PAL_BTLCUSTOM_DREEPY
	anim_2gfx ANIM_GFX_HIT_2, ANIM_GFX_CORAL_DRAGON_DARTS
	anim_obj ANIM_OBJ_CORAL_DRAGON_DARTS, 64, 92, $14
	anim_wait 12
	anim_obj ANIM_OBJ_CORAL_DRAGON_DARTS, 56, 84, $14
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_HIT_BIG, 136, 56, $0
	anim_wait 12
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_HIT_BIG, 128, 48, $0
	anim_wait 16
	anim_ret
