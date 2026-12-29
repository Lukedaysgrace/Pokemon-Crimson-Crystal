; The blocks to replace, in the order of data/tilesets/viridian_pond_*.bin
DEF VIRIDIAN_POND_BLOCK_43 EQU 0
DEF VIRIDIAN_POND_BLOCK_1d EQU 1
DEF VIRIDIAN_POND_BLOCK_1e EQU 2
DEF VIRIDIAN_POND_BLOCK_1f EQU 3
DEF VIRIDIAN_POND_BLOCK_2d EQU 4
DEF VIRIDIAN_POND_BLOCK_2e EQU 5
DEF VIRIDIAN_POND_BLOCK_62 EQU 6
DEF VIRIDIAN_POND_BLOCK_63 EQU 7
DEF VIRIDIAN_POND_BLOCK_76 EQU 8

ViridianPondBlocks:
; map block x, y, block
	viridian_pond_block  5,  9, $1d
	viridian_pond_block  6,  9, $1e
	viridian_pond_block  7,  9, $1e
	viridian_pond_block  8,  9, $1e
	viridian_pond_block  9,  9, $1f
	viridian_pond_block  5, 10, $2d
	viridian_pond_block  6, 10, $2e
	viridian_pond_block  8, 10, $62
	viridian_pond_block  9, 10, $63
	viridian_pond_block  6, 11, $2d
	viridian_pond_block  7, 11, $76
	viridian_pond_block  8, 11, $63
	dw 0 ; end
