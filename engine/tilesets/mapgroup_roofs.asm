GetMapGroupRoof::
; Return the current map group's Roofs index, or -1 to keep the tileset's own.
	ld a, [wMapGroup]
	ld e, a
	ld d, 0
	ld hl, MapGroupRoofs
	add hl, de
	ld a, [hl]
	ret

LoadMapGroupRoofLCDOn::
; Seamless connections keep the screen on: queue the roof for VBlank.
	call GetMapGroupRoof
	cp -1
	ret z
	ld hl, Roofs
	ld bc, 9 tiles
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, vTiles2 tile $0a
	lb bc, BANK(Roofs), 9
	ldh a, [rVBK]
	push af
	xor a
	ldh [rVBK], a
	call Get2bpp
	pop af
	ldh [rVBK], a
	ret

LoadMapGroupRoof::
	call GetMapGroupRoof
	cp -1
	ret z
	ld hl, Roofs
	ld bc, 9 tiles
	call AddNTimes
	ld de, vTiles2 tile $0a
	ld bc, 9 tiles
	call CopyBytes
	ret

INCLUDE "data/maps/roofs.asm"
