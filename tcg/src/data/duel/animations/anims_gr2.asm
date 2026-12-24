; duel animations of the second game

AnimData235:: ; DUEL_ANIM_TELEPORT
	frame_table AnimFrameTableGR_4Bb
	frame_data 0, 2, 0, 0
	frame_data 1, 2, 0, 0
	frame_data 2, 2, 0, 0
	frame_data 3, 2, 0, 0
	frame_data 4, 2, 0, 0
	frame_data 5, 2, 0, 0
	frame_data 6, 2, 0, 0
	frame_data 7, 2, 0, 0
	frame_data 8, 2, 0, 0
	frame_data 9, 2, 0, 0
	frame_data 10, 2, 0, 0
	frame_data 11, 2, 0, 0
	frame_data 12, 2, 0, 0
	frame_data 13, 2, 0, 0
	frame_data 14, 2, 0, 0
	frame_data 15, 2, 0, 0
	frame_data 16, 2, 0, 0
	frame_data 17, 2, 0, 0
	frame_data 18, 2, 0, 0
	frame_data 19, 2, 0, 0
	frame_data 20, 2, 0, 0
	frame_data 21, 2, 0, 0
	frame_data 22, 2, 0, 0
	frame_data 23, 2, 0, 0
	frame_data 24, 2, 0, 0
	frame_data 25, 2, 0, 0
	frame_data 26, 2, 0, 0
	frame_data 27, 2, 0, 0
	frame_data 28, 2, 0, 0
	frame_data 29, 2, 0, 0
	frame_data 30, 2, 0, 0
	frame_data 31, 2, 0, 0
	frame_data 32, 2, 0, 0
	frame_data 33, 2, 0, 0
	frame_data 34, 2, 0, 0
	frame_data 35, 2, 0, 0
	frame_data 36, 2, 0, 0
	frame_data 37, 2, 0, 0
	frame_data 38, 2, 0, 0
	frame_data 39, 2, 0, 0
	frame_data 40, 2, 0, 0
	frame_data 40, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_4Bb::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5
	dw .frame_6
	dw .frame_7
	dw .frame_8
	dw .frame_9
	dw .frame_10
	dw .frame_11
	dw .frame_12
	dw .frame_13
	dw .frame_14
	dw .frame_15
	dw .frame_16
	dw .frame_17
	dw .frame_18
	dw .frame_19
	dw .frame_20
	dw .frame_21
	dw .frame_22
	dw .frame_23
	dw .frame_24
	dw .frame_25
	dw .frame_26
	dw .frame_27
	dw .frame_28
	dw .frame_29
	dw .frame_30
	dw .frame_31
	dw .frame_32
	dw .frame_33
	dw .frame_34
	dw .frame_35
	dw .frame_36
	dw .frame_37
	dw .frame_38
	dw .frame_39
	dw .frame_40

.frame_0
	db 8 ; size
	db -24, 24, $02, 0
	db -24, 16, $00, 0
	db -24, 8, $02, 0
	db -24, 0, $00, 0
	db -24, -8, $02, 0
	db -24, -16, $00, 0
	db -24, -24, $02, 0
	db -24, -32, $00, 0

.frame_1
	db 8 ; size
	db -24, -32, $02, OAM_XFLIP
	db -24, -24, $00, OAM_XFLIP
	db -24, -16, $02, OAM_XFLIP
	db -24, -8, $00, OAM_XFLIP
	db -24, 0, $02, OAM_XFLIP
	db -24, 8, $00, OAM_XFLIP
	db -24, 16, $02, OAM_XFLIP
	db -24, 24, $00, OAM_XFLIP

.frame_2
	db 8 ; size
	db -24, 24, $06, 0
	db -24, 16, $04, 0
	db -24, 8, $06, 0
	db -24, 0, $04, 0
	db -24, -8, $06, 0
	db -24, -16, $04, 0
	db -24, -24, $06, 0
	db -24, -32, $04, 0

.frame_3
	db 8 ; size
	db -24, -32, $06, OAM_XFLIP
	db -24, -24, $04, OAM_XFLIP
	db -24, -16, $06, OAM_XFLIP
	db -24, -8, $04, OAM_XFLIP
	db -24, 0, $06, OAM_XFLIP
	db -24, 8, $04, OAM_XFLIP
	db -24, 16, $06, OAM_XFLIP
	db -24, 24, $04, OAM_XFLIP

.frame_4
	db 16 ; size
	db -24, 24, $0a, 0
	db -16, 24, $0b, 0
	db -24, 16, $08, 0
	db -16, 16, $09, 0
	db -24, 8, $0a, 0
	db -16, 8, $0b, 0
	db -24, 0, $08, 0
	db -16, 0, $09, 0
	db -24, -8, $0a, 0
	db -16, -8, $0b, 0
	db -24, -16, $08, 0
	db -16, -16, $09, 0
	db -24, -24, $0a, 0
	db -16, -24, $0b, 0
	db -24, -32, $08, 0
	db -16, -32, $09, 0

.frame_5
	db 16 ; size
	db -24, -32, $0a, OAM_XFLIP
	db -16, -32, $0b, OAM_XFLIP
	db -24, -24, $08, OAM_XFLIP
	db -16, -24, $09, OAM_XFLIP
	db -24, -16, $0a, OAM_XFLIP
	db -16, -16, $0b, OAM_XFLIP
	db -24, -8, $08, OAM_XFLIP
	db -16, -8, $09, OAM_XFLIP
	db -24, 0, $0a, OAM_XFLIP
	db -16, 0, $0b, OAM_XFLIP
	db -24, 8, $08, OAM_XFLIP
	db -16, 8, $09, OAM_XFLIP
	db -24, 16, $0a, OAM_XFLIP
	db -16, 16, $0b, OAM_XFLIP
	db -24, 24, $08, OAM_XFLIP
	db -16, 24, $09, OAM_XFLIP

.frame_6
	db 16 ; size
	db -24, 24, $0e, 0
	db -16, 24, $0f, 0
	db -24, 16, $0c, 0
	db -16, 16, $0d, 0
	db -24, 8, $0e, 0
	db -16, 8, $0f, 0
	db -24, 0, $0c, 0
	db -16, 0, $0d, 0
	db -24, -8, $0e, 0
	db -16, -8, $0f, 0
	db -24, -16, $0c, 0
	db -16, -16, $0d, 0
	db -24, -24, $0e, 0
	db -16, -24, $0f, 0
	db -24, -32, $0c, 0
	db -16, -32, $0d, 0

.frame_7
	db 16 ; size
	db -24, -32, $0e, OAM_XFLIP
	db -16, -32, $0f, OAM_XFLIP
	db -24, -24, $0c, OAM_XFLIP
	db -16, -24, $0d, OAM_XFLIP
	db -24, -16, $0e, OAM_XFLIP
	db -16, -16, $0f, OAM_XFLIP
	db -24, -8, $0c, OAM_XFLIP
	db -16, -8, $0d, OAM_XFLIP
	db -24, 0, $0e, OAM_XFLIP
	db -16, 0, $0f, OAM_XFLIP
	db -24, 8, $0c, OAM_XFLIP
	db -16, 8, $0d, OAM_XFLIP
	db -24, 16, $0e, OAM_XFLIP
	db -16, 16, $0f, OAM_XFLIP
	db -24, 24, $0c, OAM_XFLIP
	db -16, 24, $0d, OAM_XFLIP

.frame_8
	db 24 ; size
	db -8, 24, $02, 0
	db -8, 16, $00, 0
	db -8, 8, $02, 0
	db -8, 0, $00, 0
	db -8, -8, $02, 0
	db -8, -16, $00, 0
	db -8, -24, $02, 0
	db -8, -32, $00, 0
	db -24, 24, $12, 0
	db -16, 24, $13, 0
	db -24, 16, $10, 0
	db -16, 16, $11, 0
	db -24, 8, $12, 0
	db -16, 8, $13, 0
	db -24, 0, $10, 0
	db -16, 0, $11, 0
	db -24, -8, $12, 0
	db -16, -8, $13, 0
	db -24, -16, $10, 0
	db -16, -16, $11, 0
	db -24, -24, $12, 0
	db -16, -24, $13, 0
	db -24, -32, $10, 0
	db -16, -32, $11, 0

.frame_9
	db 24 ; size
	db -8, -32, $02, OAM_XFLIP
	db -8, -24, $00, OAM_XFLIP
	db -8, -16, $02, OAM_XFLIP
	db -8, -8, $00, OAM_XFLIP
	db -8, 0, $02, OAM_XFLIP
	db -8, 8, $00, OAM_XFLIP
	db -8, 16, $02, OAM_XFLIP
	db -8, 24, $00, OAM_XFLIP
	db -24, -32, $12, OAM_XFLIP
	db -16, -32, $13, OAM_XFLIP
	db -24, -24, $10, OAM_XFLIP
	db -16, -24, $11, OAM_XFLIP
	db -24, -16, $12, OAM_XFLIP
	db -16, -16, $13, OAM_XFLIP
	db -24, -8, $10, OAM_XFLIP
	db -16, -8, $11, OAM_XFLIP
	db -24, 0, $12, OAM_XFLIP
	db -16, 0, $13, OAM_XFLIP
	db -24, 8, $10, OAM_XFLIP
	db -16, 8, $11, OAM_XFLIP
	db -24, 16, $12, OAM_XFLIP
	db -16, 16, $13, OAM_XFLIP
	db -24, 24, $10, OAM_XFLIP
	db -16, 24, $11, OAM_XFLIP

.frame_10
	db 24 ; size
	db -8, 24, $06, 0
	db -8, 16, $04, 0
	db -8, 8, $06, 0
	db -8, 0, $04, 0
	db -8, -8, $06, 0
	db -8, -16, $04, 0
	db -8, -24, $06, 0
	db -8, -32, $04, 0
	db -24, 24, $16, 0
	db -16, 24, $17, 0
	db -24, 16, $14, 0
	db -16, 16, $15, 0
	db -24, 8, $16, 0
	db -16, 8, $17, 0
	db -24, 0, $14, 0
	db -16, 0, $15, 0
	db -24, -8, $16, 0
	db -16, -8, $17, 0
	db -24, -16, $14, 0
	db -16, -16, $15, 0
	db -24, -24, $16, 0
	db -16, -24, $17, 0
	db -24, -32, $14, 0
	db -16, -32, $15, 0

.frame_11
	db 24 ; size
	db -8, -32, $06, OAM_XFLIP
	db -8, -24, $04, OAM_XFLIP
	db -8, -16, $06, OAM_XFLIP
	db -8, -8, $04, OAM_XFLIP
	db -8, 0, $06, OAM_XFLIP
	db -8, 8, $04, OAM_XFLIP
	db -8, 16, $06, OAM_XFLIP
	db -8, 24, $04, OAM_XFLIP
	db -24, -32, $16, OAM_XFLIP
	db -16, -32, $17, OAM_XFLIP
	db -24, -24, $14, OAM_XFLIP
	db -16, -24, $15, OAM_XFLIP
	db -24, -16, $16, OAM_XFLIP
	db -16, -16, $17, OAM_XFLIP
	db -24, -8, $14, OAM_XFLIP
	db -16, -8, $15, OAM_XFLIP
	db -24, 0, $16, OAM_XFLIP
	db -16, 0, $17, OAM_XFLIP
	db -24, 8, $14, OAM_XFLIP
	db -16, 8, $15, OAM_XFLIP
	db -24, 16, $16, OAM_XFLIP
	db -16, 16, $17, OAM_XFLIP
	db -24, 24, $14, OAM_XFLIP
	db -16, 24, $15, OAM_XFLIP

.frame_12
	db 32 ; size
	db -8, 24, $0a, 0
	db 0, 24, $0b, 0
	db -8, 16, $08, 0
	db 0, 16, $09, 0
	db -8, 8, $0a, 0
	db 0, 8, $0b, 0
	db -8, 0, $08, 0
	db 0, 0, $09, 0
	db -8, -8, $0a, 0
	db 0, -8, $0b, 0
	db -8, -16, $08, 0
	db 0, -16, $09, 0
	db -8, -24, $0a, 0
	db 0, -24, $0b, 0
	db -8, -32, $08, 0
	db 0, -32, $09, 0
	db -24, 24, $1a, 0
	db -16, 24, $1b, 0
	db -24, 16, $18, 0
	db -16, 16, $19, 0
	db -24, 8, $1a, 0
	db -16, 8, $1b, 0
	db -24, 0, $18, 0
	db -16, 0, $19, 0
	db -24, -8, $1a, 0
	db -16, -8, $1b, 0
	db -24, -16, $18, 0
	db -16, -16, $19, 0
	db -24, -24, $1a, 0
	db -16, -24, $1b, 0
	db -24, -32, $18, 0
	db -16, -32, $19, 0

.frame_13
	db 32 ; size
	db -8, -32, $0a, OAM_XFLIP
	db 0, -32, $0b, OAM_XFLIP
	db -8, -24, $08, OAM_XFLIP
	db 0, -24, $09, OAM_XFLIP
	db -8, -16, $0a, OAM_XFLIP
	db 0, -16, $0b, OAM_XFLIP
	db -8, -8, $08, OAM_XFLIP
	db 0, -8, $09, OAM_XFLIP
	db -8, 0, $0a, OAM_XFLIP
	db 0, 0, $0b, OAM_XFLIP
	db -8, 8, $08, OAM_XFLIP
	db 0, 8, $09, OAM_XFLIP
	db -8, 16, $0a, OAM_XFLIP
	db 0, 16, $0b, OAM_XFLIP
	db -8, 24, $08, OAM_XFLIP
	db 0, 24, $09, OAM_XFLIP
	db -24, -32, $1a, OAM_XFLIP
	db -16, -32, $1b, OAM_XFLIP
	db -24, -24, $18, OAM_XFLIP
	db -16, -24, $19, OAM_XFLIP
	db -24, -16, $1a, OAM_XFLIP
	db -16, -16, $1b, OAM_XFLIP
	db -24, -8, $18, OAM_XFLIP
	db -16, -8, $19, OAM_XFLIP
	db -24, 0, $1a, OAM_XFLIP
	db -16, 0, $1b, OAM_XFLIP
	db -24, 8, $18, OAM_XFLIP
	db -16, 8, $19, OAM_XFLIP
	db -24, 16, $1a, OAM_XFLIP
	db -16, 16, $1b, OAM_XFLIP
	db -24, 24, $18, OAM_XFLIP
	db -16, 24, $19, OAM_XFLIP

.frame_14
	db 32 ; size
	db -8, 24, $0e, 0
	db 0, 24, $0f, 0
	db -8, 16, $0c, 0
	db 0, 16, $0d, 0
	db -8, 8, $0e, 0
	db 0, 8, $0f, 0
	db -8, 0, $0c, 0
	db 0, 0, $0d, 0
	db -8, -8, $0e, 0
	db 0, -8, $0f, 0
	db -8, -16, $0c, 0
	db 0, -16, $0d, 0
	db -8, -24, $0e, 0
	db 0, -24, $0f, 0
	db -8, -32, $0c, 0
	db 0, -32, $0d, 0
	db -24, 24, $1e, 0
	db -16, 24, $1f, 0
	db -24, 16, $1c, 0
	db -16, 16, $1d, 0
	db -24, 8, $1e, 0
	db -16, 8, $1f, 0
	db -24, 0, $1c, 0
	db -16, 0, $1d, 0
	db -24, -8, $1e, 0
	db -16, -8, $1f, 0
	db -24, -16, $1c, 0
	db -16, -16, $1d, 0
	db -24, -24, $1e, 0
	db -16, -24, $1f, 0
	db -24, -32, $1c, 0
	db -16, -32, $1d, 0

.frame_15
	db 32 ; size
	db -8, -32, $0e, OAM_XFLIP
	db 0, -32, $0f, OAM_XFLIP
	db -8, -24, $0c, OAM_XFLIP
	db 0, -24, $0d, OAM_XFLIP
	db -8, -16, $0e, OAM_XFLIP
	db 0, -16, $0f, OAM_XFLIP
	db -8, -8, $0c, OAM_XFLIP
	db 0, -8, $0d, OAM_XFLIP
	db -8, 0, $0e, OAM_XFLIP
	db 0, 0, $0f, OAM_XFLIP
	db -8, 8, $0c, OAM_XFLIP
	db 0, 8, $0d, OAM_XFLIP
	db -8, 16, $0e, OAM_XFLIP
	db 0, 16, $0f, OAM_XFLIP
	db -8, 24, $0c, OAM_XFLIP
	db 0, 24, $0d, OAM_XFLIP
	db -24, -32, $1e, OAM_XFLIP
	db -16, -32, $1f, OAM_XFLIP
	db -24, -24, $1c, OAM_XFLIP
	db -16, -24, $1d, OAM_XFLIP
	db -24, -16, $1e, OAM_XFLIP
	db -16, -16, $1f, OAM_XFLIP
	db -24, -8, $1c, OAM_XFLIP
	db -16, -8, $1d, OAM_XFLIP
	db -24, 0, $1e, OAM_XFLIP
	db -16, 0, $1f, OAM_XFLIP
	db -24, 8, $1c, OAM_XFLIP
	db -16, 8, $1d, OAM_XFLIP
	db -24, 16, $1e, OAM_XFLIP
	db -16, 16, $1f, OAM_XFLIP
	db -24, 24, $1c, OAM_XFLIP
	db -16, 24, $1d, OAM_XFLIP

.frame_16
	db 40 ; size
	db 8, 24, $02, 0
	db 8, 16, $00, 0
	db 8, 8, $02, 0
	db 8, 0, $00, 0
	db 8, -8, $02, 0
	db 8, -16, $00, 0
	db 8, -24, $02, 0
	db 8, -32, $00, 0
	db -8, 24, $12, 0
	db 0, 24, $13, 0
	db -8, 16, $10, 0
	db 0, 16, $11, 0
	db -8, 8, $12, 0
	db 0, 8, $13, 0
	db -8, 0, $10, 0
	db 0, 0, $11, 0
	db -8, -8, $12, 0
	db 0, -8, $13, 0
	db -8, -16, $10, 0
	db 0, -16, $11, 0
	db -8, -24, $12, 0
	db 0, -24, $13, 0
	db -8, -32, $10, 0
	db 0, -32, $11, 0
	db -24, 24, $22, 0
	db -16, 24, $23, 0
	db -24, 16, $20, 0
	db -16, 16, $21, 0
	db -24, 8, $22, 0
	db -16, 8, $23, 0
	db -24, 0, $20, 0
	db -16, 0, $21, 0
	db -24, -8, $22, 0
	db -16, -8, $23, 0
	db -24, -16, $20, 0
	db -16, -16, $21, 0
	db -24, -24, $22, 0
	db -16, -24, $23, 0
	db -24, -32, $20, 0
	db -16, -32, $21, 0

.frame_17
	db 40 ; size
	db 8, -32, $02, OAM_XFLIP
	db 8, -24, $00, OAM_XFLIP
	db 8, -16, $02, OAM_XFLIP
	db 8, -8, $00, OAM_XFLIP
	db 8, 0, $02, OAM_XFLIP
	db 8, 8, $00, OAM_XFLIP
	db 8, 16, $02, OAM_XFLIP
	db 8, 24, $00, OAM_XFLIP
	db -8, -32, $12, OAM_XFLIP
	db 0, -32, $13, OAM_XFLIP
	db -8, -24, $10, OAM_XFLIP
	db 0, -24, $11, OAM_XFLIP
	db -8, -16, $12, OAM_XFLIP
	db 0, -16, $13, OAM_XFLIP
	db -8, -8, $10, OAM_XFLIP
	db 0, -8, $11, OAM_XFLIP
	db -8, 0, $12, OAM_XFLIP
	db 0, 0, $13, OAM_XFLIP
	db -8, 8, $10, OAM_XFLIP
	db 0, 8, $11, OAM_XFLIP
	db -8, 16, $12, OAM_XFLIP
	db 0, 16, $13, OAM_XFLIP
	db -8, 24, $10, OAM_XFLIP
	db 0, 24, $11, OAM_XFLIP
	db -24, -32, $22, OAM_XFLIP
	db -16, -32, $23, OAM_XFLIP
	db -24, -24, $20, OAM_XFLIP
	db -16, -24, $21, OAM_XFLIP
	db -24, -16, $22, OAM_XFLIP
	db -16, -16, $23, OAM_XFLIP
	db -24, -8, $20, OAM_XFLIP
	db -16, -8, $21, OAM_XFLIP
	db -24, 0, $22, OAM_XFLIP
	db -16, 0, $23, OAM_XFLIP
	db -24, 8, $20, OAM_XFLIP
	db -16, 8, $21, OAM_XFLIP
	db -24, 16, $22, OAM_XFLIP
	db -16, 16, $23, OAM_XFLIP
	db -24, 24, $20, OAM_XFLIP
	db -16, 24, $21, OAM_XFLIP

