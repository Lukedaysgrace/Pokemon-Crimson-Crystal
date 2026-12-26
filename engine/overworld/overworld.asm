GetEmote2bpp:
	ld a, $1
	ldh [rVBK], a
	call Get2bpp
	xor a
	ldh [rVBK], a
	ret

_ReplacePlayerSprite::
	call GetPlayerSprite
	call SetPlayerSpritePalette
	ld a, [wUsedSprites]
	ldh [hUsedSpriteIndex], a
	ld a, [wUsedSprites + 1]
	ldh [hUsedSpriteTile], a
	; HDMA copies the tiles in one go, without freezing the overworld.
	ld hl, wSpriteFlags
	bit SPRITEFLAGS_FAST_TRANSFER_F, [hl]
	push af
	set SPRITEFLAGS_FAST_TRANSFER_F, [hl]
	call GetUsedSprite
	pop af
	jr nz, .keep_fast
	ld hl, wSpriteFlags
	res SPRITEFLAGS_FAST_TRANSFER_F, [hl]
.keep_fast
	jp UpdateSprites

SetPlayerSpritePalette:
	ld a, [wPlayerSprite]
	call GetSpritePalette
	ld c, a
	or PAL_NPC_RED
	swap a
	and $f0
	ld d, a
	ld hl, wMapObjects + MAPOBJECT_COLOR
	ld a, [hl]
	and $f
	or d
	ld [hl], a
	ld hl, wPlayerStruct + OBJECT_PALETTE
	ld a, [hl]
	and $ff ^ PALETTE_MASK
	or c
	ld [hl], a
	ret

Function14146: ; mobile
	ld hl, wSpriteFlags
	ld a, [hl]
	push af
	res 7, [hl]
	set 6, [hl]
	call LoadUsedSpritesGFX
	pop af
	ld [wSpriteFlags], a
	ret

Function14157: ; mobile
	ld hl, wSpriteFlags
	ld a, [hl]
	push af
	set 7, [hl]
	res 6, [hl]
	call LoadUsedSpritesGFX
	pop af
	ld [wSpriteFlags], a
	ret

RefreshSprites::
	call .Refresh
	call LoadUsedSpritesGFX
	ret

.Refresh:
	xor a
	ld bc, wUsedSpritesEnd - wUsedSprites
	ld hl, wUsedSprites
	call ByteFill
	call GetPlayerSprite
	call AddMapSprites
	call LoadAndSortSprites
	ret

GetPlayerSprite:
; Get Gold or Lyra's sprite.
	ld hl, GoldStateSprites
	ld a, [wPlayerSpriteSetupFlags]
	bit PLAYERSPRITESETUP_FEMALE_TO_MALE_F, a
	jr nz, .go
	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .go
	ld hl, LyraStateSprites

.go
	ld a, [wPlayerState]
	ld c, a
.loop
	ld a, [hli]
	cp c
	jr z, .good
	inc hl
	cp -1
	jr nz, .loop

; Any player state not in the array defaults to Gold's sprite.
	xor a ; ld a, PLAYER_NORMAL
	ld [wPlayerState], a
	ld a, SPRITE_GOLD
	jr .finish

.good
	ld a, [hl]

.finish
	ld [wUsedSprites + 0], a
	ld [wPlayerSprite], a
	ld [wPlayerObjectSprite], a
	ret

INCLUDE "data/sprites/player_sprites.asm"

AddMapSprites:
	farcall FollowerReserveSprite
	; Select the saved contest roster before reserving space for its graphics.
	farcall FishingContestSetMapSprites
	ld a, [wMapGroup]
	cp GROUP_OLIVINE_FISHING_COVE
	jr nz, .environment
	ld a, [wMapNumber]
	cp MAP_OLIVINE_FISHING_COVE
	jr z, .map_objects
.environment
	call GetMapEnvironment
	call CheckOutdoorMap
	jr z, .outdoor
.map_objects
	; The cove's contestants vary, so load sprites as on an indoor map.
	call AddIndoorSprites
	ret

.outdoor
	call AddOutdoorSprites
	ret

AddIndoorSprites:
	ld hl, wMap1ObjectSprite
	ld a, 1
