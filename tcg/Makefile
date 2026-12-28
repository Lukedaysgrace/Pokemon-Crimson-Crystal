# Builds the TCG half of the ROM: one 16 KB file per bank in bin/, which the
# main Makefile's ROM includes with INCBIN. See docs/tcg-port.md.
#
# The results are committed, so the main game builds without any of this. It is
# only needed after changing something in tcg/ (or tools/tcg/). It uses the same
# rgbds as the main game. To use another copy, set TCG_RGBDS in ../local.mk.

-include ../local.mk

ifeq ($(shell uname -s)-$(shell uname -m),Linux-x86_64)
TCG_RGBDS ?= $(abspath ../rgbds)/
endif

PYTHON ?= python3
RGBASM  := $(TCG_RGBDS)rgbasm
RGBGFX  := $(TCG_RGBDS)rgbgfx

TOOLS := ../tools/tcg
B := build

# files with sections of their own, assembled separately
units := main home gfx gfx_fixed text audio wram hram
objects := $(units:%=$B/%.o)

.SUFFIXES:
.SECONDARY:
.PHONY: all clean check-rgbds

all: bin/banks.asm

check-rgbds:
	@$(RGBASM) --version 2>/dev/null | grep -q ' v1\.0\.' || { \
	  echo 'tcg/: rgbds 1.0.x is needed to rebuild the card game.'; \
	  echo 'Get it from https://github.com/gbdev/rgbds/releases and put a line like'; \
	  echo '  TCG_RGBDS := $$(HOME)/opt/rgbds-1.0.5/'; \
	  echo 'in local.mk. (Found: '"$$($(RGBASM) --version 2>&1 | head -1)"')'; \
	  exit 1; }

clean:
	rm -rf $B
	$(MAKE) -C tools clean

sources := $(shell find src -name '*.asm' -o -name '*.inc')

# graphics named by INCBIN, less what is included as it is in the sources
incbins := $(shell sed -n 's/^[[:space:]]*INCBIN "\([^"]*\)".*/\1/p' $(sources) | sort -u)
graphics := $(filter %.2bpp %.1bpp %.lz %.bgmap %.card %.tilemap %.attrmap,$(incbins))

tools/bgmap tools/compressor: tools/bgmap.c tools/compressor.c
	$(MAKE) -C tools bgmap compressor

$B/sections.stamp: sections.txt $(TOOLS)/sectionize.py $(sources)
	$(PYTHON) $(TOOLS)/sectionize.py src $B/src sections.txt
	@touch $@

$B/%.o: src/%.asm $B/sections.stamp $(graphics:%=$B/src/%) | check-rgbds
	$(RGBASM) -E -I $B/src/ -I src/ -o $@ $(firstword $(wildcard $B/src/$*.asm) src/$*.asm)

bin/banks.asm: $(objects) layout.txt $(TOOLS)/link.py $(TOOLS)/rgbobj.py
	$(PYTHON) $(TOOLS)/link.py layout.txt bin $(objects)


### Graphics. The same rules as in the original's Makefile

$B/src/gfx/booster_packs/%2.2bpp: GFXFLAGS = -x 10
$B/src/gfx/booster_packs/gr/premier.2bpp: GFXFLAGS = -x 10
$B/src/gfx/booster_packs/gr/legends.2bpp: GFXFLAGS = -x 1
$B/src/gfx/booster_packs/gr/lost_isle.2bpp: GFXFLAGS = -x 10
$B/src/gfx/booster_packs/gr/assault.2bpp: GFXFLAGS = -x 1
$B/src/gfx/booster_packs/gr/rocket.2bpp: GFXFLAGS = -x 12
$B/src/gfx/booster_packs/gr/ambition.2bpp: GFXFLAGS = -x 10
$B/src/gfx/booster_packs/gr/logo.2bpp: GFXFLAGS = -x 9
$B/src/gfx/cards/%.2bpp: GFXFLAGS = --columns --colors embedded --auto-palette
$B/src/gfx/cards/gr/%.2bpp: GFXFLAGS = --columns --colors embedded
$B/src/gfx/duel/anims/result.2bpp: GFXFLAGS = -x 10
$B/src/gfx/duel/dmg_sgb_symbols.2bpp: GFXFLAGS = -x 7
$B/src/gfx/duel/other.2bpp: GFXFLAGS = -x 7
$B/src/gfx/fonts/full_width/4.1bpp: GFXFLAGS = -x 3

$B/src/%.2bpp: src/%.png | check-rgbds
	@mkdir -p $(@D)
	$(RGBGFX) --colors dmg $(GFXFLAGS) -o $@ $<

$B/src/%.1bpp: src/%.png | check-rgbds
	@mkdir -p $(@D)
	$(RGBGFX) --colors dmg $(GFXFLAGS) --depth 1 -o $@ $<

# the duelists' portraits are in color: each 8x8 block uses one of the three palettes
# in the .gbcpal, and blocks that are the same are only stored once
portraits := $B/src/gfx/duelists
$(portraits)/%.2bpp $(portraits)/%.tilemap $(portraits)/%.attrmap: src/gfx/duelists/%.png src/gfx/duelists/%.gbcpal | check-rgbds
	@mkdir -p $(@D)
	$(RGBGFX) --colors gbc:$(word 2,$^) --unique-tiles -o $(portraits)/$*.2bpp \
	  -t $(portraits)/$*.tilemap -a $(portraits)/$*.attrmap $<

# the cards' pictures. the second game's have their palettes in a .cardpal, and the
# first's are made from the .png together with the picture
$B/src/gfx/cards/gr/%.card: $B/src/gfx/cards/gr/%.2bpp src/gfx/cards/gr/%.cardpal $(TOOLS)/card_art.py
	$(PYTHON) $(TOOLS)/card_art.py pack $(wordlist 1,2,$^) $@

$B/src/gfx/cards/%.card: $B/src/gfx/cards/%.2bpp src/gfx/cards/%.pal $(TOOLS)/card_art.py
	$(PYTHON) $(TOOLS)/card_art.py pack $(wordlist 1,2,$^) $@

maps := data/maps/tiles

$B/src/$(maps)/cgb/%.bgmap: src/$(maps)/cgb/%.bin src/$(maps)/dimensions/%.dimensions tools/bgmap
	@mkdir -p $(@D)
	tools/bgmap $(wordlist 1,2,$^) $@

$B/src/%.lz: $B/src/% tools/compressor
	tools/compressor $< $@

$B/src/%.lz: src/% tools/compressor
	@mkdir -p $(@D)
	tools/compressor $< $@
