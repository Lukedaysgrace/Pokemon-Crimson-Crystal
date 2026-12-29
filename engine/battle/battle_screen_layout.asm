; _CGB_FinishBattleScreenLayout's attribute map, kept out of the full
; graphics bank (farcalled from engine/gfx/cgb_layouts.asm).
FinishBattleScreenLayout::
	ld a, [wDoubleBattle]
	and a
	jr z, .singles
	ld a, [wDBScreenActive]
	and a
	jr z, .singles
	farcall DB_BuildAttrMap ; engine/battle/double_battle_gfx.asm
	ret
.singles
	hlcoord 0, 0, wAttrMap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, PAL_BATTLE_BG_ENEMY_HP
	call ByteFill
	hlcoord 0, 4, wAttrMap
	lb bc, 8, 10
	ld a, PAL_BATTLE_BG_PLAYER
	call FillBoxWithByte
	hlcoord 10, 0, wAttrMap
	lb bc, 7, 10
	ld a, PAL_BATTLE_BG_ENEMY
	call FillBoxWithByte
	hlcoord 10, 7, wAttrMap
	lb bc, 5, 10
	ld a, PAL_BATTLE_BG_PLAYER_HP
	call FillBoxWithByte
	hlcoord 10, 11, wAttrMap
	lb bc, 1, 9
	ld a, PAL_BATTLE_BG_EXP
	call FillBoxWithByte
	hlcoord 1, 9, wAttrMap
	lb bc, 1, 6
	ld a, PAL_BATTLE_BG_TYPE_CAT
	call FillBoxWithByte
	hlcoord 0, 12, wAttrMap
	ld bc, 6 * SCREEN_WIDTH
	ld a, PAL_BATTLE_BG_TEXT
	call ByteFill
	; The shiny star uses the exp bar's blue.
	ld a, PAL_BATTLE_BG_EXP
	ld [wAttrMap + 1 * SCREEN_WIDTH + 4], a
	ld [wAttrMap + 8 * SCREEN_WIDTH + 12], a
	farcall DB_PairAttrs
	farcall ApplyAttrMap
	ret
