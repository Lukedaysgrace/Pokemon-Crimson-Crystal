; Double battles: the battle screen. See docs/double-battles.md section 5.
; (same section as engine/battle/double_battle.asm)
;
;    col 0     6      13     19
; row 0  [E-L HUD][ E-L pic ][ E-R pic ]   enemy pics 7x7
;     4  [E-R HUD]
; row 7  [ P-L  ][ P-R  ][ P-L HUD ]       player pics 6x6
;    10                  [ P-R HUD ]
; row 13 [------ text box (rows 13-17) ------]
;
; VRAM: positions 0/1 use the singles locations in bank 0 (vTiles2 $31/$00).
; Bank 1 BG tiles: $00-$7f animated front pic buffer, $80-$88 red HP fills,
; $89-$a6 narrow HUD text, $a7/$a8 coloured gender symbols, $a9 blank,
; $ab-$ce right player pic, $cf-$ff right enemy pic.

DB_TILE_RED_FILL    EQU $80
DB_TILE_BLANK1      EQU $a9
	assert DB_TILE_BLANK1 == DB_ANIM_BLANK_TILE, "PokeAnim_PlaceUnpaddedGraphic pads with DB_ANIM_BLANK_TILE"
DB_TILE_TEXT_EL     EQU $89 ; 5 tiles
DB_TILE_TEXT_ER     EQU $8e ; 5 tiles
DB_TILE_TEXT_PL     EQU $93 ; 11 tiles (7 used)
DB_TILE_TEXT_PR     EQU $9e ; 9 tiles (7 used)
DB_TILE_MALE        EQU $a7 ; ♂ in colour 2: blue in the EXP palette
DB_TILE_FEMALE      EQU $a8 ; ♀ in colour 1: red in the HP bar palette
DB_TILE_PIC_PR      EQU $ab
DB_TILE_PIC_ER      EQU $cf

DB_PAL_HP_GREEN_RED EQU 2 ; white, red, green, black
DB_PAL_HP_YELLOW    EQU 3
DB_PAL_PIC_ER       EQU 5
DB_PAL_PIC_PR       EQU 6

; layout fields
DBL_PICX   EQU 0
DBL_PICY   EQU 1
DBL_PICW   EQU 2
DBL_PICH   EQU 3
DBL_TILE   EQU 4
DBL_ATTR   EQU 5
DBL_HUDX   EQU 6
DBL_HUDY   EQU 7
DBL_TEXT   EQU 8
DBL_HUDW   EQU 9
DBL_SIZE   EQU 10

DBLayout:
	; pic x, y, w, h, first tile, attributes,                        HUD x, y, text tiles, HUD width
	db  0, 7, 6, 6, $31,             PAL_BATTLE_BG_PLAYER,            12, 7, DB_TILE_TEXT_PL, 8 ; player left
	db  6, 0, 7, 7, $00,             PAL_BATTLE_BG_ENEMY,              0, 0, DB_TILE_TEXT_EL, 6 ; enemy left
	db  6, 7, 6, 6, DB_TILE_PIC_PR,  DB_PAL_PIC_PR | VRAM_BANK_1,     12, 10, DB_TILE_TEXT_PR, 8 ; player right
	db 13, 0, 7, 7, DB_TILE_PIC_ER,  DB_PAL_PIC_ER | VRAM_BANK_1,      0, 4, DB_TILE_TEXT_ER, 6 ; enemy right

DB_Layout:
; a = position, c = DBL_* field -> a
	push hl
	push bc
	ld b, 0
	ld hl, DBLayout
	push bc
	ld bc, DBL_SIZE
	call AddNTimes
	pop bc
	add hl, bc
	ld a, [hl]
	pop bc
	pop hl
	ret

DB_Coord:
; b = column, c = row -> hl = wTileMap address
	push de
	ld hl, wTileMap
	ld de, SCREEN_WIDTH
	ld a, c
	and a
	jr z, .col
.row
	add hl, de
	dec a
	jr nz, .row
.col
	ld e, b
	ld d, 0
	add hl, de
	pop de
	ret

DB_PicCoord:
; a = position -> hl = its pic's top-left in wTileMap, b = width, c = height
	push af
	ld c, DBL_PICX
	call DB_Layout
	ld b, a
	pop af
	push af
	ld c, DBL_PICY
	call DB_Layout
	ld c, a
	call DB_Coord
	pop af
	push af
	ld c, DBL_PICW
	call DB_Layout
	ld b, a
	pop af
	ld c, DBL_PICH
	jp DB_Layout_c

DB_Layout_c:
	call DB_Layout
	ld c, a
	ret

DB_HUDCoord:
; a = position -> hl = its HUD's top-left in wTileMap
	push af
	ld c, DBL_HUDX
	call DB_Layout
	ld b, a
	pop af
	ld c, DBL_HUDY
	call DB_Layout
	ld c, a
	jp DB_Coord

DB_FillRect:
; hl = top-left, b = width, c = height, a = byte
	push de
	ld e, a
.row
	push bc
	push hl
.col
	ld [hl], e
	inc hl
	dec b
	jr nz, .col
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	dec c
	jr nz, .row
	pop de
	ret

DB_AttrOf:
; hl = wTileMap address -> hl = the matching wAttrMap address
	push de
	ld de, wAttrMap - wTileMap
	add hl, de
	pop de
	ret

DB_AreaPosition::
; a = area (0 player, 1 enemy) -> a = position loaded there ($ff = none)
	and a
	ld a, [wDBLoadedPlayer]
	ret z
	ld a, [wDBLoadedEnemy]
	ret

; ---------------------------------------------------------------------------
; Screen setup

DB_GfxInitScreen::
; After the intro: trainers leave, every battler comes out.
	ld a, [wBattleMode]
	dec a
	jr z, .wild
	; tag battle: the partner speaks up too
	call DB_IsTag
	jr z, .no_partner
	ld a, 1
	call DB_TagUseNames
	ld hl, DBText_TagWantsToBattle
	call BattleTextbox
	xor a
	call DB_TagUseNames
.no_partner
	; the enemy trainer slides out
	hlcoord 18, 0
	ld a, 8
	call DB_SlideBattlePicOut
	jr .player
.wild
	hlcoord 12, 0
	lb bc, 7, 7
	call ClearBox
.player
	; the player's trainer slides out
	hlcoord 1, 5
	ld a, 9
	call DB_SlideBattlePicOut
	; doubles screen state
	ld a, 1
	ld [wDBScreenActive], a
	call DB_InitRow12
	call DB_LoadHUDTiles
	call DB_GfxClearField
	ld b, SCGB_BATTLE_COLORS
	call GetSGBLayout ; palettes + DB_BuildAttrMap (FinishBattleScreenLayout hook)
	call SetPalettes
	; foes first, then the player's Pokemon, like singles
	ld a, DB_ENEMY_LEFT
	call .send
	ld a, DB_ENEMY_RIGHT
	call .send
	ld a, DB_PLAYER_LEFT
	call .send
	ld a, DB_PLAYER_RIGHT
	call .send
	farcall EmptyBattleTextbox
	jp LoadTileMapToTempTileMap

.send
	ld [wDBGfxPos], a
	call DB_IsActive
	ret z
	ld a, [wDBGfxPos]
	and 1
	jr z, .player_text
	ld a, [wDBGfxPos]
	call DB_LoadSelf
.trainer_text
	ld a, [wDBGfxPos]
	call DB_EnemySentOutText
	jr .anim
.player_text
	ld a, [wDBGfxPos]
	call DB_LoadSelf
	farcall SendOutMonText
.anim
	ld a, [wDBGfxPos]
	jp DB_GfxSendOut

DBText_TagWantsToBattle:
	text "<ENEMY>"
	line "joins the battle!"
	prompt

DB_SlideBattlePicOut:
; SlideBattlePicOut (Battle Core) in this bank: hl and a are its arguments,
; which a farcall would clobber.
	ld [wDBGfxTmp], a
	ld c, a
.loop
	push bc
	push hl
	ld b, 7
.loop2
	push hl
	call .DoFrame
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	dec b
	jr nz, .loop2
	ld c, 2
	call DelayFrames
	pop hl
	pop bc
	dec c
	jr nz, .loop
	ret

.DoFrame:
	ld a, [wDBGfxTmp]
	ld c, a
	cp 8
	jr nz, .back
.forward
	ld a, [hli]
	ld [hld], a
	dec hl
	dec c
	jr nz, .forward
	ret
.back
	ld a, [hld]
	ld [hli], a
	inc hl
	dec c
	jr nz, .back
	ret

DB_InitRow12:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBRow12Tiles)
	ldh [rSVBK], a
	ld hl, wDBRow12Tiles
	ld bc, SCREEN_WIDTH
	ld a, " "
	call ByteFill
	ld hl, wDBRow12Attrs
	ld bc, SCREEN_WIDTH
	ld a, PAL_BATTLE_BG_TEXT
	call ByteFill
	pop af
	ldh [rSVBK], a
	ret

DB_SaveRow12::
; Remember field row 12: the doubles text box frame sits below it.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBRow12Tiles)
	ldh [rSVBK], a
	hlcoord 0, 12
	ld de, wDBRow12Tiles
	ld bc, SCREEN_WIDTH
	call CopyBytes
	hlcoord 0, 12, wAttrMap
	ld de, wDBRow12Attrs
	ld bc, SCREEN_WIDTH
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ret

DB_TextboxFixup::
; Farcalled from CommitTilemapAndAttrmap. A freshly drawn standard battle
; text box (rows 12-17) becomes the doubles one (rows 13-17): row 12 goes
; back to the field and row 13 becomes the top border.
	ld a, [wBattleMode]
	and a
	ret z
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, [wDBScreenActive]
	and a
	ret z
	ld a, [wDBFullMenu]
	and a
	ret nz ; a text box over the party menu or bag keeps the singles shape
	ld a, [wTileMap + 12 * SCREEN_WIDTH]
	cp "┌"
	ret nz
	ld a, [wTileMap + 13 * SCREEN_WIDTH]
	cp "│"
	ret nz
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBRow12Tiles)
	ldh [rSVBK], a
	ld hl, wDBRow12Tiles
	decoord 0, 12
	ld bc, SCREEN_WIDTH
	call CopyBytes
	ld hl, wDBRow12Attrs
	decoord 0, 12, wAttrMap
	ld bc, SCREEN_WIDTH
	call CopyBytes
	pop af
	ldh [rSVBK], a
	hlcoord 0, 13
	ld a, "┌"
	ld [hli], a
	ld a, "─"
	ld c, SCREEN_WIDTH - 2
.border
	ld [hli], a
	dec c
	jr nz, .border
	ld [hl], "┐"
	ret

