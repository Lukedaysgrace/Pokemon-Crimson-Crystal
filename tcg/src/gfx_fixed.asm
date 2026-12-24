INCLUDE "macros.asm"
INCLUDE "constants.asm"

; Graphics whose bank is worked out from their address, so the sections have to
; stay whole and in consecutive banks: Gfx 1 and 2 (SetFontsDataBank in
; home/tiles.asm) and all of Card Gfx (LoadCardGfx in home/card_data.asm).
;
; Each .card is a packed picture and its palettes: see tools/tcg/card_art.py, which
; has also divided them among the sections.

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

; a Prize that's face up, and icons of the sets that are only in the second game
DuelSecondGameGraphics::
INCBIN "gfx/duel/second_game.2bpp"

DuelBoxMessages::
INCBIN "gfx/duel/box_messages.2bpp"

SECTION "Card Gfx 1", ROMX

CardGraphics::

GrassEnergyCardGfx::
	INCBIN "gfx/cards/grassenergy.card"

FireEnergyCardGfx::
	INCBIN "gfx/cards/fireenergy.card"

WaterEnergyCardGfx::
	INCBIN "gfx/cards/waterenergy.card"

LightningEnergyCardGfx::
	INCBIN "gfx/cards/lightningenergy.card"

FightingEnergyCardGfx::
	INCBIN "gfx/cards/fightingenergy.card"

PsychicEnergyCardGfx::
	INCBIN "gfx/cards/psychicenergy.card"

DoubleColorlessEnergyCardGfx::
	INCBIN "gfx/cards/doublecolorlessenergy.card"

BulbasaurCardGfx::
	INCBIN "gfx/cards/bulbasaur.card"

IvysaurCardGfx::
	INCBIN "gfx/cards/ivysaur.card"

VenusaurLv64CardGfx::
	INCBIN "gfx/cards/venusaur1.card"

VenusaurLv67CardGfx::
	INCBIN "gfx/cards/venusaur2.card"

CaterpieCardGfx::
	INCBIN "gfx/cards/caterpie.card"

MetapodCardGfx::
	INCBIN "gfx/cards/metapod.card"

ButterfreeCardGfx::
	INCBIN "gfx/cards/butterfree.card"

WeedleCardGfx::
	INCBIN "gfx/cards/weedle.card"

KakunaCardGfx::
	INCBIN "gfx/cards/kakuna.card"

BeedrillCardGfx::
	INCBIN "gfx/cards/beedrill.card"

EkansCardGfx::
	INCBIN "gfx/cards/ekans.card"

ArbokCardGfx::
	INCBIN "gfx/cards/arbok.card"

NidoranFCardGfx::
	INCBIN "gfx/cards/nidoranf.card"

NidorinaCardGfx::
	INCBIN "gfx/cards/nidorina.card"

NidoqueenCardGfx::
	INCBIN "gfx/cards/nidoqueen.card"

SECTION "Card Gfx 2", ROMX

NidoranMCardGfx::
	INCBIN "gfx/cards/nidoranm.card"

NidorinoCardGfx::
	INCBIN "gfx/cards/nidorino.card"

NidokingCardGfx::
	INCBIN "gfx/cards/nidoking.card"

ZubatCardGfx::
	INCBIN "gfx/cards/zubat.card"

GolbatCardGfx::
	INCBIN "gfx/cards/golbat.card"

OddishCardGfx::
	INCBIN "gfx/cards/oddish.card"

GloomCardGfx::
	INCBIN "gfx/cards/gloom.card"

VileplumeCardGfx::
	INCBIN "gfx/cards/vileplume.card"

ParasCardGfx::
	INCBIN "gfx/cards/paras.card"

ParasectCardGfx::
	INCBIN "gfx/cards/parasect.card"

VenonatCardGfx::
	INCBIN "gfx/cards/venonat.card"

VenomothCardGfx::
	INCBIN "gfx/cards/venomoth.card"

BellsproutCardGfx::
	INCBIN "gfx/cards/bellsprout.card"

WeepinbellCardGfx::
	INCBIN "gfx/cards/weepinbell.card"

VictreebelCardGfx::
	INCBIN "gfx/cards/victreebel.card"

GrimerCardGfx::
	INCBIN "gfx/cards/grimer.card"

MukCardGfx::
	INCBIN "gfx/cards/muk.card"

ExeggcuteCardGfx::
	INCBIN "gfx/cards/exeggcute.card"

ExeggutorCardGfx::
	INCBIN "gfx/cards/exeggutor.card"

KoffingCardGfx::
	INCBIN "gfx/cards/koffing.card"

WeezingCardGfx::
	INCBIN "gfx/cards/weezing.card"

TangelaLv8CardGfx::
	INCBIN "gfx/cards/tangela1.card"

SECTION "Card Gfx 3", ROMX

TangelaLv12CardGfx::
	INCBIN "gfx/cards/tangela2.card"

ScytherCardGfx::
	INCBIN "gfx/cards/scyther.card"

PinsirCardGfx::
	INCBIN "gfx/cards/pinsir.card"

CharmanderCardGfx::
	INCBIN "gfx/cards/charmander.card"

CharmeleonCardGfx::
	INCBIN "gfx/cards/charmeleon.card"

CharizardCardGfx::
	INCBIN "gfx/cards/charizard.card"

VulpixCardGfx::
	INCBIN "gfx/cards/vulpix.card"

NinetalesLv32CardGfx::
	INCBIN "gfx/cards/ninetales1.card"

NinetalesLv35CardGfx::
	INCBIN "gfx/cards/ninetales2.card"

GrowlitheCardGfx::
	INCBIN "gfx/cards/growlithe.card"

