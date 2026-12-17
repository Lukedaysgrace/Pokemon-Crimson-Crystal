UserPartyAttr::
	push af
	ldh a, [hBattleTurn]
	and a
	jr nz, .ot
	pop af
	jr BattlePartyAttr
.ot
	pop af
	jr OTPartyAttr

OpponentPartyAttr::
	push af
	ldh a, [hBattleTurn]
	and a
	jr z, .ot
	pop af
	jr BattlePartyAttr
.ot
	pop af
	jr OTPartyAttr

BattlePartyAttr::
; Get attribute a from the party struct of the active battle mon.
; Double battles: a mirrored player area holds a foe (an OT party index).
	push bc
	ld c, a
	ld a, [wDBMirror]
	rra ; carry: DB_MIRROR_PLAYER_AREA_F
	ld a, [wCurBattleMon]
	jr PartyAttr_Pick

OTPartyAttr::
; Get attribute a from the party struct of the active enemy mon.
; Double battles: a mirrored enemy area holds a player mon (an ally target).
	push bc
	ld c, a
	ld a, [wDBMirror]
	rra
	rra ; carry: DB_MIRROR_ENEMY_AREA_F
	ccf
	ld a, [wCurOTMon]
PartyAttr_Pick:
; carry = the OT party
	assert DB_MIRROR_PLAYER_AREA_F == 0 && DB_MIRROR_ENEMY_AREA_F == 1
	ld hl, wPartyMons
	jr nc, .got_party
	ld hl, wOTPartyMon1Species
.got_party
	ld b, 0
	add hl, bc
	call GetPartyLocation
	pop bc
	ret

ResetDamage::
	xor a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ret

SetPlayerTurn::
	xor a
	ldh [hBattleTurn], a
	ret

SetEnemyTurn::
	ld a, 1
	ldh [hBattleTurn], a
	ret

UpdateOpponentInParty::
	ldh a, [hBattleTurn]
	and a
	jr z, UpdateEnemyMonInParty
	jr UpdateBattleMonInParty

UpdateUserInParty::
	ldh a, [hBattleTurn]
	and a
	jr z, UpdateBattleMonInParty
	jr UpdateEnemyMonInParty

UpdateBattleMonInParty::
; Update level, status, current HP
; Double battles: skip while the player working area holds a foe (mirrored).
; (Only battle code calls this, so wDBMirror is always valid here.)
	ld a, [wDBMirror]
	rra ; DB_MIRROR_PLAYER_AREA_F
	ret c
	ld a, [wCurBattleMon]

UpdateBattleMon::
	ld hl, wPartyMon1Level
	call GetPartyLocation

	ld d, h
	ld e, l
	ld hl, wBattleMonLevel
	ld bc, wBattleMonMaxHP - wBattleMonLevel
	jp CopyBytes

UpdateEnemyMonInParty::
; Update level, status, current HP

; No wildmons.
	ld a, [wBattleMode]
	dec a
	ret z
	; Double battles: skip while the enemy working area holds a player mon.
	ld a, [wDBMirror]
	bit DB_MIRROR_ENEMY_AREA_F, a
	ret nz

	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1Level
	call GetPartyLocation

	ld d, h
	ld e, l
	ld hl, wEnemyMonLevel
	ld bc, wEnemyMonMaxHP - wEnemyMonLevel
	jp CopyBytes

RefreshBattleHuds::
	call UpdateBattleHuds
	ld c, 3
	call DelayFrames
	jp WaitBGMap

UpdateBattleHuds::
	farcall UpdatePlayerHUD
	farcall UpdateEnemyHUD
	ret

INCLUDE "home/battle_vars.asm"

MobileTextBorder::
	; For mobile link battles only.
	ld a, [wLinkMode]
	cp LINK_MOBILE
	ret c

	; Draw a cell phone icon at the
	; top right corner of the border.
	hlcoord 19, 12
	ld [hl], $5e ; top
	hlcoord 19, 13
	ld [hl], $5f ; bottom
	ret

BattleTextbox::
; Restore the battle map and its palettes together before printing at hl.
	push hl
	xor a ; no tiles-only transfer of the box before the commit (doubles
	ldh [hBGMapMode], a ; move its top edge and keep bank-1 cells' banks)
	call SpeechTextbox
	call MobileTextBorder
	call UpdateSprites
	farcall CommitTilemapAndAttrmap
	ld a, 1
	ldh [hBGMapMode], a
	pop hl
	call PrintTextboxText
	ret

StdBattleTextbox::
; Open a textbox and print battle text at 20:hl.

	ldh a, [hROMBank]
	push af

	ld a, BANK(BattleText)
	rst Bankswitch

	call BattleTextbox

	pop af
	rst Bankswitch
	ret

GetBattleAnimPointer::
	ld a, BANK(BattleAnimations)
	rst Bankswitch

	ld a, [hli]
	ld [wBattleAnimAddress], a
	ld a, [hli]
	ld [wBattleAnimAddress + 1], a
	ld a, [hl]
	ld [wBattleAnimScriptBank], a

	; ClearBattleAnims is the only function that calls this...
	ld a, BANK(ClearBattleAnims)
	rst Bankswitch

	ret

GetBattleAnimByte::
	push hl
	push de

	ld hl, wBattleAnimAddress
	ld e, [hl]
	inc hl
	ld d, [hl]

	ld a, [wBattleAnimScriptBank]
	rst Bankswitch

	ld a, [de]
	ld [wBattleAnimByte], a
	inc de

	ld a, BANK(BattleAnimCommands)
	rst Bankswitch

	ld [hl], d
	dec hl
	ld [hl], e

	pop de
	pop hl

	ld a, [wBattleAnimByte]
	ret
