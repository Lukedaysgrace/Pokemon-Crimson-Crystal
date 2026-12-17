; Trainer classes whose every trainer fights a double battle, -1-terminated.
; Each party needs at least two Pokemon (one works, as one against two).

DoubleBattleClasses:
	db TWINS
	db ACE_DUO
	db POKEFANS
	db SCHOOL_KIDS
	db PICNIC_PALS
	db -1

; Trainers that always fight a double battle (class, id), -1-terminated.
; Their party needs at least two Pokemon. See docs/double-battles.md
; ("Creating double battles") for the other ways to start one.

DoubleBattleTrainers:
	; db CLASS, ID
	db -1
