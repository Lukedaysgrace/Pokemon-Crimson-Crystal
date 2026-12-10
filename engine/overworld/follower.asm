; Party follower: the selected party Pokemon walks behind the player.
; Ported from Pokemon Crystal Clear v2.5.x (bank $7D follower core).
; Routine comments give the Crystal Clear address each one was ported from.

; ------------------------------------------------------------------
; State helpers
; ------------------------------------------------------------------

FollowerDecodeIndex::
; 7D:408A - wFollowerPartyIndex = zero-based party slot of the follower
	ld a, [wFollowerState]
	and a
	jr z, .none
	cp FOLLOWER_IN_BALL + 1
	jr c, .got
	sub FOLLOWER_IN_BALL
.got
	dec a
	ld [wFollowerPartyIndex], a
	ret
.none
	xor a
	ld [wFollowerPartyIndex], a
	ret

FollowerIsOut::
; 7D:4421 - carry if a follower is walking on the map
	ld a, [wFollowerState]
	and a
	jr z, .no
	cp FOLLOWER_IN_BALL + 1
	jr nc, .no
	scf
	ret
.no
	xor a
	ret

FollowerIsInBall::
; 7D:442F - carry if the selected follower is in its ball
	ld a, [wFollowerState]
	cp FOLLOWER_IN_BALL + 1
	jr nc, .yes
	xor a
	ret
.yes
	scf
	ret

FollowerSetActive:
; 7D:42A2
	ld a, [wFollowerPartyIndex]
	inc a
	ld [wFollowerState], a
	ret

FollowerSetInBall::
; 7D:42E7
	ld a, [wFollowerState]
	and a
	ret z
	cp FOLLOWER_IN_BALL + 1
	ret nc
	add FOLLOWER_IN_BALL
	ld [wFollowerState], a
	ret

FollowerCheckCanRelease:
; 7D:42AA - carry if the follower must stay in its ball
	ld a, [wPlayerState]
	and a ; PLAYER_NORMAL
	jr nz, .no
	xor a
	ld [wFollowerSurfSlot], a
	ld a, [wFollowerSuppress]
	and a
	jr nz, .no
	call FollowerCheckHealth
	jr c, .done
	xor a
	ret
.no
	call FollowerSetActive
	call FollowerSetInBall
.done
	scf
	ret

FollowerCheckHealth:
; 7D:42CA + 13:5C85 - carry (and in-ball state) on zero HP, sleep or freeze
	ld a, [wFollowerPartyIndex]
	ld hl, wPartyMon1HP
	call GetPartyLocation
	ld a, [hli]
	or [hl]
	jr z, .blocked
	ld a, [wFollowerPartyIndex]
	ld hl, wPartyMon1Status
	call GetPartyLocation
	ld a, [hl]
	and FOLLOWER_BLOCKING_STATUS
	jr nz, .blocked
	and a
	ret
.blocked
	call FollowerSetActive
	call FollowerSetInBall
	scf
	ret

FollowerGetSpeciesID::
; a = 8-bit species id of the follower (party index must be decoded)
	push hl
	push bc
	ld a, [wFollowerPartyIndex]
	ld c, a
	ld b, 0
	ld hl, wPartySpecies
	add hl, bc
	ld a, [hl]
	pop bc
	pop hl
	ret

FollowerGetSpeciesIndex:
; hl = 16-bit species index of the follower (1 to NUM_POKEMON)
	call FollowerDecodeIndex
	call FollowerGetSpeciesID
	call GetPokemonIndexFromID
FollowerClampSpeciesIndex:
	ld a, h
	or l
	jr z, .bad
	ld a, h
	cp HIGH(NUM_POKEMON + 1)
	ret c
	jr nz, .bad
	ld a, l
	cp LOW(NUM_POKEMON + 1)
	ret c
.bad
	ld hl, 1
	ret

; ------------------------------------------------------------------
; Map object
; ------------------------------------------------------------------

FollowerWriteMapObject::
; Called after a map's object_events are loaded. Writes the follower template
; into the reserved last map object slot (CC kept this in map object 1).
	ld a, [wCurMapObjectEventCount]
	cp FOLLOWER_MAPOBJ
	ret nc ; the map uses every slot; no follower on this map
	ld hl, wMapObjects + FOLLOWER_MAPOBJ * OBJECT_LENGTH
	ld a, -1
	ld [hli], a ; MAPOBJECT_OBJECT_STRUCT_ID
	call FollowerTemplateSprite
	ld [hli], a ; MAPOBJECT_SPRITE
	ld a, [wPlayerObject + MAPOBJECT_Y_COORD]
	ld [hli], a
	ld a, [wPlayerObject + MAPOBJECT_X_COORD]
	ld [hli], a
	ld a, SPRITEMOVEDATA_PARTY_FOLLOWER
	ld [hli], a ; MAPOBJECT_MOVEMENT
	xor a
	ld [hli], a ; MAPOBJECT_RADIUS
	ld a, -1
	ld [hli], a ; MAPOBJECT_HOUR
	ld [hli], a ; MAPOBJECT_TIMEOFDAY
	call FollowerGetMapObjectColor
	ld [hli], a ; MAPOBJECT_COLOR
	xor a
	ld [hli], a ; MAPOBJECT_RANGE
	ld [hli], a ; MAPOBJECT_SCRIPT_POINTER
	ld [hli], a
	ld a, -1
	ld [hli], a ; MAPOBJECT_EVENT_FLAG
	ld [hl], a
	ret

FollowerTemplateSprite:
; SPRITE_FOLLOWER while walking on the map, otherwise 0 (masked)
	push hl
	call FollowerIsOut
	pop hl
	ld a, SPRITE_FOLLOWER
	ret c
	xor a
	ret

FollowerHasMapObject:
; carry if this map has the follower slot (writing the template if a saved
; game from before the follower existed is missing it)
	ld a, [wMapObjects + FOLLOWER_MAPOBJ * OBJECT_LENGTH + MAPOBJECT_MOVEMENT]
	cp SPRITEMOVEDATA_PARTY_FOLLOWER
	jr z, .yes
	ld a, [wCurMapObjectEventCount]
	cp FOLLOWER_MAPOBJ
	jr nc, .no
	push hl
	push de
	push bc
	call FollowerWriteMapObject
	pop bc
	pop de
	pop hl