.frame_18
	db 40 ; size
	db 8, 24, $06, 0
	db 8, 16, $04, 0
	db 8, 8, $06, 0
	db 8, 0, $04, 0
	db 8, -8, $06, 0
	db 8, -16, $04, 0
	db 8, -24, $06, 0
	db 8, -32, $04, 0
	db -8, 24, $16, 0
	db 0, 24, $17, 0
	db -8, 16, $14, 0
	db 0, 16, $15, 0
	db -8, 8, $16, 0
	db 0, 8, $17, 0
	db -8, 0, $14, 0
	db 0, 0, $15, 0
	db -8, -8, $16, 0
	db 0, -8, $17, 0
	db -8, -16, $14, 0
	db 0, -16, $15, 0
	db -8, -24, $16, 0
	db 0, -24, $17, 0
	db -8, -32, $14, 0
	db 0, -32, $15, 0
	db -24, 24, $26, 0
	db -16, 24, $27, 0
	db -24, 16, $24, 0
	db -16, 16, $25, 0
	db -24, 8, $26, 0
	db -16, 8, $27, 0
	db -24, 0, $24, 0
	db -16, 0, $25, 0
	db -24, -8, $26, 0
	db -16, -8, $27, 0
	db -24, -16, $24, 0
	db -16, -16, $25, 0
	db -24, -24, $26, 0
	db -16, -24, $27, 0
	db -24, -32, $24, 0
	db -16, -32, $25, 0

.frame_19
	db 40 ; size
	db 8, -32, $06, OAM_XFLIP
	db 8, -24, $04, OAM_XFLIP
	db 8, -16, $06, OAM_XFLIP
	db 8, -8, $04, OAM_XFLIP
	db 8, 0, $06, OAM_XFLIP
	db 8, 8, $04, OAM_XFLIP
	db 8, 16, $06, OAM_XFLIP
	db 8, 24, $04, OAM_XFLIP
	db -8, -32, $16, OAM_XFLIP
	db 0, -32, $17, OAM_XFLIP
	db -8, -24, $14, OAM_XFLIP
	db 0, -24, $15, OAM_XFLIP
	db -8, -16, $16, OAM_XFLIP
	db 0, -16, $17, OAM_XFLIP
	db -8, -8, $14, OAM_XFLIP
	db 0, -8, $15, OAM_XFLIP
	db -8, 0, $16, OAM_XFLIP
	db 0, 0, $17, OAM_XFLIP
	db -8, 8, $14, OAM_XFLIP
	db 0, 8, $15, OAM_XFLIP
	db -8, 16, $16, OAM_XFLIP
	db 0, 16, $17, OAM_XFLIP
	db -8, 24, $14, OAM_XFLIP
	db 0, 24, $15, OAM_XFLIP
	db -24, -32, $26, OAM_XFLIP
	db -16, -32, $27, OAM_XFLIP
	db -24, -24, $24, OAM_XFLIP
	db -16, -24, $25, OAM_XFLIP
	db -24, -16, $26, OAM_XFLIP
	db -16, -16, $27, OAM_XFLIP
	db -24, -8, $24, OAM_XFLIP
	db -16, -8, $25, OAM_XFLIP
	db -24, 0, $26, OAM_XFLIP
	db -16, 0, $27, OAM_XFLIP
	db -24, 8, $24, OAM_XFLIP
	db -16, 8, $25, OAM_XFLIP
	db -24, 16, $26, OAM_XFLIP
	db -16, 16, $27, OAM_XFLIP
	db -24, 24, $24, OAM_XFLIP
	db -16, 24, $25, OAM_XFLIP

.frame_20
	db 40 ; size
	db 8, 24, $0a, 0
	db 16, 24, $0b, 0
	db 8, 16, $08, 0
	db 16, 16, $09, 0
	db 8, 8, $0a, 0
	db 16, 8, $0b, 0
	db 8, 0, $08, 0
	db 16, 0, $09, 0
	db 8, -8, $0a, 0
	db 16, -8, $0b, 0
	db 8, -16, $08, 0
	db 16, -16, $09, 0
	db 8, -24, $0a, 0
	db 16, -24, $0b, 0
	db 8, -32, $08, 0
	db 16, -32, $09, 0
	db -8, 24, $1a, 0
	db 0, 24, $1b, 0
	db -8, 16, $18, 0
	db 0, 16, $19, 0
	db -8, 8, $1a, 0
	db 0, 8, $1b, 0
	db -8, 0, $18, 0
	db 0, 0, $19, 0
	db -8, -8, $1a, 0
	db 0, -8, $1b, 0
	db -8, -16, $18, 0
	db 0, -16, $19, 0
	db -8, -24, $1a, 0
	db 0, -24, $1b, 0
	db -8, -32, $18, 0
	db 0, -32, $19, 0
	db -24, 24, $2a, 0
	db -16, 24, $2b, 0
	db -24, 16, $28, 0
	db -16, 16, $29, 0
	db -24, 8, $2a, 0
	db -16, 8, $2b, 0
	db -24, 0, $28, 0
	db -16, 0, $29, 0

.frame_21
	db 40 ; size
	db 8, -32, $0a, OAM_XFLIP
	db 16, -32, $0b, OAM_XFLIP
	db 8, -24, $08, OAM_XFLIP
	db 16, -24, $09, OAM_XFLIP
	db 8, -16, $0a, OAM_XFLIP
	db 16, -16, $0b, OAM_XFLIP
	db 8, -8, $08, OAM_XFLIP
	db 16, -8, $09, OAM_XFLIP
	db 8, 0, $0a, OAM_XFLIP
	db 16, 0, $0b, OAM_XFLIP
	db 8, 8, $08, OAM_XFLIP
	db 16, 8, $09, OAM_XFLIP
	db 8, 16, $0a, OAM_XFLIP
	db 16, 16, $0b, OAM_XFLIP
	db 8, 24, $08, OAM_XFLIP
	db 16, 24, $09, OAM_XFLIP
	db -8, -32, $1a, OAM_XFLIP
	db 0, -32, $1b, OAM_XFLIP
	db -8, -24, $18, OAM_XFLIP
	db 0, -24, $19, OAM_XFLIP
	db -8, -16, $1a, OAM_XFLIP
	db 0, -16, $1b, OAM_XFLIP
	db -8, -8, $18, OAM_XFLIP
	db 0, -8, $19, OAM_XFLIP
	db -8, 0, $1a, OAM_XFLIP
	db 0, 0, $1b, OAM_XFLIP
	db -8, 8, $18, OAM_XFLIP
	db 0, 8, $19, OAM_XFLIP
	db -8, 16, $1a, OAM_XFLIP
	db 0, 16, $1b, OAM_XFLIP
	db -8, 24, $18, OAM_XFLIP
	db 0, 24, $19, OAM_XFLIP
	db -24, -32, $2a, OAM_XFLIP
	db -16, -32, $2b, OAM_XFLIP
	db -24, -24, $28, OAM_XFLIP
	db -16, -24, $29, OAM_XFLIP
	db -24, -16, $2a, OAM_XFLIP
	db -16, -16, $2b, OAM_XFLIP
	db -24, -8, $28, OAM_XFLIP
	db -16, -8, $29, OAM_XFLIP

.frame_22
	db 40 ; size
	db 8, 24, $0e, 0
	db 16, 24, $0f, 0
	db 8, 16, $0c, 0
	db 16, 16, $0d, 0
	db 8, 8, $0e, 0
	db 16, 8, $0f, 0
	db 8, 0, $0c, 0
	db 16, 0, $0d, 0
	db 8, -8, $0e, 0
	db 16, -8, $0f, 0
	db 8, -16, $0c, 0
	db 16, -16, $0d, 0
	db 8, -24, $0e, 0
	db 16, -24, $0f, 0
	db 8, -32, $0c, 0
	db 16, -32, $0d, 0
	db -8, 24, $1e, 0
	db 0, 24, $1f, 0
	db -8, 16, $1c, 0
	db 0, 16, $1d, 0
	db -8, 8, $1e, 0
	db 0, 8, $1f, 0
	db -8, 0, $1c, 0
	db 0, 0, $1d, 0
	db -8, -8, $1e, 0
	db 0, -8, $1f, 0
	db -8, -16, $1c, 0
	db 0, -16, $1d, 0
	db -8, -24, $1e, 0
	db 0, -24, $1f, 0
	db -8, -32, $1c, 0
	db 0, -32, $1d, 0
	db -24, 24, $2e, 0
	db -16, 24, $2f, 0
	db -24, 16, $2c, 0
	db -16, 16, $2d, 0
	db -24, 8, $2e, 0
	db -16, 8, $2f, 0
	db -24, 0, $2c, 0
	db -16, 0, $2d, 0

.frame_23
	db 40 ; size
	db 8, -32, $0e, OAM_XFLIP
	db 16, -32, $0f, OAM_XFLIP
	db 8, -24, $0c, OAM_XFLIP
	db 16, -24, $0d, OAM_XFLIP
	db 8, -16, $0e, OAM_XFLIP
	db 16, -16, $0f, OAM_XFLIP
	db 8, -8, $0c, OAM_XFLIP
	db 16, -8, $0d, OAM_XFLIP
	db 8, 0, $0e, OAM_XFLIP
	db 16, 0, $0f, OAM_XFLIP
	db 8, 8, $0c, OAM_XFLIP
	db 16, 8, $0d, OAM_XFLIP
	db 8, 16, $0e, OAM_XFLIP
	db 16, 16, $0f, OAM_XFLIP
	db 8, 24, $0c, OAM_XFLIP
	db 16, 24, $0d, OAM_XFLIP
	db -8, -32, $1e, OAM_XFLIP
	db 0, -32, $1f, OAM_XFLIP
	db -8, -24, $1c, OAM_XFLIP
	db 0, -24, $1d, OAM_XFLIP
	db -8, -16, $1e, OAM_XFLIP
	db 0, -16, $1f, OAM_XFLIP
	db -8, -8, $1c, OAM_XFLIP
	db 0, -8, $1d, OAM_XFLIP
	db -8, 0, $1e, OAM_XFLIP
	db 0, 0, $1f, OAM_XFLIP
	db -8, 8, $1c, OAM_XFLIP
	db 0, 8, $1d, OAM_XFLIP
	db -8, 16, $1e, OAM_XFLIP
	db 0, 16, $1f, OAM_XFLIP
	db -8, 24, $1c, OAM_XFLIP
	db 0, 24, $1d, OAM_XFLIP
	db -24, -32, $2e, OAM_XFLIP
	db -16, -32, $2f, OAM_XFLIP
	db -24, -24, $2c, OAM_XFLIP
	db -16, -24, $2d, OAM_XFLIP
	db -24, -16, $2e, OAM_XFLIP
	db -16, -16, $2f, OAM_XFLIP
	db -24, -8, $2c, OAM_XFLIP
	db -16, -8, $2d, OAM_XFLIP

.frame_24
	db 40 ; size
	db 8, 24, $12, 0
	db 16, 24, $13, 0
	db 8, 16, $10, 0
	db 16, 16, $11, 0
	db 8, 8, $12, 0
	db 16, 8, $13, 0
	db 8, 0, $10, 0
	db 16, 0, $11, 0
	db 8, -8, $12, 0
	db 16, -8, $13, 0
	db 8, -16, $10, 0
	db 16, -16, $11, 0
	db 8, -24, $12, 0
	db 16, -24, $13, 0
	db 8, -32, $10, 0
	db 16, -32, $11, 0
	db -8, 24, $22, 0
	db 0, 24, $23, 0
	db -8, 16, $20, 0
	db 0, 16, $21, 0
	db -8, 8, $22, 0
	db 0, 8, $23, 0
	db -8, 0, $20, 0
	db 0, 0, $21, 0
	db -8, -8, $22, 0
	db 0, -8, $23, 0
	db -8, -16, $20, 0
	db 0, -16, $21, 0
	db -8, -24, $22, 0
	db 0, -24, $23, 0
	db -8, -32, $20, 0
	db 0, -32, $21, 0
	db -24, 24, $30, 0
	db -16, 24, $31, 0
	db -24, 16, $30, 0
	db -16, 16, $31, 0
	db -24, 8, $30, 0
	db -16, 8, $31, 0
	db -24, 0, $30, 0
	db -16, 0, $31, 0

.frame_25
	db 40 ; size
	db 8, -32, $12, OAM_XFLIP
	db 16, -32, $13, OAM_XFLIP
	db 8, -24, $10, OAM_XFLIP
	db 16, -24, $11, OAM_XFLIP
	db 8, -16, $12, OAM_XFLIP
	db 16, -16, $13, OAM_XFLIP
	db 8, -8, $10, OAM_XFLIP
	db 16, -8, $11, OAM_XFLIP
	db 8, 0, $12, OAM_XFLIP
	db 16, 0, $13, OAM_XFLIP
	db 8, 8, $10, OAM_XFLIP
	db 16, 8, $11, OAM_XFLIP
	db 8, 16, $12, OAM_XFLIP
	db 16, 16, $13, OAM_XFLIP
	db 8, 24, $10, OAM_XFLIP
	db 16, 24, $11, OAM_XFLIP
	db -8, -32, $22, OAM_XFLIP
	db 0, -32, $23, OAM_XFLIP
	db -8, -24, $20, OAM_XFLIP
	db 0, -24, $21, OAM_XFLIP
	db -8, -16, $22, OAM_XFLIP
	db 0, -16, $23, OAM_XFLIP
	db -8, -8, $20, OAM_XFLIP
	db 0, -8, $21, OAM_XFLIP
	db -8, 0, $22, OAM_XFLIP
	db 0, 0, $23, OAM_XFLIP
	db -8, 8, $20, OAM_XFLIP
	db 0, 8, $21, OAM_XFLIP
	db -8, 16, $22, OAM_XFLIP
	db 0, 16, $23, OAM_XFLIP
	db -8, 24, $20, OAM_XFLIP
	db 0, 24, $21, OAM_XFLIP
	db -24, -32, $30, OAM_XFLIP
	db -16, -32, $31, OAM_XFLIP
	db -24, -24, $30, OAM_XFLIP
	db -16, -24, $31, OAM_XFLIP
	db -24, -16, $30, OAM_XFLIP
	db -16, -16, $31, OAM_XFLIP
	db -24, -8, $30, OAM_XFLIP
	db -16, -8, $31, OAM_XFLIP

.frame_26
	db 40 ; size
	db 8, 24, $16, 0
	db 16, 24, $17, 0
	db 8, 16, $14, 0
	db 16, 16, $15, 0
	db 8, 8, $16, 0
	db 16, 8, $17, 0
	db 8, 0, $14, 0
	db 16, 0, $15, 0
	db 8, -8, $16, 0
	db 16, -8, $17, 0
	db 8, -16, $14, 0
	db 16, -16, $15, 0
	db 8, -24, $16, 0
	db 16, -24, $17, 0
	db 8, -32, $14, 0
	db 16, -32, $15, 0
	db -8, 24, $26, 0
	db 0, 24, $27, 0
	db -8, 16, $24, 0
	db 0, 16, $25, 0
	db -8, 8, $26, 0
	db 0, 8, $27, 0
	db -8, 0, $24, 0
	db 0, 0, $25, 0
	db -8, -8, $26, 0
	db 0, -8, $27, 0
	db -8, -16, $24, 0
	db 0, -16, $25, 0
	db -8, -24, $26, 0
	db 0, -24, $27, 0
	db -8, -32, $24, 0
	db 0, -32, $25, 0
	db -24, 24, $30, 0
	db -16, 24, $31, 0
	db -24, 16, $30, 0
	db -16, 16, $31, 0
	db -24, 8, $30, 0
	db -16, 8, $31, 0
	db -24, 0, $30, 0
	db -16, 0, $31, 0

.frame_27
	db 40 ; size
	db 8, -32, $16, OAM_XFLIP
	db 16, -32, $17, OAM_XFLIP
	db 8, -24, $14, OAM_XFLIP
	db 16, -24, $15, OAM_XFLIP
	db 8, -16, $16, OAM_XFLIP
	db 16, -16, $17, OAM_XFLIP
	db 8, -8, $14, OAM_XFLIP
	db 16, -8, $15, OAM_XFLIP
	db 8, 0, $16, OAM_XFLIP
	db 16, 0, $17, OAM_XFLIP
	db 8, 8, $14, OAM_XFLIP
	db 16, 8, $15, OAM_XFLIP
	db 8, 16, $16, OAM_XFLIP
	db 16, 16, $17, OAM_XFLIP
	db 8, 24, $14, OAM_XFLIP
	db 16, 24, $15, OAM_XFLIP
	db -8, -32, $26, OAM_XFLIP
	db 0, -32, $27, OAM_XFLIP
	db -8, -24, $24, OAM_XFLIP
	db 0, -24, $25, OAM_XFLIP
	db -8, -16, $26, OAM_XFLIP
	db 0, -16, $27, OAM_XFLIP
	db -8, -8, $24, OAM_XFLIP
	db 0, -8, $25, OAM_XFLIP
	db -8, 0, $26, OAM_XFLIP
	db 0, 0, $27, OAM_XFLIP
	db -8, 8, $24, OAM_XFLIP
	db 0, 8, $25, OAM_XFLIP
	db -8, 16, $26, OAM_XFLIP
	db 0, 16, $27, OAM_XFLIP
	db -8, 24, $24, OAM_XFLIP
	db 0, 24, $25, OAM_XFLIP
	db -24, -32, $30, OAM_XFLIP
	db -16, -32, $31, OAM_XFLIP
	db -24, -24, $30, OAM_XFLIP
	db -16, -24, $31, OAM_XFLIP
	db -24, -16, $30, OAM_XFLIP
	db -16, -16, $31, OAM_XFLIP
	db -24, -8, $30, OAM_XFLIP
	db -16, -8, $31, OAM_XFLIP

.frame_28
	db 40 ; size
	db 8, 24, $1a, 0
	db 16, 24, $1b, 0
	db 8, 16, $18, 0
	db 16, 16, $19, 0
	db 8, 8, $1a, 0
	db 16, 8, $1b, 0
	db 8, 0, $18, 0
	db 16, 0, $19, 0
	db 8, -8, $1a, 0
	db 16, -8, $1b, 0
	db 8, -16, $18, 0
	db 16, -16, $19, 0
	db 8, -24, $1a, 0
	db 16, -24, $1b, 0
	db 8, -32, $18, 0
	db 16, -32, $19, 0
	db -8, 24, $2a, 0
	db 0, 24, $2b, 0
	db -8, 16, $28, 0
	db 0, 16, $29, 0
	db -8, 8, $2a, 0
	db 0, 8, $2b, 0
	db -8, 0, $28, 0
	db 0, 0, $29, 0
	db -8, -8, $2a, 0
	db 0, -8, $2b, 0
	db -8, -16, $28, 0
	db 0, -16, $29, 0
	db -8, -24, $2a, 0
	db 0, -24, $2b, 0
	db -8, -32, $28, 0
	db 0, -32, $29, 0
	db -24, 24, $30, 0
	db -16, 24, $31, 0
	db -24, 16, $30, 0
	db -16, 16, $31, 0
	db -24, 8, $30, 0
	db -16, 8, $31, 0
	db -24, 0, $30, 0
	db -16, 0, $31, 0

