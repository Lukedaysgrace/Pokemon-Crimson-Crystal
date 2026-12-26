INCLUDE "constants.asm"


SECTION "Egg Move Pointers", ROMX

; Either parent (but not Ditto) can pass these on. TM moves aren't inherited.
; tools/audit_breeding_moves.py checks that each can be obtained.

EggMovePointers::
	indirect_table 2, 1
	indirect_entries MEW, EggMovePointers1
	indirect_entries NUM_POKEMON, EggMovePointers2
	indirect_table_end

INCLUDE "data/pokemon/egg_moves_kanto.asm"
INCLUDE "data/pokemon/egg_moves_johto.asm"