.loop
	push af
	ld a, [hl]
	and a
	jr z, .skip
	cp SPRITE_GAMBLER
	jr nz, .add
	; Keep both poses loaded so the live object can switch without reloading graphics.
	call AddSpriteGFX
	ld a, SPRITE_GAMBLER_ASLEEP
.add
	call AddSpriteGFX
.skip
	ld de, OBJECT_LENGTH
	add hl, de
	pop af
	inc a
	cp NUM_OBJECTS
	jr nz, .loop
	ret

AddOutdoorSprites:
	ld a, [wMapGroup]
	dec a
	ld c, a
	ld b, 0
	ld hl, OutdoorSprites
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld c, MAX_OUTDOOR_SPRITES
.loop
	push bc
	ld a, [hli]
	call AddSpriteGFX
	pop bc
	dec c
	jr nz, .loop
	ret

LoadUsedSpritesGFX:
	ld a, MAPCALLBACK_SPRITES
	call RunMapCallback
	call GetUsedSprites
	call .LoadMiscTiles
	farcall RefreshObjectSpriteTiles
	ret

.LoadMiscTiles:
	ld a, [wSpriteFlags]
	bit 6, a
	ret nz

	ld c, EMOTE_SHADOW
	call LoadEmote
	call GetMapEnvironment
	call CheckOutdoorMap
	jr z, .outdoor
	ld c, EMOTE_BOULDER_DUST
	jr .load_emote

.outdoor
; Grass uses tile $fe, puddles $ff and boulder dust both, so no map can have
; Strength boulders and puddles.
	ld c, EMOTE_GRASS_RUSTLE
	call LoadEmote
	ld c, EMOTE_PUDDLE_SPLASH
.load_emote
	jp LoadEmote

SafeGetSprite:
	push hl
	call GetSprite
	pop hl
	ret

GetSprite:
	cp SPRITE_FOLLOWER
	jr z, .follower
	call GetMonSprite
	ret c
	call GetCustomPlayerSprite
	ret c
	ld c, a
	ld a, [wMapGroup]
	cp GROUP_TCG_ROCK_CLUB
	jr nz, .not_card_club
	farcall GetCardClubSprite
	ret c
.not_card_club
	ld a, c

	call GetNPCSpriteData
	; load the address into de
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	; load the length into c
	ld a, [hli]
	swap a
	and a
	jr nz, .length_loaded
	ld a, 16 ; size byte 0 encodes a full 256-byte sprite sheet
.length_loaded
	ld c, a
	; load the sprite bank into both b and h
	ld b, [hl]
	ld a, [hli]
	; load the sprite type into l
	ld l, [hl]
	ld h, a
	ret

.follower
	farcall GetFollowerSprite
	ret

GetNPCSpriteData:
	; Keep the Gen 1 sheets local to these two rooms without allocating
	; additional global sprite IDs.
	ld c, a
	ld a, [wMapGroup]
	cp GROUP_CELADON_HOTEL
	jr nz, .standard
	ld a, [wMapNumber]
	cp MAP_CELADON_HOTEL
	jr z, .hotel
	cp MAP_CELADON_HOTEL_KITCHEN
	jr z, .hotel_kitchen
	cp MAP_CELADON_CHIEF_HOUSE
	jr nz, .standard
	ld a, c
	ld hl, CeladonRocketSpriteData
	cp SPRITE_ROCKET
	ret z
	jr .standard

.hotel
	ld a, c
	ld hl, CeladonReceptionistSpriteData
	cp SPRITE_RECEPTIONIST
	ret z
	ld hl, CeladonBeautySpriteData
	cp SPRITE_BUENA
	ret z
	ld hl, CeladonSuperNerdSpriteData
	cp SPRITE_SUPER_NERD
	ret z
	jr .standard

.hotel_kitchen
	ld a, c
	ld hl, HotelChefSpriteData
	cp SPRITE_CLERK
	ret z
	ld hl, HotelWaitressSpriteData
	cp SPRITE_LASS
	ret z

.standard
	ld a, c
	ld hl, MunchlaxSpriteData
	cp SPRITE_MUNCHLAX
	ret z
	sub SPRITE_GAMBLER
	ld hl, ExtendedNPCSprites
	cp SPRITE_EXTENDED_NPC_END - SPRITE_GAMBLER
	jr c, .index
	add SPRITE_GAMBLER - 1
	ld hl, OverworldSprites
