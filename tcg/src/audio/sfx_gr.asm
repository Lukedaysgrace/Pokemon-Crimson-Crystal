; The sound effects of the second game, and the same code as in sfx.asm to play them,
; which has to be in the same bank. See Music1_CheckForNewSound

SFX_PlaySFX_2:
	jp SFX_Play_2

SFX_UpdateSFX_2:
	jp SFX_Update_2

SFX_Play_2:
	sub FIRST_GR_SFX
	ld hl, NumberOfSFX_2
	cp [hl]
	jr nc, .invalidID
	add a
	ld c, a
	ld b, $0
	ld a, [wSFXIsPlaying]
	or a
	jr z, .no_sfx_playing
	call Func_fc279_2
.no_sfx_playing
	ld a, TRUE
	ld [wSFXIsPlaying], a
	ld hl, SFXHeaderPointers_2
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [hli]
	ld [wdd8c], a
	ld [wde54], a
	ld de, wSFXCommandPointers
	ld c, $0
.loop_cmd_ptrs
	ld a, [wde54]
	rrca
	ld [wde54], a
	jr nc, .skip_cmd_ptr
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	inc de
	push hl
	ld hl, wSFXPitchOffsets
	add hl, bc
	ld [hl], $0
	ld hl, wde33
	add hl, bc
	ld [hl], $1
	pop hl
	jr .next_cmd_ptr
.skip_cmd_ptr
	inc de
	inc de
.next_cmd_ptr
	inc c
	ld a, $4
	cp c
	jr nz, .loop_cmd_ptrs
.invalidID
	ret

SFX_Update_2:
	ld a, [wdd8c]
	or a
	jr nz, .asm_fc063
	call Func_fc26c_2
	ret
.asm_fc063
	xor a
	ld b, a
	ld c, a
	ld a, [wdd8c]
	ld [wde54], a
.asm_fc06c
	ld hl, wde54
	ld a, [hl]
	rrca
	ld [hl], a
	jr nc, .asm_fc08d
	ld hl, wde33
	add hl, bc
	ld a, [hl]
	dec a
	jr z, .asm_fc082
	ld [hl], a
	call SFX_ApplyPitchOffset_2
	jr .asm_fc08d
.asm_fc082
	ld hl, wSFXCommandPointers
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call ExecuteNextSFXCommand_2
.asm_fc08d
	inc c
	ld a, c
	cp $4
	jr nz, .asm_fc06c
	ret

ExecuteNextSFXCommand_2:
	ld a, [hl]
	and $f0
	swap a
	add a
	ld e, a
	ld d, $0
	ld a, [hli]
	push hl
	and $f
	ld hl, SFX_CommandTable_2
	add hl, de
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld h, d
	ld l, e
	jp hl

SFX_CommandTable_2:
	dw SFX_frequency_2
	dw SFX_envelope_2
	dw SFX_duty_2
	dw SFX_loop_2
	dw SFX_endloop_2
	dw SFX_pitch_offset_2
	dw SFX_wait_2
	dw SFX_wave_2
	dw SFX_pan_2
	dw SFX_sweep_2
	dw SFX_unused_2
	dw SFX_unused_2
	dw SFX_unused_2
	dw SFX_unused_2
	dw SFX_unused_2
	dw SFX_end_2

SFX_sweep_2:
	pop hl
	ld a, [hli]
	ldh [rAUD1SWEEP], a
	jp ExecuteNextSFXCommand_2

SFX_unused_2:
	jp ExecuteNextSFXCommand_2

SFX_frequency_2:
	ld d, a ; high
	pop hl
	ld a, [hli] ; low
	ld e, a
	push hl
	ld hl, wde37
	add hl, bc
	add hl, bc
	push bc
	ld b, [hl]
	ld [hl], e
	inc hl
	ld [hl], d
	ld a, c
	cp $3
	jr nz, .not_noise_channel
	ld a, b
	xor e
	and $8
	swap a
	ld d, a
.not_noise_channel
	pop bc
	ld hl, wde2b
	add hl, bc
	ld a, [hl]
	ld [hl], $0
	or d
	ld d, a
	ld hl, rAUD1LEN
	ld a, c
	add a
	add a
	add c
	add l
	ld l, a
	ld a, [hl]
	and $c0
	ld [hli], a
	inc hl
	ld a, e
	ld [hli], a
	ld [hl], d
	pop de
