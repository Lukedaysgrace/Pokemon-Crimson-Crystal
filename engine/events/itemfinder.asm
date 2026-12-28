ItemFinder:
	farcall CheckForHiddenItems
	assert HIDDENITEM_NONE == 0 && HIDDENITEM_FAR == 1
	ld hl, .Script_NothingLeft
	and a
	jr z, .resume
	ld hl, .Script_NothingNearby
	dec a
	jr z, .resume
	ld hl, .Script_FoundSomething

.resume
	call QueueScript
	ld a, $1
	ld [wItemEffectSucceeded], a
	ret

.Respond:
; Beep more the closer the item is, then turn the player towards it.
; Set wScriptVar to the number of steps.
	farcall CheckForHiddenItems
	ld a, b
	ld [wScriptVar], a
	push bc
	; 5 beeps right here, 4 up to 2 steps away, down to 1 from 7 steps
	inc a
	srl a
	cp 4
	jr c, .got_steps
	ld a, 4
.got_steps
	ld c, a
	ld a, 5
	sub c
	ld c, a
.sfx_loop
	push bc
	ld de, SFX_SECOND_PART_OF_ITEMFINDER
	call WaitPlaySFX
	ld de, SFX_TRANSACTION
	call WaitPlaySFX
	pop bc
	dec c
	jr nz, .sfx_loop
	pop bc
	ld a, b
	and a
	ret z ; it's right here
	ld a, c
	add a
	add a
	ld e, a
	ld d, PLAYER
	farcall ApplyObjectFacing
	ret

.Script_FoundSomething:
	reloadmappart
	special UpdateTimePals
	callasm .Respond
	iffalse .RightHere
	writetext .Text_FoundSomething
	closetext
	end

.RightHere:
	writetext .Text_RightHere
	closetext
	end

.Script_NothingNearby:
	reloadmappart
	special UpdateTimePals
	writetext .Text_NothingNearby
	closetext
	end

.Script_NothingLeft:
	reloadmappart
	special UpdateTimePals
	writetext .Text_NothingLeft
	closetext
	end

.Text_FoundSomething:
	; Yes! ITEMFINDER indicates there's an item nearby.
	text_far UnknownText_0x1c0a77
	text_end

.Text_RightHere:
	; ITEMFINDER is going wild! It must be right here!
	text_far _ItemfinderRightHereText
	text_end

.Text_NothingNearby:
	; Nope! ITEMFINDER isn't responding.
	text_far UnknownText_0x1c0aa9
	text_end

.Text_NothingLeft:
	; Nope! There's no hidden item around here.
	text_far _ItemfinderNothingLeftText
	text_end
