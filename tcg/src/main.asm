INCLUDE "macros.asm"
INCLUDE "constants.asm"

; duel
SECTION "Duel Core", ROMX
INCLUDE "engine/duel/core.asm"
INCLUDE "engine/menus/common.asm"

SECTION "AI Logic 1", ROMX
INCLUDE "data/deck_ai_pointers.asm"
INCLUDE "engine/duel/ai/core.asm"

SECTION "AI Logic 2", ROMX
INCLUDE "engine/duel/ai/trainer_cards.asm"
INCLUDE "engine/duel/ai/pkmn_powers.asm"
INCLUDE "engine/duel/ai/common.asm"
INCLUDE "engine/duel/ai/expressions.asm"

; these four mark the banks that pointers in engine/duel/effect_commands.asm
; refer to. which function goes in which bank is up to layout.txt
SECTION "Effect Functions 2", ROMX
SECTION "Effect Functions 3", ROMX
SECTION "Effect Functions 4", ROMX
SECTION "Effect Functions", ROMX
INCLUDE "engine/duel/effect_functions.asm"
INCLUDE "engine/duel/effect_functions_mm.asm"
INCLUDE "engine/duel/effect_functions_gr1.asm"
INCLUDE "engine/duel/effect_functions_gr2.asm"
INCLUDE "engine/duel/gr_helpers.asm"

SECTION "Effect Commands", ROMX
INCLUDE "engine/duel/effect_commands.asm"
INCLUDE "engine/duel/effect_commands_gr.asm"

SECTION "Duel Configurations", ROMX
INCLUDE "engine/duel_configuration.asm"
INCLUDE "engine/menus/duel_init.asm"
INCLUDE "engine/menus/init_menu.asm"
INCLUDE "engine/menus/give_booster_pack.asm"
INCLUDE "engine/menus/pc_glossary.asm"
INCLUDE "engine/menus/config.asm"
INCLUDE "engine/menus/labels.asm"

SECTION "Decks", ROMX
INCLUDE "data/decks.asm"

SECTION "Cards", ROMX
INCLUDE "data/cards.asm"
INCLUDE "data/cards_gr.asm"
INCLUDE "data/card_order.asm"

; menus
SECTION "Menus 1", ROMX
INCLUDE "engine/menus/duel.asm"
INCLUDE "engine/menus/deck_selection.asm"
INCLUDE "engine/menus/deck_check.asm"
INCLUDE "engine/menus/deck_configuration.asm"
INCLUDE "engine/menus/card_album.asm"
INCLUDE "engine/menus/deck_machine.asm"

SECTION "Menus 4", ROMX
INCLUDE "engine/copy_card_name.asm"
INCLUDE "engine/menus/play_area.asm"
INCLUDE "engine/menus/glossary.asm"

SECTION "Collection", ROMX
INCLUDE "engine/modes.asm"
INCLUDE "engine/starter_deck.asm"
INCLUDE "engine/promotional_card.asm"
INCLUDE "engine/menus/booster_pack.asm"
INCLUDE "engine/input_name.asm"
INCLUDE "engine/auto_deck_machines.asm"
INCLUDE "engine/booster_packs.asm"

; graphics
SECTION "Color", ROMX
INCLUDE "engine/gfx/color.asm"
INCLUDE "engine/gfx/default_palettes.asm"
INCLUDE "engine/gfx/sprite_animations.asm"
INCLUDE "engine/scenes.asm"
INCLUDE "engine/portraits.asm"

SECTION "Animation Commands", ROMX
INCLUDE "engine/duel/animations/commands.asm"

SECTION "Duel Animations", ROMX
INCLUDE "engine/duel/animations/core.asm"
INCLUDE "engine/duel/animations/screen_effects.asm"
INCLUDE "data/duel/animations/duel_animations.asm"

SECTION "Load Gfx", ROMX
INCLUDE "engine/gfx/load_gfx.asm"
INCLUDE "engine/gfx/sprite_null_animation.asm"

SECTION "Gfx Tables", ROMX
INCLUDE "engine/gfx/gfx_table_pointers.asm"
INCLUDE "engine/gfx/tilemaps.asm"
INCLUDE "engine/gfx/tilesets.asm"
INCLUDE "engine/gfx/sprites.asm"
INCLUDE "data/sprite_animation_pointers.asm"
INCLUDE "data/palette_pointers.asm"
