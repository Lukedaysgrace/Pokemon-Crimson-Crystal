	dw .frame1
	dw .frame2
	dw .frame3
	dw .frame4
	dw .frame5
	dw .frame6
	dw .frame7
	dw .frame8
	dw .frame9
	dw .frame10
.frame1
	db $00 ; bitmask
	db $19, $1a, $1b, $1c, $1d, $1e
.frame2
	db $01 ; bitmask
	db $00, $1f, $20, $21, $22, $23, $24, $25, $26, $27, $28, $00
	db $29
.frame3
	db $02 ; bitmask
	db $00, $1f, $20, $21, $22, $2a, $23, $24, $25, $26, $27, $28
	db $00, $29
.frame4
	db $03 ; bitmask
	db $00, $1f, $20, $21, $22, $23, $24, $25, $26, $27, $28, $00
	db $29, $2b
.frame5
	db $03 ; bitmask
	db $00, $1f, $20, $21, $22, $23, $24, $25, $26, $27, $28, $00
	db $2c, $2d
.frame6
	db $04 ; bitmask
	db $19, $1a, $1b, $1c, $1d, $1e, $2e, $2d
.frame7
	db $04 ; bitmask
	db $19, $1a, $1b, $1c, $1d, $1e, $2f, $2b
.frame8
	db $05 ; bitmask
	db $19, $1a, $1b, $30, $1c, $31, $1d, $1e, $32
.frame9
	db $05 ; bitmask
	db $19, $1a, $1b, $33, $1c, $34, $1d, $1e, $35
.frame10
	db $06 ; bitmask
	db $19, $1a, $36, $37, $38, $1d, $1e