.yes
	scf
	ret
.no
	and a
	ret

FollowerGetMapObjectColor:
	push hl
	call FollowerGetOWPalette
	add PAL_NPC_RED
	swap a
	or OBJECTTYPE_SCRIPT
	pop hl
	ret

FollowerRemoveObject::
; 7D:4082 - remove the follower from the map
	call FollowerHasMapObject
	jr nc, .done
	ld a, FOLLOWER_MAPOBJ
	call DeleteObjectStruct
	xor a
	ld [wMapObjects + FOLLOWER_MAPOBJ * OBJECT_LENGTH + MAPOBJECT_SPRITE], a
.done
	xor a
	ld [wFollowerFlipException], a
	ret

FollowerGetObjectStruct::
; bc = follower object struct; carry if it is not on screen
	ld a, FOLLOWER_MAPOBJ
	jp CheckObjectVisibility

FollowerSetInvisible:
; 7D:4309
	call FollowerGetObjectStruct
	ret c
	ld hl, OBJECT_FLAGS1
	add hl, bc
	set INVISIBLE_F, [hl]
	ret

FollowerClearInitCoords:
; 7D:4316
	call FollowerGetObjectStruct
	ret c
	ld hl, OBJECT_INIT_X
	add hl, bc
	ld a, -1
	ld [hli], a
	ld [hl], a
	ret

FollowerCopyPlayerCoords:
; 02:40C0 - put the follower map object on the player's tile
	farcall RefreshPlayerCoords
	ld a, [wPlayerObject + MAPOBJECT_Y_COORD]
	ld [wMapObjects + FOLLOWER_MAPOBJ * OBJECT_LENGTH + MAPOBJECT_Y_COORD], a
	ld a, [wPlayerObject + MAPOBJECT_X_COORD]
	ld [wMapObjects + FOLLOWER_MAPOBJ * OBJECT_LENGTH + MAPOBJECT_X_COORD], a
	ret

FollowerPlaceBehindPlayer:
; 02:40C9 - after a map connection, put the follower one tile behind the player
	call FollowerCopyPlayerCoords
	ld hl, wMapObjects + FOLLOWER_MAPOBJ * OBJECT_LENGTH + MAPOBJECT_Y_COORD
	ld a, [wPlayerStepDirection]
	and a ; DOWN
	jr z, .dec
	dec a ; UP
	jr z, .inc
	inc hl ; MAPOBJECT_X_COORD
	dec a ; LEFT
	jr z, .inc
	dec a ; RIGHT
	ret nz
.dec
	dec [hl]
	ret
.inc
	inc [hl]
	ret

FollowerSpawn:
; mask/unmask the follower map object and create its object struct
	ld hl, wMapObjects + FOLLOWER_MAPOBJ * OBJECT_LENGTH + MAPOBJECT_SPRITE
	call FollowerTemplateSprite
	ld [hl], a
	ld hl, wMapObjects + FOLLOWER_MAPOBJ * OBJECT_LENGTH + MAPOBJECT_COLOR
	call FollowerGetMapObjectColor
	ld [hl], a
	ld a, FOLLOWER_MAPOBJ
	ldh [hMapObjectIndexBuffer], a
	ld a, [wMapObjects + FOLLOWER_MAPOBJ * OBJECT_LENGTH + MAPOBJECT_SPRITE]
	and a
	jr z, .mask
	call UnmaskObject
	jr .spawn
.mask
	call MaskObject
.spawn
	farcall InitializeVisibleSprites
	jp FollowerRefreshAttributes

; ------------------------------------------------------------------
; Party menu selection and release
; ------------------------------------------------------------------

FollowerPartyMenuSelect::
; 7D:40A2 - Select in the party menu picks or dismisses the follower
	ld hl, wMenuCursorY
	ld a, [wPartyCount]
	cp [hl]
	jr c, .clear ; cursor is on CANCEL
	ld a, [wFollowerState]
	and a
	jr z, .select
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	inc a
	cp [hl]
	jr z, .clear ; the same mon again dismisses it
.select
	ld a, [wMenuCursorY]
	dec a
	ld [wFollowerPartyIndex], a
	call FollowerCheckCanRelease
	jr c, .checked
	call FollowerSetActive
.checked
	call FollowerIsInBall
	jr c, .in_ball
	ld de, SFX_BALL_POOF
	call PlaySFX
	jr .update
.in_ball
	ld de, SFX_POKEBALLS_PLACED_ON_TABLE
	call PlaySFX
.update
	call FollowerSnapshotParty
	call FollowerDrawPartyMarkers
	ld a, 1
	ldh [hBGMapMode], a
	ld a, [wFollowerState]
	and a
	jp z, FollowerRemoveObject
	cp FOLLOWER_IN_BALL + 1
	jp nc, FollowerRemoveObject
	call FollowerRemoveObject
	jp FollowerRelease

.clear
	ld de, SFX_SWITCH_POKEMON
	call PlaySFX
	xor a
	ld [wFollowerState], a
	jr .update

FollowerRelease::
; 7D:401F - put the selected Pokemon on the map beside the player.
; wScriptVar = TRUE if it was placed.
	xor a
	ld [wScriptVar], a
	ld a, [wFollowerState]
	and a
	ret z
	ld a, [wPlayerState]
	and a ; PLAYER_NORMAL
	ret nz
	ld a, [wFollowerSuppress]
	and a
	ret nz
	call FollowerHasMapObject
	ret nc
	ld a, [wFollowerPartyIndex]
	push af
	call FollowerDecodeIndex
	call FollowerCheckHealth
	jr c, .cant
	call FollowerSetActive
	call FollowerCopyPlayerCoords
	pop af
	cp FOLLOWER_PENDING_SURF_LAND
	jr z, .placed
	cp FOLLOWER_PENDING_SILENT
	call z, .store_marker
	call FollowerPlaceBesidePlayer
.placed
	push af
	call FollowerSpawn
	xor a
	ld [wFollowerTalkLast], a
	call FollowerInitHoverOffset
	call FollowerFacePlayer
	pop af
	cp $f2
	call z, FollowerSetInvisible
	call FollowerDecodeIndex
	ld a, TRUE
	ld [wScriptVar], a
	ret