.index
	ld c, a
	ld b, 0
	ld a, NUM_SPRITEDATA_FIELDS
	jp AddNTimes

GetCustomPlayerSprite:
; Mark and Mint use the default male and female sprite IDs with their own
; graphics. Return carry and the graphics if a is one of those sprites.
	ld d, a
	ld a, [wPlayerGender]
	ld hl, .Mark
	cp PLAYERGENDER_MARK
	jr z, .loop
	ld hl, .Mint
	cp PLAYERGENDER_MINT
	jr nz, .default
.loop
	ld a, [hli]
	cp -1
	jr z, .default
	cp d
	jr z, .found
	inc hl
	inc hl
	inc hl
	jr .loop

.default
	ld a, d
	and a
	ret

.found
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ld h, b
	ld c, 12
	ld l, WALKING_SPRITE
	scf
	ret

.Mark:
	db SPRITE_GOLD
	dba MarkSpriteGFX
	db SPRITE_GOLD_BIKE
	dba MarkBikeSpriteGFX
	db SPRITE_GOLD_SURF
	dba MarkSurfSpriteGFX
	db SPRITE_GOLD_SKATEBOARD
	dba MarkSkateboardSpriteGFX
	db -1

.Mint:
	db SPRITE_LYRA
	dba MintSpriteGFX
	db SPRITE_LYRA_BIKE
	dba MintBikeSpriteGFX
	db SPRITE_LYRA_SURF
	dba MintSurfSpriteGFX
	db SPRITE_LYRA_SKATEBOARD
	dba MintSkateboardSpriteGFX
	db -1

GetMonSprite:
; Return carry if a monster sprite was loaded.

	cp SPRITE_MUNCHLAX
	jr z, .Normal
	cp SPRITE_GAMBLER
	jr c, .CheckPokemon
	cp SPRITE_EXTENDED_NPC_END
	jr c, .Normal
.CheckPokemon:
	cp SPRITE_POKEMON
	jr c, .Normal
	cp SPRITE_DAY_CARE_MON_1
	jr z, .BreedMon1
	cp SPRITE_DAY_CARE_MON_2
	jr z, .BreedMon2
	cp SPRITE_VARS
	jr nc, .Variable
	jr .Icon

.Normal:
	and a
	ret

.Icon:
	sub SPRITE_POKEMON
	ld e, a
	ld d, 0
	ld hl, SpriteMons
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call GetPokemonIDFromIndex
	jr .Mon

.BreedMon1
	ld a, [wBreedMon1Species]
	jr .Mon

.BreedMon2
	ld a, [wBreedMon2Species]

.Mon:
	ld e, a
	and a
	jr z, .NoBreedmon

	farcall LoadOverworldMonIcon

	ld l, MON_ICON_SPRITE
	ld h, 0
	scf
	ret

.Variable:
	sub SPRITE_VARS
	ld e, a
	ld d, 0
	ld hl, wVariableSprites
	add hl, de
	ld a, [hl]
	and a
	jp nz, GetMonSprite

.NoBreedmon:
	ld a, 1
	ld l, 1
	ld h, 0
	and a
	ret

ResolveVariableSprite::
; Return the underlying sprite id without disturbing graphics/object pointers.
; Match GetMonSprite's player fallback for an uninitialized variable.
	cp SPRITE_VARS
	ret c
	push hl
	push de
	sub SPRITE_VARS
	ld e, a
	ld d, 0
	ld hl, wVariableSprites
	add hl, de
	ld a, [hl]
	pop de
	pop hl
	and a
	jr nz, ResolveVariableSprite
	ld a, SPRITE_GOLD
	ret

_DoesSpriteHaveFacings::
; Checks to see whether we can apply a facing to a sprite.
; Carry if it has no second sprite table.
	call ResolveVariableSprite
	cp SPRITE_MUNCHLAX
	ret z
	cp SPRITE_GAMBLER
	jr c, .check_pokemon
	cp SPRITE_EXTENDED_NPC_END
	jr c, .npc
.check_pokemon
	cp SPRITE_POKEMON
	jr nc, .only_down

