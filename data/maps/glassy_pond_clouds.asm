; See RenderPondReflections (engine/overworld/weather.asm).

PondCloudLanes:
	map_id ROUTE_31
	dw Route31PondClouds
	db -1

Route31PondClouds:
; start tick, lane left edge x, cloud top y, lane width, speed (| flipped)
; on average 1.7 on the water at once
	pond_cloud    0, 312,  77, 168,  7 | POND_CLOUD_FLIP
	pond_cloud  101, 256,  47, 224,  7 | POND_CLOUD_FLIP
	pond_cloud  392, 256,  46, 224, 11
	pond_cloud  613, 312,  71, 168,  8
	pond_cloud  821, 312,  79, 168, 12 | POND_CLOUD_FLIP
	pond_cloud 1006, 256,  45, 224, 11
	pond_cloud 1170, 312,  70, 168, 11 | POND_CLOUD_FLIP
	pond_cloud 1290, 312,  69, 168,  8 | POND_CLOUD_FLIP
	pond_cloud 1458, 256,  48, 224, 10 | POND_CLOUD_FLIP
	pond_cloud 1698, 256,  45, 224, 13
	pond_cloud 1938, 312,  66, 168,  8
	pond_cloud 2142, 256,  46, 224, 12 | POND_CLOUD_FLIP
	pond_cloud 2334, 256,  48, 224, 13
	pond_cloud 2556, 312,  72, 168, 10
	pond_cloud 2669, 312,  69, 168,  7
	pond_cloud 2837, 256,  48, 224,  8 | POND_CLOUD_FLIP
	pond_cloud 2985, 256,  43, 224,  7
	pond_cloud 3389, 312,  68, 168,  8
	pond_cloud 3550, 256,  44, 224, 10 | POND_CLOUD_FLIP
	pond_cloud 3681, 256,  46, 224,  7
	pond_cloud 4131, 312,  77, 168, 12
	pond_cloud 4245, 312,  66, 168, 11 | POND_CLOUD_FLIP
	pond_cloud 4335, 256,  44, 224, 13 | POND_CLOUD_FLIP
	pond_cloud 4459, 256,  45, 224, 12
	pond_cloud 4735, 312,  66, 168,  7 | POND_CLOUD_FLIP
	pond_cloud 4832, 256,  48, 224,  8 | POND_CLOUD_FLIP
	pond_cloud 5019, 256,  45, 224,  9 | POND_CLOUD_FLIP
	pond_cloud 5262, 312,  76, 168,  8
	dw -1 ; end
