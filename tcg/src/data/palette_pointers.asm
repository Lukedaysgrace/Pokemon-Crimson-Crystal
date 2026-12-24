; \1 = palette pointer
; \2 = number of palettes
; \3 = number of OBJ colors
MACRO palette_pointer
	dwb \1, BANK(\1) - BANK(Palettes)
	db (\2 << 4) + \3
ENDM

Palettes:
	table_width 4
	removed_entry ; PALETTE_DEFAULT_CGB
	removed_entry ; PALETTE_OVERWORLD_MAP
	removed_entry ; PALETTE_MASON_LABORATORY
	removed_entry ; PALETTE_ISHIHARAS_HOUSE
	removed_entry ; PALETTE_FIGHTING_CLUB_ENTRANCE
	removed_entry ; PALETTE_ROCK_CLUB_ENTRANCE
	removed_entry ; PALETTE_WATER_CLUB_ENTRANCE
	removed_entry ; PALETTE_LIGHTNING_CLUB_ENTRANCE
	removed_entry ; PALETTE_GRASS_CLUB_ENTRANCE
	removed_entry ; PALETTE_PSYCHIC_CLUB_ENTRANCE
	removed_entry ; PALETTE_SCIENCE_CLUB_ENTRANCE
	removed_entry ; PALETTE_FIRE_CLUB_ENTRANCE
	removed_entry ; PALETTE_CLUB_LOBBY
	removed_entry ; PALETTE_FIGHTING_CLUB
	removed_entry ; PALETTE_ROCK_CLUB
	removed_entry ; PALETTE_WATER_CLUB
	removed_entry ; PALETTE_LIGHTNING_CLUB
	removed_entry ; PALETTE_GRASS_CLUB
	removed_entry ; PALETTE_PSYCHIC_CLUB
	removed_entry ; PALETTE_SCIENCE_CLUB
	removed_entry ; PALETTE_FIRE_CLUB
	removed_entry ; PALETTE_CHALLENGE_HALL
	removed_entry ; PALETTE_POKEMON_DOME_ENTRANCE
	removed_entry ; PALETTE_POKEMON_DOME
	removed_entry ; PALETTE_HALL_OF_HONOR
	removed_entry ; PALETTE_TITLE_SCREEN
	removed_entry ; PALETTE_COPYRIGHT
	removed_entry ; PALETTE_NINTENDO
	removed_entry ; PALETTE_COMPANIES
	removed_entry ; PALETTE_OVERWORLD_OAM
	removed_entry ; PALETTE_TITLE_SCREEN_ORBS
	palette_pointer GlowPal,                   1, 1 ; PALETTE_GLOW
	palette_pointer ParalysisPal,              1, 1 ; PALETTE_PARALYSIS
	palette_pointer SleepPal,                  1, 1 ; PALETTE_SLEEP
	palette_pointer StarPal,                   1, 1 ; PALETTE_STAR
	palette_pointer PoisonPal,                 1, 1 ; PALETTE_POISON
	palette_pointer HitPal,                    1, 1 ; PALETTE_HIT
	palette_pointer DamagePal,                 1, 1 ; PALETTE_DAMAGE
	palette_pointer ThunderPal,                1, 1 ; PALETTE_THUNDER
	palette_pointer LightningPal,              1, 1 ; PALETTE_LIGHTNING
	palette_pointer SparkPal,                  1, 1 ; PALETTE_SPARK
	palette_pointer BigLightningPal,           1, 1 ; PALETTE_BIG_LIGHTNING
	palette_pointer FlamePal,                  1, 1 ; PALETTE_FLAME
	palette_pointer FireSpinPal,               1, 1 ; PALETTE_FIRE_SPIN
	palette_pointer FireBirdPal,               1, 1 ; PALETTE_FIRE_BIRD
	palette_pointer WaterDropPal,              1, 1 ; PALETTE_WATER_DROP
	palette_pointer WaterGunPal,               1, 1 ; PALETTE_WATER_GUN
	palette_pointer WhirlpoolPal,              1, 1 ; PALETTE_WHIRLPOOL
	palette_pointer HydroPumpPal,              1, 1 ; PALETTE_HYDRO_PUMP
	palette_pointer SnowPal,                   1, 1 ; PALETTE_SNOW
	palette_pointer PsychicPal,                1, 1 ; PALETTE_PSYCHIC
	palette_pointer LeerPal,                   1, 1 ; PALETTE_LEER
	palette_pointer BeamPal,                   1, 1 ; PALETTE_BEAM
	palette_pointer HyperBeamPal,              1, 1 ; PALETTE_HYPER_BEAM
	palette_pointer RockThrowPal,              1, 1 ; PALETTE_ROCK_THROW
	palette_pointer PunchPal,                  1, 1 ; PALETTE_PUNCH
	palette_pointer StretchKickPal,            1, 1 ; PALETTE_STRETCH_KICK
	palette_pointer SlashPal,                  1, 1 ; PALETTE_SLASH
	palette_pointer WhipPal,                   1, 1 ; PALETTE_WHIP
	palette_pointer SonicboomPal,              1, 1 ; PALETTE_SONICBOOM
	palette_pointer DrillPal,                  1, 1 ; PALETTE_DRILL
	palette_pointer PotPal,                    1, 1 ; PALETTE_POT
	palette_pointer BonePal,                   1, 1 ; PALETTE_BONE
	palette_pointer PlanetPal,                 1, 1 ; PALETTE_PLANET
	palette_pointer NeedlesPal,                1, 1 ; PALETTE_NEEDLES
	palette_pointer WhiteGasPal,               1, 1 ; PALETTE_WHITE_GAS
	palette_pointer PowderPal,                 1, 1 ; PALETTE_POWDER
	palette_pointer GooPal,                    1, 1 ; PALETTE_GOO
	palette_pointer BubblePal,                 1, 1 ; PALETTE_BUBBLE
	palette_pointer StringPal,                 1, 1 ; PALETTE_STRING
	palette_pointer HeartPal,                  1, 1 ; PALETTE_HEART
	palette_pointer LurePal,                   1, 1 ; PALETTE_LURE
	palette_pointer SkullPal,                  1, 1 ; PALETTE_SKULL
	palette_pointer SmallStarPal,              1, 1 ; PALETTE_SMALL_STAR
	palette_pointer NotePal,                   1, 1 ; PALETTE_NOTE
	palette_pointer SoundPal,                  1, 1 ; PALETTE_SOUND
	palette_pointer PetalPal,                  1, 1 ; PALETTE_PETAL
	palette_pointer ProtectPal,                1, 1 ; PALETTE_PROTECT
	palette_pointer BarrierPal,                1, 1 ; PALETTE_BARRIER
	palette_pointer SpeedPal,                  1, 1 ; PALETTE_SPEED
	palette_pointer WhirlwindPal,              1, 1 ; PALETTE_WHIRLWIND
	palette_pointer CryPal,                    1, 1 ; PALETTE_CRY
	palette_pointer QuestionMarkPal,           1, 1 ; PALETTE_QUESTION_MARK
	palette_pointer ExplosionPal,              1, 1 ; PALETTE_EXPLOSION
	palette_pointer HealPal,                   1, 1 ; PALETTE_HEAL
	palette_pointer DrainPal,                  1, 1 ; PALETTE_DRAIN
	palette_pointer DarkGasPal,                1, 1 ; PALETTE_DARK_GAS
	palette_pointer SmallGlowPal,              1, 1 ; PALETTE_SMALL_GLOW
	palette_pointer BallPal,                   1, 1 ; PALETTE_BALL
	palette_pointer CatPawPal,                 1, 1 ; PALETTE_CAT_PAW
	palette_pointer WavePal,                   1, 1 ; PALETTE_WAVE
	palette_pointer DuelCardPal,               1, 1 ; PALETTE_DUEL_CARD
	palette_pointer CoinPal,                   1, 1 ; PALETTE_COIN
	palette_pointer DuelResultPal,             1, 1 ; PALETTE_DUEL_RESULT
	removed_entry ; PALETTE_TEST_BLACK_RED
	removed_entry ; PALETTE_TEST_WHITE_RED
	removed_entry ; PALETTE_TEST_BLACK_GREEN
	removed_entry ; PALETTE_TEST_WHITE_GREEN
	removed_entry ; PALETTE_TEST_COLOR_WHEEL
	removed_entry ; PALETTE_COLOR_TEST
	removed_entry ; PALETTE_JAPANESE_TITLE_SCREEN_CGB
	palette_pointer ColosseumBoosterPal,       7, 0 ; PALETTE_COLOSSEUM_BOOSTER_CGB
	palette_pointer EvolutionBoosterPal,       7, 0 ; PALETTE_EVOLUTION_BOOSTER_CGB
	palette_pointer MysteryBoosterPal,         7, 0 ; PALETTE_MYSTERY_BOOSTER_CGB
	palette_pointer LaboratoryBoosterPal,      7, 0 ; PALETTE_LABORATORY_BOOSTER_CGB
	removed_entry ; PALETTE_CHARIZARD_INTRO_CGB
	removed_entry ; PALETTE_SCYTHER_INTRO_CGB
	removed_entry ; PALETTE_AERODACTYL_INTRO_CGB
	palette_pointer DefaultDmgPal,             0, 1 ; PALETTE_DEFAULT_DMG
	removed_entry ; PALETTE_JAPANESE_TITLE_SCREEN_DMG
	removed_entry ; PALETTE_COLOR_PALETTE
	removed_entry ; PALETTE_GB_LINK_BG
	removed_entry ; PALETTE_GB_PRINTER_BG
	removed_entry ; PALETTE_CARD_POP_BG
	removed_entry ; PALETTE_GB_LINK_OAM
	removed_entry ; PALETTE_GB_PRINTER_OAM
	removed_entry ; PALETTE_CARD_POP_OAM
	palette_pointer BoosterOAMPal,             1, 0 ; PALETTE_BOOSTER_OAM
	removed_entry ; PALETTE_MEDALS
	palette_pointer PlayerPicPal,              1, 0 ; PALETTE_PLAYER_PIC
	palette_pointer LinkOppPicPal,             1, 0 ; PALETTE_LINK_OPP_PIC
	palette_pointer RonaldPicPal,              1, 0 ; PALETTE_RONALD_PIC
	palette_pointer SamPicPal,                 1, 0 ; PALETTE_SAM_PIC
	palette_pointer ImakuniPicPal,             1, 0 ; PALETTE_IMAKUNI_PIC
	palette_pointer NikkiPicPal,               1, 0 ; PALETTE_NIKKI_PIC
	palette_pointer RickPicPal,                1, 0 ; PALETTE_RICK_PIC
	palette_pointer KenPicPal,                 1, 0 ; PALETTE_KEN_PIC
	palette_pointer AmyPicPal,                 1, 0 ; PALETTE_AMY_PIC
	palette_pointer IsaacPicPal,               1, 0 ; PALETTE_ISAAC_PIC
	palette_pointer MitchPicPal,               1, 0 ; PALETTE_MITCH_PIC
	palette_pointer GenePicPal,                1, 0 ; PALETTE_GENE_PIC
	palette_pointer MurrayPicPal,              1, 0 ; PALETTE_MURRAY_PIC
	palette_pointer CourtneyPicPal,            1, 0 ; PALETTE_COURTNEY_PIC
	palette_pointer StevePicPal,               1, 0 ; PALETTE_STEVE_PIC
	palette_pointer JackPicPal,                1, 0 ; PALETTE_JACK_PIC
	palette_pointer RodPicPal,                 1, 0 ; PALETTE_ROD_PIC
	palette_pointer JosephPicPal,              1, 0 ; PALETTE_JOSEPH_PIC
	palette_pointer DavidPicPal,               1, 0 ; PALETTE_DAVID_PIC
	palette_pointer ErikPicPal,                1, 0 ; PALETTE_ERIK_PIC
	palette_pointer JohnPicPal,                1, 0 ; PALETTE_JOHN_PIC
	palette_pointer AdamPicPal,                1, 0 ; PALETTE_ADAM_PIC
	palette_pointer JonathanPicPal,            1, 0 ; PALETTE_JONATHAN_PIC
	palette_pointer JoshuaPicPal,              1, 0 ; PALETTE_JOSHUA_PIC
	palette_pointer NicholasPicPal,            1, 0 ; PALETTE_NICHOLAS_PIC
	palette_pointer BrandonPicPal,             1, 0 ; PALETTE_BRANDON_PIC
	palette_pointer MatthewPicPal,             1, 0 ; PALETTE_MATTHEW_PIC
	palette_pointer RyanPicPal,                1, 0 ; PALETTE_RYAN_PIC
	palette_pointer AndrewPicPal,              1, 0 ; PALETTE_ANDREW_PIC
	palette_pointer ChrisPicPal,               1, 0 ; PALETTE_CHRIS_PIC
	palette_pointer MichaelPicPal,             1, 0 ; PALETTE_MICHAEL_PIC
	palette_pointer DanielPicPal,              1, 0 ; PALETTE_DANIEL_PIC
	palette_pointer RobertPicPal,              1, 0 ; PALETTE_ROBERT_PIC
	palette_pointer BrittanyPicPal,            1, 0 ; PALETTE_BRITTANY_PIC
	palette_pointer KristinPicPal,             1, 0 ; PALETTE_KRISTIN_PIC
	palette_pointer HeatherPicPal,             1, 0 ; PALETTE_HEATHER_PIC
	palette_pointer SaraPicPal,                1, 0 ; PALETTE_SARA_PIC
	palette_pointer AmandaPicPal,              1, 0 ; PALETTE_AMANDA_PIC
	palette_pointer JenniferPicPal,            1, 0 ; PALETTE_JENNIFER_PIC
	palette_pointer JessicaPicPal,             1, 0 ; PALETTE_JESSICA_PIC
	palette_pointer StephaniePicPal,           1, 0 ; PALETTE_STEPHANIE_PIC
	palette_pointer AaronPicPal,               1, 0 ; PALETTE_AARON_PIC
	palette_pointer Duel110Pal, 1, 2 ; PALETTE_DUEL_110
	palette_pointer Duel114Pal, 1, 2 ; PALETTE_DUEL_114
	palette_pointer Duel115Pal, 1, 3 ; PALETTE_DUEL_115
	palette_pointer Duel116Pal, 1, 3 ; PALETTE_DUEL_116
	palette_pointer Duel117Pal, 1, 3 ; PALETTE_DUEL_117
	palette_pointer Duel118Pal, 1, 3 ; PALETTE_DUEL_118
	palette_pointer Duel119Pal, 1, 3 ; PALETTE_DUEL_119
	palette_pointer Duel11APal, 1, 2 ; PALETTE_DUEL_11A
	palette_pointer Duel11BPal, 1, 1 ; PALETTE_DUEL_11B
	palette_pointer Duel11CPal, 1, 2 ; PALETTE_DUEL_11C
	palette_pointer Duel11DPal, 1, 1 ; PALETTE_DUEL_11D
	palette_pointer Duel11EPal, 1, 2 ; PALETTE_DUEL_11E
	palette_pointer Duel11FPal, 1, 2 ; PALETTE_DUEL_11F
	palette_pointer Duel120Pal, 1, 3 ; PALETTE_DUEL_120
	palette_pointer Duel121Pal, 1, 3 ; PALETTE_DUEL_121
	palette_pointer Duel122Pal, 1, 3 ; PALETTE_DUEL_122
	palette_pointer Duel123Pal, 1, 3 ; PALETTE_DUEL_123
	palette_pointer Duel124Pal, 1, 1 ; PALETTE_DUEL_124
	palette_pointer Duel125Pal, 1, 2 ; PALETTE_DUEL_125
	palette_pointer Duel126Pal, 1, 3 ; PALETTE_DUEL_126
	palette_pointer Duel127Pal, 1, 3 ; PALETTE_DUEL_127
	palette_pointer Duel0E6Pal, 1, 2 ; PALETTE_DUEL_0E6
	palette_pointer Duel129Pal, 1, 3 ; PALETTE_DUEL_129
	palette_pointer Duel12APal, 1, 3 ; PALETTE_DUEL_12A
	palette_pointer Duel12BPal, 1, 3 ; PALETTE_DUEL_12B
	palette_pointer Duel12CPal, 1, 2 ; PALETTE_DUEL_12C
	palette_pointer Duel12DPal, 1, 2 ; PALETTE_DUEL_12D
	palette_pointer Duel12EPal, 1, 3 ; PALETTE_DUEL_12E
	palette_pointer Duel12FPal, 1, 1 ; PALETTE_DUEL_12F
	palette_pointer Duel130Pal, 1, 3 ; PALETTE_DUEL_130
	palette_pointer Duel131Pal, 1, 2 ; PALETTE_DUEL_131
	palette_pointer Duel132Pal, 1, 2 ; PALETTE_DUEL_132
	palette_pointer Duel133Pal, 1, 2 ; PALETTE_DUEL_133
	palette_pointer Duel134Pal, 1, 3 ; PALETTE_DUEL_134
	; the second game's booster packs
	palette_pointer PremierPackPal, 6, 0
	palette_pointer LegendsPackPal, 6, 0
	palette_pointer LostIslePackPal, 6, 0
	palette_pointer AssaultPackPal, 6, 0
	palette_pointer FlightPackPal, 6, 0
	palette_pointer RocketPackPal, 6, 0
	palette_pointer AmbitionPackPal, 6, 0
	palette_pointer BoosterGROAMPal, 1, 0
	assert_table_length NUM_PALETTES
