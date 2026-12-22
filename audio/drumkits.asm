Drumkits:
	dw Drumkit0
	dw Drumkit1
	dw Drumkit2
	dw Drumkit3
	dw Drumkit4
	dw Drumkit5
	dw Drumkit6
	dw Drumkit_Empty ; Drumkit7 (no song uses kit 7)
; softer kits for night music: kit $8+n is a softer kit $n
	dw Drumkit0S ; Drumkit8
	dw Drumkit1S ; Drumkit9
	dw Drumkit_Empty ; Drumkit10 (no song uses kit 2)
	dw Drumkit3S ; Drumkit11
	dw Drumkit4S ; Drumkit12
	dw Drumkit5S ; Drumkit13

Drumkit0:
	dw Drum00    ; rest
	dw Snare1    ; c
	dw Snare2    ; c#
	dw Snare3    ; d
	dw Snare4    ; d#
	dw Drum05    ; e
	dw Triangle1 ; f
	dw Triangle2 ; f#
	dw HiHat1    ; g
	dw Snare5    ; g#
	dw Snare6    ; a
	dw Snare7    ; a#
	dw HiHat2    ; b
Drumkit1:
	dw Drum00
	dw HiHat1
	dw Snare5
	dw Snare6
	dw Snare7
	dw HiHat2
	dw HiHat3
	dw Snare8
	dw Triangle3
	dw Triangle4
	dw Snare9
	dw Snare10
	dw Snare11
Drumkit2:
	dw Drum00
	dw Snare1
	dw Snare9
	dw Snare10
	dw Snare11
	dw Drum05
	dw Triangle1
	dw Triangle2
	dw HiHat1
	dw Snare5
	dw Snare6
	dw Snare7
	dw HiHat2
Drumkit3:
	dw Drum21
	dw Snare12
	dw Snare13
	dw Snare14
	dw Kick1
	dw Triangle5
	dw Drum20
	dw Drum27
	dw Drum28
	dw Drum29
	dw Drum21
	dw Kick2
	dw Crash2
Drumkit4:
	dw Drum21
	dw Drum20
	dw Snare13
	dw Snare14
	dw Kick1
	dw Drum33
	dw Triangle5
	dw Drum35
	dw Drum31
	dw Drum32
	dw Drum36
	dw Kick2
	dw Crash1
Drumkit5:
	dw Drum00
	dw Snare9
	dw Snare10
	dw Snare11
	dw Drum27
	dw Drum28
	dw Drum29
	dw Drum05
	dw Triangle1
	dw Crash1
	dw Snare14
	dw Snare13
	dw Kick2

Drumkit6:
; Rocket Executive battle kit
	dw Drum00      ; rest
	dw RocketKick  ; c  K
	dw RocketSnare ; c# S
	dw RocketGhost ; d  g
	dw RocketHat   ; d# h
	dw RocketOpen  ; e  o
	dw RocketCrash ; f  X
	dw RocketTomHi ; f# T
	dw RocketTomMid; g  M
	dw RocketTomLo ; g# L
	dw RocketRoll  ; a  R
	dw RocketHatSoft ; a# q
	dw RocketClap  ; b  P

Drum00:
; unused
	noise C#,  1, $11, $00
	endchannel

Snare1:
	noise C#,  1, $c1, $33
	endchannel

Snare2:
	noise C#,  1, $b1, $33
	endchannel

Snare3:
	noise C#,  1, $a1, $33
	endchannel

Snare4:
	noise C#,  1, $81, $33
	endchannel

Drum05:
	noise C#,  8, $84, $37
	noise C#,  7, $84, $36
	noise C#,  6, $83, $35
	noise C#,  5, $83, $34
	noise C#,  4, $82, $33
	noise C#,  3, $81, $32
	endchannel

Triangle1:
	noise C#,  1, $51, $2a
	endchannel

Triangle2:
	noise C#,  2, $41, $2b
	noise C#,  1, $61, $2a
	endchannel

HiHat1:
	noise C#,  1, $81, $10
	endchannel

Snare5:
	noise C#,  1, $82, $23
	endchannel

Snare6:
	noise C#,  1, $82, $25
	endchannel

Snare7:
	noise C#,  1, $82, $26
	endchannel

HiHat2:
	noise C#,  1, $a1, $10
	endchannel

HiHat3:
	noise C#,  1, $a2, $11
	endchannel

