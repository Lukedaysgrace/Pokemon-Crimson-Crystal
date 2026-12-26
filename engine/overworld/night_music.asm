ChangeMusicForTimeOfDay::
; in/out: c = music ID
; Swap day songs for their night versions at night, and back again by day.
	ld hl, NightMusicTable
	ld a, [wTimeOfDay]
	cp NITE_F
	jr z, .night
.day
	ld a, [hli]
	cp -1
	ret z
	ld a, [hli]
	cp c
	jr nz, .day
	dec hl
	dec hl
	ld c, [hl]
	ret

.night
	ld a, [hli]
	cp -1
	ret z
	cp c
	ld a, [hli]
	jr nz, .night
	ld c, a
	ret

INCLUDE "data/maps/night_music.asm"