Func_fc105_2:
	ld hl, wSFXCommandPointers
	add hl, bc
	add hl, bc
	ld [hl], e
	inc hl
	ld [hl], d
	ret

SFX_envelope_2:
	ld hl, wde2b
	add hl, bc
	ld a, $80
	ld [hl], a
	pop hl
	ld a, [hli]
	ld e, a
	push hl
	ld hl, rAUD1ENV
	ld a, c
	add a
	add a
	add c
	add l
	ld l, a
	ld [hl], e
	pop hl
	jp ExecuteNextSFXCommand_2

SFX_duty_2:
	swap a
	ld e, a
	ld hl, rAUD1LEN
	ld a, c
	add a
	add a
	add c
	add l
	ld l, a
	ld [hl], e
	pop hl
	jp ExecuteNextSFXCommand_2

SFX_loop_2:
	ld hl, wde43
	add hl, bc
	add hl, bc
	pop de
	ld a, [de]
	inc de
	ld [hl], e
	inc hl
	ld [hl], d
	ld hl, wde3f
	add hl, bc
	ld [hl], a
	ld l, e
	ld h, d
	jp ExecuteNextSFXCommand_2

SFX_endloop_2:
	ld hl, wde3f
	add hl, bc
	ld a, [hl]
	dec a
	jr z, .asm_fc162
	ld [hl], a
	ld hl, wde43
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop de
	jp ExecuteNextSFXCommand_2
.asm_fc162
	pop hl
	jp ExecuteNextSFXCommand_2

SFX_pitch_offset_2:
	ld hl, wSFXPitchOffsets
	add hl, bc
	ld e, l
	ld d, h
	pop hl
	ld a, [hli]
	ld [de], a
	jp ExecuteNextSFXCommand_2

SFX_wait_2:
	ld a, c
	cp $3
	jr nz, .not_noise_channel
	call Func_fc1cd_2
	jr .applied_pitch_offset
.not_noise_channel
	call SFX_ApplyPitchOffset_2
.applied_pitch_offset
	ld hl, wde33
	add hl, bc
	ld e, l
	ld d, h
	pop hl
	ld a, [hli]
	ld [de], a
	ld e, l
	ld d, h
	jp Func_fc105_2

SFX_ApplyPitchOffset_2:
	ld hl, wSFXPitchOffsets
	add hl, bc
	ld a, [hl]
	or a
	jr z, .no_pitch_offset
	ld hl, wde37
	add hl, bc
	add hl, bc
	bit 7, a
	jr z, .positive
; negative
	xor $ff ; cpl
	inc a
	ld d, a
	ld a, [hl]
	sub d
	ld [hli], a
	ld e, a
	ld a, [hl]
	sbc b ; b is 0
	jr .got_result
.positive
	ld d, a
	ld a, [hl]
	add d
	ld [hli], a
	ld e, a
	ld a, [hl]
	adc b
.got_result
	ld [hl], a
	ld hl, wde2b
	add hl, bc
	ld d, [hl]
	ld [hl], $0
	or d
	ld d, a
	ld hl, rAUD1LEN
	ld a, c
	add a
	add a
	add c
	add l
	ld l, a
	ld a, [hl]
	and $c0
	ld [hli], a
	inc hl
	ld a, e
	ld [hli], a
	ld [hl], d
.no_pitch_offset
	ret

Func_fc1cd_2:
	ld hl, wde32
	ld a, [hl]
	or a
	jr z, .no_pitch_offset
	ld hl, wde3d
	bit 7, a
	jr z, .positive
	xor $ff ; cpl
	inc a
	ld d, a
	ld e, [hl]
	ld a, e
	sub d
	ld [hl], a
	jr .asm_fc1ea
.positive
	ld d, a
	ld e, [hl]
	ld a, e
	add d
	ld [hl], a
.asm_fc1ea
	ld d, a
	xor e
	and $8
	swap a
	ld hl, wde2e
	ld e, [hl]
	ld [hl], $0
	or e
	ld e, a
	ld hl, rAUD4LEN
	xor a
	ld [hli], a
	inc hl
	ld a, d
	ld [hli], a
	ld [hl], e
