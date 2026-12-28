SECTION "Compressed Text", ROMX

ReadCompressedChar::
; Read the next character of a compressed text into CTEXT_CHAR.
; hl = CTEXT_* fields, on the stack
	ld d, h
	ld e, l
	inc hl
	inc hl
	assert CTEXT_CHAR == 0 && CTEXT_PENDING == 2
	ld a, [hl]
	and a
	jr z, .read_token
	ld [hl], 0
	ld [de], a
	ret

.read_token
	inc hl
	inc hl
	assert CTEXT_BITS == CTEXT_PENDING + 2
	ld a, [hli]
	ld c, a
	ld b, [hl]

; The character before decides the tree.
	ld a, [de]
	add LOW(TextContexts)
	ld l, a
	adc HIGH(TextContexts)
	sub l
	ld h, a
	ld a, [hl]
	add LOW(TextTrees)
	ld l, a
	adc HIGH(TextTrees)
	sub l
	ld h, a
	ld a, [hli]
	ld h, [hl]
	ld l, a

; A tree lists, for each length of code, how many codes there are and the
; distance to the end of their tokens. Codes of one length are in order, so
; a = how far the bits so far are past the shorter codes.
	xor a
.next_bit
	dec b
	call z, RefillTextBits
	sla c
	rla
	sub [hl]
	inc hl
	jr c, .found
	inc hl
	jr .next_bit

.found
	add [hl]
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	cp ' '
	jr nc, .got_char
	cp TEXT_LAST_LOW_PAIR + 1
	jr c, .pair
	cp TEXT_ESCAPE
	jr c, .got_char
	jr z, .escape
	sub TEXT_HIGH_PAIR_SHIFT
.pair
	add a
	add LOW(TextPairs)
	ld l, a
	adc HIGH(TextPairs)
	sub l
	ld h, a
	ld a, [hli]
	push af
	ld a, [hl]
	ld hl, CTEXT_PENDING
	add hl, de
	ld [hl], a
	pop af
	jr .got_char

.escape
	ld a, 1 ; comes out after eight bits
.next_escaped_bit
	dec b
	call z, RefillTextBits
	sla c
	rla
	jr nc, .next_escaped_bit

.got_char
	ld [de], a
	ld hl, CTEXT_BITS
	add hl, de
	ld a, c
	ld [hli], a
	ld [hl], b
	ret

TextPairs:
	MACRO x_text_pair
		db \1, \2
	ENDM
	text_pairs
	PURGE x_text_pair

TextContexts:
; offsets into TextTrees
	MACRO x_text_contexts
		rept _NARG
			db (\1) * 2
			shift
		endr
	ENDM
	text_contexts
	PURGE x_text_contexts

TextTrees:
for tree, NUM_TEXT_TREES
	dw TextTree{d:tree}
endr

for tree, NUM_TEXT_TREES
TextTree{d:tree}:
	DEF _tokens = 0
	MACRO x_text_codes
		DEF _tokens += _NARG
		db _NARG
		db LOW(TextTokens{d:tree} + _tokens - @)
	ENDM
	text_tree_{d:tree}
	PURGE x_text_codes
TextTokens{d:tree}:
	MACRO x_text_codes
		if _NARG
			db \#
		endc
	ENDM
	text_tree_{d:tree}
	PURGE x_text_codes
	assert @ - TextTree{d:tree} < $100
endr
