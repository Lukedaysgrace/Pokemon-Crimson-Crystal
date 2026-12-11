GoldNameMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 0, 10, TEXTBOX_Y - 1
	dw .MaleNames
	db 1 ; ????
	db 0 ; default option

.MaleNames:
	db STATICMENU_CURSOR | STATICMENU_DISABLE_B ; flags
	db 5 ; items
	db "NEW NAME@"
MalePlayerNameArray:
	db "GOLD@"
	db "MAT@"
	db "ALLAN@"
	db "JON@"

MarkNameMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 0, 10, TEXTBOX_Y - 1
	dw .MarkNames
	db 1 ; ????
	db 0 ; default option

.MarkNames:
	db STATICMENU_CURSOR | STATICMENU_DISABLE_B ; flags
	db 5 ; items
	db "NEW NAME@"
MarkPlayerNameArray:
	db "MARK@"
	db "ROY@"
	db "LEON@"
	db "RUDY@"

MintNameMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 0, 10, TEXTBOX_Y - 1
	dw .MintNames
	db 1 ; ????
	db 0 ; default option

.MintNames:
	db STATICMENU_CURSOR | STATICMENU_DISABLE_B ; flags
	db 5 ; items
	db "NEW NAME@"
MintPlayerNameArray:
	db "MINT@"
	db "SAGE@"
	db "IVY@"
	db "JADE@"

LyraNameMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 0, 10, TEXTBOX_Y - 1
	dw .FemaleNames
	db 1 ; ????
	db 0 ; default option

.FemaleNames:
	db STATICMENU_CURSOR | STATICMENU_DISABLE_B ; flags
	db 5 ; items
	db "NEW NAME@"
FemalePlayerNameArray:
	db "LYRA@"
	db "AMANDA@"
	db "JUANA@"
	db "JODI@"
