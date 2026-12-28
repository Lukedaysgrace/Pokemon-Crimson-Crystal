; Made by tools/text_compression.py (`make text-model`).
; Used twice: the encoder and the decoder each say what the x_ macros do.

MACRO text_pairs
	x_text_pair $a4, $7f
	x_text_pair $7f, $b3
	x_text_pair $ae, $b4
	x_text_pair $b3, $a7
	x_text_pair $a7, $a4
	x_text_pair $a8, $ad
	x_text_pair $b3, $7f
	x_text_pair $7f, $a0
	x_text_pair $b1, $a4
	x_text_pair $a4, $b1
	x_text_pair $b2, $7f
	x_text_pair $a0, $b3
	x_text_pair $b8, $ae
	x_text_pair $a7, $a0
	x_text_pair $ad, $a6
	x_text_pair $a0, $ad
	x_text_pair $b3, $ae
	x_text_pair $7f, $a8
	x_text_pair $7f, $b2
	x_text_pair $ae, $ad
	x_text_pair $a3, $7f
	x_text_pair $7f, $b6
	x_text_pair $ae, $7f
	x_text_pair $7f, $b8
	x_text_pair $a8, $b2
	x_text_pair $7f, $ac
	x_text_pair $ad, $7f
	x_text_pair $b5, $a4
	x_text_pair $a8, $b3
	x_text_pair $7f, $a1
	x_text_pair $ac, $a4
	x_text_pair $b2, $b3
	x_text_pair $b8, $7f
	x_text_pair $b1, $7f
	x_text_pair $7f, $ae
	x_text_pair $88, $7f
	x_text_pair $a4, $ad
	x_text_pair $ae, $b1
	x_text_pair $7f, $a7
	x_text_pair $a4, $a0
	x_text_pair $a0, $b1
	x_text_pair $ab, $a4
	x_text_pair $a4, $a3
	x_text_pair $b4, $7f
	x_text_pair $b2, $a4
	x_text_pair $8e, $8d
	x_text_pair $a4, $b2
	x_text_pair $ad, $a4
	x_text_pair $7f, $a2
	x_text_pair $ab, $ab
	x_text_pair $a7, $a8
	x_text_pair $b3, $a4
	x_text_pair $7f, $88
	x_text_pair $7f, $a5
	x_text_pair $8c, $8e
	x_text_pair $ad, $a3
	x_text_pair $a1, $a4
	x_text_pair $93, $a7
	x_text_pair $b4, $b1
	x_text_pair $ae, $b6
	x_text_pair $a0, $b2
	x_text_pair $7f, $a6
	x_text_pair $a6, $7f
	x_text_pair $ab, $7f
	x_text_pair $a4, $a4
	x_text_pair $a0, $ab
	x_text_pair $ae, $ac
	x_text_pair $b6, $a0
	x_text_pair $7f, $ab
	x_text_pair $a0, $7f
	x_text_pair $ae, $ae
	x_text_pair $7f, $a3
	x_text_pair $a7, $ae
	x_text_pair $b4, $b3
	x_text_pair $b1, $ae
	x_text_pair $b1, $a0
	x_text_pair $a2, $a0
	x_text_pair $a4, $b3
	x_text_pair $ad, $b3
	x_text_pair $ab, $ae
	x_text_pair $b3, $a8
	x_text_pair $98, $ae
	x_text_pair $a0, $a8
	x_text_pair $aa, $a4
	x_text_pair $b4, $b2
	x_text_pair $ad, $ae
	x_text_pair $a4, $ab
	x_text_pair $7f, $b1
	x_text_pair $a5, $ae
	x_text_pair $7f, $af
	x_text_pair $7f, $ad
	x_text_pair $b3, $b1
	x_text_pair $a2, $a7
	x_text_pair $a2, $ae
	x_text_pair $b6, $a8
	x_text_pair $a0, $b8
	x_text_pair $b1, $a8
	x_text_pair $ae, $b3
	x_text_pair $a5, $7f
	x_text_pair $8d, $7f
	x_text_pair $ab, $a8
	x_text_pair $a0, $b5
	x_text_pair $b2, $ae
	x_text_pair $ae, $a5
	x_text_pair $a6, $a7
	x_text_pair $a6, $ae
	x_text_pair $a7, $7f
	x_text_pair $a3, $a4
	x_text_pair $b3, $b3
	x_text_pair $a6, $a4