Snare8:
	noise C#,  1, $a2, $50
	endchannel

Triangle3:
	noise C#,  1, $a1, $18
	noise C#,  1, $31, $33
	endchannel

Triangle4:
	noise C#,  3, $91, $28
	noise C#,  1, $71, $18
	endchannel

Snare9:
	noise C#,  1, $91, $22
	endchannel

Snare10:
	noise C#,  1, $71, $22
	endchannel

Snare11:
	noise C#,  1, $61, $22
	endchannel

Drum20:
	noise C#,  1, $11, $11
	endchannel

Drum21:
	endchannel

Snare12:
	noise C#,  1, $91, $33
	endchannel

Snare13:
	noise C#,  1, $51, $32
	endchannel

Snare14:
	noise C#,  1, $81, $31
	endchannel

Kick1:
	noise C#,  1, $88, $6b
	noise C#,  1, $71, $00
	endchannel

Triangle5:
	noise D_,  1, $91, $18
	endchannel

Drum27:
	noise C#,  8, $92, $10
	endchannel

Drum28:
	noise D_,  4, $91, $00
	noise D_,  4, $11, $00
	endchannel

Drum29:
	noise D_,  4, $91, $11
	noise D_,  4, $11, $00
	endchannel

Crash1:
	noise D_,  4, $88, $15
	noise C#,  1, $65, $12
	endchannel

Drum31:
	noise D_,  4, $51, $21
	noise D_,  4, $11, $11
	endchannel

Drum32:
	noise D_,  4, $51, $50
	noise D_,  4, $11, $11
	endchannel

Drum33:
	noise C#,  1, $a1, $31
	endchannel

Crash2:
	noise C#,  1, $84, $12
	endchannel

Drum35:
	noise D_,  4, $81, $00
	noise D_,  4, $11, $00
	endchannel

Drum36:
	noise D_,  4, $81, $21
	noise D_,  4, $11, $11
	endchannel

Kick2:
	noise C#,  1, $a8, $6b
	noise C#,  1, $71, $00
	endchannel

RocketKick:
; tonal 7-bit thump with a noise click tail, as in drumkit 3's kicks
	noise C#, 1, $c8, $6b
	noise C#, 1, $71, $00
	endchannel

RocketHatSoft:
	noise C#, 1, $41, $00
	endchannel

RocketSnare:
; crisp short snare, a louder take on drumkit 3's Snare12
	noise C#, 1, $c1, $33
	endchannel

RocketGhost:
	noise C#, 1, $51, $32
	endchannel

RocketRoll:
	noise C#, 1, $81, $31
	endchannel

RocketClap:
	noise C#, 1, $e1, $33
	noise C#, 1, $11, $33
	noise C#, 1, $d2, $23
	endchannel

RocketHat:
; off-beat "tss", as drumkit 3's Crash2
	noise C#, 1, $84, $12
	endchannel

RocketOpen:
	noise C#, 1, $93, $01
	endchannel

RocketCrash:
	noise C#, 1, $a8, $6b
	noise C#, 1, $f5, $12
	endchannel

RocketTomHi:
	noise C#, 1, $e2, $1e
	noise C#, 2, $c2, $1f
	noise C#, 4, $a2, $2d
	endchannel

RocketTomMid:
	noise C#, 1, $e2, $1f
	noise C#, 2, $c2, $2d
	noise C#, 4, $a2, $2f
	endchannel

RocketTomLo:
	noise C#, 1, $e2, $2d
	noise C#, 2, $c2, $2f
	noise C#, 4, $a2, $3e
	endchannel

Drumkit0S:
	dw Drum00
	dw Snare2
	dw Snare3
	dw Snare4
	dw Snare4_Soft
	dw Drum05
	dw Triangle1_Soft
	dw Triangle2_Soft
	dw HiHat1_Soft
	dw Snare5_Soft
	dw Snare6_Soft
	dw Snare7_Soft
	dw HiHat1

Drumkit1S:
	dw Drum00
	dw HiHat1_Soft
	dw Snare5_Soft
	dw Snare6_Soft
	dw Snare7_Soft
	dw HiHat2_Soft
	dw HiHat3_Soft
	dw Snare8_Soft
	dw Triangle3_Soft
	dw Triangle4_Soft
	dw Snare9_Soft
	dw Snare10_Soft
	dw Snare11_Soft

