; The encoder for compressed text (docs/text-compression.md). The scheme and
; much of this are from Polished Crystal.

; Tokens are bytes. Most stand for themselves. These stand for pairs instead:
; $00 up to TEXT_LAST_LOW_PAIR, and TEXT_FIRST_HIGH_PAIR up to $7e.
DEF TEXT_LAST_LOW_PAIR   EQU '<NEXT>' - 1
DEF TEXT_ESCAPE          EQU '<ROCKET>' ; the next eight bits are a character
DEF TEXT_FIRST_HIGH_PAIR EQU TEXT_ESCAPE + 1
DEF TEXT_HIGH_PAIR_SHIFT EQU TEXT_FIRST_HIGH_PAIR - (TEXT_LAST_LOW_PAIR + 1)
DEF NUM_TEXT_PAIRS       EQU ' ' - TEXT_HIGH_PAIR_SHIFT

INCLUDE "data/text/compression_model.inc"

; Look-up tables for the encoder: the model's pairs, contexts and codes
DEF _pair = 0
MACRO x_text_pair
	DEF _this = \1
	DEF _next = \2
	if _pair > TEXT_LAST_LOW_PAIR
		DEF _text_pair_{02X:_this}{02X:_next} EQU _pair + TEXT_HIGH_PAIR_SHIFT
	else
		DEF _text_pair_{02X:_this}{02X:_next} EQU _pair
	endc
	DEF _pair += 1
ENDM
	text_pairs
PURGE x_text_pair
assert _pair <= NUM_TEXT_PAIRS

DEF _byte = 0
MACRO x_text_contexts
	rept _NARG
		DEF _text_context_{02X:_byte} EQU \1
		DEF _byte += 1
		shift
	endr
ENDM
	text_contexts
PURGE x_text_contexts
assert _byte == 256

MACRO x_text_codes
	DEF _code <<= 1
	DEF _length += 1
	rept _NARG
		DEF _token = \1
		DEF _text_code_{d:_tree}_{02X:_token} EQU _code
		DEF _text_length_{d:_tree}_{02X:_token} EQU _length
		DEF _code += 1
		shift
	endr
ENDM
for _tree, NUM_TEXT_TREES
	DEF _code = 0
	DEF _length = 0
	text_tree_{d:_tree}
endr
PURGE x_text_codes

MACRO _end_text
; Write the text in _text_byte_0 and on, compressed if that is smaller.
	if DEF(TEXT_CORPUS) && !_keep_text_raw
		print "TEXT {.} "
		for _i, _text_size
			print "{02X:_text_byte_{d:_i}}"
		endr
		println
	endc
	DEF _compress = !_keep_text_raw && !DEF(RAW_TEXT)
	DEF _keep_text_raw = 0
	if _compress
		_choose_text_tokens
		DEF _compress = 1 + (_cost_1 + 7) / 8 < _text_size
	endc
	if _compress
		_write_text_tokens
	else
		for _i, _text_size
			db _text_byte_{d:_i}
		endr
	endc
ENDM

MACRO _choose_text_tokens
; The letter before a token decides which tree it is coded with. That is the
; same letter whichever tokens came before, so go backwards, and at every letter
; compare one letter plus the best way on from there with a pair plus the same.
	DEF _cost_1 = 0 ; bits from the next letter on
	DEF _cost_2 = 0 ; bits from the letter after that on
	DEF _next = 0
	for _i, _text_size - 1, -1, -1
		DEF _this = _text_byte_{d:_i}
		if _i
			DEF _before = _i - 1
			DEF _before = _text_byte_{d:_before}
		else
			DEF _before = ' '
		endc
		DEF _tree = _text_context_{02X:_before}
		; an escape and the letter itself
		DEF _token = TEXT_ESCAPE
		DEF _cost = _text_length_{d:_tree}_{02X:TEXT_ESCAPE} + 8 + _cost_1
		if (_this > TEXT_LAST_LOW_PAIR && _this < TEXT_ESCAPE) || _this >= ' '
			if DEF(_text_length_{d:_tree}_{02X:_this})
				DEF _try = _text_length_{d:_tree}_{02X:_this} + _cost_1
				if _try <= _cost
					DEF _token = _this
					DEF _cost = _try
				endc
			endc
		endc
		if DEF(_text_pair_{02X:_this}{02X:_next})
			DEF _pair = _text_pair_{02X:_this}{02X:_next}
			if DEF(_text_length_{d:_tree}_{02X:_pair})
				DEF _try = _text_length_{d:_tree}_{02X:_pair} + _cost_2
				if _try <= _cost
					DEF _token = _pair
					DEF _cost = _try
				endc
			endc
		endc
		DEF _text_token_{d:_i} = _token
		DEF _cost_2 = _cost_1
		DEF _cost_1 = _cost
		DEF _next = _this
	endr
ENDM

MACRO _write_text_tokens
	db '<CTXT>'
	DEF _bits = 0
	DEF _num_bits = 0
	DEF _before = ' '
	DEF _i = 0
	rept _text_size
		if _i >= _text_size
			break
		endc
		DEF _tree = _text_context_{02X:_before}
		DEF _token = _text_token_{d:_i}
		DEF _bits = (_bits << _text_length_{d:_tree}_{02X:_token}) | _text_code_{d:_tree}_{02X:_token}
		DEF _num_bits += _text_length_{d:_tree}_{02X:_token}
		if _token == TEXT_ESCAPE
			DEF _bits = (_bits << 8) | _text_byte_{d:_i}
			DEF _num_bits += 8
		elif _token <= TEXT_LAST_LOW_PAIR || (_token >= TEXT_FIRST_HIGH_PAIR && _token < ' ')
			DEF _i += 1
		endc
		rept _num_bits / 8
			DEF _num_bits -= 8
			db (_bits >> _num_bits) & $ff
		endr
		DEF _bits &= (1 << _num_bits) - 1
		DEF _before = _text_byte_{d:_i}
		DEF _i += 1
	endr
	if _num_bits
		db (_bits << (8 - _num_bits)) & $ff
	endc
ENDM