ENDM

MACRO text_contexts ; the tree to use after each character
	x_text_contexts 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	x_text_contexts 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0
	x_text_contexts 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	x_text_contexts 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	x_text_contexts 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0
	x_text_contexts 2, 0, 2, 2, 2, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	x_text_contexts 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	x_text_contexts 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0
	x_text_contexts 26, 2, 2, 2, 28, 2, 2, 2, 19, 2, 2, 2, 32, 30, 24, 2
	x_text_contexts 2, 34, 2, 25, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	x_text_contexts 6, 27, 21, 15, 3, 23, 16, 11, 8, 2, 31, 12, 18, 7, 4, 29
	x_text_contexts 2, 9, 10, 5, 13, 2, 20, 2, 14, 2, 2, 2, 2, 2, 2, 2
	x_text_contexts 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	x_text_contexts 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
	x_text_contexts 2, 2, 2, 2, 2, 2, 2, 22, 17, 2, 2, 2, 2, 2, 2, 2
	x_text_contexts 2, 2, 2, 2, 33, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
ENDM

DEF NUM_TEXT_TREES EQU 35
MACRO text_tree_0
	x_text_codes
	x_text_codes
	x_text_codes
	x_text_codes $03
	x_text_codes $0c, $10, $23, $54, $88
	x_text_codes $0d, $38, $39, $43, $45, $4c, $62, $6f, $78, $80, $81, $82, $87, $8c, $8e, $8f, $92, $96, $a0, $a1, $a3, $a5, $ac, $af, $b2, $b6
	x_text_codes $04, $05, $08, $0f, $13, $18, $1c, $1e, $1f, $28, $50, $60, $66, $6c, $6e, $75, $77, $7a, $83, $84, $85, $86, $8b, $91, $93, $a4, $a6, $aa, $b4
	x_text_codes $02, $24, $29, $2c, $2f, $32, $41, $48, $4b, $52, $5e, $61, $65, $69, $7c, $89, $8a, $8d, $a2, $a9, $f2
	x_text_codes $0b, $33, $36, $3c, $4a, $4f, $5a, $64, $6d, $71, $7e, $7f, $94, $95, $98, $ab, $ad, $ae, $b3, $b5, $e7, $e8
	x_text_codes $11, $1b, $25, $56, $59, $67, $72, $a7, $a8, $b0, $b1, $f7, $f8, $f9, $fa
	x_text_codes $09, $3b, $51, $99, $b8, $d4, $e3, $e6, $f0
	x_text_codes $01, $07, $12, $15, $26, $27, $2e, $55, $57, $63, $90, $9a, $dd, $f4, $fb, $fc
	x_text_codes $44, $b9, $e9, $fe
ENDM
MACRO text_tree_1
	x_text_codes
	x_text_codes
	x_text_codes $84, $91, $93
	x_text_codes $5e, $82, $88, $8b, $8d, $92
	x_text_codes $2c, $80, $81, $a7
	x_text_codes $86, $8f, $ac, $ad, $e7, $e8
	x_text_codes $83, $8c, $af, $b1
ENDM
MACRO text_tree_2
	x_text_codes
	x_text_codes
	x_text_codes $7f
	x_text_codes $80, $84
	x_text_codes $00, $36, $4f, $51, $57, $88, $8e
	x_text_codes $55, $87, $8b, $91, $93, $94, $98, $a4, $a8, $b4, $e7, $e8
	x_text_codes $07, $0d, $12, $16, $3b, $3f, $46, $4d, $65, $67, $82, $86, $8a, $8c, $8f, $92, $9c, $a0, $ae, $e3, $e6, $f4
	x_text_codes $01, $02, $04, $09, $13, $18, $19, $1d, $25, $29, $34, $35, $3d, $40, $42, $48, $49, $83, $85, $8d, $ab, $b3, $d4, $f6
	x_text_codes $05, $06, $08, $0b, $0f, $11, $15, $17, $22, $27, $28, $2e, $32, $5e, $6a, $6b, $71, $81, $a2, $a7, $ac, $af, $b8, $f2
	x_text_codes $1c, $20, $2a, $30, $3a, $3c, $4a, $4b, $56, $58, $63, $76, $96, $b2, $b9, $e0, $f7, $fb, $fc
	x_text_codes $24, $39, $41, $4e, $50, $60, $6f, $70, $72, $74, $90, $95, $99, $9b, $a1, $ad, $b1, $b5, $f8, $f9, $fa, $ff
	x_text_codes $10, $33, $43, $61, $6c, $a3, $b6, $fd
