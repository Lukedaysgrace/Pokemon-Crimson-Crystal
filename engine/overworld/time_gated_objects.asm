; Update NPCs with time windows and day/night music while the player stays on
; a map.
; Called every frame, but only acts once per hour, when no script is running
; and the player stands still.

RefreshTimeGatedMapState::
	ldh a, [hHours]
	ld hl, wTimeGatedRefreshHour
	cp [hl]
	ret z
	ld a, [wScriptRunning]
	and a
	ret nz
	ld a, [wPlayerStepFlags]
	and a
	ret nz
	ldh a, [hHours]
	ld [wTimeGatedRefreshHour], a

	call RefreshNightMapMusic
	call RerunTimedObjectCallback

	; Goldenrod handles its own objects (GoldenrodCityRefreshTrashClock).
	ld a, [wMapGroup]
	cp GROUP_GOLDENROD_CITY
	jr nz, RefreshTimeWindowObjects
	ld a, [wMapNumber]
	cp MAP_GOLDENROD_CITY
	ret z
	; fallthrough

RefreshTimeWindowObjects:
; Show or hide objects with an hour or time of day window, like
; LoadObjectMasks.
	ld e, FALSE ; e = something was unmasked
	ld bc, wMapObjects + OBJECT_LENGTH
	ld a, 1
.loop
	ldh [hMapObjectIndexBuffer], a
	ld hl, MAPOBJECT_SPRITE
	add hl, bc
	ld a, [hl]
	and a
	jr z, .next
	ld hl, MAPOBJECT_HOUR
	add hl, bc
	ld a, [hl]
	cp -1
	jr nz, .timed
	ld hl, MAPOBJECT_TIMEOFDAY
	add hl, bc
	ld a, [hl]
	cp -1
	jr z, .next ; no time window: map-load masking stays authoritative
.timed
	push de
	push bc
	call CheckObjectTime ; carry: outside its window
	pop bc
	ld a, -1
	jr c, .got_wanted
	push bc
	call TimeGatedObjectFlagMask
	pop bc
.got_wanted
	pop de
	ld d, a ; d = wanted mask (0 shown, -1 hidden)
	push de
	ldh a, [hMapObjectIndexBuffer]
	ld e, a
	ld d, 0
	ld hl, wObjectMasks
	add hl, de
	pop de
	ld a, [hl]
	cp d
	jr z, .next ; already right
	ld a, d
	and a
	jr z, .show
	; hide it, deleting its object struct if it is on screen
	push de
	push bc
	ldh a, [hMapObjectIndexBuffer]
	call DeleteObjectStruct
	pop bc
	pop de
	jr .next

.show
	; Don't spawn an NPC on the player. Try again next frame.
	ld hl, MAPOBJECT_X_COORD
	add hl, bc
	ld a, [hl]
	sub 4
	ld d, a
	ld a, [wXCoord]
	cp d
	jr nz, .unmask
	ld hl, MAPOBJECT_Y_COORD
	add hl, bc
	ld a, [hl]
	sub 4
	ld d, a
	ld a, [wYCoord]
	cp d
	jr nz, .unmask
	ld a, -1
	ld [wTimeGatedRefreshHour], a
	jr .next
.unmask
	push de
	call UnmaskObject ; hMapObjectIndexBuffer
	pop de
	ld e, TRUE

.next
	ld hl, OBJECT_LENGTH
	add hl, bc
	ld b, h
	ld c, l
	ldh a, [hMapObjectIndexBuffer]
	inc a
	cp NUM_OBJECTS
	jp nz, .loop

	ld a, e
	and a
	ret z
	; spawn the newly unmasked objects that are in view
	farcall InitializeVisibleSprites
	ret

TimeGatedObjectFlagMask:
; bc = map object. a = 0 if its event flag lets it show, -1 if not.
	ld hl, MAPOBJECT_EVENT_FLAG
	add hl, bc
	ld a, [hli]
	ld e, a
	ld a, [hl]
	ld d, a
	cp -1
	jr nz, .check
	ld a, e
	cp -1
	jr z, .shown
	jr .hidden
.check
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	jr nz, .hidden
.shown
	xor a
	ret
.hidden
	ld a, -1
	ret

RerunTimedObjectCallback:
; Some maps show visitors in their MAPCALLBACK_OBJECTS script, so run it
; again.
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	ld hl, TimedObjectCallbackMaps
.find
	ld a, [hli]
	cp -1
	ret z
	cp b
	ld a, [hli]
	jr nz, .find
	cp c
	jr nz, .find
	ld a, MAPCALLBACK_OBJECTS
	jp RunMapCallback

TimedObjectCallbackMaps:
	map_id BLACKTHORN_CITY  ; Santos (Saturday)
	map_id ROUTE_29         ; Tuscany (Tuesday)
	map_id ROUTE_32         ; Frieda (Friday)
	map_id ROUTE_36         ; Arthur (Thursday)
	map_id ROUTE_37         ; Sunny (Sunday)
	map_id ROUTE_40         ; Monica (Monday)
	map_id ROUTE_45         ; Gramps (Friday night)
	map_id LAKE_OF_RAGE     ; Wesley (Wednesday)
	db -1

RefreshNightMapMusic:
; Switch between day and night music, unless something else is playing.
	ld a, [wMusicFade]
	and a
	ret nz
	ld a, [wMapMusic]
	ld c, a
	ld hl, wMusicID
	cp [hl]
	ret nz
	inc hl
	ld a, [hl]
	and a
	ret nz
	call ChangeMusicForTimeOfDay ; c = the song for this time of day
	ld a, [wMapMusic]
	cp c
	ret z
	ld a, c
	ld [wMapMusic], a
	ld [wMusicFadeID], a
	xor a
	ld [wMusicFadeID + 1], a
	ld a, 8
	ld [wMusicFade], a
	ret