.npc
	push hl
	push bc
	call GetNPCSpriteData
	ld bc, SPRITEDATA_TYPE
	add hl, bc
	ld a, [hl]
	pop bc
	pop hl
	cp STILL_SPRITE
	jr z, .one_direction
	cp BIG_SPRITE
	jr z, .one_direction
	cp BOAT_SPRITE
	jr nz, .only_down
.one_direction
	scf
	ret

.only_down
	and a
	ret

GetOverworldSpriteType::
; Resolve variable NPCs and return their declared type without touching the
; caller's object/graphics pointers. SpriteMons use two-frame icon animation.
	call ResolveVariableSprite
	cp SPRITE_MUNCHLAX
	jr z, .npc
	cp SPRITE_GAMBLER
	jr c, .check_pokemon
	cp SPRITE_EXTENDED_NPC_END
	jr c, .npc
.check_pokemon
	cp SPRITE_POKEMON
	jr c, .npc
	ld a, MON_ICON_SPRITE
	ret
.npc
	push hl
	push bc
	call GetNPCSpriteData
	ld bc, SPRITEDATA_TYPE
	add hl, bc
	ld a, [hl]
	pop bc
	pop hl
	ret

_GetSpritePalette::
	ld a, c
	call GetMonSprite
	jr c, .is_pokemon
	; a = resolved sprite ID. Keep it in b, as the checks below clobber a.
	ld b, a
	ld a, [wPlayerGender]
	cp PLAYERGENDER_MINT
	jr z, .check_mint
	cp PLAYERGENDER_MARK
	jr nz, .npc_palette
	ld a, c
	cp SPRITE_GOLD
	jr z, .mark
	cp SPRITE_GOLD_BIKE
	jr z, .mark
	cp SPRITE_GOLD_SURF
	jr z, .mark
	cp SPRITE_GOLD_SKATEBOARD
	jr nz, .npc_palette

.mark
	ld c, PAL_OW_RED
	ret

.check_mint
	ld a, c
	cp SPRITE_LYRA
	jr z, .mint
	cp SPRITE_LYRA_BIKE
	jr z, .mint
	cp SPRITE_LYRA_SURF
	jr z, .mint
	cp SPRITE_LYRA_SKATEBOARD
	jr nz, .npc_palette

.mint
	ld c, PAL_OW_BLUE
	ret

.npc_palette
	ld a, b ; the resolved sprite id, NOT c (see above)

	call GetNPCSpriteData
	ld bc, SPRITEDATA_PALETTE
	add hl, bc
	ld c, [hl]
	ret

.is_pokemon
	xor a
	ld c, a
	ret

LoadAndSortSprites:
	call LoadSpriteGFX
	call SortUsedSprites
	call ArrangeUsedSprites
	ret

AddSpriteGFX:
; Add any new sprite ids to a list of graphics to be loaded.
; Return carry if the list is full.

	and a
	ret z

	push hl
	push bc
	ld b, a
	ld hl, wUsedSprites + 2
	ld c, SPRITE_GFX_LIST_CAPACITY - 1
.loop
	ld a, [hl]
	cp b
	jr z, .exists
	and a
	jr z, .new
	inc hl
	inc hl
	dec c
	jr nz, .loop

	pop bc
	pop hl
	scf
	ret

.exists
	pop bc
	pop hl
	and a
	ret

.new
	ld [hl], b
	pop bc
	pop hl
	and a
	ret

LoadSpriteGFX:
	ld hl, wUsedSprites
	ld b, SPRITE_GFX_LIST_CAPACITY
.loop
	ld a, [hli]
	and a
	jr z, .done
	push hl
	call .LoadSprite
	pop hl
	ld [hli], a
	dec b
	jr nz, .loop

.done
	ret

.LoadSprite:
	push bc
	call GetSprite
	pop bc
	ld a, l
	ret

SortUsedSprites:
; Bubble sort by type, keeping the order of sprites of the same type, as the
; sprite lists rely on it.
.pass
	ld hl, wUsedSprites
	ld c, SPRITE_GFX_LIST_CAPACITY - 1
	ld b, 0 ; nothing swapped this pass yet
