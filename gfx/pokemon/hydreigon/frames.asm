	dw .frame1
	dw .frame2
	dw .frame3
	dw .frame4
.frame1
	db $00 ; bitmask
	db $31
.frame2
	db $01 ; bitmask
	db $06, $32, $33, $34, $35, $36, $37, $38, $39, $3a, $3b, $3c
	db $3d, $3e, $3f, $40
.frame3
	db $02 ; bitmask
	db $41, $42, $43, $34, $44, $45, $37, $38, $39, $46, $47, $3b
	db $3c, $3d, $06, $48, $49, $40, $06, $4a, $4b, $4c, $4d, $4e
	db $4f, $50, $51, $52, $53
.frame4
	db $03 ; bitmask
	db $54, $55