ArcanineLv34CardGfx::
	INCBIN "gfx/cards/arcanine1.card"

ArcanineLv45CardGfx::
	INCBIN "gfx/cards/arcanine2.card"

PonytaCardGfx::
	INCBIN "gfx/cards/ponyta.card"

RapidashCardGfx::
	INCBIN "gfx/cards/rapidash.card"

MagmarLv24CardGfx::
	INCBIN "gfx/cards/magmar1.card"

MagmarLv31CardGfx::
	INCBIN "gfx/cards/magmar2.card"

FlareonLv22CardGfx::
	INCBIN "gfx/cards/flareon1.card"

FlareonLv28CardGfx::
	INCBIN "gfx/cards/flareon2.card"

MoltresLv35CardGfx::
	INCBIN "gfx/cards/moltres1.card"

MoltresLv37CardGfx::
	INCBIN "gfx/cards/moltres2.card"

SquirtleCardGfx::
	INCBIN "gfx/cards/squirtle.card"

WartortleCardGfx::
	INCBIN "gfx/cards/wartortle.card"

SECTION "Card Gfx 4", ROMX

BlastoiseCardGfx::
	INCBIN "gfx/cards/blastoise.card"

PsyduckCardGfx::
	INCBIN "gfx/cards/psyduck.card"

GolduckCardGfx::
	INCBIN "gfx/cards/golduck.card"

PoliwagCardGfx::
	INCBIN "gfx/cards/poliwag.card"

PoliwhirlCardGfx::
	INCBIN "gfx/cards/poliwhirl.card"

PoliwrathCardGfx::
	INCBIN "gfx/cards/poliwrath.card"

TentacoolCardGfx::
	INCBIN "gfx/cards/tentacool.card"

TentacruelCardGfx::
	INCBIN "gfx/cards/tentacruel.card"

SeelCardGfx::
	INCBIN "gfx/cards/seel.card"

DewgongCardGfx::
	INCBIN "gfx/cards/dewgong.card"

ShellderCardGfx::
	INCBIN "gfx/cards/shellder.card"

CloysterCardGfx::
	INCBIN "gfx/cards/cloyster.card"

KrabbyCardGfx::
	INCBIN "gfx/cards/krabby.card"

KinglerCardGfx::
	INCBIN "gfx/cards/kingler.card"

HorseaCardGfx::
	INCBIN "gfx/cards/horsea.card"

SeadraCardGfx::
	INCBIN "gfx/cards/seadra.card"

GoldeenCardGfx::
	INCBIN "gfx/cards/goldeen.card"

SeakingCardGfx::
	INCBIN "gfx/cards/seaking.card"

StaryuCardGfx::
	INCBIN "gfx/cards/staryu.card"

StarmieCardGfx::
	INCBIN "gfx/cards/starmie.card"

MagikarpCardGfx::
	INCBIN "gfx/cards/magikarp.card"

GyaradosCardGfx::
	INCBIN "gfx/cards/gyarados.card"

SECTION "Card Gfx 5", ROMX

LaprasCardGfx::
	INCBIN "gfx/cards/lapras.card"

VaporeonLv29CardGfx::
	INCBIN "gfx/cards/vaporeon1.card"

VaporeonLv42CardGfx::
	INCBIN "gfx/cards/vaporeon2.card"

OmanyteCardGfx::
	INCBIN "gfx/cards/omanyte.card"

OmastarCardGfx::
	INCBIN "gfx/cards/omastar.card"

ArticunoLv35CardGfx::
	INCBIN "gfx/cards/articuno1.card"

ArticunoLv37CardGfx::
	INCBIN "gfx/cards/articuno2.card"

PikachuLv12CardGfx::
	INCBIN "gfx/cards/pikachu1.card"

PikachuLv14CardGfx::
	INCBIN "gfx/cards/pikachu2.card"

PikachuLv16CardGfx::
	INCBIN "gfx/cards/pikachu3.card"

PikachuAltLv16CardGfx::
	INCBIN "gfx/cards/pikachu4.card"

FlyingPikachuCardGfx::
	INCBIN "gfx/cards/flyingpikachu.card"

SurfingPikachuLv13CardGfx::
	INCBIN "gfx/cards/surfingpikachu1.card"

SurfingPikachuAltLv13CardGfx::
	INCBIN "gfx/cards/surfingpikachu2.card"

RaichuLv40CardGfx::
	INCBIN "gfx/cards/raichu1.card"

RaichuLv45CardGfx::
	INCBIN "gfx/cards/raichu2.card"

MagnemiteLv13CardGfx::
	INCBIN "gfx/cards/magnemite1.card"

MagnemiteLv15CardGfx::
	INCBIN "gfx/cards/magnemite2.card"

MagnetonLv28CardGfx::
	INCBIN "gfx/cards/magneton1.card"

MagnetonLv35CardGfx::
	INCBIN "gfx/cards/magneton2.card"

VoltorbCardGfx::
	INCBIN "gfx/cards/voltorb.card"

ElectrodeLv35CardGfx::
	INCBIN "gfx/cards/electrode1.card"

ElectrodeLv42CardGfx::
	INCBIN "gfx/cards/electrode2.card"

SECTION "Card Gfx 6", ROMX

ElectabuzzLv20CardGfx::
	INCBIN "gfx/cards/electabuzz1.card"

ElectabuzzLv35CardGfx::
	INCBIN "gfx/cards/electabuzz2.card"

JolteonLv24CardGfx::
	INCBIN "gfx/cards/jolteon1.card"

JolteonLv29CardGfx::
	INCBIN "gfx/cards/jolteon2.card"

ZapdosLv40CardGfx::
	INCBIN "gfx/cards/zapdos1.card"