DB_MenuBoxFixup::
; After Draw2DMenu draws the battle menu (cols 8-19 from row 12): like the
; doubles text box, its top edge goes on row 13 and row 12 stays the field
; (the right-hand player pic's bottom row and HP numbers).
	ld a, [wDBScreenActive]
	and a
	ret z
	ld a, [wDBFullMenu]
	and a
	ret nz
	ld a, [wTileMap + 12 * SCREEN_WIDTH + 8]
	cp "┌"
	ret nz
	ld a, [wTileMap + 13 * SCREEN_WIDTH + 8]
	cp "│"
	ret nz
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBRow12Tiles)
	ldh [rSVBK], a
	ld hl, wDBRow12Tiles + 8
	decoord 8, 12
	ld bc, SCREEN_WIDTH - 8
	call CopyBytes
	ld hl, wDBRow12Attrs + 8
	decoord 8, 12, wAttrMap
	ld bc, SCREEN_WIDTH - 8
	call CopyBytes
	pop af
	ldh [rSVBK], a
	hlcoord 8, 13
	ld a, "┌"
	ld [hli], a
	ld a, "─"
	ld c, SCREEN_WIDTH - 8 - 2
.border
	ld [hli], a
	dec c
	jr nz, .border
	ld [hl], "┐"
	ret

DB_LoadHUDTiles:
; Bank 1: red HP bar fills (colour 2 -> colour 1 of palette 2) and a blank.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBTextBuf)
	ldh [rSVBK], a
	; FontBattleExtra tiles 2-10 are the HP fills ($62-$6a)
	ld hl, FontBattleExtra + 2 tiles
	ld de, wDBTextBuf
	ld bc, 9 tiles
	ld a, BANK(FontBattleExtra)
	call FarCopyBytes
	ld hl, wDBTextBuf
	ld c, 9 * 8
.recolor
	; lo = plane 0, hi = plane 1; colour 2 (hi only) becomes colour 1 (lo only)
	ld a, [hli]
	ld b, a ; lo
	ld a, [hld]
	ld d, a ; hi
	cpl
	and b ; lo & ~hi: colour 1 pixels stay
	ld e, a
	ld a, b
	cpl
	and d ; hi & ~lo: colour 2 pixels
	or e
	ld e, a ; new lo
	ld a, b
	and d ; colour 3 pixels keep both planes
	ld d, a ; new hi
	ld a, e
	or d
	ld [hli], a
	ld a, d
	ld [hli], a
	dec c
	jr nz, .recolor
	ld a, 1
	ldh [rVBK], a
	ld de, wDBTextBuf
	ld hl, vTiles4 tile (DB_TILE_RED_FILL - $80)
	lb bc, BANK(@), 9
	call Get2bpp
	; the coloured gender symbols and a blank tile for cleared bank 1
	; areas, in one transfer ($a7-$a9)
	call DB_BuildGenderTiles
	ld hl, wDBTextBuf + 2 tiles
	ld bc, 1 tiles
	xor a
	call ByteFill
	ld de, wDBTextBuf
	ld hl, vTiles4 tile (DB_TILE_MALE - $80)
	lb bc, BANK(@), 3
	call Get2bpp
	xor a
	ldh [rVBK], a
	pop af
	ldh [rSVBK], a
	ret

DB_GfxEndScreen::
; The battle is decided: back to the singles screen (empty field, singles
; text box and palettes) for the trainer's slide-in and the closing texts.
	ld a, [wDBScreenActive]
	and a
	ret z
	call ClearSprites
	xor a
	ld hl, wDBShown
	ld b, a
	call DB_WriteVar
	ld a, 1
	call DB_WriteVar
	ld a, 2
	call DB_WriteVar
	ld a, 3
	call DB_WriteVar
	hlcoord 0, 0
	lb bc, SCREEN_WIDTH, 13
	ld a, " "
	call DB_FillRect
	hlcoord 0, 0, wAttrMap
	lb bc, SCREEN_WIDTH, 13
	ld a, PAL_BATTLE_BG_TEXT
	call DB_FillRect
	call DB_CommitScreen
	xor a
	ld [wDBScreenActive], a
	ld b, SCGB_BATTLE_COLORS
	call GetSGBLayout ; singles palettes and attributes again
	call SetPalettes
	farcall EmptyBattleTextbox
	jp DB_CommitScreen

DB_GfxClearField:
; Rows 0-12: blank tiles and the text palette.
	hlcoord 0, 0
	lb bc, SCREEN_WIDTH, 13
	ld a, " "
	call DB_FillRect
	hlcoord 0, 0, wAttrMap
	lb bc, SCREEN_WIDTH, 13
	ld a, PAL_BATTLE_BG_TEXT
	jp DB_FillRect

DB_BuildAttrMap::
; Replaces FinishBattleScreenLayout in doubles: text palette everywhere,
; then each battler's pic and HUD colours.
	call DB_BuildAttrMapNoApply
	farcall ApplyAttrMap
	ret

DB_BuildAttrMapNoApply::
; DB_BuildAttrMap in WRAM only (HUD tiles and attributes; no VRAM).
	hlcoord 0, 0, wAttrMap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, PAL_BATTLE_BG_TEXT
	call ByteFill
	xor a
.loop
	ld [wDBGfxPos], a
	call DB_IsShown
	jr z, .empty
	ld a, [wDBGfxPos]
	call DB_PicAttrs
	ld a, [wDBGfxPos]
	call DB_DrawHUDInternal
.next
	ld a, [wDBGfxPos]
	inc a
	cp NUM_DB_POSITIONS
	jr c, .loop
	jp DB_SaveRow12

.empty
; Nobody stands here, so its cells now get the text palette in bank 0. A
; right-hand spot left empty (a faint) still holds the bank 1 blank there,
; which in bank 0 is the font's "j": make those cells the bank 0 blank.
	ld a, [wDBGfxPos]
	call DB_PicCoord
.row
	push bc
	push hl
.col
	ld a, [hl]
	cp DB_TILE_BLANK1
	jr nz, .keep
	ld [hl], " "
.keep
	inc hl
	dec b
	jr nz, .col
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	dec c
	jr nz, .row
	jr .next

DB_MoveInfoBoxTop::
; MoveInfoBox, doubles: the arrow over the Pokemon choosing would sit on the
; box's edge, so it is hidden while the move list is open (BattleMenu and
; the target cursor show it again). The box itself is reshaped once it is
; filled in (DB_MoveInfoBoxTighten).
	jp DB_HideArrow

DB_MoveInfoBoxTighten::
; End of BattleMoveInfoStats, doubles. The info box is drawn on rows 8-12
; with its three lines on rows 9-11; it moves up a row (rows 7-11), with no
; gap, and covers the whole left-hand player pic with row 12's blank, so
; its icons can borrow that pic's palette (LoadBattleCategoryAndTypePals)
; without recolouring anything on screen (the HP bar palettes stay put).
; Row 12 gets back the move list's own top edge under the box. The battle
; menu's snapshot brings everything back when the list closes.
	ld b, 7
.row
	; row b <- row b + 1, tiles and attributes, columns 0-10
	push bc
	ld a, b
	ld hl, wTileMap
	ld bc, SCREEN_WIDTH
	call AddNTimes
	push hl
	ld d, h
	ld e, l
	ld bc, SCREEN_WIDTH
	add hl, bc
	ld bc, 11
	call CopyBytes
	pop hl
	call DB_AttrOf
	ld d, h
	ld e, l
	ld bc, SCREEN_WIDTH
	add hl, bc
	ld bc, 11
	call CopyBytes
	pop bc
	inc b
	ld a, b
	cp 12
	jr c, .row
	; the top and bottom edges: text palette
	hlcoord 0, 7, wAttrMap
	lb bc, 11, 1
	ld a, PAL_BATTLE_BG_TEXT
	call DB_FillRect
	hlcoord 0, 11, wAttrMap
	lb bc, 11, 2
	ld a, PAL_BATTLE_BG_TEXT
	call DB_FillRect
	; row 12: blank under the pic's last row, then the move list's edge
	hlcoord 0, 12
	ld a, " "
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld a, "┌"
	ld [hli], a
	ld a, "─"
	ld c, 6
.edge
	ld [hli], a
	dec c
	jr nz, .edge
	; Show the cursor on the move whose stats we just drew.
	farcall Move2DMenuCursor
	jp DB_CommitScreen

RestoreMoveMenuScreen::
; Restore the backpic and its palette in the same VBlank in doubles.
	ld a, [wDBScreenActive]
	and a
	jr z, .singles
	call DB_BuildAttrMapNoApply
	jp DB_CommitScreen
.singles
	hlcoord 0, 8, wAttrMap
	lb bc, 4, 10
	xor a ; PAL_BATTLE_BG_PLAYER
	call FillBoxWithByte
	hlcoord 10, 8, wAttrMap
	lb bc, 3, 1
	ld a, PAL_BATTLE_BG_PLAYER_HP
	call FillBoxWithByte
	; (10, 11) is the EXP bar's first cell, not part of the HP box. Giving it
	; the HP palette turned the start of the bar red/yellow at low HP.
	ld a, PAL_BATTLE_BG_EXP
	ldcoord_a 10, 11, wAttrMap
	call CGBOnly_CopyTilemapAtOnce
	ld a, 1
	ldh [hCGBPalUpdate], a
	ret

DB_GfxRedrawField::
; Full redraw after a full-screen menu (party, bag). Nothing reaches the
; screen until the final commit; palettes come on after it.
	xor a
	ldh [hBGMapMode], a
	call DB_LoadNaturalPair ; (no ally target mirrored in the areas)
	call DB_LoadHUDTiles
	call DB_GfxClearField
	call DB_StoreLoaded
	xor a
.loop
	ld [wDBGfxPos], a
	call DB_IsShown
	jr z, .next
	ld a, [wDBGfxPos]
	call DB_GfxLoadPicSafe
	ld a, [wDBGfxPos]
	call DB_PlacePic
.next
	ld a, [wDBGfxPos]
	inc a
	cp NUM_DB_POSITIONS
	jr c, .loop
	ld b, SCGB_BATTLE_COLORS
	call GetSGBLayout
	call DB_CommitScreen
	call SetPalettes
	ld a, 1
	ldh [hBGMapMode], a
	jp LoadTileMapToTempTileMap

DB_CommitScreen::
	call DB_SaveRow12
	farcall CommitTilemapAndAttrmap
	ret

; ---------------------------------------------------------------------------
; Pics

