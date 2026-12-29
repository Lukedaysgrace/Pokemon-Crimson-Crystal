; Tag battles: two trainers, side by side. See docs/double-battles.md section 9.
; Their pics use the two foes' Pokemon slots until the Pokemon come out: the
; first trainer VRAM bank 0 (vTiles2, palette 1), the partner bank 1 ($cf,
; palette 5).

SECTION "Double Battle Trainer Pair", ROMX

DEF PAIR_TILE_B  EQU $cf
DEF PAIR_ATTR_A  EQU PAL_BATTLE_BG_ENEMY
DEF PAIR_ATTR_B  EQU 5 | VRAM_BANK_1
DEF PAIR_COL     EQU 6
DEF PAIR_WIDTH   EQU 14

DEF wDBPairHeader EQUS "wStringBuffer2" ; FindMapTagPartner scratch: a `trainer` header

PairIsTag:
	ld a, [wDoubleBattle]
	and a
	ret z
	ld hl, wDBTagSplit
	ld a, BANK(wDBTagSplit)
	call GetFarWRAMByte
	and a
	ret

DB_PairSetup::
; From InitEnemyTrainer. nz = a pair: both pics are loaded and placed.
	call PairIsTag
	ret z
	ld a, 3
	ld [wDBTrainerPair], a
	call PairLoadPics
	call PairPlacePics
	ld a, 1
	and a
	ret

PairLoadPics:
; [wTrainerClass] = the first trainer's class
	ld a, [wTrainerClass]
	push af
	ld de, vTiles2
	farcall GetTrainerPic
	ld hl, wDBTagTrainerClass
	ld a, BANK(wDBTagTrainerClass)
	call GetFarWRAMByte
	ld [wTrainerClass], a
	ld a, 1
	ldh [rVBK], a
	ld de, vTiles4 tile (PAIR_TILE_B - $80)
	farcall GetTrainerPic
	xor a
	ldh [rVBK], a
	pop af
	ld [wTrainerClass], a
	ret

PairPlacePics:
	xor a
	ldh [hGraphicStartTile], a
	hlcoord PAIR_COL, 0
	lb bc, 7, 7
	predef PlaceGraphic
	ld a, PAIR_TILE_B
	ldh [hGraphicStartTile], a
	hlcoord PAIR_COL + 7, 0
	lb bc, 7, 7
	predef PlaceGraphic
	xor a
	ldh [hGraphicStartTile], a
	ret

DB_PairBeforeSlide::
; The player stands at the far left, clear of the first pic. The first pic's
; first two columns would wrap around to the screen's right edge; they are put
; back once they are off screen (DB_PairSlideColumns).
	ld a, [wDBTrainerPair]
	and a
	ret z
	hlcoord 0, 5
	lb bc, 7, 10
	call ClearBox
	call PairPlacePics
	hlcoord PAIR_COL, 0
	lb bc, 7, 2
	call ClearBox
	ld a, $31
	ldh [hGraphicStartTile], a
	hlcoord 0, 6
	lb bc, 6, 6
	predef PlaceGraphic
	; his top two rows scroll with the foes' half: sprites draw them instead
	hlcoord 0, 6
	lb bc, 2, 6
	call ClearBox
	xor a
	ldh [hGraphicStartTile], a
	ret

DB_PairColumnsBack::
	hlcoord PAIR_COL, 0
	ld a, 0
	ld de, SCREEN_WIDTH
	ld c, 7
.row
	push af
	ld [hli], a
	add 7
	ld [hld], a
	add hl, de
	pop af
	inc a
	dec c
	jr nz, .row
	ret

DB_PairAttrs::
	ld a, [wDBTrainerPair]
	bit 1, a
	ret z
	hlcoord PAIR_COL, 0, wAttrMap
	ld a, PAIR_ATTR_A
	call PairFill7x7
	hlcoord PAIR_COL + 7, 0, wAttrMap
	ld a, PAIR_ATTR_B
PairFill7x7:
	ld de, SCREEN_WIDTH - 7
	ld b, 7
.row
	ld c, 7
.col
	ld [hli], a
	dec c
	jr nz, .col
	add hl, de
	dec b
	jr nz, .row
	ret

DB_PairSlideOut::
; Both trainers leave to the right together.
	ld a, 1
	ld [wDBTrainerPair], a
	xor a
	ldh [hBGMapMode], a
	ld b, PAIR_WIDTH
