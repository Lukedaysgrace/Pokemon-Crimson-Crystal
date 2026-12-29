; See RenderPondStars (engine/overworld/weather.asm).

PondStars:
	map_id ROUTE_31
	dw Route31PondStars
	map_id ROUTE_45
	dw Route45PondStars
	map_id VIOLET_CITY
	dw VioletCityWestPondStars
	map_id ECRUTEAK_CITY
	dw EcruteakCityPondStars
	map_id ROUTE_30
	dw Route30PondStars
	map_id ILEX_FOREST
	dw IlexForestPondStars
	map_id VIRIDIAN_FOREST
	dw ViridianForestPondStars
	db -1

Route31PondStars:
; x, y, kind | phase, from top to bottom
	pond_star 327,   51, 0 | 10
	pond_star 414,   52, 0 | 9
	pond_star 300,   53, POND_STAR_FADES | 5
	pond_star 358,   54, POND_STAR_FADES | 46
	pond_star 277,   56, POND_STAR_FLARES | 52
	pond_star 451,   58, 0 | 1
	pond_star 394,   61, POND_STAR_FLARES | 44
	pond_star 342,   66, POND_STAR_FADES | 34
	pond_star 426,   67, 0 | 13
	pond_star 372,   68, POND_STAR_FLARES | 22
	pond_star 386,   82, POND_STAR_FLARES | 61
	pond_star 363,   87, POND_STAR_FADES | 7
	pond_star 416,   88, POND_STAR_FADES | 41
	pond_star 453,   91, 0 | 11
	pond_star 337,   92, POND_STAR_FLARES | 27
	dw -1 ; end

Route45PondStars:
; x, y, kind | phase, from top to bottom
	pond_star 190, 1273, POND_STAR_FLARES | 26
	pond_star 231, 1276, POND_STAR_FADES | 41
	pond_star 208, 1277, POND_STAR_FADES | 43
	pond_star 186, 1291, 0 | 22
	pond_star 221, 1294, POND_STAR_FADES | 18
	pond_star 203, 1306, 0 | 13
	pond_star 230, 1307, POND_STAR_FLARES | 38
	pond_star 180, 1308, POND_STAR_FLARES | 27
	dw -1 ; end

VioletCityWestPondStars:
; x, y, kind | phase, from top to bottom
	pond_star 183,   22, POND_STAR_FADES | 54
	pond_star 218,   26, POND_STAR_FADES | 7
	pond_star 256,   33, POND_STAR_FLARES | 57
	pond_star 192,   48, POND_STAR_FADES | 1
	pond_star 228,   51, 0 | 27
	pond_star 517,   53, POND_STAR_FLARES | 56
	pond_star 264,   74, POND_STAR_FADES | 16
	pond_star 503,   77, 0 | 29
	pond_star 254,  100, 0 | 0
	pond_star 514,  102, POND_STAR_FADES | 32
	pond_star 283,  117, POND_STAR_FADES | 11
	pond_star 444,  118, 0 | 49
	pond_star 318,  126, 0 | 22
	pond_star 251,  129, 0 | 4
	pond_star 524,  133, 0 | 17
	pond_star 469,  135, POND_STAR_FLARES | 3
	pond_star 296,  152, POND_STAR_FADES | 2
	pond_star 333,  155, POND_STAR_FADES | 20
	pond_star 423,  157, 0 | 48
	pond_star 264,  160, 0 | 19
	pond_star 517,  163, POND_STAR_FLARES | 41
	pond_star 460,  166, POND_STAR_FLARES | 39
	pond_star 329,  181, POND_STAR_FLARES | 52
	pond_star 263,  187, POND_STAR_FADES | 55
	pond_star 494,  192, POND_STAR_FLARES | 8
	pond_star 295,  194, POND_STAR_FLARES | 37
	pond_star 434,  196, POND_STAR_FLARES | 45
	pond_star 323,  207, POND_STAR_FLARES | 23
	pond_star 464,  207, POND_STAR_FADES | 30
	pond_star 250,  218, 0 | 50
	pond_star 503,  219, POND_STAR_FADES | 40
	pond_star 290,  220, 0 | 61
	pond_star 419,  220, POND_STAR_FLARES | 51
	pond_star 250,  250, POND_STAR_FLARES | 38
	dw -1 ; end

EcruteakCityPondStars:
; x, y, kind | phase, from top to bottom
	pond_star 381,  214, POND_STAR_FADES | 56
	pond_star 425,  215, POND_STAR_FLARES | 6
	pond_star 401,  216, POND_STAR_FLARES | 43
	pond_star 420,  230, POND_STAR_FLARES | 11
	pond_star 404,  235, 0 | 34
	pond_star 423,  251, 0 | 9
	pond_star 406,  252, POND_STAR_FADES | 37
	dw -1 ; end

Route30PondStars:
; x, y, kind | phase, from top to bottom
	pond_star 246,  634, POND_STAR_FADES | 37
	pond_star 265,  639, POND_STAR_FLARES | 42
	pond_star 252,  647, POND_STAR_FADES | 51
	pond_star 268,  664, POND_STAR_FLARES | 61
	pond_star 243,  672, 0 | 43
	pond_star 265,  681, POND_STAR_FADES | 22
	pond_star 252,  695, POND_STAR_FADES | 6
	pond_star 268,  696, POND_STAR_FLARES | 53
	pond_star 308,  819, 0 | 21
	pond_star 314,  832, POND_STAR_FLARES | 16
	pond_star 313,  849, 0 | 14
	dw -1 ; end

IlexForestPondStars:
; x, y, kind | phase, from top to bottom
	pond_star  97,  149, POND_STAR_FLARES | 28
	pond_star 129,  151, POND_STAR_FLARES | 49
	pond_star 104,  164, POND_STAR_FADES | 62
	pond_star  83,  165, POND_STAR_FLARES | 33
	pond_star 139,  166, POND_STAR_FADES | 13
	pond_star 124,  174, 0 | 63
	pond_star 139,  184, 0 | 2
	pond_star 100,  185, POND_STAR_FLARES | 3
	pond_star 117,  187, POND_STAR_FADES | 10
	pond_star  83,  188, 0 | 47
	pond_star  83,  203, 0 | 9
	pond_star 108,  212, POND_STAR_FLARES | 40
	pond_star  92,  218, POND_STAR_FADES | 51
	dw -1 ; end

ViridianForestPondStars:
; x, y, kind | phase, from top to bottom
	pond_star 229,  308, POND_STAR_FLARES | 52
	pond_star 202,  311, POND_STAR_FADES | 2
	pond_star 278,  312, POND_STAR_FLARES | 28
	pond_star 246,  323, POND_STAR_FADES | 4
	pond_star 293,  330, 0 | 62
	pond_star 223,  334, POND_STAR_FADES | 38
	pond_star 185,  336, POND_STAR_FLARES | 32
	pond_star 267,  350, POND_STAR_FLARES | 18
	pond_star 242,  356, 0 | 13
	pond_star 213,  364, 0 | 46
	dw -1 ; end