.frame_29
	db 40 ; size
	db 8, -32, $1a, OAM_XFLIP
	db 16, -32, $1b, OAM_XFLIP
	db 8, -24, $18, OAM_XFLIP
	db 16, -24, $19, OAM_XFLIP
	db 8, -16, $1a, OAM_XFLIP
	db 16, -16, $1b, OAM_XFLIP
	db 8, -8, $18, OAM_XFLIP
	db 16, -8, $19, OAM_XFLIP
	db 8, 0, $1a, OAM_XFLIP
	db 16, 0, $1b, OAM_XFLIP
	db 8, 8, $18, OAM_XFLIP
	db 16, 8, $19, OAM_XFLIP
	db 8, 16, $1a, OAM_XFLIP
	db 16, 16, $1b, OAM_XFLIP
	db 8, 24, $18, OAM_XFLIP
	db 16, 24, $19, OAM_XFLIP
	db -8, -32, $2a, OAM_XFLIP
	db 0, -32, $2b, OAM_XFLIP
	db -8, -24, $28, OAM_XFLIP
	db 0, -24, $29, OAM_XFLIP
	db -8, -16, $2a, OAM_XFLIP
	db 0, -16, $2b, OAM_XFLIP
	db -8, -8, $28, OAM_XFLIP
	db 0, -8, $29, OAM_XFLIP
	db -8, 0, $2a, OAM_XFLIP
	db 0, 0, $2b, OAM_XFLIP
	db -8, 8, $28, OAM_XFLIP
	db 0, 8, $29, OAM_XFLIP
	db -8, 16, $2a, OAM_XFLIP
	db 0, 16, $2b, OAM_XFLIP
	db -8, 24, $28, OAM_XFLIP
	db 0, 24, $29, OAM_XFLIP
	db -24, -32, $30, OAM_XFLIP
	db -16, -32, $31, OAM_XFLIP
	db -24, -24, $30, OAM_XFLIP
	db -16, -24, $31, OAM_XFLIP
	db -24, -16, $30, OAM_XFLIP
	db -16, -16, $31, OAM_XFLIP
	db -24, -8, $30, OAM_XFLIP
	db -16, -8, $31, OAM_XFLIP

.frame_30
	db 40 ; size
	db 8, 24, $1e, 0
	db 16, 24, $1f, 0
	db 8, 16, $1c, 0
	db 16, 16, $1d, 0
	db 8, 8, $1e, 0
	db 16, 8, $1f, 0
	db 8, 0, $1c, 0
	db 16, 0, $1d, 0
	db 8, -8, $1e, 0
	db 16, -8, $1f, 0
	db 8, -16, $1c, 0
	db 16, -16, $1d, 0
	db 8, -24, $1e, 0
	db 16, -24, $1f, 0
	db 8, -32, $1c, 0
	db 16, -32, $1d, 0
	db -8, 24, $2e, 0
	db 0, 24, $2f, 0
	db -8, 16, $2c, 0
	db 0, 16, $2d, 0
	db -8, 8, $2e, 0
	db 0, 8, $2f, 0
	db -8, 0, $2c, 0
	db 0, 0, $2d, 0
	db -8, -8, $2e, 0
	db 0, -8, $2f, 0
	db -8, -16, $2c, 0
	db 0, -16, $2d, 0
	db -8, -24, $2e, 0
	db 0, -24, $2f, 0
	db -8, -32, $2c, 0
	db 0, -32, $2d, 0
	db -24, 24, $30, 0
	db -16, 24, $31, 0
	db -24, 16, $30, 0
	db -16, 16, $31, 0
	db -24, 8, $30, 0
	db -16, 8, $31, 0
	db -24, 0, $30, 0
	db -16, 0, $31, 0

.frame_31
	db 40 ; size
	db 8, -32, $1e, OAM_XFLIP
	db 16, -32, $1f, OAM_XFLIP
	db 8, -24, $1c, OAM_XFLIP
	db 16, -24, $1d, OAM_XFLIP
	db 8, -16, $1e, OAM_XFLIP
	db 16, -16, $1f, OAM_XFLIP
	db 8, -8, $1c, OAM_XFLIP
	db 16, -8, $1d, OAM_XFLIP
	db 8, 0, $1e, OAM_XFLIP
	db 16, 0, $1f, OAM_XFLIP
	db 8, 8, $1c, OAM_XFLIP
	db 16, 8, $1d, OAM_XFLIP
	db 8, 16, $1e, OAM_XFLIP
	db 16, 16, $1f, OAM_XFLIP
	db 8, 24, $1c, OAM_XFLIP
	db 16, 24, $1d, OAM_XFLIP
	db -8, -32, $2e, OAM_XFLIP
	db 0, -32, $2f, OAM_XFLIP
	db -8, -24, $2c, OAM_XFLIP
	db 0, -24, $2d, OAM_XFLIP
	db -8, -16, $2e, OAM_XFLIP
	db 0, -16, $2f, OAM_XFLIP
	db -8, -8, $2c, OAM_XFLIP
	db 0, -8, $2d, OAM_XFLIP
	db -8, 0, $2e, OAM_XFLIP
	db 0, 0, $2f, OAM_XFLIP
	db -8, 8, $2c, OAM_XFLIP
	db 0, 8, $2d, OAM_XFLIP
	db -8, 16, $2e, OAM_XFLIP
	db 0, 16, $2f, OAM_XFLIP
	db -8, 24, $2c, OAM_XFLIP
	db 0, 24, $2d, OAM_XFLIP
	db -24, -32, $30, OAM_XFLIP
	db -16, -32, $31, OAM_XFLIP
	db -24, -24, $30, OAM_XFLIP
	db -16, -24, $31, OAM_XFLIP
	db -24, -16, $30, OAM_XFLIP
	db -16, -16, $31, OAM_XFLIP
	db -24, -8, $30, OAM_XFLIP
	db -16, -8, $31, OAM_XFLIP

.frame_32
	db 40 ; size
	db 8, 24, $22, 0
	db 16, 24, $23, 0
	db 8, 16, $20, 0
	db 16, 16, $21, 0
	db 8, 8, $22, 0
	db 16, 8, $23, 0
	db 8, 0, $20, 0
	db 16, 0, $21, 0
	db 8, -8, $22, 0
	db 16, -8, $23, 0
	db 8, -16, $20, 0
	db 16, -16, $21, 0
	db 8, -24, $22, 0
	db 16, -24, $23, 0
	db 8, -32, $20, 0
	db 16, -32, $21, 0
	db -8, 24, $30, 0
	db 0, 24, $31, 0
	db -8, 16, $30, 0
	db 0, 16, $31, 0
	db -8, 8, $30, 0
	db 0, 8, $31, 0
	db -8, 0, $30, 0
	db 0, 0, $31, 0
	db -8, -8, $30, 0
	db 0, -8, $31, 0
	db -8, -16, $30, 0
	db 0, -16, $31, 0
	db -8, -24, $30, 0
	db 0, -24, $31, 0
	db -8, -32, $30, 0
	db 0, -32, $31, 0
	db -24, 24, $30, 0
	db -16, 24, $31, 0
	db -24, 16, $30, 0
	db -16, 16, $31, 0
	db -24, 8, $30, 0
	db -16, 8, $31, 0
	db -24, 0, $30, 0
	db -16, 0, $31, 0

.frame_33
	db 40 ; size
	db 8, -32, $22, OAM_XFLIP
	db 16, -32, $23, OAM_XFLIP
	db 8, -24, $20, OAM_XFLIP
	db 16, -24, $21, OAM_XFLIP
	db 8, -16, $22, OAM_XFLIP
	db 16, -16, $23, OAM_XFLIP
	db 8, -8, $20, OAM_XFLIP
	db 16, -8, $21, OAM_XFLIP
	db 8, 0, $22, OAM_XFLIP
	db 16, 0, $23, OAM_XFLIP
	db 8, 8, $20, OAM_XFLIP
	db 16, 8, $21, OAM_XFLIP
	db 8, 16, $22, OAM_XFLIP
	db 16, 16, $23, OAM_XFLIP
	db 8, 24, $20, OAM_XFLIP
	db 16, 24, $21, OAM_XFLIP
	db -8, -32, $30, OAM_XFLIP
	db 0, -32, $31, OAM_XFLIP
	db -8, -24, $30, OAM_XFLIP
	db 0, -24, $31, OAM_XFLIP
	db -8, -16, $30, OAM_XFLIP
	db 0, -16, $31, OAM_XFLIP
	db -8, -8, $30, OAM_XFLIP
	db 0, -8, $31, OAM_XFLIP
	db -8, 0, $30, OAM_XFLIP
	db 0, 0, $31, OAM_XFLIP
	db -8, 8, $30, OAM_XFLIP
	db 0, 8, $31, OAM_XFLIP
	db -8, 16, $30, OAM_XFLIP
	db 0, 16, $31, OAM_XFLIP
	db -8, 24, $30, OAM_XFLIP
	db 0, 24, $31, OAM_XFLIP
	db -24, -32, $30, OAM_XFLIP
	db -16, -32, $31, OAM_XFLIP
	db -24, -24, $30, OAM_XFLIP
	db -16, -24, $31, OAM_XFLIP
	db -24, -16, $30, OAM_XFLIP
	db -16, -16, $31, OAM_XFLIP
	db -24, -8, $30, OAM_XFLIP
	db -16, -8, $31, OAM_XFLIP

.frame_34
	db 40 ; size
	db 8, 24, $26, 0
	db 16, 24, $27, 0
	db 8, 16, $24, 0
	db 16, 16, $25, 0
	db 8, 8, $26, 0
	db 16, 8, $27, 0
	db 8, 0, $24, 0
	db 16, 0, $25, 0
	db 8, -8, $26, 0
	db 16, -8, $27, 0
	db 8, -16, $24, 0
	db 16, -16, $25, 0
	db 8, -24, $26, 0
	db 16, -24, $27, 0
	db 8, -32, $24, 0
	db 16, -32, $25, 0
	db -8, 24, $30, 0
	db 0, 24, $31, 0
	db -8, 16, $30, 0
	db 0, 16, $31, 0
	db -8, 8, $30, 0
	db 0, 8, $31, 0
	db -8, 0, $30, 0
	db 0, 0, $31, 0
	db -8, -8, $30, 0
	db 0, -8, $31, 0
	db -8, -16, $30, 0
	db 0, -16, $31, 0
	db -8, -24, $30, 0
	db 0, -24, $31, 0
	db -8, -32, $30, 0
	db 0, -32, $31, 0
	db -24, 24, $30, 0
	db -16, 24, $31, 0
	db -24, 16, $30, 0
	db -16, 16, $31, 0
	db -24, 8, $30, 0
	db -16, 8, $31, 0
	db -24, 0, $30, 0
	db -16, 0, $31, 0

.frame_35
	db 40 ; size
	db 8, -32, $26, OAM_XFLIP
	db 16, -32, $27, OAM_XFLIP
	db 8, -24, $24, OAM_XFLIP
	db 16, -24, $25, OAM_XFLIP
	db 8, -16, $26, OAM_XFLIP
	db 16, -16, $27, OAM_XFLIP
	db 8, -8, $24, OAM_XFLIP
	db 16, -8, $25, OAM_XFLIP
	db 8, 0, $26, OAM_XFLIP
	db 16, 0, $27, OAM_XFLIP
	db 8, 8, $24, OAM_XFLIP
	db 16, 8, $25, OAM_XFLIP
	db 8, 16, $26, OAM_XFLIP
	db 16, 16, $27, OAM_XFLIP
	db 8, 24, $24, OAM_XFLIP
	db 16, 24, $25, OAM_XFLIP
	db -8, -32, $30, OAM_XFLIP
	db 0, -32, $31, OAM_XFLIP
	db -8, -24, $30, OAM_XFLIP
	db 0, -24, $31, OAM_XFLIP
	db -8, -16, $30, OAM_XFLIP
	db 0, -16, $31, OAM_XFLIP
	db -8, -8, $30, OAM_XFLIP
	db 0, -8, $31, OAM_XFLIP
	db -8, 0, $30, OAM_XFLIP
	db 0, 0, $31, OAM_XFLIP
	db -8, 8, $30, OAM_XFLIP
	db 0, 8, $31, OAM_XFLIP
	db -8, 16, $30, OAM_XFLIP
	db 0, 16, $31, OAM_XFLIP
	db -8, 24, $30, OAM_XFLIP
	db 0, 24, $31, OAM_XFLIP
	db -24, -32, $30, OAM_XFLIP
	db -16, -32, $31, OAM_XFLIP
	db -24, -24, $30, OAM_XFLIP
	db -16, -24, $31, OAM_XFLIP
	db -24, -16, $30, OAM_XFLIP
	db -16, -16, $31, OAM_XFLIP
	db -24, -8, $30, OAM_XFLIP
	db -16, -8, $31, OAM_XFLIP

.frame_36
	db 40 ; size
	db 8, 24, $2a, 0
	db 16, 24, $2b, 0
	db 8, 16, $28, 0
	db 16, 16, $29, 0
	db 8, 8, $2a, 0
	db 16, 8, $2b, 0
	db 8, 0, $28, 0
	db 16, 0, $29, 0
	db 8, -8, $2a, 0
	db 16, -8, $2b, 0
	db 8, -16, $28, 0
	db 16, -16, $29, 0
	db 8, -24, $2a, 0
	db 16, -24, $2b, 0
	db 8, -32, $28, 0
	db 16, -32, $29, 0
	db -8, 24, $30, 0
	db 0, 24, $31, 0
	db -8, 16, $30, 0
	db 0, 16, $31, 0
	db -8, 8, $30, 0
	db 0, 8, $31, 0
	db -8, 0, $30, 0
	db 0, 0, $31, 0
	db -8, -8, $30, 0
	db 0, -8, $31, 0
	db -8, -16, $30, 0
	db 0, -16, $31, 0
	db -8, -24, $30, 0
	db 0, -24, $31, 0
	db -8, -32, $30, 0
	db 0, -32, $31, 0
	db -24, 24, $30, 0
	db -16, 24, $31, 0
	db -24, 16, $30, 0
	db -16, 16, $31, 0
	db -24, 8, $30, 0
	db -16, 8, $31, 0
	db -24, 0, $30, 0
	db -16, 0, $31, 0

.frame_37
	db 40 ; size
	db 8, -32, $2a, OAM_XFLIP
	db 16, -32, $2b, OAM_XFLIP
	db 8, -24, $28, OAM_XFLIP
	db 16, -24, $29, OAM_XFLIP
	db 8, -16, $2a, OAM_XFLIP
	db 16, -16, $2b, OAM_XFLIP
	db 8, -8, $28, OAM_XFLIP
	db 16, -8, $29, OAM_XFLIP
	db 8, 0, $2a, OAM_XFLIP
	db 16, 0, $2b, OAM_XFLIP
	db 8, 8, $28, OAM_XFLIP
	db 16, 8, $29, OAM_XFLIP
	db 8, 16, $2a, OAM_XFLIP
	db 16, 16, $2b, OAM_XFLIP
	db 8, 24, $28, OAM_XFLIP
	db 16, 24, $29, OAM_XFLIP
	db -8, -32, $30, OAM_XFLIP
	db 0, -32, $31, OAM_XFLIP
	db -8, -24, $30, OAM_XFLIP
	db 0, -24, $31, OAM_XFLIP
	db -8, -16, $30, OAM_XFLIP
	db 0, -16, $31, OAM_XFLIP
	db -8, -8, $30, OAM_XFLIP
	db 0, -8, $31, OAM_XFLIP
	db -8, 0, $30, OAM_XFLIP
	db 0, 0, $31, OAM_XFLIP
	db -8, 8, $30, OAM_XFLIP
	db 0, 8, $31, OAM_XFLIP
	db -8, 16, $30, OAM_XFLIP
	db 0, 16, $31, OAM_XFLIP
	db -8, 24, $30, OAM_XFLIP
	db 0, 24, $31, OAM_XFLIP
	db -24, -32, $30, OAM_XFLIP
	db -16, -32, $31, OAM_XFLIP
	db -24, -24, $30, OAM_XFLIP
	db -16, -24, $31, OAM_XFLIP
	db -24, -16, $30, OAM_XFLIP
	db -16, -16, $31, OAM_XFLIP
	db -24, -8, $30, OAM_XFLIP
	db -16, -8, $31, OAM_XFLIP

.frame_38
	db 40 ; size
	db 8, 24, $2e, 0
	db 16, 24, $2f, 0
	db 8, 16, $2c, 0
	db 16, 16, $2d, 0
	db 8, 8, $2e, 0
	db 16, 8, $2f, 0
	db 8, 0, $2c, 0
	db 16, 0, $2d, 0
	db 8, -8, $2e, 0
	db 16, -8, $2f, 0
	db 8, -16, $2c, 0
	db 16, -16, $2d, 0
	db 8, -24, $2e, 0
	db 16, -24, $2f, 0
	db 8, -32, $2c, 0
	db 16, -32, $2d, 0
	db -8, -32, $30, OAM_XFLIP
	db 0, -32, $31, OAM_XFLIP
	db -8, -24, $30, OAM_XFLIP
	db 0, -24, $31, OAM_XFLIP
	db -8, -16, $30, OAM_XFLIP
	db 0, -16, $31, OAM_XFLIP
	db -8, -8, $30, OAM_XFLIP
	db 0, -8, $31, OAM_XFLIP
	db -8, 0, $30, OAM_XFLIP
	db 0, 0, $31, OAM_XFLIP
	db -8, 8, $30, OAM_XFLIP
	db 0, 8, $31, OAM_XFLIP
	db -8, 16, $30, OAM_XFLIP
	db 0, 16, $31, OAM_XFLIP
	db -8, 24, $30, OAM_XFLIP
	db 0, 24, $31, OAM_XFLIP
	db -24, -32, $30, OAM_XFLIP
	db -16, -32, $31, OAM_XFLIP
	db -24, -24, $30, OAM_XFLIP
	db -16, -24, $31, OAM_XFLIP
	db -24, -16, $30, OAM_XFLIP
	db -16, -16, $31, OAM_XFLIP
	db -24, -8, $30, OAM_XFLIP
	db -16, -8, $31, OAM_XFLIP

.frame_39
	db 40 ; size
	db 8, 24, $2e, 0
	db 16, 24, $2f, 0
	db 8, 16, $2c, 0
	db 16, 16, $2d, 0
	db 8, 8, $2e, 0
	db 16, 8, $2f, 0
	db 8, 0, $2c, 0
	db 16, 0, $2d, 0
	db 8, -8, $2e, 0
	db 16, -8, $2f, 0
	db 8, -16, $2c, 0
	db 16, -16, $2d, 0
	db 8, -24, $2e, 0
	db 16, -24, $2f, 0
	db 8, -32, $2c, 0
	db 16, -32, $2d, 0
	db -8, -32, $30, OAM_XFLIP
	db 0, -32, $31, OAM_XFLIP
	db -8, -24, $30, OAM_XFLIP
	db 0, -24, $31, OAM_XFLIP
	db -8, -16, $30, OAM_XFLIP
	db 0, -16, $31, OAM_XFLIP
	db -8, -8, $30, OAM_XFLIP
	db 0, -8, $31, OAM_XFLIP
	db -8, 0, $30, OAM_XFLIP
	db 0, 0, $31, OAM_XFLIP
	db -8, 8, $30, OAM_XFLIP
	db 0, 8, $31, OAM_XFLIP
	db -8, 16, $30, OAM_XFLIP
	db 0, 16, $31, OAM_XFLIP
	db -8, 24, $30, OAM_XFLIP
	db 0, 24, $31, OAM_XFLIP
	db -24, -32, $30, OAM_XFLIP
	db -16, -32, $31, OAM_XFLIP
	db -24, -24, $30, OAM_XFLIP
	db -16, -24, $31, OAM_XFLIP
	db -24, -16, $30, OAM_XFLIP
	db -16, -16, $31, OAM_XFLIP
	db -24, -8, $30, OAM_XFLIP
	db -16, -8, $31, OAM_XFLIP

.frame_40
	db 40 ; size
	db 8, -32, $30, OAM_XFLIP
	db 16, -32, $31, OAM_XFLIP
	db 8, -24, $30, OAM_XFLIP
	db 16, -24, $31, OAM_XFLIP
	db 8, -16, $30, OAM_XFLIP
	db 16, -16, $31, OAM_XFLIP
	db 8, -8, $30, OAM_XFLIP
	db 16, -8, $31, OAM_XFLIP
	db 8, 0, $30, OAM_XFLIP
	db 16, 0, $31, OAM_XFLIP
	db 8, 8, $30, OAM_XFLIP
	db 16, 8, $31, OAM_XFLIP
	db 8, 16, $30, OAM_XFLIP
	db 16, 16, $31, OAM_XFLIP
	db 8, 24, $30, OAM_XFLIP
	db 16, 24, $31, OAM_XFLIP
	db -8, -32, $30, OAM_XFLIP
	db 0, -32, $31, OAM_XFLIP
	db -8, -24, $30, OAM_XFLIP
	db 0, -24, $31, OAM_XFLIP
	db -8, -16, $30, OAM_XFLIP
	db 0, -16, $31, OAM_XFLIP
	db -8, -8, $30, OAM_XFLIP
	db 0, -8, $31, OAM_XFLIP
	db -8, 0, $30, OAM_XFLIP
	db 0, 0, $31, OAM_XFLIP
	db -8, 8, $30, OAM_XFLIP
	db 0, 8, $31, OAM_XFLIP
	db -8, 16, $30, OAM_XFLIP
	db 0, 16, $31, OAM_XFLIP
	db -8, 24, $30, OAM_XFLIP
	db 0, 24, $31, OAM_XFLIP
	db -24, -32, $30, OAM_XFLIP
	db -16, -32, $31, OAM_XFLIP
	db -24, -24, $30, OAM_XFLIP
	db -16, -24, $31, OAM_XFLIP
	db -24, -16, $30, OAM_XFLIP
	db -16, -16, $31, OAM_XFLIP
	db -24, -8, $30, OAM_XFLIP
	db -16, -8, $31, OAM_XFLIP

