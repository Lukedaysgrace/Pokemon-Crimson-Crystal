; name lengths
DEF NAME_LENGTH          EQU 11
DEF PLAYER_NAME_LENGTH   EQU 8
DEF BOX_NAME_LENGTH      EQU 9
DEF MON_NAME_LENGTH      EQU 11
DEF MOVE_NAME_LENGTH     EQU 13
DEF ITEM_NAME_LENGTH     EQU 13
DEF TRAINER_CLASS_NAME_LENGTH EQU 13
DEF NAME_LENGTH_JAPANESE EQU 6

; GetName types (see home/names.asm)
	const_def 1
	const MON_NAME              ; 1
	const MOVE_NAME             ; 2
	const ITEM_NAME             ; 3
	const PARTY_OT_NAME         ; 4
	const ENEMY_OT_NAME         ; 5
	const TRAINER_NAME          ; 6

; see home/text.asm
DEF BORDER_WIDTH   EQU 2
DEF TEXTBOX_WIDTH  EQU SCREEN_WIDTH
DEF TEXTBOX_INNERW EQU TEXTBOX_WIDTH - BORDER_WIDTH
DEF TEXTBOX_HEIGHT EQU 6
DEF TEXTBOX_INNERH EQU TEXTBOX_HEIGHT - BORDER_WIDTH
DEF TEXTBOX_X      EQU 0
DEF TEXTBOX_INNERX EQU TEXTBOX_X + 1
DEF TEXTBOX_Y      EQU SCREEN_HEIGHT - TEXTBOX_HEIGHT
DEF TEXTBOX_INNERY EQU TEXTBOX_Y + 2

; Weather particles at or below this OAM y would overlap the text box.
DEF SPEECH_TEXTBOX_CLIP_Y EQU TEXTBOX_Y * TILE_WIDTH + 2 * TILE_WIDTH - (TILE_WIDTH - 1)
; Particles at or past both of these would overlap the yes/no box.
DEF YES_NO_BOX_CLIP_X EQU (SCREEN_WIDTH - 6) * TILE_WIDTH + TILE_WIDTH - (TILE_WIDTH - 1)
DEF YES_NO_BOX_CLIP_Y EQU 7 * TILE_WIDTH + 2 * TILE_WIDTH - (TILE_WIDTH - 1)
; Top of the map name sign, and the OAM y where particles would overlap it.
DEF MAP_NAME_SIGN_WINDOW_Y EQU SCREEN_HEIGHT_PX - 4 * TILE_WIDTH
DEF MAP_NAME_SIGN_CLIP_Y EQU MAP_NAME_SIGN_WINDOW_Y + 2 * TILE_WIDTH - (TILE_WIDTH - 1)

; PrintNum bit flags
	const_def 5
	const PRINTNUM_MONEY_F        ; 5
	const PRINTNUM_RIGHTALIGN_F   ; 6
	const PRINTNUM_LEADINGZEROS_F ; 7

; PrintNum arguments (see engine/math/print_num.asm)
DEF PRINTNUM_MONEY          EQU 1 << PRINTNUM_MONEY_F
DEF PRINTNUM_RIGHTALIGN     EQU 1 << PRINTNUM_RIGHTALIGN_F
DEF PRINTNUM_LEADINGZEROS   EQU 1 << PRINTNUM_LEADINGZEROS_F

; character sets (see charmap.asm)
DEF FIRST_REGULAR_TEXT_CHAR EQU $7f
DEF FIRST_HIRAGANA_DAKUTEN_CHAR EQU $20

; What PlaceCompressedString keeps on the stack, from sp up
DEF CTEXT_CHAR    EQU 0  ; the last character, and a '@'
DEF CTEXT_PENDING EQU 2  ; the second letter of a pair, or 0
DEF CTEXT_BANK    EQU 3  ; of the text
DEF CTEXT_BITS    EQU 4  ; the bits left to read, and their number + 1
DEF CTEXT_SOURCE  EQU 6  ; the next byte of the text
DEF CTEXT_CURSOR  EQU 8  ; where the next character goes
DEF CTEXT_LINE    EQU 10 ; where the line started
