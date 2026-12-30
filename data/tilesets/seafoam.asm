; Seafoam Islands 1F-B4F: a copy of the cave graphics, with their own blocks.
; Polished Map++ needs the copy, gfx/tilesets/seafoam.png.

SECTION "Seafoam Tileset", ROMX
TilesetSeafoamGFX:
	INCBIN "gfx/tilesets/seafoam.2bpp.lz"
TilesetSeafoamMeta:
	INCBIN "data/tilesets/seafoam_metatiles.bin"
TilesetSeafoamColl:
	INCLUDE "data/tilesets/seafoam_collision.asm"
TilesetSeafoamAttr:
	INCBIN "data/tilesets/seafoam_attributes.bin"
