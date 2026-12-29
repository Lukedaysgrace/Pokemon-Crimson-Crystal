; Trainers on the same map who fight together as a tag battle, each with their
; own team. When one spots the player or is talked to, the other joins in if
; - they stand right next to each other, or
; - it sees the player too, from another side (two trainers facing each other
;   across a path, say): both walk up, one after the other.
; Otherwise they battle one at a time. Beating the pair marks both as beaten.
; See docs/double-battles.md section 9.
;
; Each keeps its own `trainer` line, event flag, texts and party. In battle the
; one who starts it uses its first three Pokemon at most and the partner fills
; the rest of the six slots. The build fails if a team here uses a Pokemon whose
; animation is too big for doubles (tools/audit_doubles_animations.py).

MACRO tag_pair
; class, id, partner's class, partner's id
	db \1, \2, \3, \4
ENDM

TagBattlePairs:
	tag_pair CAMPER, ELLIOT, PICNICKER, BROOKE             ; Route 35
	tag_pair FIREBREATHER, BILL, FIREBREATHER, RAY         ; Union Cave 1F
	tag_pair POKEMANIAC, DONALD, SUPER_NERD, TERU          ; Goldenrod Underground
	tag_pair POKEMANIAC, ISSAC, SUPER_NERD, ERIC           ; Goldenrod Underground
	tag_pair AROMA_LADY, JUNIPER, BEAUTY, VALERIE          ; Route 38
	tag_pair AROMA_LADY, DAHLIA, SAILOR, KENT              ; Olivine Lighthouse 4F
	tag_pair BLACKBELT_T, YOSHI, BLACKBELT_T, LAO          ; Cianwood Gym
	tag_pair SKIER, SKIER_BIANCA, BOARDER, BOARDER_NOEL    ; Shiver Isle
	tag_pair POKEMANIAC, BEN, POKEMANIAC, RON              ; Route 43
	tag_pair BOARDER, BOARDER_SPENCER, SKIER, SKIER_HEIDI  ; Route 44
	tag_pair GRUNTF, GRUNTF_12, GRUNTF, GRUNTF_13          ; Team Rocket Base B2F
	tag_pair GRUNTF, GRUNTF_14, GRUNTM, GRUNTM_14          ; Goldenrod Underground Warehouse
	tag_pair GRUNTF, GRUNTF_7, GRUNTF, GRUNTF_2            ; Radio Tower 2F
	tag_pair SCIENTIST, RICH, GRUNTM, GRUNTM_10            ; Radio Tower 4F
	tag_pair DUELIST, DUELIST_SONIA, BATTLE_GIRL, MINA     ; Victory Road
	tag_pair BUG_CATCHER, ROB, BUG_CATCHER, ED             ; Viridian Forest
	tag_pair COSPLAYER, COSPLAYER3, COSPLAYER, COSPLAYER2  ; Route 3
	tag_pair BATTLE_GIRL, BATTLE_GIRL2, BATTLE_GIRL, BATTLE_GIRL1 ; Route 7
	tag_pair YOUNGSTER, JASON, YOUNGSTER, OWEN             ; Route 11
	tag_pair BIRD_KEEPER, PERRY, BIRD_KEEPER, BRET         ; Route 13
	tag_pair TEACHER, HILLARY, TEACHER, COLETTE            ; Route 15
	tag_pair BIRD_KEEPER, BOB, TAMER, TAMER2               ; Route 18
	tag_pair SWIMMERF, DAWN, SWIMMERM, TUCKER              ; Route 19
	tag_pair BLACKBELT_T, DOJO_RIKU, BLACKBELT_T, DOJO_MASARU ; Fighting Dojo
	db -1 ; end