AnimData236:: ; DUEL_ANIM_FOLLOW_ME
	frame_table AnimFrameTableGR_4C
	frame_data 0, 10, 0, 0
	frame_data 1, 14, 0, 0
	frame_data 0, 6, 0, 0
	frame_data 2, 14, 0, 0
	frame_data 0, 6, 0, 0
	frame_data 1, 14, 0, 0
	frame_data 0, 6, 0, 0
	frame_data 2, 14, 0, 0
	frame_data 0, 4, 0, 0
	frame_data 3, 4, 0, 0
	frame_data 4, 4, 0, 0
	frame_data 5, 4, 0, 0
	frame_data 6, 4, 0, 0
	frame_data 7, 4, 0, 0
	frame_data 0, 14, 0, 0
	frame_data 0, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_4C::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5
	dw .frame_6
	dw .frame_7

.frame_0
	db 12 ; size
	db -16, -4, $0b, 0
	db -8, -1, $0a, 0
	db -8, -9, $09, 0
	db 0, 4, $08, 0
	db 0, -4, $07, 0
	db 0, -12, $06, 0
	db 8, 4, $05, 0
	db 8, -4, $04, 0
	db 8, -12, $03, 0
	db 16, 4, $02, 0
	db 16, -4, $01, 0
	db 16, -12, $00, 0

.frame_1
	db 12 ; size
	db -16, -4, $13, 0
	db -8, -1, $12, 0
	db -8, -9, $11, 0
	db 0, 4, $10, 0
	db 0, -4, $07, 0
	db 0, -12, $0f, 0
	db 8, 4, $0e, 0
	db 8, -4, $0d, 0
	db 8, -12, $0c, 0
	db 16, 4, $02, 0
	db 16, -4, $01, 0
	db 16, -12, $00, 0

.frame_2
	db 12 ; size
	db -16, -11, $1b, 0
	db -8, -1, $1a, 0
	db -8, -9, $19, 0
	db 0, -4, $07, 0
	db 0, 4, $18, 0
	db 0, -12, $17, 0
	db 8, 4, $16, 0
	db 8, -4, $15, 0
	db 8, -12, $14, 0
	db 16, 4, $02, 0
	db 16, -4, $01, 0
	db 16, -12, $00, 0

.frame_3
	db 13 ; size
	db -18, -7, $1c, 1
	db -16, -4, $0b, 0
	db -8, -1, $0a, 0
	db -8, -9, $09, 0
	db 0, 4, $08, 0
	db 0, -4, $07, 0
	db 0, -12, $06, 0
	db 8, 4, $05, 0
	db 8, -4, $04, 0
	db 8, -12, $03, 0
	db 16, 4, $02, 0
	db 16, -4, $01, 0
	db 16, -12, $00, 0

.frame_4
	db 13 ; size
	db -18, -7, $1d, 1
	db -16, -4, $0b, 0
	db -8, -1, $0a, 0
	db -8, -9, $09, 0
	db 0, 4, $08, 0
	db 0, -4, $07, 0
	db 0, -12, $06, 0
	db 8, 4, $05, 0
	db 8, -4, $04, 0
	db 8, -12, $03, 0
	db 16, 4, $02, 0
	db 16, -4, $01, 0
	db 16, -12, $00, 0

.frame_5
	db 16 ; size
	db -14, -3, $1e, 1 | OAM_XFLIP | OAM_YFLIP
	db -14, -11, $1e, 1 | OAM_YFLIP
	db -22, -3, $1e, 1 | OAM_XFLIP
	db -22, -11, $1e, 1
	db -16, -4, $0b, 0
	db -8, -1, $0a, 0
	db -8, -9, $09, 0
	db 0, 4, $08, 0
	db 0, -4, $07, 0
	db 0, -12, $06, 0
	db 8, 4, $05, 0
	db 8, -4, $04, 0
	db 8, -12, $03, 0
	db 16, 4, $02, 0
	db 16, -4, $01, 0
	db 16, -12, $00, 0

.frame_6
	db 21 ; size
	db -18, -7, $22, 1
	db -10, -15, $1f, 1 | OAM_YFLIP
	db -10, 1, $1f, 1 | OAM_XFLIP | OAM_YFLIP
	db -26, 1, $1f, 1 | OAM_XFLIP
	db -18, 1, $21, 1 | OAM_XFLIP
	db -18, -15, $21, 1
	db -10, -7, $20, 1 | OAM_YFLIP
	db -26, -7, $20, 1
	db -26, -15, $1f, 1
	db -16, -4, $0b, 0
	db -8, -1, $0a, 0
	db -8, -9, $09, 0
	db 0, 4, $08, 0
	db 0, -4, $07, 0
	db 0, -12, $06, 0
	db 8, 4, $05, 0
	db 8, -4, $04, 0
	db 8, -12, $03, 0
	db 16, 4, $02, 0
	db 16, -4, $01, 0
	db 16, -12, $00, 0

.frame_7
	db 17 ; size
	db -10, -7, $23, 1 | OAM_YFLIP
	db -26, -7, $23, 1
	db -18, 1, $24, 1 | OAM_XFLIP
	db -18, -15, $24, 1
	db -18, -7, $25, 1
	db -16, -4, $0b, 0
	db -8, -1, $0a, 0
	db -8, -9, $09, 0
	db 0, 4, $08, 0
	db 0, -4, $07, 0
	db 0, -12, $06, 0
	db 8, 4, $05, 0
	db 8, -4, $04, 0
	db 8, -12, $03, 0
	db 16, 4, $02, 0
	db 16, -4, $01, 0
	db 16, -12, $00, 0

AnimData237:: ; DUEL_ANIM_SWIFT
	frame_table AnimFrameTableGR_4D
	frame_data 0, 8, 96, 18
	frame_data 1, 3, 0, -3
	frame_data 2, 3, 0, -3
	frame_data 0, 3, 0, -3
	frame_data 3, 3, 0, -3
	frame_data 4, 3, 0, -3
	frame_data 0, 3, 0, -3
	frame_data 1, 3, 0, -3
	frame_data 2, 3, 0, -3
	frame_data 0, 3, 0, -3
	frame_data 3, 3, 0, -3
	frame_data 4, 3, 0, -2
	frame_data 0, 8, 0, 0
	frame_data 11, 4, 4, 0
	frame_data 10, 2, -16, 2
	frame_data 9, 2, -16, 2
	frame_data 8, 2, -16, 2
	frame_data 8, 2, -16, 2
	frame_data 8, 2, -16, 2
	frame_data 8, 2, -16, 2
	frame_data 5, 3, -4, 2
	frame_data 6, 3, 0, 0
	frame_data 7, 3, 0, 0
	frame_data 7, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_4D::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5
	dw .frame_6
	dw .frame_7
	dw .frame_8
	dw .frame_9
	dw .frame_10
	dw .frame_11

.frame_0
	db 12 ; size
	db 0, 16, $01, OAM_XFLIP
	db 0, 8, $01, 0
	db 8, -16, $01, OAM_XFLIP
	db 8, -24, $01, 0
	db -8, -8, $01, OAM_XFLIP
	db -8, -16, $01, 0
	db -8, 16, $00, OAM_XFLIP
	db 0, -16, $00, OAM_XFLIP
	db -16, -8, $00, OAM_XFLIP
	db -8, 8, $00, 0
	db 0, -24, $00, 0
	db -16, -16, $00, 0

.frame_1
	db 12 ; size
	db 0, 16, $03, OAM_XFLIP
	db 8, -16, $03, OAM_XFLIP
	db -8, -8, $03, OAM_XFLIP
	db 0, 8, $03, 0
	db 8, -24, $03, 0
	db -8, -16, $03, 0
	db -8, 16, $02, OAM_XFLIP
	db 0, -16, $02, OAM_XFLIP
	db -16, -8, $02, OAM_XFLIP
	db -8, 8, $02, 0
	db 0, -24, $02, 0
	db -16, -16, $02, 0

.frame_2
	db 6 ; size
	db 0, 12, $05, 0
	db 8, -20, $05, 0
	db -8, -12, $05, 0
	db -8, 12, $04, 0
	db 0, -20, $04, 0
	db -16, -12, $04, 0

.frame_3
	db 12 ; size
	db 0, 16, $03, 1 | OAM_XFLIP
	db 8, -16, $03, 1 | OAM_XFLIP
	db -8, -8, $03, 1 | OAM_XFLIP
	db 0, 8, $03, 1
	db 8, -24, $03, 1
	db -8, -16, $03, 1
	db -8, 16, $02, 1 | OAM_XFLIP
	db 0, -16, $02, 1 | OAM_XFLIP
	db -16, -8, $02, 1 | OAM_XFLIP
	db -8, 8, $02, 1
	db 0, -24, $02, 1
	db -16, -16, $02, 1

.frame_4
	db 6 ; size
	db 0, 12, $05, 1
	db 8, -20, $05, 1
	db -8, -12, $05, 1
	db -8, 12, $04, 1
	db 0, -20, $04, 1
	db -16, -12, $04, 1

.frame_5
	db 12 ; size
	db 4, 20, $01, OAM_XFLIP
	db 4, 4, $01, 0
	db 12, -12, $01, OAM_XFLIP
	db 12, -28, $01, 0
	db -4, -4, $01, OAM_XFLIP
	db -4, -20, $01, 0
	db -12, 20, $00, OAM_XFLIP
	db -4, -12, $00, OAM_XFLIP
	db -20, -4, $00, OAM_XFLIP
	db -12, 4, $00, 0
	db -4, -28, $00, 0
	db -20, -20, $00, 0

.frame_6
	db 12 ; size
	db 8, 24, $01, 1 | OAM_XFLIP
	db 8, 0, $01, 1
	db 16, -8, $01, 1 | OAM_XFLIP
	db 16, -32, $01, 1
	db 0, 0, $01, 1 | OAM_XFLIP
	db 0, -24, $01, 1
	db -16, 24, $00, 1 | OAM_XFLIP
	db -8, -8, $00, 1 | OAM_XFLIP
	db -24, 0, $00, 1 | OAM_XFLIP
	db -16, 0, $00, 1
	db -8, -32, $00, 1
	db -24, -24, $00, 1

.frame_7
	db 12 ; size
	db 12, 28, $01, 2 | OAM_XFLIP
	db 12, -4, $01, 2
	db 20, -4, $01, 2 | OAM_XFLIP
	db 20, -36, $01, 2
	db 4, 4, $01, 2 | OAM_XFLIP
	db 4, -28, $01, 2
	db -20, 28, $00, 2 | OAM_XFLIP
	db -12, -4, $00, 2 | OAM_XFLIP
	db -28, 4, $00, 2 | OAM_XFLIP
	db -20, -4, $00, 2
	db -12, -36, $00, 2
	db -28, -28, $00, 2

.frame_8
	db 30 ; size
	db -12, 44, $0a, 0
	db -4, 12, $0a, 0
	db -4, 44, $0b, 0
	db 4, 12, $0b, 0
	db -12, 20, $0b, 0
	db -20, 20, $0a, 0
	db -4, 36, $09, 0
	db -12, 36, $08, 0
	db -4, 28, $07, 0
	db -4, 20, $06, 0
	db 4, 4, $09, 0
	db -4, 4, $08, 0
	db 4, -4, $07, 0
	db 4, -12, $06, 0
	db -12, 12, $09, 0
	db -20, 12, $08, 0
	db -12, 4, $07, 0
	db -12, -4, $06, 0
	db 0, 16, $01, OAM_XFLIP
	db 0, 8, $01, 0
	db 8, -16, $01, OAM_XFLIP
	db 8, -24, $01, 0
	db -8, -8, $01, OAM_XFLIP
	db -8, -16, $01, 0
	db -8, 16, $00, OAM_XFLIP
	db 0, -16, $00, OAM_XFLIP
	db -16, -8, $00, OAM_XFLIP
	db -8, 8, $00, 0
	db 0, -24, $00, 0
	db -16, -16, $00, 0

.frame_9
	db 24 ; size
	db -4, 36, $09, 0
	db -12, 36, $08, 0
	db -4, 28, $07, 0
	db -4, 20, $06, 0
	db 4, 4, $09, 0
	db -4, 4, $08, 0
	db 4, -4, $07, 0
	db 4, -12, $06, 0
	db -12, 12, $09, 0
	db -20, 12, $08, 0
	db -12, 4, $07, 0
	db -12, -4, $06, 0
	db 0, 16, $01, OAM_XFLIP
	db 0, 8, $01, 0
	db 8, -16, $01, OAM_XFLIP
	db 8, -24, $01, 0
	db -8, -8, $01, OAM_XFLIP
	db -8, -16, $01, 0
	db -8, 16, $00, OAM_XFLIP
	db 0, -16, $00, OAM_XFLIP
	db -16, -8, $00, OAM_XFLIP
	db -8, 8, $00, 0
	db 0, -24, $00, 0
	db -16, -16, $00, 0

.frame_10
	db 18 ; size
	db -4, 28, $07, 0
	db -4, 20, $06, 0
	db 4, -4, $07, 0
	db 4, -12, $06, 0
	db -12, 4, $07, 0
	db -12, -4, $06, 0
	db 0, 16, $01, OAM_XFLIP
	db 0, 8, $01, 0
	db 8, -16, $01, OAM_XFLIP
	db 8, -24, $01, 0
	db -8, -8, $01, OAM_XFLIP
	db -8, -16, $01, 0
	db -8, 16, $00, OAM_XFLIP
	db 0, -16, $00, OAM_XFLIP
	db -16, -8, $00, OAM_XFLIP
	db -8, 8, $00, 0
	db 0, -24, $00, 0
	db -16, -16, $00, 0

.frame_11
	db 15 ; size
	db -4, 20, $06, 0
	db 4, -12, $06, 0
	db -12, -4, $06, 0
	db 0, 16, $01, OAM_XFLIP
	db 0, 8, $01, 0
	db 8, -16, $01, OAM_XFLIP
	db 8, -24, $01, 0
	db -8, -8, $01, OAM_XFLIP
	db -8, -16, $01, 0
	db -8, 16, $00, OAM_XFLIP
	db 0, -16, $00, OAM_XFLIP
	db -16, -8, $00, OAM_XFLIP
	db -8, 8, $00, 0
	db 0, -24, $00, 0
	db -16, -16, $00, 0

AnimData238:: ; DUEL_ANIM_3D_ATTACK
	frame_table AnimFrameTableGR_4E
	frame_data 0, 6, 0, 0
	frame_data 1, 6, 0, 0
	frame_data 2, 6, 0, 0
	frame_data 3, 6, 0, 0
	frame_data 4, 6, 0, 0
	frame_data 5, 6, 0, 0
	frame_data 6, 6, 0, 0
	frame_data 7, 6, 0, 0
	frame_data 8, 6, 0, 0
	frame_data 9, 6, 0, 0
	frame_data 10, 6, 0, 0
	frame_data 11, 6, 0, 0
	frame_data 11, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_4E::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5
	dw .frame_6
	dw .frame_7
	dw .frame_8
	dw .frame_9
	dw .frame_10
	dw .frame_11

.frame_0
	db 6 ; size
	db 16, -32, $05, 0
	db 8, -24, $04, 0
	db 8, -32, $03, 0
	db 0, -24, $02, 0
	db 0, -32, $01, 0
	db -8, -32, $00, 0

.frame_1
	db 11 ; size
	db 16, -32, $05, 1
	db 8, -24, $04, 1
	db 8, -32, $03, 1
	db 0, -24, $02, 1
	db 0, -32, $01, 1
	db -8, -32, $00, 1
	db -8, -16, $0a, 0
	db -8, -24, $09, 0
	db -16, -16, $08, 0
	db -16, -24, $07, 0
	db -24, -16, $06, 0

.frame_2
	db 15 ; size
	db -14, -8, $0e, 0
	db -14, -16, $0d, 0
	db -22, -8, $0c, 0
	db -22, -16, $0b, 0
	db -8, -16, $0a, 1
	db -8, -24, $09, 1
	db -16, -16, $08, 1
	db -16, -24, $07, 1
	db -24, -16, $06, 1
	db 16, -32, $05, 2
	db 8, -24, $04, 2
	db 8, -32, $03, 2
	db 0, -24, $02, 2
	db 0, -32, $01, 2
	db -8, -32, $00, 2

.frame_3
	db 10 ; size
	db -15, -10, $10, 0
	db -23, -10, $0f, 0
	db -14, -8, $0e, 1
	db -14, -16, $0d, 1
	db -22, -8, $0c, 1
	db -22, -16, $0b, 1
	db -8, -16, $0a, 2
	db -8, -24, $09, 2
	db -16, -16, $08, 2
	db -16, -24, $07, 2

.frame_4
	db 8 ; size
	db -16, -8, $12, 0
	db -24, -8, $11, 0
	db -15, -10, $10, 1
	db -23, -10, $0f, 1
	db -14, -8, $0e, 2
	db -14, -16, $0d, 2
	db -22, -8, $0c, 2
	db -22, -16, $0b, 2

.frame_5
	db 5 ; size
	db -14, -8, $13, 0
	db -16, -8, $12, 1
	db -24, -8, $11, 1
	db -15, -10, $10, 2
	db -23, -10, $0f, 2

.frame_6
	db 5 ; size
	db -8, -7, $15, 0
	db -16, -7, $14, 0
	db -14, -8, $13, 1
	db -16, -8, $12, 2
	db -24, -8, $11, 2

.frame_7
	db 4 ; size
	db -9, -5, $16, 0
	db -8, -7, $15, 1
	db -16, -7, $14, 1
	db -14, -8, $13, 2

.frame_8
	db 4 ; size
	db -5, -7, $17, 0
	db -9, -5, $16, 1
	db -8, -7, $15, 2
	db -16, -7, $14, 2

.frame_9
	db 3 ; size
	db -4, -6, $18, 0
	db -5, -7, $17, 1
	db -9, -5, $16, 2

.frame_10
	db 2 ; size
	db -4, -6, $18, 1
	db -5, -7, $17, 2

.frame_11
	db 1 ; size
	db -4, -6, $18, 2

AnimData239:: ; DUEL_ANIM_DRY_UP
	frame_table AnimFrameTableGR_0E
	frame_data 0, 6, 0, 4
	frame_data 1, 6, 0, 0
	frame_data 2, 6, 0, 0
	frame_data 3, 6, 0, 0
	frame_data 4, 6, 0, 0
	frame_data 5, 6, 0, 0
	frame_data 6, 6, 0, 0
	frame_data 7, 6, 0, 0
	frame_data 0, 4, 0, 0
	frame_data 1, 4, 0, 0
	frame_data 2, 4, 0, 0
	frame_data 3, 4, 0, 0
	frame_data 4, 4, 0, 0
	frame_data 5, 4, 0, 0
	frame_data 6, 4, 0, 0
	frame_data 7, 4, 0, 0
	frame_data $ff, 4, 0, 0
	frame_data $ff, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_0E::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5
	dw .frame_6
	dw .frame_7

.frame_0
	db 3 ; size
	db 17, -24, $01, 0
	db 17, 0, $01, 0
	db 17, 24, $01, 0

.frame_1
	db 6 ; size
	db 13, -24, $01, 0
	db 18, 16, $01, 0
	db 10, 0, $02, 0
	db 11, 24, $02, 0
	db 16, -56, $01, 0
	db 16, 56, $01, 0

.frame_2
	db 10 ; size
	db -10, 0, $00, 1
	db -7, 24, $00, 1
	db 8, -24, $02, 0
	db 12, 16, $02, 0
	db 16, -8, $01, 0
	db 12, -56, $02, 0
	db 16, 40, $01, 0
	db 12, 56, $02, 0
	db -2, 0, $00, OAM_YFLIP
	db 1, 24, $00, OAM_YFLIP

.frame_3
	db 16 ; size
	db -7, 16, $00, 1
	db -17, -24, $00, 1
	db 16, -32, $01, 0
	db 16, 8, $01, 0
	db 8, -8, $02, 0
	db -26, 0, $00, 1
	db -24, 24, $00, 1
	db 0, -56, $00, 1
	db 8, 40, $02, 0
	db 0, 56, $00, 1
	db 8, -56, $00, OAM_YFLIP
	db -9, -24, $00, OAM_YFLIP
	db -18, 0, $00, OAM_YFLIP
	db -16, 24, $00, OAM_YFLIP
	db 1, 16, $00, OAM_YFLIP
	db 8, 56, $00, OAM_YFLIP

