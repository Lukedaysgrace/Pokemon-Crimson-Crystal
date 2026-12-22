INCLUDE "macros.asm"
INCLUDE "constants.asm"

; Graphics whose bank is worked out from their address, so the sections have to
; stay whole and in consecutive banks: Gfx 1 and 2 (SetFontsDataBank in
; home/tiles.asm) and Card Gfx 1 to 11 (LoadCardGfx in home/card_data.asm).

SECTION "Gfx 1", ROMX

Fonts::

FullWidthFonts::
INCBIN "gfx/fonts/full_width/0_0_katakana.1bpp"
INCBIN "gfx/fonts/full_width/0_1_hiragana.1bpp"
INCBIN "gfx/fonts/full_width/0_2_digits_kanji1.1bpp"
INCBIN "gfx/fonts/full_width/1_kanji2.1bpp"
INCBIN "gfx/fonts/full_width/2_kanji3.1bpp"
INCBIN "gfx/fonts/full_width/3.1bpp"
INCBIN "gfx/fonts/full_width/4.1bpp"

HalfWidthFont::
INCBIN "gfx/fonts/half_width.1bpp"

SymbolsFont::
INCBIN "gfx/fonts/symbols.2bpp"

DuelGraphics::

DuelCardHeaderGraphics::
INCBIN "gfx/duel/card_headers.2bpp"

DuelDmgSgbSymbolGraphics::
INCBIN "gfx/duel/dmg_sgb_symbols.2bpp"

DuelCgbSymbolGraphics::
INCBIN "gfx/duel/cgb_symbols.2bpp", $0, $808

SECTION "Gfx 2", ROMX

INCBIN "gfx/duel/cgb_symbols.2bpp", $808, $8

DuelOtherGraphics::
INCBIN "gfx/duel/other.2bpp"

DuelBoxMessages::
INCBIN "gfx/duel/box_messages.2bpp"

SECTION "Card Gfx 1", ROMX

CardGraphics::

GrassEnergyCardGfx::
	INCBIN "gfx/cards/grassenergy.2bpp"
	INCBIN "gfx/cards/grassenergy.pal"

FireEnergyCardGfx::
	INCBIN "gfx/cards/fireenergy.2bpp"
	INCBIN "gfx/cards/fireenergy.pal"

WaterEnergyCardGfx::
	INCBIN "gfx/cards/waterenergy.2bpp"
	INCBIN "gfx/cards/waterenergy.pal"

LightningEnergyCardGfx::
	INCBIN "gfx/cards/lightningenergy.2bpp"
	INCBIN "gfx/cards/lightningenergy.pal"

FightingEnergyCardGfx::
	INCBIN "gfx/cards/fightingenergy.2bpp"
	INCBIN "gfx/cards/fightingenergy.pal"

PsychicEnergyCardGfx::
	INCBIN "gfx/cards/psychicenergy.2bpp"
	INCBIN "gfx/cards/psychicenergy.pal"

DoubleColorlessEnergyCardGfx::
	INCBIN "gfx/cards/doublecolorlessenergy.2bpp"
	INCBIN "gfx/cards/doublecolorlessenergy.pal"

BulbasaurCardGfx::
	INCBIN "gfx/cards/bulbasaur.2bpp"
	INCBIN "gfx/cards/bulbasaur.pal"

IvysaurCardGfx::
	INCBIN "gfx/cards/ivysaur.2bpp"
	INCBIN "gfx/cards/ivysaur.pal"

VenusaurLv64CardGfx::
	INCBIN "gfx/cards/venusaur1.2bpp"
	INCBIN "gfx/cards/venusaur1.pal"

VenusaurLv67CardGfx::
	INCBIN "gfx/cards/venusaur2.2bpp"
	INCBIN "gfx/cards/venusaur2.pal"

CaterpieCardGfx::
	INCBIN "gfx/cards/caterpie.2bpp"
	INCBIN "gfx/cards/caterpie.pal"

MetapodCardGfx::
	INCBIN "gfx/cards/metapod.2bpp"
	INCBIN "gfx/cards/metapod.pal"

ButterfreeCardGfx::
	INCBIN "gfx/cards/butterfree.2bpp"
	INCBIN "gfx/cards/butterfree.pal"

WeedleCardGfx::
	INCBIN "gfx/cards/weedle.2bpp"
	INCBIN "gfx/cards/weedle.pal"

KakunaCardGfx::
	INCBIN "gfx/cards/kakuna.2bpp"
	INCBIN "gfx/cards/kakuna.pal"

BeedrillCardGfx::
	INCBIN "gfx/cards/beedrill.2bpp"
	INCBIN "gfx/cards/beedrill.pal"

EkansCardGfx::
	INCBIN "gfx/cards/ekans.2bpp"
	INCBIN "gfx/cards/ekans.pal"

