ContestMons:
; Scyther, Pinsir and Heracross can only be caught here.
; Rates must sum to less than 100, and the last mon gets the rest.
; Keep the levels in sync with ContestMonScoreData in bug_contest/judging.asm.
; Every species goes up to 18, so all can reach the full level score.
; %, species,   min, max
	dbwbb 15, CATERPIE,    7, 18
	dbwbb 15, WEEDLE,      7, 18
	dbwbb 10, METAPOD,    10, 18
	dbwbb 10, KAKUNA,     10, 18
	dbwbb  9, PARAS,      10, 18
	dbwbb  9, VENONAT,    10, 18
	dbwbb  5, BUTTERFREE, 16, 18
	dbwbb  5, BEEDRILL,   16, 18
	dbwbb  6, YANMA,      11, 18
	dbwbb  6, SCYTHER,    12, 18
	dbwbb  6, PINSIR,     12, 18
	dbwbb -1, HERACROSS,  12, 18
