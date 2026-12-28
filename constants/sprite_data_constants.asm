; overworld_sprite struct members (see data/sprites.asm)
	const_def
	const SPRITEDATA_ADDR    ; 0
	const SPRITEDATA_ADDR_HI ; 1
	const SPRITEDATA_SIZE    ; 2
	const SPRITEDATA_BANK    ; 3
	const SPRITEDATA_TYPE    ; 4
	const SPRITEDATA_PALETTE ; 5
DEF NUM_SPRITEDATA_FIELDS EQU const_value

; sprite types
	const_def 1
	const WALKING_SPRITE  ; 1
	const STANDING_SPRITE ; 2
	const MON_ICON_SPRITE ; 3 (not in OverworldSprites; used for SpriteMons icons)
	const STILL_SPRITE    ; 4
	const BIG_SPRITE      ; 5 (12 tiles, no walking frames)
	const BOAT_SPRITE     ; 6 (two 32x16 frames, 16 tiles total)

; sprite palettes
	const_def
	const PAL_OW_RED    ; 0
	const PAL_OW_BLUE   ; 1
	const PAL_OW_GREEN  ; 2
	const PAL_OW_BROWN  ; 3
	const PAL_OW_PINK   ; 4
	const PAL_OW_SILVER ; 5
	const PAL_OW_TREE   ; 6
	const PAL_OW_ROCK   ; 7

; Color sets for certain sprites and maps (see data/sprites/object_colors.asm).
; An object's OBJECT_PALETTE holds one of these or a PAL_OW_* above. The game
; loads the ones on screen into whatever OBJ palettes are free
; (engine/overworld/object_palettes.asm).
	const OBJCOLOR_WIMPOD          ; 8
	const OBJCOLOR_ZANGOOSE        ; 9
	const OBJCOLOR_SHUCKLE_SIGN    ; a
	const OBJCOLOR_CHEF            ; b
	const OBJCOLOR_KIMONO_PINK     ; c
	const OBJCOLOR_KIMONO_CHARCOAL ; d
	const OBJCOLOR_CARD_CLUB_WHITE ; e
	const OBJCOLOR_SHUCKS_CUSHION  ; f
	const OBJCOLOR_ELEKTRA         ; 10
	const OBJCOLOR_KAREN           ; 11
	const OBJCOLOR_PSYCHIC_F       ; 12
	const OBJCOLOR_PARTY_MEW       ; 13
	const OBJCOLOR_DURALUDON       ; 14
	const OBJCOLOR_BLK_APRICORN    ; 15
	const OBJCOLOR_WHT_APRICORN    ; 16
	const OBJCOLOR_PNK_YLW_APRICORN ; 17
	const OBJCOLOR_ASHES           ; 18
DEF NUM_OBJCOLORS_IN_TABLE EQU const_value - OBJCOLOR_WIMPOD
	const OBJCOLOR_WEATHER         ; 19: petals and pond clouds recolor it
	const OBJCOLOR_FOLLOWER        ; 1a: the party follower's own colors
	const OBJCOLOR_FISHING_LINE    ; 1b: line, bobber and rings (FishingLineColors)
DEF NUM_OBJCOLORS EQU const_value
DEF OBJCOLOR_MASK EQU %00011111 ; bits of OBJECT_PALETTE
	assert NUM_OBJCOLORS <= OBJCOLOR_MASK

; object_events set bit 3 so as not to use the sprite's default palette
; MapObjectPals indexes (see gfx/overworld/npc_sprites.pal)
	const_def 1 << 3
	const PAL_NPC_RED    ; 8
	const PAL_NPC_BLUE   ; 9
	const PAL_NPC_GREEN  ; a
	const PAL_NPC_BROWN  ; b
	const PAL_NPC_PINK   ; c
	const PAL_NPC_SILVER ; d
	const PAL_NPC_TREE   ; e
	const PAL_NPC_ROCK   ; f

; Black, white, pink and yellow apricorns have their own colors
; (MapObjectColors).
DEF PAL_NPC_APRICORN EQU PAL_NPC_ROCK

; unused pink slot repurposed for Sour Crystal-style purple
DEF PAL_OW_PURPLE EQU PAL_OW_PINK
DEF PAL_NPC_PURPLE EQU PAL_NPC_PINK

; No longer used by any map. Only Elektra has her own palette
; (MapObjectColors).
DEF PAL_NPC_NAMI    EQU PAL_NPC_TREE
DEF PAL_NPC_SCARLET EQU PAL_NPC_ROCK
DEF PAL_NPC_ELEKTRA EQU PAL_NPC_PURPLE
; The female psychics' raspberry (MapObjectColors).
DEF PAL_NPC_PSYCHIC_F EQU PAL_NPC_ROCK

; Town Map reserves OBJ palette 7 for the selected playable character.
DEF PAL_TOWN_MAP_PLAYER EQU 7
