; Party follower movement function and reaction animations.
; Ported from Crystal Clear 01:4DCC-01:500A and 01:5586-01:5820.
; Crimson Crystal updates objects at 60fps, so reaction lengths are doubled.

PartyFollowerMovement::
; 01:4DEA - SPRITEMOVEFN_FOLLOWNOTEXACT for the party follower.
; bc = follower object struct, leader in OBJECT_RANGE (always the player).
	call .CheckTransitionTile
	ret c
	ld hl, OBJECT_NEXT_MAP_X
	add hl, bc
	ld d, [hl]
	inc hl
	ld e, [hl]
	call .HideUnderPlayer
	push bc
	ld hl, OBJECT_RANGE
	add hl, bc
	ld a, [hl]
	call GetObjectStruct
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld a, [hl]
	cp d
	jr z, .same_x
	ld a, LEFT
	jr c, .got_dir
	ld a, RIGHT
	jr .got_dir
.same_x
	ld hl, OBJECT_MAP_Y
	add hl, bc
	ld a, [hl]
	cp e
	jr z, .same
	ld a, UP
	jr c, .got_dir
	ld a, DOWN
	jr .got_dir
.same
	ld a, -1
.got_dir
	ld d, a
	pop bc
	call .ResetIdleIfLeaderMoving
	call .IdleCounter
	ret c

	ld a, d
	cp -1
	jr nz, .terrain
; standing on the leader's tile: copy the leader's facing
	ld a, [wPlayerStruct + OBJECT_FACING]
	ld hl, OBJECT_FACING
	add hl, bc
	ld [hl], a
	jr .idle_action

.terrain
; Record ice reactions on steps only. Standing still must not replace a
; reaction that FollowerTalkRecentEvent just consumed.
	ld a, [wPlayerStruct + OBJECT_DIRECTION_WALKING]
	cp STANDING
	jr z, .idle_action
	ld hl, OBJECT_NEXT_TILE
	add hl, bc
	ld a, [hl]
	cp COLL_ICE
	jr z, .ice
	cp COLL_ICE_2B
	jr z, .ice
.idle_action
	call .IdleAction
	jr .not_sliding

.ice
	ld hl, OBJECT_FOLLOWER_HOVER
	add hl, bc
	ld a, [hl]
	and a
	jr nz, .floating
	ld hl, OBJECT_FOLLOWER_TYPE1
	add hl, bc
	ld a, [hli]
	cp ICE
	jr z, .ice_type
	ld a, [hl]
	cp ICE
	jr z, .ice_type
	ld hl, OBJECT_FLAGS1
	add hl, bc
	set SLIDING_F, [hl]
	ld hl, OBJECT_FOLLOWER_REACTION
	add hl, bc
	ld [hl], FOLLOWER_REACT_SLID_ON_ICE
	jr .check_step

.floating
	ld hl, OBJECT_FOLLOWER_REACTION
	add hl, bc
	ld [hl], FOLLOWER_REACT_FLOATED_ICE
	jr .not_sliding

.ice_type
	ld hl, OBJECT_FOLLOWER_REACTION
	add hl, bc
	ld [hl], FOLLOWER_REACT_WALKED_ICE
.not_sliding
	ld hl, OBJECT_FLAGS1
	add hl, bc
	res SLIDING_F, [hl]

.check_step
	ld hl, OBJECT_STEP_TYPE
	add hl, bc
	ld a, [hl]
	cp STEP_TYPE_SLEEP
	jr nz, .jump_check
	ld a, d
	cp -1
	jr z, .stop
	rlca
	rlca
	ld hl, OBJECT_FACING
	add hl, bc
	ld [hl], a
.stop
	ld hl, OBJECT_DIRECTION_WALKING
	add hl, bc
	ld a, [hl]
	cp STANDING
	jr z, .jump_check
	ld [hl], STANDING

