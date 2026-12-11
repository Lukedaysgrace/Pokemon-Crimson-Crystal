; StartMenu.Items indexes
	const_def
	const STARTMENUITEM_POKEDEX  ; 0
	const STARTMENUITEM_POKEMON  ; 1
	const STARTMENUITEM_PACK     ; 2
	const STARTMENUITEM_STATUS   ; 3
	const STARTMENUITEM_SAVE     ; 4
	const STARTMENUITEM_OPTION   ; 5
	const STARTMENUITEM_EXIT     ; 6
	const STARTMENUITEM_POKEGEAR ; 7
	const STARTMENUITEM_QUIT     ; 8
IF DEF(DEBUG_BATTLE)
	const STARTMENUITEM_DEBUG    ; 9
ENDC

StartMenu::
	call ClearWindowData

	; Pause overworld weather for as long as the start menu (or any submenu
	; reached from it) is open. Weather particles are OAM sprites, so idle
	; redraws would otherwise scatter them on top of the menu window; the
	; suppress bit makes DoOverworldWeather and AnimateWeatherOnIdle no-ops.
	; SafeUpdateSprites below rebuilds OAM without particles, hiding any
	; that were already on screen. Cleared again on every exit path.
	ld hl, wVramState
	set VRAMSTATE_SUPPRESS_WEATHER_F, [hl]

	ld de, SFX_MENU
	call PlaySFX

	farcall ReanchorBGMap_NoOAMUpdate

	ld hl, wStatusFlags2
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, [hl]
	ld hl, .MenuHeader
	jr z, .GotMenuData
	ld hl, .ContestMenuHeader

.GotMenuData:
	call LoadMenuHeader
	call .SetUpMenuItems
	ld a, [wBattleMenuCursorBuffer]
	ld [wMenuCursorBuffer], a
	call DrawVariableLengthMenuBox
	call .DrawBugContestStatusBox
	call .DrawSafariStatusBox
	call SafeUpdateSprites
	call _OpenAndCloseMenu_HDMATransferTileMapAndAttrMap
	farcall LoadFonts_NoOAMUpdate
	call .DrawBugContestStatus
	call .DrawSafariStatus
	call UpdateTimePals
	jr .Select

.Reopen:
	call UpdateSprites
	call UpdateTimePals
	call .SetUpMenuItems
	ld a, [wBattleMenuCursorBuffer]
	ld [wMenuCursorBuffer], a

.Select:
	call .GetInput
	jr c, .Exit
	ld a, [wMenuCursorBuffer]
	ld [wBattleMenuCursorBuffer], a
	call PlayClickSFX
	call PlaceHollowCursor
	call .OpenMenu

; Menu items have different return functions.
; For example, saving exits the menu.
	ld hl, .MenuReturns
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.MenuReturns:
	dw .Reopen
	dw .Exit
	dw .ExitMenuCallFuncCloseText
	dw .ExitMenuRunScriptCloseText
	dw .ExitMenuRunScript
	dw .ReturnEnd
	dw .ReturnRedraw

.Exit:
	ldh a, [hOAMUpdate]
	push af
	ld a, 1
	ldh [hOAMUpdate], a
	call LoadFontsExtra
	pop af
	ldh [hOAMUpdate], a
.ReturnEnd:
	call ExitMenu
.ReturnEnd2:
	; Back to the overworld: let the weather resume.
	ld hl, wVramState
	res VRAMSTATE_SUPPRESS_WEATHER_F, [hl]
	; Restore the font and sprite sheets in-frame, as a speech textbox's
	; closetext does. The queued copies took about a second to close the
	; menu on maps with several bank-0 sprites (Viridian Forest).
	ld hl, wSpriteFlags
	set SPRITEFLAGS_FAST_TRANSFER_F, [hl]
	call CloseText
	ld hl, wSpriteFlags
	res SPRITEFLAGS_FAST_TRANSFER_F, [hl]
	call UpdateTimePals
	ret

.GetInput:
; Return carry on exit, and no-carry on selection.
	xor a
	ldh [hBGMapMode], a
	; The menu font is ready now. Draw the clock with the menu text so its
	; digits never show the blue backgrounds from the overworld font.
	call .DrawMenuClock
	call SetUpMenu
.loop
	call GetScrollingMenuJoypad
	; Only redraw the clock when the minute actually changed, so the box
	; doesn't blink or drag the framerate / weather down.
	ldh a, [hMinutes]
	ld hl, wStartMenuLastClockMin
	cp [hl]
	call nz, .DrawMenuClock
	ld a, [wMenuJoypad]
	cp B_BUTTON
	jr z, .b
	cp A_BUTTON
	jr z, .a
	jr .loop
.a
	call PlayClickSFX
	and a
	ret
.b
	scf
	ret

.ExitMenuRunScript:
	call ExitMenu
	; This path skips .ReturnEnd2, so resume the weather here too.
	ld hl, wVramState
	res VRAMSTATE_SUPPRESS_WEATHER_F, [hl]
	ld a, HMENURETURN_SCRIPT
	ldh [hMenuReturn], a
	ret

