; Battle animation command interpreter.

PlayBattleAnim:
	ldh a, [rSVBK]
	push af

	ld a, BANK(wActiveAnimObjects)
	ldh [rSVBK], a

	call _PlayBattleAnim

	pop af
	ldh [rSVBK], a
	ret

_PlayBattleAnim:
	ld c, 6
.wait
	call BattleAnimDelayFrame
	dec c
	jr nz, .wait

	; Undo anim_purplepal.
	call RestoreAnimObjPals

	call BattleAnimAssignPals
	call BattleAnimRequestPals
	call BattleAnimDelayFrame

	ld c, 1
	ldh a, [rKEY1]
	bit 7, a
	jr nz, .asm_cc0ff
	ld c, 3

.asm_cc0ff
	ld hl, hVBlank
	ld a, [hl]
	push af

	ld [hl], c
	call BattleAnimRunScript

	pop af
	ldh [hVBlank], a

	; Stop any scanline effect that outlived the script, as the LCD handler
	; expects WRAM bank 5.
	xor a
	ldh [hLCDCPointer], a
	ldh [hLYOverrideStart], a
	ldh [hLYOverrideEnd], a

	; Restore the default palettes if the animation changed any.
	ld hl, wBattleAnimFlags
	bit BATTLEANIM_CUSTOM_PAL_F, [hl]
	res BATTLEANIM_CUSTOM_PAL_F, [hl]
	call nz, ReloadBattleAnimDefaultPals

	ld a, $1
	ldh [hBGMapMode], a

	call BattleAnimDelayFrame
	call BattleAnimDelayFrame
	call BattleAnimDelayFrame
	call WaitSFX
	ret

BattleAnimRunScript:
	ld a, [wFXAnimID + 1]
	add a, a
	jr c, .play_anyway

	farcall CheckBattleScene
	jr c, .disabled

	call BattleAnimClearHud
	call RunBattleAnimScript

	call BattleAnimAssignPals
	call BattleAnimRequestPals

	xor a
	ldh [hSCX], a
	ldh [hSCY], a
	call BattleAnimDelayFrame
	call BattleAnimRestoreHuds

.disabled
	ld a, [wNumHits]
	and a
	jr z, .done

	ld l, a
	ld h, 0
	ld de, ANIM_MISS
	add hl, de
	ld a, l
	ld [wFXAnimID], a
	ld a, h
	ld [wFXAnimID + 1], a

.play_anyway
	call WaitSFX
	call PlayHitSound
	call RunBattleAnimScript

.done
	call BattleAnim_RevertPals
	ret

RunBattleAnimScript:
	call ClearBattleAnims
	call BattleAnim_IsWeather
	jr c, .weatherframe

.playframe
	call .UpdateFrame

; Speed up Rollout's animation.
	ld a, [wFXAnimID + 1]
	if HIGH(ROLLOUT)
		cp HIGH(ROLLOUT)
	else
		or a
	endc
	jr nz, .not_rollout

	ld a, [wFXAnimID]
	cp LOW(ROLLOUT)
	jr nz, .not_rollout

	ld a, ANIM_BG_2E
	ld b, NUM_BG_EFFECTS
	ld de, BG_EFFECT_STRUCT_LENGTH
	ld hl, wBGEffect1Function
.find
	cp [hl]
	jr z, .done
	add hl, de
	dec b
	jr nz, .find

.not_rollout
	call BattleAnimDelayFrame

.done
	ld a, [wBattleAnimFlags]
	bit BATTLEANIM_STOP_F, a
	jr z, .playframe

.finish
	call BattleAnim_ClearOAM
	ret

.weatherframe
; Run two animation updates per video frame, stopping if the script ends.
	call .UpdateFrame
	ld a, [wBattleAnimFlags]
	bit BATTLEANIM_STOP_F, a
	jr nz, .weatherdelay
	call .UpdateFrame
.weatherdelay
	call BattleAnimDelayFrame
	ld a, [wBattleAnimFlags]
	bit BATTLEANIM_STOP_F, a
	jr z, .weatherframe
	jr .finish

.UpdateFrame
	call RunBattleAnimCommand
	call _ExecuteBGEffects
	call BattleAnim_UpdateOAM_All
	call PushLYOverrides
	jp BattleAnimRequestPals

BattleAnim_IsWeather:
; Carry for weather and other effects that aren't moves.
	ld a, [wFXAnimID]
	ld e, a
	ld a, [wFXAnimID + 1]
	ld d, a
	ld hl, .WeatherAnimations
	ld b, (.WeatherAnimationsEnd - .WeatherAnimations) / 2
.loop
	ld a, [hli]
	ld c, a
	ld a, [hli]
	cp d
	jr nz, .next
	ld a, c
	cp e
	jr z, .weather
.next
	dec b
	jr nz, .loop
	and a
	ret
.weather
	scf
	ret

.WeatherAnimations
	dw RAIN_DANCE, SUNNY_DAY, SANDSTORM, HAIL
	dw ANIM_INTRO_RAIN, ANIM_INTRO_SUN, ANIM_INTRO_SANDSTORM, ANIM_INTRO_HAIL
	dw ANIM_IN_SANDSTORM, ANIM_IN_HAIL
.WeatherAnimationsEnd

BattleAnimClearHud:
	call BattleAnimDelayFrame
	call WaitTop
	call ClearActorHud
	call BattleAnimHudCommit
	call BattleAnimDelayFrame
	call BattleAnimDelayFrame
	call BattleAnimDelayFrame
	jp WaitTop

BattleAnimRestoreHuds:
	call BattleAnimDelayFrame
	call WaitTop

	ldh a, [rSVBK]
	push af
	ld a, BANK(wCurBattleMon) ; aka BANK(wTempMon) and BANK(wPartyMon1) and several others
	ldh [rSVBK], a

	ld hl, UpdateBattleHuds
	ld a, BANK(UpdatePlayerHUD)
	rst FarCall ; Why not "call UpdateBattleHuds"?

	pop af
	ldh [rSVBK], a

	call BattleAnimHudCommit
	call BattleAnimDelayFrame
	call BattleAnimDelayFrame
	call BattleAnimDelayFrame
	jp WaitTop

BattleAnimHudCommit:
; Double battle HUDs use both VRAM banks, so send the attributes too.
	ld a, [wDoubleBattle]
	and a
	jr nz, .doubles
	ld a, $1
	ldh [hBGMapMode], a
	ret
.doubles
	farcall DB_CommitScreen
	ret

