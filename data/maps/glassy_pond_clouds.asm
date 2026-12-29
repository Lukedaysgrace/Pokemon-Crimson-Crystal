; See RenderPondReflections (engine/overworld/weather.asm).

PondCloudLanes:
	map_id ROUTE_31
	dw Route31PondClouds
	map_id ROUTE_45
	dw Route45PondClouds
	map_id VIOLET_CITY
	dw VioletCityWestPondClouds
	map_id ECRUTEAK_CITY
	dw EcruteakCityPondClouds
	map_id ROUTE_30
	dw Route30PondClouds
	map_id VIRIDIAN_FOREST
	dw ViridianForestPondClouds
	db -1

Route31PondClouds:
; start tick, lane left edge x, cloud top y, lane width, speed (| flipped)
; on average 1.7 on the water at once
	pond_cloud    0, 312,  77, 160,  7 | POND_CLOUD_FLIP
	pond_cloud  101, 256,  47, 216,  7 | POND_CLOUD_FLIP
	pond_cloud  392, 256,  46, 216, 11
	pond_cloud  613, 312,  71, 160,  8
	pond_cloud  821, 312,  79, 160, 12 | POND_CLOUD_FLIP
	pond_cloud 1006, 256,  45, 216, 11
	pond_cloud 1170, 312,  70, 160, 11 | POND_CLOUD_FLIP
	pond_cloud 1290, 312,  69, 160,  8 | POND_CLOUD_FLIP
	pond_cloud 1458, 256,  48, 216, 10 | POND_CLOUD_FLIP
	pond_cloud 1698, 256,  45, 216, 13
	pond_cloud 1938, 312,  66, 160,  8
	pond_cloud 2142, 256,  46, 216, 12 | POND_CLOUD_FLIP
	pond_cloud 2334, 256,  48, 216, 13
	pond_cloud 2556, 312,  72, 160, 10
	pond_cloud 2669, 312,  69, 160,  7
	pond_cloud 2837, 256,  48, 216,  8 | POND_CLOUD_FLIP
	pond_cloud 2985, 256,  43, 216,  7
	pond_cloud 3389, 312,  68, 160,  8
	pond_cloud 3550, 256,  44, 216, 10 | POND_CLOUD_FLIP
	pond_cloud 3681, 256,  46, 216,  7
	pond_cloud 4131, 312,  77, 160, 12
	pond_cloud 4245, 312,  66, 160, 11 | POND_CLOUD_FLIP
	pond_cloud 4335, 256,  44, 216, 13 | POND_CLOUD_FLIP
	pond_cloud 4459, 256,  45, 216, 12
	pond_cloud 4735, 312,  66, 160,  7 | POND_CLOUD_FLIP
	pond_cloud 4832, 256,  48, 216,  8 | POND_CLOUD_FLIP
	pond_cloud 5019, 256,  45, 216,  9 | POND_CLOUD_FLIP
	pond_cloud 5262, 312,  76, 160,  8
	dw -1 ; end

Route45PondClouds:
; start tick, lane left edge x, cloud top y, lane width, speed (| flipped)
; on average 0.6 on the water at once
	pond_cloud  102, 164, 1270,  84, 10 | POND_CLOUD_FLIP
	pond_cloud  295, 164, 1265,  84,  9
	pond_cloud  482, 164, 1261,  84, 10 | POND_CLOUD_FLIP
	pond_cloud  728, 164, 1263,  84, 13
	pond_cloud  912, 164, 1261,  84, 13
	pond_cloud 1088, 164, 1269,  84,  8
	pond_cloud 1364, 164, 1265,  84,  7
	pond_cloud 1631, 164, 1269,  84, 11
	pond_cloud 1798, 164, 1267,  84, 12
	pond_cloud 2007, 164, 1260,  84, 12
	pond_cloud 2198, 164, 1272,  84, 12 | POND_CLOUD_FLIP
	pond_cloud 2361, 164, 1265,  84,  9 | POND_CLOUD_FLIP
	pond_cloud 2617, 164, 1271,  84,  7
	pond_cloud 2886, 164, 1267,  84, 11
	pond_cloud 3087, 164, 1262,  84,  8 | POND_CLOUD_FLIP
	pond_cloud 3308, 164, 1266,  84,  8 | POND_CLOUD_FLIP
	pond_cloud 3535, 164, 1265,  84,  7
	pond_cloud 3784, 164, 1260,  84, 13
	pond_cloud 3983, 164, 1261,  84, 10
	pond_cloud 4224, 164, 1267,  84,  7 | POND_CLOUD_FLIP
	pond_cloud 4469, 164, 1272,  84, 10
	pond_cloud 4717, 164, 1266,  84, 11
	pond_cloud 4951, 164, 1265,  84, 13 | POND_CLOUD_FLIP
	pond_cloud 5170, 164, 1267,  84,  7 | POND_CLOUD_FLIP
	dw -1 ; end