ArbokCardGfx::
	INCBIN "gfx/cards/arbok.2bpp"
	INCBIN "gfx/cards/arbok.pal"

NidoranFCardGfx::
	INCBIN "gfx/cards/nidoranf.2bpp"
	INCBIN "gfx/cards/nidoranf.pal"

NidorinaCardGfx::
	INCBIN "gfx/cards/nidorina.2bpp"
	INCBIN "gfx/cards/nidorina.pal"

	ds $58

SECTION "Card Gfx 2", ROMX

NidoqueenCardGfx::
	INCBIN "gfx/cards/nidoqueen.2bpp"
	INCBIN "gfx/cards/nidoqueen.pal"

NidoranMCardGfx::
	INCBIN "gfx/cards/nidoranm.2bpp"
	INCBIN "gfx/cards/nidoranm.pal"

NidorinoCardGfx::
	INCBIN "gfx/cards/nidorino.2bpp"
	INCBIN "gfx/cards/nidorino.pal"

NidokingCardGfx::
	INCBIN "gfx/cards/nidoking.2bpp"
	INCBIN "gfx/cards/nidoking.pal"

ZubatCardGfx::
	INCBIN "gfx/cards/zubat.2bpp"
	INCBIN "gfx/cards/zubat.pal"

GolbatCardGfx::
	INCBIN "gfx/cards/golbat.2bpp"
	INCBIN "gfx/cards/golbat.pal"

OddishCardGfx::
	INCBIN "gfx/cards/oddish.2bpp"
	INCBIN "gfx/cards/oddish.pal"

GloomCardGfx::
	INCBIN "gfx/cards/gloom.2bpp"
	INCBIN "gfx/cards/gloom.pal"

VileplumeCardGfx::
	INCBIN "gfx/cards/vileplume.2bpp"
	INCBIN "gfx/cards/vileplume.pal"

ParasCardGfx::
	INCBIN "gfx/cards/paras.2bpp"
	INCBIN "gfx/cards/paras.pal"

ParasectCardGfx::
	INCBIN "gfx/cards/parasect.2bpp"
	INCBIN "gfx/cards/parasect.pal"

VenonatCardGfx::
	INCBIN "gfx/cards/venonat.2bpp"
	INCBIN "gfx/cards/venonat.pal"

VenomothCardGfx::
	INCBIN "gfx/cards/venomoth.2bpp"
	INCBIN "gfx/cards/venomoth.pal"

BellsproutCardGfx::
	INCBIN "gfx/cards/bellsprout.2bpp"
	INCBIN "gfx/cards/bellsprout.pal"

WeepinbellCardGfx::
	INCBIN "gfx/cards/weepinbell.2bpp"
	INCBIN "gfx/cards/weepinbell.pal"

VictreebelCardGfx::
	INCBIN "gfx/cards/victreebel.2bpp"
	INCBIN "gfx/cards/victreebel.pal"

GrimerCardGfx::
	INCBIN "gfx/cards/grimer.2bpp"
	INCBIN "gfx/cards/grimer.pal"

MukCardGfx::
	INCBIN "gfx/cards/muk.2bpp"
	INCBIN "gfx/cards/muk.pal"

ExeggcuteCardGfx::
	INCBIN "gfx/cards/exeggcute.2bpp"
	INCBIN "gfx/cards/exeggcute.pal"

ExeggutorCardGfx::
	INCBIN "gfx/cards/exeggutor.2bpp"
	INCBIN "gfx/cards/exeggutor.pal"

KoffingCardGfx::
	INCBIN "gfx/cards/koffing.2bpp"
	INCBIN "gfx/cards/koffing.pal"

	ds $58

SECTION "Card Gfx 3", ROMX

WeezingCardGfx::
	INCBIN "gfx/cards/weezing.2bpp"
	INCBIN "gfx/cards/weezing.pal"

TangelaLv8CardGfx::
	INCBIN "gfx/cards/tangela1.2bpp"
	INCBIN "gfx/cards/tangela1.pal"

TangelaLv12CardGfx::
	INCBIN "gfx/cards/tangela2.2bpp"
	INCBIN "gfx/cards/tangela2.pal"

ScytherCardGfx::
	INCBIN "gfx/cards/scyther.2bpp"
	INCBIN "gfx/cards/scyther.pal"

PinsirCardGfx::
	INCBIN "gfx/cards/pinsir.2bpp"
	INCBIN "gfx/cards/pinsir.pal"

CharmanderCardGfx::
	INCBIN "gfx/cards/charmander.2bpp"
	INCBIN "gfx/cards/charmander.pal"

CharmeleonCardGfx::
	INCBIN "gfx/cards/charmeleon.2bpp"
	INCBIN "gfx/cards/charmeleon.pal"