BattleAnimRequestPals:
	ldh a, [hCGB]
	and a
	ret z

	ldh a, [rBGP]
	ld b, a
	ld a, [wBGP]
	cp b
	call nz, BattleAnim_SetBGPals

	ldh a, [rOBP0]
	ld b, a
	ld a, [wOBP0]
	cp b
	call nz, BattleAnim_SetOBPals
	ret

BattleAnimDelayFrame:
; Like DelayFrame but wastes battery life.

	ld a, 1
	ld [wVBlankOccurred], a
.wait
	ld a, [wVBlankOccurred]
	and a
	jr nz, .wait
	ret

ClearActorHud:
; Hide the attacker's HUD during its animation, but not in doubles.
	ld a, [wDoubleBattle]
	and a
	ret nz
	ldh a, [hBattleTurn]
	and a
	jr z, .player

	hlcoord 1, 0
	lb bc, 4, 11 ; match DrawEnemyHUD, including the right border
	jr .clear

.player
	hlcoord 9, 7
	lb bc, 5, 11
.clear
	jp ClearBox

BattleAnim_ClearOAM:
	ld a, [wBattleAnimFlags]
	bit BATTLEANIM_KEEPSPRITES_F, a
	jr z, .delete

	; Instead of deleting the sprites, make them all use palette 0 (monochrome)
	ld hl, wVirtualOAMSprite00Attributes
	ld c, NUM_SPRITE_OAM_STRUCTS
.loop
	ld a, [hl]
	and $ff ^ (PALETTE_MASK | VRAM_BANK_1)
	ld [hli], a
rept SPRITEOAMSTRUCT_LENGTH + -1
	inc hl
endr
	dec c
	jr nz, .loop
	ret

.delete
	ld hl, wVirtualOAM
	ld c, wVirtualOAMEnd - wVirtualOAM
	xor a
.loop2
	ld [hli], a
	dec c
	jr nz, .loop2
	ret

RunBattleAnimCommand:
	call .CheckTimer
	ret nc
	call .RunScript
	ret

.CheckTimer:
	ld a, [wBattleAnimDelay]
	and a
	jr z, .done

	dec a
	ld [wBattleAnimDelay], a
	and a
	ret

.done
	scf
	ret

.RunScript:
.loop
	call GetBattleAnimByte

	cp anim_ret_command
	jr nz, .not_done_with_anim

; Return from a subroutine.
	ld hl, wBattleAnimFlags
	bit BATTLEANIM_IN_SUBROUTINE_F, [hl]
	jr nz, .do_anim

	set BATTLEANIM_STOP_F, [hl]
	ret

.not_done_with_anim
	cp anim_obj_command
	jr nc, .do_anim

	ld [wBattleAnimDelay], a
	ret

.do_anim
	call .DoCommand

	jr .loop

.DoCommand:
; Execute battle animation command in [wBattleAnimByte].
	ld a, [wBattleAnimByte]
	sub anim_obj_command

	ld e, a
	ld d, 0
	ld hl, BattleAnimCommands
	add hl, de
	add hl, de

	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

BattleAnimCommands::
; entries correspond to macros/scripts/battle_anims.asm enumeration
	dw BattleAnimCmd_Obj
	dw BattleAnimCmd_1GFX
	dw BattleAnimCmd_2GFX
	dw BattleAnimCmd_3GFX
	dw BattleAnimCmd_4GFX
	dw BattleAnimCmd_5GFX
	dw BattleAnimCmd_IncObj
	dw BattleAnimCmd_SetObj
	dw BattleAnimCmd_IncBGEffect
	dw BattleAnimCmd_BattlerGFX_1Row
	dw BattleAnimCmd_BattlerGFX_2Row
	dw BattleAnimCmd_CheckPokeball
	dw BattleAnimCmd_Transform
	dw BattleAnimCmd_RaiseSub
	dw BattleAnimCmd_DropSub
	dw BattleAnimCmd_ResetObp0
	dw BattleAnimCmd_Sound
	dw BattleAnimCmd_Cry
	dw BattleAnimCmd_MinimizeOpp
	dw BattleAnimCmd_OAMOn
	dw BattleAnimCmd_OAMOff
	dw BattleAnimCmd_ClearObjs
	dw BattleAnimCmd_BeatUp
	dw BattleAnimCmd_ClearOpponentHUD ; anim_clearopponenthud
	dw BattleAnimCmd_UpdateActorPic
	dw BattleAnimCmd_Minimize
	dw BattleAnimCmd_StatLoop ; anim_statloop
	dw BattleAnimCmd_HiObj
	dw BattleAnimCmd_SetObjPal ; anim_setobjpal
	dw BattleAnimCmd_SetBgPal ; anim_setbgpal
	dw BattleAnimCmd_IfParamAnd
	dw BattleAnimCmd_JumpUntil
	dw BattleAnimCmd_BGEffect
	dw BattleAnimCmd_BGP
	dw BattleAnimCmd_OBP0
	dw BattleAnimCmd_OBP1
	dw BattleAnimCmd_KeepSprites
	dw BattleAnimCmd_F5
	dw BattleAnimCmd_ExtObj
	dw BattleAnimCmd_F7
	dw BattleAnimCmd_IfParamEqual
	dw BattleAnimCmd_SetVar
	dw BattleAnimCmd_IncVar
	dw BattleAnimCmd_IfVarEqual
	dw BattleAnimCmd_Jump
	dw BattleAnimCmd_Loop
	dw BattleAnimCmd_Call
	dw BattleAnimCmd_Ret

BattleAnimCmd_EA:
BattleAnimCmd_EB:
	ret

BattleAnimCmd_ClearOpponentHUD:
; The HUDs are larger than vanilla's.
	ld a, [wDoubleBattle]
	and a
	jr z, .singles
	; HUD cells mix VRAM banks: send tiles and attributes together, and nothing
	; in between
	ldh a, [hBGMapMode]
	push af
	xor a
	ldh [hBGMapMode], a
	ldh a, [hBattleTurn]
	xor 1
	farcall_a DB_ClearAreaHUD
	farcall DB_CommitScreen
	pop af
	ldh [hBGMapMode], a
	ret
.singles
	ldh a, [hBattleTurn]
	and a
	jr z, .clear_enemy_hud
; clear player hud
	hlcoord 9, 7
	lb bc, 5, 11
	ld a, 1 ; the third of the screen that holds it
	jr .clear

.clear_enemy_hud
	hlcoord 1, 0
	lb bc, 4, 11
	xor a