VioletCityWestPondClouds:
; start tick, lane left edge x, cloud top y, lane width, speed (| flipped)
; on average 0.8 on the water at once
	pond_cloud    3, 228, 145, 132, 10
	pond_cloud  129, 228,  76,  52, 13
	pond_cloud  382, 164,  35, 116,  8 | POND_CLOUD_FLIP
	pond_cloud  687, 164,  12, 116, 12 | POND_CLOUD_FLIP
	pond_cloud  885, 228,  82,  52, 11 | POND_CLOUD_FLIP
	pond_cloud 1040, 228, 143, 132, 12 | POND_CLOUD_FLIP
	pond_cloud 1298, 164,  38, 116, 12
	pond_cloud 1531, 228, 160, 132, 12 | POND_CLOUD_FLIP
	pond_cloud 1701, 228, 119, 116, 11 | POND_CLOUD_FLIP
	pond_cloud 1910, 164,  38, 116, 12 | POND_CLOUD_FLIP
	pond_cloud 2142, 228,  68,  52, 12 | POND_CLOUD_FLIP
	pond_cloud 2324, 228,  77,  52, 13 | POND_CLOUD_FLIP
	pond_cloud 2435, 164,  48, 116, 12
	pond_cloud 2554, 164,  21, 116, 10 | POND_CLOUD_FLIP
	pond_cloud 2937, 228, 191, 132, 11 | POND_CLOUD_FLIP
	pond_cloud 3075, 228, 106, 116, 10 | POND_CLOUD_FLIP
	pond_cloud 3324, 164,  18, 116, 11 | POND_CLOUD_FLIP
	pond_cloud 3560, 228, 110, 116,  8 | POND_CLOUD_FLIP
	pond_cloud 3744, 228, 117, 116,  9
	pond_cloud 3959, 164,  32, 116,  8
	pond_cloud 4118, 164,  29, 116, 13
	pond_cloud 4326, 228, 116, 116, 10 | POND_CLOUD_FLIP
	pond_cloud 4487, 228, 141, 132, 13 | POND_CLOUD_FLIP
	pond_cloud 4699, 164,  29, 116, 12
	pond_cloud 4793, 164,  22, 116,  7 | POND_CLOUD_FLIP
	pond_cloud 5169, 228, 115, 116,  9
	pond_cloud 5302, 228, 154, 132, 13
; on average 0.8 on the water at once
	pond_cloud   36, 488,  43,  48,  7
	pond_cloud  206, 488,  75,  48,  8
	pond_cloud  330, 424, 111, 112,  9
	pond_cloud  541, 488,  86,  48, 13 | POND_CLOUD_FLIP
	pond_cloud  751, 424, 114, 112, 13
	pond_cloud  893, 488,  75,  48, 10
	pond_cloud 1068, 424, 106, 112, 13 | POND_CLOUD_FLIP
	pond_cloud 1180, 404, 162, 132, 13
	pond_cloud 1399, 424, 115, 112, 12
	pond_cloud 1515, 424, 106, 112, 13 | POND_CLOUD_FLIP
	pond_cloud 1674, 404, 156, 132,  7 | POND_CLOUD_FLIP
	pond_cloud 1894, 424, 116, 112,  8
	pond_cloud 2071, 424, 106, 112, 10 | POND_CLOUD_FLIP
	pond_cloud 2243, 404, 161, 132, 10 | POND_CLOUD_FLIP
	pond_cloud 2434, 424, 111, 112, 13 | POND_CLOUD_FLIP
	pond_cloud 2537, 404, 202, 132,  8
	pond_cloud 2747, 404, 149, 132,  8
	pond_cloud 3000, 424, 120, 112, 11
	pond_cloud 3244, 488,  47,  48,  9 | POND_CLOUD_FLIP
	pond_cloud 3399, 488,  86,  48,  8 | POND_CLOUD_FLIP
	pond_cloud 3535, 404, 176, 132,  7 | POND_CLOUD_FLIP
	pond_cloud 3906, 488,  62,  48, 10 | POND_CLOUD_FLIP
	pond_cloud 4123, 404, 181, 132, 10 | POND_CLOUD_FLIP
	pond_cloud 4381, 404, 202, 132, 11
	pond_cloud 4537, 424, 113, 112, 10
	pond_cloud 4712, 404, 205, 132,  9 | POND_CLOUD_FLIP
	pond_cloud 4817, 404, 165, 132,  9
	pond_cloud 5051, 488,  82,  48,  8
	pond_cloud 5255, 424, 119, 112, 13 | POND_CLOUD_FLIP
	dw -1 ; end