CharizardCardGfx::
	INCBIN "gfx/cards/charizard.2bpp"
	INCBIN "gfx/cards/charizard.pal"

VulpixCardGfx::
	INCBIN "gfx/cards/vulpix.2bpp"
	INCBIN "gfx/cards/vulpix.pal"

NinetalesLv32CardGfx::
	INCBIN "gfx/cards/ninetales1.2bpp"
	INCBIN "gfx/cards/ninetales1.pal"

NinetalesLv35CardGfx::
	INCBIN "gfx/cards/ninetales2.2bpp"
	INCBIN "gfx/cards/ninetales2.pal"

GrowlitheCardGfx::
	INCBIN "gfx/cards/growlithe.2bpp"
	INCBIN "gfx/cards/growlithe.pal"

ArcanineLv34CardGfx::
	INCBIN "gfx/cards/arcanine1.2bpp"
	INCBIN "gfx/cards/arcanine1.pal"

ArcanineLv45CardGfx::
	INCBIN "gfx/cards/arcanine2.2bpp"
	INCBIN "gfx/cards/arcanine2.pal"

PonytaCardGfx::
	INCBIN "gfx/cards/ponyta.2bpp"
	INCBIN "gfx/cards/ponyta.pal"

RapidashCardGfx::
	INCBIN "gfx/cards/rapidash.2bpp"
	INCBIN "gfx/cards/rapidash.pal"

MagmarLv24CardGfx::
	INCBIN "gfx/cards/magmar1.2bpp"
	INCBIN "gfx/cards/magmar1.pal"

MagmarLv31CardGfx::
	INCBIN "gfx/cards/magmar2.2bpp"
	INCBIN "gfx/cards/magmar2.pal"

FlareonLv22CardGfx::
	INCBIN "gfx/cards/flareon1.2bpp"
	INCBIN "gfx/cards/flareon1.pal"

FlareonLv28CardGfx::
	INCBIN "gfx/cards/flareon2.2bpp"
	INCBIN "gfx/cards/flareon2.pal"

MoltresLv35CardGfx::
	INCBIN "gfx/cards/moltres1.2bpp"
	INCBIN "gfx/cards/moltres1.pal"

	ds $58

SECTION "Card Gfx 4", ROMX

MoltresLv37CardGfx::
	INCBIN "gfx/cards/moltres2.2bpp"
	INCBIN "gfx/cards/moltres2.pal"

SquirtleCardGfx::
	INCBIN "gfx/cards/squirtle.2bpp"
	INCBIN "gfx/cards/squirtle.pal"

WartortleCardGfx::
	INCBIN "gfx/cards/wartortle.2bpp"
	INCBIN "gfx/cards/wartortle.pal"

BlastoiseCardGfx::
	INCBIN "gfx/cards/blastoise.2bpp"
	INCBIN "gfx/cards/blastoise.pal"

PsyduckCardGfx::
	INCBIN "gfx/cards/psyduck.2bpp"
	INCBIN "gfx/cards/psyduck.pal"

GolduckCardGfx::
	INCBIN "gfx/cards/golduck.2bpp"
	INCBIN "gfx/cards/golduck.pal"

PoliwagCardGfx::
	INCBIN "gfx/cards/poliwag.2bpp"
	INCBIN "gfx/cards/poliwag.pal"

PoliwhirlCardGfx::
	INCBIN "gfx/cards/poliwhirl.2bpp"
	INCBIN "gfx/cards/poliwhirl.pal"

PoliwrathCardGfx::
	INCBIN "gfx/cards/poliwrath.2bpp"
	INCBIN "gfx/cards/poliwrath.pal"

TentacoolCardGfx::
	INCBIN "gfx/cards/tentacool.2bpp"
	INCBIN "gfx/cards/tentacool.pal"

TentacruelCardGfx::
	INCBIN "gfx/cards/tentacruel.2bpp"
	INCBIN "gfx/cards/tentacruel.pal"

SeelCardGfx::
	INCBIN "gfx/cards/seel.2bpp"
	INCBIN "gfx/cards/seel.pal"

DewgongCardGfx::
	INCBIN "gfx/cards/dewgong.2bpp"
	INCBIN "gfx/cards/dewgong.pal"

ShellderCardGfx::
	INCBIN "gfx/cards/shellder.2bpp"
	INCBIN "gfx/cards/shellder.pal"

CloysterCardGfx::
	INCBIN "gfx/cards/cloyster.2bpp"
	INCBIN "gfx/cards/cloyster.pal"

KrabbyCardGfx::
	INCBIN "gfx/cards/krabby.2bpp"
	INCBIN "gfx/cards/krabby.pal"