.jump_check
	ld hl, OBJECT_FOLLOWER_JUMP
	add hl, bc
	ld a, [hl]
	cp 1
	jp z, .Jumping
	ld a, [wPlayerStruct + OBJECT_STEP_TYPE]
	cp STEP_TYPE_PLAYER_JUMP
	jr z, .LeaderJumps
	ld a, d
	cp -1
	ret z
	ld a, [wPlayerStruct + OBJECT_DIRECTION_WALKING]
	cp STANDING
	ret z
	and %00001100 ; leader's walking speed
	or d
	farcall_a NormalStep
	ret

.LeaderJumps:
; 01:4F32 - the player is jumping a ledge: take one slow step now and jump
; over the ledge once the player lands
	ld hl, OBJECT_FOLLOWER_JUMP
	add hl, bc
	ld [hl], 1
	ld a, d
	cp -1
	jr z, .wait
	farcall_a NormalStep ; speed 0 (slow) in direction d
	ret
.wait
	ld hl, OBJECT_STEP_DURATION
	add hl, bc
	ld [hl], $1e ; 60fps: was $0f
	ld hl, OBJECT_STEP_TYPE
	add hl, bc
	ld [hl], STEP_TYPE_03
	ret

.Jumping:
; 01:4F63
; A pause, turn or other stationary script command can run as soon as the
; player lands. Wait for a real step so the landing tile has been vacated.
	ld a, [wPlayerStruct + OBJECT_STEP_TYPE]
	cp STEP_TYPE_PLAYER_JUMP
	jr z, .player_in_air
	cp STEP_TYPE_PLAYER_WALK
	ret nz
	ld hl, OBJECT_FOLLOWER_JUMP
	add hl, bc
	ld [hl], 0
	ld hl, OBJECT_FOLLOWER_REACTION
	add hl, bc
	ld [hl], FOLLOWER_REACT_LEDGE
; 01:4F8A - the player has landed: jump the ledge in the facing direction,
; fast while the player walks, faster while the player is on the Bicycle
	ld a, [wPlayerStruct + OBJECT_DIRECTION_WALKING]
	cp 2 << 2
	ld e, 2 << 2
	jr c, .got_jump_speed
	ld e, 3 << 2
.got_jump_speed
	ld hl, OBJECT_FACING
	add hl, bc
	ld a, [hl]
	rrca
	rrca
	and %11
	or e
	farcall_a FollowerJumpStep
	jr .hop_sfx

.player_in_air
; still the hop that started from the follower's own tile (it was hidden under
; the player, or its step ended before the player landed): the player lands at
; most two tiles away, so wait behind the ledge like Gen 1 and hop once the
; player walks on. Any farther means the player is taking a second ledge, so
; follow over the first one now.
	ld hl, OBJECT_NEXT_MAP_X
	add hl, bc
	ld a, [wPlayerStruct + OBJECT_NEXT_MAP_X]
	sub [hl]
	jr nc, .got_dx
	cpl
	inc a
.got_dx
	ld e, a
	inc hl
	ld a, [wPlayerStruct + OBJECT_NEXT_MAP_Y]
	sub [hl]
	jr nc, .got_dy
	cpl
	inc a
.got_dy
	add e
	cp 3
	ret c
.jump_over
	ld hl, OBJECT_FACING
	add hl, bc
	ld a, [hl]
	rrca
	rrca
	and %11
	or 1 << 2 ; normal speed
	farcall_a JumpStep
.hop_sfx
	call FollowerHopSFX
	jp PlaySFX

.ResetIdleIfLeaderMoving:
; 01:4EE2
	ld a, [wPlayerStruct + OBJECT_DIRECTION_WALKING]
	cp STANDING
	ret z
	ld hl, OBJECT_FOLLOWER_IDLE
	add hl, bc
	ld [hl], 0
	ret

.IdleCounter:
; 01:4EF7 - Crimson: once the leader has been still for a while, the
; follower stands and now and then turns to look in another direction
; (Crystal Clear stepped in place the whole time)
	ld hl, OBJECT_FOLLOWER_IDLE
	add hl, bc
	ld a, [hl]
	cp FOLLOWER_IDLE_FRAMES
	jr z, .idle
	inc [hl]
	xor a
	ret