.frame_4
	db 18 ; size
	db 8, -32, $02, 0
	db 5, 8, $02, 0
	db -12, -8, $00, 1
	db -27, -24, $00, 1
	db -21, 16, $00, 1
	db -50, 0, $00, 1
	db -34, 24, $00, 1
	db -8, 40, $00, 1
	db -16, -56, $00, 1
	db -8, 56, $00, 1
	db -8, -56, $00, OAM_YFLIP
	db -19, -24, $00, OAM_YFLIP
	db -4, -8, $00, OAM_YFLIP
	db -42, 0, $00, OAM_YFLIP
	db -13, 16, $00, OAM_YFLIP
	db -26, 24, $00, OAM_YFLIP
	db 0, 40, $00, OAM_YFLIP
	db 0, 56, $00, OAM_YFLIP

.frame_5
	db 16 ; size
	db -19, -32, $00, 1
	db -9, 8, $00, 1
	db -51, -24, $00, 1
	db -32, -8, $00, 1
	db -29, 40, $00, 1
	db -40, -56, $00, 1
	db -40, 56, $00, 1
	db -64, 16, $00, 1
	db -32, -56, $00, OAM_YFLIP
	db -11, -32, $00, OAM_YFLIP
	db -43, -24, $00, OAM_YFLIP
	db -24, -8, $00, OAM_YFLIP
	db -1, 8, $00, OAM_YFLIP
	db -56, 16, $00, OAM_YFLIP
	db -21, 40, $00, OAM_YFLIP
	db -32, 56, $00, OAM_YFLIP

.frame_6
	db 12 ; size
	db -32, 8, $00, 1
	db -48, -32, $00, 1
	db -64, -8, $00, 1
	db -61, 40, $00, 1
	db -40, -32, $00, OAM_YFLIP
	db -56, -8, $00, OAM_YFLIP
	db -24, 8, $00, OAM_YFLIP
	db -53, 40, $00, OAM_YFLIP
	db -80, -56, $00, 1
	db -72, -56, $00, OAM_YFLIP
	db -80, 56, $00, 1
	db -72, 56, $00, OAM_YFLIP

.frame_7
	db 4 ; size
	db -64, 0, $00, 1
	db -56, 0, $00, OAM_YFLIP
	db -80, -32, $00, 1
	db -72, -32, $00, OAM_YFLIP

AnimData240:: ; DUEL_ANIM_FOCUS_BLAST
	frame_table AnimFrameTableGR_50
	frame_data 0, 2, 1, -56
	frame_data 1, 2, -2, 8
	frame_data 2, 2, 1, 8
	frame_data 2, 2, 0, 8
	frame_data 2, 2, 1, 8
	frame_data 2, 2, -2, 8
	frame_data 2, 2, 1, 8
	frame_data 3, 4, 0, 8
	frame_data 4, 4, 0, 0
	frame_data 5, 4, 0, 0
	frame_data 6, 3, 0, 0
	frame_data 7, 3, 0, 0
	frame_data 8, 2, 0, 0
	frame_data 9, 2, 0, 0
	frame_data 9, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_50::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5
	dw .frame_6
	dw .frame_7
	dw .frame_8
	dw .frame_9

.frame_0
	db 8 ; size
	db -4, 6, $07, 1
	db -4, -2, $06, 1
	db -12, 6, $05, 1
	db -4, -14, $07, 1 | OAM_XFLIP
	db -4, -6, $06, 1 | OAM_XFLIP
	db -12, -14, $05, 1 | OAM_XFLIP
	db -8, -8, $02, 0
	db -8, 0, $02, OAM_XFLIP

.frame_1
	db 12 ; size
	db -4, 6, $07, 1
	db -4, -2, $06, 1
	db -12, 6, $05, 1
	db -20, 6, $04, 1
	db -4, -14, $07, 1 | OAM_XFLIP
	db -4, -6, $06, 1 | OAM_XFLIP
	db -12, -14, $05, 1 | OAM_XFLIP
	db -20, -14, $04, 1 | OAM_XFLIP
	db -8, -8, $02, 0
	db -16, -8, $01, 0
	db -8, 0, $02, OAM_XFLIP
	db -16, 0, $01, OAM_XFLIP

.frame_2
	db 16 ; size
	db -4, 6, $07, 1
	db -4, -2, $06, 1
	db -12, 6, $05, 1
	db -20, 6, $04, 1
	db -28, 6, $03, 1
	db -4, -14, $07, 1 | OAM_XFLIP
	db -4, -6, $06, 1 | OAM_XFLIP
	db -12, -14, $05, 1 | OAM_XFLIP
	db -20, -14, $04, 1 | OAM_XFLIP
	db -28, -14, $03, 1 | OAM_XFLIP
	db -8, -8, $02, 0
	db -16, -8, $01, 0
	db -24, -8, $00, 0
	db -8, 0, $02, OAM_XFLIP
	db -16, 0, $01, OAM_XFLIP
	db -24, 0, $00, OAM_XFLIP

.frame_3
	db 17 ; size
	db -12, 6, $05, 1
	db -20, 6, $04, 1
	db -28, 6, $03, 1
	db -12, -14, $05, 1 | OAM_XFLIP
	db -20, -14, $04, 1 | OAM_XFLIP
	db -28, -14, $03, 1 | OAM_XFLIP
	db -8, -8, $02, 0
	db -16, -8, $01, 0
	db -24, -8, $00, 0
	db -8, 0, $02, OAM_XFLIP
	db -16, 0, $01, OAM_XFLIP
	db -24, 0, $00, OAM_XFLIP
	db 0, 4, $08, 1 | OAM_XFLIP
	db 0, -4, $09, 1
	db 0, -12, $08, 1
	db -8, 4, $08, 1 | OAM_XFLIP | OAM_YFLIP
	db -8, -12, $08, 1 | OAM_YFLIP

.frame_4
	db 16 ; size
	db -12, 6, $04, 1
	db -20, 6, $03, 1
	db -12, -14, $04, 1 | OAM_XFLIP
	db -20, -14, $03, 1 | OAM_XFLIP
	db -8, -8, $01, 0
	db -16, -8, $00, 0
	db -8, 0, $01, OAM_XFLIP
	db -16, 0, $00, OAM_XFLIP
	db -12, 8, $0b, 1 | OAM_XFLIP | OAM_YFLIP
	db -12, -16, $0b, 1 | OAM_YFLIP
	db 4, 0, $0c, 1 | OAM_XFLIP
	db 4, 8, $0b, 1 | OAM_XFLIP
	db 4, -8, $0c, 1
	db 4, -16, $0b, 1
	db -4, 8, $0a, 1 | OAM_XFLIP
	db -4, -16, $0a, 1

.frame_5
	db 20 ; size
	db -12, 6, $03, 1
	db -12, -14, $03, 1 | OAM_XFLIP
	db -8, -8, $00, 0
	db -8, 0, $00, OAM_XFLIP
	db 0, 16, $10, 1 | OAM_XFLIP
	db -8, 16, $10, 1 | OAM_XFLIP | OAM_YFLIP
	db -8, -24, $10, 1 | OAM_YFLIP
	db 0, -24, $10, 1
	db 8, 0, $0f, 1 | OAM_XFLIP
	db 8, 8, $0e, 1 | OAM_XFLIP
	db 8, 16, $0d, 1 | OAM_XFLIP
	db -16, 0, $0f, 1 | OAM_XFLIP | OAM_YFLIP
	db -16, 8, $0e, 1 | OAM_XFLIP | OAM_YFLIP
	db -16, 16, $0d, 1 | OAM_XFLIP | OAM_YFLIP
	db -16, -8, $0f, 1 | OAM_YFLIP
	db -16, -16, $0e, 1 | OAM_YFLIP
	db -16, -24, $0d, 1 | OAM_YFLIP
	db 8, -8, $0f, 1
	db 8, -16, $0e, 1
	db 8, -24, $0d, 1

.frame_6
	db 26 ; size
	db 0, 4, $08, 2 | OAM_XFLIP
	db -8, 4, $08, 2 | OAM_XFLIP | OAM_YFLIP
	db 0, -4, $09, 2
	db 0, -12, $08, 2
	db -8, -4, $09, 2 | OAM_YFLIP
	db -8, -12, $08, 2 | OAM_YFLIP
	db -20, 4, $15, 1 | OAM_XFLIP | OAM_YFLIP
	db -20, 12, $14, 1 | OAM_XFLIP | OAM_YFLIP
	db -20, -4, $16, 1 | OAM_YFLIP
	db -20, -12, $15, 1 | OAM_YFLIP
	db -20, -20, $14, 1 | OAM_YFLIP
	db -12, 12, $13, 1 | OAM_XFLIP | OAM_YFLIP
	db -12, 20, $12, 1 | OAM_XFLIP | OAM_YFLIP
	db -12, -20, $13, 1 | OAM_YFLIP
	db -12, -28, $12, 1 | OAM_YFLIP
	db 12, 4, $15, 1 | OAM_XFLIP
	db 12, 12, $14, 1 | OAM_XFLIP
	db 12, -4, $16, 1
	db 12, -12, $15, 1
	db 12, -20, $14, 1
	db 4, 12, $13, 1 | OAM_XFLIP
	db 4, 20, $12, 1 | OAM_XFLIP
	db 4, -20, $13, 1
	db 4, -28, $12, 1
	db -4, 20, $11, 1 | OAM_XFLIP
	db -4, -28, $11, 1

.frame_7
	db 10 ; size
	db 4, 0, $0c, 2 | OAM_XFLIP
	db 4, -8, $0c, 2
	db -12, 8, $0b, 2 | OAM_XFLIP | OAM_YFLIP
	db -12, -16, $0b, 2 | OAM_YFLIP
	db -12, 0, $0c, 2 | OAM_XFLIP | OAM_YFLIP
	db 4, 8, $0b, 2 | OAM_XFLIP
	db -12, -8, $0c, 2 | OAM_YFLIP
	db 4, -16, $0b, 2
	db -4, 8, $0a, 2 | OAM_XFLIP
	db -4, -16, $0a, 2

.frame_8
	db 16 ; size
	db 0, 16, $10, 2 | OAM_XFLIP
	db -8, 16, $10, 2 | OAM_XFLIP | OAM_YFLIP
	db -8, -24, $10, 2 | OAM_YFLIP
	db 0, -24, $10, 2
	db 8, 0, $0f, 2 | OAM_XFLIP
	db 8, 8, $0e, 2 | OAM_XFLIP
	db 8, 16, $0d, 2 | OAM_XFLIP
	db -16, 0, $0f, 2 | OAM_XFLIP | OAM_YFLIP
	db -16, 8, $0e, 2 | OAM_XFLIP | OAM_YFLIP
	db -16, 16, $0d, 2 | OAM_XFLIP | OAM_YFLIP
	db -16, -8, $0f, 2 | OAM_YFLIP
	db -16, -16, $0e, 2 | OAM_YFLIP
	db -16, -24, $0d, 2 | OAM_YFLIP
	db 8, -8, $0f, 2
	db 8, -16, $0e, 2
	db 8, -24, $0d, 2

.frame_9
	db 20 ; size
	db -20, 4, $15, 2 | OAM_XFLIP | OAM_YFLIP
	db -20, 12, $14, 2 | OAM_XFLIP | OAM_YFLIP
	db -20, -4, $16, 2 | OAM_YFLIP
	db -20, -12, $15, 2 | OAM_YFLIP
	db -20, -20, $14, 2 | OAM_YFLIP
	db -12, 12, $13, 2 | OAM_XFLIP | OAM_YFLIP
	db -12, 20, $12, 2 | OAM_XFLIP | OAM_YFLIP
	db -12, -20, $13, 2 | OAM_YFLIP
	db -12, -28, $12, 2 | OAM_YFLIP
	db 12, 4, $15, 2 | OAM_XFLIP
	db 12, 12, $14, 2 | OAM_XFLIP
	db 12, -4, $16, 2
	db 12, -12, $15, 2
	db 12, -20, $14, 2
	db 4, 12, $13, 2 | OAM_XFLIP
	db 4, 20, $12, 2 | OAM_XFLIP
	db 4, -20, $13, 2
	db 4, -28, $12, 2
	db -4, 20, $11, 2 | OAM_XFLIP
	db -4, -28, $11, 2

AnimData241:: ; DUEL_ANIM_FOCUS_BLAST_BENCH
	frame_table AnimFrameTableGR_51
	frame_data 0, 3, 0, -64
	frame_data 1, 3, 1, 8
	frame_data 1, 3, -2, 8
	frame_data 1, 3, 1, 8
	frame_data 1, 3, 0, 8
	frame_data 1, 3, 1, 8
	frame_data 1, 3, -2, 8
	frame_data 1, 3, 1, 8
	frame_data 2, 5, 0, 8
	frame_data 3, 5, 0, 0
	frame_data 4, 5, 0, 0
	frame_data 5, 5, 0, 0
	frame_data 6, 5, 0, 0
	frame_data 6, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_51::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5
	dw .frame_6

.frame_0
	db 5 ; size
	db 0, 0, $04, 1
	db -8, 1, $03, 1
	db 0, -8, $04, 1 | OAM_XFLIP
	db -8, -9, $03, 1 | OAM_XFLIP
	db -8, -4, $01, 0

.frame_1
	db 8 ; size
	db 0, 0, $04, 1
	db -8, 1, $03, 1
	db -16, 1, $02, 1
	db 0, -8, $04, 1 | OAM_XFLIP
	db -8, -9, $03, 1 | OAM_XFLIP
	db -16, -9, $02, 1 | OAM_XFLIP
	db -8, -4, $01, 0
	db -16, -4, $00, 0

.frame_2
	db 9 ; size
	db -8, 1, $03, 1
	db -16, 1, $02, 1
	db -8, -9, $03, 1 | OAM_XFLIP
	db -16, -9, $02, 1 | OAM_XFLIP
	db -8, -4, $01, 0
	db -16, -4, $00, 0
	db -4, 4, $05, 1 | OAM_XFLIP | OAM_YFLIP
	db -4, -4, $06, 1
	db -4, -12, $05, 1

.frame_3
	db 7 ; size
	db -8, 1, $02, 1
	db -8, -9, $02, 1 | OAM_XFLIP
	db -8, -4, $00, 0
	db 0, 0, $07, 1 | OAM_XFLIP
	db 0, -8, $07, 1
	db -8, 0, $07, 1 | OAM_XFLIP | OAM_YFLIP
	db -8, -8, $07, 1 | OAM_YFLIP

.frame_4
	db 10 ; size
	db -4, -4, $06, 2 | OAM_XFLIP | OAM_YFLIP
	db -4, 4, $05, 2 | OAM_XFLIP | OAM_YFLIP
	db -4, -4, $06, 2
	db -4, -12, $05, 2
	db 0, -12, $0a, 1
	db -8, -12, $08, 1
	db 1, -4, $0b, 1
	db 0, 4, $0a, 1 | OAM_XFLIP
	db -8, -4, $09, 1
	db -8, 4, $08, 1 | OAM_XFLIP

.frame_5
	db 4 ; size
	db 0, 0, $07, 2 | OAM_XFLIP
	db 0, -8, $07, 2
	db -8, 0, $07, 2 | OAM_XFLIP | OAM_YFLIP
	db -8, -8, $07, 2 | OAM_YFLIP

.frame_6
	db 6 ; size
	db 0, -12, $0a, 2
	db -8, -12, $08, 2
	db 1, -4, $0b, 2
	db 0, 4, $0a, 2 | OAM_XFLIP
	db -8, -4, $09, 2
	db -8, 4, $08, 2 | OAM_XFLIP

AnimData242:: ; DUEL_ANIM_BONE_TOSS_BENCH
	frame_table AnimFrameTableGR_52
	frame_data 0, 2, 46, 0
	frame_data 1, 2, -2, -3
	frame_data 2, 2, -2, -3
	frame_data 3, 2, -2, -3
	frame_data 0, 2, -3, -3
	frame_data 1, 2, -3, -2
	frame_data 2, 2, -3, -2
	frame_data 3, 2, -4, -1
	frame_data 0, 2, -4, 0
	frame_data 1, 2, -4, 0
	frame_data 4, 2, -4, 1
	frame_data 5, 2, -3, 2
	frame_data 6, 2, -3, 2
	frame_data 1, 2, -3, 3
	frame_data 2, 2, -2, 3
	frame_data 3, 2, -2, 3
	frame_data 0, 2, -2, 3
	frame_data 0, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_52::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5
	dw .frame_6
	dw .frame_7
	dw .frame_8
	dw .frame_9
	dw .frame_10

.frame_0
	db 3 ; size
	db 13, -35, $06, 0
	db 13, -27, $07, 0
	db 13, -19, $06, OAM_XFLIP

.frame_1
	db 4 ; size
	db 9, -35, $03, 0
	db 9, -27, $04, 0
	db 17, -27, $04, OAM_XFLIP | OAM_YFLIP
	db 17, -19, $05, 0

.frame_2
	db 3 ; size
	db 5, -27, $00, 0
	db 13, -27, $01, 0
	db 21, -27, $02, 0

.frame_3
	db 4 ; size
	db 9, -19, $03, OAM_XFLIP
	db 9, -27, $04, OAM_XFLIP
	db 17, -27, $04, OAM_YFLIP
	db 17, -35, $05, OAM_XFLIP

.frame_4
	db 7 ; size
	db 5, -27, $00, 0
	db 13, -27, $01, 0
	db 21, -27, $02, 0
	db 16, -23, $08, OAM_YFLIP
	db 16, -15, $09, OAM_YFLIP
	db 8, -23, $0a, OAM_YFLIP
	db 8, -15, $0b, OAM_YFLIP

.frame_5
	db 8 ; size
	db 9, -19, $03, OAM_XFLIP
	db 9, -27, $04, OAM_XFLIP
	db 17, -27, $04, OAM_YFLIP
	db 17, -35, $05, OAM_XFLIP
	db 6, -20, $08, 1
	db 6, -12, $09, 1
	db 14, -20, $0a, 1
	db 14, -12, $0b, 1

.frame_6
	db 7 ; size
	db 13, -35, $06, 0
	db 13, -27, $07, 0
	db 13, -19, $06, OAM_XFLIP
	db 12, -17, $08, 2 | OAM_YFLIP
	db 12, -9, $09, 2 | OAM_YFLIP
	db 4, -17, $0a, 2 | OAM_YFLIP
	db 4, -9, $0b, 2 | OAM_YFLIP

.frame_7
	db 7 ; size
	db -59, -44, $00, 0
	db -51, -44, $01, 0
	db -43, -44, $02, 0
	db -46, -38, $08, 0
	db -46, -30, $09, 0
	db -38, -38, $0a, 0
	db -38, -30, $0b, 0

.frame_8
	db 8 ; size
	db -55, -36, $03, OAM_XFLIP
	db -55, -44, $04, OAM_XFLIP
	db -47, -44, $04, OAM_YFLIP
	db -47, -52, $05, OAM_XFLIP
	db -35, -35, $08, 1 | OAM_YFLIP
	db -35, -27, $09, 1 | OAM_YFLIP
	db -43, -35, $0a, 1 | OAM_YFLIP
	db -43, -27, $0b, 1 | OAM_YFLIP

.frame_9
	db 7 ; size
	db -52, -52, $06, 0
	db -52, -44, $07, 0
	db -52, -36, $06, OAM_XFLIP
	db -40, -32, $08, 1
	db -40, -24, $09, 1
	db -32, -32, $0a, 1
	db -32, -24, $0b, 1

.frame_10
	db 8 ; size
	db -29, -28, $08, 2 | OAM_YFLIP
	db -29, -20, $09, 2 | OAM_YFLIP
	db -37, -28, $0a, 2 | OAM_YFLIP
	db -37, -20, $0b, 2 | OAM_YFLIP
	db -55, -52, $03, 0
	db -55, -44, $04, 0
	db -47, -44, $04, OAM_XFLIP | OAM_YFLIP
	db -47, -36, $05, 0

