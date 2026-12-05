; New game mode select: just Normal or Hard mode. Typing, stats and abilities
; are always the enhanced versions (wGameplayRules = 0); there is no option.
; The screen fades in from white and back out, like the other menus.
; wJumptableIndex = highlighted mode (0 = Normal, 1 = Hard).
InitNewGameOptions:
	call InitGenderScreen
	call LoadGenderScreenPal
	call CharSelect_LoadTextPalette
	; Keep the screen white while it's drawn; it fades in below.
	call ClearPalettes
	call CharSelect_FillBackground
	xor a
	ld [wJumptableIndex], a
	ld [wGameplayRules], a
	hlcoord 0, 0
	lb bc, 7, 18
	call Textbox
	hlcoord 2, 2
	ld de, .Question
	call PlaceString
	hlcoord 4, 5
	ld de, .Normal
	call PlaceString
	hlcoord 4, 7
	ld de, .Hard
	call PlaceString
	call NewGameMode_Draw
	call WaitBGMap2
	farcall MenuFadeInNow
	call ClearJoypad
.loop
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyPressed]
	and D_UP | D_DOWN | SELECT
	jr nz, .toggle
	ldh a, [hJoyPressed]
	and A_BUTTON | START
	jr z, .loop
	call PlayClickSFX
	ld de, ENGINE_HARD_MODE
	ld b, RESET_FLAG
	ld a, [wJumptableIndex]
	and a
	jr z, .apply
	ld b, SET_FLAG
.apply
	farcall EngineFlagAction
	farcall FadeOutMenuScreen
	ret

.toggle
	ld a, [wJumptableIndex]
	xor 1
	ld [wJumptableIndex], a
	call NewGameMode_Draw
	jr .loop

.Question: db "WHICH MODE?@"
.Normal:   db "NORMAL MODE@"
.Hard:     db "HARD MODE@"

NewGameMode_Draw:
; Place the cursor and describe the highlighted mode.
	hlcoord 3, 5
	ld [hl], " "
	hlcoord 3, 7
	ld [hl], " "
	ld a, [wJumptableIndex]
	and a
	hlcoord 3, 5
	ld de, .NormalHelp
	jr z, .got_mode
	hlcoord 3, 7
	ld de, .HardHelp
.got_mode
	ld [hl], "▶"
	; A taller box with a blank row between lines, for breathing room.
	push de
	hlcoord 0, 9
	lb bc, 7, 18
	call Textbox
	pop de
	hlcoord 1, 11
	jp PlaceString

.NormalHelp:
	db "Items allowed.<LF><LF>"
	db "No GYM level caps.<LF><LF>"
	db "Switching allowed.@"
.HardHelp:
	db "No battle items.<LF><LF>"
	db "GYM level caps.<LF><LF>"
	db "SET mode only.@"
