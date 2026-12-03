; Cerulean Gym water: one LEAGUE_ANIM_TILE per animated tile.
; Hand-edited: ladder rails removed from the jet swirl tiles $05/$0a/$0b/$0e;
; the rails are now static tiles $31-$34 in cerulean_gym.png.
; Hand-edited: jet tiles $05/$06/$0b/$0c (left) and $09/$0a/$0d/$0e (right)
; redrawn as wave rings pushing out from the wall over calm water
; (8-frame loop, right jet mirrored).

CeruleanGymWater01:
	db LEAGUE_ANIM_TILE
	dw vTiles2 tile $01
	db 7, 4
	dw CeruleanGymWater01Frames, CeruleanGymWaterSeq
CeruleanGymWater01Frames:
	db $00, $ff, $60, $9f, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $03, $fc
	db $00, $ff, $28, $c7, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
	db $00, $ff, $48, $87, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $01, $fe
	db $00, $ff, $24, $c3, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $03, $fc
	db $00, $ff, $28, $c7, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $05, $f8
	db $00, $ff, $30, $cf, $00, $ff, $00, $ff, $01, $fe, $00, $ff, $00, $ff, $12, $e1
	db $00, $ff, $20, $df, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $09, $f0
	db $00, $ff, $40, $bf, $00, $ff, $00, $ff, $01, $fe, $00, $ff, $00, $ff, $02, $fc

CeruleanGymWater02:
	db LEAGUE_ANIM_TILE
	dw vTiles2 tile $02
	db 7, 4
	dw CeruleanGymWater02Frames, CeruleanGymWaterSeq
CeruleanGymWater02Frames:
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $90, $0f, $00, $ff, $00, $ff, $00, $ff
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $28, $c7, $00, $ff, $00, $ff, $80, $7f
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $60, $9f, $00, $ff, $00, $ff, $00, $ff
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $40, $bf, $00, $ff, $00, $ff, $00, $ff
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $40, $bf, $00, $ff, $00, $ff, $00, $ff
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $80, $7f, $00, $ff, $00, $ff, $00, $ff
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $a0, $1f, $00, $ff, $00, $ff, $00, $ff
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $20, $1f, $00, $ff, $00, $ff, $80, $7f

CeruleanGymWater03:
	db LEAGUE_ANIM_TILE
	dw vTiles2 tile $03
	db 7, 4
	dw CeruleanGymWater03Frames, CeruleanGymWaterSeq
CeruleanGymWater03Frames:
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $08, $f7, $00, $ff, $00, $ff
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $08, $f7, $00, $ff, $00, $ff
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $30, $cf, $00, $ff, $00, $ff
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $50, $8f, $00, $ff, $00, $ff
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $48, $87, $00, $ff, $00, $ff
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $24, $c3, $00, $ff, $00, $ff
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $14, $e3, $00, $ff, $00, $ff
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $0c, $f3, $00, $ff, $00, $ff

CeruleanGymWater04:
	db LEAGUE_ANIM_TILE
	dw vTiles2 tile $04
	db 7, 4
	dw CeruleanGymWater04Frames, CeruleanGymWaterSeq
CeruleanGymWater04Frames:
	db $00, $ff, $00, $ff, $0a, $f1, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $90, $0f
	db $00, $ff, $00, $ff, $24, $c3, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $90, $0f
	db $00, $ff, $00, $ff, $12, $e1, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $28, $c7
	db $00, $ff, $00, $ff, $0a, $f1, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $18, $e7
	db $00, $ff, $00, $ff, $06, $f9, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $10, $ef
	db $00, $ff, $00, $ff, $01, $fe, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $20, $df
	db $00, $ff, $00, $ff, $02, $fd, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $60, $9f
	db $00, $ff, $00, $ff, $0c, $f3, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $a0, $1f

CeruleanGymWater05:
	db LEAGUE_ANIM_TILE
	dw vTiles2 tile $05
	db 7, 4
	dw CeruleanGymWater05Frames, CeruleanGymWaterSeq
