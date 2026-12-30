; Valid sprite IDs for each map group.
; Maps with environment ROUTE or TOWN can only use these sprites.

OutdoorSprites:
; entries correspond to map groups
	dw OlivineGroupSprites
	dw MahoganyGroupSprites
	dw DungeonsGroupSprites
	dw EcruteakGroupSprites
	dw BlackthornGroupSprites
	dw CinnabarGroupSprites
	dw CeruleanGroupSprites
	dw AzaleaGroupSprites
	dw LakeOfRageGroupSprites
	dw VioletGroupSprites
	dw GoldenrodGroupSprites
	dw VermilionGroupSprites
	dw PalletGroupSprites
	dw PewterGroupSprites
	dw FastShipGroupSprites
	dw IndigoGroupSprites
	dw FuchsiaGroupSprites
	dw LavenderGroupSprites
	dw SilverGroupSprites
	dw CableClubGroupSprites
	dw CeladonGroupSprites
	dw CianwoodGroupSprites
	dw ViridianGroupSprites
	dw NewBarkGroupSprites
	dw SaffronGroupSprites
	dw CherrygroveGroupSprites

PalletGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_RED
	db SPRITE_FAMICOM
	db SPRITE_POKEDEX
	db SPRITE_UNUSED_11
	db SPRITE_KAREN
	db SPRITE_NURSE
	db SPRITE_NONE ; free slot
	db SPRITE_BIG_LAPRAS
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_TEACHER
	db SPRITE_FAT_GUY ; Pallet Town non-trainer NPC
	db SPRITE_SCHOOL_BOY ; Route 1
	db SPRITE_BLUE
	db SPRITE_GRAMPS
	db SPRITE_BUG_CATCHER
	db SPRITE_COOLTRAINER_F_NEW
	db SPRITE_SWIMMER_GIRL
	db SPRITE_SWIMMER_GUY
	db SPRITE_POKE_BALL
	db SPRITE_FRUIT_TREE

ViridianGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_SILVER_TROPHY
	db SPRITE_FAMICOM
	db SPRITE_POKEDEX
	db SPRITE_DRAGOON ; Viridian City battle; keep animated facings in bank 1
	db SPRITE_BIRD ; Viridian City battle
	db SPRITE_COOLTRAINER_M_NEW ; Viridian City battle
	db SPRITE_COOLTRAINER_F_NEW ; Viridian City battle
	db SPRITE_BIG_LAPRAS
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_POKEFAN_M ; Route 2 blocker
	db SPRITE_FAT_GUY ; Viridian City non-trainer NPC
	db SPRITE_YOUNGSTER
	db SPRITE_BLUE
	db SPRITE_GRAMPS
	db SPRITE_BUG_CATCHER
	db SPRITE_FIREBREATHER_NEW
	db SPRITE_ZANGOOSE ; forest rivalry; replaces unused swimmer
	db SPRITE_SEVIPER ; forest rivalry; replaces unused swimmer
	db SPRITE_POKE_BALL
	db SPRITE_FRUIT_TREE

PewterGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_COSPLAYER ; Route 3
	db SPRITE_FAMICOM
	db SPRITE_POKEDEX
	db SPRITE_UNUSED_11
	db SPRITE_KAREN
	db SPRITE_NURSE
	db SPRITE_NONE ; free slot
	db SPRITE_BIG_LAPRAS
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_TEACHER
	db SPRITE_FISHER
	db SPRITE_YOUNGSTER
	db SPRITE_BLUE
	db SPRITE_GRAMPS
	db SPRITE_BUG_CATCHER
	db SPRITE_FIREBREATHER_NEW
	db SPRITE_COOLTRAINER_F
	db SPRITE_SWIMMER_GUY
	db SPRITE_POKE_BALL
	db SPRITE_FRUIT_TREE

