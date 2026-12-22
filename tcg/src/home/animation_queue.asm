ResetAnimationQueue::
	ldh a, [hBankROM]
	push af
	ld a, BANK(_ResetAnimationQueue)
	call BankswitchROM
	call _ResetAnimationQueue
	pop af
	call BankswitchROM
	ret

FinishQueuedAnimations::
	ldh a, [hBankROM]
	push af
	ld a, BANK(ClearAndDisableQueuedAnimations)
	call BankswitchROM
	call ClearAndDisableQueuedAnimations
	jr c, .skip_clear_frame_func
	xor a
	ld [wDoFrameFunction + 0], a
	ld [wDoFrameFunction + 1], a
.skip_clear_frame_func
	call ZeroObjectPositions
	ld a, TRUE
	ld [wVBlankOAMCopyToggle], a
	pop af
	call BankswitchROM
	ret
