; Celadon Hotel: graphics from Polished Crystal's hotel tileset.

SECTION "Hotel Tileset", ROMX
TilesetHotelGFX:
	INCBIN "gfx/tilesets/hotel.2bpp.lz"
TilesetHotelMeta:
	INCBIN "data/tilesets/hotel_metatiles.bin"
TilesetHotelColl:
	INCLUDE "data/tilesets/hotel_collision.asm"
TilesetHotelAttr:
	INCBIN "data/tilesets/hotel_attributes.bin"

LoadHotelPalette:
	ld hl, TilesetHotelPalette
	ld de, wBGPals1
	ld bc, 8 palettes
	ld a, BANK(wBGPals1)
	jp FarCopyWRAM

TilesetHotelPalette:
	INCLUDE "gfx/tilesets/hotel.pal"