ENDM
MACRO text_tree_3
	x_text_codes
	x_text_codes
	x_text_codes
	x_text_codes $4f, $b1
	x_text_codes $01, $14, $21, $55, $7f, $a2, $a3, $b2, $e7, $e8
	x_text_codes $07, $08, $0a, $11, $17, $19, $1a, $1b, $28, $51, $5f, $a0, $a4, $a5, $ac, $ad, $af, $b8, $e6, $f4
	x_text_codes $06, $0b, $12, $15, $1d, $1f, $20, $24, $2a, $35, $3c, $41, $7d, $a8, $ab, $b3, $b6, $b7, $d4, $f2
	x_text_codes $22, $26, $2c, $31, $3d, $6a, $6b, $6e, $a6, $ae, $b5, $e3
	x_text_codes $0f, $1e, $2f, $30, $37, $3f, $47, $4c, $68, $75, $7e, $a7, $aa, $d1, $d3
	x_text_codes $00, $03, $04, $05, $29, $34, $45, $4d, $4e, $5e, $60, $61, $67, $76, $a1
	x_text_codes $13, $33, $6d, $b0, $b9, $d6
ENDM
MACRO text_tree_4
	x_text_codes
	x_text_codes
	x_text_codes $2b, $b4
	x_text_codes $b6
	x_text_codes $1b, $1e, $2f, $3a, $4f, $ab, $ac, $ae, $af
	x_text_codes $05, $06, $0e, $14, $1f, $21, $2c, $a3, $aa, $ad, $e7
	x_text_codes $12, $1a, $1d, $2e, $49, $51, $55, $7f, $a0, $a2, $b1, $b2, $b3, $e8, $f4
	x_text_codes $01, $03, $07, $19, $30, $3d, $42, $64, $65, $68, $a1, $a6, $a7, $b8, $e6
	x_text_codes $08, $11, $13, $15, $16, $17, $18, $22, $26, $28, $29, $33, $35, $44, $47, $5e, $5f, $60, $6a, $71, $a4, $a5, $a8, $e3, $f2
	x_text_codes $0b, $20, $25, $31, $61, $72, $b5, $b9
	x_text_codes $38, $4e, $6b, $75
ENDM
MACRO text_tree_5
	x_text_codes
	x_text_codes
	x_text_codes $04
	x_text_codes $16, $4f, $d4
	x_text_codes $01, $0a, $29, $a0, $a8, $b3, $e7, $e8
	x_text_codes $09, $11, $19, $32, $4a, $55, $6d, $7f, $a4, $b2, $b4, $b8, $e6, $f4
	x_text_codes $05, $07, $15, $17, $25, $2a, $33, $3a, $46, $4b, $51, $63, $ae, $f2
	x_text_codes $00, $0b, $12, $1d, $20, $22, $24, $26, $27, $28, $2e, $30, $34, $35, $41, $5e, $75, $ab, $b6, $e3
	x_text_codes $0f, $2f, $3d, $47, $48, $67, $68, $6a, $6b, $7b, $a7, $d1
	x_text_codes $3c, $44, $4e, $61, $65, $70, $71, $ad
ENDM
MACRO text_tree_6
	x_text_codes
	x_text_codes
	x_text_codes
	x_text_codes $1b, $31, $a2
	x_text_codes $06, $08, $0a, $1a, $37, $4f, $5f, $64, $a1, $a3, $ac, $ad, $af, $b1, $b3
	x_text_codes $1e, $20, $33, $7c, $a6, $a7, $aa, $b2, $b6, $b8
	x_text_codes $0d, $14, $1c, $1d, $43, $55, $6d, $7e, $a0, $a5, $ab, $b4, $e7
	x_text_codes $05, $12, $18, $3d, $51, $65, $6a, $7a, $7f, $a8, $b9, $f4
	x_text_codes $15, $1f, $21, $3f, $44, $49, $4a, $5e, $60, $61, $71, $7d, $b5, $e3, $e8
	x_text_codes $01, $19, $30, $35, $47, $66, $6b, $75, $b7, $f2