.ExitMenuRunScriptCloseText:
	call ExitMenu
	ld a, HMENURETURN_SCRIPT
	ldh [hMenuReturn], a
	jr .ReturnEnd2

.ExitMenuCallFuncCloseText:
	call ExitMenu
	ld hl, wQueuedScriptAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wQueuedScriptBank]
	rst FarCall
	jr .ReturnEnd2

.ReturnRedraw:
	call .Clear
	jp .Reopen

.Clear:
	; Decompress before whiting the screen; see CloseSubmenu.
	farcall _DecompressTilesetGFX
	farcall FadeOutMenuScreen
	call ExitMenu
	call ReloadTilesetAndPalettesPredecomp
	call .DrawMenuClock
	call DrawVariableLengthMenuBox
	call .DrawBugContestStatus
	call .DrawSafariStatus
	call UpdateSprites
	call FinishExitMenu
	ret

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 10, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw .MenuData
	db 1 ; default selection

.ContestMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 10, 2, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw .MenuData
	db 1 ; default selection

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP | STATICMENU_ENABLE_START ; flags
	dn 0, 0 ; rows, columns
	dw wMenuItemsList
	dw .MenuString
	dw .Items

.Items:
; entries correspond to STARTMENUITEM_* constants
; (function, name)
	dw StartMenu_Pokedex,  .PokedexString
	dw StartMenu_Pokemon,  .PartyString
	dw StartMenu_Pack,     .PackString
	dw StartMenu_Status,   .StatusString
	dw StartMenu_Save,     .SaveString
	dw StartMenu_Option,   .OptionString
	dw StartMenu_Exit,     .ExitString
	dw StartMenu_Pokegear, .PokegearString
	dw StartMenu_Quit,     .QuitString
IF DEF(DEBUG_BATTLE)
	dw StartMenu_DebugBattle, .DebugString
ENDC

.PokedexString:  db "#DEX@"
.PartyString:    db "#MON@"
.PackString:     db "PACK@"
.StatusString:   db "<PLAYER>@"
.SaveString:     db "SAVE@"
.OptionString:   db "OPTION@"
.ExitString:     db "EXIT@"
.PokegearString: db "<POKE>GEAR@"
.QuitString:     db "QUIT@"
IF DEF(DEBUG_BATTLE)
.DebugString:    db "DEBUG@"
ENDC

.OpenMenu:
	ld a, [wMenuSelection]
	call .GetMenuItemPointer
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.MenuString:
	push de
	ld a, [wMenuSelection]
	call .GetMenuItemPointer
	inc hl
	inc hl
	ld a, [hli]
	ld d, [hl]
	ld e, a
	pop hl
	call PlaceString
	ret

.GetMenuItemPointer:
; Each .Items entry is 4 bytes: function pointer, name pointer.
	ld e, a
	ld d, 0
	ld hl, wMenuDataPointerTableAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
rept 4
	add hl, de
endr
	ret

.SetUpMenuItems:
	xor a
	ld [wWhichIndexSet], a
	call .FillMenuList

	ld hl, wStatusFlags
	bit STATUSFLAGS_POKEDEX_F, [hl]
	jr z, .no_pokedex
	ld a, STARTMENUITEM_POKEDEX
	call .AppendMenuList
.no_pokedex

	ld a, [wPartyCount]
	and a
	jr z, .no_pokemon
	ld a, STARTMENUITEM_POKEMON
	call .AppendMenuList
.no_pokemon

	ld a, [wLinkMode]
	and a
	jr nz, .no_pack
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, [hl]
	jr z, .allow_pack
	bit STATUSFLAGS2_FISHING_CONTEST_F, [hl]
	jr z, .no_pack
.allow_pack
	ld a, STARTMENUITEM_PACK
	call .AppendMenuList
.no_pack

	ld hl, wPokegearFlags
	bit POKEGEAR_OBTAINED_F, [hl]
	jr z, .no_pokegear
	ld a, STARTMENUITEM_POKEGEAR
	call .AppendMenuList
.no_pokegear

	ld a, STARTMENUITEM_STATUS
	call .AppendMenuList

	ld a, [wLinkMode]
	and a
	jr nz, .no_save
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, [hl]
	ld a, STARTMENUITEM_QUIT
	jr nz, .write
	ld a, STARTMENUITEM_SAVE
.write
	call .AppendMenuList
.no_save

	ld a, STARTMENUITEM_OPTION
	call .AppendMenuList
IF DEF(DEBUG_BATTLE)
	; DEBUG takes EXIT's place (B still closes the menu): a ninth item would
	; run the menu box past the bottom of the screen
	ld a, STARTMENUITEM_DEBUG
	call .AppendMenuList
ELSE
	ld a, STARTMENUITEM_EXIT
	call .AppendMenuList
ENDC
	ld a, c
	ld [wMenuItemsList], a
	ret

.FillMenuList:
	xor a
	ld hl, wMenuItemsList
	ld [hli], a
	ld a, -1
	ld bc, wMenuItemsListEnd - (wMenuItemsList + 1)
	call ByteFill
	ld de, wMenuItemsList + 1
	ld c, 0
	ret

