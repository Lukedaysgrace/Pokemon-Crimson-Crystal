; What the card counters sell, for BOOSTER_PACK_COINS each. Which pack is where goes by
; the clubs: Lost Isle, Flight and Premier are won in Johto more than in Kanto. Of the
; others, Kanto gives nearly as many. Rocket and Ambition have to be won.
CardCounters:
	table_width 2
	dw .Goldenrod ; CARD_COUNTER_GOLDENROD
	dw .Celadon   ; CARD_COUNTER_CELADON
	assert_table_length NUM_CARD_COUNTERS

.Goldenrod:
	db 3 ; packs, up to CARD_COUNTER_MAX_PACKS
	RGB  5, 17, 10,   4, 14,  8,   3, 12,  7,   1,  6,  4 ; the felt
	db TCG_BOOSTER_LOST_ISLE_PACK
	db TCG_BOOSTER_FLIGHT_PACK
	db TCG_BOOSTER_PREMIER_PACK

.Celadon:
	db 2
	RGB 13,  4, 10,  11,  3,  9,   9,  2,  7,   4,  0,  4
	db TCG_BOOSTER_LEGENDS_PACK
	db TCG_BOOSTER_ASSAULT_PACK
