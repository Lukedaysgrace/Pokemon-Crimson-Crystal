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
; 7D:42CA + 13:5C85 - carry (and in-ball state) on zero HP, sleep,
; or an Egg (Eggs taken out of the PC have HP in this hack)
	ld a, [wFollowerPartyIndex]
	call FollowerSlotIsEgg
	jr z, .blocked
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

FollowerRecallIfUnhealthy::
	call FollowerIsOut
	ret nc
	call FollowerDecodeIndex
	call FollowerCheckHealth
	ret nc
	jp FollowerRemoveObject

FollowerSlotIsEgg:
; a = party slot: z if it holds an Egg (clobbers bc and hl)
	ld c, a
	ld b, 0
	ld hl, wPartySpecies
	add hl, bc
	ld a, [hl]
	cp EGG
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
	call FollowerMapSlotAvailable
	ret nc
	ld a, [wMapObjects + FOLLOWER_MAPOBJ * OBJECT_LENGTH + MAPOBJECT_MOVEMENT]
	cp SPRITEMOVEDATA_PARTY_FOLLOWER
	jr z, .yes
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

FollowerMapSlotAvailable:
	ld a, [wCurMapObjectEventCount]
	cp FOLLOWER_MAPOBJ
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
	call FollowerMapSlotAvailable
	ccf
	ret c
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
	ld a, [wFollowerSuppress]
	cp FOLLOWER_SUPPRESS_CONTEST
	jr nz, .not_contest
	; the follower is sitting out a contest: keep it until the party is back
	ld de, SFX_WRONG
	jp PlaySFX
.not_contest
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
	; an Egg can't walk with the player
	ld a, [wMenuCursorY]
	dec a
	call FollowerSlotIsEgg
	jr nz, .not_egg
	ld de, SFX_WRONG
	jp PlaySFX
.not_egg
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
	cp FOLLOWER_PENDING_LANDING
	jr nz, .not_landing
	call FollowerPlaceAfterLanding
	jr .placed
.not_landing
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
	call FollowerIsOut
	jp c, FollowerRefreshAttributes ; already walking, but may have evolved
	; Scripts such as the Battle Tower check the battle result after reloadmap.
	; FollowerRelease uses wScriptVar for its own placement result.
	ld a, [wScriptVar]
	push af
	ld a, FOLLOWER_PENDING_SILENT
	call FollowerPendingRelease
	pop af
	ld [wScriptVar], a
	ret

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
	; Continue normally keeps the saved object structs. Remove the sprite
	; too if the saved walking follower can no longer walk.
	jp FollowerRecallIfUnhealthy

; ------------------------------------------------------------------
; Party changes (deposit, release, trades, reordering)
; ------------------------------------------------------------------

FollowerSnapshotParty::
; 7D:4101 - remember which party record is the follower. CC copied the whole
; record; this keeps a fingerprint of it (saved with the game) plus the party
; size, so a later change to the party can be told apart from an evolution.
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
	ld a, [wPartyCount]
	ld [hl], a
	ret
.clear
	xor a
	ld [wFollowerIdentity], a
	ret

FollowerGetIdentity:
; a = party slot: b = species, d = OT ID ^ DVs ^ caught data, e = shiny and
; gender flags, wFollowerIdentityScratch = personality (ball and ability).
; Crimson gives every mon perfect DVs, so the DVs alone can't tell two of the
; player's own mons apart; none of these change when a mon evolves.
	push af
	ld c, a
	ld b, 0
	ld hl, wPartySpecies
	add hl, bc
	ld a, [hl]
	ld [wFollowerIdentityScratch + 1], a
	pop af
	ld hl, wPartyMon1
	call GetPartyLocation
	ld d, h
	ld e, l
	ld hl, MON_ID
	add hl, de
	ld a, [hli]
	xor [hl]
	ld hl, MON_DVS
	add hl, de
	xor [hl]
	inc hl
	xor [hl]
	ld hl, MON_CAUGHTDATA
	add hl, de
	xor [hl]
	inc hl
	xor [hl]
	ld c, a
	ld hl, MON_PERSONALITY
	add hl, de
	ld a, [hl]
	ld [wFollowerIdentityScratch], a
	ld hl, MON_UNUSED
	add hl, de
	ld e, [hl]
	ld d, c
	ld a, [wFollowerIdentityScratch + 1]
	ld b, a
	ret

FollowerMatchIdentity:
; a = party slot, c = 0 to compare everything, nonzero to skip the species:
; z if that party mon matches wFollowerIdentity
	push bc
	call FollowerGetIdentity
	pop hl
	ld a, l
	and a
	ld hl, wFollowerIdentity
	jr nz, .skip_species
	ld a, [hl]
	cp b
	ret nz
.skip_species
	inc hl
	ld a, [hli]
	cp d
	ret nz
	ld a, [hli]
	cp e
	ret nz
	ld a, [wFollowerIdentityScratch]
	cp [hl]
	ret

FollowerFindSnapshot:
; 7D:4126 - a = party slot matching wFollowerIdentity; carry if found
	ld a, [wPartyCount]
.loop
	dec a
	cp -1
	jr z, .none
	push af
	ld c, 0
	call FollowerMatchIdentity
	jr z, .found
	pop af
	jr .loop
.found
	pop af
	scf
	ret
.none
	and a ; a = -1: clears carry
	ret

FollowerSlotStillValid:
; carry if wFollowerPartyIndex is inside the party
	ld a, [wPartyCount]
	ld b, a
	ld a, [wFollowerPartyIndex]
	cp b
	ret

FollowerRestoreAfterPartyChange::
; 7D:416A + 7D:4148 - find the follower again after the party changed
	ld a, [wFollowerState]
	and a
	ret z
	call FollowerDecodeIndex
	ld a, [wFollowerIdentity]
	and a
	jr z, .fallback
; still in its slot? With the party size unchanged it may also have evolved
; there (new species, everything else the same).
	call FollowerSlotStillValid
	jr nc, .search
	ld c, 0
	ld a, [wPartyCount]
	ld hl, wFollowerIdentity + 4
	cp [hl]
	jr nz, .check_slot
	inc c
.check_slot
	ld a, [wFollowerPartyIndex]
	call FollowerMatchIdentity
	jp z, FollowerSnapshotParty
.search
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
	call FollowerSlotStillValid
	jp c, FollowerSnapshotParty
	xor a
	ld [wFollowerState], a
	ld [wFollowerIdentity], a
	jp FollowerRemoveObject

FollowerCheckPartyChanged:
; Catch changes such as evolution and new party members when the player
; gets control back. Explicit swaps and removals track the actual slot,
; since two party members can have the same fingerprint.
	ld a, [wFollowerState]
	and a
	ret z
	ld a, [wFollowerSuppress]
	cp FOLLOWER_SUPPRESS_CONTEST
	ret z ; its slot is only hidden until the contest gives the party back
	call FollowerDecodeIndex
	ld a, [wFollowerIdentity]
	and a
	jr z, .changed ; no snapshot yet
	ld a, [wPartyCount]
	ld hl, wFollowerIdentity + 4
	cp [hl]
	jr nz, .changed
	call FollowerSlotStillValid
	jr nc, .changed
	ld a, [wFollowerPartyIndex]
	ld c, 0
	call FollowerMatchIdentity
	ret z
