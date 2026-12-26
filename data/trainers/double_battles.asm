; Some front animations are too big for doubles (Furret, Dusknoir, Milotic,
; Kingambit, ...). The build fails if a team here uses one
; (tools/audit_doubles_animations.py).

; Classes that always fight double battles, -1-terminated. Needs at least two
; mons.

DoubleBattleClasses:
	db TWINS
	db ACE_DUO
	db POKEFANS
	db SCHOOL_KIDS
	db PICNIC_PALS
	db -1

; Trainers (class, id) that always fight double battles, -1-terminated. Needs
; at least two mons.
; See docs/double-battles.md for other ways to start one.

DoubleBattleTrainers:
	; db CLASS, ID
	db -1