CinnabarGroupSprites:
; The outdoor NPCs here are all swimmers that never stop moving, so they come
; first to get bank 1 (see ArrangeUsedSprites).
	db SPRITE_NONE ; free slot
	db SPRITE_SWIMMER_GIRL ; Routes 19/20/21 trainers (spin constantly)
	db SPRITE_SWIMMER_GUY ; Routes 19/20/21 trainers (spin constantly)
	db SPRITE_FISHER ; Route 21 trainer
	db SPRITE_BLUE_CLOAK ; Cinnabar Island
	db SPRITE_GREEN ; Route 20
	db SPRITE_BLUE ; Cinnabar Island (spinner)
	db SPRITE_TEACHER
	db SPRITE_YOUNGSTER
	; --- walkers below here land in VRAM bank 0 (font-shared step frames) ---
	db SPRITE_FAT_GUY ; Route 19
	db SPRITE_BUG_CATCHER
	db SPRITE_COOLTRAINER_F
	db SPRITE_NONE ; free slot
	db SPRITE_NONE ; free slot
	db SPRITE_POKEDEX
	db SPRITE_BIG_LAPRAS
	db SPRITE_BIG_ONIX
	db SPRITE_NONE ; free slot
	db SPRITE_BIG_SNORLAX
	db SPRITE_POKE_BALL
	db SPRITE_FRUIT_TREE
	db SPRITE_NONE ; free slot
	db SPRITE_NONE ; free slot

CeruleanGroupSprites:
; Walking sprites get VRAM bank 1 in order (8 after the player), then bank 0,
; where the font overwrites their step frames during text. So list those that
; walk the most first (see ArrangeUsedSprites).
; Mew and Crystal must stay in bank 1.
	db SPRITE_MEW ; Route 25 (must be in bank 1)
	db SPRITE_CRYSTAL ; Route 25 (must be in bank 1)
	db SPRITE_COOLTRAINER_M ; Cerulean City wanderer (also Route 25)
	db SPRITE_SUPER_NERD ; Cerulean City wanderer (also Route 25)
	db SPRITE_FAT_GUY ; Cerulean City non-trainer NPC
	db SPRITE_SCHOOL_BOY ; Cerulean City, Route 4
	db SPRITE_CAMPER_NEW ; Route 9 trainers
	db SPRITE_JUGGLER_NEW ; Route 9/25 trainers
	; --- walkers below here land in VRAM bank 0 (font-shared step frames) ---
	db SPRITE_SCHOOL_GIRL ; Route 9 spinner; keep before the font tile range
	db SPRITE_ROCKET ; Route 24 spinner; keep before the font tile range
	db SPRITE_HIKER ; Route 9
	db SPRITE_COOLTRAINER_F ; Cerulean City (standing; never steps)
	db SPRITE_COSPLAYER ; Route 4/25
	db SPRITE_AROMA_LADY ; Route 4
	db SPRITE_DUELIST ; Route 25's fifth challenger; replaces the Lass slot
	db SPRITE_COOLTRAINER_M_NEW ; Route 25
	db SPRITE_MISTY ; Route 25
	db SPRITE_NONE ; free slot, needed for the follower
	db SPRITE_POKE_BALL
	db SPRITE_SLOWBRO_NPC
	db SPRITE_GAMBLER_ASLEEP ; Route 9's sleeping Rock Tunnel blocker
	db SPRITE_NONE ; free slot
	db SPRITE_NONE ; free slot

SaffronGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_SILVER_TROPHY
	db SPRITE_FAMICOM
	db SPRITE_POKEDEX
	db SPRITE_HIKER
	db SPRITE_BIRD_KEEPER_NEW
	db SPRITE_NURSE
	db SPRITE_NONE ; free slot
	db SPRITE_PICNICKER_NEW
	db SPRITE_CAMPER_NEW
	db SPRITE_COOLTRAINER_M_NEW
	db SPRITE_SLOWBRO_NPC
	db SPRITE_COOLTRAINER_M
	db SPRITE_SUPER_NERD
	db SPRITE_COOLTRAINER_F
	db SPRITE_FAT_GUY ; Saffron City non-trainer NPC
	db SPRITE_YOUNGSTER
	db SPRITE_LASS
	db SPRITE_POKEFAN_M
	db SPRITE_ROCKET
	db SPRITE_MISTY
	db SPRITE_POKE_BALL
	db SPRITE_SLOWPOKE

