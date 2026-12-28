; Checks on the length of a table, made while building. They add no bytes.
;
; Many tables have one entry per Pokémon, move, item and so on, in the same
; order. With one entry missing, everything after it belongs to the wrong one.

MACRO table_width
;\1: size of an entry, in bytes
; Put this right after the table's label.
	DEF CURRENT_TABLE_WIDTH = \1
	REDEF CURRENT_TABLE_START EQUS "{.}"
	assert @ == {CURRENT_TABLE_START}, "table_width must come right after a label"
ENDM

MACRO assert_table_length
;\1: how many entries the table must have
	DEF _expected = \1
	assert _expected * CURRENT_TABLE_WIDTH == @ - {CURRENT_TABLE_START}, \
		"{CURRENT_TABLE_START} must have {d:_expected} entries of {d:CURRENT_TABLE_WIDTH} bytes"
ENDM

MACRO list_start
; For lists of strings, which differ in length: write their entries with li.
; Put this right after the list's label.
	DEF CURRENT_LIST_LENGTH = 0
	REDEF CURRENT_LIST_START EQUS "{.}"
ENDM

MACRO li
	assert !STRCMP(STRSLICE(\1, -1), "@"), "A name must end with @"
	db \1
	DEF CURRENT_LIST_LENGTH += 1
ENDM

MACRO assert_list_length
;\1: how many entries the list must have
	DEF _expected = \1
	assert _expected == CURRENT_LIST_LENGTH, \
		"{CURRENT_LIST_START} must have {d:_expected} entries, but it has {d:CURRENT_LIST_LENGTH}"
ENDM
