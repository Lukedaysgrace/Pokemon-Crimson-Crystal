MACRO tileset
	dba \1GFX, \1Meta, \1Coll, \1Attr
	dw \1Anim
	db 0 ; clears wConnectionSourceTileset
ENDM

; Associated data:
; - The *GFX, *Meta, *Coll, and *Attr are defined in gfx/tilesets.asm
; - The *Anim are defined in engine/tilesets/tileset_anims.asm

Tilesets::
	table_width 15
; entries correspond to TILESET_* constants
	tileset Tileset0
	tileset TilesetJohto
	tileset TilesetJohtoModern
	tileset TilesetKanto
	tileset TilesetBattleTowerOutside
	tileset TilesetHouse
	tileset TilesetPlayersHouse
	tileset TilesetPokecenter
	tileset TilesetGate
	tileset TilesetPort
	tileset TilesetLab
	tileset TilesetFacility
	tileset TilesetMart
	tileset TilesetMansion
	tileset TilesetGameCorner
	tileset TilesetEliteFourRoom
	tileset TilesetTraditionalHouse
	tileset TilesetTrainStation
	tileset TilesetChampionsRoom
	tileset TilesetLighthouse
	tileset TilesetPlayersRoom
	tileset TilesetPokeComCenter
	tileset TilesetBattleTower
	tileset TilesetTower
	tileset TilesetCave
	tileset TilesetPark
	tileset TilesetRuinsOfAlph
	tileset TilesetRadioTower
	tileset TilesetUnderground
	tileset TilesetIcePath
	tileset TilesetDarkCave
	tileset TilesetForest
	tileset TilesetBetaWordRoom
	tileset TilesetHoOhWordRoom
	tileset TilesetKabutoWordRoom
	tileset TilesetOmanyteWordRoom
	tileset TilesetAerodactylWordRoom
	tileset TilesetCeruleanCave
	tileset TilesetKogasRoom
	tileset TilesetBrunosRoom
	tileset TilesetKarensRoom
	tileset TilesetLoreleisRoom
	tileset TilesetLancesRoom
	tileset TilesetCeruleanGym
	tileset TilesetShucks
	tileset TilesetSeafoam
	tileset TilesetVolcanoGym
	tileset TilesetVioletGym
	tileset TilesetAzaleaGym
	tileset TilesetGoldenrodGym
	tileset TilesetEcruteakGym
	tileset TilesetMahoganyGym
	tileset TilesetOlivineGym
	tileset TilesetCianwoodGym
	tileset TilesetBlackthornGym
	tileset TilesetPewterGym
	tileset TilesetViridianGym
	tileset TilesetVermilionGym
	tileset TilesetSaffronGym
	tileset TilesetCeladonGym
	tileset TilesetFuchsiaGym
	tileset TilesetHotel
	tileset TilesetRocketHideout
	tileset TilesetRocketClub
	tileset TilesetTcgMasonLaboratory
	tileset TilesetTcgEntrance
	tileset TilesetTcgRockClub
	tileset TilesetTcgGrassClub
	tileset TilesetTcgLightningClub
	tileset TilesetTcgPsychicClub
	tileset TilesetTcgWaterClub
	tileset TilesetTcgFightingClub
	tileset TilesetTcgScienceClub
	tileset TilesetTcgFireClub
	tileset TilesetTcgChallengeHall
	tileset TilesetTcgPokemonDomeEntrance
	tileset TilesetTcgPokemonDome
	tileset TilesetTcgHallOfHonor
	assert_table_length NUM_TILESETS + 1 ; from 0