AnimData243:: ; DUEL_ANIM_COIN_HURL_BENCH
	frame_table AnimFrameTableGR_4A
	frame_data 10, 3, 10, 8
	frame_data 1, 3, 8, 4
	frame_data 2, 3, 0, 0
	frame_data 11, 16, 0, 0
	frame_data 11, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimData244:: ; DUEL_ANIM_BIG_SNORE
	frame_table AnimFrameTableGR_53
	frame_data 0, 2, 0, -70
	frame_data 0, 2, 0, 10
	frame_data 0, 2, 0, 10
	frame_data 0, 2, 0, 10
	frame_data 0, 2, 0, 10
	frame_data 0, 2, 0, 10
	frame_data 0, 2, 0, 10
	frame_data 0, 2, 0, 10
	frame_data 1, 2, 0, 0
	frame_data 2, 2, 0, 0
	frame_data 0, 2, 0, 0
	frame_data 3, 5, 0, 0
	frame_data 4, 5, 0, 0
	frame_data 5, 5, 0, 0
	frame_data 6, 5, 0, 0
	frame_data 7, 6, 0, 0
	frame_data 8, 6, 0, 0
	frame_data 9, 6, 0, 0
	frame_data 9, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_53::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5
	dw .frame_6
	dw .frame_7
	dw .frame_8
	dw .frame_9

.frame_0
	db 19 ; size
	db 8, -8, $12, 0
	db 8, -16, $11, 0
	db 8, -24, $10, 0
	db 0, 0, $0f, 0
	db 0, -8, $0e, 0
	db 0, -16, $0d, 0
	db 0, -24, $0c, 0
	db -8, 0, $0b, 0
	db -8, -8, $0a, 0
	db -8, -16, $09, 0
	db -8, -24, $08, 0
	db -8, -32, $07, 0
	db -16, -8, $06, 0
	db -16, -16, $05, 0
	db -16, -24, $04, 0
	db -16, -32, $03, 0
	db -24, -8, $02, 0
	db -24, -16, $01, 0
	db -24, -24, $00, 0

.frame_1
	db 21 ; size
	db 9, -7, $13, 1 | OAM_XFLIP
	db 8, -24, $13, 1
	db 8, -8, $12, 0
	db 8, -16, $11, 0
	db 8, -24, $10, 0
	db 0, 0, $0f, 0
	db 0, -8, $0e, 0
	db 0, -16, $0d, 0
	db 0, -24, $0c, 0
	db -8, 0, $0b, 0
	db -8, -8, $0a, 0
	db -8, -16, $09, 0
	db -8, -24, $08, 0
	db -8, -32, $07, 0
	db -16, -8, $06, 0
	db -16, -16, $05, 0
	db -16, -24, $04, 0
	db -16, -32, $03, 0
	db -24, -8, $02, 0
	db -24, -16, $01, 0
	db -24, -24, $00, 0

.frame_2
	db 21 ; size
	db 5, 5, $13, 1 | OAM_XFLIP
	db 6, -34, $13, 1
	db 8, -8, $12, 0
	db 8, -16, $11, 0
	db 8, -24, $10, 0
	db 0, 0, $0f, 0
	db 0, -8, $0e, 0
	db 0, -16, $0d, 0
	db 0, -24, $0c, 0
	db -8, 0, $0b, 0
	db -8, -8, $0a, 0
	db -8, -16, $09, 0
	db -8, -24, $08, 0
	db -8, -32, $07, 0
	db -16, -8, $06, 0
	db -16, -16, $05, 0
	db -16, -24, $04, 0
	db -16, -32, $03, 0
	db -24, -8, $02, 0
	db -24, -16, $01, 0
	db -24, -24, $00, 0

.frame_3
	db 16 ; size
	db -16, 8, $14, OAM_XFLIP
	db -16, 0, $15, OAM_XFLIP
	db 8, 8, $23, 0
	db 8, 0, $22, 0
	db 8, -8, $21, 0
	db 8, -16, $20, 0
	db 0, 8, $1f, 0
	db 0, 0, $1e, 0
	db 0, -8, $1d, 0
	db 0, -16, $1c, 0
	db -8, 8, $1b, 0
	db -8, 0, $1a, 0
	db -8, -8, $19, 0
	db -8, -16, $18, 0
	db -16, -8, $15, 0
	db -16, -16, $14, 0

.frame_4
	db 16 ; size
	db -16, 8, $14, 1 | OAM_XFLIP
	db -16, -8, $15, 1
	db 8, 8, $23, 1
	db 8, 0, $22, 1
	db 8, -8, $21, 1
	db 8, -16, $20, 1
	db 0, 8, $1f, 1
	db 0, 0, $1e, 1
	db 0, -8, $1d, 1
	db 0, -16, $1c, 1
	db -8, 8, $1b, 1
	db -8, 0, $1a, 1
	db -8, -8, $19, 1
	db -8, -16, $18, 1
	db -16, 0, $15, 1 | OAM_XFLIP
	db -16, -16, $14, 1

.frame_5
	db 16 ; size
	db -16, 8, $14, 1 | OAM_XFLIP
	db 8, -8, $27, 1
	db -16, 0, $24, 1
	db 8, 8, $23, 1
	db 8, 0, $22, 1
	db 8, -16, $20, 1
	db 0, 8, $1f, 1
	db 0, 0, $1e, 1
	db 0, -8, $1d, 1
	db 0, -16, $1c, 1
	db -8, 8, $1b, 1
	db -8, 0, $1a, 1
	db -8, -8, $19, 1
	db -8, -16, $18, 1
	db -16, -8, $15, 1
	db -16, -16, $14, 1

.frame_6
	db 16 ; size
	db -16, 8, $14, 1 | OAM_XFLIP
	db 0, -8, $26, 1
	db -8, 0, $25, 1
	db 8, -8, $27, 1
	db -16, 0, $24, 1
	db 8, 8, $23, 1
	db 8, 0, $22, 1
	db 8, -16, $20, 1
	db 0, 8, $1f, 1
	db 0, 0, $1e, 1
	db 0, -16, $1c, 1
	db -8, 8, $1b, 1
	db -8, -8, $19, 1
	db -8, -16, $18, 1
	db -16, -8, $15, 1
	db -16, -16, $14, 1

.frame_7
	db 17 ; size
	db -15, 8, $14, 1 | OAM_XFLIP
	db 8, 8, $23, 1
	db 8, 0, $22, 1
	db 8, -8, $32, 1
	db 8, -16, $31, 1
	db 0, 8, $1f, 1
	db 0, 0, $30, 1
	db 0, -8, $2f, 1
	db 0, -16, $2e, 1
	db -7, 8, $1b, 1
	db -8, 0, $2d, 1
	db -8, -8, $2c, 1
	db -8, -16, $2b, 1
	db -15, 8, $17, 1
	db -16, 0, $2a, 1
	db -16, -8, $29, 1
	db -16, -16, $28, 1

.frame_8
	db 17 ; size
	db 8, 8, $23, 1
	db 8, 0, $22, 1
	db 8, -8, $32, 1
	db 8, -16, $31, 1
	db 0, 16, $3f, 1
	db 0, 8, $3e, 1
	db 0, 0, $3d, 1
	db 0, -8, $3c, 1
	db 0, -16, $3b, 1
	db -8, 16, $3a, 1
	db -8, 8, $39, 1
	db -8, 0, $38, 1
	db -8, -8, $37, 1
	db -8, -16, $36, 1
	db -16, 7, $35, 1
	db -16, -7, $34, 1
	db -16, -15, $33, 1

.frame_9
	db 10 ; size
	db 8, -16, $17, 1
	db 8, 8, $16, 1
	db 8, 0, $22, 1
	db 8, -8, $32, 1
	db 3, 16, $45, 1
	db 0, 8, $44, 1
	db 0, 0, $43, 1
	db 0, -8, $42, 1
	db 0, -16, $41, 1
	db 4, -24, $40, 1

AnimData245:: ; DUEL_ANIM_RAZOR_LEAF
	frame_table AnimFrameTableGR_54
	frame_data 0, 3, 0, 0
	frame_data 1, 3, 0, 0
	frame_data 2, 3, 0, 0
	frame_data 3, 3, 0, 0
	frame_data 4, 3, 0, 0
	frame_data 5, 3, 0, 0
	frame_data 6, 3, 0, 0
	frame_data 7, 3, 0, 0
	frame_data 8, 3, 0, 0
	frame_data 9, 3, 0, 0
	frame_data 10, 3, 0, 0
	frame_data 11, 3, 0, 0
	frame_data 12, 3, 0, 0
	frame_data 13, 3, 0, 0
	frame_data 14, 3, 0, 0
	frame_data 15, 3, 0, 0
	frame_data 16, 3, 0, 0
	frame_data 17, 3, 0, 0
	frame_data 18, 3, 0, 0
	frame_data 19, 3, 0, 0
	frame_data 19, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_54::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5
	dw .frame_6
	dw .frame_7
	dw .frame_8
	dw .frame_9
	dw .frame_10
	dw .frame_11
	dw .frame_12
	dw .frame_13
	dw .frame_14
	dw .frame_15
	dw .frame_16
	dw .frame_17
	dw .frame_18
	dw .frame_19

.frame_0
	db 8 ; size
	db -32, 32, $0b, OAM_XFLIP
	db -32, 40, $0a, OAM_XFLIP
	db -40, 32, $05, OAM_XFLIP
	db -40, 40, $04, OAM_XFLIP
	db -16, -48, $07, 1 | OAM_XFLIP
	db -16, -40, $06, 1 | OAM_XFLIP
	db -24, -48, $01, 1 | OAM_XFLIP
	db -24, -40, $00, 1 | OAM_XFLIP

.frame_1
	db 8 ; size
	db -24, 32, $09, 0
	db -24, 24, $08, 0
	db -32, 32, $03, 0
	db -32, 24, $02, 0
	db -10, -40, $09, 1 | OAM_XFLIP
	db -10, -32, $08, 1 | OAM_XFLIP
	db -18, -40, $03, 1 | OAM_XFLIP
	db -18, -32, $02, 1 | OAM_XFLIP

.frame_2
	db 8 ; size
	db -16, 24, $07, 0
	db -16, 16, $06, 0
	db -24, 24, $01, 0
	db -24, 16, $00, 0
	db -6, -34, $0b, 1 | OAM_XFLIP
	db -6, -26, $0a, 1 | OAM_XFLIP
	db -14, -34, $05, 1 | OAM_XFLIP
	db -14, -26, $04, 1 | OAM_XFLIP

.frame_3
	db 8 ; size
	db -16, 16, $0b, OAM_YFLIP
	db -16, 8, $0a, OAM_YFLIP
	db -8, 16, $05, OAM_YFLIP
	db -8, 8, $04, OAM_YFLIP
	db 0, -18, $09, 1
	db 0, -26, $08, 1
	db -8, -18, $03, 1
	db -8, -26, $02, 1

.frame_4
	db 8 ; size
	db 0, 0, $07, OAM_XFLIP
	db 0, 8, $06, OAM_XFLIP
	db -8, 0, $01, OAM_XFLIP
	db -8, 8, $00, OAM_XFLIP
	db 4, -12, $07, 1
	db 4, -20, $06, 1
	db -4, -12, $01, 1
	db -4, -20, $00, 1

.frame_5
	db 8 ; size
	db 6, -8, $09, OAM_XFLIP
	db 6, 0, $08, OAM_XFLIP
	db -2, -8, $03, OAM_XFLIP
	db -2, 0, $02, OAM_XFLIP
	db 0, -4, $0b, 1 | OAM_YFLIP
	db 0, -12, $0a, 1 | OAM_YFLIP
	db 8, -4, $05, 1 | OAM_YFLIP
	db 8, -12, $04, 1 | OAM_YFLIP

.frame_6
	db 8 ; size
	db 12, -16, $0b, OAM_XFLIP
	db 12, -8, $0a, OAM_XFLIP
	db 4, -16, $05, OAM_XFLIP
	db 4, -8, $04, OAM_XFLIP
	db 12, -4, $07, 1 | OAM_XFLIP
	db 12, 4, $06, 1 | OAM_XFLIP
	db 4, -4, $01, 1 | OAM_XFLIP
	db 4, 4, $00, 1 | OAM_XFLIP

.frame_7
	db 8 ; size
	db 15, -14, $09, 0
	db 15, -22, $08, 0
	db 7, -14, $03, 0
	db 7, -22, $02, 0
	db 14, 4, $09, 1 | OAM_XFLIP
	db 14, 12, $08, 1 | OAM_XFLIP
	db 6, 4, $03, 1 | OAM_XFLIP
	db 6, 12, $02, 1 | OAM_XFLIP

.frame_8
	db 8 ; size
	db 16, -18, $07, 0
	db 16, -26, $06, 0
	db 8, -18, $01, 0
	db 8, -26, $00, 0
	db 16, 8, $0b, 1 | OAM_XFLIP
	db 16, 16, $0a, 1 | OAM_XFLIP
	db 8, 8, $05, 1 | OAM_XFLIP
	db 8, 16, $04, 1 | OAM_XFLIP

.frame_9
	db 8 ; size
	db 8, -20, $0b, OAM_YFLIP
	db 8, -28, $0a, OAM_YFLIP
	db 16, -20, $05, OAM_YFLIP
	db 16, -28, $04, OAM_YFLIP
	db 14, 20, $09, 1
	db 14, 12, $08, 1
	db 6, 20, $03, 1
	db 6, 12, $02, 1

.frame_10
	db 8 ; size
	db 14, -30, $07, OAM_XFLIP
	db 14, -22, $06, OAM_XFLIP
	db 10, 20, $07, 1
	db 10, 12, $06, 1
	db 6, -30, $01, OAM_XFLIP
	db 6, -22, $00, OAM_XFLIP
	db 2, 20, $01, 1
	db 2, 12, $00, 1

.frame_11
	db 8 ; size
	db 12, -32, $09, OAM_XFLIP
	db 12, -24, $08, OAM_XFLIP
	db 4, -32, $03, OAM_XFLIP
	db 4, -24, $02, OAM_XFLIP
	db -2, 19, $0b, 1 | OAM_YFLIP
	db -2, 11, $0a, 1 | OAM_YFLIP
	db 6, 19, $05, 1 | OAM_YFLIP
	db 6, 11, $04, 1 | OAM_YFLIP

.frame_12
	db 8 ; size
	db 10, -31, $0b, OAM_XFLIP
	db 10, -23, $0a, OAM_XFLIP
	db 2, -31, $05, OAM_XFLIP
	db 2, -23, $04, OAM_XFLIP
	db 4, 8, $07, 1 | OAM_XFLIP
	db 4, 16, $06, 1 | OAM_XFLIP
	db -4, 8, $01, 1 | OAM_XFLIP
	db -4, 16, $00, 1 | OAM_XFLIP

.frame_13
	db 8 ; size
	db 8, -22, $09, 0
	db 8, -30, $08, 0
	db 0, -22, $03, 0
	db 0, -30, $02, 0
	db 0, 0, $09, 1 | OAM_XFLIP
	db 0, 8, $08, 1 | OAM_XFLIP
	db -8, 0, $03, 1 | OAM_XFLIP
	db -8, 8, $02, 1 | OAM_XFLIP

.frame_14
	db 8 ; size
	db 5, -20, $07, 0
	db 5, -28, $06, 0
	db -3, -20, $01, 0
	db -3, -28, $00, 0
	db -6, -6, $0b, 1 | OAM_XFLIP
	db -6, 2, $0a, 1 | OAM_XFLIP
	db -14, -6, $05, 1 | OAM_XFLIP
	db -14, 2, $04, 1 | OAM_XFLIP

.frame_15
	db 8 ; size
	db -8, -16, $0b, OAM_YFLIP
	db -8, -24, $0a, OAM_YFLIP
	db 0, -16, $05, OAM_YFLIP
	db 0, -24, $04, OAM_YFLIP
	db -8, -6, $09, 1
	db -8, -14, $08, 1
	db -16, -6, $03, 1
	db -16, -14, $02, 1

.frame_16
	db 8 ; size
	db -11, -20, $07, OAM_XFLIP
	db -11, -12, $06, OAM_XFLIP
	db -19, -20, $01, OAM_XFLIP
	db -19, -12, $00, OAM_XFLIP
	db -16, -15, $07, 1
	db -16, -23, $06, 1
	db -24, -15, $01, 1
	db -24, -23, $00, 1

.frame_17
	db 8 ; size
	db -16, -14, $09, OAM_XFLIP
	db -16, -6, $08, OAM_XFLIP
	db -24, -14, $03, OAM_XFLIP
	db -24, -6, $02, OAM_XFLIP
	db -24, -24, $0b, 1 | OAM_YFLIP
	db -24, -32, $0a, 1 | OAM_YFLIP
	db -16, -24, $05, 1 | OAM_YFLIP
	db -16, -32, $04, 1 | OAM_YFLIP

.frame_18
	db 8 ; size
	db -24, -8, $0b, OAM_XFLIP
	db -24, 0, $0a, OAM_XFLIP
	db -32, -8, $05, OAM_XFLIP
	db -32, 0, $04, OAM_XFLIP
	db -20, -40, $07, 1 | OAM_XFLIP
	db -20, -32, $06, 1 | OAM_XFLIP
	db -28, -40, $01, 1 | OAM_XFLIP
	db -28, -32, $00, 1 | OAM_XFLIP

.frame_19
	db 8 ; size
	db -32, 8, $09, 0
	db -32, 0, $08, 0
	db -40, 8, $03, 0
	db -40, 0, $02, 0
	db -24, -48, $09, 1 | OAM_XFLIP
	db -24, -40, $08, 1 | OAM_XFLIP
	db -32, -48, $03, 1 | OAM_XFLIP
	db -32, -40, $02, 1 | OAM_XFLIP

AnimData246:: ; DUEL_ANIM_GUILLOTINE
	frame_table AnimFrameTableGR_55
	frame_data 0, 4, 0, 0
	frame_data 1, 4, 0, 0
	frame_data 2, 4, 0, 0
	frame_data 3, 4, 0, 0
	frame_data 4, 6, 0, 0
	frame_data 5, 8, 0, 0
	frame_data 7, 4, 0, 0
	frame_data 6, 4, 0, 0
	frame_data 8, 4, 0, 0
	frame_data 9, 4, 0, 0
	frame_data 10, 4, 0, 0
	frame_data 10, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_55::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5
	dw .frame_6
	dw .frame_7
	dw .frame_8
	dw .frame_9
	dw .frame_10

.frame_0
	db 2 ; size
	db 16, 24, $10, 0
	db 8, 24, $00, 1

.frame_1
	db 6 ; size
	db 16, 9, $09, 0
	db 16, 24, $21, 0
	db 8, 24, $11, 0
	db 8, 16, $10, 0
	db 0, 24, $01, 1
	db 0, 16, $00, 1

.frame_2
	db 12 ; size
	db 16, 24, $05, 0
	db 8, 24, $22, 0
	db 0, 24, $12, 1
	db -8, 24, $02, 1
	db 16, 8, $0b, 0
	db 16, 0, $0a, 0
	db 8, 1, $09, 0
	db 8, 16, $21, 0
	db 0, 16, $11, 0
	db 0, 8, $10, 0
	db -8, 16, $01, 1
	db -8, 8, $00, 1

.frame_3
	db 21 ; size
	db 16, 16, $1b, 0
	db 16, 8, $1a, 0
	db 16, 0, $19, 0
	db 16, -8, $18, 0
	db 16, 24, $16, 0
	db 8, 24, $06, 0
	db 0, 24, $23, 1
	db -8, 24, $13, 1
	db -16, 24, $03, 1
	db 8, 16, $05, 0
	db 0, 16, $22, 0
	db -8, 16, $12, 1
	db -16, 16, $02, 1
	db 8, 0, $0b, 0
	db 8, -8, $0a, 0
	db 0, -7, $09, 0
	db 0, 8, $21, 0
	db -8, 8, $11, 0
	db -8, 0, $10, 0
	db -16, 8, $01, 1
	db -16, 0, $00, 1

.frame_4
	db 27 ; size
	db 16, 8, $0f, 0
	db 16, 0, $1e, 0
	db 16, -8, $1d, 0
	db 8, 0, $0e, 0
	db 8, -8, $0d, 0
	db 15, -16, $1c, 0
	db 7, -16, $0c, 0
	db 16, 16, $26, 0
	db 16, 24, $27, 0
	db 8, 24, $17, 0
	db 0, 24, $07, 0
	db -8, 24, $24, 1
	db -16, 24, $14, 1
	db 8, 16, $16, 0
	db 0, 16, $06, 0
	db -8, 16, $23, 1
	db -16, 16, $13, 1
	db -24, 16, $03, 1
	db 0, 8, $05, 0
	db -8, 8, $22, 0
	db -16, 8, $12, 1
	db -24, 8, $02, 1
	db -8, 0, $21, 0
	db -16, 0, $11, 0
	db -16, -8, $10, 0
	db -24, 0, $01, 1
	db -24, -8, $00, 1