.store_marker
	ld [wFollowerPartyIndex], a
	ret

.cant
	pop af
	ret

FollowerCheckReleaseSpecial::
; 7D:4232 - special: wScriptVar = TRUE if the follower must stay in its ball
	xor a
	ld [wScriptVar], a
	call FollowerCheckCanRelease
	ret nc
	ld a, TRUE
	ld [wScriptVar], a
	ret

FollowerRecheckAfterReload::
; 7D:427D - after a battle or a script reloads the map
	ld a, [wFollowerState]
	and a
	ret z
	ld a, [wFollowerSuppress]
	and a
	ret nz
	call FollowerDecodeIndex
	call FollowerCheckCanRelease
	jp c, FollowerRemoveObject
	ld a, [wFollowerPartyIndex]
	inc a
	ld b, a
	ld a, [wFollowerState]
	cp b
	ret z ; already walking
	call FollowerSetActive
	ld a, FOLLOWER_PENDING_SILENT
	jp FollowerPendingRelease

FollowerValidateSlot::
; 7D:41A0 - after loading a save, make sure the slot is still in the party
	ld a, [wFollowerState]
	and a
	ret z
	ld a, [wPartyCount]
	ld b, a
	and a
	jr z, .clear
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	inc a
	cp b
	jr z, .ok
	jr c, .ok
.clear
	xor a
	ld [wFollowerState], a
	jp FollowerRemoveObject
.ok
	ld a, [wFollowerState]
	cp FOLLOWER_IN_BALL + 1
	ret nc
	jp FollowerCheckHealth

; ------------------------------------------------------------------
; Party changes (deposit, release, trades, reordering)
; ------------------------------------------------------------------

FollowerSnapshotParty::
; 7D:4101 - remember which party record is the follower. CC copied the whole
; record; this keeps its species, OT ID and DVs (saved with the game).
	ld a, [wFollowerState]
	and a
	jr z, .clear
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	call FollowerGetIdentity
	ld hl, wFollowerIdentity
	ld a, b
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	ld a, [wFollowerIdentityScratch]
	ld [hli], a
	ld a, [wFollowerIdentityScratch + 1]
	ld [hl], a
	ret
.clear
	xor a
	ld [wFollowerIdentity], a
	ret

FollowerGetIdentity:
; a = party slot: b = species, de = OT ID, wFollowerIdentityScratch = DVs
	push af
	ld c, a
	ld b, 0
	ld hl, wPartySpecies
	add hl, bc
	ld b, [hl]
	pop af
	push af
	push bc
	ld hl, wPartyMon1ID
	call GetPartyLocation
	ld d, [hl]
	inc hl
	ld e, [hl]
	pop bc
	pop af
	push de
	push bc
	ld hl, wPartyMon1DVs
	call GetPartyLocation
	ld a, [hli]
	ld [wFollowerIdentityScratch], a
	ld a, [hl]
	ld [wFollowerIdentityScratch + 1], a
	pop bc
	pop de
	ret

FollowerFindSnapshot:
; 7D:4126 - a = party slot matching wFollowerIdentity; carry if found
	ld a, [wPartyCount]
.loop
	dec a
	cp -1
	jr nz, .check
	xor a
	ret
.check
	push af
	call FollowerGetIdentity
	ld hl, wFollowerIdentity
	ld a, [hli]
	cp b
	jr nz, .next
	ld a, [hli]
	cp d
	jr nz, .next
	ld a, [hli]
	cp e
	jr nz, .next
	ld a, [wFollowerIdentityScratch]
	cp [hl]
	jr nz, .next
	inc hl
	ld a, [wFollowerIdentityScratch + 1]
	cp [hl]
	jr nz, .next
	pop af
	scf
	ret
.next
	pop af
	jr .loop

FollowerRestoreAfterPartyChange::
; 7D:416A + 7D:4148 - find the follower again after the party changed
	ld a, [wFollowerIdentity]
	and a
	jr z, .fallback
	call FollowerFindSnapshot
	jr nc, .fallback
	ld [wFollowerPartyIndex], a
	ld a, [wFollowerState]
	cp FOLLOWER_IN_BALL + 1
	push af
	call FollowerSetActive
	pop af
	call nc, FollowerSetInBall
	jp FollowerSnapshotParty

.fallback
; keep the slot number if it is still valid (7D:416E)
	ld a, [wFollowerState]
	and a
	ret z
	ld a, [wPartyCount]
	ld b, a
	and a
	jr z, .clear
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	cp b
	jr c, .ok
.clear
	xor a
	ld [wFollowerState], a
	jp FollowerRemoveObject
.ok
	jp FollowerSnapshotParty

FollowerSwapPartyMons::
; 7D:4206 + 7D:41E6 - party mons b and c (zero-based) were swapped
	ld a, [wFollowerState]
	and a
	ret z
	push bc
	call FollowerDecodeIndex
	pop bc
	ld a, [wFollowerPartyIndex]
	cp b
	jr z, .to_c
	cp c
	ret nz
	ld a, b
	jr .set
.to_c
	ld a, c
.set
	ld [wFollowerPartyIndex], a
	ld a, [wFollowerState]
	cp FOLLOWER_IN_BALL + 1
	push af
	call FollowerSetActive
	pop af
	call nc, FollowerSetInBall
	jp FollowerSnapshotParty

; ------------------------------------------------------------------
; Placement beside the player (7D:4C73 / 7D:4D27)
; ------------------------------------------------------------------

FollowerPlaceBesidePlayer:
; a = $f2 if no free tile was found
	call FollowerFindFreeNeighbor
	jr c, .fail
	ld hl, wMapObjects + FOLLOWER_MAPOBJ * OBJECT_LENGTH + MAPOBJECT_Y_COORD
	ld [hl], e
	inc hl
	ld [hl], d
	xor a
	ret
.fail
	ld a, $f2
	ret

FollowerFindFreeNeighbor:
; d, e = a walkable tile next to the player, trying the tile behind the
; player first. Carry if none of the four neighbors is free.
	ld a, [wFollowerSceneDirection]
	and a
	jr z, .from_facing
	dec a
	push af
	xor a
	ld [wFollowerSceneDirection], a
	pop af
	jr .got_dir