.loop
	; hl -> id of entry i
	ld a, [hl]
	and a
	jr z, .end_pass
	inc hl
	inc hl ; id of entry i + 1
	ld a, [hl]
	and a
	jr z, .end_pass
	inc hl ; type of entry i + 1
	ld a, [hld] ; a = type of entry i + 1, hl = its ID
	dec hl ; type of entry i
	cp [hl]
	jr nc, .no_swap ; already in order

; Swap the types.
	ld d, [hl]
	ld [hli], a ; hl -> id of entry i + 1
	inc hl
	ld [hl], d
; Swap the ids.
	dec hl
	ld d, [hl] ; id of entry i + 1
	dec hl
	dec hl
	ld a, [hl] ; id of entry i
	ld [hl], d
	inc hl
	inc hl
	ld [hl], a ; hl -> id of entry i + 1
	ld b, 1
	jr .next

.no_swap
	inc hl ; id of entry i + 1
.next
	dec c
	jr nz, .loop

.end_pass
	ld a, b
	and a
	jr nz, .pass
	ret

ArrangeUsedSprites:
; Pack sprites into both VRAM banks: tiles below $80 are in bank 1, the rest
; in bank 0. Each bank has its own cursor.
	ld hl, wUsedSprites
	ld c, SPRITE_GFX_LIST_CAPACITY
	lb de, 0, $80 ; next tile in VRAM bank 1 and 0 (with bit 7 set)
.next_sprite
	ld a, [hli]
	and a
	ret z

	ld a, [hl] ; unarranged sprite type
	call GetSpriteLength
	ld b, a

	; Animated sprites need tile + $80 too, so they must end before WEATHER_TILE.
	ld a, [hl]
	cp STILL_SPRITE
	ld a, d
	jr nc, .try_static_bank1
	add b
	cp WEATHER_TILE - $80
	jr c, .assign_bank1
	jr z, .assign_bank1
	jr .try_bank0

.try_static_bank1
	add b
	cp $80
	jr c, .assign_bank1
	jr nz, .try_bank0

.assign_bank1
	ld [hl], d
	ld d, a
	jr .next

.try_bank0
	; e = 0 means the bank is exactly full.
	ld a, e
	and a
	jr z, .next
	add b
	jr nc, .assign_bank0
	and a
	jr nz, .next ; wrapped past $100
	; An endpoint of exactly $100 is valid; record the start and mark full.
	ld [hl], e
	ld e, a
	jr .next

.assign_bank0
	ld [hl], e
	ld e, a

.next
	; No room, so leave its type here. The loaders check for this.
	inc hl
	dec c
	jr nz, .next_sprite
	ret

GetSpriteLength:
; Return the length of sprite type a in tiles.

	cp WALKING_SPRITE
	jr z, .AnyDirection
	cp STANDING_SPRITE
	jr z, .AnyDirection
	cp STILL_SPRITE
	jr z, .OneDirection
	cp BIG_SPRITE
	jr z, .AnyDirection
	cp MON_ICON_SPRITE
	jr z, .MonIcon
	cp BOAT_SPRITE
	jr z, .Boat

	ld a, 12
	ret

.AnyDirection:
	ld a, 12
	ret

.OneDirection:
	ld a, 4
	ret

.MonIcon:
	ld a, 8
	ret

.Boat:
	ld a, 16
	ret

GetUsedSprites:
	ld hl, wUsedSprites
	ld c, SPRITE_GFX_LIST_CAPACITY

.loop
	ld a, [wSpriteFlags]
	res 5, a
	ld [wSpriteFlags], a

	ld a, [hli]
	and a
	jr z, .done
	ldh [hUsedSpriteIndex], a

	ld a, [hli]
	ldh [hUsedSpriteTile], a

; Skip sprites that got no tiles (this is still their type).
	cp WALKING_SPRITE
	jr c, .load
	cp BOAT_SPRITE + 1
	jr nc, .load
	dec c
	jr nz, .loop
	jr .done

.load
	bit 7, a
	jr z, .dont_set

	ld a, [wSpriteFlags]
	set 5, a ; load VBank0
	ld [wSpriteFlags], a

.dont_set
	push bc
	push hl
	call GetUsedSprite
	; Keep the music playing while the LCD is off.
	farcall _PollSoundKeepalive
	pop hl
	pop bc
	dec c
	jr nz, .loop

.done
	ret