.clear
	push af
	call ClearBox
	pop af
	; Send that third now. The animation's next graphics load turns BG map
	; updates off, which could leave the HUD on screen.
	ld b, a
	ldh a, [hBGMapMode]
	push af
	ld a, b
	ldh [hBGMapThird], a
	ld a, $1
	ldh [hBGMapMode], a
	ld c, 8 ; a busy VBlank can skip the update
.wait
	call BattleAnimDelayFrame
	ldh a, [hBGMapThird]
	cp b
	jr nz, .sent
	dec c
	jr nz, .wait
.sent
	pop af
	ldh [hBGMapMode], a
	ret

BattleAnimCmd_SetBgPal:
; anim_setbgpal slot, custom_id
	xor a
	jr SetBattleAnimPal

BattleAnimCmd_SetObjPal:
; anim_setobjpal slot, custom_id
	ld a, 1
	; fallthrough
SetBattleAnimPal:
; a = 1 to target object palettes, 0 for bg palettes
	ld b, a
	call GetBattleAnimByte
	ld d, a ; palette slot
	call GetBattleAnimByte
	ld e, a ; custom palette id

	; reload the default palettes afterwards
	ld hl, wBattleAnimFlags
	set BATTLEANIM_CUSTOM_PAL_F, [hl]

	ld a, d
	cp PAL_BATTLE_BG_USER
	jr z, .user_pal
	cp PAL_BATTLE_BG_TARGET
	jr z, .target_pal
	; plain slot: offset by 8 palettes if targeting object pals
	ld a, b
	and a
	jr z, .got_slot
	ld a, d
	add 8
	ld d, a
.got_slot
	; fallthrough
.set_one
	; d = slot (0-7 bg, 8-15 obj), e = custom pal id (or $ff for default)
	ld a, e
	inc a ; cp PAL_BTLCUSTOM_DEFAULT
	jr z, .restore_default
	push de
	push bc
	; hl = CustomBattlePalettes + e palettes
	ld hl, CustomBattlePalettes
	ld bc, 1 palettes
	ld a, e
	call AddNTimes
	; de = wBGPals1 + d palettes (wOBPals1 follows wBGPals1)
	push hl
	ld hl, wBGPals1
	ld a, d
	call AddNTimes
	ld d, h
	ld e, l
	pop hl
	call CopyAnimObjPalAndFlag
	pop bc
	pop de
	ret

.restore_default
; PAL_BTLCUSTOM_DEFAULT only restores the given slot.
	push de
	push bc
	; The species and DVs are in the main WRAM bank, but animations use bank 5.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wTempBattleMonSpecies)
	ldh [rSVBK], a
	ld c, d
	farcall LoadDefaultBattlePalette
	pop af
	ldh [rSVBK], a
	pop bc
	pop de
	push de
	push bc
	; Push the restored base palette through to the display buffer.
	ld hl, wBGPals1
	ld bc, 1 palettes
	ld a, d
	call AddNTimes
	ld d, h
	ld e, l
	call CopyAnimObjPalAndFlag
	pop bc
	pop de
	ret

.user_pal
	ldh a, [hBattleTurn]
	and a
	jr z, .player_mon
	jr .enemy_mon

.target_pal
	ldh a, [hBattleTurn]
	and a
	jr z, .enemy_mon
	; fallthrough
.player_mon
	ld a, [wDoubleBattle]
	and a
	ld a, 0
	jr nz, .db_mon
	; The backpic also uses the move info palette, so change both.
	ld d, PAL_BATTLE_BG_PLAYER
	call .set_one
	ld d, PAL_BATTLE_BG_TYPE_CAT
	call .set_one
	ld d, PAL_BATTLE_OB_PLAYER + 8
	jr .set_one

.enemy_mon
	ld a, [wDoubleBattle]
	and a
	ld a, 1
	jr nz, .db_mon
	; frontpic bg palette + enemy object palette
	ld d, PAL_BATTLE_BG_ENEMY
	call .set_one
	ld d, PAL_BATTLE_OB_ENEMY + 8
	jr .set_one

.db_mon
; double battles: the pic palette of whoever is in that area (a), and the
; side's object palette
	push af
	push de
	push bc
	farcall_a DB_AreaBGPalSlot
	pop bc
	pop de
	ld d, a
	call .set_one
	pop af
	and a
	ld d, PAL_BATTLE_OB_PLAYER + 8
	jp z, .set_one
	ld d, PAL_BATTLE_OB_ENEMY + 8
	jp .set_one

ReloadBattleAnimDefaultPals:
; Restore all default battle palettes.
; The species and DVs are in the main WRAM bank, but animations use bank 5.
	push de
	push bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wTempBattleMonSpecies)
	ldh [rSVBK], a
	farcall ReloadBattleAnimColors
	pop af
	ldh [rSVBK], a
	pop bc
	pop de
	ret

CustomBattlePalettes:
INCLUDE "gfx/battle_anims/custom.pal"

BattleAnimCmd_Ret:
	ld hl, wBattleAnimFlags
	res BATTLEANIM_IN_SUBROUTINE_F, [hl]
	ld hl, wBattleAnimParent
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld hl, wBattleAnimAddress
	ld [hl], e
	inc hl
	ld [hl], d
	ret

BattleAnimCmd_Call:
	call GetBattleAnimByte
	ld e, a
	call GetBattleAnimByte
	ld d, a
	push de
	ld hl, wBattleAnimAddress
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld hl, wBattleAnimParent
	ld [hl], e
	inc hl
	ld [hl], d
	pop de
	ld hl, wBattleAnimAddress
	ld [hl], e
	inc hl
	ld [hl], d
	ld hl, wBattleAnimFlags
	set BATTLEANIM_IN_SUBROUTINE_F, [hl]
	ret

BattleAnimCmd_Jump:
	call GetBattleAnimByte
	ld e, a
	call GetBattleAnimByte
	ld d, a
	ld hl, wBattleAnimAddress
	ld [hl], e
	inc hl
	ld [hl], d
	ret

BattleAnimCmd_StatLoop:
; Loop once per stage the stat changed. The high nibble is set for "sharply".
	ld a, [wLoweredStat]
	swap a
	and $f
	inc a
	jr _BattleAnimLoop

BattleAnimCmd_Loop:
	call GetBattleAnimByte
_BattleAnimLoop:
	ld hl, wBattleAnimFlags
	bit BATTLEANIM_IN_LOOP_F, [hl]
	jr nz, .continue_loop
	and a
	jr z, .perpetual
	dec a
	set BATTLEANIM_IN_LOOP_F, [hl]
	ld [wBattleAnimLoops], a
