; The Duel Case, a key item: decks, album and the rest, anywhere.

DuelCaseScript::
	opentext
	callasm .CheckBattleTower
	iftrue .NotHere
	callasm CheckCardCollection
	iffalse .Empty
.Menu:
	writetext .WhichText
	loadmenu .MenuHeader
	verticalmenu
	closewindow
	ifequal 1, .Decks
	ifequal 2, .Album
	ifequal 3, .Glossary
	ifequal 4, .Settings
	closetext
	end

.Decks:
	setval TCG_MODE_DECKS
	sjump .Open

.Album:
	setval TCG_MODE_ALBUM
	sjump .Open

.Glossary:
	setval TCG_MODE_GLOSSARY
	sjump .Open

.Settings:
	setval TCG_MODE_SETTINGS
.Open:
	special CardGameScreen
	sjump .Menu

.NotHere:
	writetext .NotHereText
	waitbutton
	closetext
	end

.Empty:
	writetext .EmptyText
	waitbutton
	closetext
	end

.MenuHeader:
	db MENU_BACKUP_TILES
	menu_coords 0, 0, 11, 11
	dw .MenuData
	db 1

.MenuData:
	db STATICMENU_CURSOR
	db 5
	db "DECKS@"
	db "ALBUM@"
	db "GLOSSARY@"
	db "SETTINGS@"
	db "CLOSE@"

.CheckBattleTower:
; the card game borrows the Battle Tower's memory (engine/tcg/swap.asm)
	xor a
	ld [wScriptVar], a
	ld a, [wMapGroup]
	cp GROUP_BATTLE_TOWER_BATTLE_ROOM
	ret nz
	ld a, [wMapNumber]
	cp MAP_BATTLE_TOWER_1F
	ret c
	cp MAP_BATTLE_TOWER_HALLWAY + 1
	ret nc
	ld a, TRUE
	ld [wScriptVar], a
	ret

.WhichText:
	text "<PLAYER> opened"
	line "the DUEL CASE."
	done

.EmptyText:
	text "The DUEL CASE is"
	line "empty."
	done

.NotHereText:
	text "There's no time"
	line "for cards here!"
	done
