; Map music goes on from where a battle cut in, instead of starting over.
; Whenever the map's song is stopped, SaveMapSong notes where it was. After a
; battle, ResumeMapMusic (home/audio.asm) asks ResumeSong to go on from there.

SaveMapSong:
; Called with the music off, just before the sound engine drops the song that's
; playing. Does nothing unless that song is wMapMusic. Preserves bc and de.
; This can run during VBlank (see FadeMusic), so it must not use farcall.
	ld a, [wMapMusic]
	and a
	ret z
	push bc
	push de
	ld e, a
	ld d, FALSE ; is any channel on?
	ld c, NUM_MUSIC_CHANS
	ld hl, wChannel1MusicID
.check_channel
	ld a, [hli]
	ld b, a
	inc hl
	inc hl
	assert CHANNEL_FLAGS1 == CHANNEL_MUSIC_ID + 3
	bit SOUND_CHANNEL_ON, [hl]
	jr z, .next_channel
	ld d, TRUE
	ld a, b
	cp e
	jr nz, .done ; another song is playing
.next_channel
	ld a, c
	ld bc, CHANNEL_STRUCT_LENGTH - 3
	add hl, bc
	ld c, a
	dec c
	jr nz, .check_channel
	dec d
	jr nz, .done ; nothing is playing

	ldh a, [rSVBK]
	push af
	ld a, BANK(wSavedSong)
	ldh [rSVBK], a
	ld a, e
	ld [wSavedSong], a
	ld a, [wMusicNoiseSampleSet]
	ld [wSavedSongNoiseSampleSet], a
	ld hl, wChannel1JumpCondition
	ld de, wSavedSongJumpConditions
	ld bc, NUM_MUSIC_CHANS
	call CopyBytes
	ld hl, wChannel1
	ld de, wSavedSongChannels
	ld bc, CHANNEL_STRUCT_LENGTH * NUM_MUSIC_CHANS
	call CopyBytes
	pop af
	ldh [rSVBK], a
.done
	pop de
	pop bc
	ret

ResumeSong::
; Go on with song e from where it was stopped, and return carry. If that isn't
; the song that was saved, return no carry. The sound must be off.
	ld a, e
	and a
	ret z
	push bc
	push de
	ldh a, [rSVBK]
	push af
	ld a, BANK(wSavedSong)
	ldh [rSVBK], a
	ld hl, wSavedSong
	ld a, [hl]
	cp e
	jr nz, .no
	ld [hl], MUSIC_NONE ; only once
	call MusicOff
	ld a, e
	ld [wMusicID], a
	xor a
	ld [wMusicID + 1], a
	ld a, [wSavedSongNoiseSampleSet]
	ld [wMusicNoiseSampleSet], a
	ld hl, wSavedSongJumpConditions
	ld de, wChannel1JumpCondition
	ld bc, NUM_MUSIC_CHANS
	call CopyBytes
	ld hl, wSavedSongChannels
	ld de, wChannel1
	ld bc, CHANNEL_STRUCT_LENGTH * NUM_MUSIC_CHANS
	call CopyBytes
	call MusicOn
	pop af
	ldh [rSVBK], a
	scf
	jr .end

.no
	pop af
	ldh [rSVBK], a
	and a
.end
	pop de
	pop bc
	ret
