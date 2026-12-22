; the original also had the title screen, intro, link cable, printer, Card Pop!
; and test scenes
ScenePointers:
	table_width 2
	dw Scene_ColosseumBooster
	dw Scene_EvolutionBooster
	dw Scene_MysteryBooster
	dw Scene_LaboratoryBooster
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
