; \1 = pointer
; \2 = tileset
MACRO tilemap
	dwb \1, BANK(\1) - BANK(Tilemaps)
	db \2
ENDM

Tilemaps:
	table_width 4
	removed_entry ; TILEMAP_OVERWORLD_MAP
	removed_entry ; TILEMAP_OVERWORLD_MAP_CGB
	removed_entry ; TILEMAP_MASON_LABORATORY
	removed_entry ; TILEMAP_MASON_LABORATORY_CGB
	removed_entry ; TILEMAP_CHALLENGE_MACHINE_MAP_EVENT
	removed_entry ; TILEMAP_CHALLENGE_MACHINE_MAP_EVENT_CGB
	removed_entry ; TILEMAP_DECK_MACHINE_ROOM
	removed_entry ; TILEMAP_DECK_MACHINE_ROOM_CGB
	removed_entry ; TILEMAP_DECK_MACHINE_MAP_EVENT
	removed_entry ; TILEMAP_DECK_MACHINE_MAP_EVENT_CGB
	removed_entry ; TILEMAP_ISHIHARA
	removed_entry ; TILEMAP_ISHIHARA_CGB
	removed_entry ; TILEMAP_FIGHTING_CLUB_ENTRANCE
	removed_entry ; TILEMAP_FIGHTING_CLUB_ENTRANCE_CGB
	removed_entry ; TILEMAP_ROCK_CLUB_ENTRANCE
	removed_entry ; TILEMAP_ROCK_CLUB_ENTRANCE_CGB
	removed_entry ; TILEMAP_WATER_CLUB_ENTRANCE
	removed_entry ; TILEMAP_WATER_CLUB_ENTRANCE_CGB
	removed_entry ; TILEMAP_LIGHTNING_CLUB_ENTRANCE
	removed_entry ; TILEMAP_LIGHTNING_CLUB_ENTRANCE_CGB
	removed_entry ; TILEMAP_GRASS_CLUB_ENTRANCE
	removed_entry ; TILEMAP_GRASS_CLUB_ENTRANCE_CGB
	removed_entry ; TILEMAP_PSYCHIC_CLUB_ENTRANCE
	removed_entry ; TILEMAP_PSYCHIC_CLUB_ENTRANCE_CGB
	removed_entry ; TILEMAP_SCIENCE_CLUB_ENTRANCE
	removed_entry ; TILEMAP_SCIENCE_CLUB_ENTRANCE_CGB
	removed_entry ; TILEMAP_FIRE_CLUB_ENTRANCE
	removed_entry ; TILEMAP_FIRE_CLUB_ENTRANCE_CGB
	removed_entry ; TILEMAP_CHALLENGE_HALL_ENTRANCE
	removed_entry ; TILEMAP_CHALLENGE_HALL_ENTRANCE_CGB
	removed_entry ; TILEMAP_CLUB_LOBBY
	removed_entry ; TILEMAP_CLUB_LOBBY_CGB
	removed_entry ; TILEMAP_FIGHTING_CLUB
	removed_entry ; TILEMAP_FIGHTING_CLUB_CGB
	removed_entry ; TILEMAP_ROCK_CLUB
	removed_entry ; TILEMAP_ROCK_CLUB_CGB
	removed_entry ; TILEMAP_WATER_CLUB
	removed_entry ; TILEMAP_WATER_CLUB_CGB
	removed_entry ; TILEMAP_LIGHTNING_CLUB
	removed_entry ; TILEMAP_LIGHTNING_CLUB_CGB
	removed_entry ; TILEMAP_GRASS_CLUB
	removed_entry ; TILEMAP_GRASS_CLUB_CGB
	removed_entry ; TILEMAP_PSYCHIC_CLUB
	removed_entry ; TILEMAP_PSYCHIC_CLUB_CGB
	removed_entry ; TILEMAP_SCIENCE_CLUB
	removed_entry ; TILEMAP_SCIENCE_CLUB_CGB
	removed_entry ; TILEMAP_FIRE_CLUB
	removed_entry ; TILEMAP_FIRE_CLUB_CGB
	removed_entry ; TILEMAP_CHALLENGE_HALL
	removed_entry ; TILEMAP_CHALLENGE_HALL_CGB
	removed_entry ; TILEMAP_POKEMON_DOME_ENTRANCE
	removed_entry ; TILEMAP_POKEMON_DOME_ENTRANCE_CGB
	removed_entry ; TILEMAP_POKEMON_DOME_DOOR_MAP_EVENT
	removed_entry ; TILEMAP_POKEMON_DOME_DOOR_MAP_EVENT_CGB
	removed_entry ; TILEMAP_POKEMON_DOME
	removed_entry ; TILEMAP_POKEMON_DOME_CGB
	removed_entry ; TILEMAP_HALL_OF_HONOR_DOOR_MAP_EVENT
	removed_entry ; TILEMAP_HALL_OF_HONOR_DOOR_MAP_EVENT_CGB
	removed_entry ; TILEMAP_HALL_OF_HONOR
	removed_entry ; TILEMAP_HALL_OF_HONOR_CGB
	removed_entry ; TILEMAP_CARD_POP_CGB
	removed_entry ; TILEMAP_CARD_POP
	removed_entry ; TILEMAP_GRASS_MEDAL
	removed_entry ; TILEMAP_SCIENCE_MEDAL
	removed_entry ; TILEMAP_FIRE_MEDAL
	removed_entry ; TILEMAP_WATER_MEDAL
	removed_entry ; TILEMAP_LIGHTNING_MEDAL
	removed_entry ; TILEMAP_FIGHTING_MEDAL
	removed_entry ; TILEMAP_ROCK_MEDAL
	removed_entry ; TILEMAP_PSYCHIC_MEDAL
	removed_entry ; TILEMAP_GAMEBOY_LINK_CGB
	removed_entry ; TILEMAP_GAMEBOY_LINK
	removed_entry ; TILEMAP_GAMEBOY_LINK_CONNECTING_CGB
	removed_entry ; TILEMAP_GAMEBOY_LINK_CONNECTING
	removed_entry ; TILEMAP_GAMEBOY_PRINTER_CGB
	removed_entry ; TILEMAP_GAMEBOY_PRINTER
	tilemap ColosseumTilemap,                  TILESET_COLOSSEUM_1                 ; TILEMAP_COLOSSEUM
	tilemap ColosseumCGBTilemap,               TILESET_COLOSSEUM_2                 ; TILEMAP_COLOSSEUM_CGB
	tilemap EvolutionTilemap,                  TILESET_EVOLUTION_1                 ; TILEMAP_EVOLUTION
	tilemap EvolutionCGBTilemap,               TILESET_EVOLUTION_2                 ; TILEMAP_EVOLUTION_CGB
	tilemap MysteryTilemap,                    TILESET_MYSTERY_1                   ; TILEMAP_MYSTERY
	tilemap MysteryCGBTilemap,                 TILESET_MYSTERY_2                   ; TILEMAP_MYSTERY_CGB
	tilemap LaboratoryTilemap,                 TILESET_LABORATORY_1                ; TILEMAP_LABORATORY
	tilemap LaboratoryCGBTilemap,              TILESET_LABORATORY_2                ; TILEMAP_LABORATORY_CGB
	removed_entry ; TILEMAP_CHARIZARD_INTRO
	removed_entry ; TILEMAP_CHARIZARD_INTRO_CGB
	removed_entry ; TILEMAP_SCYTHER_INTRO
	removed_entry ; TILEMAP_SCYTHER_INTRO_CGB
	removed_entry ; TILEMAP_AERODACTYL_INTRO
	removed_entry ; TILEMAP_AERODACTYL_INTRO_CGB
	removed_entry ; TILEMAP_JAPANESE_TITLE_SCREEN
	removed_entry ; TILEMAP_JAPANESE_TITLE_SCREEN_CGB
	removed_entry ; TILEMAP_SOLID_TILES_1
	removed_entry ; TILEMAP_SOLID_TILES_2
	removed_entry ; TILEMAP_SOLID_TILES_3
	removed_entry ; TILEMAP_JAPANESE_TITLE_SCREEN_2
	removed_entry ; TILEMAP_JAPANESE_TITLE_SCREEN_2_CGB
	removed_entry ; TILEMAP_SOLID_TILES_4
	tilemap PlayerTilemap,                     TILESET_PLAYER                      ; TILEMAP_PLAYER
	tilemap OpponentTilemap,                   TILESET_RONALD                      ; TILEMAP_OPPONENT
	removed_entry ; TILEMAP_TITLE_SCREEN
	removed_entry ; TILEMAP_TITLE_SCREEN_CGB
	removed_entry ; TILEMAP_COPYRIGHT
	removed_entry ; TILEMAP_COPYRIGHT_CGB
	removed_entry ; TILEMAP_NINTENDO
	removed_entry ; TILEMAP_COMPANIES
	; the second game's booster packs
	tilemap PremierPackTilemap, TILESET_PREMIER_PACK
	tilemap LegendsPackTilemap, TILESET_LEGENDS_PACK
	tilemap LostIslePackTilemap, TILESET_LOST_ISLE_PACK
	tilemap AssaultPackTilemap, TILESET_ASSAULT_PACK
	tilemap FlightPackTilemap, TILESET_FLIGHT_PACK
	tilemap RocketPackTilemap, TILESET_ROCKET_PACK
	tilemap AmbitionPackTilemap, TILESET_AMBITION_PACK
	assert_table_length NUM_TILEMAPS