CeladonGroupSprites:
	db SPRITE_BURGLAR ; Celadon glasses chase; replaces unused outdoor filler
	db SPRITE_BATTLE_GIRL ; Route 7
	db SPRITE_CUEBALL ; Route 16 gang; replaces unused outdoor filler
	db SPRITE_OFFICER ; Celadon glasses confrontation; replaces unused outdoor filler
	db SPRITE_ROCKET ; Celadon City, outside the Game Corner; replaces unused outdoor filler
	db SPRITE_KAREN
	db SPRITE_NURSE
	db SPRITE_NONE ; free slot
	db SPRITE_BIG_LAPRAS
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_FAT_GUY ; Celadon City non-trainer NPC
	db SPRITE_POLIWRATH_NPC
	db SPRITE_TEACHER
	db SPRITE_YOUNGSTER ; walks, so keep it ahead of Gramps to stay in bank 1
	db SPRITE_GRAMPS
	db SPRITE_LASS
	db SPRITE_BIKER
	db SPRITE_SILVER
	db SPRITE_BLUE
	db SPRITE_POKE_BALL
	db SPRITE_FRUIT_TREE

LavenderGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_SILVER_TROPHY
	db SPRITE_FAMICOM
	db SPRITE_POKEDEX
	db SPRITE_ROCKER ; Route 10 (spins, so must be in bank 1)
	db SPRITE_HIKER
	db SPRITE_NURSE
	db SPRITE_NONE ; free slot
	db SPRITE_BIG_LAPRAS
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_POKEFAN_M
	db SPRITE_MACHOP
	db SPRITE_GRAMPS
	db SPRITE_YOUNGSTER
	db SPRITE_FISHER
	db SPRITE_TEACHER
	db SPRITE_SUPER_NERD
	db SPRITE_BIG_SNORLAX
	db SPRITE_BIKER
	db SPRITE_POKE_BALL
	db SPRITE_FRUIT_TREE

VermilionGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_SILVER_TROPHY
	db SPRITE_FAMICOM
	db SPRITE_POKEDEX
	db SPRITE_UNUSED_11
	db SPRITE_KAREN
	db SPRITE_NURSE
	db SPRITE_POKEFAN_F ; Route 6
	db SPRITE_COOLTRAINER_M_NEW ; Chantz in Vermilion City
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_POKEFAN_M
	db SPRITE_MACHOP
	db SPRITE_GRAMPS
	db SPRITE_YOUNGSTER
	db SPRITE_ENGINEER ; Route 11
	db SPRITE_TEACHER
	db SPRITE_SUPER_NERD
	db SPRITE_PSYCHIC
	db SPRITE_PSYCHIC_F ; Route 6
	db SPRITE_POKE_BALL
	db SPRITE_FRUIT_TREE

FuchsiaGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_TAMER ; Route 18
	db SPRITE_FAMICOM
	db SPRITE_POKEDEX
	db SPRITE_SCHOOL_GIRL ; Route 15 School Kids pairs (replaces unused Will)
	db SPRITE_BATTLE_GIRL ; Route 13
	db SPRITE_NURSE
	db SPRITE_POKEFAN_F ; Route 13, Route 14
	db SPRITE_BIG_LAPRAS
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_POKEFAN_M
	db SPRITE_MACHOP
	db SPRITE_SCHOOL_BOY ; Route 15
	db SPRITE_YOUNGSTER
	db SPRITE_FISHER
	db SPRITE_BIRD_KEEPER_NEW
	db SPRITE_SUPER_NERD
	db SPRITE_BIKER
	db SPRITE_POKE_BALL
	db SPRITE_FRUIT_TREE
	db SPRITE_TEACHER

IndigoGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_SILVER_TROPHY
	db SPRITE_FAMICOM
	db SPRITE_POKEDEX
	db SPRITE_UNUSED_11
	db SPRITE_KAREN
	db SPRITE_NURSE
	db SPRITE_NONE ; free slot
	db SPRITE_BIG_LAPRAS
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_POKEFAN_M
	db SPRITE_BUENA
	db SPRITE_GRAMPS
	db SPRITE_YOUNGSTER
	db SPRITE_FISHER
	db SPRITE_COOLTRAINER_M_NEW
	db SPRITE_COOLTRAINER_F_NEW
	db SPRITE_BIRD_KEEPER_NEW
	db SPRITE_BIKER
	db SPRITE_POKE_BALL
	db SPRITE_BOULDER

NewBarkGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_SILVER_TROPHY
	db SPRITE_FAMICOM
	db SPRITE_POKEDEX
	db SPRITE_UNUSED_11
	db SPRITE_PSYCHIC
	db SPRITE_FAT_GUY ; non-trainer NPCs (was indoor-only NURSE)
	db SPRITE_NONE ; free slot
	db SPRITE_BIG_LAPRAS
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_SILVER
	db SPRITE_TEACHER
	db SPRITE_FISHER
	db SPRITE_COOLTRAINER_M
	db SPRITE_YOUNGSTER
	db SPRITE_COOLTRAINER_M_NEW
	db SPRITE_GRAMPS
	db SPRITE_COOLTRAINER_F_NEW
	db SPRITE_BIRD_KEEPER_NEW
	db SPRITE_POKE_BALL
	db SPRITE_FRUIT_TREE

CherrygroveGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_SILVER_TROPHY
	db SPRITE_FAMICOM
	db SPRITE_POKEDEX
	db SPRITE_UNUSED_11
	db SPRITE_KAREN
	db SPRITE_WIMPOD ; Route 31 (indoor nurses load their own graphics)
	db SPRITE_NONE ; free slot
	db SPRITE_BIG_LAPRAS
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_PIDGEY
	db SPRITE_SILVER
	db SPRITE_TEACHER
	db SPRITE_FAT_GUY ; Cherrygrove/Route 31 non-trainer NPCs
	db SPRITE_COOLTRAINER_M
	db SPRITE_YOUNGSTER
	db SPRITE_RATTATA_UP
	db SPRITE_GRAMPS
	db SPRITE_BUG_CATCHER
	db SPRITE_COOLTRAINER_F
	db SPRITE_POKE_BALL
	db SPRITE_FRUIT_TREE

SilverGroupSprites:
; Route 28 and Silver Cave Outside have no objects.
	db SPRITE_SUICUNE
	db SPRITE_NONE ; former Mt. Silver Agatha slot
	db SPRITE_NONE ; former Mt. Silver Lorelei slot
	db SPRITE_POKEDEX
	db SPRITE_UNUSED_11
	db SPRITE_KAREN
	db SPRITE_NONE ; free slot
	db SPRITE_NONE ; free slot (was SPRITE_OLD_LINK_RECEPTIONIST)
	db SPRITE_BIG_LAPRAS
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_SILVER
	db SPRITE_TEACHER
	db SPRITE_FISHER
	db SPRITE_COOLTRAINER_M
	db SPRITE_YOUNGSTER
	db SPRITE_NONE ; former Monster slot
	db SPRITE_GRAMPS
	db SPRITE_BUG_CATCHER
	db SPRITE_COOLTRAINER_F
	db SPRITE_POKE_BALL
	db SPRITE_FRUIT_TREE

