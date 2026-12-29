; See RenderFishingLine (engine/overworld/fishing_line.asm).

DEF NUM_FISHING_POSES EQU 4 ; the last one is in the water

FishingLinePoses:
; [FISHING_VIEW_*][pose]
	dw .Down0, .Down1, .Down2, .Down3
	dw .Up0, .Up1, .Up2, .Up3
	dw .Left0, .Left1, .Left2, .Left3
	dw .Right0, .Right1, .Right2, .Right3
	dw .DownMirrored0, .DownMirrored1, .DownMirrored2, .DownMirrored3
	dw .UpMirrored0, .UpMirrored1, .UpMirrored2, .UpMirrored3
	dw .DownShort0, .DownShort1, .DownShort2, .DownShort3
	dw .DownShortMirrored0, .DownShortMirrored1, .DownShortMirrored2, .DownShortMirrored3

; bobber y, x
; number of line sprites, then y, x, tile for each
.Down0:
	db  27,   6 ; bobber
	db 1
	db  20,   2, FISHING_TILE_FLYING + 0
.Down1:
	db  30,   9 ; bobber
	db 1
	db  23,   5, FISHING_TILE_FLYING + 1
.Down2:
	db  35,  11 ; bobber
	db 2
	db  24,   5, FISHING_TILE_FLYING + 2
	db  28,   7, FISHING_TILE_FLYING + 0
.Down3:
	db  40,   9 ; bobber
	db 3
	db  24,   1, FISHING_TILE_LANDED + 0
	db  28,   2, FISHING_TILE_LANDED + 1
	db  33,   5, FISHING_TILE_LANDED + 2
.Up0:
	db -14,   5 ; bobber
	db 1
	db -16,   1, FISHING_TILE_FLYING + 0
.Up1:
	db -20,   6 ; bobber
	db 2
	db -16,   1, FISHING_TILE_FLYING + 1
	db -24,   2, FISHING_TILE_FLYING + 2
.Up2:
	db -26,   8 ; bobber
	db 3
	db -16,   1, FISHING_TILE_FLYING + 3
	db -24,   3, FISHING_TILE_FLYING + 4
	db -32,   4, FISHING_TILE_FLYING + 5
.Up3:
	db -23,   8 ; bobber
	db 2
	db -16,   1, FISHING_TILE_LANDED + 0
	db -24,   4, FISHING_TILE_LANDED + 1
.Left0:
	db   3, -16 ; bobber
	db 1
	db  -1, -12, FISHING_TILE_FLYING + 0
.Left1:
	db   0, -20 ; bobber
	db 1
	db  -1, -16, FISHING_TILE_FLYING + 1
.Left2:
	db   3, -24 ; bobber
	db 2
	db  -1, -16, FISHING_TILE_FLYING + 2
	db  -4, -20, FISHING_TILE_FLYING + 3
.Left3:
	db  11, -26 ; bobber
	db 2
	db   4, -16, FISHING_TILE_LANDED + 0
	db   4, -22, FISHING_TILE_LANDED + 1
.Right0:
	db   3,  24 ; bobber
	db 1
	db  -1,  20, FISHING_TILE_FLYING + 0
.Right1:
	db   0,  28 ; bobber
	db 1
	db  -1,  24, FISHING_TILE_FLYING + 1
.Right2:
	db   3,  32 ; bobber
	db 2
	db  -1,  24, FISHING_TILE_FLYING + 2
	db  -4,  28, FISHING_TILE_FLYING + 3
.Right3:
	db  11,  34 ; bobber
	db 2
	db   4,  24, FISHING_TILE_LANDED + 0
	db   4,  30, FISHING_TILE_LANDED + 1
.DownMirrored0:
	db  27,   1 ; bobber
	db 1
	db  20,   5, FISHING_TILE_FLYING + 0
.DownMirrored1:
	db  30,  -2 ; bobber
	db 1
	db  23,   2, FISHING_TILE_FLYING + 1
.DownMirrored2:
	db  35,  -4 ; bobber
	db 2
	db  24,   2, FISHING_TILE_FLYING + 2
	db  28,   0, FISHING_TILE_FLYING + 0
.DownMirrored3:
	db  40,  -2 ; bobber
	db 3
	db  24,   6, FISHING_TILE_LANDED + 0
	db  28,   5, FISHING_TILE_LANDED + 1
	db  33,   2, FISHING_TILE_LANDED + 2
.UpMirrored0:
	db -14,   2 ; bobber
	db 1
	db -16,   6, FISHING_TILE_FLYING + 0
.UpMirrored1:
	db -20,   1 ; bobber
	db 2
	db -16,   6, FISHING_TILE_FLYING + 1
	db -24,   5, FISHING_TILE_FLYING + 2
.UpMirrored2:
	db -26,  -1 ; bobber
	db 3
	db -16,   6, FISHING_TILE_FLYING + 3
	db -24,   4, FISHING_TILE_FLYING + 4
	db -32,   3, FISHING_TILE_FLYING + 5
.UpMirrored3:
	db -23,  -1 ; bobber
	db 2
	db -16,   6, FISHING_TILE_LANDED + 0
	db -24,   3, FISHING_TILE_LANDED + 1
.DownShort0:
	db  27,   6 ; bobber
	db 1
	db  20,   2, FISHING_TILE_FLYING + 0
.DownShort1:
	db  29,   8 ; bobber
	db 1
	db  22,   4, FISHING_TILE_FLYING + 1
.DownShort2:
	db  32,  10 ; bobber
	db 2
	db  24,   6, FISHING_TILE_FLYING + 2
	db  25,   6, FISHING_TILE_FLYING + 3
.DownShort3:
	db  34,   9 ; bobber
	db 2
	db  24,   2, FISHING_TILE_LANDED + 0
	db  27,   5, FISHING_TILE_LANDED + 1
.DownShortMirrored0:
	db  27,   1 ; bobber
	db 1
	db  20,   5, FISHING_TILE_FLYING + 0
.DownShortMirrored1:
	db  29,  -1 ; bobber
	db 1
	db  22,   3, FISHING_TILE_FLYING + 1
.DownShortMirrored2:
	db  32,  -3 ; bobber
	db 2
	db  24,   1, FISHING_TILE_FLYING + 2
	db  25,   1, FISHING_TILE_FLYING + 3
.DownShortMirrored3:
	db  34,  -2 ; bobber
	db 2
	db  24,   5, FISHING_TILE_LANDED + 0
	db  27,   2, FISHING_TILE_LANDED + 1

FishingRingCenters:
; y, x
	db  44,  12 ; down
	db -19,  11 ; up
	db  15, -21 ; left
	db  15,  37 ; right
	db  44,   3 ; downmirrored
	db -19,   4 ; upmirrored
	db  38,  12 ; downshort
	db  38,   3 ; downshortmirrored
