SECTION "Map Callback Runner", ROMX

_ExecuteCallbackScript::
; Do map callback de and return to script bank b. Moved out of ROM0 (home/map.asm).
; The script position and stack depth are restored afterwards (a callback that
; ends normally with `return` restores exactly these), so a callback that stops
; early - for example by calling a subroutine that ends in `return`, which stops
; the whole callback - can't leave a stale stack frame behind, or leave the
; script that loaded the map resuming inside the callback.
	ld a, [wScriptStackSize]
	cp 5 ; CallCallback refuses a full stack; don't run the current script instead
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