CeruleanGymWater05Frames:
	db $06, $f9, $00, $fd, $02, $fc, $02, $fc, $01, $fe, $41, $fe, $41, $3e, $81, $2e
	db $00, $fe, $02, $fc, $01, $fe, $01, $fe, $00, $ff, $a0, $3f, $a0, $3f, $60, $3b
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $e0, $3f, $50, $9f, $50, $1f, $90, $1e
	db $00, $ff, $00, $ff, $00, $ff, $50, $bf, $18, $df, $28, $cf, $a8, $0f, $68, $0f
	db $00, $ff, $00, $ff, $20, $df, $38, $cf, $04, $e7, $14, $e7, $54, $27, $94, $27
	db $00, $ff, $00, $ff, $14, $ef, $04, $f7, $1a, $e3, $0a, $f3, $8a, $33, $4a, $33
	db $00, $ff, $18, $e7, $0a, $f3, $0a, $f3, $05, $f9, $05, $f9, $45, $39, $85, $39
	db $08, $f7, $06, $fb, $05, $f9, $05, $f9, $02, $fc, $02, $fc, $82, $3c, $42, $3c

CeruleanGymWater06:
	db LEAGUE_ANIM_TILE
	dw vTiles2 tile $06
	db 7, 4
	dw CeruleanGymWater06Frames, CeruleanGymWaterSeq
CeruleanGymWater06Frames:
	db $00, $ff, $00, $ff, $00, $ff, $00, $7f, $00, $7f, $00, $7f, $00, $7f, $00, $7f
	db $00, $ff, $00, $7f, $00, $7f, $80, $3f, $80, $3f, $80, $3f, $80, $3f, $80, $3f
	db $80, $7f, $40, $bf, $40, $bf, $20, $df, $20, $df, $20, $df, $20, $df, $20, $df
	db $40, $bf, $20, $df, $20, $df, $10, $ef, $10, $ef, $10, $ef, $10, $ef, $50, $af
	db $20, $df, $10, $ef, $10, $ef, $08, $f7, $08, $f7, $08, $f7, $08, $f7, $18, $e7
	db $18, $e7, $08, $f7, $0c, $f3, $04, $fb, $04, $fb, $04, $fb, $04, $fb, $04, $fb
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
	db $00, $ff, $00, $ff, $00, $ff, $80, $ff, $80, $ff, $80, $ff, $80, $ff, $80, $ff

CeruleanGymWater07:
	db LEAGUE_ANIM_TILE
	dw vTiles2 tile $07
	db 7, 4
	dw CeruleanGymWater07Frames, CeruleanGymWaterSeq
CeruleanGymWater07Frames:
	db $ff, $00, $ff, $00, $fe, $fe, $fe, $fe, $fe, $fe, $57, $fc, $89, $ff, $03, $fd
	db $ff, $00, $ff, $00, $fe, $fe, $fe, $fe, $fe, $fe, $57, $fc, $89, $ff, $01, $ff
	db $ff, $00, $ff, $00, $fe, $fe, $fe, $fe, $fe, $fe, $57, $fc, $89, $ff, $01, $ff
	db $ff, $00, $ff, $00, $fe, $fe, $fe, $fe, $fe, $fe, $57, $fc, $89, $ff, $03, $fd
	db $ff, $00, $ff, $00, $fe, $fe, $fe, $fe, $fe, $fe, $57, $fc, $89, $ff, $05, $f9
	db $ff, $00, $ff, $00, $fe, $fe, $fe, $fe, $fe, $fe, $57, $fc, $89, $ff, $13, $e1
	db $ff, $00, $ff, $00, $fe, $fe, $fe, $fe, $fe, $fe, $57, $fc, $89, $ff, $09, $f1
	db $ff, $00, $ff, $00, $fe, $fe, $fe, $fe, $fe, $fe, $57, $fc, $89, $ff, $03, $fd

CeruleanGymWater08:
	db LEAGUE_ANIM_TILE
	dw vTiles2 tile $08
	db 7, 4
	dw CeruleanGymWater08Frames, CeruleanGymWaterSeq
CeruleanGymWater08Frames:
	db $ff, $00, $ff, $00, $ff, $7f, $ff, $7f, $ff, $7f, $d5, $3f, $88, $ff, $00, $ff
	db $ff, $00, $ff, $00, $ff, $7f, $ff, $7f, $ff, $7f, $d5, $3f, $88, $ff, $80, $7f
	db $ff, $00, $ff, $00, $ff, $7f, $ff, $7f, $ff, $7f, $d5, $3f, $88, $ff, $00, $ff
	db $ff, $00, $ff, $00, $ff, $7f, $ff, $7f, $ff, $7f, $d5, $3f, $88, $ff, $00, $ff
	db $ff, $00, $ff, $00, $ff, $7f, $ff, $7f, $ff, $7f, $d5, $3f, $88, $ff, $00, $ff
	db $ff, $00, $ff, $00, $ff, $7f, $ff, $7f, $ff, $7f, $d5, $3f, $88, $ff, $00, $ff
	db $ff, $00, $ff, $00, $ff, $7f, $ff, $7f, $ff, $7f, $d5, $3f, $88, $ff, $00, $ff
	db $ff, $00, $ff, $00, $ff, $7f, $ff, $7f, $ff, $7f, $d5, $3f, $88, $ff, $80, $7f

