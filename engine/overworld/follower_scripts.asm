; Party follower event scripts (Crystal Clear 7D:458A-7D:4746 and 7D:4E91).

FollowerReleaseWithPlacementScript::
; 7D:458A - send the follower out of its ball beside the player
	callasm FollowerStateToScriptVar
	ifnotequal 2, .done
	callasm FollowerRelease
	iffalse .done
	callasm FollowerVisibleToScriptVar
	iffalse .hidden
	loadmem wFollowerPartyIndex, FOLLOWER_BALL_GFX
	callasm FollowerShowBall
	playsound SFX_BALL_POOF
	applymovement FOLLOWER, FollowerMovement_SpinFromUp
	applymovement FOLLOWER, FollowerMovement_Hide
	callasm FollowerShowSpecies
	loadmem wFollowerPartyIndex, 0
	callasm FollowerInitHoverOffset
	callasm FollowerFacePlayer
	applymovement FOLLOWER, FollowerMovement_Show
.finish
	loadmem wFollowerSurfSlot, 0
.done
	end
.hidden
	; There was no room to place it. Keep the sprite hidden under the player.
	callasm FollowerReloadGfx
	sjump .finish

FollowerReleaseScript::
; 7D:45D0 - put the follower back without an animation
	callasm FollowerRelease
	iffalse .done
	callasm FollowerReloadGfx
	loadmem wFollowerSurfSlot, 0
	loadmem wFollowerPartyIndex, 0
	callasm FollowerInitHoverOffset
	callasm FollowerFacePlayer
.done
	end

FollowerRecallScript::
; 7D:45F4 - put the follower in its ball immediately
	callasm FollowerStateToScriptVar
	ifnotequal 1, .done
	callasm FollowerSetInBall
	callasm FollowerRemoveObject
.done
	end

FollowerAnimatedRecallScript::
; 7D:4607 - spin, turn into the ball and vanish
	callasm FollowerStateToScriptVar
	ifnotequal 1, .done
	callasm FollowerSetInBall
	applymovement FOLLOWER, FollowerMovement_HideFaceDown
	callasm FollowerShowBall
	applymovement FOLLOWER, FollowerMovement_Show
	playsound SFX_BALL_POOF
	applymovement FOLLOWER, FollowerMovement_SpinFromDown
	callasm FollowerRemoveObject
	loadmem wFollowerPartyIndex, 0
.done
	end

FollowerSceneRecallScript::
; a cutscene is about to walk the player around (see FollowerSceneCheckMovement):
; animated recall, or a plain one if the follower is hidden under the player
	callasm FollowerVisibleToScriptVar
	iftrue FollowerAnimatedRecallScript
	sjump FollowerRecallScript

