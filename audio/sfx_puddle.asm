; Splash for stepping in a puddle (engine/overworld/map_objects.asm SplashPuddle).
; Based on Sfx_WaterGun_Ch5, quieter, as in the pret wiki puddles tutorial.

Sfx_Puddle:
	musicheader 1, 5, Sfx_Puddle_Ch5

Sfx_Puddle_Ch5:
	dutycycle $1
	soundinput $97
	sound __, 16, $98, $0700
	soundinput $8
	endchannel
