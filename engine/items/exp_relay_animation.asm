PUSHS
SECTION "Stat Relay animation", ROMX

DEF RELAY_DONOR_TILES EQU $60
DEF RELAY_RECIPIENT_TILES EQU $68
DEF RELAY_ICON_FRAME_TILES EQU 4
DEF RELAY_ARROW_TILE EQU $70
DEF RELAY_ARROW_PAL EQU 7
DEF RELAY_ARROW_X EQU 76 ; center the 16-pixel sprite under the title's space
DEF RELAY_ARROW_Y EQU 35
DEF RELAY_START_X EQU 18
DEF RELAY_FINAL_X EQU 98
DEF RELAY_FIRST_TURN EQU 52
DEF RELAY_BACKTRACK_FRAMES EQU 40
DEF RELAY_SECOND_TURN EQU RELAY_FIRST_TURN + RELAY_BACKTRACK_FRAMES
DEF RELAY_WALK_FRAMES EQU RELAY_FINAL_X - RELAY_START_X + 2 * RELAY_BACKTRACK_FRAMES
DEF RELAY_BALL_OFFSET EQU 12
DEF RELAY_HANDOFF_FRAMES EQU 20

ExpRelayAnimation::
; b = donor party slot, c = recipient party slot.
	ldh a, [hOAMUpdate]
	push af
	push bc
	call WaitSFX
	call FadeToMenu
	xor a
	ld [wExpRelayStaticActive], a
	call DisableLCD
	; DisableLCD masks the VBlank that would advance the music here.
	call UpdateSound
	farcall _StartSoundKeepalive
	xor a
	ldh [rVBK], a
	call ClearScreen
	farcall _PollSoundKeepalive
	farcall LoadMobilePichuGFX
	farcall _PollSoundKeepalive
	pop bc
	call .DrawScreen
	call .LoadPalettes
	xor a
	call .DrawFrame
	farcall _StopSoundKeepalive
	call EnableLCD
	xor a
	ldh [hOAMUpdate], a
	farcall CommitTilemapAndAttrmap
	farcall MenuFadeIn
	ld c, 10
	call DelayFrames

	xor a
.animate
	push af
	call .DrawFrame
	call DelayFrame
	pop af
	inc a
	cp RELAY_WALK_FRAMES
	call z, .ThrowSound
	cp RELAY_WALK_FRAMES + RELAY_HANDOFF_FRAMES
	jr c, .animate
	ld c, 10
	call DelayFrames

	farcall FadeOutMenuScreen
	call ExitMenu
	call ReturnToMapWithSpeechTextbox
	pop af
	ldh [hOAMUpdate], a
	ret

.ThrowSound:
	; Shadow Ball uses this sound when the projectile launches.
	ld de, SFX_SLUDGE_BOMB
	jp PlaySFX

.DrawScreen:
	push bc
	ld a, b
	ld e, 0
	ld hl, vTiles0 tile RELAY_DONOR_TILES
	call .LoadIcon
	pop bc
	ld a, c
	ld e, 1
	ld hl, vTiles0 tile RELAY_RECIPIENT_TILES
	call .LoadIcon
	ld hl, .IconOAM
	ld de, wVirtualOAMSprite00
	ld bc, .IconOAMEnd - .IconOAM
	call CopyBytes
	ld de, .ArrowGFX
	ld hl, vTiles0 tile RELAY_ARROW_TILE
	lb bc, BANK(.ArrowGFX), (.ArrowGFXEnd - .ArrowGFX) / LEN_2BPP_TILE
	call Get2bpp
	ld hl, .ArrowOAM
	ld de, wVirtualOAMSprite35
	ld bc, .ArrowOAMEnd - .ArrowOAM
	call CopyBytes

	; Two background colors set off the party icons and the animation area.
	hlcoord 0, 0, wAttrMap
	ld bc, 4 * SCREEN_WIDTH
	xor a
	call ByteFill
	hlcoord 0, 4, wAttrMap
	ld bc, 9 * SCREEN_WIDTH
	ld a, 1
	call ByteFill
	hlcoord 5, 1
	ld de, .Title
	call PlaceString

	hlcoord 0, 13
	lb bc, 3, 18
	call Textbox
	hlcoord 1, 15
	ld de, .Status
	jp PlaceString

