FishingContestantPointers:
	dw FishingContestantJustin ; unused index 0
	dw FishingContestantJustin
	dw FishingContestantRalph
	dw FishingContestantArnold
	dw FishingContestantKyle
	dw FishingContestantWilton
	dw FishingContestantSamuel
	dw FishingContestantNick
	dw FishingContestantGwen
	dw FishingContestantBarry
	dw FishingContestantCindy
	dw FishingContestantWilliam
	assert (@ - FishingContestantPointers) / 2 == NUM_FISHING_CONTEST_CANDIDATES + 1

FishingContestantJustin:
	db FISHER, JUSTIN
	dw MAGIKARP, 165
	dw KRABBY,   171
	dw HORSEA,   150

FishingContestantRalph:
	db FISHER, RALPH1
	dw QWILFISH, 190
	dw CHINCHOU, 179
	dw MAGIKARP, 154

FishingContestantArnold:
	db FISHER, ARNOLD
	dw REMORAID, 200
	dw HORSEA,   181
	dw SHELLDER, 163

FishingContestantKyle:
	db FISHER, KYLE
	dw CORSOLA,  195
	dw KRABBY,   177
	dw MAGIKARP, 152

FishingContestantWilton:
	db FISHER, WILTON1
	dw MAREANIE, 198
	dw QWILFISH, 180
	dw SHELLDER, 160

FishingContestantSamuel:
	db YOUNGSTER, SAMUEL
	dw KRABBY,   188
	dw MAGIKARP, 165
	dw HORSEA,   149

FishingContestantNick:
	db COOLTRAINERM, NICK
	dw REMORAID, 199
	dw QWILFISH, 178
	dw CHINCHOU, 159

FishingContestantGwen:
	db COOLTRAINERF, GWEN
	dw CORSOLA,  196
	dw HORSEA,   176
	dw SHELLDER, 157

FishingContestantBarry:
	db CAMPER, BARRY
	dw HORSEA,   190
	dw KRABBY,   173
	dw MAGIKARP, 151

FishingContestantCindy:
	db PICNICKER, CINDY
	dw CHINCHOU, 190
	dw SHELLDER, 175
	dw MAGIKARP, 153

FishingContestantWilliam:
	db POKEFANM, WILLIAM
	dw MAREANIE, 198
	dw QWILFISH, 180
	dw KRABBY,   162