KinglerCardGfx::
	INCBIN "gfx/cards/kingler.2bpp"
	INCBIN "gfx/cards/kingler.pal"

HorseaCardGfx::
	INCBIN "gfx/cards/horsea.2bpp"
	INCBIN "gfx/cards/horsea.pal"

SeadraCardGfx::
	INCBIN "gfx/cards/seadra.2bpp"
	INCBIN "gfx/cards/seadra.pal"

GoldeenCardGfx::
	INCBIN "gfx/cards/goldeen.2bpp"
	INCBIN "gfx/cards/goldeen.pal"

SeakingCardGfx::
	INCBIN "gfx/cards/seaking.2bpp"
	INCBIN "gfx/cards/seaking.pal"

	ds $58

SECTION "Card Gfx 5", ROMX

StaryuCardGfx::
	INCBIN "gfx/cards/staryu.2bpp"
	INCBIN "gfx/cards/staryu.pal"

StarmieCardGfx::
	INCBIN "gfx/cards/starmie.2bpp"
	INCBIN "gfx/cards/starmie.pal"

MagikarpCardGfx::
	INCBIN "gfx/cards/magikarp.2bpp"
	INCBIN "gfx/cards/magikarp.pal"

GyaradosCardGfx::
	INCBIN "gfx/cards/gyarados.2bpp"
	INCBIN "gfx/cards/gyarados.pal"

LaprasCardGfx::
	INCBIN "gfx/cards/lapras.2bpp"
	INCBIN "gfx/cards/lapras.pal"

VaporeonLv29CardGfx::
	INCBIN "gfx/cards/vaporeon1.2bpp"
	INCBIN "gfx/cards/vaporeon1.pal"

VaporeonLv42CardGfx::
	INCBIN "gfx/cards/vaporeon2.2bpp"
	INCBIN "gfx/cards/vaporeon2.pal"

OmanyteCardGfx::
	INCBIN "gfx/cards/omanyte.2bpp"
	INCBIN "gfx/cards/omanyte.pal"

OmastarCardGfx::
	INCBIN "gfx/cards/omastar.2bpp"
	INCBIN "gfx/cards/omastar.pal"

ArticunoLv35CardGfx::
	INCBIN "gfx/cards/articuno1.2bpp"
	INCBIN "gfx/cards/articuno1.pal"

ArticunoLv37CardGfx::
	INCBIN "gfx/cards/articuno2.2bpp"
	INCBIN "gfx/cards/articuno2.pal"

PikachuLv12CardGfx::
	INCBIN "gfx/cards/pikachu1.2bpp"
	INCBIN "gfx/cards/pikachu1.pal"

PikachuLv14CardGfx::
	INCBIN "gfx/cards/pikachu2.2bpp"
	INCBIN "gfx/cards/pikachu2.pal"

PikachuLv16CardGfx::
	INCBIN "gfx/cards/pikachu3.2bpp"
	INCBIN "gfx/cards/pikachu3.pal"

PikachuAltLv16CardGfx::
	INCBIN "gfx/cards/pikachu4.2bpp"
	INCBIN "gfx/cards/pikachu4.pal"

FlyingPikachuCardGfx::
	INCBIN "gfx/cards/flyingpikachu.2bpp"
	INCBIN "gfx/cards/flyingpikachu.pal"

SurfingPikachuLv13CardGfx::
	INCBIN "gfx/cards/surfingpikachu1.2bpp"
	INCBIN "gfx/cards/surfingpikachu1.pal"

SurfingPikachuAltLv13CardGfx::
	INCBIN "gfx/cards/surfingpikachu2.2bpp"
	INCBIN "gfx/cards/surfingpikachu2.pal"

RaichuLv40CardGfx::
	INCBIN "gfx/cards/raichu1.2bpp"
	INCBIN "gfx/cards/raichu1.pal"

RaichuLv45CardGfx::
	INCBIN "gfx/cards/raichu2.2bpp"
	INCBIN "gfx/cards/raichu2.pal"

MagnemiteLv13CardGfx::
	INCBIN "gfx/cards/magnemite1.2bpp"
	INCBIN "gfx/cards/magnemite1.pal"

	ds $58

SECTION "Card Gfx 6", ROMX

MagnemiteLv15CardGfx::
	INCBIN "gfx/cards/magnemite2.2bpp"
	INCBIN "gfx/cards/magnemite2.pal"

MagnetonLv28CardGfx::
	INCBIN "gfx/cards/magneton1.2bpp"
	INCBIN "gfx/cards/magneton1.pal"

MagnetonLv35CardGfx::
	INCBIN "gfx/cards/magneton2.2bpp"
	INCBIN "gfx/cards/magneton2.pal"

VoltorbCardGfx::
	INCBIN "gfx/cards/voltorb.2bpp"
	INCBIN "gfx/cards/voltorb.pal"

