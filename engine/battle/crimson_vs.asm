; VS screen for important trainers. Frame data is built in WRAM bank 6.

DEF CRIMSON_VS_TILES EQU 112
DEF CRIMSON_VS_MAP EQUS "wDecompressScratch + CRIMSON_VS_TILES * 16"
DEF CRIMSON_VS_ATTR EQUS "CRIMSON_VS_MAP + BG_MAP_WIDTH * SCREEN_HEIGHT"
DEF CRIMSON_VS_BYTES EQU CRIMSON_VS_TILES * 16 + 2 * BG_MAP_WIDTH * SCREEN_HEIGHT
DEF CRIMSON_VS_NAMES EQUS "wTileMap + 17 * SCREEN_WIDTH"
DEF CRIMSON_VS_BANK EQUS "wTileMap + 16 * SCREEN_WIDTH"
DEF CRIMSON_VS_SHOWN EQUS "wTileMap + 16 * SCREEN_WIDTH + 1"
DEF CRIMSON_VS_PAL EQUS "wTileMap + 16 * SCREEN_WIDTH + 2" ; raise palettes with the next map commit
DEF CRIMSON_VS_STAMP EQUS "wTileMap + 16 * SCREEN_WIDTH + 3" ; hVBlankCounter at the last commit
; Bank-1 tiles 0-$76: player and opponent pictures, 20 name glyphs, a blank.
DEF CRIMSON_VS_PORTRAITS EQU 2 * 7 * 7 + 21
; The loop frames repeat through the final hold and the white fade.
; A frame takes 4 VBlanks, with a fade step every 2.
DEF CRIMSON_VS_LOOP_HOLD EQU 7 ; loop frames shown before the fade starts
DEF CRIMSON_VS_FADE_STEPS EQU 12

CrimsonVSWillPlay::
; Carry if this battle opens with the VS screen.
	ldh a, [hCGB]
	and a
	ret z
	ldh a, [rKEY1]
	bit 7, a
	ret z
	ld a, [wLinkMode]
	and a
	ret nz
	ld a, [wInBattleTowerBattle]
	and a
	ret nz
	farcall CheckBattleScene
	ccf
	ret nc
	jp CrimsonVSIsBoss

CrimsonVSFlash::
; For VS battles: flash as usual and return carry to skip the transition.
	call CrimsonVSWillPlay
	ret nc
	ld a, [wTimeOfDayPalset]
	cp DARKNESS_PALSET ; dark caves never flash, as in the native transition
	jr z, .done
	ld c, 3
.flash
	ld hl, .pals
	ld b, .pals_end - .pals
.step
	ld a, [hli]
	ld [wBGP], a
	push bc
	push hl
	call DmgToCgbBGPals
	ld c, 2 ; same speed as the usual jumptable
	call DelayFrames
	pop hl
	pop bc
	dec b
	jr nz, .step
	dec c
	jr nz, .flash
.done
	scf
	ret

.pals
; Same steps as StartTrainerBattle_Flash.pals (engine/battle/battle_transition.asm).
	dc 3, 3, 2, 1
	dc 3, 3, 3, 2
	dc 3, 3, 3, 3
	dc 3, 3, 3, 2
	dc 3, 3, 2, 1
	dc 3, 2, 1, 0
	dc 2, 1, 0, 0
	dc 1, 0, 0, 0
	dc 0, 0, 0, 0
	dc 1, 0, 0, 0
	dc 2, 1, 0, 0
	dc 3, 2, 1, 0
.pals_end