ZapdosLv64CardGfx::
	INCBIN "gfx/cards/zapdos2.card"

ZapdosLv68CardGfx::
	INCBIN "gfx/cards/zapdos3.card"

SandshrewCardGfx::
	INCBIN "gfx/cards/sandshrew.card"

SandslashCardGfx::
	INCBIN "gfx/cards/sandslash.card"

DiglettCardGfx::
	INCBIN "gfx/cards/diglett.card"

DugtrioCardGfx::
	INCBIN "gfx/cards/dugtrio.card"

MankeyCardGfx::
	INCBIN "gfx/cards/mankey.card"

PrimeapeCardGfx::
	INCBIN "gfx/cards/primeape.card"

MachopCardGfx::
	INCBIN "gfx/cards/machop.card"

MachokeCardGfx::
	INCBIN "gfx/cards/machoke.card"

MachampCardGfx::
	INCBIN "gfx/cards/machamp.card"

GeodudeCardGfx::
	INCBIN "gfx/cards/geodude.card"

GravelerCardGfx::
	INCBIN "gfx/cards/graveler.card"

GolemCardGfx::
	INCBIN "gfx/cards/golem.card"

OnixCardGfx::
	INCBIN "gfx/cards/onix.card"

CuboneCardGfx::
	INCBIN "gfx/cards/cubone.card"

MarowakLv26CardGfx::
	INCBIN "gfx/cards/marowak1.card"

SECTION "Card Gfx 7", ROMX

MarowakLv32CardGfx::
	INCBIN "gfx/cards/marowak2.card"

HitmonleeCardGfx::
	INCBIN "gfx/cards/hitmonlee.card"

HitmonchanCardGfx::
	INCBIN "gfx/cards/hitmonchan.card"

RhyhornCardGfx::
	INCBIN "gfx/cards/rhyhorn.card"

RhydonCardGfx::
	INCBIN "gfx/cards/rhydon.card"

KabutoCardGfx::
	INCBIN "gfx/cards/kabuto.card"

KabutopsCardGfx::
	INCBIN "gfx/cards/kabutops.card"

AerodactylCardGfx::
	INCBIN "gfx/cards/aerodactyl.card"

AbraCardGfx::
	INCBIN "gfx/cards/abra.card"

KadabraCardGfx::
	INCBIN "gfx/cards/kadabra.card"

AlakazamCardGfx::
	INCBIN "gfx/cards/alakazam.card"

SlowpokeLv9CardGfx::
	INCBIN "gfx/cards/slowpoke1.card"

SlowpokeLv18CardGfx::
	INCBIN "gfx/cards/slowpoke2.card"

SlowbroCardGfx::
	INCBIN "gfx/cards/slowbro.card"

GastlyLv8CardGfx::
	INCBIN "gfx/cards/gastly1.card"

GastlyLv17CardGfx::
	INCBIN "gfx/cards/gastly2.card"

HaunterLv17CardGfx::
	INCBIN "gfx/cards/haunter1.card"

HaunterLv22CardGfx::
	INCBIN "gfx/cards/haunter2.card"

GengarCardGfx::
	INCBIN "gfx/cards/gengar.card"

DrowzeeCardGfx::
	INCBIN "gfx/cards/drowzee.card"

HypnoCardGfx::
	INCBIN "gfx/cards/hypno.card"

MrMimeCardGfx::
	INCBIN "gfx/cards/mrmime.card"

JynxCardGfx::
	INCBIN "gfx/cards/jynx.card"

MewtwoLv53CardGfx::
	INCBIN "gfx/cards/mewtwo1.card"

SECTION "Card Gfx 8", ROMX

MewtwoLv60CardGfx::
	INCBIN "gfx/cards/mewtwo2.card"

MewtwoAltLV60CardGfx::
	INCBIN "gfx/cards/mewtwo3.card"

MewLv8CardGfx::
	INCBIN "gfx/cards/mew1.card"

MewLv15CardGfx::
	INCBIN "gfx/cards/mew2.card"

MewLv23CardGfx::
	INCBIN "gfx/cards/mew3.card"

PidgeyCardGfx::
	INCBIN "gfx/cards/pidgey.card"

PidgeottoCardGfx::
	INCBIN "gfx/cards/pidgeotto.card"

PidgeotLv38CardGfx::
	INCBIN "gfx/cards/pidgeot1.card"

PidgeotLv40CardGfx::
	INCBIN "gfx/cards/pidgeot2.card"

RattataCardGfx::
	INCBIN "gfx/cards/rattata.card"

RaticateCardGfx::
	INCBIN "gfx/cards/raticate.card"

SpearowCardGfx::
	INCBIN "gfx/cards/spearow.card"

FearowCardGfx::
	INCBIN "gfx/cards/fearow.card"

ClefairyCardGfx::
	INCBIN "gfx/cards/clefairy.card"

ClefableCardGfx::
	INCBIN "gfx/cards/clefable.card"

JigglypuffLv12CardGfx::
	INCBIN "gfx/cards/jigglypuff1.card"

JigglypuffLv13CardGfx::
	INCBIN "gfx/cards/jigglypuff2.card"

JigglypuffLv14CardGfx::
	INCBIN "gfx/cards/jigglypuff3.card"

WigglytuffCardGfx::
	INCBIN "gfx/cards/wigglytuff.card"

MeowthLv14CardGfx::
	INCBIN "gfx/cards/meowth1.card"

MeowthLv15CardGfx::
	INCBIN "gfx/cards/meowth2.card"

PersianCardGfx::
	INCBIN "gfx/cards/persian.card"

FarfetchdCardGfx::
	INCBIN "gfx/cards/farfetchd.card"

SECTION "Card Gfx 9", ROMX