.continue_loop
	ld hl, wBattleAnimLoops
	ld a, [hl]
	and a
	jr z, .return_from_loop
	dec [hl]
.perpetual
	call GetBattleAnimByte
	ld e, a
	call GetBattleAnimByte
	ld d, a
	ld hl, wBattleAnimAddress
	ld [hl], e
	inc hl
	ld [hl], d
	ret

.return_from_loop
	ld hl, wBattleAnimFlags
	res BATTLEANIM_IN_LOOP_F, [hl]
	ld hl, wBattleAnimAddress
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc de
	inc de
	ld [hl], d
	dec hl
	ld [hl], e
	ret

BattleAnimCmd_JumpUntil:
	ld hl, wBattleAnimParam
	ld a, [hl]
	and a
	jr z, .dont_jump

	dec [hl]
	call GetBattleAnimByte
	ld e, a
	call GetBattleAnimByte
	ld d, a
	ld hl, wBattleAnimAddress
	ld [hl], e
	inc hl
	ld [hl], d
	ret

.dont_jump
	ld hl, wBattleAnimAddress
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc de
	inc de
	ld [hl], d
	dec hl
	ld [hl], e
	ret

BattleAnimCmd_SetVar:
	call GetBattleAnimByte
	ld [wBattleAnimVar], a
	ret

BattleAnimCmd_IncVar:
	ld hl, wBattleAnimVar
	inc [hl]
	ret

BattleAnimCmd_IfVarEqual:
	call GetBattleAnimByte
	ld hl, wBattleAnimVar
	cp [hl]
	jr z, .jump

	ld hl, wBattleAnimAddress
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc de
	inc de
	ld [hl], d
	dec hl
	ld [hl], e
	ret

.jump
	call GetBattleAnimByte
	ld e, a
	call GetBattleAnimByte
	ld d, a
	ld hl, wBattleAnimAddress
	ld [hl], e
	inc hl
	ld [hl], d
	ret

BattleAnimCmd_IfParamEqual:
	call GetBattleAnimByte
	ld hl, wBattleAnimParam
	cp [hl]
	jr z, .jump

	ld hl, wBattleAnimAddress
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc de
	inc de
	ld [hl], d
	dec hl
	ld [hl], e
	ret

.jump
	call GetBattleAnimByte
	ld e, a
	call GetBattleAnimByte
	ld d, a
	ld hl, wBattleAnimAddress
	ld [hl], e
	inc hl
	ld [hl], d
	ret

BattleAnimCmd_IfParamAnd:
	call GetBattleAnimByte
	ld e, a
	ld a, [wBattleAnimParam]
	and e
	jr nz, .jump

	ld hl, wBattleAnimAddress
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc de
	inc de
	ld [hl], d
	dec hl
	ld [hl], e
	ret

.jump
	call GetBattleAnimByte
	ld e, a
	call GetBattleAnimByte
	ld d, a
	ld hl, wBattleAnimAddress
	ld [hl], e
	inc hl
	ld [hl], d
	ret

BattleAnimCmd_HiObj:
; index (+$100), x, y, param
	ld a, 1
	ld [wBattleObjectTempIDHi], a
	jr BattleAnimCmd_Obj_common

BattleAnimCmd_ExtObj:
; index high, index low, x, y, param
	call GetBattleAnimByte
	ld [wBattleObjectTempIDHi], a
	jr BattleAnimCmd_Obj_common

BattleAnimCmd_Obj:
; index, x, y, param
	xor a
	ld [wBattleObjectTempIDHi], a
BattleAnimCmd_Obj_common:
	call GetBattleAnimByte
	ld [wBattleObjectTempID], a
	call GetBattleAnimByte
	ld [wBattleObjectTempXCoord], a
	call GetBattleAnimByte
	ld [wBattleObjectTempYCoord], a
	call GetBattleAnimByte
	ld [wBattleObjectTempParam], a
	jp QueueBattleAnimation

BattleAnimCmd_BGEffect:
	call GetBattleAnimByte
	ld [wBattleAnimTemp0], a
	call GetBattleAnimByte
	ld [wBattleAnimTemp1], a
	call GetBattleAnimByte
	ld [wBattleAnimTemp2], a
	call GetBattleAnimByte
	ld [wBattleAnimTemp3], a
	call _QueueBGEffect
	ret

BattleAnimCmd_BGP:
	call GetBattleAnimByte
	ld [wBGP], a
	ret

BattleAnimCmd_OBP0:
	call GetBattleAnimByte
	ld [wOBP0], a
	ret

BattleAnimCmd_OBP1:
	call GetBattleAnimByte
	ld [wOBP1], a
	ret

BattleAnimCmd_ResetObp0:
	ldh a, [hSGB]
	and a
	ld a, $e0
	jr z, .not_sgb
	ld a, $f0
.not_sgb
	ld [wOBP0], a
	ret

BattleAnimCmd_ClearObjs:
	ld hl, wActiveAnimObjects
	ld a, NUM_ANIM_OBJECTS * BATTLEANIMSTRUCT_LENGTH
.loop
	ld [hl], 0
	inc hl
	dec a
	jr nz, .loop
	ret

BattleAnimCmd_1GFX:
BattleAnimCmd_2GFX:
BattleAnimCmd_3GFX:
BattleAnimCmd_4GFX:
BattleAnimCmd_5GFX:
	ld a, [wBattleAnimByte]
	and $f
	ld c, a
	ld hl, wBattleAnimTileDict
	xor a
	ld [wBattleAnimTemp0], a
.loop
	ld a, [wBattleAnimTemp0]
	cp (vTiles1 - vTiles0) / LEN_2BPP_TILE - BATTLEANIM_BASE_TILE
	ret nc
	call GetBattleAnimByte
	ld [hli], a
	ld a, [wBattleAnimTemp0]
	ld [hli], a
	push bc
	push hl
	farcall LoadBattleAnimGFX ; reads wBattleAnimByte and wBattleAnimTemp0; carry on overflow
	jr c, .overflow
	ld a, [wBattleAnimTemp0]
	add c
	ld [wBattleAnimTemp0], a
	pop hl
	pop bc
	dec c
	jr nz, .loop
	ret

.overflow
	; The GFX didn't fit, so objects using it fall back to offset 0.
	pop hl
	pop bc
	dec hl
	xor a
	ld [hld], a
	ld [hl], a
	ret

BattleAnimCmd_IncObj:
	call GetBattleAnimByte
	ld e, NUM_ANIM_OBJECTS
	ld bc, wActiveAnimObjects
