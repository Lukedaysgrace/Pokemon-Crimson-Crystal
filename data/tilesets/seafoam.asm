; Seafoam Islands 1F-B4F: the cave graphics (TilesetSeafoamGFX sits on
; TilesetCaveGFX) with their own blocks, built by tools/seafoam/build.py.

SECTION "Seafoam Tileset", ROMX
TilesetSeafoamMeta:
	INCBIN "data/tilesets/seafoam_metatiles.bin"
TilesetSeafoamColl:
	INCLUDE "data/tilesets/seafoam_collision.asm"
TilesetSeafoamAttr:
	INCBIN "data/tilesets/seafoam_attributes.bin"