.idle
	ldh a, [hVBlankCounter]
	and a ; about every four seconds
	jr z, .look
	call .IdleAction
	scf
	ret
.look
	call .IdleAction
	ret c
	push de
	call Random
	pop de
	ldh a, [hRandomAdd]
	and %00001100
	ld hl, OBJECT_FACING
	add hl, bc
	cp [hl]
	jr nz, .new_facing
	add 1 << 2 ; always turn to a different direction
	and %00001100
.new_facing
	ld [hl], a
	ld hl, OBJECT_FOLLOWER_REACTION
	add hl, bc
	ld [hl], FOLLOWER_REACT_LOOKED_AROUND
	scf
	ret

.IdleAction:
; 01:500A - Crimson: stand still (CC stepped in place), except hovering
; species, which keep flapping/floating in place. Carry over buoys/water
; edges, where the follower settles down and does not look around.
	ld hl, OBJECT_ACTION
	add hl, bc
	ld [hl], OBJECT_ACTION_STAND
	ld hl, OBJECT_NEXT_TILE
	add hl, bc
	ld a, [hl]
	and $f0
	cp HI_NYBBLE_SIDE_BUOYS
	jr z, .on_buoys
	ld hl, OBJECT_STANDING_TILE
	add hl, bc
	ld a, [hl]
	and $f0
	cp HI_NYBBLE_SIDE_BUOYS
	jr z, .on_buoys
	call FollowerIdleActionFrame
	ld hl, OBJECT_ACTION
	add hl, bc
	ld [hl], a
	xor a
	ret
.on_buoys
	scf
	ret

.HideUnderPlayer:
; 01:4D94 - stay hidden while on the player's tile after a warp
	ld hl, OBJECT_INIT_X
	add hl, bc
	ld a, [hl]
	cp -1
	ret z
	ld a, [wPlayerStruct + OBJECT_NEXT_MAP_X]
	cp d
	jr nz, .show
	ld a, [wPlayerStruct + OBJECT_NEXT_MAP_Y]
	cp e
	jr nz, .show
	ld hl, OBJECT_FLAGS1
	add hl, bc
	set INVISIBLE_F, [hl]
	ret
.show
	ld hl, OBJECT_FLAGS1
	add hl, bc
	res INVISIBLE_F, [hl]
	ld hl, OBJECT_INIT_X
	add hl, bc
	ld a, -1
	ld [hli], a
	ld [hl], a
	ret

.CheckTransitionTile:
; 01:4DCC - doors, staircases and caves hide the follower (the same
; entrance tiles CheckStandingOnEntrance walks the player out of)
	ld hl, OBJECT_NEXT_TILE
	add hl, bc
	ld a, [hl]
	cp COLL_DOOR
	jr z, .transition
	cp COLL_NIGHT_DOOR
	jr z, .transition
	cp COLL_DOOR_79
	jr z, .transition
	cp COLL_CAVE
	jr z, .transition
	cp COLL_STAIRCASE
	jr z, .transition
	xor a
	ret
.transition
	ld hl, OBJECT_FLAGS1
	add hl, bc
	set INVISIBLE_F, [hl]
	ld a, (1 << 2) | DOWN
	farcall_a NormalStep
	scf
	ret

FollowerIdleActionFrame:
; a = OBJECT_ACTION for a follower that isn't walking: hovering species
; step in place (wings/floating animation), everyone else stands still
	ld hl, OBJECT_FOLLOWER_HOVER
	add hl, bc
	ld a, [hl]
	and a
	ld a, OBJECT_ACTION_STAND
	ret z
	ld a, OBJECT_ACTION_STEP
	ret

FollowerHopSFX:
; 01:4FFC - de = hop sound (hovering species whoosh instead)
	ld de, SFX_JUMP_OVER_LEDGE
	ld hl, OBJECT_FOLLOWER_HOVER
	add hl, bc
	ld a, [hl]
	and a
	ret z
	ld de, SFX_INTRO_WHOOSH
	ret

