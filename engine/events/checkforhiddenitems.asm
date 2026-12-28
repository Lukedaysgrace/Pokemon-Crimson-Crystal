CheckForHiddenItems:
; Look for the closest hidden item on the screen that has not been found yet.
; Return a = HIDDENITEM_NONE:   there are none left in this map
;            HIDDENITEM_FAR:    there are, but not on the screen
;            HIDDENITEM_NEARBY: found one. b = how many steps away it is, and
;                               c = the direction to it (not if b is 0)
	call GetMapScriptsBank
	ld [wBuffer1], a
	xor a ; HIDDENITEM_NONE
	ld [wBuffer3], a
	dec a
	ld [wBuffer4], a ; steps to the closest one
; Get the pointer for the first bg_event in the map...
	ld hl, wCurMapBGEventsPointer
	ld a, [hli]
	ld h, [hl]
	ld l, a
; ... before even checking to see if there are any BG events on this map.
	ld a, [wCurMapBGEventCount]
	and a
	jr z, .done
.loop
	ld [wBuffer2], a
	push hl
	call .GetFarByte
	ld e, a ; y
	call .GetFarByte
	ld d, a ; x
	call .GetFarByte
	cp BGEVENT_ITEM
	jr nz, .next
; Has this item already been found?
	push de
	ld a, [wBuffer1]
	call GetFarHalfword
	ld a, [wBuffer1]
	call GetFarHalfword
	ld d, h
	ld e, l
	ld b, CHECK_FLAG
	call EventFlagAction
	pop de
	ld a, c
	and a
	jr nz, .next

	ld a, [wBuffer3]
	and a
	jr nz, .there_are_some
	ld a, HIDDENITEM_FAR
	ld [wBuffer3], a
.there_are_some
; Is it on the screen? The player is one step left of the middle.
	ld a, [wYCoord]
	add SCREEN_HEIGHT / 4
	sub e
	jr c, .next
	cp SCREEN_HEIGHT / 2
	jr nc, .next
	ld a, [wXCoord]
	add SCREEN_WIDTH / 4
	sub d
	jr c, .next
	cp SCREEN_WIDTH / 2
	jr nc, .next
	call .GetSteps
	ld a, [wBuffer4]
	cp b
	jr c, .next
	jr z, .next
	ld a, b
	ld [wBuffer4], a
	ld a, c
	ld [wBuffer5], a
	ld a, HIDDENITEM_NEARBY
	ld [wBuffer3], a

.next
	pop hl
	ld bc, BG_EVENT_SIZE
	add hl, bc
	ld a, [wBuffer2]
	dec a
	jr nz, .loop

.done
	ld a, [wBuffer4]
	ld b, a
	ld a, [wBuffer5]
	ld c, a
	ld a, [wBuffer3]
	ret

.GetSteps:
; b = steps from the player to x = d, y = e; c = the direction that is longer
	ld b, DOWN
	ld a, [wYCoord]
	ld c, a
	ld a, e
	sub c
	jr nc, .got_y
	cpl
	inc a
	ld b, UP
.got_y
	ld e, a
	ld c, RIGHT
	ld a, [wXCoord]
	ld h, a
	ld a, d
	sub h
	jr nc, .got_x
	cpl
	inc a
	ld c, LEFT
.got_x
	cp e
	jr nc, .sideways
	ld c, b
.sideways
	add e
	ld b, a
	ret

.GetFarByte:
	ld a, [wBuffer1]
	call GetFarByte
	inc hl
	ret