CrimsonVSIntro::
	call CrimsonVSWillPlay
	ret nc

	ldh a, [rSVBK]
	push af
	ldh a, [rVBK]
	push af
	ld a, [wTrainerClass]
	push af
	ldh a, [hLCDCPointer]
	push af
	ldh a, [rLCDC]
	push af
	xor a
	ldh [hLCDCPointer], a
	ldh [hBGMapMode], a
	ldh [hSCX], a
	ldh [hSCY], a
	ldh [rSCX], a
	ldh [rSCY], a
	ld a, SCREEN_HEIGHT_PX
	ldh [hWY], a
	ldh [rWY], a
	call ClearSprites
	; Keep the LCD on, as turning it off would flash white. BG colors are black,
	; so loading stays hidden.
	ld hl, rLCDC
	res rLCDC_SPRITES_ENABLE, [hl]
	res rLCDC_WINDOW_ENABLE, [hl]
	res rLCDC_BG_TILEMAP, [hl]
	res rLCDC_TILE_DATA, [hl] ; signed tiles rooted at $9000
	call CrimsonVSLoadPictures
	ld a, 1
	ldh [rSVBK], a
	call CrimsonVSPrepareNames
	call CrimsonVSUploadPortraits
	call CrimsonVSLoadPalettes
	xor a
	ld [CRIMSON_VS_BANK], a
	ld [CRIMSON_VS_SHOWN], a
	ld [CRIMSON_VS_PAL], a
	ld hl, CrimsonVSFrames
.next
	call CrimsonVSShowFrame
	jr c, .settled
	push hl
	call DelayFrames
	pop hl
	jr .next

.settled
	; Keep the streaks moving through the final hold and the fade.
	ld hl, CrimsonVSLoopFrames
	call .load_loop
	lb de, CRIMSON_VS_LOOP_HOLD + CRIMSON_VS_FADE_STEPS / 2, CRIMSON_VS_FADE_STEPS ; loop commits, fade steps
.loop
	ld a, d
	cp CRIMSON_VS_FADE_STEPS / 2 + 1
	jr nc, .commit_loop
	; Shown together with the new map.
	call .fade_step
	ld a, 1
	ld [CRIMSON_VS_PAL], a
.commit_loop
	push de
	push bc ; c = this frame's hold
	push hl
	call CrimsonVSCommit
	ldh a, [hVBlankCounter]
	ld [CRIMSON_VS_STAMP], a
	pop hl
	pop bc
	pop de
	; The frame's second fade step, two frames later.
	ld a, d
	cp CRIMSON_VS_FADE_STEPS / 2 + 1
	call c, .fade_step
	push de
	push bc
	call .load_loop ; prefetch the next loop frame while this one shows
	pop bc
	pop de
	push bc
	ld c, 1
	call .wait
	pop bc
	ld a, d
	cp CRIMSON_VS_FADE_STEPS / 2 + 1
	jr nc, .no_step
	ld a, 1
	ldh [hCGBPalUpdate], a
.no_step
	call .wait ; until the frame's hold has elapsed
	dec d
	jr nz, .loop
	; Hold white for one more frame, like the usual fade.
	call DelayFrame
	jr .white

.fade_step
; One interpolated step toward white; e = steps remaining (decremented).
	push bc
	push de
	push hl
	ld c, e
	farcall CrimsonVSFadeStep
	pop hl
	pop de
	pop bc
	dec e
	ret

.wait
; Wait until c VBlanks have passed since the last commit.
	push hl
.wait_frame
	ld a, [CRIMSON_VS_STAMP]
	ld l, a
	ldh a, [hVBlankCounter]
	sub l
	cp c
	jr nc, .waited
	call DelayFrame
	jr .wait_frame
.waited
	pop hl
	ret

.load_loop
; hl = loop descriptor: prefetch it (wrapping at the end); c = its hold time.
	call CrimsonVSLoadFrame
	ret nc
	ld hl, CrimsonVSLoopFrames
	jr .load_loop

.white
	call DisableLCD
	; Remove bank-1 portrait attributes before the ordinary battle setup.
	ld a, 1
	ldh [rVBK], a
	ld hl, vBGMap0
	ld bc, 2 * BG_MAP_WIDTH * BG_MAP_HEIGHT
	xor a
	call ByteFill
	xor a
	ldh [rVBK], a
	ld hl, vBGMap0
	ld bc, 2 * BG_MAP_WIDTH * BG_MAP_HEIGHT
	ld a, ' '
	call ByteFill
	pop af
	res rLCDC_ENABLE, a
	ldh [rLCDC], a
	call EnableLCD
	pop af
	ldh [hLCDCPointer], a
	ld a, 1
	ldh [rSVBK], a
	pop af
	ld [wTrainerClass], a
	pop af
	ldh [rVBK], a
	pop af
	ldh [rSVBK], a
	ret