DoduoCardGfx::
	INCBIN "gfx/cards/doduo.card"

DodrioCardGfx::
	INCBIN "gfx/cards/dodrio.card"

LickitungCardGfx::
	INCBIN "gfx/cards/lickitung.card"

ChanseyCardGfx::
	INCBIN "gfx/cards/chansey.card"

KangaskhanCardGfx::
	INCBIN "gfx/cards/kangaskhan.card"

TaurosCardGfx::
	INCBIN "gfx/cards/tauros.card"

DittoCardGfx::
	INCBIN "gfx/cards/ditto.card"

EeveeCardGfx::
	INCBIN "gfx/cards/eevee.card"

PorygonCardGfx::
	INCBIN "gfx/cards/porygon.card"

SnorlaxCardGfx::
	INCBIN "gfx/cards/snorlax.card"

DratiniCardGfx::
	INCBIN "gfx/cards/dratini.card"

DragonairCardGfx::
	INCBIN "gfx/cards/dragonair.card"

DragoniteLv41CardGfx::
	INCBIN "gfx/cards/dragonite1.card"

DragoniteLv45CardGfx::
	INCBIN "gfx/cards/dragonite2.card"

ProfessorOakCardGfx::
	INCBIN "gfx/cards/professoroak.card"

ImposterProfessorOakCardGfx::
	INCBIN "gfx/cards/imposterprofessoroak.card"

BillCardGfx::
	INCBIN "gfx/cards/bill.card"

MrFujiCardGfx::
	INCBIN "gfx/cards/mrfuji.card"

LassCardGfx::
	INCBIN "gfx/cards/lass.card"

ImakuniCardGfx::
	INCBIN "gfx/cards/imakuni.card"

PokemonTraderCardGfx::
	INCBIN "gfx/cards/pokemontrader.card"

PokemonBreederCardGfx::
	INCBIN "gfx/cards/pokemonbreeder.card"

ClefairyDollCardGfx::
	INCBIN "gfx/cards/clefairydoll.card"

SECTION "Card Gfx 10", ROMX

MysteriousFossilCardGfx::
	INCBIN "gfx/cards/mysteriousfossil.card"

EnergyRetrievalCardGfx::
	INCBIN "gfx/cards/energyretrieval.card"

SuperEnergyRetrievalCardGfx::
	INCBIN "gfx/cards/superenergyretrieval.card"

EnergySearchCardGfx::
	INCBIN "gfx/cards/energysearch.card"

EnergyRemovalCardGfx::
	INCBIN "gfx/cards/energyremoval.card"

SuperEnergyRemovalCardGfx::
	INCBIN "gfx/cards/superenergyremoval.card"

SwitchCardGfx::
	INCBIN "gfx/cards/switch.card"

PokemonCenterCardGfx::
	INCBIN "gfx/cards/pokemoncenter.card"

PokeBallCardGfx::
	INCBIN "gfx/cards/pokeball.card"

ScoopUpCardGfx::
	INCBIN "gfx/cards/scoopup.card"

ComputerSearchCardGfx::
	INCBIN "gfx/cards/computersearch.card"

PokedexCardGfx::
	INCBIN "gfx/cards/pokedex.card"

PlusPowerCardGfx::
	INCBIN "gfx/cards/pluspower.card"

DefenderCardGfx::
	INCBIN "gfx/cards/defender.card"

ItemFinderCardGfx::
	INCBIN "gfx/cards/itemfinder.card"

GustOfWindCardGfx::
	INCBIN "gfx/cards/gustofwind.card"

DevolutionSprayCardGfx::
	INCBIN "gfx/cards/devolutionspray.card"

PotionCardGfx::
	INCBIN "gfx/cards/potion.card"

SuperPotionCardGfx::
	INCBIN "gfx/cards/superpotion.card"

FullHealCardGfx::
	INCBIN "gfx/cards/fullheal.card"

ReviveCardGfx::
	INCBIN "gfx/cards/revive.card"

MaintenanceCardGfx::
	INCBIN "gfx/cards/maintenance.card"

PokemonFluteCardGfx::
	INCBIN "gfx/cards/pokemonflute.card"

GamblerCardGfx::
	INCBIN "gfx/cards/gambler.card"

RecycleCardGfx::
	INCBIN "gfx/cards/recycle.card"

; The second game's cards, with three palettes each. They have to start a bank.

SECTION "Card Gfx 11", ROMX

NewCardGraphics::

PotionEnergyCardGfx::
	INCBIN "gfx/cards/gr/potion_energy.card"

FullHealEnergyCardGfx::
	INCBIN "gfx/cards/gr/full_heal_energy.card"

RainbowEnergyCardGfx::
	INCBIN "gfx/cards/gr/rainbow_energy.card"

RecycleEnergyCardGfx::
	INCBIN "gfx/cards/gr/recycle_energy.card"

BulbasaurLv12CardGfx::
	INCBIN "gfx/cards/gr/bulbasaur_lv12.card"

BulbasaurLv15CardGfx::
	INCBIN "gfx/cards/gr/bulbasaur_lv15.card"

IvysaurLv26CardGfx::
	INCBIN "gfx/cards/gr/ivysaur_lv26.card"

DarkIvysaurCardGfx::
	INCBIN "gfx/cards/gr/dark_ivysaur.card"

VenusaurAltLv67CardGfx::
	INCBIN "gfx/cards/gr/venusaur_alt_lv67.card"

DarkVenusaurCardGfx::
	INCBIN "gfx/cards/gr/dark_venusaur.card"

MetapodLv20CardGfx::
	INCBIN "gfx/cards/gr/metapod_lv20.card"

WeedleLv15CardGfx::
	INCBIN "gfx/cards/gr/weedle_lv15.card"