.from_facing
	ld a, [wPlayerStruct + OBJECT_FACING]
	rrca
	rrca
	and %11
.got_dir
; start with the tile opposite the given direction
	xor 1
	ld b, a
	ld c, 0
.try
	ld a, b
	and %11
	push bc
	call .TryDirection
	pop bc
	ret nc
	inc b
	inc c
	ld a, c
	cp NUM_DIRECTIONS
	jr nz, .try
	scf
	ret

.TryDirection:
; a = direction (DOWN, UP, LEFT, RIGHT)
	ld c, a
	ld b, 0
	ld hl, wTileDown
	add hl, bc
	ld a, [hl]
	push bc
	ld hl, FollowerPlacementCollisions
	ld de, 1
	call IsInArray
	pop bc
	jr nc, .bad
	ld a, [wPlayerStandingMapX]
	ld d, a
	ld a, [wPlayerStandingMapY]
	ld e, a
	ld a, c
	and a ; DOWN
	jr nz, .not_down
	ld a, [wFollowerPartyIndex]
	cp FOLLOWER_PENDING_SILENT
	jr z, .bad
	inc e
	jr .check_perms
.not_down
	dec a ; UP
	jr nz, .not_up
	dec e
	jr .check_perms
.not_up
	dec a ; LEFT
	jr nz, .right
	dec d
	jr .check_perms
.right
	inc d
.check_perms
	ld hl, .PermissionBits
	add hl, bc
	ld a, [wTilePermissions]
	and [hl]
	jr nz, .bad
	xor a
	ldh [hMapObjectIndexBuffer], a
	push de
	farcall IsNPCAtCoord
	pop de
	jr c, .bad
	and a
	ret
.bad
	scf
	ret

.PermissionBits:
	db %1000, %0100, %0010, %0001 ; wTilePermissions bits for down, up, left, right

FollowerPlacementCollisions:
; 7D:4C64 - collision types the follower may be placed on
	db COLL_FLOOR, $18, $a0, $a1, $a3, $a4, $a5, $72, $70, $76, $78, $7e, COLL_ICE, COLL_ICE_2B
	db -1

FollowerFacePlayer:
; 7D:49F6 - face toward the player
	call FollowerDirectionToPlayer
	ld a, [wFollowerPartyIndex]
	cp -1
	ret z
	rlca
	rlca
	jp FollowerSetFacing

FollowerDirectionToPlayer:
; 7D:4A05 - wFollowerPartyIndex = direction from the follower to the player
; (or -1 if they share a tile); carry if a ledge jump was pending
	call FollowerGetObjectStruct
	ret c
	ld hl, OBJECT_NEXT_MAP_X
	add hl, bc
	ld d, [hl]
	inc hl
	ld e, [hl]
	ld a, [wPlayerStruct + OBJECT_MAP_X]
	cp d
	jr z, .same_x
	ld a, LEFT
	jr c, .got
	ld a, RIGHT
	jr .got
.same_x
	ld a, [wPlayerStruct + OBJECT_MAP_Y]
	cp e
	jr z, .same
	ld a, UP
	jr c, .got
	ld a, DOWN
.got
	ld [wFollowerPartyIndex], a
	ld hl, OBJECT_FOLLOWER_JUMP
	add hl, bc
	ld a, [hl]
	cp 1
	jr z, .jump
	xor a
	ret
.jump
	xor a
	ld [hl], a
	scf
	ret
.same
	ld a, -1
	ld [wFollowerPartyIndex], a
	xor a
	ret

FollowerSetFacing:
; 7D:4B55 - a = OW_* facing
	push af
	call FollowerGetObjectStruct
	jr c, .done
	ld hl, OBJECT_FACING
	add hl, bc
	pop af
	ld [hl], a
	ld [wFollowerPartyIndex], a
	ret
.done
	pop af
	ret

FollowerFaceLikePlayer::
; 7D:4B4C
	ld a, [wPlayerStruct + OBJECT_FACING]
	jp FollowerSetFacing

; ------------------------------------------------------------------
; Species attributes, hovering and horizontal flips
; ------------------------------------------------------------------

FollowerRefreshAttributes::
; 7D:4329 - types, hover state and flip exception for the active follower
	call FollowerIsOut
	ret nc
	call FollowerDecodeIndex
	call FollowerGetSpeciesID
	ld [wCurSpecies], a
	call GetBaseData
	call FollowerGetObjectStruct
	ret c
	ld a, [wBaseType1]
	ld hl, OBJECT_FOLLOWER_TYPE1
	add hl, bc
	ld [hli], a
	ld a, [wBaseType2]
	ld [hl], a
	push bc
	call FollowerCheckHover
	pop bc
	ld a, 0
	jr nc, .set_hover
	inc a
.set_hover
	ld hl, OBJECT_FOLLOWER_HOVER
	add hl, bc
	ld [hl], a
	and a
	jr nz, .flip
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	ld [hl], a
.flip
	call FollowerCheckFlipException
	ld a, 0
	jr nc, .set_flip
	inc a
.set_flip
	ld [wFollowerFlipException], a
	ret

FollowerCheckFlipException:
; 7D:4395 - carry if the species must not be mirrored while walking
	call FollowerGetSpeciesIndex
	ld de, FollowerNoFlipSpecies
	jr FollowerSpeciesInList

FollowerCheckHover:
; 7D:493D - carry if the follower hovers
	call FollowerCheckSwinubWhirlwind
	jr c, .no
	call FollowerGetSpeciesIndex
	ld de, FollowerHoverSpecies
	jr FollowerSpeciesInList
.no
	xor a
	ret

FollowerSpeciesInList:
; carry if hl is in the -1-terminated dw list at de
.loop
	ld a, [de]
	inc de
	ld c, a
	ld a, [de]
	inc de
	ld b, a
	and c
	inc a
	jr z, .no
	ld a, b
	cp h
	jr nz, .loop
	ld a, c
	cp l
	jr nz, .loop
	scf
	ret
.no
	and a
	ret

FollowerHoverSpeciesSpecial::
; 7D:494B - wScriptVar = TRUE if the follower hovers
	call FollowerCheckHover
	ld a, 0
	jr nc, .set
	inc a