ENDM
MACRO text_tree_7
	x_text_codes
	x_text_codes
	x_text_codes $3e
	x_text_codes $14, $4f, $a6, $d5
	x_text_codes $05, $55, $a2, $aa, $b2, $e7, $e8
	x_text_codes $01, $72, $7e, $7f, $a0, $a3, $a4, $a8, $ab, $b4, $b8, $f4
	x_text_codes $00, $02, $06, $07, $11, $17, $19, $20, $33, $51, $7c, $b3, $e3, $e6
	x_text_codes $0a, $10, $15, $16, $18, $1d, $1f, $22, $2a, $2e, $2f, $41, $5e, $6d, $a5, $a9, $ad, $f2
	x_text_codes $09, $0b, $0c, $12, $1b, $25, $2c, $30, $35, $49, $4e, $61, $75, $a1, $ae, $b5
	x_text_codes $1c, $26, $34, $3d, $66, $67, $69, $6c
ENDM
MACRO text_tree_8
	x_text_codes
	x_text_codes
	x_text_codes
	x_text_codes $0e, $79, $ad, $b3
	x_text_codes $03, $0a, $1a, $1b, $1e, $2f, $31, $64, $a2, $a3, $ab, $ac, $b1, $b2
	x_text_codes $06, $13, $14, $24, $29, $73, $7c, $a5, $af, $b9
	x_text_codes $08, $2e, $33, $5f, $61, $7d, $a1, $a4, $a6, $f4
	x_text_codes $02, $09, $1f, $21, $2a, $2c, $3e, $3f, $41, $4c, $5e, $6d, $ae, $b5, $e7
	x_text_codes $16, $67, $71, $75, $a8, $aa, $b8, $e3
	x_text_codes $0b, $0f, $4d, $b7
ENDM
MACRO text_tree_9
	x_text_codes
	x_text_codes
	x_text_codes $00
	x_text_codes $4f, $a4
	x_text_codes $20, $55, $63, $a3, $a8, $b1, $b2, $b8, $e8
	x_text_codes $01, $0a, $14, $2f, $a0, $a6, $aa, $ad, $b3, $b4, $e6, $e7
	x_text_codes $02, $06, $07, $11, $12, $17, $19, $1a, $1f, $24, $27, $51, $6a, $71, $7f, $a5, $ab, $ac, $e3, $f2, $f4
	x_text_codes $03, $05, $0b, $0c, $15, $1b, $1d, $22, $2a, $33, $35, $40, $46, $4a, $5e, $65, $6b, $6d, $7c, $a2, $af, $d4
	x_text_codes $08, $0f, $1c, $2c, $2e, $30, $3d, $41, $4b, $61, $79, $7e, $a1, $b5
	x_text_codes $0d, $1e, $4d, $75
ENDM
MACRO text_tree_10
	x_text_codes
	x_text_codes
	x_text_codes
	x_text_codes $06, $4f, $e8
	x_text_codes $00, $11, $40, $48, $55, $7f, $a0, $a4, $a8, $b2, $b3, $e7
	x_text_codes $01, $07, $16, $2a, $33, $51, $ad, $af, $b4, $e6, $f4
	x_text_codes $04, $05, $0a, $0d, $13, $25, $29, $32, $35, $3a, $42, $61, $67, $70, $7b, $a2, $a7, $aa, $b6, $f2
	x_text_codes $12, $15, $18, $19, $1c, $22, $2c, $30, $4c, $4e, $5e, $60, $63, $6a, $6c, $6e, $6f, $ac, $b8, $e3
	x_text_codes $09, $10, $1d, $20, $26, $2e, $3d, $41, $75, $a3, $ab
	x_text_codes $27, $43, $44, $57, $64, $66, $76, $a1, $a6, $b0
ENDM
MACRO text_tree_11
	x_text_codes
	x_text_codes $00
	x_text_codes $0b
	x_text_codes $09, $18, $a4
	x_text_codes $05, $06, $0f, $7f, $b3, $e7, $f4
	x_text_codes $4f, $e6, $e8
	x_text_codes $02, $07, $08, $11, $17, $19, $3b, $4a, $55, $ae, $b4, $b8, $e3, $f2
	x_text_codes $01, $20, $24, $27, $2e, $3a, $5e, $67, $a8
	x_text_codes $22, $28, $33, $35, $3c, $46, $47, $51, $6a, $a0, $a7, $ab
	x_text_codes $13, $1d, $61, $ac