.step
	push bc
	hlcoord SCREEN_WIDTH - 1, 0
	ld c, ' '
	call .shift
	hlcoord SCREEN_WIDTH - 1, 0, wAttrMap
	ld c, PAL_BATTLE_BG_TEXT
	call .shift
	farcall CommitTilemapAndAttrmap
	call DelayFrame
	pop bc
	dec b
	jr nz, .step
	xor a
	ld [wDBTrainerPair], a
	inc a
	ldh [hBGMapMode], a
	ret

.shift
; hl = the last column, c = what comes in on the left
	ld b, 7
.row
	push hl
	ld e, PAIR_WIDTH - 1
.cell
	dec hl
	ld a, [hli]
	ld [hld], a
	dec e
	jr nz, .cell
	ld [hl], c
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	dec b
	jr nz, .row
	ret

DB_PairSlideIn::
; Battle over: both trainers come back from the right. nz = done here.
	call PairIsTag
	ret z
	ld a, 1 ; palettes only until the pics are in place
	ld [wDBTrainerPair], a
	call PairLoadPics
	ld b, SCGB_BATTLE_COLORS
	call GetSGBLayout
	call SetPalettes
	xor a
	ldh [hBGMapMode], a
	farcall CommitTilemapAndAttrmap
	ld b, 0
.step
	push bc
	hlcoord PAIR_COL, 0
	call .shift
	hlcoord PAIR_COL, 0, wAttrMap
	call .shift
	pop bc
	push bc
	; the next column of the two pics, at the right edge
	ld a, b
	ld c, PAIR_ATTR_A
	ld d, 0
	cp 7
	jr c, .got_pic
	sub 7
	ld c, PAIR_ATTR_B
	ld d, PAIR_TILE_B
.got_pic
	ld e, a
	add a
	add a
	add a
	sub e ; * 7
	add d
	ld d, a
	ld e, c
	hlcoord SCREEN_WIDTH - 1, 0
	ld b, 7
.tiles
	ld [hl], d
	inc d
	push bc
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	dec b
	jr nz, .tiles
	hlcoord SCREEN_WIDTH - 1, 0, wAttrMap
	ld b, 7
.attrs
	ld [hl], e
	push bc
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	dec b
	jr nz, .attrs
	farcall CommitTilemapAndAttrmap
	call DelayFrame
	pop bc
	inc b
	ld a, b
	cp PAIR_WIDTH
	jr c, .step
	ld a, 3
	ld [wDBTrainerPair], a
	ld a, 1
	ldh [hBGMapMode], a
	and a
	ret

.shift
	ld b, 7
.row
	push hl
	ld e, PAIR_WIDTH - 1
.cell
	inc hl
	ld a, [hld]
	ld [hli], a
	dec e
	jr nz, .cell
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	dec b
	jr nz, .row
	ret

; ---------------------------------------------------------------------------
; Texts naming both: "BIKERS DWAYNE / and HARRIS / want to battle!"

DB_PairWantsText::
	call PairNames
	ld hl, .Two
	jr nc, .print
	ld hl, .Group
.print
	jp BattleTextbox

.Two
	text_ram wStringBuffer3
	text ""
	line "@"
	text_ram wStringBuffer4
	text ""
	cont "want to battle!"
	prompt

.Group
	text_ram wStringBuffer3
	text ""
	line "want to battle!"
	prompt

DB_PairDefeatedText::
; nz = a pair, text printed
	call PairIsTag
	ret z
	call PairNames
	ld hl, .Two
	jr nc, .print
	ld hl, .Group
.print
	call BattleTextbox
	ld a, 1
	and a
	ret

.Two
	text_ram wStringBuffer3
	text ""
	line "@"
	text_ram wStringBuffer4
	text ""
	cont "were defeated!"
	prompt

.Group
	text_ram wStringBuffer3
	text ""
	line "were defeated!"
	prompt

PairNames:
; wStringBuffer3 = first line, wStringBuffer4 = second. Carry: both share one
; class and name (Rocket grunts), so the first line covers the two of them.
	; class B -> wStringBuffer2, name A -> wStringBuffer1
	ld hl, wDBTagClassB
	ld de, wStringBuffer2
	ld c, TRAINER_CLASS_NAME_LENGTH
.class_b ; byte by byte: both are in switchable WRAM
	ld a, BANK(wDBTagClassB)
	call GetFarWRAMByte
	ld [de], a
	inc hl
	inc de
	dec c
	jr nz, .class_b
	callfar Battle_GetTrainerName
	ld hl, wStringBuffer4
	ld de, wOTClassName
	call .Append
	call .SameClass
	jr nz, .line1_name
	call .Plural