KakunaLv20CardGfx::
	INCBIN "gfx/cards/gr/kakuna_lv20.card"

EkansLv15CardGfx::
	INCBIN "gfx/cards/gr/ekans_lv15.card"

ArbokLv30CardGfx::
	INCBIN "gfx/cards/gr/arbok_lv30.card"

DarkArbokCardGfx::
	INCBIN "gfx/cards/gr/dark_arbok.card"

NidoranFLv12CardGfx::
	INCBIN "gfx/cards/gr/nidoranf_lv12.card"

NidorinaLv22CardGfx::
	INCBIN "gfx/cards/gr/nidorina_lv22.card"

NidoranMLv22CardGfx::
	INCBIN "gfx/cards/gr/nidoranm_lv22.card"

NidorinoLv23CardGfx::
	INCBIN "gfx/cards/gr/nidorino_lv23.card"

ZubatLv9CardGfx::
	INCBIN "gfx/cards/gr/zubat_lv9.card"

ZubatLv12CardGfx::
	INCBIN "gfx/cards/gr/zubat_lv12.card"

GolbatLv25CardGfx::
	INCBIN "gfx/cards/gr/golbat_lv25.card"

SECTION "Card Gfx 12", ROMX

DarkGolbatCardGfx::
	INCBIN "gfx/cards/gr/dark_golbat.card"

OddishLv21CardGfx::
	INCBIN "gfx/cards/gr/oddish_lv21.card"

DarkGloomCardGfx::
	INCBIN "gfx/cards/gr/dark_gloom.card"

DarkVileplumeCardGfx::
	INCBIN "gfx/cards/gr/dark_vileplume.card"

ParasLv15CardGfx::
	INCBIN "gfx/cards/gr/paras_lv15.card"

ParasectLv29CardGfx::
	INCBIN "gfx/cards/gr/parasect_lv29.card"

VenonatLv15CardGfx::
	INCBIN "gfx/cards/gr/venonat_lv15.card"

VenomothLv22CardGfx::
	INCBIN "gfx/cards/gr/venomoth_lv22.card"

BellsproutLv10CardGfx::
	INCBIN "gfx/cards/gr/bellsprout_lv10.card"

WeepinbellLv23CardGfx::
	INCBIN "gfx/cards/gr/weepinbell_lv23.card"

GrimerLv10CardGfx::
	INCBIN "gfx/cards/gr/grimer_lv10.card"

DarkMukCardGfx::
	INCBIN "gfx/cards/gr/dark_muk.card"

KoffingLv12CardGfx::
	INCBIN "gfx/cards/gr/koffing_lv12.card"

KoffingLv14CardGfx::
	INCBIN "gfx/cards/gr/koffing_lv14.card"

WeezingLv26CardGfx::
	INCBIN "gfx/cards/gr/weezing_lv26.card"

DarkWeezingCardGfx::
	INCBIN "gfx/cards/gr/dark_weezing.card"

ScytherLv23CardGfx::
	INCBIN "gfx/cards/gr/scyther_lv23.card"

PinsirLv15CardGfx::
	INCBIN "gfx/cards/gr/pinsir_lv15.card"

CharmanderLv9CardGfx::
	INCBIN "gfx/cards/gr/charmander_lv9.card"

CharmanderLv12CardGfx::
	INCBIN "gfx/cards/gr/charmander_lv12.card"

DarkCharmeleonCardGfx::
	INCBIN "gfx/cards/gr/dark_charmeleon.card"

CharizardAltLv76CardGfx::
	INCBIN "gfx/cards/gr/charizard_alt_lv76.card"

DarkCharizardCardGfx::
	INCBIN "gfx/cards/gr/dark_charizard.card"

SECTION "Card Gfx 13", ROMX

VulpixLv13CardGfx::
	INCBIN "gfx/cards/gr/vulpix_lv13.card"

DarkNinetalesCardGfx::
	INCBIN "gfx/cards/gr/dark_ninetales.card"

GrowlitheLv12CardGfx::
	INCBIN "gfx/cards/gr/growlithe_lv12.card"

GrowlitheLv16CardGfx::
	INCBIN "gfx/cards/gr/growlithe_lv16.card"

ArcanineLv35CardGfx::
	INCBIN "gfx/cards/gr/arcanine_lv35.card"

PonytaLv8CardGfx::
	INCBIN "gfx/cards/gr/ponyta_lv8.card"

PonytaLv15CardGfx::
	INCBIN "gfx/cards/gr/ponyta_lv15.card"

RapidashLv30CardGfx::
	INCBIN "gfx/cards/gr/rapidash_lv30.card"

DarkRapidashCardGfx::
	INCBIN "gfx/cards/gr/dark_rapidash.card"

MagmarLv18CardGfx::
	INCBIN "gfx/cards/gr/magmar_lv18.card"

MagmarLv27CardGfx::
	INCBIN "gfx/cards/gr/magmar_lv27.card"

DarkFlareonCardGfx::
	INCBIN "gfx/cards/gr/dark_flareon.card"

MoltresLv40CardGfx::
	INCBIN "gfx/cards/gr/moltres_lv40.card"

SquirtleLv14CardGfx::
	INCBIN "gfx/cards/gr/squirtle_lv14.card"

SquirtleLv15CardGfx::
	INCBIN "gfx/cards/gr/squirtle_lv15.card"

SquirtleLv16CardGfx::
	INCBIN "gfx/cards/gr/squirtle_lv16.card"

WartortleLv24CardGfx::
	INCBIN "gfx/cards/gr/wartortle_lv24.card"

DarkWartortleCardGfx::
	INCBIN "gfx/cards/gr/dark_wartortle.card"