ENDM
MACRO text_tree_12
	x_text_codes
	x_text_codes
	x_text_codes
	x_text_codes $14, $20, $4f, $a0, $a3, $b8
	x_text_codes $3f, $60, $ab, $e8
	x_text_codes $17, $19, $24, $3c, $55, $7f, $a4, $a5, $a8, $aa, $af, $b2, $b4, $e7, $f4
	x_text_codes $01, $05, $07, $08, $0a, $0b, $0f, $12, $15, $1b, $1d, $22, $29, $2a, $2e, $43, $51, $5e, $68, $6e, $70, $b3, $e3, $e6
	x_text_codes $03, $06, $11, $13, $28, $2c, $30, $35, $3b, $3d, $46, $47, $4d, $6a, $77, $ac, $f2
	x_text_codes $18, $27, $49, $4c, $72, $ae
ENDM
MACRO text_tree_13
	x_text_codes
	x_text_codes
	x_text_codes $ab
	x_text_codes $06, $21, $79, $af
	x_text_codes $37, $4f, $ac, $ad, $b3, $d3, $e8
	x_text_codes $31, $55, $67, $6d, $a2, $a3, $a7, $a8, $b1, $b2, $d1, $d6, $e6, $e7
	x_text_codes $01, $07, $1a, $1c, $2e, $3e, $51, $5e, $5f, $a1, $a4, $a5, $a6, $d0, $f4
	x_text_codes $0a, $0e, $12, $15, $19, $20, $28, $2f, $30, $41, $44, $47, $b8, $f2
	x_text_codes $00, $11, $18, $35, $3f, $68, $7c, $7e
ENDM
MACRO text_tree_14
	x_text_codes
	x_text_codes $02
	x_text_codes $4f
	x_text_codes $55, $e7, $e8, $f4
	x_text_codes $05, $af, $b2
	x_text_codes $01, $03, $0a, $27, $51, $5e, $a0, $a4, $d3, $e6, $f2
	x_text_codes $11, $2e, $38, $43, $4d, $6b, $b4, $b6, $d4, $e3
	x_text_codes $1f, $22, $29, $2a, $34, $61, $ac
	x_text_codes $1d, $6d
ENDM
MACRO text_tree_15
	x_text_codes
	x_text_codes
	x_text_codes $4f
	x_text_codes $13, $a8, $e7, $e8
	x_text_codes $01, $07, $0a, $16, $55, $70, $ae, $b2
	x_text_codes $09, $18, $20, $28, $3b, $51, $a0, $a3, $ad, $b4, $b8, $e6, $f2, $f4
	x_text_codes $05, $08, $0f, $11, $19, $1d, $22, $46, $4b, $5e
	x_text_codes $17, $25, $26, $29, $2a, $34, $35, $4a, $71, $7c, $7e, $ab, $ac, $af, $d4, $e3
	x_text_codes $0b, $15, $1b, $3a, $4c, $a9, $b5, $d6
ENDM
MACRO text_tree_16
	x_text_codes
	x_text_codes
	x_text_codes $4f
	x_text_codes $4d, $63, $a8, $e7, $e8
	x_text_codes $08, $09, $46, $4b, $55, $72, $a0, $b4, $e6, $f4
	x_text_codes $01, $07, $4a, $51, $5e, $a6, $ad, $b2, $f2
	x_text_codes $03, $05, $0a, $18, $29, $ab, $b8, $e3
	x_text_codes $0b, $0f, $11, $16, $17, $20, $28, $60, $71, $b1, $d4
	x_text_codes $12, $66
ENDM
MACRO text_tree_17
	x_text_codes $51
	x_text_codes $57
	x_text_codes $7f
	x_text_codes
	x_text_codes $34, $4f
	x_text_codes $58
	x_text_codes $55, $8e, $92
	x_text_codes $36, $5e, $80, $84, $de
	x_text_codes $54, $93
ENDM
MACRO text_tree_18
	x_text_codes
	x_text_codes
	x_text_codes $00
	x_text_codes $20, $25, $a0, $a4, $ae, $b8
	x_text_codes $05, $0f, $38, $65, $7f, $af, $e8
	x_text_codes $0b, $18, $4f, $a8, $ac, $b2, $b4, $f2
	x_text_codes $01, $07, $11, $19, $4d, $55, $70, $a1, $e6, $e7, $f4
	x_text_codes $0a, $13, $1c, $1e, $22, $28, $34, $35, $3c, $41, $42, $4e, $5e, $e3
	x_text_codes $12, $1d, $26, $2a, $51, $63, $72, $d4