ReloadBank0SpriteFacings::
; Bank 0's second sprite table shares VRAM with the overworld font.
	ld hl, wSpriteFlags
	ld a, [hl]
	push af
	set 7, [hl] ; skip the first facing
	res 6, [hl]
	set 5, [hl] ; load VBank0

	ld hl, wUsedSprites
	ld c, SPRITE_GFX_LIST_CAPACITY
.loop
	ld a, [hli]
	and a
	jr z, .done
	ldh [hUsedSpriteIndex], a
	ld a, [hli]
	bit 7, a
	jr z, .next
	ldh [hUsedSpriteTile], a
	push bc
	push hl
	ldh a, [hUsedSpriteIndex]
	call .IsUsedByCurrentMap
	jr nc, .unused
	call GetUsedSprite
.unused
	pop hl
	pop bc
.next
	dec c
	jr nz, .loop

.done
	pop af
	ld [wSpriteFlags], a
	ret

.IsUsedByCurrentMap:
	ld b, a
	ld hl, wMap1ObjectSprite
	ld c, NUM_OBJECTS - 1
.find
	ld a, [hl]
	cp b
	jr z, .found
	ld de, OBJECT_LENGTH
	add hl, de
	dec c
	jr nz, .find
	and a
	ret
.found
	scf
	ret

GetUsedSprite::
	ldh a, [hUsedSpriteIndex]
	call SafeGetSprite
	ldh a, [hUsedSpriteTile]
	call .GetTileAddr
	push hl
	push de
	push bc
	ld a, [wSpriteFlags]
	bit 7, a
	jr nz, .skip
	call .CopyToVram

.skip
	pop bc
	ldh a, [hUsedSpriteIndex]
	call GetOverworldSpriteType
	cp STANDING_SPRITE
	ld l, c
	ld h, $0
	jr nz, .source_offset
; Standing sprites have no walking frames, so repeat the standing ones.
	ld l, 0
.source_offset
rept 4
	add hl, hl
endr
	pop de
	add hl, de
	ld d, h
	ld e, l
	pop hl

	ld a, [wSpriteFlags]
	bit 6, a
	jr nz, .done

	ldh a, [hUsedSpriteIndex]
	call _DoesSpriteHaveFacings
	jr c, .done

	; The map name sign uses these tiles, so wait until it is gone.
	ld a, [wSpriteFlags]
	bit 5, a
	jr z, .copy_second_facing
	ld a, [wLandmarkSignTimer]
	and a
	jr nz, .done

.copy_second_facing
	ld a, h
	add HIGH(vTiles1 - vTiles0)
	ld h, a
	call .CopyToVram

.done
	ret

.GetTileAddr:
; Return the address of tile (a) in (hl).
	and $7f
	ld l, a
	ld h, 0
rept 4
	add hl, hl
endr
	ld a, l
	add LOW(vTiles0)
	ld l, a
	ld a, h
	adc HIGH(vTiles0)
	ld h, a
	ret

.CopyToVram:
	ldh a, [rVBK]
	push af
	ld a, [wSpriteFlags]
	bit 5, a
	ld a, $1
	jr z, .bankswitch
	ld a, $0

.bankswitch
	ldh [rVBK], a
	ld a, [wSpriteFlags]
	bit SPRITEFLAGS_FAST_TRANSFER_F, a
	jr z, .normal_copy
	call Get2bpp_2
	jr .copied
.normal_copy
	call Get2bpp
.copied
	pop af
	ldh [rVBK], a
	ret

LoadEmote::
; Get the address of the pointer to emote c.
	ld a, c
	ld bc, 6 ; sizeof(emote)
	ld hl, Emotes
	call AddNTimes
; Load the emote address into de
	ld e, [hl]
	inc hl
	ld d, [hl]
; load the length of the emote (in tiles) into c
	inc hl
	ld c, [hl]
	swap c
; load the emote pointer bank into b
	inc hl
	ld b, [hl]
; load the VRAM destination into hl
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
; if the emote has a length of 0, do not proceed (error handling)
	ld a, c
	and a
	ret z
	call GetEmote2bpp
	ret

INCLUDE "data/sprites/emotes.asm"

INCLUDE "data/sprites/sprite_mons.asm"

INCLUDE "data/maps/outdoor_sprites.asm"

INCLUDE "data/sprites/sprites.asm"
