Kurt_PrintTextWhichApricorn:
	ld hl, .Text
	call PrintText
	ret

.Text:
	; Which APRICORN should I use?
	text_far _WhichApricornText
	text_end

Kurt_PrintTextHowMany:
	ld hl, .Text
	call PrintText
	ret

.Text:
	; How many should I make?
	text_far _HowManyShouldIMakeText
	text_end

SelectApricornForKurt:
	call LoadStandardMenuHeader
	ld c, $1
	xor a
	ld [wMenuScrollPosition], a
.loop
	push bc
	call Kurt_PrintTextWhichApricorn
	pop bc
	ld a, c
	ld [wMenuSelection], a
	call Kurt_SelectApricorn
	ld a, c
	ld [wScriptVar], a
	and a
	jr z, .done
	ld [wCurItem], a
	farcall Kurt_TakeAllApricorns

.done
	call ExitMenu
	ret

Kurt_SelectApricorn:
	farcall FindApricornsInBag
	jr c, .nope
	ld hl, .MenuHeader
	call CopyMenuHeader
	ld a, [wMenuSelection]
	ld [wMenuCursorBuffer], a
	xor a
	ldh [hBGMapMode], a
	call InitScrollingMenu
	call UpdateSprites
	call ScrollingMenu
	ld a, [wMenuJoypad]
	cp B_BUTTON
	jr z, .nope
	ld a, [wMenuSelection]
	cp -1
	jr nz, .done

.nope
	xor a ; FALSE

.done
	ld c, a
	ret

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 1, 1, 17, 10
	dw .MenuData
	db 1 ; default option

	db 0 ; XXX

.MenuData:
	db SCROLLINGMENU_DISPLAY_ARROWS ; flags
	db 4, 7 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dbw 0, wBuffer1
	dba .Name
	dba .Quantity
	dba NULL

.Name:
	ld a, [wMenuSelection]
	and a
	ret z
	farcall PlaceMenuItemName
	ret

.Quantity:
	push de
	ld a, [wMenuSelection]
	ld [wCurItem], a
	farcall Kurt_CountAllApricorns
	ld a, b
	or c
	jr nz, .HaveQuantity
	pop de
	ret
.HaveQuantity
	ld a, b
	ld [wStringBuffer2], a
	ld a, c
	ld [wStringBuffer2 + 1], a
	pop hl
	ld de, SCREEN_WIDTH + 3
	add hl, de
	ld [hl], "×"
	inc hl
	ld de, wStringBuffer2
	lb bc, 2, 4
	jp PrintNum