; ------------------------------------------------------------------
; Reaction animations (movement bytes follower_wobble etc.)
; The sprite moves by pixel offsets while its tile stays the same.
; ------------------------------------------------------------------

FollowerStartReaction::
; a = FOLLOWER_REACTION_* (from the movement command)
	ld hl, OBJECT_1D
	add hl, bc
	ld [hl], a
	ld hl, OBJECT_1C
	add hl, bc
	ld [hl], 0
	ld hl, OBJECT_STEP_TYPE
	add hl, bc
	ld [hl], STEP_TYPE_FOLLOWER_REACT
	ret

FollowerReactionStep::
	ld hl, OBJECT_1D
	add hl, bc
	ld a, [hl]
	ld hl, .Jumptable
	rst JumpTable
	ret

.Jumptable:
; entries correspond to FOLLOWER_REACTION_* constants
	dw FollowerReactWobble
	dw FollowerReactHopLeft
	dw FollowerReactHopRight
	dw FollowerReactHop
	dw FollowerReactLookAround
	dw FollowerReactGlance

FollowerReactionInit:
; carry on the first update; sets the duration to a and the action to step
	ld e, a
	ld hl, OBJECT_1C
	add hl, bc
	ld a, [hl]
	and a
	ret nz
	inc [hl]
	ld hl, OBJECT_STEP_DURATION
	add hl, bc
	ld [hl], e
	scf
	ret

FollowerReactionTick:
; decrement the duration; finish the reaction at zero (nz while running)
	ld hl, OBJECT_STEP_DURATION
	add hl, bc
	dec [hl]
	ret nz
	ld hl, OBJECT_SPRITE_X_OFFSET
	add hl, bc
	ld [hl], 0
	ld hl, OBJECT_1C
	add hl, bc
	ld [hl], 0
	ld hl, OBJECT_STEP_TYPE
	add hl, bc
	ld [hl], STEP_TYPE_SLEEP
	xor a
	ret

FollowerReactWobble:
; 01:5586 - shake sideways (low HP, status)
	ld a, 16
	call FollowerReactionInit
	ld hl, OBJECT_STEP_DURATION
	add hl, bc
	ld a, [hl]
	rrca
	and 1
	ld hl, OBJECT_SPRITE_X_OFFSET
	add hl, bc
	ld [hl], a
	jp FollowerReactionTick

FollowerReactHopLeft:
; 01:55B7
	ld d, -1
	jr FollowerReactSideHop

FollowerReactHopRight:
; 01:560B
	ld d, 1
FollowerReactSideHop:
	ld a, 16
	push de
	call FollowerReactionInit
	pop de
	ld hl, OBJECT_STEP_DURATION
	add hl, bc
	ld a, [hl]
	bit 0, a
	jr nz, .arc
	ld hl, OBJECT_SPRITE_X_OFFSET
	add hl, bc
	ld a, [hl]
	add d
	ld [hl], a
.arc
	ld hl, OBJECT_STEP_DURATION
	add hl, bc
	ld a, [hl]
	call FollowerHopArc
	call FollowerReactionTick
	ret nz
; land back on the tile
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	ld [hl], 0
	ret

FollowerReactHop:
; 01:565F - small hop in place, with a sound
	ld a, 16
	call FollowerReactionInit
	jr nc, .run
	push bc
	call FollowerHopSFX
	call PlaySFX
	pop bc
	ld hl, OBJECT_FOLLOWER_HOVER
	add hl, bc
	ld a, [hl]
	and a
	jr z, .run
	ld a, FOLLOWER_BALL_GFX ; pause the hover bob during the hop
	ld [wFollowerPartyIndex], a
.run
	ld hl, OBJECT_STEP_DURATION
	add hl, bc
	ld a, [hl]
	call FollowerHopArc
	call FollowerReactionTick
	ret nz
	xor a
	ld [wFollowerPartyIndex], a
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	ld [hl], 0
	ret

