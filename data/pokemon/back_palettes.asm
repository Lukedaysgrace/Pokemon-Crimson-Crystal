; Palettes for backpics whose colors differ from the frontpic: normal, then
; shiny.
; Normal palettes are generated from back.png. Entries are used by
; GetBackpicPalettePointer (engine/gfx/color.asm).

FinizenBackpicPalette:
INCBIN "gfx/pokemon/finizen/back.gbcpal", middle_colors
INCLUDE "gfx/pokemon/finizen/back_shiny.pal"

PalafinBackpicPalette:
INCBIN "gfx/pokemon/palafin/back.gbcpal", middle_colors
INCLUDE "gfx/pokemon/palafin/back_shiny.pal"