.loop
	ld hl, BATTLEANIMSTRUCT_INDEX
	add hl, bc
	ld d, [hl]
	ld a, [wBattleAnimByte]
	cp d
	jr z, .found
	ld hl, BATTLEANIMSTRUCT_LENGTH
	add hl, bc
	ld c, l
	ld b, h
	dec e
	jr nz, .loop
	ret

.found
	ld hl, BATTLEANIMSTRUCT_ANON_JT_INDEX
	add hl, bc
	inc [hl]
	ret

BattleAnimCmd_IncBGEffect:
	call GetBattleAnimByte
	ld e, NUM_BG_EFFECTS
	ld bc, wBGEffect1Function
.loop
	ld hl, $0
	add hl, bc
	ld d, [hl]
	ld a, [wBattleAnimByte]
	cp d
	jr z, .found
	ld hl, 4
	add hl, bc
	ld c, l
	ld b, h
	dec e
	jr nz, .loop
	ret

.found
	ld hl, BG_EFFECT_STRUCT_JT_INDEX
	add hl, bc
	inc [hl]
	ret

BattleAnimCmd_SetObj:
	call GetBattleAnimByte
	ld e, NUM_ANIM_OBJECTS
	ld bc, wActiveAnimObjects
.loop
	ld hl, BATTLEANIMSTRUCT_INDEX
	add hl, bc
	ld d, [hl]
	ld a, [wBattleAnimByte]
	cp d
	jr z, .found
	ld hl, BATTLEANIMSTRUCT_LENGTH
	add hl, bc
	ld c, l
	ld b, h
	dec e
	jr nz, .loop
	ret

.found
	call GetBattleAnimByte
	ld hl, BATTLEANIMSTRUCT_ANON_JT_INDEX
	add hl, bc
	ld [hl], a
	ret

BattleAnimCmd_BattlerGFX_1Row:
	ld hl, wBattleAnimTileDict
.loop
	ld a, [hl]
	and a
	jr z, .okay
	inc hl
	inc hl
	jr .loop

.okay
	ld a, ANIM_GFX_PLAYERHEAD
	ld [hli], a
	ld a, ($80 - 6 - 7) - BATTLEANIM_BASE_TILE
	ld [hli], a
	ld a, ANIM_GFX_ENEMYFEET
	ld [hli], a
	ld a, ($80 - 6) - BATTLEANIM_BASE_TILE
	ld [hl], a

	ld a, [wDoubleBattle]
	and a
	ld a, 1
	jr z, .singles
	farcall_a DB_BattlerGfx ; doubles: from the pics actually involved
	ret
.singles
	ld hl, vTiles0 tile ($80 - 6 - 7)
	ld de, vTiles2 tile $06 ; Enemy feet start tile
	ld a, 7 tiles ; Enemy pic height
	ld [wBattleAnimTemp0], a
	ld a, 7 ; Copy 7x1 tiles
	call .LoadFeet
	ld de, vTiles2 tile $31 ; Player head start tile
	ld a, 6 tiles ; Player pic height
	ld [wBattleAnimTemp0], a
	ld a, 6 ; Copy 6x1 tiles
	call .LoadFeet
	ret

.LoadFeet:
	push af
	push hl
	push de
	lb bc, BANK(@), 1
	call Request2bpp
	pop de
	ld a, [wBattleAnimTemp0]
	ld l, a
	ld h, 0
	add hl, de
	ld e, l
	ld d, h
	pop hl
	ld bc, 1 tiles
	add hl, bc
	pop af
	dec a
	jr nz, .LoadFeet
	ret

BattleAnimCmd_BattlerGFX_2Row:
	ld hl, wBattleAnimTileDict
.loop
	ld a, [hl]
	and a
	jr z, .okay
	inc hl
	inc hl
	jr .loop

.okay
	ld a, ANIM_GFX_PLAYERHEAD
	ld [hli], a
	ld a, ($80 - 6 * 2 - 7 * 2) - BATTLEANIM_BASE_TILE
	ld [hli], a
	ld a, ANIM_GFX_ENEMYFEET
	ld [hli], a
	ld a, ($80 - 6 * 2) - BATTLEANIM_BASE_TILE
	ld [hl], a

	ld a, [wDoubleBattle]
	and a
	ld a, 2
	jr z, .singles
	farcall_a DB_BattlerGfx
	ret
.singles
	ld hl, vTiles0 tile ($80 - 6 * 2 - 7 * 2)
	ld de, vTiles2 tile $05 ; Enemy feet start tile
	ld a, 7 tiles ; Enemy pic height
	ld [wBattleAnimTemp0], a
	ld a, 7 ; Copy 7x2 tiles
	call .LoadHead
	ld de, vTiles2 tile $31 ; Player head start tile
	ld a, 6 tiles ; Player pic height
	ld [wBattleAnimTemp0], a
	ld a, 6 ; Copy 6x2 tiles
	call .LoadHead
	ret

.LoadHead:
	push af
	push hl
	push de
	lb bc, BANK(@), 2
	call Request2bpp
	pop de
	ld a, [wBattleAnimTemp0]
	ld l, a
	ld h, 0
	add hl, de
	ld e, l
	ld d, h
	pop hl
	ld bc, 2 tiles
	add hl, bc
	pop af
	dec a
	jr nz, .LoadHead
	ret

BattleAnimCmd_CheckPokeball:
	callfar GetPokeBallWobble
	ld a, c
	ld [wBattleAnimVar], a
	ret

BattleAnimCmd_Transform:
	call .IsIllusion
	jr nz, .normal
	farcall PrepareIllusionRevealPic
	ret
.IsIllusion
	ld a, [wFXAnimID + 1]
	cp HIGH(ANIM_ILLUSION_BREAK)
	ret nz
	ld a, [wFXAnimID]
	cp LOW(ANIM_ILLUSION_BREAK)
	ret
.normal
	ldh a, [rSVBK]
	push af
	ld a, BANK(wCurPartySpecies)
	ldh [rSVBK], a
	ld a, [wCurPartySpecies] ; CurPartySpecies
	push af

	ldh a, [hBattleTurn]
	and a
	jr z, .player

	ld a, [wTempBattleMonSpecies] ; TempBattleMonSpecies
	ld b, a
	farcall OverridePlayerIllusionAppearance
	ld a, b
	ld [wCurPartySpecies], a ; CurPartySpecies
	ld hl, wBattleMonDVs ; BattleMonDVs
	predef GetUnownLetter
	ld hl, vTiles0 tile $00
	call DBAnimPicDest_de
	predef GetMonFrontpic
	jr .done