FollowerRegroupScript::
; the follower got separated from the player (a cutscene made it step out of
; someone's way): back into its ball, then out again beside the player
	scall FollowerAnimatedRecallScript
	scall FollowerReleaseWithPlacementScript
	end

FollowerSidestepDownScript::
	applymovement FOLLOWER, FollowerMovement_SidestepDown
	end

FollowerSidestepUpScript::
	applymovement FOLLOWER, FollowerMovement_SidestepUp
	end

FollowerSidestepLeftScript::
	applymovement FOLLOWER, FollowerMovement_SidestepLeft
	end

FollowerSidestepRightScript::
	applymovement FOLLOWER, FollowerMovement_SidestepRight
	end

FollowerMoveUnderPlayerScript::
; 7D:465A - the follower steps (or hops) onto the player's tile.
; Set wFollowerPartyIndex to 0 (slow), 1 (normal) or 2 (fast) first.
	callasm FollowerBuildMoveUnderPlayer
	iffalse .move
	callasm FollowerHoverSpeciesSpecial
	iffalse .hop
	playsound SFX_INTRO_WHOOSH
	sjump .move
.hop
	playsound SFX_JUMP_OVER_LEDGE
.move
	applymovement FOLLOWER, wMovementBuffer
	end

FollowerJointTransitionScript::
; 7D:467A - the follower vanishes into the player (it carries the player)
	callasm FollowerStateToScriptVar
	ifnotequal 1, .done
	applymovement FOLLOWER, FollowerMovement_Hide
	callasm FollowerSetInBall
	callasm FollowerRemoveObject
.done
	end

FollowerReleaseAfterTransitionScript::
; 7D:4691 - the follower reappears under the player after a transition
	callasm FollowerRelease
	iffalse .done
	callasm FollowerReloadGfx
	callasm FollowerFacePlayer
.done
	end

FollowerFieldMoveScript::
; 03:4AE8 + 7D:4E91 + 7D:4BC1 - when the follower uses a field move, it jumps
; into the player, pops out toward the target and returns beside the player
	callasm FollowerIsFieldMoveUser
	iffalse .done
	loadmem wFollowerPartyIndex, 2 ; fast: transitions shouldn't keep the player waiting
	scall FollowerMoveUnderPlayerScript
	waitsfx
	; The player may have used the move immediately after a warp, before
	; the follower had a chance to step out from under them.
	applymovement FOLLOWER, FollowerMovement_Show
	readvar VAR_FACING
	ifequal UP, .up
	ifequal DOWN, .down
	ifequal LEFT, .left
	applymovement FOLLOWER, FollowerMovement_BigStepRight
	applymovement FOLLOWER, FollowerMovement_FixFacing
	applymovement FOLLOWER, FollowerMovement_BigStepLeft
	sjump .back
.up
	applymovement FOLLOWER, FollowerMovement_BigStepUp
	applymovement FOLLOWER, FollowerMovement_FixFacing
	applymovement FOLLOWER, FollowerMovement_BigStepDown
	sjump .back
.down
	applymovement FOLLOWER, FollowerMovement_BigStepDown
	applymovement FOLLOWER, FollowerMovement_FixFacing
	applymovement FOLLOWER, FollowerMovement_BigStepUp
	sjump .back
.left
	applymovement FOLLOWER, FollowerMovement_BigStepLeft
	applymovement FOLLOWER, FollowerMovement_FixFacing
	applymovement FOLLOWER, FollowerMovement_BigStepRight
.back
	applymovement FOLLOWER, FollowerMovement_UnfixFacing
	scall FollowerRepositionScript
	faceobject FOLLOWER, PLAYER
.done
	end

FollowerRepositionScript::
; 7D:4BAA - step out from under the player
	callasm FollowerStateToScriptVar
	ifnotequal 1, .done
	callasm FollowerBuildReposition
	applymovement FOLLOWER, wMovementBuffer
.done
	end

FollowerSurfScript::
; 03:4FB8 - recall the follower, or let it carry the player if it is surfing
	callasm FollowerSetSurfUser
	callasm FollowerIsFieldMoveUser
	iftrue .follower_surfs
	farscall FollowerAnimatedRecallScript
	end
.follower_surfs
	loadmem wFollowerPartyIndex, 2 ; fast: transitions shouldn't keep the player waiting
	scall FollowerMoveUnderPlayerScript
	scall FollowerJointTransitionScript
	end

FollowerGetOnBikeScript::
; 03:5C97
	farscall FollowerAnimatedRecallScript
	callasm FollowerMarkModeChange
	end

FollowerGetOffBikeScript::
; 03:5CBF
	scall FollowerReleaseWithPlacementScript
	loadmem wFollowerSurfSlot, 0
	end

FollowerFlyDepartureScript::
; 03:514B - the follower that flies carries the player; others are recalled
	callasm FollowerIsFieldMoveUser
	iftrue .flier
	farscall FollowerAnimatedRecallScript
	end
.flier
	loadmem wFollowerPartyIndex, 2 ; fast: transitions shouldn't keep the player waiting
	scall FollowerMoveUnderPlayerScript
	scall FollowerJointTransitionScript
	end

FollowerDigDepartureScript::
; 03:5376 - Dig, Escape Rope and Teleport
	callasm FollowerStateToScriptVar
	ifnotequal 1, .done
	loadmem wFollowerPartyIndex, 2 ; fast: transitions shouldn't keep the player waiting
	scall FollowerMoveUnderPlayerScript
	scall FollowerJointTransitionScript
.done
	end

FollowerArrivalScript::
; 03:51D4 / 03:53F6 - release the follower after Fly, Dig, Teleport
	; it reappears on the player's tile and steps out from there (released
	; beside the player instead, the reposition step would carry it a second
	; tile away or back onto the player)
	loadmem wFollowerPartyIndex, FOLLOWER_PENDING_SURF_LAND
	scall FollowerReleaseAfterTransitionScript
	callasm FollowerStateToScriptVar
	ifnotequal 1, .done
	; landed in a doorway or cave mouth: the player walks out of it next, so
	; the follower waits hidden under the player, as after entering a door
	callasm FollowerArrivalOnWarpTile
	iftrue .done
	scall FollowerRepositionScript
.done
	end

FollowerMovement_HideFaceDown:
	hide_object
	turn_head DOWN
	step_end

FollowerMovement_Hide:
	hide_object
	step_end

FollowerMovement_Show:
	show_object
	step_end

FollowerMovement_SpinFromUp:
; 7D:46BE - closed ball, rays, open ball (release)
; 60fps: CC held each frame for one 30fps update plus the turn (4 frames)
	turn_head LEFT
	step_sleep 3
	turn_head UP
	step_sleep 3
	turn_head DOWN
	step_sleep 3
	step_end

FollowerMovement_SpinFromDown:
; 7D:46C5 - open ball, rays closing, closed ball (recall)
; 60fps: CC held each frame for one 30fps update plus the turn (4 frames)
	turn_head DOWN
	step_sleep 3
	turn_head UP
	step_sleep 3
	turn_head LEFT
	step_sleep 3
	step_end

FollowerMovement_FixFacing:
	fix_facing
	step_end

FollowerMovement_UnfixFacing:
	remove_fixed_facing
	step_end

FollowerMovement_BigStepDown:
	big_step DOWN
	step_end

FollowerMovement_BigStepUp:
	big_step UP
	step_end

FollowerMovement_BigStepLeft:
	big_step LEFT
	step_end

FollowerMovement_BigStepRight:
	big_step RIGHT
	step_end

INCLUDE "engine/overworld/follower_talk.asm"

FollowerMovement_SidestepDown:
	big_step DOWN
	step_end

FollowerMovement_SidestepUp:
	big_step UP
	step_end

FollowerMovement_SidestepLeft:
	big_step LEFT
	step_end

FollowerMovement_SidestepRight:
	big_step RIGHT
	step_end
