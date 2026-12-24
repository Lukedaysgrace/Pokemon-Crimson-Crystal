; the original also had the title screen, intro, link cable, printer, Card Pop!
; and test scenes
ScenePointers:
	table_width 2
	dw Scene_ColosseumBooster
	dw Scene_EvolutionBooster
	dw Scene_MysteryBooster
	dw Scene_LaboratoryBooster
	dw Scene_PremierPack
	dw Scene_LegendsPack
	dw Scene_LostIslePack
	dw Scene_AssaultPack
	dw Scene_FlightPack
	dw Scene_RocketPack
	dw Scene_AmbitionPack
	assert_table_length NUM_SCENES

; format:
; dw compressed sgb packet
; dw custom sgb packet loading routine
; db palette (non-cgb), palette (cgb), palette offset
; db tilemap (non-cgb), tilemap (cgb), vram tile offset, vram0 or vram1
; db sprite
;
; if sprite is non-zero:
; db palette (non-cgb), palette (cgb), palette offset
; db animation (non-cgb), animation (cgb), x offset, y offset
; dw 0-terminator

Scene_ColosseumBooster:
	dw NULL
	dw NULL
	db PALETTE_DEFAULT_DMG, PALETTE_COLOSSEUM_BOOSTER_CGB, $01
	db TILEMAP_COLOSSEUM, TILEMAP_COLOSSEUM_CGB, $80, $00
	db SPRITE_BOOSTER_PACK_OAM
	db PALETTE_BOOSTER_OAM, PALETTE_BOOSTER_OAM, $00
	db $ff, SPRITE_ANIM_189, $00, $00
	dw $00

Scene_EvolutionBooster:
	dw NULL
	dw NULL
	db PALETTE_DEFAULT_DMG, PALETTE_EVOLUTION_BOOSTER_CGB, $01
	db TILEMAP_EVOLUTION, TILEMAP_EVOLUTION_CGB, $80, $00
	db SPRITE_BOOSTER_PACK_OAM
	db PALETTE_BOOSTER_OAM, PALETTE_BOOSTER_OAM, $00
	db $ff, SPRITE_ANIM_189, $00, $00
	dw $00

Scene_MysteryBooster:
	dw NULL
	dw NULL
	db PALETTE_DEFAULT_DMG, PALETTE_MYSTERY_BOOSTER_CGB, $01
	db TILEMAP_MYSTERY, TILEMAP_MYSTERY_CGB, $80, $00
	db SPRITE_BOOSTER_PACK_OAM
	db PALETTE_BOOSTER_OAM, PALETTE_BOOSTER_OAM, $00
	db $ff, SPRITE_ANIM_189, $00, $00
	dw $00

Scene_LaboratoryBooster:
	dw NULL
	dw NULL
	db PALETTE_DEFAULT_DMG, PALETTE_LABORATORY_BOOSTER_CGB, $01
	db TILEMAP_LABORATORY, TILEMAP_LABORATORY_CGB, $80, $00
	db SPRITE_BOOSTER_PACK_OAM
	db PALETTE_BOOSTER_OAM, PALETTE_BOOSTER_OAM, $00
	db $ff, SPRITE_ANIM_189, $00, $00
	dw $00

Scene_PremierPack:
	dw NULL
	dw NULL
	db PALETTE_PREMIER_PACK, PALETTE_PREMIER_PACK, $01
	db TILEMAP_PREMIER_PACK, TILEMAP_PREMIER_PACK, $80, $00
	db SPRITE_BOOSTER_PACK_GR_OAM
	db PALETTE_BOOSTER_GR_OAM, PALETTE_BOOSTER_GR_OAM, $00
	db $ff, SPRITE_ANIM_189, $00, $00
	dw $00

Scene_LegendsPack:
	dw NULL
	dw NULL
	db PALETTE_LEGENDS_PACK, PALETTE_LEGENDS_PACK, $01
	db TILEMAP_LEGENDS_PACK, TILEMAP_LEGENDS_PACK, $80, $00
	db SPRITE_BOOSTER_PACK_GR_OAM
	db PALETTE_BOOSTER_GR_OAM, PALETTE_BOOSTER_GR_OAM, $00
	db $ff, SPRITE_ANIM_189, $00, $00
	dw $00

Scene_LostIslePack:
	dw NULL
	dw NULL
	db PALETTE_LOST_ISLE_PACK, PALETTE_LOST_ISLE_PACK, $01
	db TILEMAP_LOST_ISLE_PACK, TILEMAP_LOST_ISLE_PACK, $80, $00
	db SPRITE_BOOSTER_PACK_GR_OAM
	db PALETTE_BOOSTER_GR_OAM, PALETTE_BOOSTER_GR_OAM, $00
	db $ff, SPRITE_ANIM_189, $00, $00
	dw $00

Scene_AssaultPack:
	dw NULL
	dw NULL
	db PALETTE_ASSAULT_PACK, PALETTE_ASSAULT_PACK, $01
	db TILEMAP_ASSAULT_PACK, TILEMAP_ASSAULT_PACK, $80, $00
	db SPRITE_BOOSTER_PACK_GR_OAM
	db PALETTE_BOOSTER_GR_OAM, PALETTE_BOOSTER_GR_OAM, $00
	db $ff, SPRITE_ANIM_189, $00, $00
	dw $00

Scene_FlightPack:
	dw NULL
	dw NULL
	db PALETTE_FLIGHT_PACK, PALETTE_FLIGHT_PACK, $01
	db TILEMAP_FLIGHT_PACK, TILEMAP_FLIGHT_PACK, $80, $00
	db SPRITE_BOOSTER_PACK_GR_OAM
	db PALETTE_BOOSTER_GR_OAM, PALETTE_BOOSTER_GR_OAM, $00
	db $ff, SPRITE_ANIM_189, $00, $00
	dw $00

Scene_RocketPack:
	dw NULL
	dw NULL
	db PALETTE_ROCKET_PACK, PALETTE_ROCKET_PACK, $01
	db TILEMAP_ROCKET_PACK, TILEMAP_ROCKET_PACK, $80, $00
	db SPRITE_BOOSTER_PACK_GR_OAM
	db PALETTE_BOOSTER_GR_OAM, PALETTE_BOOSTER_GR_OAM, $00
	db $ff, SPRITE_ANIM_189, $00, $00
	dw $00

Scene_AmbitionPack:
	dw NULL
	dw NULL
	db PALETTE_AMBITION_PACK, PALETTE_AMBITION_PACK, $01
	db TILEMAP_AMBITION_PACK, TILEMAP_AMBITION_PACK, $80, $00
	db SPRITE_BOOSTER_PACK_GR_OAM
	db PALETTE_BOOSTER_GR_OAM, PALETTE_BOOSTER_GR_OAM, $00
	db $ff, SPRITE_ANIM_189, $00, $00
	dw $00