CeruleanGymWater09:
	db LEAGUE_ANIM_TILE
	dw vTiles2 tile $09
	db 7, 4
	dw CeruleanGymWater09Frames, CeruleanGymWaterSeq
CeruleanGymWater09Frames:
	db $00, $ff, $00, $ff, $00, $ff, $00, $fe, $00, $fe, $00, $fe, $00, $fe, $00, $fe
	db $00, $ff, $00, $fe, $00, $fe, $01, $fc, $01, $fc, $01, $fc, $01, $fc, $01, $fc
	db $01, $fe, $02, $fd, $02, $fd, $04, $fb, $04, $fb, $04, $fb, $04, $fb, $04, $fb
	db $02, $fd, $04, $fb, $04, $fb, $08, $f7, $08, $f7, $08, $f7, $08, $f7, $0a, $f5
	db $04, $fb, $08, $f7, $08, $f7, $10, $ef, $10, $ef, $10, $ef, $10, $ef, $18, $e7
	db $18, $e7, $10, $ef, $30, $cf, $20, $df, $20, $df, $20, $df, $20, $df, $20, $df
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
	db $00, $ff, $00, $ff, $00, $ff, $01, $ff, $01, $ff, $01, $ff, $01, $ff, $01, $ff

CeruleanGymWater0A:
	db LEAGUE_ANIM_TILE
	dw vTiles2 tile $0a
	db 7, 4
	dw CeruleanGymWater0AFrames, CeruleanGymWaterSeq
CeruleanGymWater0AFrames:
	db $60, $9f, $00, $bf, $40, $3f, $40, $3f, $80, $7f, $82, $7f, $82, $7c, $81, $74
	db $00, $7f, $40, $3f, $80, $7f, $80, $7f, $00, $ff, $05, $fc, $05, $fc, $06, $dc
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $07, $fc, $0a, $f9, $0a, $f8, $09, $78
	db $00, $ff, $00, $ff, $00, $ff, $0a, $fd, $18, $fb, $14, $f3, $15, $f0, $16, $f0
	db $00, $ff, $00, $ff, $04, $fb, $1c, $f3, $20, $e7, $28, $e7, $2a, $e4, $29, $e4
	db $00, $ff, $00, $ff, $28, $f7, $20, $ef, $58, $c7, $50, $cf, $51, $cc, $52, $cc
	db $00, $ff, $18, $e7, $50, $cf, $50, $cf, $a0, $9f, $a0, $9f, $a2, $9c, $a1, $9c
	db $10, $ef, $60, $df, $a0, $9f, $a0, $9f, $40, $3f, $40, $3f, $41, $3c, $42, $3c

CeruleanGymWater0B:
	db LEAGUE_ANIM_TILE
	dw vTiles2 tile $0b
	db 7, 4
	dw CeruleanGymWater0BFrames, CeruleanGymWaterSeq
CeruleanGymWater0BFrames:
	db $81, $3e, $41, $3e, $41, $fe, $01, $fe, $02, $fc, $02, $fc, $00, $fd, $06, $f9
	db $60, $3f, $a0, $3f, $a0, $3f, $00, $ff, $01, $fe, $01, $fe, $02, $fc, $00, $fe
	db $90, $1f, $50, $1f, $50, $9f, $e0, $3f, $00, $ff, $00, $ff, $00, $ff, $00, $ff
	db $68, $0f, $a8, $0f, $28, $cf, $18, $df, $50, $bf, $00, $ff, $00, $ff, $00, $ff
	db $94, $27, $54, $27, $14, $e7, $04, $e7, $38, $cf, $20, $df, $00, $ff, $00, $ff
	db $4a, $33, $8a, $33, $0a, $f3, $1a, $e3, $04, $f7, $14, $ef, $00, $ff, $00, $ff
	db $85, $39, $45, $39, $05, $f9, $05, $f9, $0a, $f3, $0a, $f3, $18, $e7, $00, $ff
	db $42, $3c, $82, $3c, $02, $fc, $02, $fc, $05, $f9, $05, $f9, $06, $fb, $08, $f7

