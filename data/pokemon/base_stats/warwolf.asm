	db 0 ; species ID placeholder

	db 80, 115, 75, 95, 50, 75
	;  hp  atk  def  spd  sat  sdf

	db ICE, FIGHTING ; type
	db 45 ; catch rate
	db 175 ; base exp
	db NO_ITEM, NEVERMELTICE ; items
	db GENDER_F50 ; gender ratio
	db 100 ; unknown 1
	db 20 ; step cycles to hatch
	db 5 ; unknown 2
	INCBIN "gfx/pokemon/warwolf/front.dimensions"
	abilities_for WARWOLF, TOUGH_CLAWS, INNER_FOCUS, SLUSH_RUSH
	db 0 ; padding
	db GROWTH_MEDIUM_SLOW ; growth rate
	dn EGG_GROUND, EGG_GROUND ; egg groups

	tmhm DRAIN_PUNCH, HEADBUTT, CURSE, ROCK_TOMB, ROCK_SMASH, HIDDEN_POWER, BLIZZARD, WORK_UP, HYPER_BEAM, ICICLE_CRASH, PROTECT, FACADE, RETURN, DIG, SWAGGER, KNOCK_OFF, BULK_UP, REST, ATTRACT, HONE_CLAWS, WEATHER_BALL, STRENGTH, ICE_BEAM