CrimsonVSShowFrame:
; hl = frame. Shows it and plays its sound. Returns hl = next frame, c = hold
; time, or carry at the end.
	call CrimsonVSLoadFrame
	ret c
	push bc
	push hl
	call CrimsonVSCommit
	ld a, [CRIMSON_VS_SHOWN]
	and a
	jr nz, .shown
	; Reveal the palettes only once the first frame's maps are in place.
	inc a
	ld [CRIMSON_VS_SHOWN], a
	call DelayFrame
	ld a, 1
	ldh [hCGBPalUpdate], a
.shown
	pop hl
	pop bc
	push bc
	push hl
	call CrimsonVSSound
	pop hl
	pop bc
	and a
	ret

CrimsonVSLoadFrame:
; hl = frame. Copies it to WRAM bank 6. Returns hl = next frame, c = hold
; time, b = flags, or carry at the end.
	ld a, [hli]
	cp -1
	jr nz, .frame
	scf
	ret
.frame
	push af
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld c, a ; visible hold time
	ld a, [hli]
	ld b, a ; bit 0: names; bits 1-2: sounds
	push hl
	push bc
	ld h, d
	ld l, e
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	pop bc
	pop de ; next descriptor
	pop af ; graphics bank
	push de
	push bc
	ld de, wDecompressScratch
	ld bc, CRIMSON_VS_BYTES
	call FarCopyBytes
	pop bc
	push bc
	bit 0, b
	jr z, .loaded
	ld hl, CRIMSON_VS_NAMES
	ld de, CRIMSON_VS_MAP + 14 * BG_MAP_WIDTH
	ld bc, SCREEN_WIDTH
	call CopyBytes
.loaded
	pop bc
	pop hl
	and a
	ret

CrimsonVSIsBoss:
; IsGymLeader covers all leaders, the Elite Four, Red, Blue and Green.
	ld a, [wOtherTrainerClass]
	and a
	ret z
	farcall IsGymLeader
	ret c
	ld a, [wOtherTrainerClass]
	ld hl, .classes
	ld de, 1
	jp IsInArray
.classes
	db RIVAL1
	db RIVAL2
	db RIVAL3
	db CRYSTAL
	db CRYSTAL2
	db CRYSTAL3
	db PROTON
	db PETREL
	db PETREL_DIRECTOR ; Petrel disguised as the Radio Tower director
	db ARIANA
	db ARCHER
	db EXECUTIVEM
	db EXECUTIVEF
	db MYSTICALMAN ; Eusine
	db AGATHA ; unused League class, kept in case she returns
	db -1

CrimsonVSSound:
; Only play them if the music isn't using the noise channel.
	ld a, [wChannel4Flags1]
	bit SOUND_CHANNEL_ON, a
	ret nz
	bit 1, b
	ld de, SFX_CRIMSON_VS_LOCK
	jp nz, PlaySFX
	bit 2, b
	ld de, SFX_CRIMSON_VS_FORM
	jp nz, PlaySFX
	ret

CrimsonVSLoadPictures:
; Gather both portraits in WRAM bank 6. The IDs are in bank 1, so read them
; first.
	ldh a, [rSVBK]
	push af
	ld a, 1
	ldh [rSVBK], a
	ld hl, GoldPic
	ld b, BANK(GoldPic)
	ld a, [wPlayerSpriteSetupFlags]
	bit PLAYERSPRITESETUP_FEMALE_TO_MALE_F, a
	jr nz, .player
	ld a, [wPlayerGender]
	cp PLAYERGENDER_MINT
	jr nz, .mark
	ld hl, MintPic
	ld b, BANK(MintPic)
	jr .player
.mark
	cp PLAYERGENDER_MARK
	jr nz, .lyra
	ld hl, MarkPic
	ld b, BANK(MarkPic)
	jr .player
.lyra
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .player
	ld hl, LyraPic
	ld b, BANK(LyraPic)
