; Color sets for map objects besides the PAL_OW_* ones.

; Objects on these maps use a set of their own instead of a PAL_OW_* palette.
MACRO map_object_color
; map, PAL_OW_* palette, OBJCOLOR_* set
	map_id \1
	db \2, \3
ENDM

MapObjectColors:
	map_object_color DANCE_THEATRE,        PAL_OW_ROCK,   OBJCOLOR_KIMONO_PINK ; Yumi
	map_object_color DANCE_THEATRE,        PAL_OW_BROWN,  OBJCOLOR_KIMONO_CHARCOAL ; Zuki
	map_object_color CELADON_HOTEL_KITCHEN, PAL_OW_ROCK,  OBJCOLOR_CHEF
	map_object_color SHUCKS,               PAL_OW_ROCK,   OBJCOLOR_SHUCKS_CUSHION
	map_object_color SHUCKS,               PAL_OW_PURPLE, OBJCOLOR_ELEKTRA
	map_object_color KARENS_ROOM,          PAL_OW_ROCK,   OBJCOLOR_KAREN
	map_object_color SAFFRON_GYM,          PAL_OW_ROCK,   OBJCOLOR_PSYCHIC_F
	map_object_color ROUTE_6,              PAL_OW_ROCK,   OBJCOLOR_PSYCHIC_F
	map_object_color ROUTE_4,              PAL_OW_ROCK,   OBJCOLOR_PARTY_MEW
	map_object_color MOUNT_MORTAR_B1F,     PAL_OW_BLUE,   OBJCOLOR_DURALUDON
	map_object_color ROUTE_37,             PAL_OW_ROCK,   OBJCOLOR_BLK_APRICORN
	map_object_color AZALEA_TOWN,          PAL_OW_ROCK,   OBJCOLOR_WHT_APRICORN
	map_object_color ROUTE_42,             PAL_OW_ROCK,   OBJCOLOR_PNK_YLW_APRICORN
	map_object_color BURNED_TOWER_1F,      PAL_OW_SILVER, OBJCOLOR_ASHES
	; every card club: TCG's characters in white
	db GROUP_TCG_ROCK_CLUB, ANY_MAP, PAL_OW_ROCK, OBJCOLOR_CARD_CLUB_WHITE
	db -1 ; end

MACRO object_color
; PAL_OW_* to use if no OBJ palette is free (or in the dark), then colors 1-3
; for all times of day (color 0 is transparent)
	db \1
rept NUM_DAYTIMES
	RGB 31,31,31, \2, \3, \4, \5, \6, \7, \8, \9, \<10>
endr
ENDM

DEF OBJECT_COLOR_LENGTH EQU 1 + NUM_DAYTIMES * PALETTE_SIZE

ObjectColorSets:
; entries correspond to OBJCOLOR_* constants
	table_width OBJECT_COLOR_LENGTH
	object_color PAL_OW_PURPLE, 24,24,24, 18,04,18, 00,00,00 ; WIMPOD: gray, purple
	object_color PAL_OW_RED,    24,24,24, 31,07,01, 00,00,00 ; ZANGOOSE: gray, red
	; SHUCKLE_SIGN (AnimateShucksNeonSign blinks it at night)
	db PAL_OW_RED
	INCLUDE "gfx/overworld/shuckle_sign.pal"
	object_color PAL_OW_SILVER, 31,19,10, 21,21,21, 00,00,00 ; CHEF
	object_color PAL_OW_PURPLE, 31,19,10, 24,04,15, 00,00,00 ; KIMONO_PINK
	object_color PAL_OW_BROWN,  31,19,10, 11,11,14, 00,00,00 ; KIMONO_CHARCOAL
	object_color PAL_OW_SILVER, 31,19,10, 27,27,29, 00,00,00 ; CARD_CLUB_WHITE
	object_color PAL_OW_RED,    21,09,13, 14,04,08, 09,02,05 ; SHUCKS_CUSHION: highlight, chair red, shadow
	object_color PAL_OW_PURPLE, 31,19,10, 20,01,19, 00,00,00 ; ELEKTRA
	object_color PAL_OW_BLUE,   23,24,31, 31,19,10, 00,00,00 ; KAREN: light blue hair, skin
	object_color PAL_OW_RED,    31,19,10, 22,03,11, 00,00,00 ; PSYCHIC_F: skin, raspberry
	object_color PAL_OW_PURPLE, 31,26,30, 31,17,26, 18,04,13 ; PARTY_MEW
	object_color PAL_OW_BLUE,   25,25,25, 10,09,31, 00,00,00 ; DURALUDON
	object_color PAL_OW_ROCK,   23,23,23, 10,10,10, 00,00,00 ; BLK_APRICORN
	object_color PAL_OW_SILVER, 31,31,31, 26,26,26, 00,00,00 ; WHT_APRICORN
	object_color PAL_OW_PURPLE, 30,27,08, 27,07,16, 00,00,00 ; PNK_YLW_APRICORN: pink uses color 2, yellow color 1
	object_color PAL_OW_SILVER, 31,31,31, 13,13,13, 00,00,00 ; ASHES, as gray as in Gold and Silver
	assert_table_length NUM_OBJCOLORS_IN_TABLE

FishingLineColors:
; OBJCOLOR_FISHING_LINE: line, rings and the bobber's white, its red, its outline
	RGB 31,31,31, 31,31,31, 31,06,02, 00,00,00 ; morn
	RGB 31,31,31, 31,31,31, 31,06,02, 00,00,00 ; day
	RGB 31,31,31, 23,23,30, 24,04,07, 00,00,00 ; nite
	RGB 31,31,31, 31,28,24, 29,06,02, 00,00,00 ; dusk