DB_GfxLoadPicSafe:
; a = position: load its pic, keeping the working pair as it was.
	push af
	ld a, [wDBLoadedPlayer]
	ld b, a
	ld a, [wDBLoadedEnemy]
	ld c, a
	ld a, [wDBMirror]
	pop de
	push bc
	push af
	push de
	ld a, d
	call DB_LoadSelf
	pop de ; (DB_LoadSelf clobbers de)
	ld a, d
	call DB_GfxLoadPic
	pop af
	pop bc
	; restore the earlier pair (unmirrored pairs only)
	and a
	ret nz
	ld a, b
	cp DB_NO_POSITION
	ret z
	ld a, c
	cp DB_NO_POSITION
	ret z
	jp DB_LoadPair

DB_AnimObjOffset::
; Farcalled from BattleAnimOAMUpdate (bc = the object). Battle animations
; are scripted for the singles pic spots; here their coordinates are mapped
; onto the battlers actually involved. The foe-side spot moves by dE, the
; player-side spot by dP, and points in between by a blend of the two
; (by horizontal position), so a projectile still travels from user to target.
	ld a, [wDoubleBattle]
	and a
	ret z
	push bc
	push de
	call DB_AnimObjBank
	; x position -> blend weight (0 at the foe's pic, 32 at the player's).
	; The two singles pics don't overlap horizontally, so anything drawn on
	; a pic follows that pic exactly; a projectile in between is blended.
	ld a, [wBattleAnimTempXCoord]
	cp DB_ANIM_FOE_X
	jr c, .left_of_foe
	xor a
	jr .weight_ok
.left_of_foe
	cp DB_ANIM_PLAYER_X + 1
	ld a, DB_ANIM_BLEND
	jr c, .weight_ok
	ld a, [wBattleAnimTempXCoord]
	ld b, a
	ld a, DB_ANIM_FOE_X
	sub b
.weight_ok
	ld [wDBAnimTmp], a
	; x
	ld c, 0
	call .deltas
	call DB_AnimLerp
	ld hl, wBattleAnimTempXCoord
	add [hl]
	ld [hl], a
	; y
	ld c, 1
	call .deltas
	call DB_AnimLerp
	ld hl, wBattleAnimTempYCoord
	add [hl]
	ld [hl], a
	pop de
	pop bc
	ret

.deltas
; c = 0 (x) / 1 (y) -> b = dE, c = dP
	ld a, [wDBLoadedEnemy]
	ld hl, DB_AnimFoeDelta
	call .lookup
	ld b, a
	ld a, [wDBLoadedPlayer]
	ld hl, DB_AnimPlayerDelta
	call .lookup
	ld c, a
	ret
.lookup
	cp DB_NO_POSITION
	jr nz, .valid
	xor a
	ret
.valid
	add a
	add c
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	ret

DB_AnimObjBank:
; Head/feet sprites persist until anim_incobj, well after the BG effect
; that created them ends. Use their framesets, not a flag on that effect.
	ld hl, BATTLEANIMSTRUCT_FRAMESET_ID_HI
	add hl, bc
	ld a, [hl]
	and a
	ret nz
	ld hl, BATTLEANIMSTRUCT_FRAMESET_ID
	add hl, bc
	ld a, [hl]
	sub BATTLEANIMFRAMESET_B5
	cp BATTLEANIMFRAMESET_B8 - BATTLEANIMFRAMESET_B5 + 1
	ret nc
	and 1 ; B5/B7 = enemy feet, B6/B8 = player head
	xor 1
	call DB_AreaPosition
	cp DB_NO_POSITION
	ret z ; nobody there: no pic was lifted
	bit 1, a
	ret z
	ld hl, wBattleAnimTempPalette
	set OAM_TILE_BANK, [hl]
	ret

DB_ANIM_FOE_X    EQU 104 ; OAM x of the singles foe pic's left edge
DB_ANIM_PLAYER_X EQU 72  ; ... and of the singles player pic's right edge
DB_ANIM_BLEND    EQU DB_ANIM_FOE_X - DB_ANIM_PLAYER_X ; 32

; Pic centres in OAM coordinates (x + 8, y + 16):
;   singles foe (132, 44), singles player (48, 88)
;   P-L (32, 96), E-L (84, 44), P-R (80, 96), E-R (140, 44)
DB_AnimFoeDelta: ; position in the enemy area: centre - singles foe centre
	db 32 - 132, 96 - 44  ; P-L (an ally target)
	db 84 - 132, 0        ; E-L
	db 80 - 132, 96 - 44  ; P-R (an ally target)
	db 140 - 132, 0       ; E-R
DB_AnimPlayerDelta: ; position in the player area: centre - singles player centre
	db 32 - 48, 96 - 88   ; P-L
	db 84 - 48, 44 - 88   ; E-L (an ally target)
	db 80 - 48, 96 - 88   ; P-R
	db 140 - 48, 44 - 88  ; E-R (an ally target)

DB_AnimLerp:
; b = dE, c = dP (signed), [wDBAnimTmp] = weight w (0..32)
; -> a = dE + (dP - dE) * w / 32
	; hl = sx(c) - sx(b)
	ld a, c
	ld l, a
	add a
	sbc a
	ld h, a
	ld a, b
	ld e, a
	add a
	sbc a
	ld d, a
	ld a, l
	sub e
	ld l, a
	ld a, h
	sbc d
	ld h, a
	; sign -> [wDBAnimTmp + 1], hl = |diff|
	ld a, h
	ld [wDBAnimTmp + 1], a
	bit 7, h
	jr z, .positive
	xor a
	sub l
	ld l, a
	ld a, 0
	sbc h
	ld h, a
.positive
	; hl *= w
	ld d, h
	ld e, l
	ld hl, 0
	ld a, [wDBAnimTmp]
	and a
	jr z, .divided
.multiply
	add hl, de
	dec a
	jr nz, .multiply
	; a = hl / 32
	ld de, -DB_ANIM_BLEND
.divide
	add hl, de
	jr nc, .divided
	inc a
	jr .divide
.divided
	ld c, a
	ld a, [wDBAnimTmp + 1]
	bit 7, a
	ld a, c
	jr z, .add
	cpl
	inc a
.add
	add b
	ret

