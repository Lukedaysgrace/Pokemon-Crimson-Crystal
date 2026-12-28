; Value macros

DEF percent EQUS "* $ff / 100"

; Constant data (db, dw, dl) macros

MACRO dwb
	dw \1
	db \2
ENDM

MACRO dbw
	db \1
	dw \2
ENDM

MACRO dbbw
	db \1, \2
	dw \3
ENDM

MACRO dbbbw
	db \1, \2, \3
	dw \4
ENDM

MACRO dbww
	db \1
	dw \2, \3
ENDM

MACRO dbwww
	db \1
	dw \2, \3, \4
ENDM

MACRO dbwbb
	db \1
	dw \2
	db \3, \4
ENDM

MACRO dbwbw
	db \1
	dw \2
	db \3
	dw \4
ENDM

MACRO dn ; nybbles
rept _NARG / 2
	db ((\1) << 4) | (\2)
	shift
	shift
endr
ENDM

MACRO dc ; "crumbs"
rept _NARG / 4
	db ((\1) << 6) | ((\2) << 4) | ((\3) << 2) | (\4)
	shift
	shift
	shift
	shift
endr
ENDM

MACRO dx
DEF x = 8 * ((\1) - 1)
rept \1
	db ((\2) >> x) & $ff
DEF x = x + -8
endr
ENDM

MACRO dt ; three-byte (big-endian)
	dx 3, \1
ENDM

MACRO dd ; four-byte (big-endian)
	dx 4, \1
ENDM

MACRO bigdw ; big-endian word
	dx 2, \1 ; db HIGH(\1), LOW(\1)
ENDM

MACRO dba ; dbw bank, address
rept _NARG
	dbw BANK(\1), \1
	shift
endr
ENDM

MACRO dab ; dwb address, bank
rept _NARG
	dwb \1, BANK(\1)
	shift
endr
ENDM

MACRO dbpixel
if _NARG >= 4
; x tile, x pxl, y tile, y pxl
	db \1 * 8 + \3, \2 * 8 + \4
else
; x, y
	db \1 * 8, \2 * 8
endc
ENDM

MACRO dsprite
; y tile, y pxl, x tile, x pxl, vtile offset, attributes
	db (\1 * 8) % $100 + \2, (\3 * 8) % $100 + \4, \5, \6
ENDM

MACRO dbsprite
; x tile, y tile, x pixel, y pixel, vtile offset, attributes
; (like dsprite, with x and y swapped)
	db (\2 * 8) % $100 + \4, (\1 * 8) % $100 + \3, \5, \6
ENDM

MACRO menu_coords
; x1, y1, x2, y2
	db \2, \1 ; start coords
	db \4, \3 ; end coords
ENDM

MACRO bcd
rept _NARG
	dn ((\1) % 100) / 10, (\1) % 10
	shift
endr
ENDM

MACRO sine_table
; \1 samples of sin(x) from x=0 to x<0.5 (half a circle)
DEF x = 0
rept \1
	dw (sin(x) + (sin(x) & $ff)) >> 8 ; round up
DEF x = x + 0.5 / (\1) ; a circle is 1.0
endr
ENDM