.changed
	call FollowerIsOut
	push af
	call FollowerRestoreAfterPartyChange
	pop af
	ret nc ; it was in its ball: nothing on the map to redraw
	ld a, [wFollowerState]
	and a
	ret z ; gone (FollowerRestoreAfterPartyChange removed the object)
	call FollowerDecodeIndex
	call FollowerCheckHealth
	jp c, FollowerRemoveObject ; the mon now in the slot can't walk
	call FollowerRefreshAttributes
	call FollowerReloadGfx
	jp FollowerCommitColors

FollowerContestDropOff::
; ContestDropOffMons is about to hide every party mon but the first for the
; Bug-Catching or fishing contest. A follower further down the party sits the
; contest out in its ball instead of being forgotten, and FollowerContestReturn
; sends it back out afterwards. The lead takes part, so it keeps following.
	ld a, [wFollowerState]
	and a
	ret z
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	and a
	ret z
	call FollowerSnapshotParty
	call FollowerRemoveObject
	call FollowerSetInBall
	ld a, FOLLOWER_SUPPRESS_CONTEST
	ld [wFollowerSuppress], a
	ret

FollowerContestReturn::
; ContestReturnMons gave the party back: FollowerSceneRelease sends the
; follower out again once the player has control
	ld a, [wFollowerSuppress]
	cp FOLLOWER_SUPPRESS_CONTEST
	ret nz
	ld a, FOLLOWER_SUPPRESS_SCENE
	ld [wFollowerSuppress], a
	ret