DB_BattlerGfx::
; a = 1 or 2 rows. BattleAnimCmd_BattlerGFX_*Row in doubles: copy the foe
; area battler's bottom rows (its feet) and the player area battler's top
; rows (its head) into the sprite tiles the anim objects use. A right-hand
; battler's pic is in VRAM bank 1, so its rows go to the bank 1 sprite
; tiles (DB_AnimObjOffset sets those objects' bank bit).
	ld [wDBAnimTmp], a
	ld a, [wDBMirror]
	and a
	ret nz ; both pics share scanlines, so neither is lifted out
	; enemy feet: 7 columns of `rows` tiles, from row 7 - rows
	ld a, 1
	call DB_AreaPosition
	ld hl, vTiles2
	cp DB_ENEMY_RIGHT
	jr nz, .enemy_slot
	ld hl, vTiles4 tile (DB_TILE_PIC_ER - $80)
	ld a, 1
	ldh [rVBK], a
.enemy_slot
	ld a, [wDBAnimTmp]
	ld b, a
	ld a, 7
	sub b
	swap a ; tiles -> bytes (x16)
	ld e, a
	ld d, 0
	add hl, de
	ld d, h
	ld e, l
	; destination: tile $80 - 13 x rows
	ld a, [wDBAnimTmp]
	ld b, a
	add a
	add a
	add a
	add b
	add b
	add b
	add b
	add b ; 13 x rows
	ld b, a
	ld a, $80
	sub b
	ld [wDBAnimTmp + 1], a
	call .tile_addr
	ld c, 7 ; columns
	ld b, 7 ; tiles per source column
	call .columns
	xor a
	ldh [rVBK], a
	; player head: 6 columns of `rows` tiles, from row 0
	xor a
	call DB_AreaPosition
	ld de, vTiles2 tile $31
	cp DB_PLAYER_RIGHT
	jr nz, .player_slot
	ld de, vTiles4 tile (DB_TILE_PIC_PR - $80)
	ld a, 1
	ldh [rVBK], a
.player_slot
	ld a, [wDBAnimTmp]
	ld c, a
	add a
	add c
	add a ; 6 x rows
	ld c, a
	ld a, $80
	sub c
	ld [wDBAnimTmp + 1], a
	call .tile_addr
	ld c, 6
	ld b, 6
	call .columns
	xor a
	ldh [rVBK], a
	; the sprites take the object palettes: give them the colours of the
	; battlers they were lifted from
	ldh a, [rSVBK]
	push af
	ld a, BANK(wTempBattleMonSpecies)
	ldh [rSVBK], a
	ld c, 8 + PAL_BATTLE_OB_PLAYER
	farcall LoadDefaultBattlePalette
	ld c, 8 + PAL_BATTLE_OB_ENEMY
	farcall LoadDefaultBattlePalette
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld hl, wOBPals1
	ld de, wOBPals2
	ld bc, 2 palettes
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ld a, 1
	ldh [hCGBPalUpdate], a
	ret

.tile_addr
; hl = vTiles0 tile [wDBAnimTmp + 1]
	ld a, [wDBAnimTmp + 1]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld a, h
	add HIGH(vTiles0)
	ld h, a
	ret

.columns
; de = first source tile, hl = destination; c columns, b = source column
; height (tiles); copies [wDBAnimTmp] tiles per column
.column
	push bc
	push de
	push hl
	ld a, [wDBAnimTmp]
	ld c, a
	ld b, BANK(@) ; (the source is VRAM)
	call Request2bpp
	pop hl
	ld a, [wDBAnimTmp]
	swap a
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	pop de
	pop bc
	push bc
	ld a, b
	swap a ; source column height in bytes (7 or 6 tiles: < 256)
	add e
	ld e, a
	adc d
	sub e
	ld d, a
	pop bc
	dec c
	jr nz, .column
	ret

DB_ClearPicRows::
; a: bit 0 = area (0 player, 1 enemy), bit 1 = two rows. Blank the rows a
; head/feet sprite was lifted from (a foe's bottom rows, a player
; battler's top rows) of that area's battler.
	ld b, a
	and 1
	push bc
	call DB_AreaPosition
	pop bc
	cp DB_NO_POSITION
	ret z
	ld [wDBGfxTmp], a
	ld a, b
	and 2
	ld a, 1
	jr z, .rows
	inc a
.rows
	ld [wDBGfxTmp + 1], a
	ld a, [wDBGfxTmp]
	call DB_PicCoord ; hl = top left, b = width, c = height
	ld a, [wDBGfxTmp]
	and 1
	jr z, .top
	; a foe: the bottom rows
	ld a, c
	ld de, SCREEN_WIDTH
	push bc
	ld b, a
	ld a, [wDBGfxTmp + 1]
	ld c, a
	ld a, b
	sub c
	pop bc
.down
	and a
	jr z, .top
	add hl, de
	dec a
	jr .down
.top
	ld a, [wDBGfxTmp + 1]
	ld c, a
	push hl
	push bc
	ld a, [wDBGfxTmp]
	ld c, DBL_ATTR
	call DB_Layout
	bit OAM_TILE_BANK, a
	ld a, " "
	jr z, .got_blank
	ld a, DB_TILE_BLANK1
.got_blank
	pop bc
	pop hl
	jp DB_FillRect

DB_AreaBGPalSlot::
; a = area (0 player, 1 enemy) -> a = the BG palette of the pic there
	ld b, a
	call DB_AreaPosition
	cp DB_NO_POSITION
	jr z, .default
	ld c, DBL_ATTR
	call DB_Layout
	and PALETTE_MASK
	ret
.default
	ld a, b ; PAL_BATTLE_BG_PLAYER / PAL_BATTLE_BG_ENEMY
	ret

DB_PicDestFor::
; Farcalled from DBAnimPicDest: b = area (0 player, else enemy), de = the
; singles VRAM address -> hl, with rVBK = 1 if that area's battler is on the
; right.
	ld a, b
	and a
	jr z, .area_ok
	ld a, 1
.area_ok
	call DB_AreaPosition
	ld h, d
	ld l, e
	cp DB_NO_POSITION
	ret z
	and 2
	ret z ; left: the singles slots
	ld a, 1
	ldh [rVBK], a
	; foe pic tiles $00-$30?
	ld a, d
	cp HIGH(vTiles2 tile 7 * 7)
	jr c, .maybe_foe
	jr nz, .maybe_player
	ld a, e
	cp LOW(vTiles2 tile 7 * 7)
	jr nc, .maybe_player
.maybe_foe
	ld a, d
	cp HIGH(vTiles2)
	ret c ; staging (vTiles0/1): same address, bank 1
	ld hl, -vTiles2 + (vTiles4 tile (DB_TILE_PIC_ER - $80))
	add hl, de
	ret
.maybe_player
	; player pic tiles $31-$54?
	ld a, d
	cp HIGH(vTiles2 tile ($31 + 6 * 6))
	jr c, .player
	ret nz
	ld a, e
	cp LOW(vTiles2 tile ($31 + 6 * 6))
	ret nc
.player
	ld hl, -(vTiles2 tile $31) + (vTiles4 tile (DB_TILE_PIC_PR - $80))
	add hl, de
	ret

DB_DropPlayerSub::
; Farcalled from DropPlayerSub/DropEnemySub: carry if the pic was reloaded
; here. Mirrored battlers need their actual side's shape even on the left.
	xor a
	jr DB_DropSub
DB_DropEnemySub::
	ld a, 1
DB_DropSub:
	ld b, a
	ld a, [wDoubleBattle]
	and a
	ret z
	ld a, b
	call DB_AreaPosition
	cp DB_NO_POSITION
	ret z ; (nc)
	; The enemy's singles path also uploads animation frames into bank 1,
	; which doubles reserves for its own send-out buffer and HUDs.
	call DB_GfxLoadPicNoSub
	scf
	ret

DB_GfxLoadPic:
; a = position, loaded in one of the areas: decompress its pic into its VRAM
; slot, or its Substitute doll / Minimize shape when it has one.
	ld [wDBGfxTmp + 2], a
	call DB_PicArea
	ld hl, wPlayerSubStatus4
	ld de, wPlayerMinimized
	jr z, .got_vars
	ld hl, wEnemySubStatus4
	ld de, wEnemyMinimized
.got_vars
	ldh a, [hBattleTurn]
	push af
	ld a, [wDBGfxTmp + 3]
	ldh [hBattleTurn], a ; the anim commands go by the battle turn
	bit SUBSTATUS_SUBSTITUTE, [hl]
	ld hl, BattleAnimCmd_RaiseSub
	jr nz, .anim
	ld a, [de]
	and a
	ld hl, BattleAnimCmd_MinimizeOpp
	jr nz, .anim
	pop af
	ldh [hBattleTurn], a
	ld a, [wDBGfxTmp + 2]
	jr DB_GfxLoadPicNoSub
.anim
	ld a, BANK(BattleAnimCmd_RaiseSub)
	rst FarCall
	pop af
	ldh [hBattleTurn], a
	ret

DB_PicArea:
; [wDBGfxTmp + 2] = position -> [wDBGfxTmp + 3] = the area holding it
; (0 player, 1 enemy; an ally target can sit in the other side's area), z if 0
	ld a, [wDBLoadedPlayer]
	ld b, a
	ld a, [wDBGfxTmp + 2]
	cp b
	ld a, 0
	jr z, .got
	inc a
.got
	ld [wDBGfxTmp + 3], a
	and a
	ret

DB_GfxLoadPicNoSub:
; a = position: its own pic (no Substitute), from whichever area holds it
	ld [wDBGfxTmp + 2], a
	call DB_PicArea
	ld a, [wCurPartySpecies]
	push af
	ld a, [wDBMirror]
	and a
	jr z, .natural
	call DB_StoreLoaded
	ld a, [wDBGfxTmp + 2]
	call DB_GetAppearance
	ld b, a
	jr .got_species
.natural
	ld a, [wDBGfxTmp + 3]
	and a
	jr nz, .enemy_area
	ld a, [wBattleMonSpecies]
	ld b, a
	ld hl, wBattleMonDVs
	farcall OverridePlayerIllusionAppearance
	jr .got_species
.enemy_area
	ld a, [wEnemyMonSpecies]
	ld b, a
	ld hl, wEnemyMonDVs
	farcall OverrideEnemyIllusionAppearance
.got_species
	ld a, b
	ld [wCurPartySpecies], a
	ld a, [wDBGfxTmp + 2]
	and 1
	jr z, .no_base_data ; back pics don't need it
	ld a, b
	ld [wCurSpecies], a
	push hl
	call GetBaseData
	pop hl
.no_base_data
	predef GetUnownLetter
	ld a, [wDBGfxTmp + 2]
	cp DB_PLAYER_LEFT
	jr z, .player_left
	cp DB_ENEMY_LEFT
	jr z, .enemy_left
	ld a, 1
	ldh [rVBK], a
	ld a, [wDBGfxTmp + 2]
	cp DB_PLAYER_RIGHT
	jr z, .player_right
	ld de, vTiles4 tile (DB_TILE_PIC_ER - $80)
	jr .front
.enemy_left
	ld de, vTiles2
.front
	farcall GetMonFrontpic
	jr .done
.player_left
	ld de, vTiles2 tile $31
	jr .back
.player_right
	ld de, vTiles4 tile (DB_TILE_PIC_PR - $80)
.back
	predef GetMonBackpic
.done
	xor a
	ldh [rVBK], a
	ld a, [wDBGfxTmp + 3]
	ld b, a
	farcall ReapplyBrokenDisguiseIn
	pop af
	ld [wCurPartySpecies], a
	ret

DB_PlacePic:
; a = position: put its pic tiles and attributes in the maps.
	ld [wDBGfxTmp], a
	ld c, DBL_TILE
	call DB_Layout
	ldh [hGraphicStartTile], a
	ld a, [wDBGfxTmp]
	call DB_PicCoord
	push hl
	push bc
	predef PlaceGraphic
	xor a
	ldh [hGraphicStartTile], a
	pop bc
	pop hl
	ld a, [wDBGfxTmp]
DB_PicAttrs_hl:
	push af
	push bc
	ld c, DBL_ATTR
	call DB_Layout
	pop bc
	call DB_AttrOf
	call DB_FillRect
	pop af
	ret

DB_PicAttrs:
; a = position: its pic rectangle's attributes
	push af
	call DB_PicCoord
	pop af
	jr DB_PicAttrs_hl

DB_ClearPic::
; a = position: blank its pic rectangle (bank 1 areas get a bank 1 blank).
	ld [wDBGfxTmp], a
	call DB_PicCoord
	push hl
	push bc
	ld a, [wDBGfxTmp]
	ld c, DBL_ATTR
	call DB_Layout
	bit OAM_TILE_BANK, a
	ld a, " "
	jr z, .got_blank
	ld a, DB_TILE_BLANK1
.got_blank
	pop bc
	pop hl
	jp DB_FillRect

; ---------------------------------------------------------------------------
; Send out, withdraw, faint

DB_GfxSendOut::
; a = position (loaded in its own area): pic, cry, front-pic animation, HUD.
; No tiles-only BG map transfers meanwhile: a right-hand pic's cells change
; VRAM bank, so tiles and attributes may only reach the screen together
; (DB_CommitScreen).
; (.done turns tiles-only transfers back on, as before.)
	ld [wDBGfxPos], a
	xor a
	ldh [hBGMapMode], a
	ld a, [wDBGfxPos]
	ld b, 1
	call DB_SetShown
	ld a, [wDBGfxPos]
	call DB_LoadSelf
	ld a, [wDBGfxPos]
	call DB_GfxLoadPic
	; this position's palette still holds whoever stood here before
	farcall ReloadBattleAnimColors
	; The pic starts hidden (its cells already in its own VRAM bank), and
	; the singles send-out brings it in: the ball is thrown, pops open and
	; the Pokemon comes out (then sparkles if it is shiny).
	ld a, [wDBGfxPos]
	call DB_PicAttrs
	ld a, [wDBGfxPos]
	call DB_ClearPic
	ld a, [wDBGfxPos]
	call DB_ClearHUD
	call DB_CommitScreen
	ld a, [wDBGfxPos]
	push af
	call DB_SendOutBallAnim
	pop af
	ld [wDBGfxPos], a
	xor a
	ldh [hBGMapMode], a
	ld a, [wDBGfxPos]
	call DB_PlacePic
	ld a, [wDBGfxPos]
	call DB_DrawHUDInternal
	call DB_CommitScreen
	ld a, [wDBGfxPos]
	and 1
	jr z, .player_cry
	; Keep the displayed species through AnimateFrontpic. It uses this
	; value for frame pointers and dimensions as well as the cry.
	ld a, [wDBGfxPos]
	call DB_GetAppearance
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
	push hl
	farcall CheckBattleScene
	pop hl
	jr c, .enemy_cry
	predef GetUnownLetter
	ld de, vTiles2
	farcall GetAnimatedFrontpicBank1 ; engine/gfx/load_pics.asm
	jr c, .enemy_cry ; too many frames to fit beside the other pics
	; play it from GetAnimatedFrontpicBank1's unpadded layout
	ld hl, wDBScreenActive
	set DB_SCREEN_UNPADDED_ANIM_F, [hl]
	ld a, [wDBGfxPos]
	call DB_PicCoord
	ld d, 0
	ld e, ANIM_MON_SLOW
	predef AnimateFrontpic
	ld hl, wDBScreenActive
	res DB_SCREEN_UNPADDED_ANIM_F, [hl]
	; replace the bank 1 animation buffer with this pic's own tiles
	ld a, [wDBGfxPos]
	call DB_PlacePic
	call DB_CommitScreen
	jr .enemy_done
.enemy_cry
	ld a, $f
	ld [wCryTracks], a
	ld a, [wCurPartySpecies]
	call PlayStereoCry
.enemy_done
	ld a, [wEnemyMonSpecies]
	ld [wCurPartySpecies], a
	jr .done
.player_cry
	ld a, $f0
	ld [wCryTracks], a
	ld a, [wDBGfxPos]
	call DB_GetAppearance
	call PlayStereoCry
.done
	ld a, 1
	ldh [hBGMapMode], a
	jp LoadTileMapToTempTileMap

DB_SendOutBallAnim:
; [wDBGfxPos] = position, loaded in its own area with its pic in VRAM:
; ANIM_SEND_OUT_MON as in singles (the ball thrown in the colour of the ball
; a player's Pokemon was caught in, the poof, the Pokemon coming out), then
; the shiny sparkles. The anim objects are mapped onto this position's pic
; (DB_AnimObjOffset) and ANIM_BG_ENTER_MON shows its pic (DBBGEffect_Show).
	ldh a, [hBattleTurn]
	push af
	ld a, [wDBGfxPos]
	and 1
	ldh [hBattleTurn], a
	ld a, POKE_BALL
	jr nz, .got_ball
	ld a, [wCurBattleMon]
	ld e, a
	farcall GetPartyMonCaughtBallItem
	ld a, c
.got_ball
	ld [wCurItem], a
	xor a
	ld [wNumHits], a
	ld [wBattleAnimParam], a
	ld de, ANIM_SEND_OUT_MON
	call .play
	ld a, [wDBGfxPos]
	and 1
	jr nz, .enemy_dvs
	farcall IllusionPlayerPalette
	jr .check_shiny
.enemy_dvs
	farcall IllusionEnemyPalette
.check_shiny
	ld b, h
	ld c, l
	callfar CheckShininess
	jr nc, .done
	ld a, 1 ; shiny sparkles
	ld [wBattleAnimParam], a
	ld de, ANIM_SEND_OUT_MON
	call .play
.done
	xor a
	ld [wBattleAnimParam], a
	farcall RestoreBallOBPal
	pop af
	ldh [hBattleTurn], a
	ret

.play
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	call WaitBGMap
	predef_jump PlayBattleAnim

DB_GfxWithdraw::
; a = position leaving the field
	ld [wDBGfxPos], a
	ld b, 0
	call DB_SetShown
	ld a, [wDBGfxPos]
	call DB_ClearPic
	ld a, [wDBGfxPos]
	call DB_ClearHUD
	ld c, 30
	call DelayFrames
	jp DB_CommitScreen

DB_GfxFaint::
; a = position: its pic slides down out of sight, then its HUD goes.
	ld [wDBGfxPos], a
	call DB_PicCoord
	ld a, b
	ld [wDBGfxTmp + 1], a ; width
	ld a, c
	ld [wDBGfxTmp + 2], a ; height
	ld [wDBGfxTmp + 3], a ; steps
	push hl
	ld a, [wDBGfxPos]
	ld c, DBL_ATTR
	call DB_Layout
	bit OAM_TILE_BANK, a
	ld a, " "
	jr z, .got_blank
	ld a, DB_TILE_BLANK1
.got_blank
	ld [wDBGfxTmp], a
	pop hl
.step
	push hl
	; shift every row of the rectangle down one, bottom row first
	ld a, [wDBGfxTmp + 2]
	dec a
	jr z, .top
	ld c, a
	; hl = bottom row - 1
	ld de, SCREEN_WIDTH
	push hl
.find_bottom
	add hl, de
	dec c
	jr nz, .find_bottom
	; hl = last row; copy (hl - 20) -> hl, moving up
	ld a, [wDBGfxTmp + 2]
	dec a
	ld c, a
.shift_row
	push hl
	push bc
	ld d, h
	ld e, l
	ld bc, -SCREEN_WIDTH
	add hl, bc
	ld a, [wDBGfxTmp + 1]
	ld c, a
	ld b, 0
	call CopyBytes
	pop bc
	pop hl
	ld de, -SCREEN_WIDTH
	add hl, de
	dec c
	jr nz, .shift_row
	pop hl
.top
	pop hl
	push hl
	ld a, [wDBGfxTmp + 1]
	ld b, a
	ld c, 1
	ld a, [wDBGfxTmp]
	call DB_FillRect
	ld a, 1
	ldh [hBGMapMode], a
	ld c, 2
	call DelayFrames
	pop hl
	ld a, [wDBGfxTmp + 3]
	dec a
	ld [wDBGfxTmp + 3], a
	jr nz, .step
	ld a, [wDBGfxPos]
	ld b, 0
	call DB_SetShown
	ld a, [wDBGfxPos]
	call DB_ClearHUD
	jp DB_CommitScreen

; ---------------------------------------------------------------------------
; Compact HUDs

DB_AfterBagItemHUDs::
; A bag item may have healed either player battler: redraw every HUD.
	ld a, [wDBScreenActive]
	and a
	ret z
DB_GfxDrawAllHUDs::
	call DB_StoreLoaded
	xor a
.loop
	ld [wDBGfxPos], a
	call DB_DrawHUDInternal
	ld a, [wDBGfxPos]
	inc a
	cp NUM_DB_POSITIONS
	jr c, .loop
	jp DB_CommitScreen

DB_GfxDrawHUD::
; a = position
	push af
	call DB_StoreLoaded
	pop af
	call DB_DrawHUDInternal
	jp DB_CommitScreen

DB_GfxDrawPlayerAreaHUD::
; DrawPlayerHUD hook: redraw the HUD of whoever is in the player area.
	xor a
	jr DB_GfxDrawAreaHUD
DB_GfxDrawEnemyAreaHUD::
	ld a, 1
DB_GfxDrawAreaHUD:
	ld b, a
	ld a, [wDBScreenActive]
	and a
	ret z
	ld a, b
	call DB_AreaPosition
	cp DB_NO_POSITION
	ret z
	push af
	call DB_StoreLoaded
	pop af
	call DB_DrawHUDInternal
	jp DB_SaveRow12

DB_ClearHUD:
; a = position
	push af
	call DB_HUDCoord
	pop af
	push hl
	ld c, DBL_HUDW
	call DB_Layout
	ld b, a
	ld c, 3
	pop hl
	push hl
	push bc
	ld a, " "
	call DB_FillRect
	pop bc
	pop hl
	call DB_AttrOf
	ld a, PAL_BATTLE_BG_TEXT
	jp DB_FillRect

DB_IsShown:
; a = position -> nz if its pic and HUD are on screen
	push hl
	ld hl, wDBShown
	call DB_ReadVar
	pop hl
	and a
	ret

DB_SetShown:
; a = position, b = 0/1
	push hl
	ld hl, wDBShown
	call DB_WriteVar
	pop hl
	ret

DB_DrawHUDInternal:
; a = position: draw its compact HUD from its block (no screen commit).
; The HUD is cleared and rebuilt in the maps over a few frames (its text
; tiles are uploaded at VBlank); keep the BG map transfer off meanwhile so
; the screen never shows it half drawn or blank (a blink after every HP
; change).
	ld [wDBGfxTmp], a
	ldh a, [hBGMapMode]
	push af
	xor a
	ldh [hBGMapMode], a
	ld a, [wDBGfxTmp]
	call .draw
	pop af
	ldh [hBGMapMode], a
	ret

.draw
	call DB_ClearHUD
	ld a, [wDBGfxTmp]
	call DB_IsActive
	ret z
	ld a, [wDBGfxTmp]
	call DB_IsShown
	ret z
	; HP for the bar: the block's current HP
	ld a, [wDBGfxTmp]
	ld c, DBB_MON + DB_MON_HP
	call DB_ReadBlockByte
	ld [wDBGfxTmp + 1], a
	ld a, [wDBGfxTmp]
	ld c, DBB_MON + DB_MON_HP + 1
	call DB_ReadBlockByte
	ld [wDBGfxTmp + 2], a
	ld a, [wDBGfxTmp]
	call DB_DrawHUDText
	ld a, [wDBGfxTmp]
	jp DB_DrawHUDBars

DB_DrawHUDBars:
; a = position, [wDBGfxTmp + 1/2] = HP to show (big endian)
	ld [wDBGfxPos], a
	call DB_HUDCoord
	ld bc, SCREEN_WIDTH
	add hl, bc
	ld a, [wDBGfxPos]
	and 1
	jr nz, .enemy
	; player: HP bar on the second row, 5 tiles (40 px)
	push hl
	ld b, 40
	call DB_HPPixels ; e = pixels, d = colour
	pop hl
	ld a, d
	push af
	ld d, 5
	call .bar
	pop af
	; exact HP on the third row, in the regular font
	ld a, [wDBGfxPos]
	call DB_HUDCoord
	ld bc, 2 * SCREEN_WIDTH
	add hl, bc
	jp DB_DrawHPNumbers
.enemy
	; enemy: HP bar on the third row, 3 tiles (24 px)
	add hl, bc
	push hl
	ld b, 24
	call DB_HPPixels
	pop hl
	ld a, d
	ld d, 3
.bar
; hl = row start, d = bar tiles, e = pixels, a = colour (0 green, 1 yellow, 2 red)
	push af
	push hl
	ld b, 0 ; end cap $6b
	ld c, e
	call DrawBattleHPBar
	pop hl
	pop af
	; label: EXP palette
	push hl
	call DB_AttrOf
	ld [hl], PAL_BATTLE_BG_EXP
	inc hl
	ld [hl], PAL_BATTLE_BG_EXP
	inc hl
	ld b, d
	inc b ; fills + end cap
	ld c, DB_PAL_HP_GREEN_RED
	cp 1
	jr c, .attr
	ld c, DB_PAL_HP_YELLOW
	jr z, .attr
	; red: fills come from the bank 1 recoloured set
	ld c, DB_PAL_HP_GREEN_RED | VRAM_BANK_1
.attr
	ld [hl], c
	inc hl
	dec b
	jr nz, .attr
	; the end cap is a bank 0 tile in every colour
	dec hl
	ld a, c
	and ~VRAM_BANK_1
	ld [hl], a
	pop hl
	ld a, c
	bit OAM_TILE_BANK, a
	ret z
	; red: switch the fill tile ids to the bank 1 set
	inc hl
	inc hl
	ld b, d
.red
	ld a, [hl]
	sub $62
	add DB_TILE_RED_FILL
	ld [hli], a
	dec b
	jr nz, .red
	ret

DB_HPPixels:
; b = bar length in px, [wDBGfxPos] = position, [wDBGfxTmp + 1/2] = HP.
; Returns e = filled pixels, d = colour (0 green, 1 yellow, 2 red).
	push bc
	ld a, [wDBGfxPos]
	ld c, DBB_MON + DB_MON_MAXHP
	call DB_ReadBlockByte
	ld d, a
	ld a, [wDBGfxPos]
	ld c, DBB_MON + DB_MON_MAXHP + 1
	call DB_ReadBlockByte
	ld e, a ; de = max HP
	pop bc
	push bc
	; colour from the 48 px scale: >= 24 green, >= 10 yellow, else red
	ld b, 48
	call .scale
	ld a, e
	ld d, 0
	cp 24
	jr nc, .colour_done
	inc d
	cp 10
	jr nc, .colour_done
	inc d
.colour_done
	pop bc
	push de
	call .scale_from_block
	pop bc ; b = colour
	ld d, b
	ret

.scale_from_block
	push bc
	ld a, [wDBGfxPos]
	ld c, DBB_MON + DB_MON_MAXHP
	call DB_ReadBlockByte
	ld d, a
	ld a, [wDBGfxPos]
	ld c, DBB_MON + DB_MON_MAXHP + 1
	call DB_ReadBlockByte
	ld e, a
	pop bc
.scale
; de = max HP, b = px -> e = HP * px / max (at least 1 while HP > 0)
	ld a, [wDBGfxTmp + 1]
	ld h, a
	ld a, [wDBGfxTmp + 2]
	ld l, a
	or h
	jr z, .zero
	ld a, d
	or e
	jr z, .zero
	xor a
	ldh [hMultiplicand], a
	ld a, h
	ldh [hMultiplicand + 1], a
	ld a, l
	ldh [hMultiplicand + 2], a
	ld a, b
	ldh [hMultiplier], a
	call Multiply
	; divide by max HP (scale both down while it doesn't fit a byte)
	ld b, 4
.fit
	ld a, d
	and a
	jr z, .divide
	srl d
	rr e
	ldh a, [hProduct + 1]
	srl a
	ldh [hProduct + 1], a
	ldh a, [hProduct + 2]
	rra
	ldh [hProduct + 2], a
	ldh a, [hProduct + 3]
	rra
	ldh [hProduct + 3], a
	jr .fit
.divide
	ld a, e
	and a
	jr nz, .divisor_ok
	inc e
.divisor_ok
	ldh [hDivisor], a
	ld a, e
	ldh [hDivisor], a
	ld b, 4
	call Divide
	ldh a, [hQuotient + 3]
	and a
	jr nz, .got
	inc a ; alive: at least one pixel
.got
	ld e, a
	ret
.zero
	ld e, 0
	ret

DB_DrawHPNumbers:
; hl = player HUD third row: "HP/MAX" like the singles HUD (7 tiles)
	inc hl
	push hl
	ld a, [wDBGfxPos]
	ld c, DBB_MON + DB_MON_MAXHP
	call DB_ReadBlockByte
	ld [wDBMaxHPTmp], a
	ld a, [wDBGfxPos]
	ld c, DBB_MON + DB_MON_MAXHP + 1
	call DB_ReadBlockByte
	ld [wDBMaxHPTmp + 1], a
	pop hl
	push hl
	ld de, wDBGfxTmp + 1
	lb bc, 2, 3
	call PrintNum
	pop hl
	ld de, 3
	add hl, de
	ld [hl], "/"
	inc hl
	ld de, wDBMaxHPTmp
	lb bc, 2, 3
	jp PrintNum

DB_DrawHUDText:
; a = position: name, gender, level/status and (player) HP numbers.
	ld [wDBGfxPos], a
	; name -> narrow tiles
	ld c, DBB_NICK
	ld de, wDBString
	ld b, MON_NAME_LENGTH
	call DB_CopyBlockBytes
	ld hl, wDBTextBuf
	ld de, wDBString
	ld c, 5
	call DB_RenderNarrow
	; The HUD follows the same disguise as the picture and its palette.
	ld a, [wDBGfxPos]
	call DB_GetAppearance
	ld [wCurSpecies], a
	ld a, [wDBAppearanceFlags]
	ld [wDBGfxTmp + 3], a
	call GetBaseData
	ld a, [wDBGfxPos]
	and 1
	jp nz, .enemy

	; player: level/status narrow (2 tiles), HP numbers narrow (4 tiles)
	call DB_LevelOrStatusString
	ld hl, wDBTextBuf + 5 tiles
	ld de, wDBString
	ld c, 2
	call DB_RenderNarrow
	ld c, 7
	call DB_UploadText
	; tilemap: name row
	ld a, [wDBGfxPos]
	call DB_HUDCoord
	ld a, [wDBGfxPos]
	push hl
	ld c, DBL_TEXT
	call DB_Layout
	pop hl
	ld b, 5
	call .tiles
	push af
	call .gender
	pop af
	inc hl
	ld b, 2
	jp .tiles

.enemy
	ld c, 5
	call DB_UploadText
	ld a, [wDBGfxPos]
	call DB_HUDCoord
	ld a, [wDBGfxPos]
	push hl
	ld c, DBL_TEXT
	call DB_Layout
	pop hl
	ld b, 5
	call .tiles
	call .gender
	; level or status on the second row (singles glyphs)
	ld a, [wDBGfxPos]
	call DB_HUDCoord
	ld de, SCREEN_WIDTH
	add hl, de
	ld a, [wDBGfxTmp + 3]
	bit MON_SHINY_FLAG_F, a
	jr z, .not_shiny
	ld [hl], $70 ; shiny star
	push hl
	call DB_AttrOf
	ld [hl], PAL_BATTLE_BG_EXP
	pop hl
.not_shiny
	inc hl
	inc hl
	push hl
	ld a, [wDBGfxPos]
	ld c, DBB_MON + DB_MON_STATUS
	call DB_ReadBlockByte
	ld [wDBStatusBuf], a
	ld a, [wDBGfxPos]
	ld c, DBB_MON + DB_MON_STATUS + 1
	call DB_ReadBlockByte
	ld [wDBStatusBuf + 1], a
	pop hl
	push hl
	ld de, wDBStatusBuf
	predef PlaceNonFaintStatus
	pop hl
	ret nz ; a status was printed
	; level: "<LV>" and two digits, or three digits at 100 (like PrintLevel)
	ld a, [wDBGfxPos]
	ld c, DBB_MON + DB_MON_LEVEL
	call DB_ReadBlockByte
	ld [wTempMonLevel], a
	ld de, wTempMonLevel
	cp 100
	jr nc, .level_100
	ld [hl], "<LV>"
	inc hl
	lb bc, PRINTNUM_RIGHTALIGN | 1, 2 ; (this flag left-aligns, like PrintLevel)
	jp PrintNum
.level_100
	lb bc, 1, 3
	jp PrintNum

.tiles
; place b consecutive bank 1 tile ids from a at hl (attrs: text, bank 1)
	push af
	ld [hl], a
	push hl
	call DB_AttrOf
	ld [hl], PAL_BATTLE_BG_TEXT | VRAM_BANK_1
	pop hl
	inc hl
	pop af
	inc a
	dec b
	jr nz, .tiles
	ret

.gender
; hl = cell after the name (kept): blue ♂, red ♀, as the PC shows them
	ld a, [wBaseGender]
	cp GENDER_UNKNOWN
	lb bc, " ", PAL_BATTLE_BG_TEXT
	jr z, .put_gender
	ld a, [wDBGfxTmp + 3]
	and MON_MALE_FLAG
	lb bc, DB_TILE_MALE, PAL_BATTLE_BG_EXP | VRAM_BANK_1
	jr nz, .put_gender
	lb bc, DB_TILE_FEMALE, DB_PAL_HP_GREEN_RED | VRAM_BANK_1
.put_gender
	ld [hl], b
	push hl
	call DB_AttrOf
	ld [hl], c
	pop hl
	ret

DB_LoadGenderTiles:
; The font's ♂ and ♀ as bank 1 tiles DB_TILE_MALE/DB_TILE_FEMALE: ♂ in
; colour 2 (blue in the EXP palette), ♀ in colour 1 (red in the HP bar
; palette). Loaded with the other HUD tiles (DB_LoadHUDTiles: the screen
; setup, and the full redraw after the party menu or the bag).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBTextBuf)
	ldh [rSVBK], a
	call DB_BuildGenderTiles
	ld a, 1
	ldh [rVBK], a
	ld de, wDBTextBuf
	ld hl, vTiles4 tile (DB_TILE_MALE - $80)
	lb bc, BANK(@), 2
	call Get2bpp
	xor a
	ldh [rVBK], a
	pop af
	ldh [rSVBK], a
	ret

DB_BuildGenderTiles:
; the two tiles -> wDBTextBuf (rSVBK = BANK(wDBTextBuf))
	ld hl, Font + ("♂" - $80) * LEN_1BPP_TILE
	ld de, wDBTextBuf + 4 tiles
	ld bc, LEN_1BPP_TILE
	ld a, BANK(Font)
	call FarCopyBytes
	ld hl, Font + ("♀" - $80) * LEN_1BPP_TILE
	ld de, wDBTextBuf + 4 tiles + LEN_1BPP_TILE
	ld bc, LEN_1BPP_TILE
	ld a, BANK(Font)
	call FarCopyBytes
	ld hl, wDBTextBuf + 4 tiles
	ld de, wDBTextBuf
	ld c, LEN_1BPP_TILE
.male
	xor a
	ld [de], a ; low plane
	inc de
	ld a, [hli]
	ld [de], a ; high plane: colour 2
	inc de
	dec c
	jr nz, .male
	ld c, LEN_1BPP_TILE
.female
	ld a, [hli]
	ld [de], a ; low plane: colour 1
	inc de
	xor a
	ld [de], a
	inc de
	dec c
	jr nz, .female
	ret

DB_GetAppearance:
; a = position -> a = displayed species, hl = wDBAppearanceDVs: a WRAM0
; copy of the party struct's DVs, with its shiny/gender flags in
; wDBAppearanceFlags (GetShinyGenderFlags and GetMonPicFemaleFormFromDVs
; recognise the copy). The party structs are in WRAMX bank 1, but HUD and
; palette redraws run with other banks selected (a banner dismissal uses
; bank 2), where a party pointer read unrelated RAM: random gender symbols
; and shiny palettes. Use the actual side, including when the partner is
; loaded in a mirrored working area.
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPartyMon1)
	ldh [rSVBK], a
	ld a, b
	call .from_party
	push af
	ld a, [hli]
	ld [wDBAppearanceDVs], a
	ld a, [hl]
	ld [wDBAppearanceDVs + 1], a
	ld bc, MON_SHINY_GENDER_OFFSET_FROM_DVS - 1
	add hl, bc
	ld a, [hl]
	ld [wDBAppearanceFlags], a
	pop bc ; b = species
	pop af
	ldh [rSVBK], a
	ld a, b
	ld hl, wDBAppearanceDVs
	ret

.from_party
; a = position -> a = species, hl = its party DVs (WRAMX bank 1)
	ld b, a
	ld c, DBB_ILLUSION_SLOT
	call DB_ReadBlockByte
	and a
	jr nz, .illusion
	ld a, b
	ld c, DBB_PARTY_INDEX
	call DB_ReadBlockByte
	push bc
	call .party
	pop bc
	ld a, b
	ld c, DBB_BLADE_FORM
	call DB_ReadBlockByte
	and a
	jr nz, .blade
	ld a, b
	ld c, DBB_MON + DB_MON_SPECIES
	call DB_ReadBlockByte
	jr .dvs
.blade
	push hl
	ld hl, AEGISLASH_BLADE
	call GetPokemonIDFromIndex
	pop hl
	jr .dvs
.illusion
	dec a
	call .party
	ld a, [hl]
.dvs
	ld bc, MON_DVS
	add hl, bc
	ret
.party
	ld hl, wPartyMon1Species
	bit 0, b
	jp z, GetPartyLocation
	ld hl, wOTPartyMon1Species
	jp GetPartyLocation

DB_CopyBlockBytes:
; [wDBGfxPos] = position, c = block offset, b = count, de = destination (bank 5)
.loop
	ld a, [wDBGfxPos]
	call DB_ReadBlockByte
	push bc
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBString)
	ldh [rSVBK], a
	ld a, b
	ld [de], a
	pop af
	ldh [rSVBK], a
	pop bc
	inc de
	inc c
	dec b
	jr nz, .loop
	ret

DB_WriteString:
; a = character for wDBString + [wDBGfxTmp], index advances
	push hl
	push bc
	ld b, a
	ld a, [wDBGfxTmp]
	ld c, a
	inc a
	ld [wDBGfxTmp], a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBString)
	ldh [rSVBK], a
	ld hl, wDBString
	ld a, b
	ld b, 0
	add hl, bc
	ld [hl], a
	pop af
	ldh [rSVBK], a
	pop bc
	pop hl
	ret

DB_LevelOrStatusString:
; wDBString = "<LV>NN" / "100" or the status abbreviation (4 glyphs).
	ld a, [wDBGfxTmp]
	push af
	xor a
	ld [wDBGfxTmp], a
	ld a, [wDBGfxPos]
	ld c, DBB_MON + DB_MON_STATUS
	call DB_ReadBlockByte
	ld hl, .status_names
	and SLP
	jr nz, .status_slp
	ld a, [wDBGfxPos]
	ld c, DBB_MON + DB_MON_STATUS
	call DB_ReadBlockByte
	ld hl, .status_names + 3
	bit PSN, a
	jr nz, .status
	ld hl, .status_names + 6
	bit BRN, a
	jr nz, .status
	ld hl, .status_names + 9
	bit FRZ, a
	jr nz, .status
	ld hl, .status_names + 12
	bit PAR, a
	jr nz, .status
	; level
	ld a, [wDBGfxPos]
	ld c, DBB_MON + DB_MON_LEVEL
	call DB_ReadBlockByte
	cp 100
	jr c, .two_digits
	ld a, "1"
	call DB_WriteString
	ld a, "0"
	call DB_WriteString
	ld a, "0"
	call DB_WriteString
	jr .end
.two_digits
	push af
	ld a, "<LV>"
	call DB_WriteString
	pop af
	call DB_WriteDecimal
	jr .end
.status_slp
	ld hl, .status_names
.status
	ld a, [hli]
	call DB_WriteString
	ld a, [hli]
	call DB_WriteString
	ld a, [hl]
	call DB_WriteString
.end
	ld a, "@"
	call DB_WriteString
	pop af
	ld [wDBGfxTmp], a
	ret

.status_names
	db "SLP", "PSN", "BRN", "FRZ", "PAR"

DB_WriteDecimal:
; a = 0-255: its digits (no leading zeros) via DB_WriteString
	ld c, 0
	cp 100
	jr c, .tens
.hundreds
	sub 100
	inc c
	cp 100
	jr nc, .hundreds
	push af
	ld a, c
	add "0"
	call DB_WriteString
	pop af
	ld c, 0
	jr .tens_force
.tens
	cp 10
	jr c, .ones
.tens_force
	ld c, 0
.tens_loop
	cp 10
	jr c, .tens_done
	sub 10
	inc c
	jr .tens_loop
.tens_done
	push af
	ld a, c
	add "0"
	call DB_WriteString
	pop af
.ones
	add "0"
	jp DB_WriteString

DB_WriteDecimal16:
; hl = 0-999: digits via DB_WriteString
	ld a, h
	and a
	jr nz, .big
	ld a, l
	jp DB_WriteDecimal
.big
	; hundreds
	ld c, 0
.h
	ld a, l
	sub 100
	ld l, a
	ld a, h
	sbc 0
	ld h, a
	inc c
	ld a, h
	and a
	jr nz, .h
	ld a, l
	cp 100
	jr nc, .h
	ld a, c
	add "0"
	push hl
	call DB_WriteString
	pop hl
	ld a, l
	ld c, 0
.t
	cp 10
	jr c, .tdone
	sub 10
	inc c
	jr .t
.tdone
	push af
	ld a, c
	add "0"
	call DB_WriteString
	pop af
	add "0"
	jp DB_WriteString

DB_RenderNarrow:
; Render the string at de (bank 5, "@" ends it) into c tiles at hl (bank 5),
; two 4-pixel glyphs per tile. (The font and renderer live in their own
; bank: engine/battle/double_battle_font.asm.)
	ld a, l
	ld [wDBRenderDest], a
	ld a, h
	ld [wDBRenderDest + 1], a
	farcall DB_RenderNarrowFar
	ret

DB_UploadText:
; c = tiles: wDBTextBuf -> this HUD's narrow tiles in VRAM bank 1
	ld a, [wDBGfxPos]
	push bc
	ld c, DBL_TEXT
	call DB_Layout
	pop bc
	sub $80
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, vTiles4
	add hl, de
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBTextBuf)
	ldh [rSVBK], a
	ld a, 1
	ldh [rVBK], a
	ld de, wDBTextBuf
	ld b, BANK(@)
	call Get2bpp
	xor a
	ldh [rVBK], a
	pop af
	ldh [rSVBK], a
	ret

