; The Rocket Hideout's B4F, where the grunts play cards.

SECTION "Rocket Club Tileset", ROMX
TilesetRocketClubGFX:
	INCBIN "gfx/tilesets/rocket_club.2bpp.lz"
TilesetRocketClubMeta:
	INCBIN "data/tilesets/rocket_club_metatiles.bin"
TilesetRocketClubColl:
	INCLUDE "data/tilesets/rocket_club_collision.asm"
TilesetRocketClubAttr:
	INCBIN "data/tilesets/rocket_club_attributes.bin"

LoadRocketClubPalette:
	ld hl, TilesetRocketClubPalette
	ld de, wBGPals1
	ld bc, 8 palettes
	ld a, BANK(wBGPals1)
	jp FarCopyWRAM

TilesetRocketClubPalette:
	INCLUDE "gfx/tilesets/rocket_club.pal"