.line1_name
	call .SpaceAndName
	ld de, wStringBuffer4
	call .FitsLine
	jr c, .line1_ok
	ld hl, wStringBuffer4
	ld de, wStringBuffer1
	call .Append
.line1_ok
	ld hl, wStringBuffer3
	ld de, wStringBuffer4
	call .Append
	; name A -> wStringBuffer5 to compare; name B -> wStringBuffer1
	ld hl, wStringBuffer5
	ld de, wStringBuffer1
	call .Append
	ld hl, wDBTagTrainerID
	ld a, BANK(wDBTagTrainerID)
	call GetFarWRAMByte
	ld b, a
	ld hl, wDBTagTrainerClass
	ld a, BANK(wDBTagTrainerClass)
	call GetFarWRAMByte
	ld c, a
	callfar GetTrainerName
	call .SameClass
	jr nz, .line2_class
	ld hl, wStringBuffer1
	ld de, wStringBuffer5
	call .Same
	jr z, .group
	jr .line2_name
.line2_class
	ld hl, wStringBuffer4
	ld de, .And
	call .Append
	ld de, wStringBuffer2
	call .Append
	call .SpaceAndName
	ld de, wStringBuffer4
	call .FitsLine
	ccf
	ret nc
.line2_name
	ld hl, wStringBuffer4
	ld de, .And
	call .Append
	ld de, wStringBuffer1
	call .Append
	and a
	ret

.group
; "ROCKET GRUNTS"
	ld hl, wStringBuffer3
	ld de, wOTClassName
	call .Append
	call .SpaceAndName
	ld a, 'S'
	ld [hli], a
	ld [hl], '@'
	scf
	ret

.And: db "and @"

.SpaceAndName
	ld a, ' '
	ld [hli], a
	ld de, wStringBuffer1
.Append
; copy "@"-terminated de to hl; hl = the new "@"
	ld a, [de]
	ld [hl], a
	cp '@'
	ret z
	inc hl
	inc de
	jr .Append

.Plural
; hl = the class name's "@": add S, ES (LASS) or IES (BEAUTY, not SCHOOLBOY)
	dec hl
	ld a, [hl]
	cp 'S'
	jr z, .es
	cp 'Y'
	jr nz, .s
	dec hl
	ld a, [hli]
	cp 'O'
	jr z, .s
	ld a, 'I'
	ld [hl], a
.es
	inc hl
	ld a, 'E'
	ld [hl], a
.s
	inc hl
	ld a, 'S'
	ld [hli], a
	ld [hl], '@'
	ret

.SameClass
	push hl
	ld hl, wOTClassName
	ld de, wStringBuffer2
	call .Same
	pop hl
	ret

.Same
; z if the strings at hl and de match
	ld a, [de]
	cp [hl]
	ret nz
	cp '@'
	ret z
	inc hl
	inc de
	jr .Same

.FitsLine
; carry if the string at de fits a text box line
	ld c, 0
.width
	ld a, [de]
	inc de
	cp '@'
	jr z, .got_width
	inc c
	cp '#'
	jr nz, .width
	inc c
	inc c
	inc c
	jr .width
.got_width
	ld a, c
	cp TEXTBOX_INNERW + 1
	ret

; ---------------------------------------------------------------------------
; Trainers on the map who fight as a pair (TagBattlePairs)
;
; When one of them spots the player or is talked to, the other joins in if it
; - also has the player in its own line of sight, from another side: it walks
;   up too (DBMAPPAIR_APPROACH), or
; - stands right next to the first (DBMAPPAIR_BESIDE).
; Otherwise the first one battles alone.

DEF DBMAPPAIR_NONE     EQU 0
DEF DBMAPPAIR_BESIDE   EQU 1
DEF DBMAPPAIR_APPROACH EQU 2

