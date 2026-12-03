; Blaine's volcano gym (CinnabarGym), painted by tools/volcano_gym/build.py.

SECTION "Volcano Gym Tileset", ROMX
TilesetVolcanoGymGFX:
	INCBIN "gfx/tilesets/volcano_gym.2bpp.lz"
TilesetVolcanoGymMeta:
	INCBIN "data/tilesets/volcano_gym_metatiles.bin"
TilesetVolcanoGymColl:
	INCLUDE "data/tilesets/volcano_gym_collision.asm"
TilesetVolcanoGymAttr:
	INCBIN "data/tilesets/volcano_gym_attributes.bin"

LoadVolcanoGymPalette:
; Lit by the lava at every hour: always its own palettes.
	ld hl, TilesetVolcanoGymPalette
	ld de, wBGPals1
	ld bc, 8 palettes
	ld a, BANK(wBGPals1)
	jp FarCopyWRAM

TilesetVolcanoGymPalette:
	INCLUDE "gfx/tilesets/volcano_gym.pal"