; ---------------------------------------------------------------------------
; HP bar animation (_AnimateHPBar hook): wWhichHPBar = 0 enemy area, 1 player

DB_AnimateHPBar::
	ld a, [wWhichHPBar]
	xor 1 ; 1 -> player area 0
	call DB_AreaPosition
	cp DB_NO_POSITION
	ret z
	ld [wDBGfxPos], a
	call DB_StoreLoaded ; max HP etc. into the block
	; wCurHPAnim* are little endian
	ld a, [wCurHPAnimOldHP]
	ld e, a
	ld a, [wCurHPAnimOldHP + 1]
	ld d, a
	ld a, [wCurHPAnimNewHP]
	ld c, a
	ld a, [wCurHPAnimNewHP + 1]
	ld b, a
	; step = max(1, |new - old| / 16)
	ld a, c
	sub e
	ld l, a
	ld a, b
	sbc d
	ld h, a
	jr nc, .positive
	ld a, l
	cpl
	ld l, a
	ld a, h
	cpl
	ld h, a
	inc hl
.positive
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	srl h
	rr l
	ld a, l
	or h
	jr nz, .got_step
	inc l
.got_step
	ld a, l
	ld [wDBGfxTmp + 3], a ; step (low byte is enough: max HP < 1024)
.loop
	; de = shown HP, bc = target
	ld a, d
	cp b
	jr nz, .move
	ld a, e
	cp c
	jr z, .final