ENDM
MACRO text_tree_19
	x_text_codes
	x_text_codes
	x_text_codes $b3, $d2
	x_text_codes $06, $8b, $8d, $d1
	x_text_codes $4f, $73, $82, $8a, $8e, $91, $92, $93, $d6
	x_text_codes $2d, $5e, $80, $83, $86, $d0
	x_text_codes $0a, $12, $15, $51, $55, $74, $84, $8f, $95, $b2
	x_text_codes $19, $1a, $30, $3d, $47, $8c, $ad, $e8, $f4
	x_text_codes $26, $36, $85, $99, $e7, $f2
ENDM
MACRO text_tree_20
	x_text_codes
	x_text_codes
	x_text_codes
	x_text_codes $04, $09, $25, $7f, $a4
	x_text_codes $07, $0d, $13, $1a, $32, $3c, $48, $4f, $ad, $e7, $e8, $f4
	x_text_codes $00, $02, $05, $19, $27, $40, $5e, $67, $f2
	x_text_codes $01, $11, $15, $16, $17, $2e, $47, $4a, $55, $63, $70, $a7, $ae, $b2, $b6, $e6
	x_text_codes $0a, $12, $26, $28, $2a, $34, $35, $51, $71, $a8, $d4, $e3
ENDM
MACRO text_tree_21
	x_text_codes
	x_text_codes $aa
	x_text_codes $a4
	x_text_codes $a8, $b3
	x_text_codes $00, $08, $0d, $42, $61
	x_text_codes $06, $0f, $13, $29, $2e, $32, $49, $5e, $60, $64, $7f, $a2, $ab
	x_text_codes $09, $0b, $1c, $2a, $3a, $41, $4a, $4b, $65, $71, $ae, $b1, $b4, $b8
	x_text_codes $04, $24, $28, $67, $6c, $75, $e3, $e8
ENDM
MACRO text_tree_22
	x_text_codes $57
	x_text_codes $51
	x_text_codes $7f
	x_text_codes $4f
	x_text_codes $58
	x_text_codes $34
	x_text_codes $55
	x_text_codes $50, $5e
ENDM
MACRO text_tree_23
	x_text_codes
	x_text_codes $25
	x_text_codes
	x_text_codes $4a, $4f, $7f, $a8, $b4
	x_text_codes $05, $a4, $a5
	x_text_codes $01, $09, $18, $19, $33, $40, $55, $63, $71, $a0, $b3
	x_text_codes $06, $07, $08, $27, $28, $29, $3c, $51, $5e, $60, $65, $67, $73, $76, $ab, $e7, $e8
	x_text_codes $0b, $17, $1c, $35, $6a, $75, $f2
	x_text_codes $24, $26, $3a, $49, $4b, $4e
ENDM
MACRO text_tree_24
	x_text_codes
	x_text_codes $8d
	x_text_codes $74
	x_text_codes $91, $96, $a7
	x_text_codes $7f, $80, $83, $85, $8a, $8b, $8e, $94
	x_text_codes $5e, $82, $87, $8c, $92
	x_text_codes $2f, $3a, $4f, $8f, $93, $95, $97, $ae, $d4, $e8
	x_text_codes $36, $86, $88, $ad, $e7, $f4
	x_text_codes $07, $1a, $21, $e6
ENDM
MACRO text_tree_25
	x_text_codes
	x_text_codes
	x_text_codes $84, $8e
	x_text_codes $7f, $80, $87, $88, $91, $98, $e8
	x_text_codes $5e, $93, $a0
	x_text_codes $4f, $8b, $8c, $94, $9c, $ae, $b1, $e7
	x_text_codes $16, $46, $4b, $82, $8d, $a8, $b4, $b6, $d4, $e6
	x_text_codes $27, $55, $8a, $92
ENDM
MACRO text_tree_26
	x_text_codes
	x_text_codes
	x_text_codes $83, $8d, $91
	x_text_codes $88, $8b, $93
	x_text_codes $7f, $82, $86, $8a, $8c, $92
	x_text_codes $08, $31, $5e, $81, $85, $8f, $9c, $a7
	x_text_codes $37, $74, $87, $95, $98, $ad, $b1, $b6
	x_text_codes $0a, $1a, $1d, $3d, $4f, $90, $94, $96, $97, $ab, $e7, $e8
	x_text_codes $06, $12, $15, $30, $6a, $99, $a8, $ac