CeruleanGymWater0C:
	db LEAGUE_ANIM_TILE
	dw vTiles2 tile $0c
	db 7, 4
	dw CeruleanGymWater0CFrames, CeruleanGymWaterSeq
CeruleanGymWater0CFrames:
	db $10, $6f, $00, $7f, $00, $7f, $00, $7f, $00, $7f, $00, $ff, $00, $ff, $00, $ff
	db $84, $3b, $80, $3f, $80, $3f, $80, $3f, $80, $3f, $00, $7f, $00, $7f, $00, $ff
	db $20, $df, $20, $df, $20, $df, $20, $df, $20, $df, $40, $bf, $40, $bf, $80, $7f
	db $10, $ef, $10, $ef, $10, $ef, $10, $ef, $10, $ef, $20, $df, $20, $df, $40, $bf
	db $08, $f7, $08, $f7, $08, $f7, $08, $f7, $08, $f7, $10, $ef, $10, $ef, $20, $df
	db $04, $fb, $04, $fb, $04, $fb, $04, $fb, $04, $fb, $0c, $f3, $08, $f7, $18, $e7
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
	db $c0, $bf, $80, $ff, $80, $ff, $80, $ff, $80, $ff, $00, $ff, $00, $ff, $00, $ff

CeruleanGymWater0D:
	db LEAGUE_ANIM_TILE
	dw vTiles2 tile $0d
	db 7, 4
	dw CeruleanGymWater0DFrames, CeruleanGymWaterSeq
CeruleanGymWater0DFrames:
	db $08, $f6, $00, $fe, $00, $fe, $00, $fe, $00, $fe, $00, $ff, $00, $ff, $00, $ff
	db $21, $dc, $01, $fc, $01, $fc, $01, $fc, $01, $fc, $00, $fe, $00, $fe, $00, $ff
	db $04, $fb, $04, $fb, $04, $fb, $04, $fb, $04, $fb, $02, $fd, $02, $fd, $01, $fe
	db $08, $f7, $08, $f7, $08, $f7, $08, $f7, $08, $f7, $04, $fb, $04, $fb, $02, $fd
	db $10, $ef, $10, $ef, $10, $ef, $10, $ef, $10, $ef, $08, $f7, $08, $f7, $04, $fb
	db $20, $df, $20, $df, $20, $df, $20, $df, $20, $df, $30, $cf, $10, $ef, $18, $e7
	db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
	db $03, $fd, $01, $ff, $01, $ff, $01, $ff, $01, $ff, $00, $ff, $00, $ff, $00, $ff

CeruleanGymWater0E:
	db LEAGUE_ANIM_TILE
	dw vTiles2 tile $0e
	db 7, 4
	dw CeruleanGymWater0EFrames, CeruleanGymWaterSeq
CeruleanGymWater0EFrames:
	db $81, $7c, $82, $7c, $82, $7f, $80, $7f, $40, $3f, $40, $3f, $00, $bf, $60, $9f
	db $06, $fc, $05, $fc, $05, $fc, $00, $ff, $80, $7f, $80, $7f, $40, $3f, $00, $7f
	db $09, $f8, $0a, $f8, $0a, $f9, $07, $fc, $00, $ff, $00, $ff, $00, $ff, $00, $ff
	db $16, $f0, $15, $f0, $14, $f3, $18, $fb, $0a, $fd, $00, $ff, $00, $ff, $00, $ff
	db $29, $e4, $2a, $e4, $28, $e7, $20, $e7, $1c, $f3, $04, $fb, $00, $ff, $00, $ff
	db $52, $cc, $51, $cc, $50, $cf, $58, $c7, $20, $ef, $28, $f7, $00, $ff, $00, $ff
	db $a1, $9c, $a2, $9c, $a0, $9f, $a0, $9f, $50, $cf, $50, $cf, $18, $e7, $00, $ff
	db $42, $3c, $41, $3c, $40, $3f, $40, $3f, $a0, $9f, $a0, $9f, $60, $df, $10, $ef

CeruleanGymWaterSeq:
	db 0, 1, 2, 3, 4, 5, 6, 7
