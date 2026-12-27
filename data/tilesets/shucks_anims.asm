; The first eight tiles in shucks.png double as the initial lighting state
; and the four brightness levels of each animation. The three rows pulse
; together from the center out, without changing the curtain palette.
shucks_light: MACRO
	db LEAGUE_ANIM_TILE
	dw vTiles2 tile \1
	db 7, 4 ; eight steps, sixteen VBlanks per step
	dw \2, ShucksLightSequence + \3
ENDM

ShucksPanel0: shucks_light $00, ShucksPanelFrames, 0
ShucksPanel1: shucks_light $01, ShucksPanelFrames, 1
ShucksPanel2: shucks_light $02, ShucksPanelFrames, 2
ShucksPanel3: shucks_light $03, ShucksPanelFrames, 3
ShucksLight0: shucks_light $04, ShucksLightFrames, 0
ShucksLight1: shucks_light $05, ShucksLightFrames, 1
ShucksLight2: shucks_light $06, ShucksLightFrames, 2
ShucksLight3: shucks_light $07, ShucksLightFrames, 3

ShucksLightSequence:
	db 0, 1, 2, 3, 3, 2, 1, 0, 0, 1, 2
ShucksPanelFrames:
	INCBIN "gfx/tilesets/shucks.2bpp", 0, 4 * LEN_2BPP_TILE
ShucksLightFrames:
	INCBIN "gfx/tilesets/shucks.2bpp", 4 * LEN_2BPP_TILE, 4 * LEN_2BPP_TILE