.AppendMenuList:
	ld [de], a
	inc de
	inc c
	ret

.DrawMenuClock:
; Small clock in the bottom-left corner (replaces the old MENU ACCOUNT box).
	call .IsMenuClockOn
	ret z
	call UpdateTime
	ldh a, [hMinutes]
	ld [wStartMenuLastClockMin], a
	hlcoord 0, 15
	ld b, 1
	ld c, 8
	call Textbox
	ldh a, [hHours]
	ld b, a
	ldh a, [hMinutes]
	ld c, a
	decoord 1, 16
	farcall PrintHoursMins
	ret

.IsMenuClockOn:
	ld a, [wOptions2]
	and 1 << MENU_CLOCK
	ret

.DrawBugContestStatusBox:
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, [hl]
	ret z
	farcall StartMenu_DrawBugContestStatusBox
	ret

.DrawSafariStatusBox:
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_SAFARI_GAME_F, [hl]
	ret z
	farcall StartMenu_DrawSafariStatusBox
	ret

.DrawSafariStatus:
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_SAFARI_GAME_F, [hl]
	ret z
	farcall StartMenu_PrintSafariStatus
	ret

.DrawBugContestStatus:
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, [hl]
	jr nz, .contest
	ret
.contest
	farcall StartMenu_PrintBugContestStatus
	ret

StartMenu_Exit:
; Exit the menu.

	ld a, 1
	ret

StartMenu_Quit:
; Retire from the bug catching contest.

	ld hl, .EndTheContestText
	call StartMenuYesNo
	jr c, .DontEndContest
	ld a, BANK(BugCatchingContestReturnToGateScript)
	ld hl, BugCatchingContestReturnToGateScript
	call FarQueueScript
	ld a, 4
	ret

.DontEndContest:
	ld a, 0
	ret

.EndTheContestText:
	text_far UnknownText_0x1c1a6c
	text_end

IF DEF(DEBUG_BATTLE)
StartMenu_DebugBattle:
; Battle tester (debug builds only).
	call FadeToMenu
	farcall DebugBattleTesterUI
	jr c, .launch
	call CloseSubmenu
	ld a, 0
	ret
.launch
	ld a, BANK(DebugBattleScript)
	ld hl, DebugBattleScript
	call FarQueueScript
	call ExitAllMenus
	ld a, 4
	ret
ENDC

StartMenu_Save:
; Save the game.

	call BufferScreen
	farcall SaveMenu
	jr nc, .asm_12919
	ld a, 0
	ret
.asm_12919
	ld a, 1
	ret

StartMenu_Option:
; Game options.

	call FadeToMenu
	farcall OptionsMenu
	ld a, 6
	ret

StartMenu_Status:
; Player status.

	call FadeToMenu
	farcall TrainerCard
	call CloseSubmenu
	ld a, 0
	ret

StartMenu_Pokedex:
	ld a, [wPartyCount]
	and a
	jr z, .asm_12949

	call FadeToMenu
	farcall Pokedex
	call CloseSubmenu

.asm_12949
	ld a, 0
	ret

StartMenu_Pokegear:
	call FadeToMenu
	farcall PokeGear
	ld a, [wPokegearFlyQueued]
	dec a
	jr nz, .no_fly
	ld [wPokegearFlyQueued], a
	farcall PokegearPrepareFlyWarp
	ld a, BANK(FlyWarpScript)
	ld hl, FlyWarpScript
	call FarQueueScript
	call ExitAllMenus
	ld a, 4
	ret

.no_fly
	call CloseSubmenu
	ld a, 0
	ret

StartMenu_Pack:
	call FadeToMenu
	farcall Pack
	ld a, [wPackUsedItem]
	and a
	jr nz, .used_item
	call CloseSubmenu
	ld a, 0
	ret

.used_item
	call ExitAllMenus
	ld a, 4
	ret

StartMenu_Pokemon:
	ld a, [wPartyCount]
	and a
	jr z, .return

	call FadeToMenu

.choosemenu
	xor a
	ld [wPartyMenuActionText], a ; Choose a POKéMON.
	call ClearBGPalettes

.menu
	farcall LoadPartyMenuGFX
	farcall InitPartyMenuWithCancel
	farcall InitPartyMenuGFX

.menunoreload
	farcall WritePartyMenuTilemap
	farcall PrintPartyMenuText
	call WaitBGMap
	farcall MenuFadeIn ; fade in from FadeToMenu's white
	call DelayFrame
	ld a, TRUE
	ld [wFollowerMenuAllowed], a
	farcall PartyMenuSelect
	ld a, 0
	ld [wFollowerMenuAllowed], a
	jr c, .return ; if cancelled or pressed B

	call PokemonActionSubmenu
	cp 3
	jr z, .menu
	cp 0
	jr z, .choosemenu
	cp 1
	jr z, .menunoreload
	cp 2
	jr z, .quit

.return
	call CloseSubmenu
	ld a, 0
	ret

.quit
	ld a, b
	push af
	call ExitAllMenus
	pop af
	ret