.no_pitch_offset
	ret

SFX_wave_2:
	add a
	ld d, $0
	ld e, a
	ld hl, SFX_WaveInstruments_2
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, AUD3ENA_OFF
	ldh [rAUD3ENA], a
	ld b, d
	ld de, AUD3WAVERAM
.asm_fc215
	ld a, [hli]
	ld [de], a
	inc de
	inc b
	ld a, b
	cp AUD3WAVE_SIZE
	jr nz, .asm_fc215
	ld a, $1
	ld [wMusicWaveChange], a
	ld a, AUD3ENA_ON
	ldh [rAUD3ENA], a
	ld b, $0
	pop hl
	jp ExecuteNextSFXCommand_2

SFX_pan_2:
	pop hl
	ld a, [hli]
	push hl
	push bc
	inc c
	ld e, %11101110
.loop_rotate_masks
	dec c
	jr z, .got_masks
	rlca
	rlc e
	jr .loop_rotate_masks
.got_masks
	ld d, a
	ld hl, wdd85
	ld a, [hl]
	and e
	or d
	ld [hl], a
	pop bc
	pop hl
	jp ExecuteNextSFXCommand_2

SFX_end_2:
	ld e, c
	inc e
	ld a, $7f
.asm_fc24d
	rlca
	dec e
	jr nz, .asm_fc24d
	ld e, a
	ld a, [wdd8c]
	and e
	ld [wdd8c], a
	ld a, c
	rlca
	rlca
	add c
	ld e, a
	ld d, b ; 0
	ld a, c
	or a
	jr nz, .no_sweep
	ld a, AUD1SWEEP_DOWN
	ldh [rAUD1SWEEP], a
.no_sweep
	ld hl, rAUD1ENV
	add hl, de
	ld a, AUD1ENV_UP
	ld [hli], a
	inc hl
	swap a
	ld [hl], a
	pop hl
	ret

Func_fc26c_2:
	xor a
	ld [wSFXIsPlaying], a
	ld [wSfxPriority], a
	ld a, $80
	ld [wCurSfxID], a
	ret

; bug, these instructions are supposed to be
; loading to hardware registers, not loading from them
Func_fc279_2:
	ld a, $8
	ldh a, [rAUD1ENV]
	ldh a, [rAUD2ENV]
	ldh a, [rAUD3LEVEL]
	ldh a, [rAUD4ENV]
	ld a, $80
	ldh a, [rAUD1HIGH]
	ldh a, [rAUD2HIGH]
	ldh a, [rAUD4GO]
	xor a
	ld [wdd8c], a
	ret

NumberOfSFX_2:
	db NUM_SFX - FIRST_GR_SFX

SFXHeaderPointers_2:
	table_width 2
	dw Sfx_Fireball
	dw Sfx_ContinuousFireball
	dw Sfx_BenchManipulation
	dw Sfx_PsychicBeam
	dw Sfx_PsychicBeam_Bench
	dw Sfx_BoulderSmash
	dw Sfx_MegaPunch
	dw Sfx_PsyPunch
	dw Sfx_SludgePunch
	dw Sfx_IcePunch
	dw Sfx_Kick
	dw Sfx_TailSlap
	dw Sfx_TailWhip
	dw Sfx_Slap
	dw Sfx_QuestionMark_Bench
	dw Sfx_SkullBash
	dw Sfx_CoinHurl
	dw Sfx_Teleport
	dw Sfx_FollowMe
	dw Sfx_Swift
	dw Sfx_3dAttack
	dw Sfx_DryUp
	dw Sfx_FocusBlast
	dw Sfx_FocusBlast_Bench
	dw Sfx_BoneToss_Bench
	dw Sfx_CoinHurl_Bench
	dw Sfx_BigSnore
	dw Sfx_RazorLeaf
	dw Sfx_Guillotine
	dw Sfx_VinePull
	dw Sfx_Perplex
	dw Sfx_NineTails
	dw Sfx_BoneHeadbutt
	dw Sfx_DrillDive
	dw Sfx_DarkSong
	assert_table_length NUM_SFX - FIRST_GR_SFX

