; Text between `text` (or `text_start`) and the "@", `done` or `prompt` that ends
; it is stored compressed when that is smaller. See docs/text-compression.md.
; Anything else, such as a `line` after a plain `db`, is stored as it is.
DEF _in_text = 0
DEF _keep_text_raw = 0

MACRO text ; Start writing text.
	text_start
	_text_bytes \#
ENDM

MACRO raw_text
; Like `text`, but never compressed. For text that code reads by itself, like
; the radio's, and not only through PrintText or PlaceString.
	DEF _keep_text_raw = 1
	text \#
ENDM

MACRO raw_text_start ; the same for `text_start`
	DEF _keep_text_raw = 1
	text_start
ENDM

MACRO next ; Move a line down.
	_text_bytes "<NEXT>", \#
ENDM

MACRO line ; Start writing at the bottom line.
	_text_bytes "<LINE>", \#
ENDM

MACRO page ; Start a new Pokédex page.
	_text_bytes "@", \#
ENDM

MACRO para ; Start a new paragraph.
	_text_bytes "<PARA>", \#
ENDM

MACRO cont ; Scroll to the next line.
	_text_bytes "<CONT>", \#
ENDM

MACRO done ; End a text box.
	_text_bytes "<DONE>"
ENDM

MACRO prompt ; Prompt the player to end a text box (initiating some other event).
	_text_bytes "<PROMPT>"
ENDM

MACRO _text_bytes
	if !_in_text
		db \#
	else
		rept _NARG
			if CHARLEN(\1)
				for _i, CHARLEN(\1)
					if !_in_text
						fail "There is more text after the @"
					endc
					DEF _text_byte_{d:_text_size} = CHARVAL(STRCHAR(\1, _i))
					DEF _last_byte = _text_byte_{d:_text_size}
					DEF _text_size += 1
					if _last_byte == '@' || _last_byte == '<DONE>' || _last_byte == '<PROMPT>'
						DEF _in_text = 0
						_end_text
					endc
				endr
			endc
			shift
		endr
	endc
ENDM

; TextCommands indexes (see home/text.asm)
	enum_start

	enum TX_START ; $00
MACRO text_start
	if _in_text
		fail "The text above this one has no end (@, done or prompt)"
	endc
	DEF _in_text = 1
	DEF _text_size = 0
	db TX_START
ENDM

	enum TX_RAM ; $01
MACRO text_ram
	db TX_RAM
	dw \1
ENDM

	enum TX_BCD ; $02
MACRO text_bcd
	db TX_BCD
	dw \1
	db \2
ENDM

	enum TX_MOVE ; $03
MACRO text_move
	db TX_MOVE
	dw \1
ENDM

	enum TX_BOX ; $04
MACRO text_box
	db TX_BOX
	dw \1
	db \2, \3
ENDM

	enum TX_LOW ; $05
MACRO text_low
	db TX_LOW
ENDM

	enum TX_WAIT_BUTTON ; $06
MACRO text_waitbutton
	db TX_WAIT_BUTTON
ENDM

	enum TX_SCROLL ; $07
MACRO text_scroll
	db TX_SCROLL
ENDM

	enum TX_START_ASM ; $08
MACRO text_asm
	db TX_START_ASM
ENDM

	enum TX_NUM ; $09
MACRO text_decimal
	db TX_NUM
	dw \1 ; address
	dn \2, \3 ; bytes, digits
ENDM

	enum TX_PAUSE ; $0a
MACRO text_pause
	db TX_PAUSE
ENDM

	enum TX_SOUND_DEX_FANFARE_50_79 ; $0b
MACRO sound_dex_fanfare_50_79
	db TX_SOUND_DEX_FANFARE_50_79
ENDM

	enum TX_DOTS ; $0c
MACRO text_dots
	db TX_DOTS
	db \1
ENDM

	enum TX_LINK_WAIT_BUTTON ; $0d
MACRO text_linkwaitbutton
	db TX_LINK_WAIT_BUTTON
ENDM

	enum TX_SOUND_DEX_FANFARE_20_49 ; $0e
MACRO sound_dex_fanfare_20_49
	db TX_SOUND_DEX_FANFARE_20_49
ENDM

	enum TX_SOUND_ITEM ; $0f
MACRO sound_item
	db TX_SOUND_ITEM
ENDM

	enum TX_SOUND_CAUGHT_MON ; $10
MACRO sound_caught_mon
	db TX_SOUND_CAUGHT_MON
ENDM

	enum TX_SOUND_DEX_FANFARE_80_109 ; $11
MACRO sound_dex_fanfare_80_109
	db TX_SOUND_DEX_FANFARE_80_109
ENDM

	enum TX_SOUND_FANFARE ; $12
MACRO sound_fanfare
	db TX_SOUND_FANFARE
ENDM

	enum TX_SOUND_SLOT_MACHINE_START ; $13
MACRO sound_slot_machine_start
	db TX_SOUND_SLOT_MACHINE_START
ENDM

	enum TX_STRINGBUFFER ; $14
MACRO text_buffer
	db TX_STRINGBUFFER
	db \1
ENDM

	enum TX_DAY ; $15
MACRO text_today
	db TX_DAY
ENDM

	enum TX_FAR ; $16
MACRO text_far
	db TX_FAR
	dw \1
	db BANK(\1)
ENDM

	enum_set $50

	enum TX_END ; $50
MACRO text_end
	db TX_END
ENDM