.move
	push bc
	; toward the target by the step, without overshooting
	ld a, d
	cp b
	jr c, .up
	jr nz, .down
	ld a, e
	cp c
	jr c, .up
.down
	ld a, [wDBGfxTmp + 3]
	ld l, a
	ld a, e
	sub l
	ld e, a
	ld a, d
	sbc 0
	ld d, a
	jr c, .clamp
	; below the target?
	ld a, d
	cp b
	jr c, .clamp
	jr nz, .draw
	ld a, e
	cp c
	jr c, .clamp
	jr .draw
.up
	ld a, [wDBGfxTmp + 3]
	add e
	ld e, a
	ld a, d
	adc 0
	ld d, a
	ld a, b
	cp d
	jr c, .clamp
	jr nz, .draw
	ld a, c
	cp e
	jr nc, .draw
.clamp
	ld d, b
	ld e, c
.draw
	pop bc
	push bc
	push de
	call .show ; (waits for the frame)
	pop de
	pop bc
	jr .loop
.final
	call .show
	ld a, [wDBGfxPos]
	call DB_DrawHUDInternal
	jp DB_CommitScreen
.show
; de = HP to draw. The bar's tiles and their VRAM bank (a red fill is in
; bank 1) must reach the screen together, so commit both maps at once.
	ld a, d
	ld [wDBGfxTmp + 1], a
	ld a, e
	ld [wDBGfxTmp + 2], a
