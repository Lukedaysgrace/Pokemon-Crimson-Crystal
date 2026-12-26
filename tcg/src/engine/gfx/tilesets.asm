; \1 = pointer
; \2 = number of tiles
MACRO tileset
	dwb \1, BANK(\1) - BANK(Tilesets)
	db \2
ENDM

Tilesets:
	table_width 4
	removed_entry ; TILESET_OVERWORLD_MAP
	removed_entry ; TILESET_MASON_LABORATORY
	removed_entry ; TILESET_ISHIHARA
	removed_entry ; TILESET_CLUB_ENTRANCE
	removed_entry ; TILESET_CLUB_LOBBY
	removed_entry ; TILESET_FIGHTING_CLUB
	removed_entry ; TILESET_ROCK_CLUB
	removed_entry ; TILESET_WATER_CLUB
	removed_entry ; TILESET_LIGHTNING_CLUB
	removed_entry ; TILESET_GRASS_CLUB
	removed_entry ; TILESET_PSYCHIC_CLUB
	removed_entry ; TILESET_SCIENCE_CLUB
	removed_entry ; TILESET_FIRE_CLUB
	removed_entry ; TILESET_CHALLENGE_HALL
	removed_entry ; TILESET_POKEMON_DOME_ENTRANCE
	removed_entry ; TILESET_POKEMON_DOME
	removed_entry ; TILESET_HALL_OF_HONOR
	removed_entry ; TILESET_CARD_POP
	removed_entry ; TILESET_MEDAL
	removed_entry ; TILESET_GAMEBOY_LINK
	removed_entry ; TILESET_GAMEBOY_PRINTER
	tileset Colosseum1Gfx,                  96 ; TILESET_COLOSSEUM_1
	tileset Colosseum2Gfx,                  86 ; TILESET_COLOSSEUM_2
	tileset Evolution1Gfx,                  96 ; TILESET_EVOLUTION_1
	tileset Evolution2Gfx,                  86 ; TILESET_EVOLUTION_2
	tileset Mystery1Gfx,                    96 ; TILESET_MYSTERY_1
	tileset Mystery2Gfx,                    86 ; TILESET_MYSTERY_2
	tileset Laboratory1Gfx,                 96 ; TILESET_LABORATORY_1
	tileset Laboratory2Gfx,                 86 ; TILESET_LABORATORY_2
	removed_entry ; TILESET_CHARIZARD_INTRO_1
	removed_entry ; TILESET_CHARIZARD_INTRO_2
	removed_entry ; TILESET_SCYTHER_INTRO_1
	removed_entry ; TILESET_SCYTHER_INTRO_2
	removed_entry ; TILESET_AERODACTYL_INTRO_1
	removed_entry ; TILESET_AERODACTYL_INTRO_2
	removed_entry ; TILESET_JAPANESE_TITLE_SCREEN
	removed_entry ; TILESET_JAPANESE_TITLE_SCREEN_CGB
	removed_entry ; TILESET_SOLID_TILES_1
	removed_entry ; TILESET_JAPANESE_TITLE_SCREEN_2
	removed_entry ; TILESET_JAPANESE_TITLE_SCREEN_2_CGB
	removed_entry ; TILESET_SOLID_TILES_2
	removed_entry ; TILESET_PLAYER
	removed_entry ; TILESET_RONALD
	removed_entry ; TILESET_TITLE_SCREEN
	removed_entry ; TILESET_TITLE_SCREEN_CGB
	removed_entry ; TILESET_COPYRIGHT
	removed_entry ; TILESET_NINTENDO
	removed_entry ; TILESET_COMPANIES
	removed_entry ; TILESET_SAM
	removed_entry ; TILESET_IMAKUNI
	removed_entry ; TILESET_NIKKI
	removed_entry ; TILESET_RICK
	removed_entry ; TILESET_KEN
	removed_entry ; TILESET_AMY
	removed_entry ; TILESET_ISAAC
	removed_entry ; TILESET_MITCH
	removed_entry ; TILESET_GENE
	removed_entry ; TILESET_MURRAY
	removed_entry ; TILESET_COURTNEY
	removed_entry ; TILESET_STEVE
	removed_entry ; TILESET_JACK
	removed_entry ; TILESET_ROD
	removed_entry ; TILESET_JOSEPH
	removed_entry ; TILESET_DAVID
	removed_entry ; TILESET_ERIK
	removed_entry ; TILESET_JOHN
	removed_entry ; TILESET_ADAM
	removed_entry ; TILESET_JONATHAN
	removed_entry ; TILESET_JOSHUA
	removed_entry ; TILESET_NICHOLAS
	removed_entry ; TILESET_BRANDON
	removed_entry ; TILESET_MATTHEW
	removed_entry ; TILESET_RYAN
	removed_entry ; TILESET_ANDREW
	removed_entry ; TILESET_CHRIS
	removed_entry ; TILESET_MICHAEL
	removed_entry ; TILESET_DANIEL
	removed_entry ; TILESET_ROBERT
	removed_entry ; TILESET_BRITTANY
	removed_entry ; TILESET_KRISTIN
	removed_entry ; TILESET_HEATHER
	removed_entry ; TILESET_SARA
	removed_entry ; TILESET_AMANDA
	removed_entry ; TILESET_JENNIFER
	removed_entry ; TILESET_JESSICA
	removed_entry ; TILESET_STEPHANIE
	removed_entry ; TILESET_AARON
	; the second game's booster packs
	tileset PremierPackGfx, 86
	tileset LegendsPackGfx, 95
	tileset LostIslePackGfx, 86
	tileset AssaultPackGfx, 95
	tileset FlightPackGfx, 96
	tileset RocketPackGfx, 68
	tileset AmbitionPackGfx, 86
	assert_table_length NUM_TILESETS