.set
	ld [wScriptVar], a
	ret

FollowerCheckSwinubWhirlwind:
; 7D:497E - carry if the follower is a Swinub that knows Whirlwind
	call FollowerGetSpeciesIndex
	ld a, h
	cp HIGH(SWINUB)
	jr nz, .no
	ld a, l
	cp LOW(SWINUB)
	jr nz, .no
	ld d, WHIRLWIND
	jp FollowerKnowsMove
.no
	and a
	ret

FollowerKnowsSurf::
; 7D:44DF - carry if the follower does NOT know Surf
	ld d, SURF
FollowerKnowsMove:
; 7D:44E1 - nc if the follower knows move d, carry otherwise
	ld a, [wFollowerPartyIndex]
	push af
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	ld hl, wPartyMon1Moves
	call GetPartyLocation
	ld b, NUM_MOVES
.loop
	ld a, [hli]
	cp d
	jr z, .found
	dec b
	jr nz, .loop
	pop af
	ld [wFollowerPartyIndex], a
	scf
	ret
.found
	pop af
	ld [wFollowerPartyIndex], a
	and a
	ret

FollowerInitHoverOffset::
; 7D:4908
	call FollowerCheckSwinubWhirlwind
	jr c, FollowerClearYOffset
	call FollowerCheckHover
	jr nc, FollowerClearYOffset
	call FollowerGetObjectStruct
	ret c
	call FollowerIsBelowPlayer
	ld a, -5
	jr nc, .set
	ld a, -1
.set
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	ld [hl], a
	ret

FollowerClearYOffset::
; 7D:48EE
	call FollowerGetObjectStruct
	ret c
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	ld [hl], 0
	ret

FollowerClearHoverIfUnderPlayer::
; 7D:48DE - used before scenes that move the follower under the player
	call FollowerIsOut
	ret nc
	call FollowerIsBelowPlayer
	ret nc
	call FollowerCheckSwinubWhirlwind
	ret c
	call FollowerCheckHover
	ret nc
	jr FollowerClearYOffset

FollowerIsBelowPlayer:
; 7D:489A - carry if the follower is south of the player
	call FollowerGetObjectStruct
	ret c
	ld hl, OBJECT_NEXT_MAP_Y
	add hl, bc
	ld a, [wPlayerStruct + OBJECT_NEXT_MAP_Y]
	cp [hl]
	ret ; carry if player y < follower y

FollowerFrameUpdate::
; 7D:4782 - per-frame hover bobbing (called from the overworld loop)
	call FollowerIsOut
	ret nc
	ld a, [wFollowerPartyIndex]
	cp FOLLOWER_BALL_GFX
	ret z
	call FollowerCheckSwinubWhirlwind
	ret c
	call FollowerCheckHover
	ret nc
	call FollowerGetObjectStruct
	ret c
; bob between 0 and 2 pixels on a slow sine wave
	ldh a, [hVBlankCounter]
	rrca ; 60fps: half speed
	and $3f
	ld d, 3
	push bc
	call Sine
	pop bc
	bit 7, a
	jr z, .positive
	cpl
	inc a
.positive
	cp 3
	jr c, .bob
	ld a, 2
.bob
	ld e, a
	ld hl, OBJECT_NEXT_TILE
	add hl, bc
	ld a, [hl]
	call .IsWaterEdge
	jr z, .over_buoy
	ld hl, OBJECT_STANDING_TILE
	add hl, bc
	ld a, [hl]
	call .IsWaterEdge
	jr z, .over_buoy
	push de
	call FollowerIsBelowPlayer
	pop de
	ld a, e
	jr c, .below
	sub 6
	jr .apply
.below
	dec a
.apply
	ld d, a
	ld hl, OBJECT_FOLLOWER_HOVER
	add hl, bc
	ld a, [hl]
	cp 2
	jr c, .set
	dec [hl]
	sub 2
	add d
	ld d, a
.set
	ld a, d
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	ld [hl], a
	ret

.over_buoy
	ld hl, OBJECT_FOLLOWER_HOVER
	add hl, bc
	ld [hl], 6
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	ld [hl], 0
	ret

.IsWaterEdge:
	and $f0
	cp HI_NYBBLE_SIDE_BUOYS
	ret

FollowerFlipFrame::
; 01:4862 - a = facing step; returns the frame to use. Species on the
; no-flip list use the unmirrored walking frame for both walking steps.
	push hl
	ld d, a
	ld a, [wFollowerFlipException]
	and a
	jr z, .done
	ld hl, OBJECT_SPRITE
	add hl, bc
	ld a, [hl]
	cp SPRITE_FOLLOWER
	jr nz, .done
	ld a, d
	cp FACING_STEP_UP_3
	jr nz, .not_up
	ld d, FACING_STEP_UP_1
	jr .done
.not_up
	cp FACING_STEP_DOWN_3
	jr nz, .done
	ld d, FACING_STEP_DOWN_1
.done
	ld a, d
	pop hl
	ret

; ------------------------------------------------------------------
; Graphics and palettes
; ------------------------------------------------------------------

FollowerReserveSprite::
; Called from AddMapSprites: keep a walking-sprite VRAM slot for the
; follower whenever one is selected (CC always reserved used-sprite slot 1).
	ld a, [wFollowerState]
	and a
	ret z
	ld hl, wUsedSprites + 2
	ld c, SPRITE_GFX_LIST_CAPACITY - 1
.loop
	ld a, [hl]
	cp SPRITE_FOLLOWER
	ret z
	and a
	jr z, .add
	inc hl
	inc hl
	dec c
	jr nz, .loop
	ret
.add
	ld [hl], SPRITE_FOLLOWER
	ret

GetFollowerSprite::
; 05:434B - resolve SPRITE_FOLLOWER for GetSprite.
; Returns de = graphics, b = h = bank, c = tile count, l = sprite type, carry.
	call FollowerGetGfxPointer
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld h, b
	ld c, 12
	ld l, WALKING_SPRITE
	scf
	ret