.player
	ld a, [wTempEnemyMonSpecies] ; TempEnemyMonSpecies
	ld b, a
	farcall OverrideEnemyIllusionAppearance
	ld a, b
	ld [wCurPartySpecies], a ; CurPartySpecies
	ld hl, wEnemyMonDVs ; EnemyMonDVs
	predef GetUnownLetter
	ld hl, vTiles0 tile $00
	call DBAnimPicDest_de
	predef GetMonBackpic

.done
	xor a
	ldh [rVBK], a
	pop af
	ld [wCurPartySpecies], a ; CurPartySpecies
	pop af
	ldh [rSVBK], a
	ret

BattleAnimCmd_UpdateActorPic:
	; Change the palette along with the picture.
	ld a, [wFXAnimID + 1]
	cp HIGH(TRANSFORM)
	jr nz, .check_illusion
	ld a, [wFXAnimID]
	cp LOW(TRANSFORM)
	jr nz, .check_illusion
	; The scanline handler needs bank 5 while the palette loader uses 1.
	ldh a, [hLCDCPointer]
	push af
	xor a
	ldh [hLCDCPointer], a
	call ReloadBattleAnimDefaultPals
	pop af
	ldh [hLCDCPointer], a
	jr .normal
.check_illusion
	; Illusion loads the real holder's pic and palette here, not Transform's copy
	; of the opponent.
	ld a, [wFXAnimID + 1]
	cp HIGH(ANIM_ILLUSION_BREAK)
	jr nz, .normal
	ld a, [wFXAnimID]
	cp LOW(ANIM_ILLUSION_BREAK)
	jr nz, .normal
	farcall IllusionRevealDuringWarp
.normal
	ld de, vTiles0 tile $00
	ldh a, [hBattleTurn]
	farcall_a DB_AreaHoldsPlayerMon ; an ally can be in the opposite area
	jr nz, .player

	ld hl, vTiles2 tile $00
	ld b, 0
	ld c, 7 * 7
	jr .copy

.player
	ld hl, vTiles2 tile $31
	ld b, 0
	ld c, 6 * 6
.copy
	call DBAnimPicDest
	call Request2bpp
	xor a
	ldh [rVBK], a
	ret

DBAnimPicDest_de:
; Like DBAnimPicDest, for routines that take their destination in de.
	call DBAnimPicDest
	ld d, h
	ld e, l
	ret

DBAnimPicDest:
; hl = singles pic address. Doubles: translate it for the battler in play and
; set rVBK (callers must reset it to 0).
	ld a, [wDoubleBattle]
	and a
	ret z
	push de
	push bc
	ld d, h
	ld e, l
	ldh a, [hBattleTurn]
	ld b, a
	farcall DB_PicDestFor
	pop bc
	pop de
	ret

BattleAnimCmd_RaiseSub:
	ldh a, [rSVBK]
	push af
	ld a, 1 ; unnecessary bankswitch?
	ldh [rSVBK], a
	xor a ; sScratch
	call GetSRAMBank

GetSubstitutePic: ; used only for BANK(GetSubstitutePic)

	ld hl, sScratch
	ld bc, (7 * 7) tiles
.loop
	xor a
	ld [hli], a
	dec bc
	ld a, c
	or b
	jr nz, .loop

	ldh a, [hBattleTurn]
	farcall_a DB_AreaHoldsPlayerMon
	jr nz, .player

	ld hl, MonsterSpriteGFX + 0 tiles
	ld de, sScratch + (2 * 7 + 5) tiles
	call .CopyTile
	ld hl, MonsterSpriteGFX + 1 tiles
	ld de, sScratch + (3 * 7 + 5) tiles
	call .CopyTile
	ld hl, MonsterSpriteGFX + 2 tiles
	ld de, sScratch + (2 * 7 + 6) tiles
	call .CopyTile
	ld hl, MonsterSpriteGFX + 3 tiles
	ld de, sScratch + (3 * 7 + 6) tiles
	call .CopyTile

	ld hl, vTiles2 tile $00
	ld de, sScratch
	lb bc, BANK(GetSubstitutePic), 7 * 7
	jr .copy

.player
	ld hl, MonsterSpriteGFX + 4 tiles
	ld de, sScratch + (2 * 6 + 4) tiles
	call .CopyTile
	ld hl, MonsterSpriteGFX + 5 tiles
	ld de, sScratch + (3 * 6 + 4) tiles
	call .CopyTile
	ld hl, MonsterSpriteGFX + 6 tiles
	ld de, sScratch + (2 * 6 + 5) tiles
	call .CopyTile
	ld hl, MonsterSpriteGFX + 7 tiles
	ld de, sScratch + (3 * 6 + 5) tiles
	call .CopyTile

	ld hl, vTiles2 tile $31
	ld de, sScratch
	lb bc, BANK(GetSubstitutePic), 6 * 6
.copy
	call DBAnimPicDest
	call Request2bpp
	xor a
	ldh [rVBK], a

.done
	call CloseSRAM
	pop af
	ldh [rSVBK], a
	ret

.CopyTile:
	ld bc, 1 tiles
	ld a, BANK(MonsterSpriteGFX)
	call FarCopyBytes
	ret

BattleAnimCmd_MinimizeOpp:
	ldh a, [rSVBK]
	push af
	ld a, 1 ; unnecessary bankswitch?
	ldh [rSVBK], a
	xor a ; sScratch
	call GetSRAMBank
	call GetMinimizePic
	call DBAnimPicDest
	call Request2bpp
	xor a
	ldh [rVBK], a
	call CloseSRAM
	pop af
	ldh [rSVBK], a
	ret

GetMinimizePic:
	ld hl, sScratch
	ld bc, (7 * 7) tiles
.loop
	xor a
	ld [hli], a
	dec bc
	ld a, c
	or b
	jr nz, .loop

	ldh a, [hBattleTurn]
	farcall_a DB_AreaHoldsPlayerMon
	jr nz, .player

	ld de, sScratch + $1a tiles
	call CopyMinimizePic
	ld hl, vTiles2 tile $00
	ld de, sScratch
	lb bc, BANK(GetMinimizePic), 7 * 7
	ret

.player
	ld de, sScratch + $160
	call CopyMinimizePic
	ld hl, vTiles2 tile $31
	ld de, sScratch
	lb bc, BANK(GetMinimizePic), 6 * 6
	ret

CopyMinimizePic:
	ld hl, MinimizePic
	ld bc, $10
	ld a, BANK(MinimizePic)
	call FarCopyBytes
	ret

MinimizePic:
INCBIN "gfx/battle/minimize.2bpp"