.player
	push hl
	push bc
	ld a, [wOtherTrainerClass]
	ld [wTrainerClass], a
	dec a
	ld hl, TrainerPicPointers
	ld bc, 3
	call AddNTimes
	ld a, BANK(TrainerPicPointers)
	call GetFarByte
	push af
	inc hl
	ld a, BANK(TrainerPicPointers)
	call GetFarHalfword
	push hl
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld hl, wDecompressScratch
	ld bc, CRIMSON_VS_PORTRAITS tiles
	xor a
	call ByteFill
	pop hl
	pop af
	ld de, wDecompressScratch tile 7 * 7
	call FarDecompress
	pop bc
	pop hl
	ld a, b
	ld de, wDecompressScratch
	ld bc, 7 * 7 tiles
	call FarCopyBytes
	xor a
	ldh [hBGMapMode], a
	pop af
	ldh [rSVBK], a
	ret

CrimsonVSUploadPortraits:
; Upload the portraits with two DMAs, each in its own VBlank.
	ldh a, [rSVBK]
	push af
	ldh a, [rVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld a, 1
	ldh [rVBK], a
	ld hl, wDecompressScratch
	ld de, vTiles2
	ld b, 64
	call .dma
	ld hl, wDecompressScratch tile 64
	ld de, vTiles2 tile 64
	ld b, CRIMSON_VS_PORTRAITS - 64
	call .dma
	pop af
	ldh [rVBK], a
	pop af
	ldh [rSVBK], a
	ret

.dma
; hl = source, de = VRAM destination, b = tiles (at most 64 per VBlank).
	ldh a, [rLCDC]
	bit rLCDC_ENABLE, a
	jr z, .start
	di
.visible
	ldh a, [rLY]
	cp LY_VBLANK
	jr nc, .visible
.vblank
	ldh a, [rLY]
	cp LY_VBLANK
	jr c, .vblank
	call .start
	ei
	ret

.start
	ld a, h
	ldh [rHDMA1], a
	ld a, l
	ldh [rHDMA2], a
	ld a, d
	and $1f
	ldh [rHDMA3], a
	ld a, e
	ldh [rHDMA4], a
	ld a, b
	dec a
	ldh [rHDMA5], a
	ret

CrimsonVSLoadPalettes:
	xor a
	farcall_a GetPlayerOrMonPalettePointer
	push hl
	ld a, [wOtherTrainerClass]
	farcall_a GetTrainerPalettePointer
	push hl
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, CrimsonVSPalettes
	ld de, wBGPals1
	ld bc, 8 palettes
	call CopyBytes
	pop hl
	ld de, wBGPals1 palette 5 + 2
	ld a, BANK(TrainerPalettes)
	ld bc, 4
	call FarCopyBytes
	pop hl
	ld de, wBGPals1 palette 4 + 2
	ld a, BANK(PlayerPalette)
	ld bc, 4
	call FarCopyBytes
	; Keep the exact authored palette indexes, independent of the transition.
	ld hl, wBGPals1
	ld de, wBGPals2
	ld bc, 8 palettes
	call CopyBytes
	; CrimsonVSIntro requests the upload once the first frame is committed.
	ret

CrimsonVSPrepareNames:
; Name map row in wTileMap; each glyph goes into the WRAM6 portrait buffer.
	ld hl, CRIMSON_VS_NAMES
	ld bc, SCREEN_WIDTH
	ld a, $76
	call ByteFill
	ld de, wPlayerName
	ld c, PLAYER_NAME_LENGTH - 1
	call .length
	ld b, 0
	call .position
	call .draw
	ld a, [wOtherTrainerClass]
	cp RIVAL1
	jr z, .rival
	cp RIVAL2
	jr z, .rival
	cp RIVAL3
	jr z, .rival
	ld c, a
	ld a, [wOtherTrainerID]
	ld b, a
	farcall GetTrainerName
	ld de, wStringBuffer1
	jr .opponent
.rival
	ld de, wRivalName
.opponent
	ld c, 10
	call .length
	ld b, 13
	call .position
	jp .draw
.length
	; Keep the player's own capitalization.
	push de
	ld b, c
	ld c, 0
.count
	ld a, [de]
	cp '@'
	jr z, .counted
	inc de
	inc c
	ld a, c
	cp b
	jr c, .count
.counted
	pop de
	ret
.position
	; Center names under the portraits. Long ones may extend inward.
	ld a, 7
	sub c
	sra a
	add b
	ld b, a
	ld a, SCREEN_WIDTH
	sub c
	cp b
	jr nc, .positioned
	ld b, a
.positioned
	push de
	ld e, b
	ld d, 0
	ld hl, CRIMSON_VS_NAMES
	add hl, de
	pop de
	ret
.draw
	ld a, c
	and a
	ret z
.letter
	ld a, [de]
	cp '@'
	ret z
	push bc
	push de
	push hl
	push af
	; Each name position has its own glyph tile.
	ld a, l
	sub LOW(CRIMSON_VS_NAMES)
	add $62
	ld [hl], a
	ld l, a
	ld h, 0
rept 4
	add hl, hl
endr
	ld bc, wDecompressScratch
	add hl, bc
	pop af
	call CrimsonVSLoadNameGlyph
	pop hl
	pop de
	pop bc
	inc hl
	inc de
	dec c
	jr nz, .letter
	ret

CrimsonVSLoadNameGlyph:
; a = actual game character; hl = its tile in the WRAM6 portrait buffer.
	sub $80
	ret c ; spaces keep the zeroed tile
	push hl
	ld l, a
	ld h, 0
rept 4
	add hl, hl
endr
	ld de, CrimsonVSFont
	add hl, de
	pop de
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressScratch)
	ldh [rSVBK], a
	ld bc, 1 tiles
	call CopyBytes ; CrimsonVSFont shares this ROM bank
	pop af
	ldh [rSVBK], a
	ret