EcruteakCityPondClouds:
; start tick, lane left edge x, cloud top y, lane width, speed (| flipped)
; on average 0.5 on the water at once
	pond_cloud   87, 388, 237,  52,  7 | POND_CLOUD_FLIP
	pond_cloud  269, 356, 206,  84,  9
	pond_cloud  522, 356, 203,  84,  7
	pond_cloud  826, 388, 224,  52, 10 | POND_CLOUD_FLIP
	pond_cloud  948, 388, 233,  52,  9 | POND_CLOUD_FLIP
	pond_cloud 1128, 356, 208,  84,  7
	pond_cloud 1373, 388, 239,  52, 10
	pond_cloud 1559, 388, 226,  52,  7 | POND_CLOUD_FLIP
	pond_cloud 1723, 388, 235,  52, 10
	pond_cloud 1846, 388, 224,  52, 11
	pond_cloud 2034, 388, 235,  52,  7 | POND_CLOUD_FLIP
	pond_cloud 2219, 388, 226,  52,  8
	pond_cloud 2362, 388, 240,  52, 13
	pond_cloud 2493, 388, 240,  52, 10 | POND_CLOUD_FLIP
	pond_cloud 2625, 356, 203,  84,  8 | POND_CLOUD_FLIP
	pond_cloud 2856, 356, 208,  84, 12 | POND_CLOUD_FLIP
	pond_cloud 3067, 356, 205,  84, 10 | POND_CLOUD_FLIP
	pond_cloud 3311, 356, 203,  84,  8
	pond_cloud 3514, 388, 229,  52, 12
	pond_cloud 3674, 388, 229,  52,  7
	pond_cloud 3898, 356, 204,  84, 12
	pond_cloud 4115, 388, 230,  52, 13 | POND_CLOUD_FLIP
	pond_cloud 4299, 388, 231,  52, 10 | POND_CLOUD_FLIP
	pond_cloud 4446, 388, 234,  52, 12 | POND_CLOUD_FLIP
	pond_cloud 4582, 356, 203,  84,  8 | POND_CLOUD_FLIP
	pond_cloud 4836, 356, 203,  84,  8 | POND_CLOUD_FLIP
	pond_cloud 5048, 356, 204,  84,  9 | POND_CLOUD_FLIP
	dw -1 ; end