BlastoiseAltLv52CardGfx::
	INCBIN "gfx/cards/gr/blastoise_alt_lv52.card"

DarkBlastoiseCardGfx::
	INCBIN "gfx/cards/gr/dark_blastoise.card"

PsyduckLv16CardGfx::
	INCBIN "gfx/cards/gr/psyduck_lv16.card"

GolduckLv28CardGfx::
	INCBIN "gfx/cards/gr/golduck_lv28.card"

SECTION "Card Gfx 14", ROMX

DarkGolduckCardGfx::
	INCBIN "gfx/cards/gr/dark_golduck.card"

PoliwagLv15CardGfx::
	INCBIN "gfx/cards/gr/poliwag_lv15.card"

PoliwhirlLv30CardGfx::
	INCBIN "gfx/cards/gr/poliwhirl_lv30.card"

PoliwrathLv40CardGfx::
	INCBIN "gfx/cards/gr/poliwrath_lv40.card"

SeelLv10CardGfx::
	INCBIN "gfx/cards/gr/seel_lv10.card"

DewgongLv24CardGfx::
	INCBIN "gfx/cards/gr/dewgong_lv24.card"

ShellderLv16CardGfx::
	INCBIN "gfx/cards/gr/shellder_lv16.card"

KrabbyLv17CardGfx::
	INCBIN "gfx/cards/gr/krabby_lv17.card"

KinglerLv33CardGfx::
	INCBIN "gfx/cards/gr/kingler_lv33.card"

HorseaLv20CardGfx::
	INCBIN "gfx/cards/gr/horsea_lv20.card"

SeadraLv26CardGfx::
	INCBIN "gfx/cards/gr/seadra_lv26.card"

StaryuLv17CardGfx::
	INCBIN "gfx/cards/gr/staryu_lv17.card"

DarkStarmieCardGfx::
	INCBIN "gfx/cards/gr/dark_starmie.card"

MagikarpLv6CardGfx::
	INCBIN "gfx/cards/gr/magikarp_lv6.card"

MagikarpLv10CardGfx::
	INCBIN "gfx/cards/gr/magikarp_lv10.card"

DarkGyaradosCardGfx::
	INCBIN "gfx/cards/gr/dark_gyarados.card"

LaprasLv24CardGfx::
	INCBIN "gfx/cards/gr/lapras_lv24.card"

DarkVaporeonCardGfx::
	INCBIN "gfx/cards/gr/dark_vaporeon.card"

OmanyteLv20CardGfx::
	INCBIN "gfx/cards/gr/omanyte_lv20.card"

OmanyteLv22CardGfx::
	INCBIN "gfx/cards/gr/omanyte_lv22.card"

OmastarLv36CardGfx::
	INCBIN "gfx/cards/gr/omastar_lv36.card"

ArticunoLv34CardGfx::
	INCBIN "gfx/cards/gr/articuno_lv34.card"

MarillCardGfx::
	INCBIN "gfx/cards/gr/marill.card"

SECTION "Card Gfx 15", ROMX

PikachuLv5CardGfx::
	INCBIN "gfx/cards/gr/pikachu_lv5.card"

PikachuLv13CardGfx::
	INCBIN "gfx/cards/gr/surfing_pikachu_lv13.card"

FlyingPikachuAltLv12CardGfx::
	INCBIN "gfx/cards/gr/flying_pikachu_alt_lv12.card"

RaichuLv32CardGfx::
	INCBIN "gfx/cards/gr/raichu_lv32.card"

RaichuLv33CardGfx::
	INCBIN "gfx/cards/gr/raichu_lv33.card"

DarkRaichuCardGfx::
	INCBIN "gfx/cards/gr/dark_raichu.card"

MagnemiteLv12CardGfx::
	INCBIN "gfx/cards/gr/magnemite_lv12.card"

MagnemiteLv14CardGfx::
	INCBIN "gfx/cards/gr/magnemite_lv14.card"

MagnetonLv30CardGfx::
	INCBIN "gfx/cards/gr/magneton_lv30.card"

DarkMagnetonCardGfx::
	INCBIN "gfx/cards/gr/dark_magneton.card"

VoltorbLv8CardGfx::
	INCBIN "gfx/cards/gr/voltorb_lv8.card"

VoltorbLv13CardGfx::
	INCBIN "gfx/cards/gr/voltorb_lv13.card"

DarkElectrodeCardGfx::
	INCBIN "gfx/cards/gr/dark_electrode.card"

ElectabuzzLv30CardGfx::
	INCBIN "gfx/cards/gr/electabuzz_lv30.card"

DarkJolteonCardGfx::
	INCBIN "gfx/cards/gr/dark_jolteon.card"

ZapdosLv28CardGfx::
	INCBIN "gfx/cards/gr/zapdos_lv28.card"

SandshrewLv15CardGfx::
	INCBIN "gfx/cards/gr/sandshrew_lv15.card"

SandslashLv35CardGfx::
	INCBIN "gfx/cards/gr/sandslash_lv35.card"

DiglettLv15CardGfx::
	INCBIN "gfx/cards/gr/diglett_lv15.card"

DiglettLv16CardGfx::
	INCBIN "gfx/cards/gr/diglett_lv16.card"

DugtrioLv40CardGfx::
	INCBIN "gfx/cards/gr/dugtrio_lv40.card"

DarkDugtrioCardGfx::
	INCBIN "gfx/cards/gr/dark_dugtrio.card"

MankeyAltLv7CardGfx::
	INCBIN "gfx/cards/gr/mankey_alt_lv7.card"

MankeyLv14CardGfx::
	INCBIN "gfx/cards/gr/mankey_lv14.card"

SECTION "Card Gfx 16", ROMX