.bars
	ld a, [wDBGfxPos]
	call DB_DrawHUDBars
	xor a
	ldh [hBGMapMode], a
	jp DB_CommitScreen

; ---------------------------------------------------------------------------
; Palettes (LoadDefaultBattlePalette hook): carry = handled here

DB_DefaultBattlePaletteKind::
; c = palette slot. Carry if doubles owns it: c = 0 back pic / 1 front pic
; (b = species, hl = party DVs) / 2 green-red HP / 3 yellow HP.
; On a miss, preserve c for LoadDefaultBattlePalette's normal dispatch.
	ld a, c
	ld b, DB_PLAYER_LEFT
	ld c, 0
	cp PAL_BATTLE_BG_PLAYER
	jr z, .mon
	ld b, DB_PLAYER_RIGHT
	cp DB_PAL_PIC_PR
	jr z, .mon
	ld c, 1
	ld b, DB_ENEMY_LEFT
	cp PAL_BATTLE_BG_ENEMY
	jr z, .mon
	ld b, DB_ENEMY_RIGHT
	cp DB_PAL_PIC_ER
	jr z, .mon
	ld c, 2
	cp DB_PAL_HP_GREEN_RED
	jr z, .yes
	ld c, 3
	cp DB_PAL_HP_YELLOW
	jr z, .yes
	; the sides' object palettes (head/feet sprites, user-coloured effects):
	; the colours of whoever is in that area
	ld c, a
	cp 8 + PAL_BATTLE_OB_PLAYER
	jr z, .player_area
	cp 8 + PAL_BATTLE_OB_ENEMY
	jr z, .enemy_area
	and a
	ret