Sfx_Fireball:
	db %1001
	dw Sfx_Fireball_Ch1
	dw Sfx_Fireball_Ch2

Sfx_ContinuousFireball:
	db %1001
	dw Sfx_ContinuousFireball_Ch1
	dw Sfx_ContinuousFireball_Ch2

Sfx_BenchManipulation:
	db %0001
	dw Sfx_BenchManipulation_Ch1

Sfx_PsychicBeam:
	db %1001
	dw Sfx_PsychicBeam_Ch1
	dw Sfx_PsychicBeam_Ch2

Sfx_PsychicBeam_Bench:
	db %1001
	dw Sfx_PsychicBeam_Bench_Ch1
	dw Sfx_PsychicBeam_Bench_Ch2

Sfx_BoulderSmash:
	db %1001
	dw Sfx_BoulderSmash_Ch1
	dw Sfx_BoulderSmash_Ch2

Sfx_MegaPunch:
	db %1001
	dw Sfx_MegaPunch_Ch1
	dw Sfx_MegaPunch_Ch2

Sfx_PsyPunch:
	db %0001
	dw Sfx_PsyPunch_Ch1

Sfx_SludgePunch:
	db %1001
	dw Sfx_SludgePunch_Ch1
	dw Sfx_SludgePunch_Ch2

Sfx_IcePunch:
	db %0001
	dw Sfx_IcePunch_Ch1

Sfx_Kick:
	db %1001
	dw Sfx_Kick_Ch1
	dw Sfx_Kick_Ch2

Sfx_TailSlap:
	db %1001
	dw Sfx_TailSlap_Ch1
	dw Sfx_TailSlap_Ch2

Sfx_TailWhip:
	db %0001
	dw Sfx_TailWhip_Ch1

Sfx_Slap:
	db %1001
	dw Sfx_Slap_Ch1
	dw Sfx_Slap_Ch2

Sfx_QuestionMark_Bench:
	db %0001
	dw Sfx_QuestionMark_Bench_Ch1

Sfx_SkullBash:
	db %1001
	dw Sfx_SkullBash_Ch1
	dw Sfx_SkullBash_Ch2

Sfx_CoinHurl:
	db %1001
	dw Sfx_CoinHurl_Ch1
	dw Sfx_CoinHurl_Ch2

Sfx_Teleport:
	db %1001
	dw Sfx_Teleport_Ch1
	dw Sfx_Teleport_Ch2

Sfx_FollowMe:
	db %0001
	dw Sfx_FollowMe_Ch1

Sfx_Swift:
	db %0001
	dw Sfx_Swift_Ch1

Sfx_3dAttack:
	db %0001
	dw Sfx_3dAttack_Ch1

Sfx_DryUp:
	db %1000
	dw Sfx_DryUp_Ch1

Sfx_FocusBlast:
	db %1001
	dw Sfx_FocusBlast_Ch1
	dw Sfx_FocusBlast_Ch2

Sfx_FocusBlast_Bench:
	db %1001
	dw Sfx_FocusBlast_Bench_Ch1
	dw Sfx_FocusBlast_Bench_Ch2

Sfx_BoneToss_Bench:
	db %1001
	dw Sfx_BoneToss_Bench_Ch1
	dw Sfx_BoneToss_Bench_Ch2

Sfx_CoinHurl_Bench:
	db %1001
	dw Sfx_CoinHurl_Bench_Ch1
	dw Sfx_CoinHurl_Bench_Ch2

Sfx_BigSnore:
	db %1001
	dw Sfx_BigSnore_Ch1
	dw Sfx_BigSnore_Ch2

Sfx_RazorLeaf:
	db %1000
	dw Sfx_RazorLeaf_Ch1

Sfx_Guillotine:
	db %1001
	dw Sfx_Guillotine_Ch1
	dw Sfx_Guillotine_Ch2

Sfx_VinePull:
	db %0001
	dw Sfx_VinePull_Ch1

Sfx_Perplex:
	db %0001
	dw Sfx_Perplex_Ch1

Sfx_NineTails:
	db %1001
	dw Sfx_NineTails_Ch1
	dw Sfx_NineTails_Ch2

Sfx_BoneHeadbutt:
	db %1001
	dw Sfx_BoneHeadbutt_Ch1
	dw Sfx_BoneHeadbutt_Ch2

