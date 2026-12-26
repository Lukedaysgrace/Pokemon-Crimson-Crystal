SECTION "Map Callback Runner", ROMX

_ExecuteCallbackScript::
; Run map callback de and return to script bank b.
; Restores the script position and stack depth afterwards, in case the
; callback stops early.
	ld a, [wScriptStackSize]
	cp 5 ; CallCallback refuses a full stack
	ret nc
	push af
	ld a, [wScriptBank]
	push af
	ld hl, wScriptPos
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl
	farcall CallCallback
	ld a, [wScriptMode]
	push af
	ld hl, wScriptFlags
	ld a, [hl]
	push af
	set 1, [hl]
	farcall EnableScriptMode
	farcall ScriptEvents
	pop af
	ld [wScriptFlags], a
	pop af
	ld [wScriptMode], a
	pop hl
	ld a, l
	ld [wScriptPos], a
	ld a, h
	ld [wScriptPos + 1], a
	pop af
	ld [wScriptBank], a
	pop af
	ld [wScriptStackSize], a
	ret