ElectrodeLv35CardGfx::
	INCBIN "gfx/cards/electrode1.2bpp"
	INCBIN "gfx/cards/electrode1.pal"

ElectrodeLv42CardGfx::
	INCBIN "gfx/cards/electrode2.2bpp"
	INCBIN "gfx/cards/electrode2.pal"

ElectabuzzLv20CardGfx::
	INCBIN "gfx/cards/electabuzz1.2bpp"
	INCBIN "gfx/cards/electabuzz1.pal"

ElectabuzzLv35CardGfx::
	INCBIN "gfx/cards/electabuzz2.2bpp"
	INCBIN "gfx/cards/electabuzz2.pal"

JolteonLv24CardGfx::
	INCBIN "gfx/cards/jolteon1.2bpp"
	INCBIN "gfx/cards/jolteon1.pal"

JolteonLv29CardGfx::
	INCBIN "gfx/cards/jolteon2.2bpp"
	INCBIN "gfx/cards/jolteon2.pal"

ZapdosLv40CardGfx::
	INCBIN "gfx/cards/zapdos1.2bpp"
	INCBIN "gfx/cards/zapdos1.pal"

ZapdosLv64CardGfx::
	INCBIN "gfx/cards/zapdos2.2bpp"
	INCBIN "gfx/cards/zapdos2.pal"

ZapdosLv68CardGfx::
	INCBIN "gfx/cards/zapdos3.2bpp"
	INCBIN "gfx/cards/zapdos3.pal"

SandshrewCardGfx::
	INCBIN "gfx/cards/sandshrew.2bpp"
	INCBIN "gfx/cards/sandshrew.pal"

SandslashCardGfx::
	INCBIN "gfx/cards/sandslash.2bpp"
	INCBIN "gfx/cards/sandslash.pal"

DiglettCardGfx::
	INCBIN "gfx/cards/diglett.2bpp"
	INCBIN "gfx/cards/diglett.pal"

DugtrioCardGfx::
	INCBIN "gfx/cards/dugtrio.2bpp"
	INCBIN "gfx/cards/dugtrio.pal"

MankeyCardGfx::
	INCBIN "gfx/cards/mankey.2bpp"
	INCBIN "gfx/cards/mankey.pal"

PrimeapeCardGfx::
	INCBIN "gfx/cards/primeape.2bpp"
	INCBIN "gfx/cards/primeape.pal"

MachopCardGfx::
	INCBIN "gfx/cards/machop.2bpp"
	INCBIN "gfx/cards/machop.pal"

MachokeCardGfx::
	INCBIN "gfx/cards/machoke.2bpp"
	INCBIN "gfx/cards/machoke.pal"

	ds $58

SECTION "Card Gfx 7", ROMX

MachampCardGfx::
	INCBIN "gfx/cards/machamp.2bpp"
	INCBIN "gfx/cards/machamp.pal"

GeodudeCardGfx::
	INCBIN "gfx/cards/geodude.2bpp"
	INCBIN "gfx/cards/geodude.pal"

GravelerCardGfx::
	INCBIN "gfx/cards/graveler.2bpp"
	INCBIN "gfx/cards/graveler.pal"

GolemCardGfx::
	INCBIN "gfx/cards/golem.2bpp"
	INCBIN "gfx/cards/golem.pal"

OnixCardGfx::
	INCBIN "gfx/cards/onix.2bpp"
	INCBIN "gfx/cards/onix.pal"

CuboneCardGfx::
	INCBIN "gfx/cards/cubone.2bpp"
	INCBIN "gfx/cards/cubone.pal"

MarowakLv26CardGfx::
	INCBIN "gfx/cards/marowak1.2bpp"
	INCBIN "gfx/cards/marowak1.pal"

MarowakLv32CardGfx::
	INCBIN "gfx/cards/marowak2.2bpp"
	INCBIN "gfx/cards/marowak2.pal"

HitmonleeCardGfx::
	INCBIN "gfx/cards/hitmonlee.2bpp"
	INCBIN "gfx/cards/hitmonlee.pal"

HitmonchanCardGfx::
	INCBIN "gfx/cards/hitmonchan.2bpp"
	INCBIN "gfx/cards/hitmonchan.pal"

RhyhornCardGfx::
	INCBIN "gfx/cards/rhyhorn.2bpp"
	INCBIN "gfx/cards/rhyhorn.pal"

RhydonCardGfx::
	INCBIN "gfx/cards/rhydon.2bpp"
	INCBIN "gfx/cards/rhydon.pal"

KabutoCardGfx::
	INCBIN "gfx/cards/kabuto.2bpp"
	INCBIN "gfx/cards/kabuto.pal"

