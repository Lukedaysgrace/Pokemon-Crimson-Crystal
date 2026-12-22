; Who looks like whom in the card clubs. Sprite IDs are all in use, so inside the
; clubs' map group some of them show TCG's characters (GetCardClubSprite in
; engine/tcg/characters.asm). What is not listed looks as usual.
; Made by tools/tcg/duelists.py.

	const_def
	const TcgAmy_CHARACTER
	const TcgChap_CHARACTER
	const TcgClerk_CHARACTER
	const TcgCourtney_CHARACTER
	const TcgDoctormason_CHARACTER
	const TcgGal_CHARACTER
	const TcgGene_CHARACTER
	const TcgGirl_CHARACTER
	const TcgHood_CHARACTER
	const TcgImakuni_CHARACTER
	const TcgIsaac_CHARACTER
	const TcgIshihara_CHARACTER
	const TcgJack_CHARACTER
	const TcgJoshua_CHARACTER
	const TcgKen_CHARACTER
	const TcgLad_CHARACTER
	const TcgLass1_CHARACTER
	const TcgLass2_CHARACTER
	const TcgLass3_CHARACTER
	const TcgMan_CHARACTER
	const TcgMania_CHARACTER
	const TcgMitch_CHARACTER
	const TcgMurray_CHARACTER
	const TcgNikki_CHARACTER
	const TcgPappy_CHARACTER
	const TcgRick_CHARACTER
	const TcgRod_CHARACTER
	const TcgRonald_CHARACTER
	const TcgSpecs_CHARACTER
	const TcgSteve_CHARACTER
	const TcgSwimmer_CHARACTER
	const TcgTech_CHARACTER
	const TcgYoungster_CHARACTER
	const CUP_OPPONENT_CHARACTER ; whoever PickCupOpponent picked