Sfx_DrillDive:
	db %1001
	dw Sfx_DrillDive_Ch1
	dw Sfx_DrillDive_Ch2

Sfx_DarkSong:
	db %0001
	dw Sfx_DarkSong_Ch1

SFX_WaveInstruments_2:
	dw .wave0
	dw .wave1
	dw .wave2
	dw .wave3
	dw .wave4

.wave0
	dn $7,$9,$b,$d,$f,$f,$f,$f,$f,$f,$f,$f,$f,$d,$b,$9,$7,$5,$3,$1,$0,$0,$0,$0,$0,$0,$0,$0,$0,$1,$3,$5

.wave1
	dn $0,$1,$1,$2,$2,$3,$3,$4,$4,$5,$5,$6,$6,$7,$7,$7,$8,$8,$9,$9,$a,$a,$b,$b,$c,$c,$d,$d,$e,$e,$f,$f

.wave2
	dn $4,$6,$8,$a,$c,$c,$c,$c,$c,$c,$c,$c,$c,$a,$8,$6,$4,$2,$1,$1,$0,$0,$0,$0,$0,$0,$0,$0,$0,$1,$1,$2

.wave3
	dn $7,$a,$d,$f,$f,$f,$d,$a,$7,$4,$1,$0,$0,$0,$1,$4,$7,$a,$d,$f,$f,$f,$d,$a,$7,$4,$1,$0,$0,$0,$1,$4

.wave4
	dn $e,$e,$e,$e,$e,$e,$e,$e,$e,$e,$e,$e,$e,$e,$e,$e,$0,$0,$0,$0,$0,$0,$0,$0,$0,$0,$0,$0,$0,$0,$0,$0

INCLUDE "audio/sfx/sfx_fireball.asm"
INCLUDE "audio/sfx/sfx_continuous_fireball.asm"
INCLUDE "audio/sfx/sfx_bench_manipulation.asm"
INCLUDE "audio/sfx/sfx_psychic_beam.asm"
INCLUDE "audio/sfx/sfx_psychic_beam_bench.asm"
INCLUDE "audio/sfx/sfx_boulder_smash.asm"
INCLUDE "audio/sfx/sfx_mega_punch.asm"
INCLUDE "audio/sfx/sfx_psypunch.asm"
INCLUDE "audio/sfx/sfx_sludge_punch.asm"
INCLUDE "audio/sfx/sfx_ice_punch.asm"
INCLUDE "audio/sfx/sfx_kick.asm"
INCLUDE "audio/sfx/sfx_tail_slap.asm"
INCLUDE "audio/sfx/sfx_tail_whip.asm"
INCLUDE "audio/sfx/sfx_slap.asm"
INCLUDE "audio/sfx/sfx_question_mark_bench.asm"
INCLUDE "audio/sfx/sfx_skull_bash.asm"
INCLUDE "audio/sfx/sfx_coin_hurl.asm"
INCLUDE "audio/sfx/sfx_teleport.asm"
INCLUDE "audio/sfx/sfx_follow_me.asm"
INCLUDE "audio/sfx/sfx_swift.asm"
INCLUDE "audio/sfx/sfx_3d_attack.asm"
INCLUDE "audio/sfx/sfx_dry_up.asm"
INCLUDE "audio/sfx/sfx_focus_blast.asm"
INCLUDE "audio/sfx/sfx_focus_blast_bench.asm"
INCLUDE "audio/sfx/sfx_bone_toss_bench.asm"
INCLUDE "audio/sfx/sfx_coin_hurl_bench.asm"
INCLUDE "audio/sfx/sfx_big_snore.asm"
INCLUDE "audio/sfx/sfx_razor_leaf.asm"
INCLUDE "audio/sfx/sfx_guillotine.asm"
INCLUDE "audio/sfx/sfx_vine_pull.asm"
INCLUDE "audio/sfx/sfx_perplex.asm"
INCLUDE "audio/sfx/sfx_nine_tails.asm"
INCLUDE "audio/sfx/sfx_bone_headbutt.asm"
INCLUDE "audio/sfx/sfx_drill_dive.asm"
INCLUDE "audio/sfx/sfx_dark_song.asm"