FollowerHopArc:
; a = frames left (16..1): rise for the first half, fall for the second
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	cp 9
	jr c, .fall
	bit 0, a
	ret nz
	dec [hl]
	ret
.fall
	bit 0, a
	ret nz
	inc [hl]
	ret

FollowerReactLookAround:
; 01:56B0 - lean toward its facing, turn, then lean back toward the player
	ld a, $78 ; 60fps: was $3c
	call FollowerReactionInit
	call FollowerIdleActionFrame ; Crimson: only hovering species step in place
	ld hl, OBJECT_ACTION
	add hl, bc
	ld [hl], a
	ld hl, OBJECT_STEP_DURATION
	add hl, bc
	ld a, [hl]
	cp $64
	jr z, .turn_away
	cp $5c
	jr z, .face_like_player
	cp $58
	jr z, .nudge
	cp $54
	jr z, .nudge
	cp $50
	jr z, .nudge
	cp $34
	jr z, .turn_back
	cp $10
	jr z, .face_player
	cp $0c
	jr z, .nudge
	cp $08
	jr z, .nudge
	cp $04
	jr z, .nudge
	jp FollowerReactionTick

.nudge
	call FollowerNudge
	jp FollowerReactionTick

.turn_away
	ld de, .AwayFacings
	call FollowerTurnFromTable
	jp FollowerReactionTick

.turn_back
	ld de, .BackFacings
	call FollowerTurnFromTable
	jp FollowerReactionTick

.face_like_player
	ld a, [wPlayerStruct + OBJECT_FACING]
	ld hl, OBJECT_FACING
	add hl, bc
	ld [hl], a
	jp FollowerReactionTick

.face_player
	ld a, [wPlayerStruct + OBJECT_FACING]
	xor %00000100 ; down<->up, left<->right
	ld hl, OBJECT_FACING
	add hl, bc
	ld [hl], a
	jp FollowerReactionTick

.AwayFacings:
	db OW_LEFT, OW_RIGHT, OW_DOWN, OW_UP ; from down, up, left, right
.BackFacings:
	db OW_RIGHT, OW_LEFT, OW_UP, OW_DOWN

FollowerReactGlance:
; 01:5792 - glance aside, then look back the way the player faces
	ld a, $3c ; 60fps: was $1e
	call FollowerReactionInit
	call FollowerIdleActionFrame ; Crimson: only hovering species step in place
	ld hl, OBJECT_ACTION
	add hl, bc
	ld [hl], a
	ld hl, OBJECT_STEP_DURATION
	add hl, bc
	ld a, [hl]
	cp $28
	jr z, .turn
	cp $20
	jr nz, .tick
	ld a, [wPlayerStruct + OBJECT_FACING]
	ld hl, OBJECT_FACING
	add hl, bc
	ld [hl], a
	jr .tick
.turn
	ld de, FollowerReactLookAround.AwayFacings
	call FollowerTurnFromTable
.tick
	jp FollowerReactionTick

FollowerTurnFromTable:
	ld hl, OBJECT_FACING
	add hl, bc
	ld a, [hl]
	rrca
	rrca
	and %11
	add e
	ld e, a
	adc d
	sub e
	ld d, a
	ld a, [de]
	ld [hl], a
	ret

FollowerNudge:
; 01:5704 - move the sprite one pixel toward its facing
	ld hl, OBJECT_FACING
	add hl, bc
	ld a, [hl]
	cp OW_DOWN
	jr z, .down
	cp OW_UP
	jr z, .up
	cp OW_LEFT
	jr z, .left
	ld hl, OBJECT_SPRITE_X_OFFSET
	add hl, bc
	inc [hl]
	ret
.left
	ld hl, OBJECT_SPRITE_X_OFFSET
	add hl, bc
	dec [hl]
	ret
.up
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	dec [hl]
	ret
.down
	ld hl, OBJECT_SPRITE_Y_OFFSET
	add hl, bc
	inc [hl]
	ret