KabutopsCardGfx::
	INCBIN "gfx/cards/kabutops.2bpp"
	INCBIN "gfx/cards/kabutops.pal"

AerodactylCardGfx::
	INCBIN "gfx/cards/aerodactyl.2bpp"
	INCBIN "gfx/cards/aerodactyl.pal"

AbraCardGfx::
	INCBIN "gfx/cards/abra.2bpp"
	INCBIN "gfx/cards/abra.pal"

KadabraCardGfx::
	INCBIN "gfx/cards/kadabra.2bpp"
	INCBIN "gfx/cards/kadabra.pal"

AlakazamCardGfx::
	INCBIN "gfx/cards/alakazam.2bpp"
	INCBIN "gfx/cards/alakazam.pal"

SlowpokeLv9CardGfx::
	INCBIN "gfx/cards/slowpoke1.2bpp"
	INCBIN "gfx/cards/slowpoke1.pal"

SlowpokeLv18CardGfx::
	INCBIN "gfx/cards/slowpoke2.2bpp"
	INCBIN "gfx/cards/slowpoke2.pal"

SlowbroCardGfx::
	INCBIN "gfx/cards/slowbro.2bpp"
	INCBIN "gfx/cards/slowbro.pal"

	ds $58

SECTION "Card Gfx 8", ROMX

GastlyLv8CardGfx::
	INCBIN "gfx/cards/gastly1.2bpp"
	INCBIN "gfx/cards/gastly1.pal"

GastlyLv17CardGfx::
	INCBIN "gfx/cards/gastly2.2bpp"
	INCBIN "gfx/cards/gastly2.pal"

HaunterLv17CardGfx::
	INCBIN "gfx/cards/haunter1.2bpp"
	INCBIN "gfx/cards/haunter1.pal"

HaunterLv22CardGfx::
	INCBIN "gfx/cards/haunter2.2bpp"
	INCBIN "gfx/cards/haunter2.pal"

GengarCardGfx::
	INCBIN "gfx/cards/gengar.2bpp"
	INCBIN "gfx/cards/gengar.pal"

DrowzeeCardGfx::
	INCBIN "gfx/cards/drowzee.2bpp"
	INCBIN "gfx/cards/drowzee.pal"

HypnoCardGfx::
	INCBIN "gfx/cards/hypno.2bpp"
	INCBIN "gfx/cards/hypno.pal"

MrMimeCardGfx::
	INCBIN "gfx/cards/mrmime.2bpp"
	INCBIN "gfx/cards/mrmime.pal"

JynxCardGfx::
	INCBIN "gfx/cards/jynx.2bpp"
	vc_patch Lighten_Jynx_purple_color
IF DEF(_VC)
	INCBIN "gfx/cards/jynx.pal", 0, 6
	rgb 19, 10, 18
ELSE
	INCBIN "gfx/cards/jynx.pal"
ENDC
	vc_patch_end

MewtwoLv53CardGfx::
	INCBIN "gfx/cards/mewtwo1.2bpp"
	INCBIN "gfx/cards/mewtwo1.pal"

MewtwoLv60CardGfx::
	INCBIN "gfx/cards/mewtwo2.2bpp"
	INCBIN "gfx/cards/mewtwo2.pal"

MewtwoAltLV60CardGfx::
	INCBIN "gfx/cards/mewtwo3.2bpp"
	INCBIN "gfx/cards/mewtwo3.pal"

MewLv8CardGfx::
	INCBIN "gfx/cards/mew1.2bpp"
	INCBIN "gfx/cards/mew1.pal"

MewLv15CardGfx::
	INCBIN "gfx/cards/mew2.2bpp"
	INCBIN "gfx/cards/mew2.pal"

MewLv23CardGfx::
	INCBIN "gfx/cards/mew3.2bpp"
	INCBIN "gfx/cards/mew3.pal"

PidgeyCardGfx::
	INCBIN "gfx/cards/pidgey.2bpp"
	INCBIN "gfx/cards/pidgey.pal"

PidgeottoCardGfx::
	INCBIN "gfx/cards/pidgeotto.2bpp"
	INCBIN "gfx/cards/pidgeotto.pal"

PidgeotLv38CardGfx::
	INCBIN "gfx/cards/pidgeot1.2bpp"
	INCBIN "gfx/cards/pidgeot1.pal"

PidgeotLv40CardGfx::
	INCBIN "gfx/cards/pidgeot2.2bpp"
	INCBIN "gfx/cards/pidgeot2.pal"

RattataCardGfx::
	INCBIN "gfx/cards/rattata.2bpp"
	INCBIN "gfx/cards/rattata.pal"

RaticateCardGfx::
	INCBIN "gfx/cards/raticate.2bpp"
	INCBIN "gfx/cards/raticate.pal"

	ds $58