Drumkit_Empty:
Drumkit3S:
	dw Drum21
	dw Snare12_Soft
	dw Snare13_Soft
	dw Snare14_Soft
	dw Kick1_Soft
	dw Triangle5_Soft
	dw Drum20
	dw Drum27_Soft
	dw Drum28_Soft
	dw Drum29_Soft
	dw Drum21
	dw Kick2_Soft
	dw Crash2_Soft

Drumkit4S:
	dw Drum00
	dw Drum20
	dw Snare13_Soft
	dw Snare14_Soft
	dw Kick1_Soft
	dw Drum33_Soft
	dw Triangle5_Soft
	dw Drum35_Soft
	dw Drum31_Soft
	dw Drum32_Soft
	dw Drum36_Soft
	dw Kick2_Soft
	dw Crash1

Drumkit5S:
	dw Drum00
	dw Snare9_Soft
	dw Snare10_Soft
	dw Snare11_Soft
	dw Drum27_Soft
	dw Drum28_Soft
	dw Drum29_Soft
	dw Drum05
	dw Triangle1_Soft
	dw Crash1
	dw Snare14_Soft
	dw Snare13_Soft
	dw Kick2_Soft

; Softer noise notes for the night drumkits
Snare12_Soft:
	noise_note 32, 8, 1, 51
	sound_ret

Snare13_Soft:
	noise_note 32, 4, 1, 50
	sound_ret

Snare14_Soft:
	noise_note 32, 7, 1, 49
	sound_ret

Kick1_Soft:
	noise_note 32, 7, 8, 107
	noise_note 32, 6, 1, 0
	sound_ret

Triangle5_Soft:
	noise_note 48, 8, 1, 24
	sound_ret

Drum27_Soft:
	noise_note 39, 8, 2, 16
	sound_ret

Drum28_Soft:
	noise_note 51, 8, 1, 0
	noise_note 51, 1, 1, 0
	sound_ret

Drum29_Soft:
	noise_note 51, 8, 1, 17
	noise_note 51, 1, 1, 0
	sound_ret

Drum31_Soft:
	noise_note 51, 4, 1, 33
	noise_note 51, 1, 1, 17
	sound_ret

Drum32_Soft:
	noise_note 51, 4, 1, 80
	noise_note 51, 1, 1, 17
	sound_ret

Drum33_Soft:
	noise_note 32, 9, 1, 49
	sound_ret

Drum35_Soft:
	noise_note 51, 7, 1, 0
	noise_note 51, 1, 1, 0
	sound_ret

Drum36_Soft:
	noise_note 51, 7, 1, 33
	noise_note 51, 1, 1, 17
	sound_ret

Snare4_Soft:
	noise_note 32, 7, 1, 51
	sound_ret

Snare5_Soft:
	noise_note 32, 7, 2, 35
	sound_ret

Snare6_Soft:
	noise_note 32, 7, 2, 37
	sound_ret

Snare7_Soft:
	noise_note 32, 7, 2, 38
	sound_ret

Snare8_Soft:
	noise_note 32, 9, 2, 80
	sound_ret

Snare9_Soft:
	noise_note 32, 8, 1, 34
	sound_ret

Snare10_Soft:
	noise_note 32, 6, 1, 34
	sound_ret

Snare11_Soft:
	noise_note 32, 5, 1, 34
	sound_ret

Kick2_Soft:
	noise_note 32, 9, 8, 107
	noise_note 32, 6, 1, 0
	sound_ret

Crash2_Soft:
	noise_note 32, 7, 4, 18
	sound_ret

Triangle1_Soft:
	noise_note 32, 6, 1, 42
	sound_ret

Triangle2_Soft:
	noise_note 33, 3, 1, 43
	noise_note 32, 5, 1, 42
	sound_ret

Triangle3_Soft:
	noise_note 32, 9, 1, 24
	noise_note 32, 2, 1, 51
	sound_ret

Triangle4_Soft:
	noise_note 34, 8, 1, 40
	noise_note 32, 6, 1, 24
	sound_ret

HiHat1_Soft:
	noise_note 32, 7, 1, 16
	sound_ret

HiHat2_Soft:
	noise_note 32, 9, 1, 16
	sound_ret

HiHat3_Soft:
	noise_note 32, 9, 2, 17
	sound_ret