.LoadIcon:
; a = party slot, e = OBJ palette, hl = VRAM destination.
	push hl
	push de
	push af
	ld hl, wPartyMon1DVs
	call GetPartyLocation
	push hl
	predef GetUnownLetter ; for GetMenuIconPointer
	pop bc
	pop af
	ld hl, wPartySpecies
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	pop de
	ld d, a
	push af
	farcall LoadMonMenuIconPal
	pop af
	farcall_a GetMenuIconPointer
	ld d, h
	ld e, l
	pop hl
	ld c, 2 * RELAY_ICON_FRAME_TILES
	jp Get2bpp

.LoadPalettes:
	ld hl, .BackdropPals
	ld de, wBGPals1
	ld bc, 2 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ld hl, .TextboxPal
	ld de, wBGPals1 palette PAL_BG_TEXT
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ld hl, MobilePichuOBPals
	ld de, wOBPals1 palette 2
	ld bc, 6 palettes
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld a, BANK(MobilePichuOBPals)
	call FarCopyBytes
	ld hl, .ArrowPalette
	ld de, wOBPals1 palette RELAY_ARROW_PAL
	ld bc, 1 palettes
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ret

.DrawFrame:
; Keep the icons and arrow in place while clearing Pichu and the ball.
	push af
	call .UpdateIcons
	pop af
	push af
	call .BounceArrow
	pop af
	push af
	ld hl, wVirtualOAMSprite08
	ld bc, wVirtualOAMSprite35 - wVirtualOAMSprite08
	xor a
	call ByteFill
	pop af
	push af
	cp RELAY_WALK_FRAMES
	jr nc, .cheer
	call .WalkPosition
	ld d, a
	pop af
	push af
	rrca
	rrca
	and $3
	add d
	jr .pichu
.cheer
	ld c, RELAY_FINAL_X
	ld a, $1b ; ears up at the handoff
.pichu
	ld b, 86
	ld de, wVirtualOAMSprite08
	farcall_a DrawMobilePichuFrame
	pop af
	push af
	ld b, 68
	cp RELAY_WALK_FRAMES
	jr nc, .handoff
	call .WalkPosition
	ld a, c
	add RELAY_BALL_OFFSET
	ld c, a
	jr .ball_frame
.handoff
	; Float the ball from Pichu up to the recipient's side of the header.
	sub RELAY_WALK_FRAMES
	ld d, a
	ld a, b
	sub d
	ld b, a
	ld a, d
	srl a
	add d
	add RELAY_FINAL_X + RELAY_BALL_OFFSET
	ld c, a
.ball_frame
	pop af
	rrca
	rrca
	rrca
	and $7
	ld hl, .BallFrames
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	ld de, wVirtualOAMSprite26
	farcall_a DrawMobilePichuFrame
	ret

.WalkPosition:
; a = elapsed walk frames. Return x in c and the facing's first cel in a.
	cp RELAY_FIRST_TURN
	jr c, .right
	cp RELAY_SECOND_TURN
	jr nc, .final_run
	cpl
	inc a
	add RELAY_START_X + 2 * RELAY_FIRST_TURN
	ld c, a
	xor a ; left-facing walk cycle
	ret
.final_run
	sub 2 * RELAY_BACKTRACK_FRAMES
.right
	add RELAY_START_X
	ld c, a
	ld a, $04 ; right-facing walk cycle
	ret

.UpdateIcons:
	and $10 ; alternate the two native icon frames every 16 ticks
	rrca
	rrca
	add RELAY_DONOR_TILES
	ld hl, wVirtualOAMSprite00TileID
	ld de, SPRITEOAMSTRUCT_LENGTH
	call .WriteIconTiles
	add RELAY_RECIPIENT_TILES - RELAY_DONOR_TILES - RELAY_ICON_FRAME_TILES