FollowerCommitColors:
; FollowerApplyColors, then copy the slot's colors 1-3 straight to the
; on-screen palettes (no map palette reload is coming to do it)
	call FollowerApplyColors
	ld a, [wFollowerColorSlot]
	and FOLLOWER_COLOR_SLOT_MASK
	ret z
	dec a
	add a
	add a
	add a
	add 1 * PAL_COLOR_SIZE
	ld e, a
	ld d, 0
	ld hl, wOBPals1
	add hl, de
	push hl
	ld hl, wOBPals2
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld c, 3 * PAL_COLOR_SIZE
.copy
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .copy
	pop af
	ldh [rSVBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

FollowerPartyMonRemoved::
; Day Care and trades close the gap left by wCurPartyMon directly.
	ld a, [wCurPartyMon]
	inc a
	ld c, a
	ld b, TRUE
	jr FollowerPartySlotCleared.check

FollowerPartySlotCleared::
; c = one-based slot. The PC has already shifted any later slots via swaps.
	ld b, FALSE
.check
	ld a, [wFollowerState]
	and a
	ret z
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	inc a
	cp c
	ret c
	jr z, .dismiss
	ld a, b
	and a
	ret z
	ld hl, wFollowerState
	dec [hl] ; preserve the walking/in-ball distinction
	ret
.dismiss
	xor a
	ld [wFollowerState], a
	ld [wFollowerIdentity], a
	jp FollowerRemoveObject

FollowerSwapPartyMons::
; 7D:4206 + 7D:41E6 - party mons b and c (zero-based) were swapped
	ld a, [wFollowerSurfSlot]
	dec a ; stored as a one-based slot (or a marker outside the party)
	call .swapped_slot
	inc a
	ld [wFollowerSurfSlot], a
	ld a, [wFollowerState]
	and a
	ret z
	push bc
	call FollowerDecodeIndex
	pop bc
	ld a, [wFollowerPartyIndex]
	call .swapped_slot
	ret nc
	ld [wFollowerPartyIndex], a
	ld a, [wFollowerState]
	cp FOLLOWER_IN_BALL + 1
	push af
	call FollowerSetActive
	pop af
	call nc, FollowerSetInBall
	jp FollowerSnapshotParty

.swapped_slot
; Carry if a was one of the swapped slots, with a = its new slot.
	cp b
	jr z, .to_c
	cp c
	jr z, .to_b
	and a
	ret
.to_b
	ld a, b
	scf
	ret
.to_c
	ld a, c
	scf
	ret

; ------------------------------------------------------------------
; Placement beside the player (7D:4C73 / 7D:4D27)
; ------------------------------------------------------------------

FollowerPlaceAfterLanding:
; the player just stepped out of the water. The Surf user appears in the water
; behind the player (it carried the player ashore) and follows onto land; any
; other follower comes out of its ball on land beside the player.
; a = $f2 if no free tile was found (it then waits hidden under the player)
	ld a, [wFollowerPartyIndex]
	inc a
	ld b, a
	ld a, [wFollowerSurfSlot]
	cp b
	jr nz, FollowerPlaceBesidePlayer
	; Only when the tile behind the player is the water just left. After a
	; whiteout (or any warp) the Surf user is still remembered, and the tile
	; behind the player may be a wall, a counter or an NPC.
	ld a, [wPlayerStepDirection]
	cp NUM_DIRECTIONS
	jr nc, FollowerPlaceBesidePlayer ; STANDING has no tile behind the step
	xor 1 ; behind the player
	ld c, a
	ld b, 0
	ld hl, wTileDown ; wTileDown, wTileUp, wTileLeft, wTileRight
	add hl, bc
	ld a, [hl]
	call GetTileCollision
	cp WATERTILE
	jr nz, FollowerPlaceBesidePlayer
	; A swimmer can start moving into the vacated tile on the frame the
	; player lands. Apply the same occupancy and edge checks as on land.
	call FollowerFindFreeNeighbor.CheckDirection
	jr nc, FollowerPlaceBesidePlayer.place

FollowerPlaceBesidePlayer:
; a = $f2 if no free tile was found
	call FollowerFindFreeNeighbor
	jr c, .fail
.place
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
; d, e = a walkable tile next to the player: behind first, then either side,
; and in front only as a last resort (the player's next step would walk
; straight through it). Carry if none of the four neighbors is free.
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
	ld b, a
	ld c, 0
.try
; direction xor 1 (opposite), 2 and 3 (the two sides), then 0 (the same way)
	ld a, c
	inc a
	and %11
	xor b
	push bc
	call .TryDirection
	pop bc
	ret nc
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
.CheckDirection:
; bc = direction of a tile with suitable terrain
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
	call FollowerGetSpeciesIndex
	ld de, FollowerHoverSpecies
	jr FollowerSpeciesInList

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

FollowerKnowsMove:
; 7D:44E1 - de = 16-bit move index: nc if the follower knows that move,
; carry otherwise. Party moves hold 8-bit table IDs, so each one is turned
; back into its 16-bit index before comparing.
	ld a, [wFollowerPartyIndex]
	push af
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	ld hl, wPartyMon1Moves
	call GetPartyLocation
	ld b, NUM_MOVES
.loop
	ld a, [hli]
	push hl
	call GetMoveIndexFromID ; preserves bc and de
	ld a, h
	cp d
	jr nz, .compared
	ld a, l
	cp e
.compared
	pop hl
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
	call FollowerGetObjectStruct
	ret c
	; FollowerRefreshAttributes already classified the species. A nonzero
	; value also covers the frames spent rising away from a water edge.
	ld hl, OBJECT_FOLLOWER_HOVER
	add hl, bc
	ld a, [hl]
	and a
	ret z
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
	call FollowerMapSlotAvailable
	ret nc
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
	; exact Crystal Clear colors, when this map lends the follower a slot
	ld a, [wFollowerColorSlot]
	and FOLLOWER_COLOR_SLOT_MASK
	jr z, .closest
	push af
	call FollowerGetColorsPointer
	pop bc
	jr c, .closest
	ld a, b
	dec a
	pop de
	pop bc
	ret
.closest
	call FollowerIsShiny
	push af
	call FollowerGetSpeciesIndex
	dec hl
	pop af
	ld de, FollowerPalettes
	jr nc, .got_table
	ld de, FollowerShinyPalettes
.got_table
	add hl, de
	ld a, [hl]
	pop de
	pop bc
	ret
.ball
	ld a, PAL_OW_RED
	ret

; ------------------------------------------------------------------
; Exact Crystal Clear colors (CC 02:7A2B-02:7A58 keep OBJ palette 1 for the
; follower). Crimson uses all eight OBJ palettes across the game, so each map
; lends the follower one that nothing on it uses; otherwise the follower uses
; its closest PAL_OW_* (FollowerPalettes).
; ------------------------------------------------------------------

FollowerLoadMapRoofPaletteAndColors::
; the last step of LoadMapPals (bank 2 is full), after every map-specific
; OBJ palette override has been applied to wOBPals1
	farcall LoadMapRoofPalette
	call FollowerChooseColorSlot
	call FollowerApplyColors
	jp FollowerRefreshPalette

FollowerScanMapColorFlags:
; at map setup: note which spare OBJ slots this map can't lend the follower
	xor a
	ld [wFollowerColorSlot], a
	ld a, [wMapTileset]
	cp TILESET_POKECENTER ; healing machine
	call z, .NoTree
	cp TILESET_POKECOM_CENTER ; Goldenrod's Pokemon Center
	call z, .NoTree
	ld hl, FollowerNoTreeMaps
	call .InMapList
	call c, .NoTree
	ld hl, FollowerNoRockMaps
	call .InMapList
	jr nc, .scan
	ld hl, wFollowerColorSlot
	set FOLLOWER_NO_ROCK_F, [hl]
.scan
; look for tall grass, Cut trees and puddles anywhere on the map
	ld a, [wMapWidth]
	add 6
	ld e, a
	ld d, 0
	ld hl, wOverworldMapBlocks + 3
	add hl, de
	add hl, de
	add hl, de
	ld a, [wMapHeight]
	and a
	ret z
	ld b, a
.row
	push hl
	ld a, [wMapWidth]
	ld c, a
.block
	push bc
	push hl
	ld l, [hl]
	ld h, 0
	add hl, hl
	add hl, hl
	ld a, [wTilesetCollisionAddress]
	ld c, a
	ld a, [wTilesetCollisionAddress + 1]
	ld b, a
	add hl, bc
	ld c, 4
.collision
	ld a, [wTilesetCollisionBank]
	call GetFarByte
	inc hl
	cp COLL_PUDDLE
	jr z, .puddle
	cp COLL_TALL_GRASS
	jr z, .tree
	cp COLL_LONG_GRASS
	jr z, .tree
	cp COLL_TALL_GRASS_10
	jr z, .tree
	cp COLL_LONG_GRASS_1C
	jr z, .tree
	cp COLL_CUT_TREE
	jr z, .tree
	cp COLL_CUT_TREE_1A
	jr nz, .next_collision
.tree
	call .NoTree
	jr .next_collision
.puddle
	push hl
	ld hl, wFollowerColorSlot
	set FOLLOWER_NO_BLUE_F, [hl]
	pop hl
.next_collision
	dec c
	jr nz, .collision
	pop hl
	pop bc
	inc hl
	dec c
	jr nz, .block
	pop hl
	add hl, de
	dec b
	jr nz, .row
	ret

.NoTree:
	push hl
	ld hl, wFollowerColorSlot
	set FOLLOWER_NO_TREE_F, [hl]
	pop hl
	ret

.InMapList:
; carry if the current map is in the map_id list at hl (ends with -1)
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
.list_loop
	ld a, [hli]
	cp -1
	ret z
	cp b
	ld a, [hli]
	jr nz, .list_loop
	cp c
	jr nz, .list_loop
	scf
	ret

FollowerNoTreeMaps:
; healing machines outside Pokemon Centers
	map_id ELMS_LAB
	map_id HALL_OF_FAME
	db -1

FollowerNoRockMaps:
; the Wishing Star event repaints the rock slot
	map_id ECRUTEAK_CITY
	map_id MOUNT_MOON_SQUARE
	db -1

FollowerChooseColorSlot:
; wFollowerColorSlot = an OBJ slot (+ 1) that nothing on this map uses, or 0
	ld a, [wFollowerColorSlot]
	ld e, a
	and $ff ^ FOLLOWER_COLOR_SLOT_MASK
	ld [wFollowerColorSlot], a
	call FollowerMapSlotAvailable
	ret nc
	ld d, 1 << PAL_OW_SILVER ; shadows, emotes, boulder dust and weather
	bit FOLLOWER_NO_TREE_F, e
	jr z, .tree_ok
	set PAL_OW_TREE, d
.tree_ok
	bit FOLLOWER_NO_BLUE_F, e
	jr z, .blue_ok
	set PAL_OW_BLUE, d
.blue_ok
	bit FOLLOWER_NO_ROCK_F, e
	jr z, .rock_ok
	set PAL_OW_ROCK, d
.rock_ok
	; weather particles borrow an OBJ slot of their own: snow and rain the
	; silver one reserved above, sand the brown one, petals the pink one
	ldh a, [hCurWeather]
	cp OW_WEATHER_SANDSTORM
	jr nz, .not_sand
	set PAL_OW_BROWN, d
.not_sand
	cp OW_WEATHER_CHERRY_BLOSSOMS
	jr nz, .weather_ok
	set PAL_OW_PINK, d
.weather_ok
	; glassy ponds mirror the clouds in the pink one (RenderPondReflections)
	farcall IsGlassyPondMap
	jr nc, .pond_ok
	set PAL_OW_PINK, d
.pond_ok
	; The Battle Tower loads a new opponent after the map palettes are set.
	; Keep the trainer colors available throughout the streak.
	ld a, [wMapGroup]
	cp GROUP_BATTLE_TOWER_BATTLE_ROOM
	jr nz, .player_color
	ld a, [wMapNumber]
	cp MAP_BATTLE_TOWER_BATTLE_ROOM
	jr nz, .player_color
	ld a, d
	or (1 << PAL_OW_BLUE) | (1 << PAL_OW_GREEN) | (1 << PAL_OW_BROWN) | (1 << PAL_OW_PURPLE)
	ld d, a
.player_color
; Protect the walking player's colors even when Surfing Pikachu is on
; screen. Dismounting changes sprites without reloading the map palettes.
	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	ld a, SPRITE_GOLD
	jr z, .player
	ld a, SPRITE_LYRA
.player
	call GetSpritePalette
	call .Mark
; every object on this map (shown or not)
	ld bc, wMapObjects + OBJECT_LENGTH
	ld e, FOLLOWER_MAPOBJ - 1
.object
	ld hl, MAPOBJECT_SPRITE
	add hl, bc
	ld a, [hl]
	and a
	jr z, .next_object
	ld hl, MAPOBJECT_COLOR
	add hl, bc
	ld a, [hl]
	and $f0
	jr z, .default_palette
	swap a
	jr .got_palette
.default_palette
	ld hl, MAPOBJECT_SPRITE
	add hl, bc
	ld a, [hl]
	call GetSpritePalette
.got_palette
	call .Mark
.next_object
	ld hl, OBJECT_LENGTH
	add hl, bc
	ld b, h
	ld c, l
	dec e
	jr nz, .object
; slots this map repainted (Shucks, the Dance Theatre, dark trees and rocks, ...)
	ld a, [wTimeOfDayPal]
	maskbits NUM_DAYTIMES
	ld hl, MapObjectPals
	ld bc, 8 palettes
	call AddNTimes
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld c, 0
.slot
	push de
	call .SlotRepainted
	pop de
	jr z, .next_slot
	ld a, c
	call .Bit
	or d
	ld d, a
.next_slot
	inc c
	ld a, c
	cp 8
	jr c, .slot
	pop af
	ldh [rSVBK], a
; pick the first free slot
	ld hl, .Order
.pick
	ld a, [hli]
	cp -1
	ret z
	ld e, a
	call .Bit
	and d
	jr nz, .pick
	ld a, e
	inc a
	ld hl, wFollowerColorSlot
	or [hl]
	ld [hl], a
	ret

.Order:
	; The recall ball and Surfing Pikachu always need PAL_OW_RED.
	db PAL_OW_BROWN, PAL_OW_GREEN, PAL_OW_PURPLE, PAL_OW_BLUE
	db PAL_OW_TREE, PAL_OW_ROCK, -1

.Mark:
	and PALETTE_MASK
	call .Bit
	or d
	ld d, a
	ret

.Bit:
; a = 1 << a
	push bc
	ld b, a
	inc b
	ld a, 1
.bit_loop
	dec b
	jr z, .bit_done
	add a
	jr .bit_loop
.bit_done
	pop bc
	ret

.SlotRepainted:
; nz if colors 1-3 of wOBPals1 slot c differ from this time of day's
; MapObjectPals at hl (color 0 is transparent for sprites; Flash darkness
; only changes that one in the people palettes)
	push hl
	ld a, c
	add a
	add a
	add a
	add 1 * PAL_COLOR_SIZE
	ld e, a
	ld d, 0
	add hl, de
	push hl
	ld hl, wOBPals1
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld b, 1 palettes - 1 * PAL_COLOR_SIZE
.compare
	ld a, BANK(MapObjectPals)
	call GetFarByte
	inc hl
	push hl
	ld h, a
	ld a, [de]
	inc de
	cp h
	pop hl
	jr nz, .repainted
	dec b
	jr nz, .compare
	pop hl
	xor a
	ret
.repainted
	pop hl
	or 1
	ret

FollowerApplyColors::
; load the follower's exact colors into its slot in wOBPals1
	ld a, [wFollowerState]
	and a
	ret z
	ld a, [wFollowerColorSlot]
	and FOLLOWER_COLOR_SLOT_MASK
	ret z
	dec a
	push af
	call FollowerGetColorsPointer
	jr c, .no_colors
	ld a, BANK(FollowerColors)
	call GetFarByte
	ld b, a
	inc hl
	ld a, BANK(FollowerColors)
	call GetFarByte
	ld c, a
	inc hl
	ld a, BANK(FollowerColors)
	call GetFarByte
	ld d, a
	inc hl
	ld a, BANK(FollowerColors)
	call GetFarByte
	ld e, a
	pop af
	push de
	push bc
	add a
	add a
	add a
	add 1 * PAL_COLOR_SIZE
	ld l, a
	ld h, 0
	ld bc, wOBPals1
	add hl, bc
	pop bc
	pop de
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld a, b
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	xor a ; color 3 is black
	ld [hli], a
	ld [hl], a
	pop af
	ldh [rSVBK], a
	ret
.no_colors
	pop af
	ret

FollowerGetColorsPointer:
; hl = the follower's two FollowerColors entries (shiny if it is shiny);
; carry if its species has none
	call FollowerIsShiny
	push af
	call FollowerGetSpeciesIndex
	dec hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, FollowerColors
	add hl, de
	pop af
	jr nc, .got
	ld de, 2 * PAL_COLOR_SIZE
	add hl, de
.got
	push hl
	ld bc, 4 << 8
.check
	ld a, BANK(FollowerColors)
	call GetFarByte
	inc hl
	or c
	ld c, a
	dec b
	jr nz, .check
	pop hl
	ld a, c
	and a
	ret nz ; carry is clear
	scf
	ret

FollowerIsShiny:
; carry if the follower's party mon is shiny (CC picks its shiny palette)
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	ld hl, wPartyMon1DVs
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld b, h
	ld c, l
	farcall CheckShininess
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
	jr FollowerRefreshPalette
.found
	ldh [hUsedSpriteIndex], a
	ld a, [hl]
	ldh [hUsedSpriteTile], a
	; copy the tiles with HDMA in one go: the default copy only moves eight
	; tiles per frame and freezes the overworld while it waits
	ld a, [wSpriteFlags]
	push af
	set SPRITEFLAGS_FAST_TRANSFER_F, a
	ld [wSpriteFlags], a
	farcall GetUsedSprite
	pop af
	ld b, a
	ld a, [wSpriteFlags]
	res SPRITEFLAGS_FAST_TRANSFER_F, a
	bit SPRITEFLAGS_FAST_TRANSFER_F, b
	jr z, .fast_done
	set SPRITEFLAGS_FAST_TRANSFER_F, a
.fast_done
	ld [wSpriteFlags], a
FollowerRefreshPalette:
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
; 7D:4511 - called from OWPlayerInput while the player is ready for input.
; Carry (a = PLAYEREVENT_MAPSCRIPT) if it queued a script to run.
	call FollowerCheckPartyChanged
	call FollowerSceneRelease
	ret c
	; a cutscene left it standing away from the player (it stepped out of
	; someone's way): it can't trail the player from there, so regroup
	call FollowerIsStray
	jr nc, .not_stray
	ld a, BANK(FollowerRegroupScript)
	ld hl, FollowerRegroupScript
	jp CallScript
.not_stray
	ld a, [wFollowerSurfSlot]
	and a
	jr nz, .try_landing
	; Medicine and the Pokemon Center can heal a follower without reloading
	; the map. Send it back out once the player has control again.
	call FollowerIsInBall
	ret nc
	call FollowerMapSlotAvailable
	jr nc, .no_release
	call FollowerDecodeIndex
	call FollowerCheckCanRelease
	jp nc, FollowerQueuePlacementRelease
.no_release
	and a
	ret

.try_landing
	call .surf_land
	jr .no_release

.surf_land
	; still surfing or riding: FollowerRelease would refuse, and the marker
	; below would be left behind for the Bicycle's get-off release to misread
	ld a, [wPlayerState]
	and a ; PLAYER_NORMAL
	ret nz
	; Nobody to bring back, or a Fly/Dig/Teleport arrival already released it
	; (those keep the marker): forget the marker. Releasing a walking follower
	; again would replay the ball sound, and a stale Surf user could later be
	; placed "behind" the player as if it had just carried them ashore.
	ld a, [wFollowerState]
	and a
	jr z, .forget_surf_slot
	call FollowerIsOut
	jr c, .forget_surf_slot
	ld a, [wFollowerSurfSlot]
	cp FOLLOWER_SURF_RESELECT
	jr nz, .update
	call FollowerRestoreAfterPartyChange
.update
	ld a, FOLLOWER_PENDING_LANDING
	call FollowerPendingRelease
	; If the follower is still unable to walk, a later recovery should use
	; normal placement and leave the earlier Surf user out of the decision.
.forget_surf_slot
	xor a
	ld [wFollowerSurfSlot], a
	ret

FollowerPendingRelease:
; 7D:4527 - a = marker; release, then play the matching sound
	ld [wFollowerPartyIndex], a ; FollowerRelease also uses this for placement
	push af
	call FollowerRelease
	ld a, [wScriptVar]
	and a
	jr z, .fail
	call FollowerReloadGfx ; refreshes both tiles and palette
	pop af
	cp FOLLOWER_PENDING_SILENT
	jp z, FollowerSetInvisible
	; Now walking, wFollowerState is the one-based party slot. The landing
	; caller clears wFollowerSurfSlot whether or not the release succeeded.
	ld a, [wFollowerState]
	ld hl, wFollowerSurfSlot
	cp [hl]
	ld de, SFX_BALL_POOF
	jr nz, .got_sfx
	ld de, SFX_UNKNOWN_63
.got_sfx
	jp PlaySFX
.fail
	pop af
	ret

; ------------------------------------------------------------------
; Cutscenes. CC's event scripts recall the follower before a scene walks the
; player around (or someone walks through it) and send it out again after.
; Crimson's scripts don't, so the script engine asks here first.
; ------------------------------------------------------------------

FollowerSceneCheckMovement::
; c = map object a script is about to move, b:de = its movement data.
; Carry if something has to happen to the follower first: de = the follower
; script to run before the movement. When the player is walked somewhere the
; follower simply trails along (FollowerSceneKeepUp), unless the walk would
; step back onto it, jump, or an NPC is trailing the player too: then it goes
; in its ball until the scene is over. Nobody walks through the follower:
; when another object's walk crosses its tile, it steps aside to a free tile
; off that path (or, with none, waits in its ball).
	call FollowerSceneCanRecall
	ret nc
	ld a, c
	cp FOLLOWER_MAPOBJ
	jp z, .no
	push bc
	push de
	call FollowerGetObjectStruct
	jp c, .pop_no
	ld hl, OBJECT_NEXT_MAP_X
	add hl, bc
	ld a, [hli]
	ld [wFollowerIdentityScratch], a
	ld a, [hl]
	ld [wFollowerIdentityScratch + 1], a
	pop hl ; movement data
	pop bc ; b = bank, c = object
	push bc
	push hl
	ld a, c
	call CheckObjectVisibility
	jp c, .pop_no
	ldh a, [hObjectStructIndexBuffer]
	ld e, a
	ld hl, OBJECT_NEXT_MAP_X
	add hl, bc
	ld a, [hli]
	ld d, [hl]
	ld h, e ; mover's object struct index
	ld e, d
	ld d, a ; (d, e) = mover's tile
	ld a, h
	pop hl
	pop bc
	and a ; the player's object struct
	jp z, .player

; another object: the leader the player is following can't reach the follower
	ld b, a
	ld a, [wObjectFollow_Follower]
	and a
	jr nz, .npc
	ld a, [wObjectFollow_Leader]
	cp b
	jp z, .no
.npc
	ld a, [wScriptBank]
	ld b, a
	push de
	push hl
	call .PathHits
	pop hl
	pop de
	jp nc, .no
; try the four tiles around the follower
	ld c, 0
.try
	push bc
	push de
	push hl
	ld a, c
	call .Candidate
	jr c, .next
	pop hl
	pop de
	pop bc
	push bc
	push de
	push hl
	call .PathHits
	jr c, .next
	pop hl
	pop de
	pop bc
	ld a, c
	add a
	ld e, a
	ld d, 0
	ld hl, FollowerSidestepScripts
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	scf
	ret
.next
	pop hl
	pop de
	pop bc
	inc c
	ld a, c
	cp NUM_DIRECTIONS
	jr nz, .try
	jr .recall

.player
	; it can only trail the player from right behind them
	push de
	push hl
	call FollowerIsStray
	pop hl
	pop de
	jr c, .recall
	ld a, [wScriptBank]
	ld b, a
	ld c, 64 ; give up on very long movements
	ld a, [wObjectFollow_Leader]
	and a ; not leading anyone
	jr nz, .trail_loop
	ld a, [wObjectFollow_Follower]
	inc a ; an NPC trails the player: it would want the follower's tiles
	jr nz, .any_step
.trail_loop
	call .GetStep
	jr c, .no
	jr z, .trail_loop
	cp movement_slow_jump_step
	jr nc, .recall ; the follower can't trail a scripted jump
	push hl
	ld h, d
	ld l, e
	call .Step
	call .HitsFollower ; walking back onto the follower
	jr c, .pop_recall
	ld a, h ; the follower takes the tile the player left
	ld [wFollowerIdentityScratch], a
	ld a, l
	ld [wFollowerIdentityScratch + 1], a
	pop hl
	jr .trail_loop

.any_step
	call .GetStep
	jr c, .no
	jr z, .any_step
	jr .recall

.pop_recall
	pop hl
.recall
	ld a, FOLLOWER_SUPPRESS_SCENE
	ld [wFollowerSuppress], a
	ld de, FollowerSceneRecallScript
	scf
	ret

.pop_no
	pop de
	pop bc
.no
	and a
	ret

.PathHits:
; b:hl = movement of an object standing on (d, e): carry if it walks onto
; the tile in wFollowerIdentityScratch
	ld c, 64 ; give up on very long movements
.path_loop
	call .GetStep
	ccf
	ret nc ; end of the data
	jr z, .path_loop
	cp movement_slow_jump_step
	jr c, .path_one
	call .Step ; jumps cover two tiles
	call .HitsFollower
	ret c
.path_one
	call .Step
	call .HitsFollower
	ret c
	jr .path_loop

.Candidate:
; a = direction: wFollowerIdentityScratch = the tile that way from the
; follower. Carry if the follower can't stand there.
	push af
	call FollowerGetObjectStruct
	jr c, .cand_pop_bad
	ld hl, OBJECT_NEXT_MAP_X
	add hl, bc
	ld d, [hl]
	inc hl
	ld e, [hl]
	pop af
	call .Step
	ld a, d
	ld [wFollowerIdentityScratch], a
	ld a, e
	ld [wFollowerIdentityScratch + 1], a
	ldh a, [hObjectStructIndexBuffer] ; the follower itself doesn't count
	ldh [hMapObjectIndexBuffer], a
	push de
	farcall IsNPCAtCoord
	pop de
	jr c, .cand_bad
	call GetCoordTile
	ld hl, FollowerPlacementCollisions
	ld de, 1
	call IsInArray
	ccf
	ret
.cand_pop_bad
	pop af
.cand_bad
	scf
	ret

.GetStep:
; next movement byte at b:hl. Carry at the end of the data; otherwise z if it
; doesn't move the object, nz with a = the byte if it steps or jumps.
	dec c
	jr z, .end
	ld a, b
	call GetFarByte
	inc hl
	cp movement_step_end
	jr z, .end
	cp movement_remove_object
	jr z, .end
	cp movement_step_loop
	jr z, .end
	cp movement_step_4b
	jr z, .end
	cp movement_step_sleep + 8
	jr z, .skip_param
	cp movement_step_48
	jr z, .skip_param
	cp movement_step_dig
	jr z, .skip_param
	cp movement_step_shake
	jr z, .skip_param
	cp movement_rock_smash
	jr z, .skip_param
	cp movement_return_dig
	jr z, .skip_param
	cp movement_slow_step
	jr c, .none ; turn_head and turn_step stay in place
	; turn_away, turn_in and turn_waterfall all advance one tile.
	cp movement_remove_sliding
	jr nc, .none
.moves
	or a ; nz, nc
	ret
.skip_param
	inc hl
.none
	xor a ; z, nc
	ret
.end
	scf
	ret

.Step:
; a = movement byte or direction: move (d, e) one tile its way (a is kept)
	push af
	and %11
	jr z, .down
	dec a
	jr z, .up
	dec a
	jr z, .left
	inc d
	jr .moved
.down
	inc e
	jr .moved
.up
	dec e
	jr .moved
.left
	dec d
.moved
	pop af
	ret

.HitsFollower:
; carry if (d, e) is the tile in wFollowerIdentityScratch (a is kept)
	push af
	ld a, [wFollowerIdentityScratch]
	cp d
	jr nz, .miss
	ld a, [wFollowerIdentityScratch + 1]
	cp e
	jr nz, .miss
	pop af
	scf
	ret
.miss
	pop af
	and a
	ret

FollowerSidestepScripts:
; indexed by direction
	dw FollowerSidestepDownScript
	dw FollowerSidestepUpScript
	dw FollowerSidestepLeftScript
	dw FollowerSidestepRightScript

FollowerSceneKeepUp::
; c = map object a script is moving (SetFlagsForMovement_1 just froze
; everyone else). If that is the player, or the leader the player is
; following, let the follower keep walking behind the player.
	ld a, [wFollowerSuppress]
	and a ; a script is holding it where it is
	ret nz
	call FollowerIsOut
	ret nc
	ld a, c
	and a ; PLAYER
	jr z, .unfreeze
	ld a, [wObjectFollow_Follower]
	and a ; the player's object struct
	ret nz
.unfreeze
	call FollowerGetObjectStruct
	ret c
	ld hl, OBJECT_FLAGS2
	add hl, bc
	res OBJ_FLAGS2_5, [hl]
	ret

FollowerHoldForScene::
; a map script is about to move the player and the follower separately:
; keep the follower from trailing the player until it writes 0 back to
; wFollowerSuppress
	call FollowerIsOut
	ret nc
	ld a, FOLLOWER_SUPPRESS_HOLD
	ld [wFollowerSuppress], a
	ret

FollowerGuardRight::
; Cherrygrove rival: the follower runs around to the tile right of the player,
; between the player and the rival walking in from the right. wScriptVar =
; TRUE with the movement in wMovementBuffer, or FALSE if there is no walking
; follower, or it can't get there, or the tile left of the player (where the
; rival kicks it) isn't free.
	xor a
	ld [wScriptVar], a
	call FollowerIsOut
	ret nc
	call FollowerGetObjectStruct
	ret c
	ldh a, [hObjectStructIndexBuffer]
	ldh [hMapObjectIndexBuffer], a
	ld a, [wPlayerStruct + OBJECT_NEXT_MAP_X]
	ld d, a
	ld a, [wPlayerStruct + OBJECT_NEXT_MAP_Y]
	ld e, a
; where it lands when it is kicked
	dec d
	push de
	farcall IsNPCAtCoord
	pop de
	ret c
	push de
	call GetCoordTile
	ld hl, FollowerPlacementCollisions
	ld de, 1
	call IsInArray
	pop de
	ret nc
; where it stands guard
	inc d
	inc d
	push de
	farcall IsNPCAtCoord
	pop de
	ret c
	dec d ; (d, e) = player
	call FollowerGetObjectStruct
	ret c
	ld hl, OBJECT_NEXT_MAP_X
	add hl, bc
	ld a, [hli]
	sub d
	ld d, a ; dx
	ld a, [hl]
	sub e
	ld e, a ; dy
	ld hl, wMovementBuffer
	ld a, d
	and a
	jr z, .same_column
	inc a
	jr nz, .check_right
; behind the player: run around it, along whichever side is clear
	ld a, e
	and a
	ret nz
	ld c, UP
	call .SideClear
	jr nc, .run_around
	ld c, DOWN
	call .SideClear
	jr c, .leap
.run_around
	ld hl, wMovementBuffer
	ld a, c
	or movement_big_step
	ld [hli], a
	ld a, movement_big_step | RIGHT
	ld [hli], a
	ld [hli], a
	ld a, c
	xor 1 ; back the other way (DOWN = 0, UP = 1)
	or movement_big_step
	ld [hli], a
	jr .face
.leap
; no room on either side: leap over the player
	ld hl, wMovementBuffer
	ld [hl], movement_jump_step | RIGHT
	inc hl
	jr .face
.check_right
	cp 2 ; dx = 1
	ret nz
	ld a, e
	and a
	ret nz
	jr .face ; already there
.same_column
	ld a, e
	and a
	jr nz, .beside
; hidden under the player (after a warp)
	ld [hl], movement_show_object
	inc hl
	ld [hl], movement_big_step | RIGHT
	inc hl
	jr .face
.beside
	ld [hl], movement_big_step | RIGHT
	inc hl
	cp 1
	ld a, movement_big_step | UP
	jr z, .got_vertical
	ld a, e ; restore dy before checking the tile above the player
	cp -1
	ret nz
	ld a, movement_big_step | DOWN
.got_vertical
	ld [hli], a
.face
	ld [hl], movement_turn_head | RIGHT
	inc hl
	ld [hl], movement_step_end
	ld a, TRUE
	ld [wScriptVar], a
	ret

.SideClear:
; c = UP or DOWN: carry unless the three tiles on that side of the player
; (behind it, beside it and in front of it) are free to run along
	push bc
	ld a, [wPlayerStruct + OBJECT_NEXT_MAP_X]
	dec a
	ld d, a
	ld a, [wPlayerStruct + OBJECT_NEXT_MAP_Y]
	ld e, a
	ld a, c
	and a ; DOWN
	jr z, .side_down
	dec e
	jr .side_go
.side_down
	inc e
.side_go
	ld b, 3
.side_loop
	push bc
	push de
	call .TileFree
	pop de
	pop bc
	jr c, .side_blocked
	inc d
	dec b
	jr nz, .side_loop
	pop bc
	and a
	ret
.side_blocked
	pop bc
	scf
	ret

.TileFree:
; carry if the follower can't stand on (d, e)
	push de
	call FollowerGetObjectStruct
	pop de
	ldh a, [hObjectStructIndexBuffer] ; the follower itself doesn't count
	ldh [hMapObjectIndexBuffer], a
	push de
	farcall IsNPCAtCoord
	pop de
	ret c
	call GetCoordTile
	ld hl, FollowerPlacementCollisions
	ld de, 1
	call IsInArray
	ccf
	ret

FollowerStepToPlayerRow::
; the follower steps up or down into the player's row (wMovementBuffer).
; wScriptVar = TRUE if it has to move.
	xor a
	ld [wScriptVar], a
	call FollowerIsOut
	ret nc
	call FollowerGetObjectStruct
	ret c
	ld hl, OBJECT_NEXT_MAP_Y
	add hl, bc
	ld a, [wPlayerStruct + OBJECT_NEXT_MAP_Y]
	cp [hl]
	ret z
	ld a, movement_big_step | DOWN
	jr nc, .got
	ld a, movement_big_step | UP
.got
	; stay put if someone stands there (Cherrygrove's Guide Gent, if the
	; player skipped his tour) or the follower can't stand on that tile
	push af
	and %11 ; direction
	call FollowerSceneCheckMovement.Candidate
	jr c, .blocked
	pop af
	ld hl, wMovementBuffer
	ld [hli], a
	ld [hl], movement_step_end
	ld a, TRUE
	ld [wScriptVar], a
	ret

.blocked
	pop af
	ret

FollowerIsStray:
; carry if the walking follower stands still more than one tile away from the
; player. It only ever steps toward the tile the player just left, so from
; there it would walk alongside the player (through walls) instead of behind.
	call FollowerIsOut
	ret nc
	ld a, [wFollowerSuppress]
	and a
	jr nz, .no
	call FollowerGetObjectStruct
	jr c, .no
	ld hl, OBJECT_FLAGS1
	add hl, bc
	bit INVISIBLE_F, [hl]
	jr nz, .no ; hidden under the player
	ld hl, OBJECT_STEP_TYPE
	add hl, bc
	ld a, [hl]
	cp STEP_TYPE_SLEEP
	jr nz, .no ; still moving
	ld hl, OBJECT_FOLLOWER_JUMP
	add hl, bc
	ld a, [hl]
	and a
	jr nz, .no ; about to jump a ledge after the player
	ld hl, OBJECT_NEXT_MAP_X
	add hl, bc
	ld a, [wPlayerStruct + OBJECT_NEXT_MAP_X]
	sub [hl]
	jr nc, .got_dx
	cpl
	inc a
.got_dx
	ld d, a
	inc hl
	ld a, [wPlayerStruct + OBJECT_NEXT_MAP_Y]
	sub [hl]
	jr nc, .got_dy
	cpl
	inc a
.got_dy
	add d
	cp 2
	ccf ; carry if two or more tiles away
	ret
.no
	and a
	ret

FollowerSceneCanRecall:
; carry if the follower is walking and no script has it in its ball already
	ld a, [wFollowerSuppress]
	and a
	ret nz ; carry is clear
	jp FollowerIsOut

FollowerSceneRelease:
; the scene is over (the player has control): send the follower back out.
; Carry with a = PLAYEREVENT_MAPSCRIPT if the release script was queued.
	ld a, [wFollowerSuppress]
	cp FOLLOWER_SUPPRESS_SCENE
	jr nz, .no
	xor a
	ld [wFollowerSuppress], a
	call FollowerIsInBall
	jr c, FollowerQueuePlacementRelease
.no
	and a
	ret

FollowerQueuePlacementRelease:
	ld a, BANK(FollowerReleaseWithPlacementScript)
	ld hl, FollowerReleaseWithPlacementScript
	jp CallScript

FollowerVisibleToScriptVar::
; wScriptVar = TRUE if the follower is on screen and not hidden
	xor a
	ld [wScriptVar], a
	call FollowerGetObjectStruct
	ret c
	ld hl, OBJECT_FLAGS1
	add hl, bc
	bit INVISIBLE_F, [hl]
	ret nz
	ld a, TRUE
	ld [wScriptVar], a
	ret

FollowerSetSurfUser::
; 7D:4509 - remember which party member is surfing (wCurPartyMon)
	ld a, [wCurPartyMon]
	inc a
	ld [wFollowerSurfSlot], a
	ret

FollowerChooseSurfUser::
; 03:502C - if the follower can Surf, it carries the player. Crimson lets any
; party mon that can learn an HM use it (CheckFieldHMAllow picks the first
; one), so the walking follower is picked instead whenever it can learn Surf.
	ld a, [wFollowerState]
	and a
	ret z
	cp FOLLOWER_IN_BALL + 1
	ret nc
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	call FollowerSlotIsEgg ; a = species
	ret z
	ld b, a
	ld a, [wCurPartySpecies]
	push af
	ld a, b
	ld [wCurPartySpecies], a
	ld hl, SURF
	call GetMoveIDFromIndex
	ld [wPutativeTMHMMove], a
	predef CanLearnTMHMMove
	pop af
	ld [wCurPartySpecies], a
	ld a, c
	and a
	ret z
	ld a, [wFollowerPartyIndex]
	ld [wCurPartyMon], a
	ret

FollowerIsFieldMoveUser::
; 7D:443A - wScriptVar = TRUE if the follower is walking and is the party
; member using the field move (wCurPartyMon)
	call FollowerMapSlotAvailable
	jr nc, .no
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
	call FollowerMapSlotAvailable
	ld a, 0
	jr nc, .set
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

FollowerArrivalOnWarpTile::
; wScriptVar = TRUE (and the follower hidden) if the player arrived on a
; door, cave or staircase tile, which the player then walks out of
	xor a
	ld [wScriptVar], a
	ld a, [wPlayerStandingTile]
	cp COLL_DOOR
	jr z, .yes
	cp COLL_NIGHT_DOOR
	jr z, .yes
	cp COLL_DOOR_79
	jr z, .yes
	cp COLL_STAIRCASE
	jr z, .yes
	cp COLL_CAVE
	ret nz
.yes
	call FollowerSetInvisible
	ld a, TRUE
	ld [wScriptVar], a
	ret

FollowerHideIfUnderPlayer::
; a transition left the follower standing on the player's tile: hide it there
; until the player walks off (like after any other warp)
	call FollowerIsUnderPlayer
	ld a, [wScriptVar]
	and a
	ret z
	; A field move can put an already walking follower back under the
	; player. Re-enable PartyFollowerMovement.HideUnderPlayer until they
	; separate, just as for a freshly spawned follower.
	ld hl, OBJECT_INIT_X
	add hl, bc
	ld a, [wPlayerStandingMapX]
	ld [hli], a
	ld a, [wPlayerStandingMapY]
	ld [hl], a
	jp FollowerSetInvisible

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
	add movement_big_step ; a quick hop out, so the player gets control back sooner
	call AppendToMovementBuffer
	ld a, TRUE
	jr .end
.none
	call FollowerHideIfUnderPlayer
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
	call FollowerCheckForcedRide
	call FollowerWriteMapObject
	call FollowerHasMapObject
	ret nc
	call FollowerIsOut
	ret nc
	ldh a, [hMapEntryMethod]
	cp MAPSETUP_CONNECTION
	jp z, FollowerPlaceBehindPlayer
	jp FollowerCopyPlayerCoords

FollowerCheckForcedRide:
; Cycling Road puts the player on the Bicycle as the map loads, with no
; get-on script to recall the follower: send it to its ball here, and let the
; get-off script (or FollowerPendingUpdate) bring it back like after a ride
	call FollowerIsOut
	ret nc
	ld a, [wPlayerState]
	and a ; PLAYER_NORMAL
	jr nz, .ride
	ld hl, wBikeFlags
	bit BIKEFLAGS_ALWAYS_ON_BIKE_F, [hl]
	ret z
.ride
	call FollowerDecodeIndex
	call FollowerSetInBall
	ld a, FOLLOWER_SURF_MODE_CHANGED
	ld [wFollowerSurfSlot], a
	ret

FollowerMapSetupFinish::
; after objects are loaded (CC map setup commands $33/$31/$32/$34)
	call FollowerScanMapColorFlags
	call FollowerHasMapObject
	ret nc
	call FollowerSpawn
	call FollowerIsOut
	ret nc
	ldh a, [hMapEntryMethod]
	cp MAPSETUP_CONNECTION
	jr nz, FollowerHideOnMapEntry
	call FollowerInitHoverOffset
	jp FollowerClearInitCoords

FollowerHideOnMapEntry:
	call FollowerSetInvisible
	call FollowerInitHoverOffset
	jp FollowerFaceLikePlayer

FollowerMapSetupContinue::
; CC map setup command $38
	call FollowerScanMapColorFlags
	call FollowerValidateSlot
	call FollowerSnapshotParty
	call FollowerIsOut
	ret nc
	call FollowerMapSlotAvailable
	ret nc
	ld a, [wMapObjects + FOLLOWER_MAPOBJ * OBJECT_LENGTH + MAPOBJECT_SPRITE]
	cp SPRITE_FOLLOWER
	jr nz, .restore
	call FollowerGetObjectStruct
	jp nc, FollowerRefreshAttributes
.restore
	; Continue can rebuild the map's objects (for example, in Goldenrod).
	; Recreate the follower if its saved object was cleared by that reload.
	call FollowerWriteMapObject
	call FollowerCopyPlayerCoords
	call FollowerSpawn
	jp FollowerHideOnMapEntry

FollowerMapSetupReload::
; CC map setup command $30
	; the Bug-Catching Contest hides the follower's slot until it ends (every
	; battle reloads the map): looking for it now would forget the follower
	ld a, [wFollowerSuppress]
	cp FOLLOWER_SUPPRESS_CONTEST
	ret z
	call FollowerRestoreAfterPartyChange
	jp FollowerRecheckAfterReload