FollowerGetGfxPointer:
; hl = 3-byte bank/address entry for the follower's current appearance
	ld a, [wFollowerPartyIndex]
	cp FOLLOWER_BALL_GFX
	jr z, .ball
	ld a, [wPartyCount]
	and a
	jr z, .ball
	ld a, [wFollowerState]
	and a
	jr z, .ball
	cp FOLLOWER_IN_BALL + 1
	jr nc, .ball
	ld a, [wFollowerSpriteOverride]
	and a
	jr nz, .override
	ld a, [wFollowerPartyIndex]
	push af
	call FollowerGetSpeciesIndex
	pop af
	ld [wFollowerPartyIndex], a
	; Unown uses its form's sprite
	ld a, h
	cp HIGH(UNOWN)
	jr nz, .not_unown
	ld a, l
	cp LOW(UNOWN)
	jr z, .unown
.not_unown
	; Swinub that knows Whirlwind uses its alternate sprite
	push hl
	call FollowerCheckSwinubWhirlwind
	pop hl
	jr c, .swinub
.species
	dec hl
	ld b, h
	ld c, l
	ld hl, FollowerSpritePointers
	add hl, bc
	add hl, bc
	add hl, bc
	ret
.override
; a = species id from a script (e.g. Transform)
	call GetPokemonIndexFromID
	call FollowerClampSpeciesIndex
	jr .species
.ball
	ld hl, FollowerBallSpritePointer
	ret
.swinub
	ld hl, FollowerSwinubWhirlwindSpritePointer
	ret
.unown
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	ld hl, wPartyMon1DVs
	call GetPartyLocation
	predef GetUnownLetter
	ld a, [wUnownLetter]
	dec a
	ld c, a
	ld b, 0
	ld hl, FollowerUnownSpritePointers
	add hl, bc
	add hl, bc
	add hl, bc
	ret

FollowerGetOWPalette::
; a = PAL_OW_* for the follower's current appearance
	ld a, [wFollowerState]
	and a
	jr z, .ball
	cp FOLLOWER_IN_BALL + 1
	jr nc, .ball
	ld a, [wFollowerPartyIndex]
	cp FOLLOWER_BALL_GFX
	jr z, .ball
	push bc
	push de
	call FollowerGetSpeciesIndex
	dec hl
	ld de, FollowerPalettes
	add hl, de
	ld a, [hl]
	pop de
	pop bc
	ret
.ball
	ld a, PAL_OW_RED
	ret

FollowerReloadGfx::
; 7D:43EA + 7D:42F5 - reload the follower's tiles and palette in place
	ld hl, wUsedSprites
	ld c, SPRITE_GFX_LIST_CAPACITY
.loop
	ld a, [hli]
	cp SPRITE_FOLLOWER
	jr z, .found
	inc hl
	dec c
	jr nz, .loop
	jr .palette
.found
	ldh [hUsedSpriteIndex], a
	ld a, [hl]
	ldh [hUsedSpriteTile], a
	farcall GetUsedSprite
.palette
	call FollowerGetObjectStruct
	ret c
	call FollowerGetOWPalette
	ld d, a
	ld hl, OBJECT_PALETTE
	add hl, bc
	ld a, [hl]
	and $ff ^ PALETTE_MASK
	or d
	ld [hl], a
	ld hl, wMapObjects + FOLLOWER_MAPOBJ * OBJECT_LENGTH + MAPOBJECT_COLOR
	call FollowerGetMapObjectColor
	ld [hl], a
	ret

FollowerShowBall::
; switch the follower's sprite to its ball (used by the recall animation)
	ld a, FOLLOWER_BALL_GFX
	ld [wFollowerPartyIndex], a
	call FollowerClearYOffset
	jp FollowerReloadGfx

FollowerShowSpecies::
	call FollowerDecodeIndex
	jp FollowerReloadGfx

; ------------------------------------------------------------------
; Movement mode changes (Surf, Bicycle) and transitions
; ------------------------------------------------------------------

FollowerPendingUpdate::
; 7D:4511 - called from OWPlayerInput while the player is ready for input
	ld a, [wFollowerState]
	and a
	ret z
	ld a, [wFollowerSurfSlot]
	and a
	ret z
	cp FOLLOWER_SURF_RESELECT
	jr nz, .update
	call FollowerRestoreAfterPartyChange
.update
	ld a, FOLLOWER_PENDING_SURF_LAND
	ld [wFollowerPartyIndex], a
FollowerPendingRelease:
; 7D:4527 - a = marker; release, then play the matching sound
	push af
	call FollowerRelease
	ld a, [wScriptVar]
	and a
	jr z, .fail
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	inc a
	ld b, a
	ld a, [wFollowerSurfSlot]
	cp b
	jr z, .surfer
	ld a, -1
	ld [wFollowerSurfSlot], a
.surfer
	call FollowerReloadGfx
	ld a, [wFollowerSurfSlot]
	ld de, SFX_BALL_POOF
	cp -1
	jr z, .got_sfx
	ld de, SFX_UNKNOWN_63
.got_sfx
	pop af
	cp FOLLOWER_PENDING_SILENT
	jr z, .silent
	call PlaySFX
.silent
	xor a
	ld [wFollowerSurfSlot], a
	call FollowerSetInvisible
	jp FollowerReloadGfx
.fail
	pop af
	ret

FollowerSetSurfUser::
; 7D:4509 - remember which party member is surfing (wCurPartyMon)
	ld a, [wCurPartyMon]
	inc a
	ld [wFollowerSurfSlot], a
	ret

FollowerChooseSurfUser::
; 03:502C - if the follower knows Surf, it carries the player
	ld a, [wFollowerState]
	and a
	ret z
	cp FOLLOWER_IN_BALL + 1
	ret nc
	call FollowerKnowsSurf
	ret c
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	ld [wCurPartyMon], a
	ret

FollowerIsFieldMoveUser::
; 7D:443A - wScriptVar = TRUE if the follower is walking and is the party
; member using the field move (wCurPartyMon)
	ld a, [wFollowerState]
	and a
	jr z, .no
	cp FOLLOWER_IN_BALL + 1
	jr nc, .no
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	ld b, a
	ld a, [wCurPartyMon]
	cp b
	jr nz, .no
	ld a, TRUE
	ld [wScriptVar], a
	ret
.no
	xor a
	ld [wScriptVar], a
	ret