CrimsonVSCommit:
; Double-buffered: tiles go to the hidden VRAM bank, then both maps switch in
; one VBlank.
	ld a, [CRIMSON_VS_BANK]
	xor 1
	ld [CRIMSON_VS_BANK], a
	ldh [rVBK], a
	and a
	jr z, .upload
	ld hl, CRIMSON_VS_ATTR
	ld bc, BG_MAP_WIDTH * SCREEN_HEIGHT
.attributes
	bit 3, [hl] ; portraits and name glyphs always remain in bank 1
	jr nz, .keep
	set 3, [hl]
.keep
	inc hl
	dec bc
	ld a, b
	or c
	jr nz, .attributes
.upload
	ld a, HIGH(wDecompressScratch)
	ldh [rHDMA1], a
	ld a, LOW(wDecompressScratch)
	ldh [rHDMA2], a
	ld a, $08
	ldh [rHDMA3], a
	xor a
	ldh [rHDMA4], a
	ld a, CRIMSON_VS_TILES - 1
	ldh [hDMATransfer], a
.wait
	call DelayFrame
	ldh a, [hDMATransfer]
	and a
	jr nz, .wait
	di
	; The fade palettes fit in the same VBlank as the maps.
	ld a, [CRIMSON_VS_PAL]
	and a
	jr z, .visible
	ldh [hCGBPalUpdate], a
	xor a
	ld [CRIMSON_VS_PAL], a
.visible
	ldh a, [rLY]
	cp LY_VBLANK
	jr nc, .visible
.vblank
	ldh a, [rLY]
	cp LY_VBLANK
	jr c, .vblank
	xor a
	ldh [rVBK], a
	ld hl, CRIMSON_VS_MAP
	ld de, vBGMap0
	ld b, 35
	call .dma
	ld a, 1
	ldh [rVBK], a
	ld hl, CRIMSON_VS_ATTR
	ld de, vBGMap0
	ld b, 35
	call .dma
	xor a
	ldh [rVBK], a
.complete
	ei
	ret
.dma
	ld a, h
	ldh [rHDMA1], a
	ld a, l
	ldh [rHDMA2], a
	ld a, d
	and $1f
	ldh [rHDMA3], a
	ld a, e
	ldh [rHDMA4], a
	ld a, b
	ldh [rHDMA5], a
	ret

; Arena, gunmetal, generated ruby palettes 2/3/6/7 and portrait templates 4/5.
INCLUDE "gfx/battle_vs/palettes.asm"

CrimsonVSFont: INCBIN "gfx/battle_vs/font.bin"
INCLUDE "gfx/battle_vs/frames.asm"
