DEF TILE_WIDTH EQU 8 ; pixels

; ability slideout banner (see engine/battle/ability_gfx.asm)
DEF SLIDEOUT_WIDTH EQU 16 ; tiles
DEF SLIDEOUT_START_TILE EQU $c0 ; VRAM bank 1; enemy $c0-$df, player $e0-$ff
DEF LEN_1BPP_TILE EQU 1 * TILE_WIDTH ; bytes
DEF LEN_2BPP_TILE EQU 2 * TILE_WIDTH ; bytes

DEF NUM_PAL_COLORS EQU 4
DEF PAL_COLOR_SIZE EQU 2
DEF PALETTE_SIZE EQU NUM_PAL_COLORS * PAL_COLOR_SIZE

DEF PALRGB_WHITE EQUS "palred 31 + palgreen 31 + palblue 31" ; $7fff

; smooth palette fade modes (hPalFadeMode; see engine/gfx/fade.asm)
DEF PALFADE_WHICH      EQU %11 ; which palettes to fade
DEF PALFADE_FLASH_F    EQU 2
DEF PALFADE_PARTIAL_F  EQU 3
DEF PALFADE_TO_BLACK_F EQU 4
DEF PALFADE_TO_WHITE_F EQU 5

DEF PALFADE_BOTH     EQU %00 ; fade BG and OBJ palettes
DEF PALFADE_BG       EQU %01 ; fade BG palettes only
DEF PALFADE_OBJ      EQU %10 ; fade OBJ palettes only
DEF PALFADE_FLASH    EQU 1 << PALFADE_FLASH_F    ; fade to black, then back
DEF PALFADE_PARTIAL  EQU 1 << PALFADE_PARTIAL_F
DEF PALFADE_TO_BLACK EQU 1 << PALFADE_TO_BLACK_F ; fade to black (keep wBGPals1)
DEF PALFADE_TO_WHITE EQU 1 << PALFADE_TO_WHITE_F ; fade to white (keep wBGPals1)

DEF SCREEN_WIDTH  EQU 20 ; tiles
DEF SCREEN_HEIGHT EQU 18 ; tiles
DEF SCREEN_WIDTH_PX  EQU SCREEN_WIDTH  * TILE_WIDTH ; pixels
DEF SCREEN_HEIGHT_PX EQU SCREEN_HEIGHT * TILE_WIDTH ; pixels

DEF BG_MAP_WIDTH  EQU 32 ; tiles
DEF BG_MAP_HEIGHT EQU 32 ; tiles

DEF METATILE_WIDTH EQU 4 ; tiles
DEF SCREEN_META_WIDTH EQU 6 ; metatiles
DEF SCREEN_META_HEIGHT EQU 5 ; metatiles
DEF SURROUNDING_WIDTH  EQU SCREEN_META_WIDTH * METATILE_WIDTH ; tiles
DEF SURROUNDING_HEIGHT EQU SCREEN_META_HEIGHT * METATILE_WIDTH ; tiles

DEF HP_BAR_LENGTH  EQU 6 ; tiles
DEF EXP_BAR_LENGTH EQU 8 ; tiles
DEF HP_BAR_LENGTH_PX  EQU HP_BAR_LENGTH  * TILE_WIDTH ; pixels
DEF EXP_BAR_LENGTH_PX EQU EXP_BAR_LENGTH * TILE_WIDTH ; pixels

; GetHPPal return values (see home.asm)
DEF HP_GREEN  EQU 0
DEF HP_YELLOW EQU 1
DEF HP_RED    EQU 2

; sprite_oam_struct members (see macros/wram.asm)
	const_def
	const SPRITEOAMSTRUCT_YCOORD     ; 0
	const SPRITEOAMSTRUCT_XCOORD     ; 1
	const SPRITEOAMSTRUCT_TILE_ID    ; 2
	const SPRITEOAMSTRUCT_ATTRIBUTES ; 3
DEF SPRITEOAMSTRUCT_LENGTH EQU const_value
DEF NUM_SPRITE_OAM_STRUCTS EQU 40 ; see wVirtualOAM

DEF SPRITE_GFX_LIST_CAPACITY EQU 32 ; see wUsedSprites

DEF MAP_NAME_FONT_TILE_START EQU $dc
DEF MAP_NAME_FONT_NUM_TILES  EQU 36