FollowerMarkModeChange::
; Bicycle scripts: release once the movement mode has changed back
	ld a, FOLLOWER_SURF_MODE_CHANGED
	ld [wFollowerSurfSlot], a
	ret

FollowerStateToScriptVar::
; readmem replacement: wScriptVar = 0 none, 1 walking, 2 in ball
	ld a, [wFollowerState]
	and a
	jr z, .set
	cp FOLLOWER_IN_BALL + 1
	ld a, 1
	jr c, .set
	inc a
.set
	ld [wScriptVar], a
	ret

FollowerIsUnderPlayer::
; 7D:4CFF - wScriptVar = TRUE if the follower stands on the player's tile
	call FollowerGetObjectStruct
	jr c, .no
	ld hl, OBJECT_NEXT_MAP_X
	add hl, bc
	ld a, [wPlayerStandingMapX]
	cp [hl]
	jr nz, .no
	inc hl
	ld a, [wPlayerStandingMapY]
	cp [hl]
	jr nz, .no
	ld a, TRUE
	ld [wScriptVar], a
	ret
.no
	xor a
	ld [wScriptVar], a
	ret

FollowerBuildMoveUnderPlayer::
; 7D:4A5C - fill wMovementBuffer with the steps that put the follower on the
; player's tile. wScriptVar = TRUE if a hop was used instead of a step.
	xor a
	ld [wScriptVar], a
	ld a, FOLLOWER_MAPOBJ
	call InitMovementBuffer
	ld a, [wFollowerPartyIndex]
	push af
	call FollowerDirectionToPlayer
	jr c, .hop
	ld a, [wFollowerPartyIndex]
	cp -1
	jr z, .none
	ld b, a
	pop af ; requested speed: 0 slow, 1 normal, 2 fast
	ld c, movement_step
	dec a
	jr z, .got_speed
	ld c, movement_big_step
	dec a
	jr z, .got_speed
	ld c, movement_slow_step
.got_speed
	ld a, b
	add c
	call AppendToMovementBuffer
	jr .end
.none
	pop af
	jr .end
.hop
	ld a, [wFollowerPartyIndex]
	add movement_jump_step
	call AppendToMovementBuffer
	pop af
	ld a, TRUE
	ld [wScriptVar], a
.end
	call FollowerAppendFaceLikePlayer
	ld a, movement_step_end
	jp AppendToMovementBuffer

FollowerAppendFaceLikePlayer:
; 7D:4B23
	ld a, [wPlayerStruct + OBJECT_FACING]
	rrca
	rrca
	and %11
	add movement_turn_head
	jp AppendToMovementBuffer

FollowerBuildReposition::
; 7D:4C8B - step the follower out from under the player to a free tile.
; wScriptVar = TRUE if a step was queued.
	ld a, FOLLOWER_MAPOBJ
	call InitMovementBuffer
	ld a, [wPlayerStruct + OBJECT_FACING]
	rrca
	rrca
	and %11
	inc a
	ld [wFollowerSceneDirection], a
	call FollowerFindFreeNeighbor
	jr c, .none
	ld a, [wPlayerStandingMapX]
	cp d
	ld a, LEFT
	jr nc, .x_done
	ld a, RIGHT
.x_done
	jr nz, .got
	ld a, [wPlayerStandingMapY]
	cp e
	ld a, UP
	jr nc, .got
	ld a, DOWN
.got
	add movement_step
	call AppendToMovementBuffer
	ld a, TRUE
	jr .end
.none
	xor a
.end
	ld [wScriptVar], a
	ld a, movement_step_end
	jp AppendToMovementBuffer

FollowerCaptureSceneDirection::
; 7D:4DF1 - remember where the follower stands relative to the player so a
; scene can put it back on the same side afterwards
	xor a
	ld [wFollowerSceneDirection], a
	call FollowerIsOut
	ret nc
	call FollowerGetObjectStruct
	ret c
	ld hl, OBJECT_NEXT_MAP_Y
	add hl, bc
	ld a, [wPlayerStruct + OBJECT_NEXT_MAP_Y]
	cp [hl]
	ld a, DOWN
	jr c, .set
	ld a, UP
	jr nz, .set
	dec hl
	ld a, [wPlayerStruct + OBJECT_NEXT_MAP_X]
	cp [hl]
	ld a, RIGHT
	jr c, .set
	ld a, LEFT
.set
	xor 1 ; FollowerFindFreeNeighbor starts opposite the stored direction
	inc a
	ld [wFollowerSceneDirection], a
	ret

; ------------------------------------------------------------------
; Map setup commands
; ------------------------------------------------------------------

FollowerMapSetupPlace::
; before objects are loaded: put the follower on the player's tile, or one
; tile behind after a map connection (CC map setup commands $2E/$2F)
	call FollowerWriteMapObject
	call FollowerHasMapObject
	ret nc
	call FollowerIsOut
	ret nc
	ldh a, [hMapEntryMethod]
	cp MAPSETUP_CONNECTION
	jp z, FollowerPlaceBehindPlayer
	jp FollowerCopyPlayerCoords

FollowerMapSetupFinish::
; after objects are loaded (CC map setup commands $33/$31/$32/$34)
	call FollowerHasMapObject
	ret nc
	call FollowerSpawn
	call FollowerIsOut
	ret nc
	ldh a, [hMapEntryMethod]
	cp MAPSETUP_CONNECTION
	jr z, .connection
	call FollowerSetInvisible
	call FollowerInitHoverOffset
	jp FollowerFaceLikePlayer
.connection
	call FollowerInitHoverOffset
	jp FollowerClearInitCoords

FollowerMapSetupContinue::
; CC map setup command $38
	call FollowerValidateSlot
	call FollowerSnapshotParty
	jp FollowerRefreshAttributes

FollowerMapSetupReload::
; CC map setup command $30
	call FollowerRestoreAfterPartyChange
	jp FollowerRecheckAfterReload

; ------------------------------------------------------------------
; Happiness from walking together (7D:43F1)
; ------------------------------------------------------------------

FollowerStepHappiness::
	ld hl, wFollowerStepParity
	ld a, [hl]
	inc a
	and 1
	ld [hl], a
	ret nz
	call FollowerIsOut
	ret nc
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	ld hl, wPartyMon1Happiness
	call GetPartyLocation
	ld a, [hl]
	cp -1
	ret z
	inc a
	ld [hl], a
	ret

