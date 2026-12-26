INCLUDE "gfx/font.asm"

; End unreferenced block

_LoadStandardFont::
	ld de, Font
	ld hl, vTiles1
	lb bc, BANK(Font), 32 ; "A" to "]"
	call Get1bpp_2
	ld de, Font + 32 * LEN_1BPP_TILE
	ld hl, vTiles1 tile $20
	lb bc, BANK(Font), 26 ; "a" to "z" (skip "┌" to "┘")
	call Get1bpp_2
	ld de, Font + 64 * LEN_1BPP_TILE
	ld hl, vTiles1 tile $40
	lb bc, BANK(Font), 3 ; "+", "<BOLD_P>", "<PCT>"
	call Get1bpp_2
	; Skip the frame tiles at $c3/$c4, or an open text box would blink.
	ld de, Font + 69 * LEN_1BPP_TILE
	ld hl, vTiles1 tile $45
	lb bc, BANK(Font), 27 ; $c5 to "←"
	call Get1bpp_2
	ld de, Font + 96 * LEN_1BPP_TILE
	ld hl, vTiles1 tile $60
	lb bc, BANK(Font), 32 ; "'" to "9"
	call Get1bpp_2
	; The "+" glyph isn't in font.png.
	ld de, PlusFontGFX
	ld hl, vTiles1 tile $40 ; "+" ($c0)
	lb bc, BANK(PlusFontGFX), 1
	jp Get1bpp_2

PlusFontGFX:
; 8x8 1bpp "+" glyph, left-aligned and centered to match the digit glyphs.
	db %00000000
	db %00100000
	db %00100000
	db %11111000
	db %00100000
	db %00100000
	db %00000000
	db %00000000

_LoadFontsExtra1::
	jr LoadFrame

_LoadFontsExtra2::
	ret

_LoadFontsBattleExtra::
	ld de, FontBattleExtra
	ld hl, vTiles2 tile $60
	lb bc, BANK(FontBattleExtra), 25
	call Get2bpp_2
	jr LoadFrame

LoadFrame:
	ld a, [wTextboxFrame]
	cp NUM_FRAMES
	jr c, .valid
	xor a ; safety: out-of-range saves fall back to frame 1
.valid
	ld bc, 8 * LEN_1BPP_TILE ; 8 tiles per frame: "┌─┐│└┘" + "┃━"
	ld hl, Frames
	call AddNTimes
	ld d, h
	ld e, l
	push de
	ld hl, vTiles0 tile "┌" ; $ba
	lb bc, BANK(Frames), 6 ; "┌" to "┘"
	call Get1bpp_2
	pop de
	ld hl, 6 * LEN_1BPP_TILE
	add hl, de
	ld d, h
	ld e, l
	ld hl, vTiles0 tile "┃" ; $c3
	lb bc, BANK(Frames), 2 ; "┃" and "━"
	call Get1bpp_2
	ld hl, vTiles2 tile " " ; $7f
	ld de, TextboxSpaceGFX
	lb bc, BANK(TextboxSpaceGFX), 1
	jp Get1bpp_2

LoadBattleFontsHPBar:
	ld de, FontBattleExtra
	ld hl, vTiles2 tile $60
	lb bc, BANK(FontBattleExtra), 12
	call Get2bpp_2
	ld hl, vTiles2 tile $70
	ld de, FontBattleExtra + 16 tiles ; "<DO>"
	lb bc, BANK(FontBattleExtra), 3 ; "<DO>" to "『"
	call Get2bpp_2
	call LoadFrame

LoadHPBar:
	ld de, EnemyHPBarBorderGFX
	ld hl, vTiles2 tile $6c
	lb bc, BANK(EnemyHPBarBorderGFX), 4
	call Get1bpp_2
	ld de, HPExpBarBorderGFX
	ld hl, vTiles2 tile $73
	lb bc, BANK(HPExpBarBorderGFX), 6
	call Get1bpp_2
	ld de, ExpBarGFX
	ld hl, vTiles2 tile $55
	lb bc, BANK(ExpBarGFX), 9
	call Get2bpp_2
	ld de, MobilePhoneTilesGFX + 7 tiles ; mobile phone icon
	ld hl, vTiles2 tile $5e
	lb bc, BANK(MobilePhoneTilesGFX), 2
	call Get2bpp_2
	; The shiny star replaces the unused "<DO>" glyph in battle.
	ld de, ShinyStarGFX
	ld hl, vTiles2 tile $70
	lb bc, BANK(ShinyStarGFX), 1
	jp Get2bpp_2

ShinyStarGFX:
; Three sparkles along a diagonal, in color 2.
	db $00, $40
	db $00, $e2
	db $00, $47
	db $00, $02
	db $00, $10
	db $00, $38
	db $00, $10
	db $00, $00

StatsScreen_LoadFont:
	call _LoadFontsBattleExtra
	ld de, EnemyHPBarBorderGFX
	ld hl, vTiles2 tile $6c
	lb bc, BANK(EnemyHPBarBorderGFX), 4
	call Get1bpp_2
	ld de, HPExpBarBorderGFX
	ld hl, vTiles2 tile $78
	lb bc, BANK(HPExpBarBorderGFX), 1
	call Get1bpp_2
	ld de, HPExpBarBorderGFX + 3 * LEN_1BPP_TILE
	ld hl, vTiles2 tile $76
	lb bc, BANK(HPExpBarBorderGFX), 2
	call Get1bpp_2
	ld de, ExpBarGFX
	ld hl, vTiles2 tile $55
	lb bc, BANK(ExpBarGFX), 8
	call Get2bpp_2
LoadStatsScreenPageTilesGFX:
	ld de, StatsScreenPageTilesGFX
	ld hl, vTiles2 tile $31
	lb bc, BANK(StatsScreenPageTilesGFX), 17
	call Get2bpp_2
	; Use the same star on the stats screen.
	ld de, ShinyStarGFX
	ld hl, vTiles2 tile $3f
	lb bc, BANK(ShinyStarGFX), 1
	jp Get2bpp_2
