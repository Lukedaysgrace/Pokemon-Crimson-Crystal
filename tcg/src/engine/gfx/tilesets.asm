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
	tileset PlayerGfx,                      36 ; TILESET_PLAYER
	tileset RonaldGfx,                      36 ; TILESET_RONALD
	removed_entry ; TILESET_TITLE_SCREEN
	removed_entry ; TILESET_TITLE_SCREEN_CGB
	removed_entry ; TILESET_COPYRIGHT
	removed_entry ; TILESET_NINTENDO
	removed_entry ; TILESET_COMPANIES
	tileset SamGfx,                         36 ; TILESET_SAM
	tileset ImakuniGfx,                     36 ; TILESET_IMAKUNI
	tileset NikkiGfx,                       36 ; TILESET_NIKKI
	tileset RickGfx,                        36 ; TILESET_RICK
	tileset KenGfx,                         36 ; TILESET_KEN
	tileset AmyGfx,                         36 ; TILESET_AMY
	tileset IsaacGfx,                       36 ; TILESET_ISAAC
	tileset MitchGfx,                       36 ; TILESET_MITCH
	tileset GeneGfx,                        36 ; TILESET_GENE
	tileset MurrayGfx,                      36 ; TILESET_MURRAY
	tileset CourtneyGfx,                    36 ; TILESET_COURTNEY
	tileset SteveGfx,                       36 ; TILESET_STEVE
	tileset JackGfx,                        36 ; TILESET_JACK
	tileset RodGfx,                         36 ; TILESET_ROD
	tileset JosephGfx,                      36 ; TILESET_JOSEPH
	tileset DavidGfx,                       36 ; TILESET_DAVID
	tileset ErikGfx,                        36 ; TILESET_ERIK
	tileset JohnGfx,                        36 ; TILESET_JOHN
	tileset AdamGfx,                        36 ; TILESET_ADAM
	tileset JonathanGfx,                    36 ; TILESET_JONATHAN
	tileset JoshuaGfx,                      36 ; TILESET_JOSHUA
	tileset NicholasGfx,                    36 ; TILESET_NICHOLAS
	tileset BrandonGfx,                     36 ; TILESET_BRANDON
	tileset MatthewGfx,                     36 ; TILESET_MATTHEW
	tileset RyanGfx,                        36 ; TILESET_RYAN
	tileset AndrewGfx,                      36 ; TILESET_ANDREW
	tileset ChrisGfx,                       36 ; TILESET_CHRIS
	tileset MichaelGfx,                     36 ; TILESET_MICHAEL
	tileset DanielGfx,                      36 ; TILESET_DANIEL
	tileset RobertGfx,                      36 ; TILESET_ROBERT
	tileset BrittanyGfx,                    36 ; TILESET_BRITTANY
	tileset KristinGfx,                     36 ; TILESET_KRISTIN
	tileset HeatherGfx,                     36 ; TILESET_HEATHER
	tileset SaraGfx,                        36 ; TILESET_SARA
	tileset AmandaGfx,                      36 ; TILESET_AMANDA
	tileset JenniferGfx,                    36 ; TILESET_JENNIFER
	tileset JessicaGfx,                     36 ; TILESET_JESSICA
	tileset StephanieGfx,                   36 ; TILESET_STEPHANIE
	tileset AaronGfx,                       36 ; TILESET_AARON
	; the second game's booster packs
	tileset PremierPackGfx, 86
	tileset LegendsPackGfx, 95
	tileset LostIslePackGfx, 86
	tileset AssaultPackGfx, 95
	tileset FlightPackGfx, 96
	tileset RocketPackGfx, 68
	tileset AmbitionPackGfx, 86
	assert_table_length NUM_TILESETS
