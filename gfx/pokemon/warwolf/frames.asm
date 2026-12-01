	dw .frame1
	dw .frame2
	dw .frame3
	dw .frame4
	dw .frame5
	dw .frame6
	dw .frame7
.frame1
	db $00 ; bitmask
	db $31, $32, $33, $34, $35, $36
.frame2
	db $01 ; bitmask
	db $37, $38, $39, $3a, $3b, $00, $3c, $3d, $3e, $3f
.frame3
	db $02 ; bitmask
	db $37, $40, $41, $42, $43, $00, $44, $45, $3f
.frame4
	db $03 ; bitmask
	db $46, $47, $48, $49
.frame5
	db $04 ; bitmask
	db $4a, $4b, $4c
.frame6
	db $05 ; bitmask
	db $4d, $4e, $4f
.frame7
	db $05 ; bitmask
	db $50, $51, $4f