VioletGroupSprites:
	db SPRITE_ENTEI_NPC
	db SPRITE_YOUNGSTER
	db SPRITE_COOLTRAINER_M
	db SPRITE_BUG_CATCHER
	db SPRITE_APPLE ; Safari Zone North
	db SPRITE_GRAMPS
	db SPRITE_CRYSTAL
	db SPRITE_SCHOOL_BOY ; Route 36
	db SPRITE_PSYCHIC
	db SPRITE_APRICORN ; Route 37 apricorns (stationary, fits bank 1's still-sprite tail)
	db SPRITE_FIREBREATHER_NEW ; Route 35 spinner; keep in VRAM bank 1
	db SPRITE_JUGGLER_NEW ; Route 35 spinner; keep below the font tile range
	db SPRITE_FAT_GUY ; non-trainer NPCs (was unused BIG_SNORLAX)
	db SPRITE_FISHER
	db SPRITE_LASS
	db SPRITE_CAMPER_NEW
	db SPRITE_PICNICKER_NEW
	db SPRITE_BIRD_KEEPER_NEW
	; Stationary sprites can safely occupy the font-shared tail of bank 0.
	db SPRITE_OFFICER
	db SPRITE_TWIN
	db SPRITE_WEIRD_TREE
	db SPRITE_POKE_BALL
	db SPRITE_FRUIT_TREE

EcruteakGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_SILVER_TROPHY
	db SPRITE_JIRACHI ; wishing well; replaces unused outdoor console
	db SPRITE_POKEDEX
	db SPRITE_UNUSED_11
	db SPRITE_KAREN
	db SPRITE_MYSTICALMAN ; Ecruteak City Eusine event
	db SPRITE_SWEEPY ; Dance Theatre entrance
	db SPRITE_BIG_LAPRAS
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_FAT_GUY ; Ecruteak City non-trainer NPC
	db SPRITE_LASS
	db SPRITE_OFFICER
	db SPRITE_GRAMPS
	db SPRITE_YOUNGSTER
	db SPRITE_GRANNY ; wishing well; replaces unused outdoor COOLTRAINER_M
	db SPRITE_BUG_CATCHER
	db SPRITE_SUPER_NERD
	db SPRITE_WEIRD_TREE
	db SPRITE_POKE_BALL
	db SPRITE_FRUIT_TREE

AzaleaGroupSprites:
	db SPRITE_SLOWPOKE ; Azalea Town; the first icon gets bank 1
	db SPRITE_APRICORN ; Azalea Town apricorn
	db SPRITE_FAMICOM
	db SPRITE_POKEDEX
	db SPRITE_UNUSED_11
	db SPRITE_HIKER
	db SPRITE_NURSE
	db SPRITE_NONE ; free slot
	db SPRITE_KURT
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_GRAMPS
	db SPRITE_YOUNGSTER
	db SPRITE_OFFICER
	db SPRITE_POKEFAN_M
	db SPRITE_BLACK_BELT
	db SPRITE_TEACHER
	db SPRITE_AZALEA_ROCKET
	db SPRITE_LASS
	db SPRITE_SILVER
	db SPRITE_FRUIT_TREE
	db SPRITE_SUICUNE

GoldenrodGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_DAY_CARE_MON_1
	db SPRITE_POKE_BALL
	db SPRITE_DAY_CARE_MON_2
	db SPRITE_COOLTRAINER_F
	db SPRITE_SHUCKLE_SIGN ; neon sign on Shucks
	db SPRITE_NURSE
	db SPRITE_MUNCHLAX
	db SPRITE_BIG_LAPRAS
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_GRAMPS
	db SPRITE_YOUNGSTER
	db SPRITE_OFFICER
	db SPRITE_POKEFAN_M
	db SPRITE_CAMPER_NEW
	db SPRITE_PICNICKER_NEW
	db SPRITE_ROCKET
	db SPRITE_LASS
	db SPRITE_COOLTRAINER_F_NEW
	db SPRITE_FRUIT_TREE
	db SPRITE_SLOWPOKE

CianwoodGroupSprites:
; Only Route 40, Route 41, Cianwood City and Battle Tower Outside use this
; list. Finizen never stops spinning, so it must be in bank 1.
	db SPRITE_NONE ; free slot
	db SPRITE_NONE ; free slot
	db SPRITE_NONE ; free slot
	db SPRITE_NONE ; free slot
	db SPRITE_NONE ; free slot
	db SPRITE_NONE ; free slot
	db SPRITE_NONE ; free slot
	db SPRITE_STANDING_YOUNGSTER ; Cianwood City, Route 40, Battle Tower Outside
	db SPRITE_NONE ; free slot
	db SPRITE_ROCK ; Cianwood City, Route 40
	db SPRITE_NONE ; free slot
	db SPRITE_OLIVINE_RIVAL ; Route 40/41 swimmer trainers
	db SPRITE_POKEFAN_M ; Cianwood City walker, Route 40
	db SPRITE_LASS ; Cianwood City walker, Route 40, Battle Tower Outside
	db SPRITE_BUENA ; Route 40 (Monica), Battle Tower Outside (wanders)
	db SPRITE_SWIMMER_GIRL ; Route 40/41 trainers
	db SPRITE_FINIZEN ; Route 41 (must be in bank 1)
	db SPRITE_SAILOR ; Battle Tower Outside walker
	db SPRITE_POKEFAN_F ; Cianwood City walker (Chuck's wife)
	db SPRITE_MYSTICALMAN ; Cianwood City (Eusine; standing)
	db SPRITE_CRYSTAL_SURF ; Cianwood City (standing)
	db SPRITE_GRAMPS ; Cianwood City Weather Ball giver (standing; after active walkers)
	; --- walkers below here land in VRAM bank 0 (font-shared step frames) ---
	db SPRITE_ENTEI ; Cianwood City beast cameo (brief scripted appearance)

OlivineGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_SILVER_TROPHY
	db SPRITE_POKE_BALL ; Route 38 Soft Sand; replaces unused outdoor filler
	db SPRITE_POKEDEX
	db SPRITE_JASMINE ; lighthouse medicine encounter (replaces unused Will)
	db SPRITE_PSYCHIC
	db SPRITE_AROMA_LADY ; Route 38
	db SPRITE_NONE ; free slot
	db SPRITE_STANDING_YOUNGSTER
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_FISHING_BOAT ; cove boats replace an unused outdoor sprite
	db SPRITE_OLIVINE_RIVAL
	db SPRITE_POKEFAN_M
	db SPRITE_LASS
	db SPRITE_BUENA
	db SPRITE_MILTANK
	db SPRITE_SCHOOL_BOY ; Route 38
	db SPRITE_SAILOR
	db SPRITE_POKEFAN_F
	db SPRITE_BIRD_KEEPER_NEW
	db SPRITE_FRUIT_TREE
	db SPRITE_ROCK

LakeOfRageGroupSprites:
	db SPRITE_GYARADOS ; Red Gyarados; the first icon gets bank 1
	db SPRITE_SILVER_TROPHY
	db SPRITE_FAMICOM
	db SPRITE_POKEDEX
	db SPRITE_NONE ; free slot
	db SPRITE_NONE ; free slot
	db SPRITE_NONE ; free slot
	db SPRITE_APPLE
	db SPRITE_SUPER_NERD
	db SPRITE_COOLTRAINER_F
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_LANCE
	db SPRITE_GRAMPS
	db SPRITE_POKEMANIAC_NEW
	db SPRITE_COOLTRAINER_F_NEW
	db SPRITE_FISHER
	db SPRITE_COOLTRAINER_M_NEW
	db SPRITE_PICNICKER_NEW
	db SPRITE_CAMPER_NEW
	db SPRITE_RAIKOU ; was SPRITE_SUICUNE (roaming cameo)
	db SPRITE_FRUIT_TREE
	db SPRITE_POKE_BALL

MahoganyGroupSprites:
	; Keep the moving skier poses early for the town cutscene.
	db SPRITE_SKIER_NEW
	db SPRITE_SKIER_WALK
	db SPRITE_SKIER_CRASH
	db SPRITE_SNOW_BURST
	db SPRITE_APRICORN
	db SPRITE_HIKER
	db SPRITE_FAT_GUY
	db SPRITE_SNOWBOARDER_NEW
	db SPRITE_ENTEI
	db SPRITE_LANCE
	db SPRITE_NONE
	db SPRITE_DRAGON
	db SPRITE_GRAMPS
	db SPRITE_PSYCHIC
	db SPRITE_LASS
	db SPRITE_POKEMANIAC_NEW
	db SPRITE_BIRD_KEEPER_NEW
	db SPRITE_POKEFAN_M
	db SPRITE_COOLTRAINER_F_NEW
	db SPRITE_COOLTRAINER_M_NEW
	db SPRITE_FISHER
	db SPRITE_FRUIT_TREE
	db SPRITE_POKE_BALL

BlackthornGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_SILVER_TROPHY
	db SPRITE_FAMICOM
	db SPRITE_POKEDEX
	db SPRITE_UNUSED_11
	db SPRITE_HIKER
	db SPRITE_NURSE
	db SPRITE_NONE ; free slot
	db SPRITE_COOLTRAINER_F
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_GRAMPS
	db SPRITE_YOUNGSTER
	db SPRITE_BLACK_BELT
	db SPRITE_CAMPER_NEW
	db SPRITE_COOLTRAINER_M_NEW
	db SPRITE_POKEFAN_M
	db SPRITE_PICNICKER_NEW
	db SPRITE_COOLTRAINER_F_NEW
	db SPRITE_SUPER_NERD
	db SPRITE_FRUIT_TREE
	db SPRITE_POKE_BALL

DungeonsGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_SILVER_TROPHY
	db SPRITE_FAMICOM
	db SPRITE_POKEDEX
	db SPRITE_SCHOOL_BOY ; National Park (spins, so must be in bank 1)
	db SPRITE_PSYCHIC
	db SPRITE_NURSE
	db SPRITE_APPLE ; National Park
	db SPRITE_GAMEBOY_KID
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_LASS
	db SPRITE_POKEFAN_F
	db SPRITE_TEACHER
	db SPRITE_YOUNGSTER
	db SPRITE_PERSIAN
	db SPRITE_POKEFAN_M
	db SPRITE_ROCKER
	db SPRITE_FAT_GUY ; Ruins of Alph non-trainer NPC
	db SPRITE_SCIENTIST
	db SPRITE_POKE_BALL
	db SPRITE_BOULDER

FastShipGroupSprites:
	db SPRITE_SUICUNE
	db SPRITE_MACHAMP ; Olivine Port; replaces unused trophy graphics
	db SPRITE_FOSSIL ; Mt. Moon crater; replaces unused outdoor console
	db SPRITE_POKEDEX
	db SPRITE_UNUSED_11
	db SPRITE_KAREN
	db SPRITE_NURSE
	db SPRITE_NONE ; free slot
	db SPRITE_BIG_LAPRAS
	db SPRITE_BIG_ONIX
	db SPRITE_SUDOWOODO
	db SPRITE_BIG_SNORLAX
	db SPRITE_SAILOR
	db SPRITE_FISHING_GURU
	db SPRITE_GENTLEMAN
	db SPRITE_SUPER_NERD
	db SPRITE_HO_OH
	db SPRITE_TEACHER
	db SPRITE_COOLTRAINER_F
	db SPRITE_YOUNGSTER
	db SPRITE_FAIRY
	db SPRITE_POKE_BALL
	db SPRITE_ROCK

CableClubGroupSprites:
	db SPRITE_OAK
	db SPRITE_FISHER
	db SPRITE_TEACHER
	db SPRITE_TWIN
	db SPRITE_POKEFAN_M
	db SPRITE_GRAMPS
	db SPRITE_FAIRY
	db SPRITE_SILVER
	db SPRITE_FISHING_GURU
	db SPRITE_POKE_BALL
	db SPRITE_POKEDEX