BattleAnimCmd_Minimize:
	ldh a, [rSVBK]
	push af
	ld a, 1 ; unnecessary bankswitch?
	ldh [rSVBK], a
	xor a ; sScratch
	call GetSRAMBank
	call GetMinimizePic
	ld hl, vTiles0 tile $00
	call DBAnimPicDest
	call Request2bpp
	xor a
	ldh [rVBK], a
	call CloseSRAM
	pop af
	ldh [rSVBK], a
	ret

BattleAnimCmd_DropSub:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wCurPartySpecies)
	ldh [rSVBK], a

	ld a, [wCurPartySpecies] ; CurPartySpecies
	push af
	ldh a, [hBattleTurn]
	and a
	jr z, .player

	callfar DropEnemySub
	jr .done

.player
	callfar DropPlayerSub

.done
	pop af
	ld [wCurPartySpecies], a ; CurPartySpecies
	pop af
	ldh [rSVBK], a
	ret

BattleAnimCmd_BeatUp:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wCurPartySpecies)
	ldh [rSVBK], a
	ld a, [wCurPartySpecies] ; CurPartySpecies
	push af

	ld a, [wBattleAnimParam]
	ld [wCurPartySpecies], a ; CurPartySpecies

	ldh a, [hBattleTurn]
	and a
	jr z, .player

	ld hl, wBattleMonDVs
	predef GetUnownLetter
	ld hl, vTiles2 tile $00
	call DBAnimPicDest_de
	predef GetMonFrontpic
	jr .done

.player
	ld hl, wEnemyMonDVs
	predef GetUnownLetter
	ld hl, vTiles2 tile $31
	call DBAnimPicDest_de
	predef GetMonBackpic

.done
	xor a
	ldh [rVBK], a
	pop af
	ld [wCurPartySpecies], a ; CurPartySpecies
	ld b, SCGB_BATTLE_COLORS
	call GetSGBLayout
	pop af
	ldh [rSVBK], a
	ret

BattleAnimCmd_OAMOn:
	xor a
	ldh [hOAMUpdate], a
	ret

BattleAnimCmd_OAMOff:
	ld a, $1
	ldh [hOAMUpdate], a
	ret

BattleAnimCmd_KeepSprites:
	ld hl, wBattleAnimFlags
	set BATTLEANIM_KEEPSPRITES_F, [hl]
	ret

BattleAnimCmd_F5:
; anim_purplepal: tint the gray and green object palettes purple for this
; animation. Doubles restore them between battlers.
	ld a, [wDoubleBattle]
	and a
	jr z, .tint
	ld hl, wBattleAnimFlags
	set BATTLEANIM_CUSTOM_PAL_F, [hl]
.tint
	ld hl, PoisonPurplePalette
	ld de, wOBPals1 palette PAL_BATTLE_OB_GRAY
	call CopyAnimObjPal
	ld hl, PoisonPurplePalette
	ld de, wOBPals1 palette PAL_BATTLE_OB_GREEN
	jr CopyAnimObjPalAndFlag

RestoreAnimObjPals:
; Reset the gray and green object palette slots to their default colors.
	ld hl, DefaultAnimObjGrayPalette
	ld de, wOBPals1 palette PAL_BATTLE_OB_GRAY
	call CopyAnimObjPal
	ld hl, DefaultAnimObjGreenPalette
	ld de, wOBPals1 palette PAL_BATTLE_OB_GREEN
	; fallthrough

CopyAnimObjPalAndFlag:
	call CopyAnimObjPal
	ld a, $1
	ldh [hCGBPalUpdate], a
	ret

CopyAnimObjPal:
; Copy the palette at hl to wOBPals1 (de) and wOBPals2, which is the one
; shown.
	ldh a, [hCGB]
	and a
	ret z
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld c, PALETTE_SIZE
.loop
	ld a, [hli]
	ld [de], a          ; base palette (wOBPals1)
	push hl
	ld hl, wOBPals2 - wOBPals1
	add hl, de
	ld [hl], a          ; display palette (wOBPals2)
	pop hl
	inc de
	dec c
	jr nz, .loop
	pop af
	ldh [rSVBK], a
	ret

PoisonPurplePalette:
	RGB 31, 31, 31
	RGB 19, 11, 25
	RGB 12, 05, 17
	RGB 00, 00, 00

DefaultAnimObjGrayPalette:
	RGB 31, 31, 31
	RGB 25, 25, 25
	RGB 13, 13, 13
	RGB 00, 00, 00

DefaultAnimObjGreenPalette:
	RGB 31, 31, 31
	RGB 12, 25, 01
	RGB 05, 14, 00
	RGB 00, 00, 00

BattleAnimCmd_F7:
	ret

BattleAnimCmd_Sound:
	call GetBattleAnimByte
	ld e, a
	srl a
	srl a
	ld [wSFXDuration], a
	call .GetCryTrack
	maskbits NUM_NOISE_CHANS
	ld [wCryTracks], a ; CryTracks

	ld e, a
	ld d, 0
	ld hl, .GetPanning
	add hl, de
	ld a, [hl]
	ld [wStereoPanningMask], a

	call GetBattleAnimByte
	ld e, a
	ld d, 0
	callfar PlayStereoSFX

	ret

.GetPanning:
	db $f0, $0f, $f0, $0f

.GetCryTrack:
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy

	ld a, e
	ret

.enemy
	ld a, e
	xor 1
	ret

BattleAnimCmd_Cry:
	call GetBattleAnimByte
	maskbits NUM_NOISE_CHANS
	ld e, a
	ld d, 0
	ld hl, .CryData
rept 4
	add hl, de
endr

	ldh a, [rSVBK]
	push af
	ld a, BANK(wEnemyMon) ; wBattleMon is in WRAM0, but EnemyMon is in WRAMX
	ldh [rSVBK], a

	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy

	ld a, $f0
	ld [wCryTracks], a
	ld a, [wBattleMonSpecies]
	jr .done_cry_tracks

.enemy
	ld a, $0f
	ld [wCryTracks], a
	ld a, [wEnemyMonSpecies]

.done_cry_tracks
	push hl
	call LoadCry
	pop hl
	jr c, .done

	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a

	push hl
	ld hl, wCryPitch
	ld a, [hli]
	ld h, [hl]
	ld l, a
	add hl, bc
	ld a, l
	ld [wCryPitch], a
	ld a, h
	ld [wCryPitch + 1], a
	pop hl

	ld a, [hli]
	ld c, a
	ld b, [hl]
	ld hl, wCryLength ; CryLength
	ld a, [hli]
	ld h, [hl]
	ld l, a
	add hl, bc

	ld a, l
	ld [wCryLength], a ; CryLength
	ld a, h
	ld [wCryLength + 1], a
	ld a, 1
	ld [wStereoPanningMask], a

	callfar _PlayCry