.WriteIconTiles:
	ld b, RELAY_ICON_FRAME_TILES
.icon_tile
	ld [hl], a
	inc a
	add hl, de
	dec b
	jr nz, .icon_tile
	ret

.BounceArrow:
	rrca
	rrca
	and $f ; one bounce step every four ticks
	ld e, a
	ld d, 0
	ld hl, .ArrowHeights
	add hl, de
	ld a, [hl]
	add RELAY_ARROW_Y
	ld [wVirtualOAMSprite35YCoord], a
	ld [wVirtualOAMSprite36YCoord], a
	add 8
	ld [wVirtualOAMSprite37YCoord], a
	ld [wVirtualOAMSprite38YCoord], a
	ret

.IconOAM:
	; y, x, tile, palette (the menu icons are stored in row order)
	db 24, 20, RELAY_DONOR_TILES + 0, 0
	db 24, 28, RELAY_DONOR_TILES + 1, 0
	db 32, 20, RELAY_DONOR_TILES + 2, 0
	db 32, 28, RELAY_DONOR_TILES + 3, 0
	db 24, 140, RELAY_RECIPIENT_TILES + 0, 1
	db 24, 148, RELAY_RECIPIENT_TILES + 1, 1
	db 32, 140, RELAY_RECIPIENT_TILES + 2, 1
	db 32, 148, RELAY_RECIPIENT_TILES + 3, 1
.IconOAMEnd:

.ArrowOAM:
	db RELAY_ARROW_Y,     RELAY_ARROW_X,     RELAY_ARROW_TILE + 0, RELAY_ARROW_PAL
	db RELAY_ARROW_Y,     RELAY_ARROW_X + 8, RELAY_ARROW_TILE + 1, RELAY_ARROW_PAL
	db RELAY_ARROW_Y + 8, RELAY_ARROW_X,     RELAY_ARROW_TILE + 2, RELAY_ARROW_PAL
	db RELAY_ARROW_Y + 8, RELAY_ARROW_X + 8, RELAY_ARROW_TILE + 3, RELAY_ARROW_PAL
.ArrowOAMEnd:

.ArrowHeights:
	; Keep the arrow horizontally centered throughout the hop.
	db 0, 0, 0, -1, -3, -3, -4, -4
	db -3, -2, -1, 0, -1, 0, 0, 0

.ArrowGFX:
	; Four 8x8 tiles in row order.
	dw `00000000
	dw `00000000
	dw `00000000
	dw `00000000
	dw `00000000
	dw `03333333
	dw `31111111
	dw `32222222
	dw `00000000
	dw `00000000
	dw `33000000
	dw `31300000
	dw `31130000
	dw `31113000
	dw `11111300
	dw `22222230
	dw `32222222
	dw `03333333
	dw `00000000
	dw `00000000
	dw `00000000
	dw `00000000
	dw `00000000
	dw `00000000
	dw `22222300
	dw `32223000
	dw `32230000
	dw `32300000
	dw `33000000
	dw `00000000
	dw `00000000
	dw `00000000
.ArrowGFXEnd:

.ArrowPalette:
	RGB 31, 31, 31, 19, 28, 31, 8, 16, 27, 3, 6, 14

.BallFrames:
	; Alternate the white and filled-color cels every eight ticks.
	db $24, $2b, $26, $2c, $28, $2d, $29, $2c

.BackdropPals:
	RGB 28, 30, 31, 21, 25, 30, 10, 16, 22,  4,  7, 13
	RGB 25, 28, 31, 20, 24, 29, 14, 18, 25,  4,  7, 13
.TextboxPal:
	RGB 31, 31, 31, 24, 26, 30, 12, 17, 25,  4,  7, 13

.Title:
	db "STAT RELAY@"
.Status:
	db "Relaying Stat EXP…@"

POPS