SECTION "Card Gfx 9", ROMX

SpearowCardGfx::
	INCBIN "gfx/cards/spearow.2bpp"
	INCBIN "gfx/cards/spearow.pal"

FearowCardGfx::
	INCBIN "gfx/cards/fearow.2bpp"
	INCBIN "gfx/cards/fearow.pal"

ClefairyCardGfx::
	INCBIN "gfx/cards/clefairy.2bpp"
	INCBIN "gfx/cards/clefairy.pal"

ClefableCardGfx::
	INCBIN "gfx/cards/clefable.2bpp"
	INCBIN "gfx/cards/clefable.pal"

JigglypuffLv12CardGfx::
	INCBIN "gfx/cards/jigglypuff1.2bpp"
	INCBIN "gfx/cards/jigglypuff1.pal"

JigglypuffLv13CardGfx::
	INCBIN "gfx/cards/jigglypuff2.2bpp"
	INCBIN "gfx/cards/jigglypuff2.pal"

JigglypuffLv14CardGfx::
	INCBIN "gfx/cards/jigglypuff3.2bpp"
	INCBIN "gfx/cards/jigglypuff3.pal"

WigglytuffCardGfx::
	INCBIN "gfx/cards/wigglytuff.2bpp"
	INCBIN "gfx/cards/wigglytuff.pal"

MeowthLv14CardGfx::
	INCBIN "gfx/cards/meowth1.2bpp"
	INCBIN "gfx/cards/meowth1.pal"

MeowthLv15CardGfx::
	INCBIN "gfx/cards/meowth2.2bpp"
	INCBIN "gfx/cards/meowth2.pal"

PersianCardGfx::
	INCBIN "gfx/cards/persian.2bpp"
	INCBIN "gfx/cards/persian.pal"

FarfetchdCardGfx::
	INCBIN "gfx/cards/farfetchd.2bpp"
	INCBIN "gfx/cards/farfetchd.pal"

DoduoCardGfx::
	INCBIN "gfx/cards/doduo.2bpp"
	INCBIN "gfx/cards/doduo.pal"

DodrioCardGfx::
	INCBIN "gfx/cards/dodrio.2bpp"
	INCBIN "gfx/cards/dodrio.pal"

LickitungCardGfx::
	INCBIN "gfx/cards/lickitung.2bpp"
	INCBIN "gfx/cards/lickitung.pal"

ChanseyCardGfx::
	INCBIN "gfx/cards/chansey.2bpp"
	INCBIN "gfx/cards/chansey.pal"

KangaskhanCardGfx::
	INCBIN "gfx/cards/kangaskhan.2bpp"
	INCBIN "gfx/cards/kangaskhan.pal"

TaurosCardGfx::
	INCBIN "gfx/cards/tauros.2bpp"
	INCBIN "gfx/cards/tauros.pal"

DittoCardGfx::
	INCBIN "gfx/cards/ditto.2bpp"
	INCBIN "gfx/cards/ditto.pal"

EeveeCardGfx::
	INCBIN "gfx/cards/eevee.2bpp"
	INCBIN "gfx/cards/eevee.pal"

PorygonCardGfx::
	INCBIN "gfx/cards/porygon.2bpp"
	INCBIN "gfx/cards/porygon.pal"

	ds $58

SECTION "Card Gfx 10", ROMX

SnorlaxCardGfx::
	INCBIN "gfx/cards/snorlax.2bpp"
	INCBIN "gfx/cards/snorlax.pal"

DratiniCardGfx::
	INCBIN "gfx/cards/dratini.2bpp"
	INCBIN "gfx/cards/dratini.pal"

DragonairCardGfx::
	INCBIN "gfx/cards/dragonair.2bpp"
	INCBIN "gfx/cards/dragonair.pal"

DragoniteLv41CardGfx::
	INCBIN "gfx/cards/dragonite1.2bpp"
	INCBIN "gfx/cards/dragonite1.pal"

DragoniteLv45CardGfx::
	INCBIN "gfx/cards/dragonite2.2bpp"
	INCBIN "gfx/cards/dragonite2.pal"

ProfessorOakCardGfx::
	INCBIN "gfx/cards/professoroak.2bpp"
	INCBIN "gfx/cards/professoroak.pal"

ImposterProfessorOakCardGfx::
	INCBIN "gfx/cards/imposterprofessoroak.2bpp"
	INCBIN "gfx/cards/imposterprofessoroak.pal"

BillCardGfx::
	INCBIN "gfx/cards/bill.2bpp"
	INCBIN "gfx/cards/bill.pal"

MrFujiCardGfx::
	INCBIN "gfx/cards/mrfuji.2bpp"
	INCBIN "gfx/cards/mrfuji.pal"