CardClubCharacters:
	card_character TCG_ROCK_CLUB, SPRITE_COOLTRAINER_M, TcgMania
	card_character TCG_ROCK_CLUB, SPRITE_COOLTRAINER_F, TcgYoungster
	card_character TCG_ROCK_CLUB, SPRITE_YOUNGSTER, TcgMan
	card_character TCG_ROCK_CLUB, SPRITE_LASS, TcgGene
	card_character TCG_GRASS_CLUB, SPRITE_COOLTRAINER_M, TcgGirl
	card_character TCG_GRASS_CLUB, SPRITE_COOLTRAINER_F, TcgLass2
	card_character TCG_GRASS_CLUB, SPRITE_YOUNGSTER, TcgLass1
	card_character TCG_GRASS_CLUB, SPRITE_LASS, TcgNikki
	card_character TCG_LIGHTNING_CLUB, SPRITE_COOLTRAINER_M, TcgGirl
	card_character TCG_LIGHTNING_CLUB, SPRITE_COOLTRAINER_F, TcgHood
	card_character TCG_LIGHTNING_CLUB, SPRITE_YOUNGSTER, TcgHood
	card_character TCG_LIGHTNING_CLUB, SPRITE_LASS, TcgIsaac
	card_character TCG_PSYCHIC_CLUB, SPRITE_COOLTRAINER_M, TcgYoungster
	card_character TCG_PSYCHIC_CLUB, SPRITE_COOLTRAINER_F, TcgLad
	card_character TCG_PSYCHIC_CLUB, SPRITE_YOUNGSTER, TcgGirl
	card_character TCG_PSYCHIC_CLUB, SPRITE_LASS, TcgMurray
	card_character TCG_WATER_CLUB, SPRITE_COOLTRAINER_M, TcgSwimmer
	card_character TCG_WATER_CLUB, SPRITE_COOLTRAINER_F, TcgSwimmer
	card_character TCG_WATER_CLUB, SPRITE_YOUNGSTER, TcgJoshua
	card_character TCG_WATER_CLUB, SPRITE_LASS, TcgAmy
	card_character TCG_FIGHTING_CLUB, SPRITE_COOLTRAINER_M, TcgMania
	card_character TCG_FIGHTING_CLUB, SPRITE_COOLTRAINER_F, TcgMania
	card_character TCG_FIGHTING_CLUB, SPRITE_YOUNGSTER, TcgLass3
	card_character TCG_FIGHTING_CLUB, SPRITE_LASS, TcgMitch
	card_character TCG_SCIENCE_CLUB, SPRITE_COOLTRAINER_M, TcgTech
	card_character TCG_SCIENCE_CLUB, SPRITE_COOLTRAINER_F, TcgTech
	card_character TCG_SCIENCE_CLUB, SPRITE_YOUNGSTER, TcgTech
	card_character TCG_SCIENCE_CLUB, SPRITE_LASS, TcgRick
	card_character TCG_FIRE_CLUB, SPRITE_COOLTRAINER_M, TcgLad
	card_character TCG_FIRE_CLUB, SPRITE_COOLTRAINER_F, TcgSpecs
	card_character TCG_FIRE_CLUB, SPRITE_YOUNGSTER, TcgYoungster
	card_character TCG_FIRE_CLUB, SPRITE_LASS, TcgKen
	card_character TCG_MASON_LABORATORY, SPRITE_GRAMPS, TcgDoctormason
	card_character TCG_MASON_LABORATORY, SPRITE_SCIENTIST, TcgTech
	card_character TCG_DECK_MACHINE_ROOM, SPRITE_SCIENTIST, TcgTech
	card_character TCG_CHALLENGE_HALL, SPRITE_TEACHER, TcgGal
	card_character TCG_CHALLENGE_HALL, SPRITE_POKEFAN_M, TcgMan
	card_character TCG_CHALLENGE_HALL, SPRITE_COOLTRAINER_M, CUP_OPPONENT
	card_character TCG_POKEMON_DOME, SPRITE_COOLTRAINER_F, TcgCourtney
	card_character TCG_POKEMON_DOME, SPRITE_YOUNGSTER, TcgSteve
	card_character TCG_POKEMON_DOME, SPRITE_SUPER_NERD, TcgJack
	card_character TCG_POKEMON_DOME, SPRITE_GENTLEMAN, TcgRod
	card_character TCG_POKEMON_DOME, SPRITE_COOLTRAINER_M, TcgRonald
	card_character TCG_ROCK_CLUB_ENTRANCE, SPRITE_CLERK, TcgClerk
	card_character TCG_ROCK_CLUB_ENTRANCE, SPRITE_SUPER_NERD, TcgIshihara
	card_character TCG_ROCK_CLUB_ENTRANCE, SPRITE_COOLTRAINER_M, TcgRonald
	card_character TCG_ROCK_CLUB_ENTRANCE, SPRITE_ROCKER, TcgImakuni
	card_character TCG_GRASS_CLUB_ENTRANCE, SPRITE_CLERK, TcgClerk
	card_character TCG_GRASS_CLUB_ENTRANCE, SPRITE_SUPER_NERD, TcgLass2
	card_character TCG_GRASS_CLUB_ENTRANCE, SPRITE_COOLTRAINER_M, TcgRonald
	card_character TCG_GRASS_CLUB_ENTRANCE, SPRITE_ROCKER, TcgImakuni
	card_character TCG_LIGHTNING_CLUB_ENTRANCE, SPRITE_CLERK, TcgClerk
	card_character TCG_LIGHTNING_CLUB_ENTRANCE, SPRITE_SUPER_NERD, TcgChap
	card_character TCG_LIGHTNING_CLUB_ENTRANCE, SPRITE_COOLTRAINER_M, TcgRonald
	card_character TCG_LIGHTNING_CLUB_ENTRANCE, SPRITE_ROCKER, TcgImakuni
	card_character TCG_PSYCHIC_CLUB_ENTRANCE, SPRITE_CLERK, TcgClerk
	card_character TCG_PSYCHIC_CLUB_ENTRANCE, SPRITE_SUPER_NERD, TcgPappy
	card_character TCG_PSYCHIC_CLUB_ENTRANCE, SPRITE_COOLTRAINER_M, TcgRonald
	card_character TCG_PSYCHIC_CLUB_ENTRANCE, SPRITE_ROCKER, TcgImakuni
	card_character TCG_WATER_CLUB_ENTRANCE, SPRITE_CLERK, TcgClerk
	card_character TCG_WATER_CLUB_ENTRANCE, SPRITE_SUPER_NERD, TcgGal
	card_character TCG_WATER_CLUB_ENTRANCE, SPRITE_COOLTRAINER_M, TcgRonald
	card_character TCG_WATER_CLUB_ENTRANCE, SPRITE_ROCKER, TcgImakuni
	card_character TCG_FIGHTING_CLUB_ENTRANCE, SPRITE_CLERK, TcgClerk
	card_character TCG_FIGHTING_CLUB_ENTRANCE, SPRITE_SUPER_NERD, TcgMan
	card_character TCG_FIGHTING_CLUB_ENTRANCE, SPRITE_COOLTRAINER_M, TcgRonald
	card_character TCG_FIGHTING_CLUB_ENTRANCE, SPRITE_ROCKER, TcgImakuni
	card_character TCG_SCIENCE_CLUB_ENTRANCE, SPRITE_CLERK, TcgClerk
	card_character TCG_SCIENCE_CLUB_ENTRANCE, SPRITE_SUPER_NERD, TcgSpecs
	card_character TCG_SCIENCE_CLUB_ENTRANCE, SPRITE_COOLTRAINER_M, TcgRonald
	card_character TCG_SCIENCE_CLUB_ENTRANCE, SPRITE_ROCKER, TcgImakuni
	card_character TCG_FIRE_CLUB_ENTRANCE, SPRITE_CLERK, TcgClerk
	card_character TCG_FIRE_CLUB_ENTRANCE, SPRITE_SUPER_NERD, TcgYoungster
	card_character TCG_FIRE_CLUB_ENTRANCE, SPRITE_COOLTRAINER_M, TcgRonald
	card_character TCG_FIRE_CLUB_ENTRANCE, SPRITE_ROCKER, TcgImakuni
	db -1