StageMapTagPartner::
; Before the first trainer ([hLastTalked]) moves: does its partner join in? If
; so, the next battle is a tag battle.
	ld b, DBMAPPAIR_NONE
	ld hl, wDBMapPairMode
	call PairPokeBank5
	call FindMapTagPartner
	ret nc
	; wDBPairHeader = its `trainer` line, a = its map object, b = mode, c = distance
	push bc
	ld b, a
	ld hl, wDBMapPairObject
	call PairPokeBank5
	pop bc
	push bc
	ld b, c
	ld hl, wDBMapPairDistance
	call PairPokeBank5
	pop bc
	ld hl, wDBMapPairMode
	call PairPokeBank5
	ldh a, [hLastTalked]
	ld b, a
	ld hl, wDBMapPairLead
	call PairPokeBank5
	ld a, [wDBPairHeader + 0] ; event flag
	ld b, a
	ld hl, wDBMapPairFlag
	call PairPokeBank5
	ld a, [wDBPairHeader + 1]
	ld b, a
	ld hl, wDBMapPairFlag + 1
	call PairPokeBank5
	ld a, [wDBPairHeader + 4] ; seen text
	ld b, a
	ld hl, wDBMapPairSeenText
	call PairPokeBank5
	ld a, [wDBPairHeader + 5]
	ld b, a
	ld hl, wDBMapPairSeenText + 1
	call PairPokeBank5
	; what the tagbattle and tagwintext commands set
	ld a, [wDBPairHeader + 2] ; class
	ld b, a
	ld hl, wDBTagTrainerClass
	call PairPokeBank5
	ld a, [wDBPairHeader + 3] ; id
	ld b, a
	ld hl, wDBTagTrainerID
	call PairPokeBank5
	ld a, [wDBPairHeader + 6] ; beaten text
	ld b, a
	ld hl, wDBTagWinText
	call PairPokeBank5
	ld a, [wDBPairHeader + 7]
	ld b, a
	ld hl, wDBTagWinText + 1
	call PairPokeBank5
	ld a, [wSeenTrainerBank]
	ld b, a
	ld hl, wDBTagWinTextBank
	call PairPokeBank5
	ld b, 1
	ld hl, wDBNextBattleDouble
PairPokeBank5:
; [hl] (WRAMX bank 5) = b
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDBNextBattleDouble)
	ldh [rSVBK], a
	ld [hl], b
	pop af
	ldh [rSVBK], a
	ret

PairPeekBank5:
	ld a, BANK(wDBMapPairMode)
	jp GetFarWRAMByte

MapTagPartnerSpeaks::
; The first trainer has spoken. wScriptVar = DBMAPPAIR_*; for a partner, the
; script's trainer (LAST_TALKED, class for encountermusic, seen text, distance)
; is now the partner. The script's loadtemptrainer brings the first one back.
	ld hl, wDBMapPairMode
	call PairPeekBank5
	ld [wScriptVar], a
	and a
	ret z
	ld hl, wDBMapPairObject
	call PairPeekBank5
	ldh [hLastTalked], a
	ld hl, wDBMapPairDistance
	call PairPeekBank5
	ld [wSeenTrainerDistance], a
	ld hl, wDBMapPairSeenText
	call PairPeekBank5
	ld [wSeenTextPointer], a
	ld hl, wDBMapPairSeenText + 1
	call PairPeekBank5
	ld [wSeenTextPointer + 1], a
	ld hl, wDBTagTrainerClass
	call PairPeekBank5
	ld [wOtherTrainerClass], a
	ret

MapTagPartnerDone::
; Back to the first trainer.
	ld hl, wDBMapPairLead
	call PairPeekBank5
	ldh [hLastTalked], a
	ret

SetMapTagPartnerFlag::
; The battle was won: the partner has been beaten too.
	ld hl, wDBMapPairMode
	call PairPeekBank5
	and a
	ret z
	ld hl, wDBMapPairFlag
	call PairPeekBank5
	ld e, a
	ld hl, wDBMapPairFlag + 1
	call PairPeekBank5
	ld d, a
	ld b, SET_FLAG
	call EventFlagAction
	ld b, DBMAPPAIR_NONE
	ld hl, wDBMapPairMode
	jr PairPokeBank5

FindMapTagPartner:
; Look for the partner of [wTempTrainerClass], [wTempTrainerID]. Carry if it
; joins in: wDBPairHeader = its `trainer` line, a = its map object, b =
; DBMAPPAIR_*, c = its distance from the player.
	ld a, [wTempTrainerClass]
	ld b, a
	ld a, [wTempTrainerID]
	ld c, a
	ld hl, TagBattlePairs
.pairs
	ld a, [hli]
	cp -1
	jr z, .none
	ld d, a
	ld a, [hli]
	ld e, a ; de = one trainer
	ld a, d
	cp b
	jr nz, .other
	ld a, e
	cp c
	jr nz, .other
	ld a, [hli]
	ld b, a
	ld c, [hl]
	jr .got_partner
