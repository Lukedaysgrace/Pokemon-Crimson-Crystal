CriticalHitChances:
; Gen 7 critical hit rates, out of 256. Stage 3 and up always crits.
	db  11 ;  0  ; ~1/24
	db  32 ; +1  ; 1/8
	db 128 ; +2  ; 1/2
	db 255 ; +3  ; always (handled by BattleCommand_Critical)
	db 255 ; +4
	db 255 ; +5
	db 255 ; +6