FollowerMapSetupKeepPalettes::
; map setup command $35: map_keep_palettes for a map connection.
; _UpdateSprites keeps the old map's OAM through the connection, so the
; follower stays drawn while its object struct is respawned (the new struct
; has no facing until its first step, so OAM can't be redrawn from it yet).
; The new map can lend the follower a different OBJ palette slot, though,
; and the kept OAM still points at the old one. Repaint the follower's kept
; entries and commit the new palettes, holding back the OAM transfer so both
; reach the same VBlank.
	ldh a, [hOAMUpdate]
	push af
	ld a, 1
	ldh [hOAMUpdate], a
	call FollowerRepaintKeptOAM
	farcall _UpdateTimePals ; what map_keep_palettes does
	; A cross-tileset connection faded out to white (LoadConnectionGraphics):
	; hold white through this VBlank instead of popping the new colors in.
	ld a, [wConnectionSourceTileset]
	cp CONNECTION_FADE_IN_PENDING
	jr nz, .no_fade
	farcall ConnectionWhitePals
.no_fade
	pop af
	ldh [hOAMUpdate], a
	; Let that VBlank happen here. Once the setup returns, the overworld
	; loop starts rebuilding OAM, and a VBlank landing mid-rebuild would
	; skip the OAM transfer but still upload the new palettes.
	call DelayFrame
	ld a, [wConnectionSourceTileset]
	cp CONNECTION_FADE_IN_PENDING
	ret nz
	xor a
	ld [wConnectionSourceTileset], a
	; Same steps as FadeInSmooth (door/warp fade-ins), just quicker.
	ld c, CONNECTION_FADE_IN_FRAMES
	call FadePalettes
	farcall ApplyWeatherTint
	ld a, 1
	ldh [hCGBPalUpdate], a
	ret

DEF FOLLOWER_OAM_TILES EQU 12 ; walking sprite tiles (GetFollowerSprite)

FollowerRepaintKeptOAM:
; give the follower's entries in wVirtualOAM its object struct's palette
	call FollowerIsOut
	ret nc
	call FollowerGetObjectStruct
	ret c
	ld hl, OBJECT_PALETTE
	add hl, bc
	ld a, [hl]
	and PALETTE_MASK
	ld e, a ; new palette
	ld hl, OBJECT_SPRITE_TILE
	add hl, bc
	ld a, [hl]
	ld d, 0 ; tile bit 7 set: VRAM bank 0 (see InitSprites)
	bit 7, a
	jr nz, .got_bank
	ld d, VRAM_BANK_1
.got_bank
	and $7f
	ld b, a ; first tile
	ld hl, wVirtualOAM + SPRITEOAMSTRUCT_TILE_ID
	ld c, NUM_SPRITE_OAM_STRUCTS
.loop
	ld a, [hli] ; tile (step frames add $80, see Facings)
	and $7f
	sub b
	cp FOLLOWER_OAM_TILES
	jr nc, .next
	ld a, [hl] ; attributes
	and VRAM_BANK_1
	cp d
	jr nz, .next
	ld a, [hl]
	and $ff ^ PALETTE_MASK
	or e
	ld [hl], a
.next
	inc hl
	inc hl
	inc hl
	dec c
	jr nz, .loop
	ret

; ------------------------------------------------------------------
; Happiness from walking together
; ------------------------------------------------------------------

FollowerStepHappiness::
; On top of the party's normal +1 per 512 steps (StepHappiness), the
; follower gets +1 per 1024 steps it actually walks with the player: 1.5x
; the normal rate. Every 4th step is counted, so one byte covers 1024.
	ld a, [wStepCount]
	and %11
	ret nz
	call FollowerIsOut
	ret nc
	call FollowerGetObjectStruct
	ret c
	ld hl, wFollowerHappinessSteps
	inc [hl]
	ret nz
	call FollowerDecodeIndex
	ld a, [wFollowerPartyIndex]
	call FollowerSlotIsEgg
	ret z ; an Egg's happiness byte is its hatch counter
	ld a, [wFollowerPartyIndex]
	ld hl, wPartyMon1Happiness
	call GetPartyLocation
	ld a, [hl]
	inc a
	ret z ; already at 255
	ld [hl], a
	ret

; ------------------------------------------------------------------
; Battle (7D:4E59 / 7D:4E75)
; ------------------------------------------------------------------

FollowerIsBattleMon::
; 7D:4E59 - carry if zero-based party slot b is the walking follower
	call FollowerMapSlotAvailable
	jr nc, .no
	call FollowerIsOut
	ret nc
	dec a ; walking state is the one-based party slot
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
	ld a, [wCurBattleMon]
	ld b, a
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
	; The switch path set wCurBattleMon to the replacement before
	; BattleMonEntrance; wLastPlayerMon is the mon being recalled.
	ld a, [wLastPlayerMon]
	ld b, a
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