DarkPrimeapeCardGfx::
	INCBIN "gfx/cards/gr/dark_primeape.card"

MachopLv18CardGfx::
	INCBIN "gfx/cards/gr/machop_lv18.card"

MachopLv24CardGfx::
	INCBIN "gfx/cards/gr/machop_lv24.card"

MachokeLv24CardGfx::
	INCBIN "gfx/cards/gr/machoke_lv24.card"

MachokeLv28CardGfx::
	INCBIN "gfx/cards/gr/machoke_lv28.card"

DarkMachokeCardGfx::
	INCBIN "gfx/cards/gr/dark_machoke.card"

MachampLv54CardGfx::
	INCBIN "gfx/cards/gr/machamp_lv54.card"

DarkMachampCardGfx::
	INCBIN "gfx/cards/gr/dark_machamp.card"

GeodudeLv15CardGfx::
	INCBIN "gfx/cards/gr/geodude_lv15.card"

GravelerLv27CardGfx::
	INCBIN "gfx/cards/gr/graveler_lv27.card"

GravelerLv28CardGfx::
	INCBIN "gfx/cards/gr/graveler_lv28.card"

GolemLv37CardGfx::
	INCBIN "gfx/cards/gr/golem_lv37.card"

OnixLv25CardGfx::
	INCBIN "gfx/cards/gr/onix_lv25.card"

CuboneLv14CardGfx::
	INCBIN "gfx/cards/gr/cubone_lv14.card"

DarkMarowakCardGfx::
	INCBIN "gfx/cards/gr/dark_marowak.card"

HitmonleeLv23CardGfx::
	INCBIN "gfx/cards/gr/hitmonlee_lv23.card"

HitmonchanLv23CardGfx::
	INCBIN "gfx/cards/gr/hitmonchan_lv23.card"

RhydonLv37CardGfx::
	INCBIN "gfx/cards/gr/rhydon_lv37.card"

KabutoLv22CardGfx::
	INCBIN "gfx/cards/gr/kabuto_lv22.card"

AerodactylLv30CardGfx::
	INCBIN "gfx/cards/gr/aerodactyl_lv30.card"

AbraLv8CardGfx::
	INCBIN "gfx/cards/gr/abra_lv8.card"

AbraLv14CardGfx::
	INCBIN "gfx/cards/gr/abra_lv14.card"

KadabraLv39CardGfx::
	INCBIN "gfx/cards/gr/kadabra_lv39.card"

SECTION "Card Gfx 17", ROMX

DarkKadabraCardGfx::
	INCBIN "gfx/cards/gr/dark_kadabra.card"

AlakazamLv45CardGfx::
	INCBIN "gfx/cards/gr/alakazam_lv45.card"

DarkAlakazamCardGfx::
	INCBIN "gfx/cards/gr/dark_alakazam.card"

SlowpokeLv16CardGfx::
	INCBIN "gfx/cards/gr/slowpoke_lv16.card"

SlowbroLv35CardGfx::
	INCBIN "gfx/cards/gr/slowbro_lv35.card"

DarkSlowbroCardGfx::
	INCBIN "gfx/cards/gr/dark_slowbro.card"

GastlyLv13CardGfx::
	INCBIN "gfx/cards/gr/gastly_lv13.card"

HaunterLv25CardGfx::
	INCBIN "gfx/cards/gr/haunter_lv25.card"

HaunterLv26CardGfx::
	INCBIN "gfx/cards/gr/haunter_lv26.card"

DarkHaunterCardGfx::
	INCBIN "gfx/cards/gr/dark_haunter.card"

GengarLv40CardGfx::
	INCBIN "gfx/cards/gr/gengar_lv40.card"

DarkGengarCardGfx::
	INCBIN "gfx/cards/gr/dark_gengar.card"

DrowzeeLv10CardGfx::
	INCBIN "gfx/cards/gr/drowzee_lv10.card"

HypnoLv30CardGfx::
	INCBIN "gfx/cards/gr/hypno_lv30.card"

DarkHypnoCardGfx::
	INCBIN "gfx/cards/gr/dark_hypno.card"

MrMimeLv20CardGfx::
	INCBIN "gfx/cards/gr/mr_mime_lv20.card"

JynxLv18CardGfx::
	INCBIN "gfx/cards/gr/jynx_lv18.card"

JynxLv27CardGfx::
	INCBIN "gfx/cards/gr/jynx_lv27.card"

MewtwoLv30CardGfx::
	INCBIN "gfx/cards/gr/mewtwo_lv30.card"

MewtwoLv54CardGfx::
	INCBIN "gfx/cards/gr/mewtwo_lv54.card"

MewtwoLv67CardGfx::
	INCBIN "gfx/cards/gr/mewtwo_lv67.card"

GRsMewtwoCardGfx::
	INCBIN "gfx/cards/gr/grs_mewtwo.card"

PidgeyLv10CardGfx::
	INCBIN "gfx/cards/gr/pidgey_lv10.card"

SECTION "Card Gfx 18", ROMX

PidgeottoLv38CardGfx::
	INCBIN "gfx/cards/gr/pidgeotto_lv38.card"

RattataLv12CardGfx::
	INCBIN "gfx/cards/gr/rattata_lv12.card"

RattataLv15CardGfx::
	INCBIN "gfx/cards/gr/rattata_lv15.card"

DarkRaticateCardGfx::
	INCBIN "gfx/cards/gr/dark_raticate.card"

SpearowLv9CardGfx::
	INCBIN "gfx/cards/gr/spearow_lv9.card"

SpearowLv12CardGfx::
	INCBIN "gfx/cards/gr/spearow_lv12.card"

FearowLv24CardGfx::
	INCBIN "gfx/cards/gr/fearow_lv24.card"

