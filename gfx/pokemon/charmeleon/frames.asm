	dw .frame1
	dw .frame2
	dw .frame3
	dw .frame4
	dw .frame5
.frame1
	db $00 ; bitmask
	db $24, $25, $26, $27, $28, $29, $2a, $2b, $2c, $2d, $2e, $2f
	db $30, $31, $32, $33, $34, $35
.frame2
	db $01 ; bitmask
	db $36, $37, $38, $39, $3a, $3b, $3c, $3d, $3e, $3f, $40, $41
	db $42, $43, $44, $32, $33, $34, $35
.frame3
	db $02 ; bitmask
	db $36, $45, $46, $47, $39, $3a, $48, $49, $4a, $3e, $3f, $4b
	db $4c, $4d, $4e, $4f, $50, $51, $52, $53, $35
.frame4
	db $02 ; bitmask
	db $36, $45, $46, $47, $39, $3a, $48, $54, $4a, $3e, $3f, $55
	db $56, $4d, $4e, $57, $58, $51, $52, $53, $35
.frame5
	db $03 ; bitmask
	db $59, $5a, $39, $3a, $5b, $5c, $3e, $3f, $40, $5d, $5e, $5f
