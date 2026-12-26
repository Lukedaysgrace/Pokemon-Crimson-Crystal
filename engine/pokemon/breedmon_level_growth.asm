GetBreedMon1LevelGrowth:
	; a new badge may have raised the cap
	farcall UpdateLevelCap
	ld hl, wBreedMon1Stats
	ld de, wTempMon
	ld bc, BOXMON_STRUCT_LENGTH
	call CopyBytes
	callfar CalcLevel
	ld a, [wBreedMon1Level]
	ld b, a
	ld a, d
	; CalcLevel stops at the level cap, but never lower a mon's level
	cp b
	jr nc, .level_ok1
	ld a, b
.level_ok1
	ld e, a
	sub b
	ld d, a
	ret

GetBreedMon2LevelGrowth:
	farcall UpdateLevelCap
	ld hl, wBreedMon2Stats
	ld de, wTempMon
	ld bc, BOXMON_STRUCT_LENGTH
	call CopyBytes
	callfar CalcLevel
	ld a, [wBreedMon2Level]
	ld b, a
	ld a, d
	; CalcLevel stops at the level cap, but never lower a mon's level
	cp b
	jr nc, .level_ok2
	ld a, b
.level_ok2
	ld e, a
	sub b
	ld d, a
	ret