LassCardGfx::
	INCBIN "gfx/cards/lass.2bpp"
	INCBIN "gfx/cards/lass.pal"

ImakuniCardGfx::
	INCBIN "gfx/cards/imakuni.2bpp"
	INCBIN "gfx/cards/imakuni.pal"

PokemonTraderCardGfx::
	INCBIN "gfx/cards/pokemontrader.2bpp"
	INCBIN "gfx/cards/pokemontrader.pal"

PokemonBreederCardGfx::
	INCBIN "gfx/cards/pokemonbreeder.2bpp"
	INCBIN "gfx/cards/pokemonbreeder.pal"

ClefairyDollCardGfx::
	INCBIN "gfx/cards/clefairydoll.2bpp"
	INCBIN "gfx/cards/clefairydoll.pal"

MysteriousFossilCardGfx::
	INCBIN "gfx/cards/mysteriousfossil.2bpp"
	INCBIN "gfx/cards/mysteriousfossil.pal"

EnergyRetrievalCardGfx::
	INCBIN "gfx/cards/energyretrieval.2bpp"
	INCBIN "gfx/cards/energyretrieval.pal"

SuperEnergyRetrievalCardGfx::
	INCBIN "gfx/cards/superenergyretrieval.2bpp"
	INCBIN "gfx/cards/superenergyretrieval.pal"

EnergySearchCardGfx::
	INCBIN "gfx/cards/energysearch.2bpp"
	INCBIN "gfx/cards/energysearch.pal"

EnergyRemovalCardGfx::
	INCBIN "gfx/cards/energyremoval.2bpp"
	INCBIN "gfx/cards/energyremoval.pal"

SuperEnergyRemovalCardGfx::
	INCBIN "gfx/cards/superenergyremoval.2bpp"
	INCBIN "gfx/cards/superenergyremoval.pal"

SwitchCardGfx::
	INCBIN "gfx/cards/switch.2bpp"
	INCBIN "gfx/cards/switch.pal"

	ds $58

SECTION "Card Gfx 11", ROMX

PokemonCenterCardGfx::
	INCBIN "gfx/cards/pokemoncenter.2bpp"
	INCBIN "gfx/cards/pokemoncenter.pal"

PokeBallCardGfx::
	INCBIN "gfx/cards/pokeball.2bpp"
	INCBIN "gfx/cards/pokeball.pal"

ScoopUpCardGfx::
	INCBIN "gfx/cards/scoopup.2bpp"
	INCBIN "gfx/cards/scoopup.pal"

ComputerSearchCardGfx::
	INCBIN "gfx/cards/computersearch.2bpp"
	INCBIN "gfx/cards/computersearch.pal"

PokedexCardGfx::
	INCBIN "gfx/cards/pokedex.2bpp"
	INCBIN "gfx/cards/pokedex.pal"

PlusPowerCardGfx::
	INCBIN "gfx/cards/pluspower.2bpp"
	INCBIN "gfx/cards/pluspower.pal"

DefenderCardGfx::
	INCBIN "gfx/cards/defender.2bpp"
	INCBIN "gfx/cards/defender.pal"

ItemFinderCardGfx::
	INCBIN "gfx/cards/itemfinder.2bpp"
	INCBIN "gfx/cards/itemfinder.pal"

GustOfWindCardGfx::
	INCBIN "gfx/cards/gustofwind.2bpp"
	INCBIN "gfx/cards/gustofwind.pal"

DevolutionSprayCardGfx::
	INCBIN "gfx/cards/devolutionspray.2bpp"
	INCBIN "gfx/cards/devolutionspray.pal"

PotionCardGfx::
	INCBIN "gfx/cards/potion.2bpp"
	INCBIN "gfx/cards/potion.pal"

SuperPotionCardGfx::
	INCBIN "gfx/cards/superpotion.2bpp"
	INCBIN "gfx/cards/superpotion.pal"

FullHealCardGfx::
	INCBIN "gfx/cards/fullheal.2bpp"
	INCBIN "gfx/cards/fullheal.pal"

ReviveCardGfx::
	INCBIN "gfx/cards/revive.2bpp"
	INCBIN "gfx/cards/revive.pal"

MaintenanceCardGfx::
	INCBIN "gfx/cards/maintenance.2bpp"
	INCBIN "gfx/cards/maintenance.pal"

PokemonFluteCardGfx::
	INCBIN "gfx/cards/pokemonflute.2bpp"
	INCBIN "gfx/cards/pokemonflute.pal"

GamblerCardGfx::
	INCBIN "gfx/cards/gambler.2bpp"
	INCBIN "gfx/cards/gambler.pal"

RecycleCardGfx::
	INCBIN "gfx/cards/recycle.2bpp"
	INCBIN "gfx/cards/recycle.pal"