; Overworld trainer portraits (see engine/events/trainer_portraits.asm)
DEF PORTRAIT_WIDTH        EQU 7 ; tiles
DEF PORTRAIT_HEIGHT       EQU 7 ; tiles
DEF PORTRAIT_NUM_TILES    EQU PORTRAIT_WIDTH * PORTRAIT_HEIGHT
DEF PORTRAIT_MAX_MOUTH    EQU 8 ; tiles that may change between the two frames
DEF PORTRAIT_HEADER_SIZE  EQU 1 + 2 * 2 + PORTRAIT_MAX_MOUTH ; count, 2 colors, cells
; At the right edge, on top of the text box. The frame is part of the picture
; (tools/trainer_portrait.py).
DEF PORTRAIT_X            EQU SCREEN_WIDTH - PORTRAIT_WIDTH ; 13
DEF PORTRAIT_Y            EQU (SCREEN_HEIGHT - 6) - PORTRAIT_HEIGHT ; 5 (TEXTBOX_Y is 12)
DEF PORTRAIT_FRAME_X      EQU PORTRAIT_X
DEF PORTRAIT_FRAME_Y      EQU PORTRAIT_Y
DEF PORTRAIT_FRAME_SIZE   EQU PORTRAIT_WIDTH
; VRAM bank 1 tiles below the weather's. NPC walking frames there are restored
; afterwards.
DEF PORTRAIT_VTILE        EQU WEATHER_TILE - (PORTRAIT_NUM_TILES + PORTRAIT_MAX_MOUTH) ; $bb
DEF PORTRAIT_TALK_FRAMES  EQU 8 ; mouth keeps moving this long after the last letter
DEF PORTRAIT_MAX_INSTANT_TALK_FRAMES EQU 40 ; most it moves for instant text (one frame per letter)
DEF PORTRAIT_MOUTH_FRAMES EQU 6 ; frames per mouth open/closed step

; Trainer portrait ids (see TrainerPortraitPointers)
	const_def 1
	const PORTRAIT_AGATHA      ; 01
	const PORTRAIT_ARCHER      ; 02
	const PORTRAIT_ARIANA      ; 03
	const PORTRAIT_BILL        ; 04
	const PORTRAIT_BLAINE      ; 05
	const PORTRAIT_BLUE        ; 06
	const PORTRAIT_BROCK       ; 07
	const PORTRAIT_BRUNO       ; 08
	const PORTRAIT_BUGSY       ; 09
	const PORTRAIT_CHUCK       ; 0a
	const PORTRAIT_CLAIR       ; 0b
	const PORTRAIT_ELM         ; 0c
	const PORTRAIT_ERIKA       ; 0d
	const PORTRAIT_EUSINE      ; 0e
	const PORTRAIT_GREEN       ; 0f
	const PORTRAIT_JANINE      ; 10
	const PORTRAIT_JASMINE     ; 11
	const PORTRAIT_KAREN       ; 12
	const PORTRAIT_KIMONO_GIRL ; 13
	const PORTRAIT_KOGA        ; 14
	const PORTRAIT_LANCE       ; 15
	const PORTRAIT_LORELEI     ; 16
	const PORTRAIT_MISTY       ; 17
	const PORTRAIT_MORTY       ; 18
	const PORTRAIT_OAK         ; 19
	const PORTRAIT_PRYCE       ; 1a
	const PORTRAIT_RED         ; 1b
	const PORTRAIT_SABRINA     ; 1c
	const PORTRAIT_SILVER      ; 1d
	const PORTRAIT_SURGE       ; 1e
	const PORTRAIT_WHITNEY     ; 1f
	const PORTRAIT_CRYSTAL     ; 20
	const PORTRAIT_WHITNEY_CRYING ; 21
	const PORTRAIT_FALKNER     ; 22
	const PORTRAIT_PROTON      ; 23
	const PORTRAIT_PROTON_MAD  ; 24
	const PORTRAIT_PETREL      ; 25
	const PORTRAIT_MOM         ; 26
DEF NUM_TRAINER_PORTRAITS EQU const_value - 1

; PokeAnims indexes (see engine/gfx/pic_animation.asm)
	const_def
	const ANIM_MON_SLOW
	const ANIM_MON_NORMAL
	const ANIM_MON_MENU
	const ANIM_MON_TRADE
	const ANIM_MON_EVOLVE
	const ANIM_MON_HATCH
	const ANIM_MON_HOF
	const ANIM_MON_EGG1
	const ANIM_MON_EGG2