ENDM
MACRO text_tree_27
	x_text_codes
	x_text_codes
	x_text_codes $0b, $a0
	x_text_codes $02, $29, $49, $a4, $a8, $b4
	x_text_codes $00, $20, $5e, $ae, $b8
	x_text_codes $08, $1c, $3a, $46, $4a, $4b, $4d, $71, $72, $ab
	x_text_codes $25, $28, $40, $60, $65, $67
	x_text_codes $05, $13, $3b, $a1
ENDM
MACRO text_tree_28
	x_text_codes
	x_text_codes
	x_text_codes $7f, $80, $91
	x_text_codes $8b, $8d, $93
	x_text_codes $4f, $82, $83, $92, $97, $e8
	x_text_codes $1b, $57, $84, $85, $86, $98, $9c, $e7
	x_text_codes $51, $5e, $81, $8c, $8f, $95, $96, $e6, $f4
	x_text_codes $11, $23, $2f, $55, $74, $88, $8e, $94, $a0, $ad, $b7, $d4, $f2
	x_text_codes $07, $8a
ENDM
MACRO text_tree_29
	x_text_codes
	x_text_codes
	x_text_codes
	x_text_codes $a4, $ae, $af
	x_text_codes $08, $09, $24, $27, $28, $29, $3b, $3c, $48, $4a, $71, $7f, $a8, $ab, $b2
	x_text_codes $01, $05, $07, $11, $2a, $4f, $a0, $b4, $e7, $e8
	x_text_codes $00, $0a, $0b, $19, $22, $25, $46, $49, $4b, $55, $5e, $63, $72, $a7, $b3, $b8, $f4
	x_text_codes $06, $0f, $17, $1d, $20, $2e, $35, $60, $61, $70, $75, $e6, $f2
	x_text_codes $13, $6a
ENDM
MACRO text_tree_30
	x_text_codes
	x_text_codes
	x_text_codes $84, $e8
	x_text_codes $4f, $80, $93
	x_text_codes $51, $55, $83, $86, $88, $8d, $8e, $92, $ae, $e6, $e7, $f4
	x_text_codes $16, $3b, $5e, $72, $82, $91, $98, $d4
	x_text_codes $57, $8a, $94, $96, $9c, $a4, $f2
	x_text_codes $a8, $e0
ENDM
MACRO text_tree_31
	x_text_codes
	x_text_codes
	x_text_codes $05, $66, $7f
	x_text_codes $4f, $a8, $e7, $e8
	x_text_codes $07, $0a, $17, $5e, $b2, $f4
	x_text_codes $01, $11, $22, $35, $55, $b8, $e3, $e6
	x_text_codes $15, $2f, $a0, $f2
	x_text_codes $12, $19, $20, $29, $47, $51, $70, $ad
ENDM
MACRO text_tree_32
	x_text_codes
	x_text_codes
	x_text_codes $20, $7f, $80, $84
	x_text_codes $88
	x_text_codes $4f, $55, $5e, $70, $8f, $a0, $ae, $e8
	x_text_codes $92, $93, $94, $9c, $a4, $d4
	x_text_codes $0f, $11, $3c, $51, $81, $8c, $91, $98, $b4, $b8, $e7, $f4
ENDM
MACRO text_tree_33
	x_text_codes
	x_text_codes $7f
	x_text_codes $4f
	x_text_codes $01, $07, $11, $17, $1d, $34
	x_text_codes $12, $15, $26, $51, $55
	x_text_codes $19, $47, $68
	x_text_codes $22, $3d, $44, $6a
	x_text_codes $30, $35, $5e, $6b
ENDM
MACRO text_tree_34
	x_text_codes
	x_text_codes
	x_text_codes $80, $8e
	x_text_codes $7f, $84, $88, $98, $e8
	x_text_codes $83, $92, $93, $94
	x_text_codes $11, $4f, $5e, $85, $8a, $8b, $8c, $8d, $91, $9c, $a4, $e7, $f4
	x_text_codes $27, $51, $82, $86, $8f, $a8, $e6
	x_text_codes $07, $0b, $15, $23, $2e, $55, $57, $74, $81, $95, $d4, $e0, $e3, $f2
ENDM