Route30PondClouds:
; start tick, lane left edge x, cloud top y, lane width, speed (| flipped)
; on average 0.4 on the water at once
	pond_cloud   31, 228, 684,  52,  9
	pond_cloud  217, 228, 676,  52, 12
	pond_cloud  400, 228, 672,  52, 11 | POND_CLOUD_FLIP
	pond_cloud  534, 228, 679,  52, 13 | POND_CLOUD_FLIP
	pond_cloud  660, 228, 631,  52, 13 | POND_CLOUD_FLIP
	pond_cloud  828, 228, 655,  52,  7 | POND_CLOUD_FLIP
	pond_cloud 1025, 228, 660,  52, 13
	pond_cloud 1205, 228, 685,  52,  9 | POND_CLOUD_FLIP
	pond_cloud 1385, 228, 650,  52, 12
	pond_cloud 1506, 228, 626,  52, 13 | POND_CLOUD_FLIP
	pond_cloud 1657, 228, 636,  52, 13
	pond_cloud 1841, 228, 647,  52, 11
	pond_cloud 2025, 228, 656,  52, 12 | POND_CLOUD_FLIP
	pond_cloud 2207, 228, 633,  52,  9 | POND_CLOUD_FLIP
	pond_cloud 2334, 228, 677,  52, 11 | POND_CLOUD_FLIP
	pond_cloud 2520, 228, 629,  52, 13
	pond_cloud 2643, 228, 651,  52,  7 | POND_CLOUD_FLIP
	pond_cloud 2834, 228, 680,  52, 11 | POND_CLOUD_FLIP
	pond_cloud 3024, 228, 639,  52,  9
	pond_cloud 3161, 228, 654,  52, 13
	pond_cloud 3325, 228, 641,  52,  7
	pond_cloud 3501, 228, 645,  52,  8 | POND_CLOUD_FLIP
	pond_cloud 3708, 228, 673,  52, 10 | POND_CLOUD_FLIP
	pond_cloud 3833, 228, 652,  52, 11
	pond_cloud 3959, 228, 623,  52,  9
	pond_cloud 4141, 228, 636,  52, 10
	pond_cloud 4265, 228, 631,  52, 11 | POND_CLOUD_FLIP
	pond_cloud 4414, 228, 686,  52, 13
	pond_cloud 4580, 228, 632,  52, 12
	pond_cloud 4686, 228, 681,  52,  8
	pond_cloud 4878, 228, 678,  52, 13 | POND_CLOUD_FLIP
	pond_cloud 4997, 228, 654,  52,  8 | POND_CLOUD_FLIP
	pond_cloud 5202, 228, 665,  52, 12
	dw -1 ; end

ViridianForestPondClouds:
; start tick, lane left edge x, cloud top y, lane width, speed (| flipped)
; on average 1.0 on the water at once
	pond_cloud   38, 200, 345,  80,  7 | POND_CLOUD_FLIP
	pond_cloud  151, 168, 314, 144,  9
	pond_cloud  314, 168, 305, 144,  7
	pond_cloud  576, 200, 347,  80,  7 | POND_CLOUD_FLIP
	pond_cloud  802, 200, 356,  80,  9
	pond_cloud 1039, 168, 299, 144, 13 | POND_CLOUD_FLIP
	pond_cloud 1152, 168, 302, 144, 11 | POND_CLOUD_FLIP
	pond_cloud 1317, 200, 349,  80, 11 | POND_CLOUD_FLIP
	pond_cloud 1529, 168, 299, 144, 10 | POND_CLOUD_FLIP
	pond_cloud 1739, 168, 307, 144, 13
	pond_cloud 1948, 200, 354,  80, 12
	pond_cloud 2073, 200, 347,  80, 12
	pond_cloud 2177, 168, 321, 144, 13 | POND_CLOUD_FLIP
	pond_cloud 2267, 168, 304, 144,  9
	pond_cloud 2521, 200, 357,  80,  7
	pond_cloud 2646, 168, 316, 144,  7 | POND_CLOUD_FLIP
	pond_cloud 2784, 168, 325, 144,  7
	pond_cloud 3032, 200, 344,  80,  8
	pond_cloud 3263, 168, 306, 144, 12
	pond_cloud 3509, 168, 304, 144, 13 | POND_CLOUD_FLIP
	pond_cloud 3647, 200, 352,  80,  8 | POND_CLOUD_FLIP
	pond_cloud 3810, 200, 344,  80, 13 | POND_CLOUD_FLIP
	pond_cloud 4061, 168, 308, 144, 13
	pond_cloud 4317, 168, 303, 144, 13
	pond_cloud 4574, 200, 349,  80, 12 | POND_CLOUD_FLIP
	pond_cloud 4740, 168, 309, 144,  8
	pond_cloud 4860, 168, 321, 144,  8 | POND_CLOUD_FLIP
	pond_cloud 5063, 200, 353,  80,  8 | POND_CLOUD_FLIP
	pond_cloud 5171, 168, 300, 144, 12
	dw -1 ; end