.frame_5
	db 33 ; size
	db 16, 24, $1f, 0
	db 8, 24, $28, 0
	db 0, 24, $23, 1
	db -8, 24, $08, 1
	db -16, 24, $25, 1
	db -24, 24, $15, 1
	db 16, 16, $07, 0
	db 16, 8, $07, 0
	db 16, 0, $07, 0
	db 16, -8, $07, 0
	db 16, -16, $32, 0
	db 16, -24, $31, 0
	db 8, 8, $34, 0
	db 8, 0, $34, 0
	db 8, -8, $33, 0
	db 8, -16, $0f, 0
	db 8, -24, $30, 0
	db 0, -24, $20, 0
	db 8, 16, $27, 0
	db 0, 16, $17, 0
	db -8, 16, $07, 0
	db -16, 16, $24, 1
	db -24, 16, $14, 1
	db 0, 8, $16, 0
	db -8, 8, $06, 0
	db -16, 8, $23, 1
	db -24, 8, $13, 1
	db -8, 0, $05, 0
	db -16, 0, $22, 0
	db -24, 0, $12, 1
	db -16, -8, $21, 0
	db -24, -8, $11, 0
	db -24, -16, $10, 0

.frame_6
	db 30 ; size
	db 16, 16, $3e, 2
	db 16, 8, $3d, 2
	db 16, 0, $3c, 2
	db 16, -8, $3b, 2
	db 8, 16, $46, 2
	db 8, 8, $45, 2
	db 8, 0, $44, 2
	db 8, -8, $43, 2
	db 0, 8, $3a, 2
	db 0, 0, $39, 2
	db 0, -8, $38, 2
	db -8, 8, $2b, 1 | OAM_XFLIP
	db -8, 16, $2a, 1 | OAM_XFLIP
	db -8, 24, $29, 1 | OAM_XFLIP
	db -8, 0, $2b, 1
	db -8, -8, $2a, 1
	db -8, -16, $29, 1
	db -8, -24, $15, 1 | OAM_XFLIP
	db 0, 16, $07, 0
	db 0, 24, $37, 1 | OAM_XFLIP
	db 0, -16, $37, 1
	db 0, -24, $36, 1
	db 0, -32, $35, 0
	db 8, 24, $47, 0
	db 16, 24, $3f, 0
	db 8, -16, $42, 2
	db 8, -24, $41, 0
	db 8, -32, $40, 0
	db 16, -16, $32, 0
	db 16, -24, $31, 0

.frame_7
	db 30 ; size
	db -8, 8, $2b, 1 | OAM_XFLIP
	db -8, 16, $2a, 1 | OAM_XFLIP
	db -8, 24, $29, 1 | OAM_XFLIP
	db -8, 0, $2b, 1
	db -8, -8, $2a, 1
	db -8, -16, $29, 1
	db -8, -24, $15, 1 | OAM_XFLIP
	db 0, 16, $07, 0
	db 0, 8, $07, 0
	db 0, 0, $07, 0
	db 0, -8, $07, 0
	db 0, 24, $37, 1 | OAM_XFLIP
	db 0, -16, $37, 1
	db 0, -24, $36, 1
	db 0, -32, $35, 0
	db 8, 24, $47, 0
	db 16, 24, $3f, 0
	db 8, 16, $2f, 0
	db 8, 8, $2e, 0
	db 8, 0, $2d, 0
	db 8, -8, $2c, 0
	db 8, -16, $42, 0
	db 8, -24, $41, 0
	db 8, -32, $40, 0
	db 16, 16, $07, 0
	db 16, 8, $07, 0
	db 16, 0, $07, 0
	db 16, -8, $07, 0
	db 16, -16, $32, 0
	db 16, -24, $31, 0

.frame_8
	db 24 ; size
	db 16, 24, $07, 0
	db 8, 24, $36, 1 | OAM_XFLIP
	db 0, 24, $15, 1
	db 0, 0, $2b, 1 | OAM_XFLIP
	db 0, 8, $2a, 1 | OAM_XFLIP
	db 0, 16, $29, 1 | OAM_XFLIP
	db 0, -8, $2b, 1
	db 0, -16, $2a, 1
	db 0, -24, $29, 1
	db 0, -32, $15, 1 | OAM_XFLIP
	db 8, 8, $07, 0
	db 8, 0, $07, 0
	db 8, -8, $07, 0
	db 8, -16, $07, 0
	db 8, 16, $37, 1 | OAM_XFLIP
	db 8, -24, $37, 1
	db 8, -32, $36, 1
	db 16, 16, $47, 0
	db 16, 8, $2f, 0
	db 16, 0, $2e, 0
	db 16, -8, $2d, 0
	db 16, -16, $2c, 0
	db 16, -24, $42, 0
	db 16, -32, $41, 0

.frame_9
	db 15 ; size
	db 16, 24, $35, OAM_XFLIP
	db 16, 16, $36, 1 | OAM_XFLIP
	db 8, 16, $15, 1
	db 8, -8, $2b, 1 | OAM_XFLIP
	db 8, 0, $2a, 1 | OAM_XFLIP
	db 8, 8, $29, 1 | OAM_XFLIP
	db 8, -16, $2b, 1
	db 8, -24, $2a, 1
	db 8, -32, $29, 1
	db 16, 0, $07, 0
	db 16, -8, $07, 0
	db 16, -16, $07, 0
	db 16, -24, $07, 0
	db 16, 8, $37, 1 | OAM_XFLIP
	db 16, -32, $37, 1

.frame_10
	db 6 ; size
	db 16, 8, $15, 1
	db 16, -16, $2b, 1 | OAM_XFLIP
	db 16, -8, $2a, 1 | OAM_XFLIP
	db 16, 0, $29, 1 | OAM_XFLIP
	db 16, -24, $2b, 1
	db 16, -32, $2a, 1

AnimData247:: ; DUEL_ANIM_VINE_PULL
	frame_table AnimFrameTableGR_56
	frame_data 0, 2, 0, 0
	frame_data 1, 2, 0, 0
	frame_data 2, 2, 0, 0
	frame_data 3, 2, 0, 0
	frame_data 4, 2, 0, 0
	frame_data 5, 2, 0, 0
	frame_data 6, 8, 0, 0
	frame_data 7, 2, 0, 0
	frame_data 8, 2, 0, 0
	frame_data 7, 2, 0, 0
	frame_data 8, 2, 0, 0
	frame_data 7, 2, 0, 0
	frame_data 8, 2, 0, 0
	frame_data 7, 2, 0, 0
	frame_data 8, 2, 0, 0
	frame_data 5, 1, 0, 0
	frame_data 4, 1, 0, 0
	frame_data 3, 1, 0, 0
	frame_data 2, 1, 0, 0
	frame_data 1, 1, 0, 0
	frame_data 0, 1, 0, 0
	frame_data 0, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_56::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5
	dw .frame_6
	dw .frame_7
	dw .frame_8

.frame_0
	db 6 ; size
	db -64, -24, $00, 0
	db -64, -16, $03, 0
	db -64, 0, $02, OAM_XFLIP
	db -64, 8, $01, OAM_XFLIP
	db -56, -16, $02, 0
	db -56, -24, $01, 0

.frame_1
	db 11 ; size
	db -56, 8, $00, OAM_XFLIP
	db -48, -24, $00, 0
	db -56, -24, $00, 0
	db -64, 8, $00, OAM_XFLIP
	db -64, -25, $00, 0
	db -56, 0, $03, OAM_XFLIP
	db -48, -16, $03, 0
	db -48, 8, $02, 0
	db -48, 0, $01, 0
	db -40, -16, $02, 0
	db -40, -24, $01, 0

.frame_2
	db 15 ; size
	db -40, 10, $00, OAM_XFLIP
	db -32, -23, $00, 0
	db -40, -24, $00, 0
	db -64, 9, $00, OAM_XFLIP
	db -64, -23, $00, 0
	db -56, 9, $00, OAM_XFLIP
	db -56, -23, $00, 0
	db -48, 10, $00, OAM_XFLIP
	db -48, -24, $00, 0
	db -40, 2, $03, OAM_XFLIP
	db -31, -15, $03, 0
	db -32, 10, $02, 0
	db -32, 2, $01, 0
	db -24, -15, $02, 0
	db -24, -23, $01, 0

.frame_3
	db 20 ; size
	db -28, 11, $00, OAM_XFLIP
	db -20, 10, $00, OAM_XFLIP
	db -16, -23, $00, 0
	db -24, -24, $00, 0
	db -18, 2, $03, OAM_XFLIP
	db -13, -15, $03, 0
	db -12, 10, $02, 0
	db -12, 2, $01, 0
	db -8, -15, $02, 0
	db -8, -23, $01, 0
	db -64, 12, $00, OAM_XFLIP
	db -64, -24, $00, 0
	db -56, 11, $00, OAM_XFLIP
	db -56, -23, $00, 0
	db -48, 10, $00, OAM_XFLIP
	db -48, -22, $00, 0
	db -40, 10, $00, OAM_XFLIP
	db -40, -22, $00, 0
	db -32, 11, $00, OAM_XFLIP
	db -32, -23, $00, 0

.frame_4
	db 22 ; size
	db 6, 7, $04, OAM_XFLIP
	db 14, 7, $05, OAM_XFLIP
	db 16, -20, $05, 0
	db 8, -20, $04, 0
	db -10, 11, $00, OAM_XFLIP
	db -2, 10, $00, OAM_XFLIP
	db 0, -23, $00, 0
	db -8, -24, $00, 0
	db -48, 12, $00, OAM_XFLIP
	db -48, -24, $00, 0
	db -40, 11, $00, OAM_XFLIP
	db -40, -23, $00, 0
	db -32, 10, $00, OAM_XFLIP
	db -32, -22, $00, 0
	db -24, 10, $00, OAM_XFLIP
	db -24, -22, $00, 0
	db -16, 11, $00, OAM_XFLIP
	db -16, -23, $00, 0
	db -64, 13, $00, OAM_XFLIP
	db -64, -22, $00, 0
	db -56, 13, $00, OAM_XFLIP
	db -56, -23, $00, 0

.frame_5
	db 24 ; size
	db 24, 7, $04, OAM_XFLIP
	db 24, -20, $04, 0
	db 8, 11, $00, OAM_XFLIP
	db 16, 10, $00, OAM_XFLIP
	db 16, -23, $00, 0
	db 8, -24, $00, 0
	db -32, 12, $00, OAM_XFLIP
	db -32, -24, $00, 0
	db -24, 11, $00, OAM_XFLIP
	db -24, -23, $00, 0
	db -16, 10, $00, OAM_XFLIP
	db -16, -22, $00, 0
	db -8, 10, $00, OAM_XFLIP
	db -8, -22, $00, 0
	db 0, 11, $00, OAM_XFLIP
	db 0, -23, $00, 0
	db -48, 13, $00, OAM_XFLIP
	db -48, -22, $00, 0
	db -40, 13, $00, OAM_XFLIP
	db -40, -23, $00, 0
	db -64, 12, $00, OAM_XFLIP
	db -64, -20, $00, 0
	db -56, 12, $00, OAM_XFLIP
	db -56, -21, $00, 0

.frame_6
	db 24 ; size
	db 24, 11, $00, OAM_XFLIP
	db 24, -24, $00, 0
	db 16, 11, $00, OAM_XFLIP
	db 16, -23, $00, 0
	db -64, 12, $00, 0
	db -64, -21, $00, 0
	db -56, 11, $00, 0
	db -56, -21, $00, 0
	db -48, 12, $00, 0
	db -48, -20, $00, 0
	db -40, 12, $00, 0
	db -40, -21, $00, 0
	db -32, 13, $00, 0
	db -32, -22, $00, 0
	db -24, 13, $00, 0
	db -24, -23, $00, 0
	db -16, 12, $00, 0
	db -16, -24, $00, 0
	db -8, 11, $00, 0
	db -8, -23, $00, 0
	db 0, 10, $00, 0
	db 0, -22, $00, 0
	db 8, 10, $00, 0
	db 8, -22, $00, 0

.frame_7
	db 34 ; size
	db -8, 5, $07, OAM_XFLIP
	db -16, 5, $07, OAM_XFLIP
	db -24, 5, $07, OAM_XFLIP
	db -32, 5, $07, OAM_XFLIP
	db -40, 5, $07, OAM_XFLIP
	db -8, -13, $07, 0
	db -16, -13, $07, 0
	db -24, -13, $07, 0
	db -32, -13, $07, 0
	db -40, -13, $07, 0
	db 24, 12, $06, 0
	db 16, 12, $06, 0
	db 8, 12, $06, 0
	db 0, 12, $06, 0
	db -8, 12, $06, 0
	db -16, 12, $06, 0
	db -24, 12, $06, 0
	db -32, 12, $06, 0
	db -40, 12, $06, 0
	db -48, 12, $06, 0
	db -56, 12, $06, 0
	db -64, 12, $06, 0
	db 24, -20, $06, 0
	db 16, -20, $06, 0
	db 8, -20, $06, 0
	db 0, -20, $06, 0
	db -8, -20, $06, 0
	db -16, -20, $06, 0
	db -24, -20, $06, 0
	db -32, -20, $06, 0
	db -40, -20, $06, 0
	db -48, -20, $06, 0
	db -56, -20, $06, 0
	db -64, -20, $06, 0

.frame_8
	db 34 ; size
	db -8, 19, $07, 0
	db -16, 19, $07, 0
	db -24, 19, $07, 0
	db -32, 19, $07, 0
	db -40, 19, $07, 0
	db -8, -27, $07, OAM_XFLIP
	db -16, -27, $07, OAM_XFLIP
	db -24, -27, $07, OAM_XFLIP
	db -32, -27, $07, OAM_XFLIP
	db -40, -27, $07, OAM_XFLIP
	db 24, 12, $06, 0
	db 16, 12, $06, 0
	db 8, 12, $06, 0
	db 0, 12, $06, 0
	db -8, 12, $06, 0
	db -16, 12, $06, 0
	db -24, 12, $06, 0
	db -32, 12, $06, 0
	db -40, 12, $06, 0
	db -48, 12, $06, 0
	db -56, 12, $06, 0
	db -64, 12, $06, 0
	db 24, -20, $06, 0
	db 16, -20, $06, 0
	db 8, -20, $06, 0
	db 0, -20, $06, 0
	db -8, -20, $06, 0
	db -16, -20, $06, 0
	db -24, -20, $06, 0
	db -32, -20, $06, 0
	db -40, -20, $06, 0
	db -48, -20, $06, 0
	db -56, -20, $06, 0
	db -64, -20, $06, 0

AnimData248:: ; DUEL_ANIM_PERPLEX
	frame_table AnimFrameTableGR_57
	frame_data 0, 6, 0, 0
	frame_data 1, 6, 0, 0
	frame_data 2, 6, 0, 0
	frame_data 3, 6, 0, 0
	frame_data 4, 6, 0, 0
	frame_data 5, 3, 0, 0
	frame_data 6, 6, 0, 0
	frame_data 5, 3, 0, 0
	frame_data 4, 6, 0, 0
	frame_data 5, 3, 0, 0
	frame_data 6, 6, 0, 0
	frame_data 5, 3, 0, 0
	frame_data 5, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_57::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5
	dw .frame_6

.frame_0
	db 9 ; size
	db -24, 24, $10, 0
	db 8, 0, $0f, 2
	db 8, -8, $0e, 2
	db 8, -16, $0d, 2
	db 8, -24, $0c, 2
	db 0, 0, $07, 2
	db 0, -8, $06, 1
	db 0, -16, $05, 2
	db 0, -24, $04, 2

.frame_1
	db 12 ; size
	db -16, 24, $11, 0
	db -16, 16, $10, 0
	db -24, 24, $09, 0
	db -24, 16, $08, 0
	db 8, 0, $0f, 2
	db 8, -8, $0e, 2
	db 8, -16, $0d, 2
	db 8, -24, $0c, 2
	db 0, 0, $07, 2
	db 0, -8, $06, 1
	db 0, -16, $05, 2
	db 0, -24, $04, 2

.frame_2
	db 14 ; size
	db -16, 24, $12, 0
	db -16, 16, $11, 0
	db -16, 8, $10, 0
	db -24, 24, $0a, 0
	db -24, 16, $09, 0
	db -24, 8, $08, 0
	db 8, 0, $0f, 2
	db 8, -8, $0e, 2
	db 8, -16, $0d, 2
	db 8, -24, $0c, 2
	db 0, 0, $07, 2
	db 0, -8, $06, 1
	db 0, -16, $05, 2
	db 0, -24, $04, 2

.frame_3
	db 16 ; size
	db -16, 24, $13, 0
	db -16, 16, $12, 0
	db -16, 8, $11, 0
	db -16, 0, $10, 0
	db -24, 24, $0b, 0
	db -24, 16, $0a, 0
	db -24, 8, $09, 0
	db -24, 0, $08, 0
	db 8, 0, $0f, 2
	db 8, -8, $0e, 2
	db 8, -16, $0d, 2
	db 8, -24, $0c, 2
	db 0, 0, $07, 2
	db 0, -8, $06, 1
	db 0, -16, $05, 2
	db 0, -24, $04, 2

.frame_4
	db 21 ; size
	db -24, 24, $14, 0
	db -8, 16, $13, 0
	db -8, 8, $12, 0
	db -8, 0, $11, 0
	db -8, -8, $10, 0
	db -16, 16, $0b, 0
	db -16, 8, $0a, 0
	db -16, 0, $09, 0
	db -16, -8, $08, 0
	db -24, 16, $03, 0
	db -24, 8, $02, 0
	db -24, 0, $01, 0
	db -24, -8, $00, 0
	db 8, 0, $0f, 2
	db 8, -8, $0e, 2
	db 8, -16, $0d, 2
	db 8, -24, $0c, 2
	db 0, 0, $07, 2
	db 0, -8, $06, 1
	db 0, -16, $05, 2
	db 0, -24, $04, 2

.frame_5
	db 37 ; size
	db 0, -8, $16, 1 | OAM_YFLIP
	db 0, 0, $16, 1 | OAM_XFLIP | OAM_YFLIP
	db -8, 0, $16, 1 | OAM_XFLIP
	db -16, 0, $15, 1 | OAM_YFLIP
	db -16, 8, $15, 1 | OAM_XFLIP | OAM_YFLIP
	db -8, 8, $15, 1 | OAM_XFLIP
	db 8, 8, $15, 1 | OAM_XFLIP
	db 8, -8, $15, 1 | OAM_XFLIP
	db 8, -16, $15, 1
	db 0, -16, $15, 1 | OAM_YFLIP
	db 0, 8, $15, 1 | OAM_XFLIP | OAM_YFLIP
	db 8, 0, $15, 1
	db -16, -8, $15, 1 | OAM_XFLIP | OAM_YFLIP
	db -16, -16, $15, 1 | OAM_YFLIP
	db -8, -8, $16, 1
	db -8, -16, $15, 1
	db -24, 24, $14, 0
	db -8, 16, $13, 0
	db -8, 8, $12, 0
	db -8, 0, $11, 0
	db -8, -8, $10, 0
	db -16, 16, $0b, 0
	db -16, 8, $0a, 0
	db -16, 0, $09, 0
	db -16, -8, $08, 0
	db -24, 16, $03, 0
	db -24, 8, $02, 0
	db -24, 0, $01, 0
	db -24, -8, $00, 0
	db 8, 0, $0f, 2
	db 8, -8, $0e, 2
	db 8, -16, $0d, 2
	db 8, -24, $0c, 2
	db 0, 0, $07, 2
	db 0, -8, $06, 1
	db 0, -16, $05, 2
	db 0, -24, $04, 2

.frame_6
	db 16 ; size
	db 0, -8, $16, 1 | OAM_YFLIP
	db 0, 0, $16, 1 | OAM_XFLIP | OAM_YFLIP
	db -8, 0, $16, 1 | OAM_XFLIP
	db -16, 0, $15, 1 | OAM_YFLIP
	db -16, 8, $15, 1 | OAM_XFLIP | OAM_YFLIP
	db -8, 8, $15, 1 | OAM_XFLIP
	db 8, 8, $15, 1 | OAM_XFLIP
	db 8, -8, $15, 1 | OAM_XFLIP
	db 8, -16, $15, 1
	db 0, -16, $15, 1 | OAM_YFLIP
	db 0, 8, $15, 1 | OAM_XFLIP | OAM_YFLIP
	db 8, 0, $15, 1
	db -16, -8, $15, 1 | OAM_XFLIP | OAM_YFLIP
	db -16, -16, $15, 1 | OAM_YFLIP
	db -8, -8, $16, 1
	db -8, -16, $15, 1

