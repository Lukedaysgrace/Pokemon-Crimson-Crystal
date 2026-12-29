; Rocket Hideout: Rage Blue's graphics and blocks.

SECTION "Rocket Hideout Tileset", ROMX
TilesetRocketHideoutGFX:
	INCBIN "gfx/tilesets/rocket_hideout.2bpp.lz"
TilesetRocketHideoutMeta:
	INCBIN "data/tilesets/rocket_hideout_metatiles.bin"
TilesetRocketHideoutColl:
	INCLUDE "data/tilesets/rocket_hideout_collision.asm"
TilesetRocketHideoutAttr:
	INCBIN "data/tilesets/rocket_hideout_attributes.bin"

LoadRocketHideoutPalette:
	ld hl, TilesetRocketHideoutPalette
	ld de, wBGPals1
	ld bc, 8 palettes
	ld a, BANK(wBGPals1)
	jp FarCopyWRAM

TilesetRocketHideoutPalette:
	INCLUDE "gfx/tilesets/rocket_hideout.pal"