; ------------------------------------------------------------------
; Battle (7D:4E59 / 7D:4E75)
; ------------------------------------------------------------------

FollowerIsBattleMon::
; 7D:4E59 - carry if the walking follower is wCurBattleMon
	call FollowerIsOut
	ret nc
	call FollowerDecodeIndex
	ld a, [wCurBattleMon]
	ld b, a
	ld a, [wFollowerPartyIndex]
	cp b
	jr nz, .no
	scf
	ret
.no
	and a
	ret

FollowerBattleSendOut::
; 0F:5C63 - send out the player's mon. The follower walks in from the left
; edge (0F:6F18) instead of coming out of a Poke Ball; every other mon uses
; the normal ball animation.
	call FollowerIsBattleMon
	jr nc, .ball
	ld hl, wTileMap + 6 * SCREEN_WIDTH ; hlcoord 0, 6
	ld c, 0
.frame
	inc c
	ld a, c
	cp 9
	ret z
	xor a
	ldh [hBGMapMode], a
	ldh [hBGMapThird], a
	ld d, $31 + 5 * 6 ; rightmost column of the 6x6 back pic
	push bc
	push hl
.column
	call FollowerBattlePicColumn
	dec hl
	ld a, d
	sub 6
	ld d, a
	dec c
	jr nz, .column
	ld a, 1
	ldh [hBGMapMode], a
	ld c, 2
	call DelayFrames
	pop hl
	pop bc
	inc hl
	jr .frame

.ball
	ld de, ANIM_SEND_OUT_MON
	jp FollowerPlayBattleAnim

FollowerBattleRecall::
; 0F:5E08 - recall the player's mon: the follower walks off to the left
; (0F:6F69); every other mon returns to its Poke Ball.
	call FollowerIsBattleMon
	jr nc, .ball
	ld hl, wTileMap + 6 * SCREEN_WIDTH + 7 ; hlcoord 7, 6
	ld c, 9
.frame
	dec c
	ld a, c
	and a
	ret z
	xor a
	ldh [hBGMapMode], a
	ldh [hBGMapThird], a
	ld d, $31 + 5 * 6
	push bc
	push hl
.column
	call FollowerBattlePicColumn
	dec hl
	ld a, d
	sub 6
	ld d, a
	dec c
	jr nz, .column
	ld a, 1
	ldh [hBGMapMode], a
	ld c, 2
	call DelayFrames
	pop hl
	pop bc
	dec hl
	call FollowerBattleClearColumn
	jr .frame

.ball
	ld de, ANIM_RETURN_MON
FollowerPlayBattleAnim:
	ld a, e
	ld [wFXAnimID], a
	ld a, d
	ld [wFXAnimID + 1], a
	call WaitBGMap
	predef_jump PlayBattleAnim

FollowerBattlePicColumn:
; 0F:6F44 - draw one 6-tile column of the back pic at hl, starting with tile
; d; tiles left of the pic ($31) are blank
	push hl
	push de
	push bc
	ld e, 6
.loop
	ld a, d
	cp $31
	jr nc, .tile
	ld a, " "
.tile
	ld [hl], a
	ld bc, SCREEN_WIDTH
	add hl, bc
	inc d
	dec e
	jr nz, .loop
	pop bc
	pop de
	pop hl
	ret

FollowerBattleClearColumn:
; 0F:6FB0 - blank the column right of hl
	push hl
	push de
	push bc
	ld e, 6
	inc hl
.loop
	ld [hl], " "
	ld bc, SCREEN_WIDTH
	add hl, bc
	dec e
	jr nz, .loop
	pop bc
	pop de
	pop hl
	ret

; ------------------------------------------------------------------
; Party menu marker (14:4236)
; ------------------------------------------------------------------

DEF FOLLOWER_MARKER_TILE      EQU $72 ; unused glyphs in the party menu font
DEF FOLLOWER_BALL_MARKER_TILE EQU $74

FollowerDrawPartyMarkers::
; Mark the follower in the party menu: a paw print while it walks with the
; player, a small Poke Ball while it is in its ball.
	ld a, [wPartyCount]
	and a
	ret z
	ld de, FollowerMarkerGFX
	ld hl, vTiles2 tile FOLLOWER_MARKER_TILE
	lb bc, BANK(FollowerMarkerGFX), 1
	call Get2bpp
	ld de, FollowerBallMarkerGFX
	ld hl, vTiles2 tile FOLLOWER_BALL_MARKER_TILE
	lb bc, BANK(FollowerBallMarkerGFX), 1
	call Get2bpp
	ld a, -1
	ld [wFollowerPartyIndex], a
	ld a, [wFollowerState]
	and a
	call nz, FollowerDecodeIndex
	ld hl, wTileMap + 2 * SCREEN_WIDTH + 4 ; hlcoord 4, 2
	ld a, [wPartyCount]
	ld c, a
	ld b, 0
.loop
	ld a, [wFollowerPartyIndex]
	cp b
	ld a, " "
	jr nz, .place
	push hl
	call FollowerIsInBall
	pop hl
	ld a, FOLLOWER_MARKER_TILE
	jr nc, .place
	ld a, FOLLOWER_BALL_MARKER_TILE
.place
	ld [hl], a
	ld de, 2 * SCREEN_WIDTH
	add hl, de
	inc b
	dec c
	jr nz, .loop
	call FollowerDecodeIndex
	ret

FollowerMarkerGFX:
; paw print
	db %01100110, %01100110
	db %01100110, %01100110
	db %00000000, %00000000
	db %00011000, %00011000
	db %00111100, %00111100
	db %01111110, %01111110
	db %01111110, %01111110
	db %00100100, %00100100

FollowerBallMarkerGFX:
; Poke Ball
	db %00111100, %00111100
	db %01111110, %01111110
	db %11111111, %11111111
	db %10011001, %10011001
	db %10100101, %10100101
	db %10000001, %10000001
	db %01000010, %01000010
	db %00111100, %00111100

INCLUDE "engine/overworld/follower_movement.asm"
INCLUDE "engine/overworld/follower_scripts.asm"
INCLUDE "data/follower/species_lists.asm"
