; Party follower (ported from Pokemon Crystal Clear's follower system)
; See engine/overworld/follower.asm.

; The follower lives in the last map object slot, so map object_event
; numbering is unchanged. A map can therefore have at most NUM_OBJECTS - 2
; object_events while still showing a follower.
DEF FOLLOWER_MAPOBJ EQU NUM_OBJECTS - 1
; Script object id for the follower (GetScriptObject subtracts one).
DEF FOLLOWER EQU FOLLOWER_MAPOBJ + 1

; Sprite id resolved at load time to the follower's species, form or ball.
DEF SPRITE_FOLLOWER EQU $fe

; wFollowerState values:
;  0                 no follower selected
;  1 to PARTY_LENGTH party slot (one-based) walking on the map
;  PARTY_LENGTH+1 .. same slot + PARTY_LENGTH while the mon is in its ball
DEF FOLLOWER_IN_BALL EQU PARTY_LENGTH

; markers stored in wFollowerPartyIndex by the transition helpers
DEF FOLLOWER_PENDING_SURF_LAND EQU $fa ; release after leaving water
DEF FOLLOWER_PENDING_SILENT    EQU $fb ; release without the ball sound
DEF FOLLOWER_BALL_GFX          EQU $fe ; draw the ball while recalling
DEF FOLLOWER_FACE_LEADER       EQU $ff

; wFollowerSurfSlot special value: a movement mode changed (Bicycle)
DEF FOLLOWER_SURF_MODE_CHANGED EQU $fa
DEF FOLLOWER_SURF_RESELECT     EQU $fc

; object_struct fields used by the follower (unused by other objects)
DEF OBJECT_FOLLOWER_IDLE     EQU $22 ; frames since the leader last moved
DEF OBJECT_FOLLOWER_JUMP     EQU $23 ; 1 while following a ledge jump
DEF OBJECT_FOLLOWER_TYPE1    EQU $24 ; species types, for terrain reactions
DEF OBJECT_FOLLOWER_TYPE2    EQU $25
DEF OBJECT_FOLLOWER_HOVER    EQU $26 ; nonzero for hovering species
DEF OBJECT_FOLLOWER_REACTION EQU $27 ; last terrain event, read by the talk script

; OBJECT_FOLLOWER_REACTION values
DEF FOLLOWER_REACT_LOOKED_AROUND EQU 1
DEF FOLLOWER_REACT_LEDGE         EQU 4
DEF FOLLOWER_REACT_SLID_ON_ICE   EQU 7
DEF FOLLOWER_REACT_WALKED_ICE    EQU 8
DEF FOLLOWER_REACT_FLOATED_ICE   EQU 9

; Release blocked by these statuses (sleep and freeze), and by zero HP.
DEF FOLLOWER_BLOCKING_STATUS EQU SLP | (1 << FRZ)

; frames before an idle follower starts looking around
DEF FOLLOWER_IDLE_FRAMES EQU $ff

; The follower uses the otherwise unused "follow not exact" movement data,
; whose movement function is replaced by PartyFollowerMovement (as in CC).
DEF SPRITEMOVEDATA_PARTY_FOLLOWER EQU SPRITEMOVEDATA_FOLLOWNOTEXACT

; reaction animations started by the follower_* movement commands
	const_def
	const FOLLOWER_REACTION_WOBBLE      ; 0 (CC movement $66)
	const FOLLOWER_REACTION_HOP_LEFT    ; 1 (CC movement $67)
	const FOLLOWER_REACTION_HOP_RIGHT   ; 2 (CC movement $68)
	const FOLLOWER_REACTION_HOP         ; 3 (CC movement $69)
	const FOLLOWER_REACTION_LOOK_AROUND ; 4 (CC movement $6A)
	const FOLLOWER_REACTION_GLANCE      ; 5 (CC movement $6B)
