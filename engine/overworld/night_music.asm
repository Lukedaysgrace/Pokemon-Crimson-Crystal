ChangeMusicForTimeOfDay::
; in/out: c = music ID
; At night, swap a day song for its night version (data/maps/night_music.asm).
; Otherwise, swap a night version back to its day song.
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