AnimData249:: ; DUEL_ANIM_NINE_TAILS
	frame_table AnimFrameTableGR_58
	frame_data 0, 4, 0, 0
	frame_data 1, 4, 0, 0
	frame_data 2, 4, 0, 0
	frame_data 3, 4, 0, 0
	frame_data 4, 6, 0, 0
	frame_data 5, 6, 0, 0
	frame_data 6, 6, 0, 0
	frame_data 7, 6, 0, 0
	frame_data 8, 6, 0, 0
	frame_data 9, 6, 0, 0
	frame_data 10, 6, 0, 0
	frame_data 11, 6, 0, 0
	frame_data 10, 6, 0, 0
	frame_data 11, 6, 0, 0
	frame_data 10, 6, 0, 0
	frame_data 11, 6, 0, 0
	frame_data 11, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_58::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5
	dw .frame_6
	dw .frame_7
	dw .frame_8
	dw .frame_9
	dw .frame_10
	dw .frame_11

.frame_0
	db 2 ; size
	db 16, 0, $01, 0
	db 16, -8, $00, 0

.frame_1
	db 4 ; size
	db 16, 0, $03, 0
	db 16, -8, $02, 0
	db 8, 0, $01, 0
	db 8, -8, $00, 0

.frame_2
	db 6 ; size
	db 16, 0, $05, 0
	db 16, -8, $04, 0
	db 8, 0, $03, 0
	db 8, -8, $02, 0
	db 0, 0, $01, 0
	db 0, -8, $00, 0

.frame_3
	db 7 ; size
	db 16, -2, $06, 0
	db 8, 0, $05, 0
	db 8, -8, $04, 0
	db 0, 0, $03, 0
	db 0, -8, $02, 0
	db -8, 0, $01, 0
	db -8, -8, $00, 0

.frame_4
	db 8 ; size
	db 16, -2, $0e, OAM_XFLIP
	db 8, -8, $0d, OAM_XFLIP
	db 8, 0, $0c, OAM_XFLIP
	db 0, -8, $0b, OAM_XFLIP
	db 0, 0, $0a, OAM_XFLIP
	db -8, -8, $09, OAM_XFLIP
	db -8, 0, $08, OAM_XFLIP
	db -16, -4, $07, OAM_XFLIP

.frame_5
	db 8 ; size
	db 16, -6, $0e, 0
	db 8, 0, $0d, 0
	db 8, -8, $0c, 0
	db 0, 0, $0b, 0
	db 0, -8, $0a, 0
	db -8, 0, $09, 0
	db -8, -8, $08, 0
	db -16, -4, $07, 0

.frame_6
	db 18 ; size
	db 16, -8, $0f, 0
	db 8, -8, $17, 0
	db 10, -16, $16, 0
	db 0, -8, $15, 0
	db 2, -16, $14, 0
	db -8, -8, $13, 0
	db -6, -16, $12, 0
	db -16, -8, $11, 0
	db -14, -16, $10, 0
	db 16, 0, $0f, OAM_XFLIP
	db 8, 0, $17, OAM_XFLIP
	db 10, 8, $16, OAM_XFLIP
	db 0, 0, $15, OAM_XFLIP
	db 2, 8, $14, OAM_XFLIP
	db -8, 0, $13, OAM_XFLIP
	db -6, 8, $12, OAM_XFLIP
	db -16, 0, $11, OAM_XFLIP
	db -14, 8, $10, OAM_XFLIP

.frame_7
	db 29 ; size
	db -16, -4, $07, OAM_XFLIP
	db 16, -8, $25, 0
	db 16, -16, $24, 0
	db 15, -24, $23, 0
	db 8, -8, $22, 0
	db 8, -16, $21, 0
	db 7, -24, $20, 0
	db 0, -8, $1f, 0
	db 0, -16, $1e, 0
	db -1, -24, $1d, 0
	db -8, -8, $1c, 0
	db -8, -16, $1b, 0
	db -9, -24, $1a, 0
	db -16, -8, $19, 0
	db -16, -16, $18, 0
	db 16, 0, $25, OAM_XFLIP
	db 16, 8, $24, OAM_XFLIP
	db 15, 16, $23, OAM_XFLIP
	db 8, 0, $22, OAM_XFLIP
	db 8, 8, $21, OAM_XFLIP
	db 7, 16, $20, OAM_XFLIP
	db 0, 0, $1f, OAM_XFLIP
	db 0, 8, $1e, OAM_XFLIP
	db -1, 16, $1d, OAM_XFLIP
	db -8, 0, $1c, OAM_XFLIP
	db -8, 8, $1b, OAM_XFLIP
	db -9, 16, $1a, OAM_XFLIP
	db -16, 0, $19, OAM_XFLIP
	db -16, 8, $18, OAM_XFLIP

.frame_8
	db 33 ; size
	db 16, 24, $45, 0
	db 12, 8, $44, 0
	db 16, 0, $43, 0
	db 16, -8, $42, 0
	db 16, -16, $41, 0
	db 16, -32, $40, 0
	db 8, 24, $3f, 0
	db 8, 16, $3e, 0
	db 4, 8, $3d, 0
	db 8, 0, $3c, 0
	db 8, -8, $3b, 0
	db 8, -16, $3a, 0
	db 9, -24, $39, 0
	db 8, -32, $38, 0
	db 0, 24, $37, 0
	db 0, 16, $36, 0
	db -4, 8, $35, 0
	db 0, 0, $34, 0
	db 0, -8, $33, 0
	db 0, -16, $32, 0
	db 1, -24, $31, 0
	db 0, -32, $30, 0
	db -8, 24, $2f, 0
	db -8, 16, $2e, 0
	db -12, 8, $2d, 0
	db -8, 0, $2c, 0
	db -8, -8, $2b, 0
	db -8, -16, $2a, 0
	db -7, -24, $29, 0
	db -8, -32, $28, 0
	db -16, -16, $27, 0
	db -15, -24, $26, 0
	db -16, -4, $07, 0

.frame_9
	db 37 ; size
	db -17, 2, $46, 1
	db -16, -21, $46, 1
	db -13, 24, $46, 1
	db 0, -34, $46, 1
	db 16, -32, $45, OAM_XFLIP
	db 12, -16, $44, OAM_XFLIP
	db 16, -8, $43, OAM_XFLIP
	db 16, 0, $42, OAM_XFLIP
	db 16, 8, $41, OAM_XFLIP
	db 16, 24, $40, OAM_XFLIP
	db 8, -32, $3f, OAM_XFLIP
	db 8, -24, $3e, OAM_XFLIP
	db 4, -16, $3d, OAM_XFLIP
	db 8, -8, $3c, OAM_XFLIP
	db 8, 0, $3b, OAM_XFLIP
	db 8, 8, $3a, OAM_XFLIP
	db 9, 16, $39, OAM_XFLIP
	db 8, 24, $38, OAM_XFLIP
	db 0, -32, $37, OAM_XFLIP
	db 0, -24, $36, OAM_XFLIP
	db -4, -16, $35, OAM_XFLIP
	db 0, -8, $34, OAM_XFLIP
	db 0, 0, $33, OAM_XFLIP
	db 0, 8, $32, OAM_XFLIP
	db 1, 16, $31, OAM_XFLIP
	db 0, 24, $30, OAM_XFLIP
	db -8, -32, $2f, OAM_XFLIP
	db -8, -24, $2e, OAM_XFLIP
	db -12, -16, $2d, OAM_XFLIP
	db -8, -8, $2c, OAM_XFLIP
	db -8, 0, $2b, OAM_XFLIP
	db -8, 8, $2a, OAM_XFLIP
	db -7, 16, $29, OAM_XFLIP
	db -8, 24, $28, OAM_XFLIP
	db -16, 8, $27, OAM_XFLIP
	db -15, 16, $26, OAM_XFLIP
	db -16, -4, $07, OAM_XFLIP

.frame_10
	db 40 ; size
	db -16, 16, $46, 1
	db -17, -8, $46, 1
	db -10, -28, $46, 1
	db -20, -20, $47, 1
	db -24, 2, $47, 1 | OAM_XFLIP
	db -16, 26, $47, 1 | OAM_XFLIP
	db -1, -34, $47, 1
	db 16, 24, $45, 0
	db 12, 8, $44, 0
	db 16, 0, $43, 0
	db 16, -8, $42, 0
	db 16, -16, $41, 0
	db 16, -32, $40, 0
	db 8, 24, $3f, 0
	db 8, 16, $3e, 0
	db 4, 8, $3d, 0
	db 8, 0, $3c, 0
	db 8, -8, $3b, 0
	db 8, -16, $3a, 0
	db 9, -24, $39, 0
	db 8, -32, $38, 0
	db 0, 24, $37, 0
	db 0, 16, $36, 0
	db -4, 8, $35, 0
	db 0, 0, $34, 0
	db 0, -8, $33, 0
	db 0, -16, $32, 0
	db 1, -24, $31, 0
	db 0, -32, $30, 0
	db -8, 24, $2f, 0
	db -8, 16, $2e, 0
	db -12, 8, $2d, 0
	db -8, 0, $2c, 0
	db -8, -8, $2b, 0
	db -8, -16, $2a, 0
	db -7, -24, $29, 0
	db -8, -32, $28, 0
	db -16, -16, $27, 0
	db -15, -24, $26, 0
	db -16, -4, $07, 0

.frame_11
	db 40 ; size
	db -22, 18, $47, 1 | OAM_XFLIP
	db -24, -11, $47, 1
	db -16, -32, $47, 1
	db -17, 2, $46, 1
	db -16, -21, $46, 1
	db -13, 24, $46, 1
	db 0, -34, $46, 1
	db 16, -32, $45, OAM_XFLIP
	db 12, -16, $44, OAM_XFLIP
	db 16, -8, $43, OAM_XFLIP
	db 16, 0, $42, OAM_XFLIP
	db 16, 8, $41, OAM_XFLIP
	db 16, 24, $40, OAM_XFLIP
	db 8, -32, $3f, OAM_XFLIP
	db 8, -24, $3e, OAM_XFLIP
	db 4, -16, $3d, OAM_XFLIP
	db 8, -8, $3c, OAM_XFLIP
	db 8, 0, $3b, OAM_XFLIP
	db 8, 8, $3a, OAM_XFLIP
	db 9, 16, $39, OAM_XFLIP
	db 8, 24, $38, OAM_XFLIP
	db 0, -32, $37, OAM_XFLIP
	db 0, -24, $36, OAM_XFLIP
	db -4, -16, $35, OAM_XFLIP
	db 0, -8, $34, OAM_XFLIP
	db 0, 0, $33, OAM_XFLIP
	db 0, 8, $32, OAM_XFLIP
	db 1, 16, $31, OAM_XFLIP
	db 0, 24, $30, OAM_XFLIP
	db -8, -32, $2f, OAM_XFLIP
	db -8, -24, $2e, OAM_XFLIP
	db -12, -16, $2d, OAM_XFLIP
	db -8, -8, $2c, OAM_XFLIP
	db -8, 0, $2b, OAM_XFLIP
	db -8, 8, $2a, OAM_XFLIP
	db -7, 16, $29, OAM_XFLIP
	db -8, 24, $28, OAM_XFLIP
	db -16, 8, $27, OAM_XFLIP
	db -15, 16, $26, OAM_XFLIP
	db -16, -4, $07, OAM_XFLIP

AnimData250:: ; DUEL_ANIM_BONE_HEADBUTT
	frame_table AnimFrameTableGR_59
	frame_data 0, 2, -128, 0
	frame_data 0, 2, -8, 0
	frame_data 0, 2, -8, 0
	frame_data 0, 2, -8, 0
	frame_data 0, 2, -8, 0
	frame_data 0, 2, -8, 0
	frame_data 0, 2, -8, 0
	frame_data 0, 2, -8, 0
	frame_data 0, 2, -8, 0
	frame_data 0, 2, -8, 0
	frame_data 0, 2, -8, 0
	frame_data 0, 2, -8, 0
	frame_data 0, 2, -8, 0
	frame_data 0, 2, -8, 0
	frame_data 0, 2, -8, 0
	frame_data 0, 2, -8, 0
	frame_data 1, 2, -8, 0
	frame_data 0, 2, 0, 0
	frame_data 1, 2, 0, 0
	frame_data 0, 2, -8, -4
	frame_data 0, 2, -8, -4
	frame_data 0, 2, -8, -4
	frame_data 0, 2, -8, -4
	frame_data 0, 2, -8, -4
	frame_data 0, 2, -8, -4
	frame_data 0, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_59::
	dw .frame_0
	dw .frame_1

.frame_0
	db 6 ; size
	db 8, -2, $05, 0
	db 0, 7, $04, 0
	db 0, -1, $03, 0
	db -8, 8, $02, 0
	db -8, 0, $01, 0
	db -16, 0, $00, 0

.frame_1
	db 22 ; size
	db 8, -2, $05, 0
	db 0, 7, $04, 0
	db 0, -1, $03, 0
	db -8, 8, $02, 0
	db -8, 0, $01, 0
	db -16, 0, $00, 0
	db 2, 8, $13, 1
	db 8, -10, $15, 1
	db 8, -18, $14, 1
	db 0, -7, $12, 1
	db 0, -15, $11, 1
	db -8, -5, $10, 1
	db -8, -13, $0f, 1
	db -8, -21, $0e, 1
	db -16, 10, $0d, 1
	db -16, 2, $0c, 1
	db -16, -6, $0b, 1
	db -16, -14, $0a, 1
	db -16, -22, $09, 1
	db -24, 3, $08, 1
	db -24, -5, $07, 1
	db -24, -13, $06, 1

AnimData251:: ; DUEL_ANIM_DRILL_DIVE
	frame_table AnimFrameTableGR_5A
	frame_data 0, 1, 120, -30
	frame_data 1, 1, -8, 2
	frame_data 0, 1, -8, 2
	frame_data 1, 1, -8, 2
	frame_data 0, 1, -8, 2
	frame_data 1, 1, -8, 2
	frame_data 0, 1, -8, 2
	frame_data 1, 1, -8, 2
	frame_data 0, 1, -8, 2
	frame_data 1, 1, -8, 2
	frame_data 0, 1, -8, 2
	frame_data 1, 1, -8, 2
	frame_data 0, 1, -8, 2
	frame_data 1, 1, -8, 2
	frame_data 0, 1, -8, 2
	frame_data 1, 1, -8, 2
	frame_data 2, 2, 0, 0
	frame_data 0, 1, -8, 2
	frame_data 3, 2, 8, -2
	frame_data 4, 1, 8, 2
	frame_data 2, 2, -8, -2
	frame_data 5, 2, 0, 0
	frame_data 4, 2, -8, -3
	frame_data 5, 2, -8, -3
	frame_data 4, 2, -8, -3
	frame_data 5, 2, -8, -3
	frame_data 5, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_5A::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5

.frame_0
	db 6 ; size
	db -8, 24, $05, 0
	db -8, 16, $04, 0
	db -8, 8, $03, 0
	db -7, 0, $02, 0
	db -16, 23, $01, 0
	db -16, 15, $00, 0

.frame_1
	db 6 ; size
	db -8, 24, $0b, 0
	db -8, 16, $0a, 0
	db -8, 8, $09, 0
	db -7, 0, $08, 0
	db -16, 23, $07, 0
	db -16, 15, $06, 0

.frame_2
	db 4 ; size
	db 0, 0, $0f, 1
	db 0, -8, $0e, 1
	db -8, 0, $0d, 1
	db -8, -8, $0c, 1

.frame_3
	db 4 ; size
	db -8, -8, $0f, 1 | OAM_XFLIP | OAM_YFLIP
	db -8, 0, $0e, 1 | OAM_XFLIP | OAM_YFLIP
	db 0, -8, $0d, 1 | OAM_XFLIP | OAM_YFLIP
	db 0, 0, $0c, 1 | OAM_XFLIP | OAM_YFLIP

.frame_4
	db 6 ; size
	db -11, 0, $05, OAM_YFLIP
	db -11, -8, $04, OAM_YFLIP
	db -11, -16, $03, OAM_YFLIP
	db -12, -24, $02, OAM_YFLIP
	db -3, -1, $01, OAM_YFLIP
	db -3, -9, $00, OAM_YFLIP

.frame_5
	db 6 ; size
	db -11, 0, $0b, OAM_YFLIP
	db -11, -8, $0a, OAM_YFLIP
	db -11, -16, $09, OAM_YFLIP
	db -12, -24, $08, OAM_YFLIP
	db -3, -1, $07, OAM_YFLIP
	db -3, -9, $06, OAM_YFLIP

AnimData252:: ; DUEL_ANIM_DARK_SONG
	frame_table AnimFrameTableGR_5B
	frame_data 0, 6, -8, -4
	frame_data 0, 6, 0, 4
	frame_data 1, 6, 0, -4
	frame_data 1, 6, 0, 4
	frame_data 2, 6, 0, -4
	frame_data 2, 6, 0, 4
	frame_data 3, 6, 0, -4
	frame_data 3, 6, 0, 4
	frame_data 4, 6, 0, -4
	frame_data 4, 6, 0, 4
	frame_data 5, 6, 0, -4
	frame_data 5, 6, 0, 4
	frame_data 6, 6, 0, -4
	frame_data 6, 6, 4, 4
	frame_data 7, 6, 0, -4
	frame_data 7, 6, 4, 4
	frame_data 7, -1, 0, 0
	frame_data 0, 0, 0, 0

AnimFrameTableGR_5B::
	dw .frame_0
	dw .frame_1
	dw .frame_2
	dw .frame_3
	dw .frame_4
	dw .frame_5
	dw .frame_6
	dw .frame_7

.frame_0
	db 2 ; size
	db -24, -8, $02, OAM_YFLIP
	db -16, -8, $00, 0

.frame_1
	db 8 ; size
	db -16, 0, $02, OAM_YFLIP
	db -21, -16, $01, 1
	db -25, 17, $03, 2 | OAM_XFLIP
	db -8, 0, $00, 0
	db -16, -16, $02, 1
	db -26, 25, $03, 2
	db -17, 15, $00, 2
	db -18, 24, $00, 2

.frame_2
	db 8 ; size
	db -8, 4, $02, OAM_YFLIP
	db -13, -22, $01, 1
	db -19, 21, $03, 2 | OAM_XFLIP
	db 0, 4, $00, 0
	db -8, -22, $02, 1
	db -11, 19, $00, 2
	db -12, 28, $00, 2
	db -20, 29, $03, 2

.frame_3
	db 12 ; size
	db 5, 2, $02, 2 | OAM_YFLIP
	db -5, -24, $01, 0
	db -12, 24, $03, 1 | OAM_XFLIP
	db 13, 2, $00, 2
	db 0, -24, $02, 0
	db -4, 22, $00, 1
	db -5, 31, $00, 1
	db -13, 32, $03, 1
	db -20, -8, $07, 2
	db -28, -16, $05, 2
	db -28, -8, $06, 2
	db -36, -8, $04, 2

.frame_4
	db 12 ; size
	db 16, -2, $02, 2 | OAM_YFLIP
	db 10, -22, $01, 0
	db 0, 19, $03, 1 | OAM_XFLIP
	db 24, -2, $00, 2
	db 15, -22, $02, 0
	db -1, 27, $03, 1
	db 7, 26, $00, 1
	db 8, 17, $00, 1
	db -8, -2, $07, 2
	db -16, -11, $05, 2
	db -16, -3, $06, 2
	db -24, -4, $04, 2

.frame_5
	db 10 ; size
	db 21, -16, $01, 2
	db 10, 14, $03, OAM_XFLIP
	db 26, -16, $02, 2
	db 9, 22, $03, 0
	db 18, 12, $00, 0
	db 17, 21, $00, 0
	db 0, -8, $07, 1
	db -8, -15, $05, 1
	db -8, -7, $06, 1
	db -16, -6, $04, 1

.frame_6
	db 8 ; size
	db 18, 10, $03, OAM_XFLIP
	db 17, 18, $03, 0
	db 26, 8, $00, 0
	db 25, 17, $00, 0
	db 12, -11, $07, 1
	db 4, -19, $05, 1
	db 4, -11, $06, 1
	db -4, -11, $04, 1

.frame_7
	db 4 ; size
	db 24, -15, $07, 0
	db 16, -23, $05, 0
	db 16, -15, $06, 0
	db 8, -15, $04, 0