.other
	ld a, [hli]
	cp b
	ld a, [hli]
	jr nz, .pairs
	cp c
	jr nz, .pairs
	ld b, d
	ld c, e
.got_partner
	; bc = the partner's class and id: find that trainer among the objects
	ld de, wMapObjects + OBJECT_LENGTH
	ld a, 1
.objects
	push af
	push bc
	push de
	ld hl, MAPOBJECT_SPRITE
	add hl, de
	ld a, [hl]
	and a
	jr z, .next
	ld hl, MAPOBJECT_COLOR
	add hl, de
	ld a, [hl]
	and $f
	cp OBJECTTYPE_TRAINER
	jr nz, .next
	; near the screen and not hidden
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, de
	ld a, [hl]
	cp -1
	jr z, .next
	ld hl, MAPOBJECT_SCRIPT_POINTER
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wDBPairHeader
	ld bc, 8 ; flag, class, id, seen text, beaten text
	call GetMapScriptsBank
	call FarCopyBytes
	pop de
	pop bc
	push bc
	push de
	ld a, [wDBPairHeader + 2]
	cp b
	jr nz, .next
	ld a, [wDBPairHeader + 3]
	cp c
	jr z, .found
.next
	pop de
	ld hl, OBJECT_LENGTH
	add hl, de
	ld d, h
	ld e, l
	pop bc
	pop af
	inc a
	cp NUM_OBJECTS
	jr nz, .objects
.none
	and a
	ret

.found
	pop de ; its map object
	pop bc
	push de
	ld a, [wDBPairHeader]
	ld e, a
	ld a, [wDBPairHeader + 1]
	ld d, a
	ld b, CHECK_FLAG
	call EventFlagAction
	pop de
	ld a, c
	and a
	jr nz, .alone ; beaten already
	call .JoinsIn
	jr nc, .alone
	pop af ; its object number
	scf
	ret

.alone
	pop af
	and a
	ret

.JoinsIn:
; de = the partner's map object. Carry if it joins in: b = DBMAPPAIR_*, c = distance
	push de
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, de
	ld a, [hl]
	call GetObjectStruct
	pop de
	push bc ; the partner's struct
	call FacingPlayerDistance_bc
	jr nc, .not_seen
	ld hl, MAPOBJECT_RANGE
	add hl, de
	ld a, [hl]
	cp b
	jr c, .not_seen
	; coming from the same side, it would run into the first trainer
	ld a, b
	pop bc
	push bc
	push af
	call .SideOfPlayer
	ld d, a
	call .FirstTrainerStruct
	call .SideOfPlayer
	cp d
	jr z, .same_side
	pop af
	ld c, a
	pop hl
	ld b, DBMAPPAIR_APPROACH
	scf
	ret
.same_side
	pop af
.not_seen
	pop de ; the partner's struct
	call .FirstTrainerStruct
	; next to each other: |dx| + |dy| = 1
	ld hl, OBJECT_NEXT_MAP_X
	call .Distance
	push af
	ld hl, OBJECT_NEXT_MAP_Y
	call .Distance
	pop hl
	add h
	cp 1
	jr nz, .no
	lb bc, DBMAPPAIR_BESIDE, 1
	scf
	ret
.no
	and a
	ret

.FirstTrainerStruct:
; bc = the first trainer's object struct. Preserves de.
	push de
	ldh a, [hLastTalked]
	call GetMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	call GetObjectStruct
	pop de
	ret

.Distance:
; a = |[bc + hl] - [de + hl]|
	push hl
	add hl, bc
	ld a, [hl]
	pop hl
	add hl, de
	sub [hl]
	ret nc
	cpl
	inc a
	ret

.SideOfPlayer:
; a = which side of the player the object at bc is on (0-3)
	push de
	ld hl, OBJECT_NEXT_MAP_X
	add hl, bc
	ld d, [hl]
	ld hl, OBJECT_NEXT_MAP_Y
	add hl, bc
	ld e, [hl]
	ld a, [wPlayerStandingMapX]
	cp d
	jr z, .vertical
	ld a, 0
	jr c, .got_side
	inc a
	jr .got_side
.vertical
	ld a, [wPlayerStandingMapY]
	cp e
	ld a, 2
	jr c, .got_side
	inc a
.got_side
	pop de
	ret

INCLUDE "data/trainers/tag_battle_pairs.asm"