.done
	pop af
	ldh [rSVBK], a
	ret

.CryData:
; +pitch, +length
	dw $0000, $00c0
	dw $0000, $0040
	dw $0000, $0000
	dw $0000, $0000

PlayHitSound:
	ld a, [wNumHits]
	cp $1
	jr z, .okay
	cp $4
	ret nz

.okay
	ld a, [wTypeModifier]
	and $7f
	ret z

	cp EFFECTIVE
	ld de, SFX_DAMAGE
	jr z, .play

	ld de, SFX_SUPER_EFFECTIVE
	jr nc, .play

	ld de, SFX_NOT_VERY_EFFECTIVE

.play
	call PlaySFX
	ret

BattleAnimAssignPals:
	ldh a, [hCGB]
	and a
	jr nz, .cgb
	ldh a, [hSGB]
	and a
	ld a, %11100000
	jr z, .sgb
	ld a, %11110000

.sgb
	ld [wOBP0], a
	ld a, %11100100
	ld [wBGP], a
	ld [wOBP1], a
	ret

.cgb
	ld a, %11100100
	ld [wBGP], a
	ld [wOBP0], a
	ld [wOBP1], a
	call DmgToCgbBGPals
	lb de, %11100100, %11100100
	call DmgToCgbObjPals
	ret

ClearBattleAnims::
; Clear animation block
; Keep the custom palette flag, so the default palettes still get reloaded.
	ld a, [wBattleAnimFlags]
	and 1 << BATTLEANIM_CUSTOM_PAL_F
	push af
	ld hl, wLYOverrides
	ld bc, wBattleAnimEnd - wLYOverrides
.loop
	ld [hl], $0
	inc hl
	dec bc
	ld a, c
	or b
	jr nz, .loop
	pop af
	ld [wBattleAnimFlags], a

	; The last script may have left a scanline effect running.
	xor a
	ldh [hLCDCPointer], a
	ldh [hLYOverrideStart], a
	ldh [hLYOverrideEnd], a

	ld hl, wFXAnimID
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld hl, BattleAnimations
	add hl, de
	add hl, de
	add hl, de
	call GetBattleAnimPointer
	call BattleAnimAssignPals
	call BattleAnimRequestPals
	call BattleAnimDelayFrame
	ret

BattleAnim_RevertPals:
	call WaitTop
	ld a, %11100100
	ld [wBGP], a
	ld [wOBP0], a
	ld [wOBP1], a
	call DmgToCgbBGPals
	lb de, %11100100, %11100100
	call DmgToCgbObjPals
	call BattleAnimRequestPals
	xor a
	ldh [hSCX], a
	ldh [hSCY], a
	call BattleAnimDelayFrame
	ld a, $1
	ldh [hBGMapMode], a
	ret

BattleAnim_SetBGPals:
	ldh [rBGP], a
	ldh a, [hCGB]
	and a
	ret z
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals2
	ld de, wBGPals1
	ldh a, [rBGP]
	ld b, a
	ld a, [wDoubleBattle]
	and a
	jr nz, .doubles
	ld c, 7
	call CopyPals
	jr .obj
.doubles
	ld c, 2
	call CopyPals ; 0, 1
	; Doubles: colors 1 and 2 of palettes 2 and 3 are the HP bars, so only remap 0
	; and 3.
	ldh a, [rBGP]
	ld b, a
	call .hp_palette ; 2
	call .hp_palette ; 3
	ld c, 3
	call CopyPals ; 4, 5, 6
	; Doubles draw the background and HUDs in the text palette, so include it.
	call .hp_palette ; 7
.obj
	ld hl, wOBPals2
	ld de, wOBPals1
	ldh a, [rBGP]
	ld b, a
	ld c, 2
	call CopyPals
	pop af
	ldh [rSVBK], a
	ld a, $1
	ldh [hCGBPalUpdate], a
	ret

.hp_palette
; de = source, hl = destination, b = BGP. Only remaps colors 0 and 3. Advances
; both pointers.
	push bc
	ld a, b
	and 3
	call .src_colour
	push de
	inc de
	inc de
	ld c, 4
.mid
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	jr nz, .mid
	pop de
	ld a, b
	rlca
	rlca
	and 3
	call .src_colour
	ld a, PALETTE_SIZE
	add e
	ld e, a
	adc d
	sub e
	ld d, a
	pop bc
	ret

.src_colour
; [hl++] <- colour a of the source palette at de
	push de
	add a
	add e
	ld e, a
	adc d
	sub e
	ld d, a
	ld a, [de]
	ld [hli], a
	inc de
	ld a, [de]
	ld [hli], a
	pop de
	ret

BattleAnim_SetOBPals:
	ldh [rOBP0], a
	ldh a, [hCGB]
	and a
	ret z
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld hl, wOBPals2 palette PAL_BATTLE_OB_GRAY
	ld de, wOBPals1 palette PAL_BATTLE_OB_GRAY
	ldh a, [rOBP0]
	ld b, a
	ld c, 2
	call CopyPals
	pop af
	ldh [rSVBK], a
	ld a, $1
	ldh [hCGBPalUpdate], a
	ret

BattleAnim_UpdateOAM_All:
; A busy frame can run past VBlank: don't send a half-written list.
	ldh a, [hOAMUpdate]
	push af
	ld a, 1
	ldh [hOAMUpdate], a
	call .update
	pop af
	ldh [hOAMUpdate], a
	ret

.update
	xor a
	ld [wBattleAnimOAMPointerLo], a
	ld hl, wActiveAnimObjects
	ld e, NUM_ANIM_OBJECTS
.loop
	ld a, [hl]
	and a
	jr z, .next
	ld c, l
	ld b, h
	push hl
	push de
	call DoBattleAnimFrame
	farcall BattleAnimOAMUpdate
	pop de
	pop hl
	jr c, .done

.next
	ld bc, BATTLEANIMSTRUCT_LENGTH
	add hl, bc
	dec e
	jr nz, .loop
	ld a, [wBattleAnimOAMPointerLo]
	ld l, a
	ld h, HIGH(wVirtualOAM)
.loop2
	ld a, l
	cp LOW(wVirtualOAMEnd)
	jr nc, .done
	xor a
	ld [hli], a
	jr .loop2

.done
	ret