DarkFearowCardGfx::
	INCBIN "gfx/cards/gr/dark_fearow.card"

ClefairyLv15CardGfx::
	INCBIN "gfx/cards/gr/clefairy_lv15.card"

DarkClefableCardGfx::
	INCBIN "gfx/cards/gr/dark_clefable.card"

WigglytuffLv40CardGfx::
	INCBIN "gfx/cards/gr/wigglytuff_lv40.card"

MeowthLv10CardGfx::
	INCBIN "gfx/cards/gr/meowth_lv10.card"

MeowthLv13CardGfx::
	INCBIN "gfx/cards/gr/meowth_lv13.card"

MeowthLv17CardGfx::
	INCBIN "gfx/cards/gr/meowth_lv17.card"

DarkPersianLv28CardGfx::
	INCBIN "gfx/cards/gr/dark_persian_lv28.card"

DarkPersianAltLv28CardGfx::
	INCBIN "gfx/cards/gr/dark_persian_alt_lv28.card"

FarfetchdAltLv20CardGfx::
	INCBIN "gfx/cards/gr/farfetchd_alt_lv20.card"

DoduoLv8CardGfx::
	INCBIN "gfx/cards/gr/doduo_lv8.card"

DodrioLv25CardGfx::
	INCBIN "gfx/cards/gr/dodrio_lv25.card"

LickitungLv20CardGfx::
	INCBIN "gfx/cards/gr/lickitung_lv20.card"

ChanseyLv40CardGfx::
	INCBIN "gfx/cards/gr/chansey_lv40.card"

KangaskhanLv36CardGfx::
	INCBIN "gfx/cards/gr/kangaskhan_lv36.card"

KangaskhanLv38CardGfx::
	INCBIN "gfx/cards/gr/kangaskhan_lv38.card"

SECTION "Card Gfx 19", ROMX

TaurosLv35CardGfx::
	INCBIN "gfx/cards/gr/tauros_lv35.card"

EeveeLv5CardGfx::
	INCBIN "gfx/cards/gr/eevee_lv5.card"

EeveeLv9CardGfx::
	INCBIN "gfx/cards/gr/eevee_lv9.card"

PorygonLv18CardGfx::
	INCBIN "gfx/cards/gr/porygon_lv18.card"

PorygonLv20CardGfx::
	INCBIN "gfx/cards/gr/porygon_lv20.card"

CoolPorygonCardGfx::
	INCBIN "gfx/cards/gr/cool_porygon.card"

SnorlaxLv35CardGfx::
	INCBIN "gfx/cards/gr/snorlax_lv35.card"

HungrySnorlaxCardGfx::
	INCBIN "gfx/cards/gr/hungry_snorlax.card"

DratiniLv12CardGfx::
	INCBIN "gfx/cards/gr/dratini_lv12.card"

DarkDragonairCardGfx::
	INCBIN "gfx/cards/gr/dark_dragonair.card"

DragoniteLv43CardGfx::
	INCBIN "gfx/cards/gr/dragonite_lv43.card"

DarkDragoniteCardGfx::
	INCBIN "gfx/cards/gr/dark_dragonite.card"

TogepiCardGfx::
	INCBIN "gfx/cards/gr/togepi.card"

LugiaCardGfx::
	INCBIN "gfx/cards/gr/lugia.card"

FossilExcavationCardGfx::
	INCBIN "gfx/cards/gr/fossil_excavation.card"

MaxReviveCardGfx::
	INCBIN "gfx/cards/gr/max_revive.card"

SuperScoopUpCardGfx::
	INCBIN "gfx/cards/gr/super_scoop_up.card"

ChallengeCardGfx::
	INCBIN "gfx/cards/gr/challenge.card"

MoonStoneCardGfx::
	INCBIN "gfx/cards/gr/moon_stone.card"

ImposterOaksRevengeCardGfx::
	INCBIN "gfx/cards/gr/imposter_oaks_revenge.card"

SleepCardGfx::
	INCBIN "gfx/cards/gr/sleep.card"

ComputerErrorCardGfx::
	INCBIN "gfx/cards/gr/computer_error.card"

DiggerCardGfx::
	INCBIN "gfx/cards/gr/digger.card"

SECTION "Card Gfx 20", ROMX

PokemonRecallCardGfx::
	INCBIN "gfx/cards/gr/pokemon_recall.card"

TheBosssWayCardGfx::
	INCBIN "gfx/cards/gr/the_bosss_way.card"

GoopGasAttackCardGfx::
	INCBIN "gfx/cards/gr/goop_gas_attack.card"

BillsTeleporterCardGfx::
	INCBIN "gfx/cards/gr/bills_teleporter.card"

BillsComputerCardGfx::
	INCBIN "gfx/cards/gr/bills_computer.card"

MasterBallCardGfx::
	INCBIN "gfx/cards/gr/master_ball.card"

NightlyGarbageRunCardGfx::
	INCBIN "gfx/cards/gr/nightly_garbage_run.card"

RocketsSneakAttackCardGfx::
	INCBIN "gfx/cards/gr/rockets_sneak_attack.card"

HereComesTeamRocketCardGfx::
	INCBIN "gfx/cards/gr/here_comes_team_rocket.card"

TheRocketsTrapCardGfx::
	INCBIN "gfx/cards/gr/the_rockets_trap.card"

MoltresGB2Lv37CardGfx::
	INCBIN "gfx/cards/gr/moltres_lv37.card"

MagnemiteGB2Lv15CardGfx::
	INCBIN "gfx/cards/gr/magnemite_lv15.card"

MeowthGB2Lv14CardGfx::
	INCBIN "gfx/cards/gr/meowth_lv14.card"