.yes
	scf
	ret
.player_area
	ld a, [wDBLoadedPlayer]
	jr .area_mon
.enemy_area
	ld a, [wDBLoadedEnemy]
.area_mon
	cp DB_NO_POSITION
	ret z ; (nc: the singles default)
	ld b, a
	and 1 ; foes have front pics
	ld c, a
.mon
	push bc
	call DB_StoreLoaded
	pop bc
	ld a, b
	push bc
	call DB_GetAppearance
	pop bc
	ld b, a
	scf
	ret

; ---------------------------------------------------------------------------
; Selection and target indicators: an OAM arrow over a pic

DB_GfxShowSelecting::
; "What will <MON> do?" in the dialogue box, in the regular battle font like
; every other battle message, plus the arrow over the Pokemon choosing. The
; battle menu then opens over the right of the box as in singles. (Beside
; the menu there are only seven columns, too few for a ten-letter name at
; full size, so the prompt is printed in the whole box first.)
	farcall EmptyBattleTextbox
	call DB_CommitScreen
	call DB_StoreLoaded
	ld a, [wDBSelecting]
	call DB_ShowArrow
	ld a, [wDBSelecting]
	ld [wDBGfxPos], a
	ld c, DBB_NICK
	ld de, wDBString
	ld b, MON_NAME_LENGTH
	call DB_CopyBlockBytes
	call DB_NameToStringBuffer1
	ld hl, DBText_WhatWill
	call BattleTextbox
	ld c, 24
	jp DelayFrames

DB_RearmPrompt::
; BattleMenu entry (also coming back from the party menu, the bag, a refusal
; message...): put the arrow back over the Pokemon choosing.
	ld a, [wDBScreenActive]
	and a
	ret z
	ld a, [wDBSelecting]
	jp DB_ShowArrow

DB_PromptRefresh::
; Party menu / bag closing (screen still blank): those menus reused the pic
; slots. The singles code has just reloaded the two Pokemon in the areas;
; reload the others' pics and the coloured gender symbols.
	ld a, [wDBScreenActive]
	and a
	ret z
	call DB_LoadGenderTiles
	jr DB_ReloadOtherPics

DB_ReloadOtherPics::
; Reload the pic of every shown battler that isn't in a working area (the
; singles code reloads those two). For returns from full-screen menus.
	ld a, [wDBScreenActive]
	and a
	ret z
	xor a
.pics
	ld [wDBGfxPos], a
	call DB_IsShown
	jr z, .next
	ld a, [wDBLoadedPlayer]
	ld b, a
	ld a, [wDBGfxPos]
	cp b
	jr z, .next
	ld a, [wDBLoadedEnemy]
	ld b, a
	ld a, [wDBGfxPos]
	cp b
	jr z, .next
	call DB_GfxLoadPicSafe
.next
	ld a, [wDBGfxPos]
	inc a
	cp NUM_DB_POSITIONS
	jr c, .pics
	ret

DB_GfxHideSelecting::
; This Pokemon has chosen: the arrow goes.
	jp DB_HideArrow

DB_ShowArrow:
; a = position: arrow just outside its pic, pointing at it
	ld [wDBGfxTmp], a
	ld c, DBL_PICX
	call DB_Layout
	ld b, a
	ld a, [wDBGfxTmp]
	ld c, DBL_PICW
	call DB_Layout
	; x = (picx + w/2) * 8 + 8 - 4
	srl a
	add b
	add a
	add a
	add a
	add 8 - 4
	ld d, a
	ld a, [wDBGfxTmp]
	and 1
	jr nz, .below
	; player pic: at the top of its box (back pics leave that row
	; mostly empty), pointing down; above it are the foe HUDs
	ld a, [wDBGfxTmp]
	ld c, DBL_PICY
	call DB_Layout
	add a
	add a
	add a
	add 16 + 1
	ld e, a
	ld c, "▼"
	jr .place
.below
	; enemy pic: over its feet (row 6), pointing up; row 7 holds the
	; player HUDs
	ld e, 6 * 8 + 16 + 3
	ld c, "▲"
.place
	ld hl, wVirtualOAMSprite04 ; (the menu weather icon owns entries 0-3)
	ld [hl], e ; y
	inc hl
	ld [hl], d ; x
	inc hl
	ld [hl], c ; tile (font, vTiles1)
	inc hl
	ld [hl], PAL_BATTLE_OB_RED
	ret

DB_HideArrow:
	xor a
	ld [wVirtualOAMSprite04YCoord], a
	ret


DB_TargetSelectUI:
; a = choosing position -> a = target, carry = cancelled
	ld [wDBGfxPos], a
	call DB_DefaultTarget
	cp DB_NO_POSITION
	jr nz, .have
	ld a, [wDBGfxPos]
	xor 2
.have
	ld [wDBCursorPos], a
.redraw
	call .prompt
	ld a, [wDBCursorPos]
	call DB_ShowArrow
.input
	call JoyTextDelay
	call DelayFrame
	ldh a, [hJoyPressed]
	bit A_BUTTON_F, a
	jr nz, .confirm
	bit B_BUTTON_F, a
	jr nz, .cancel
	ld b, a
	and D_LEFT | D_RIGHT | D_UP | D_DOWN
	jr z, .input
	ld hl, .Forward
	ld a, b
	and D_RIGHT | D_DOWN
	jr nz, .got_dir
	ld hl, .Backward
.got_dir
	call .next_candidate
	call PlayClickSFX
	jr .redraw
.confirm
	call PlayClickSFX
	call DB_HideArrow
	ld a, [wDBCursorPos]
	and a
	ret
.cancel
	call DB_HideArrow
	scf
	ret

.Forward:
; clockwise around the screen: foe left -> foe right -> ally right -> ally left
	db DB_ENEMY_LEFT, DB_ENEMY_RIGHT, DB_PLAYER_LEFT, DB_PLAYER_RIGHT
.Backward:
	db DB_PLAYER_RIGHT, DB_PLAYER_LEFT, DB_ENEMY_RIGHT, DB_ENEMY_LEFT

.next_candidate
; hl = order table
	ld a, [wDBCursorPos]
	ld b, a
	ld c, 3
.try
	push hl
	ld a, l
	add b
	ld l, a
	adc h
	sub l
	ld h, a
	ld b, [hl]
	pop hl
	ld a, [wDBGfxPos]
	cp b
	jr z, .skip ; never the user itself
	ld a, [wDBTargetCat] ; target category
	cp TARGET_FOE_ONLY
	jr nz, .any
	ld a, [wDBGfxPos]
	xor b
	and 1
	jr z, .skip
.any
	ld a, b
	call DB_IsActive
	jr z, .skip
	ld a, b
	ld [wDBCursorPos], a
	ret
.skip
	dec c
	jr nz, .try
	ret

.prompt
	ld a, [wDBCursorPos]
	call DB_StoreLoaded
	ld c, DBB_NICK
	ld de, wDBString
	ld b, MON_NAME_LENGTH
	ld a, [wDBGfxPos]
	push af
	ld a, [wDBCursorPos]
	ld [wDBGfxPos], a
	call DB_CopyBlockBytes
	pop af
	ld [wDBGfxPos], a
	call DB_NameToStringBuffer1
	ld hl, DBText_Target
	jp BattleTextbox ; (this bank's text, not BattleText's)

DB_NameToStringBuffer1:
; wDBString (a nickname) -> wStringBuffer1
	ld hl, wDBString
	ld de, wStringBuffer1
	ld c, MON_NAME_LENGTH
.copy_name
	ld a, BANK(wDBString)
	ldh [rSVBK], a
	ld b, [hl]
	inc hl
	ld a, BANK(wStringBuffer1)
	ldh [rSVBK], a
	ld a, b
	ld [de], a
	inc de
	dec c
	jr nz, .copy_name
	ret

DBText_WhatWill:
	text "What will"
	line "@"
	text_ram wStringBuffer1
	text " do?"
	done

DBText_Target:
	text "Which target?"
	line "▶@"
	text_ram wStringBuffer1
	text_end

; ---------------------------------------------------------------------------
; Battle animation hooks: hide/show the pic and clear the HUD of a working area

DB_BGEffectArea::
; a = nz for the player area (BGEffect_CheckBattleTurn result) -> a = position
	and a
	ld a, 0
	jr nz, .got
	inc a
.got
	jp DB_AreaPosition

DB_HideAreaPic::
; a = area (0 player, 1 enemy)
	call DB_AreaPosition
	cp DB_NO_POSITION
	ret z
	jp DB_ClearPic

DB_ShowAreaPic::
	call DB_AreaPosition
	cp DB_NO_POSITION
	ret z
	jp DB_PlacePic

DB_ClearAreaHUD::
	call DB_AreaPosition
	cp DB_NO_POSITION
	ret z
	jp DB_ClearHUD


SECTION "Enemy Name Width", ROMX

PlaceEnemyClassAndName::
; <ENEMY> for trainers: place "<class> <name>" at bc, or only the trainer name
; when the two don't fit on one text box line (duo classes such as SCHOOL KIDS
; have long class names and two-person names). Returns bc = end of the text.
	push bc
	callfar Battle_GetTrainerName
	call .TooWide
	pop hl
	jr c, .name
	ld de, wOTClassName
	call PlaceString
	ld h, b
	ld l, c
	ld de, String_Space
	call PlaceString
	ld h, b
	ld l, c
.name
	ld de, wStringBuffer1
	jp PlaceString

.TooWide:
; carry if "<wOTClassName> <wStringBuffer1>" is wider than TEXTBOX_INNERW
	ld hl, wOTClassName
	call .Width
	ld b, a
	ld hl, wStringBuffer1
	call .Width
	add b
	inc a ; the space between them
	cp TEXTBOX_INNERW + 1
	ccf
	ret

.Width:
; a = tiles printed for the "@"-terminated string at hl
	ld c, 0
.loop
	ld a, [hli]
	cp "@"
	jr z, .done
	inc c
	cp "#" ; prints "POKé", four tiles
	jr nz, .loop
	inc c
	inc c
	inc c
	jr .loop
.done
	ld a, c
	ret
