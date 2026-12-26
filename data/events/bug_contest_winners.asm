BugContestantPointers:
; there are NUM_BUG_CONTESTANTS + 1 entries
	dw BugContestant_BugCatcherDon ; this reverts back to the player
	dw BugContestant_BugCatcherDon
	dw BugContestant_BugCatcherEd
	dw BugContestant_CooltrainerMNick
	dw BugContestant_PokefanMWilliam
	dw BugContestant_BugCatcherBenny
	dw BugContestant_CamperBarry
	dw BugContestant_PicnickerCindy
	dw BugContestant_BugCatcherJosh
	dw BugContestant_YoungsterSamuel
	dw BugContestant_SchoolboyKipp

; contestant format:
; db class, id
; dw 1st-place mon, score
; dw 2nd-place mon, score
; dw 3rd-place mon, score
; ComputeAIContestantScores picks one of the three rows and adds 0-15. The
; maximum player score is 250.
; Keep each score at least 15 below the most its mon can earn (rarity + 180).

BugContestant_BugCatcherDon:
	db BUG_CATCHER, DON
	dw METAPOD,    182
	dw CATERPIE,   165
	dw WEEDLE,     149

BugContestant_BugCatcherEd:
	db BUG_CATCHER, ED
	dw BUTTERFREE, 198
	dw KAKUNA,     179
	dw CATERPIE,   157

BugContestant_CooltrainerMNick:
	db COOLTRAINERM, NICK
	dw SCYTHER,    208
	dw PINSIR,     202
	dw BUTTERFREE, 190

BugContestant_PokefanMWilliam:
	db POKEFANM, WILLIAM
	dw PINSIR,     200
	dw VENONAT,    188
	dw PARAS,      174

BugContestant_BugCatcherBenny:
	db BUG_CATCHER, BUG_CATCHER_BENNY
	dw BUTTERFREE, 195
	dw WEEDLE,     165
	dw CATERPIE,   155

BugContestant_CamperBarry:
	db CAMPER, BARRY
	dw PINSIR,     205
	dw BEEDRILL,   196
	dw KAKUNA,     177

BugContestant_PicnickerCindy:
	db PICNICKER, CINDY
	dw BUTTERFREE, 199
	dw METAPOD,    183
	dw CATERPIE,   162

BugContestant_BugCatcherJosh:
	db BUG_CATCHER, JOSH
	dw SCYTHER,    203
	dw BUTTERFREE, 192
	dw METAPOD,    178

BugContestant_YoungsterSamuel:
	db YOUNGSTER, SAMUEL
	dw CATERPIE,   165
	dw WEEDLE,     165
	dw KAKUNA,     151

BugContestant_SchoolboyKipp:
	db SCHOOLBOY, KIPP
	dw VENONAT,    190
	dw PARAS,      186
	dw CATERPIE,   160
