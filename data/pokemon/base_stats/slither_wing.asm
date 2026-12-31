	db 0 ; species ID placeholder

	db  85, 135,  79,  81,  85, 105
	;  hp  atk  def  spd  sat  sdf

	db BUG, FIGHTING ; type
	db 15 ; catch rate
	db 248 ; base exp
	db NO_ITEM, NO_ITEM ; items
	db GENDER_F50 ; gender ratio
	db 100 ; unknown 1
	db 40 ; step cycles to hatch
	db 5 ; unknown 2
	INCBIN "gfx/pokemon/slither_wing/front.dimensions"
	abilities_for SLITHER_WING, SWARM, SCRAPPY, TOUGH_CLAWS
	db 0 ; padding
	db GROWTH_SLOW ; growth rate
	dn EGG_BUG, EGG_BUG ; egg groups

	; tm/hm learnset
	tmhm CURSE, SUNNY_DAY, HYPER_BEAM, PROTECT, RAIN_DANCE, WILL_O_WISP, FACADE, EARTHQUAKE, SANDSTORM, BULK_UP, REST, ZEN_HEADBUTT
	; end
