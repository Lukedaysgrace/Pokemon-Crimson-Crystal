; These are raw text: PrintAbilityDescriptionStats reads them by itself.
AbilityDescriptions::
	table_width 2
	dw NoAbilityDescription
	dw DrizzleDescription
	dw SpeedBoostDescription
	dw BattleArmorDescription
	dw SturdyDescription
	dw DampDescription
	dw LimberDescription
	dw SandVeilDescription
	dw StaticDescription
	dw VoltAbsorbDescription
	dw WaterAbsorbDescription
	dw ObliviousDescription
	dw CloudNineDescription
	dw CompoundEyesDescription
	dw InsomniaDescription
	dw ImmunityDescription
	dw FlashFireDescription
	dw OwnTempoDescription
	dw IntimidateDescription
	dw ShadowTagDescription
	dw LevitateDescription
	dw EffectSporeDescription
	dw SynchronizeDescription
	dw ClearBodyDescription
	dw NaturalCureDescription
	dw LightningRodDescription
	dw SereneGraceDescription
	dw SwiftSwimDescription
	dw ChlorophyllDescription
	dw TraceDescription
	dw HugePowerDescription
	dw PoisonPointDescription
	dw InnerFocusDescription
	dw MagmaArmorDescription
	dw WaterVeilDescription
	dw MagnetPullDescription
	dw SoundproofDescription
	dw RainDishDescription
	dw SandStreamDescription
	dw PressureDescription
	dw ThickFatDescription
	dw FlameBodyDescription
	dw KeenEyeDescription
	dw HyperCutterDescription
	dw PickupDescription
	dw HustleDescription
	dw CuteCharmDescription
	dw ShedSkinDescription
	dw GutsDescription
	dw MarvelScaleDescription
	dw OvergrowDescription
	dw BlazeDescription
	dw TorrentDescription
	dw SwarmDescription
	dw RockHeadDescription
	dw DroughtDescription
	dw ArenaTrapDescription
	dw VitalSpiritDescription
	dw WhiteSmokeDescription
	dw ShellArmorDescription
	dw TangledFeetDescription
	dw MotorDriveDescription
	dw RivalryDescription
	dw SteadfastDescription
	dw SnowCloakDescription
	dw AngerPointDescription
	dw DrySkinDescription
	dw IronFistDescription
	dw PoisonHealDescription
	dw AdaptabilityDescription
	dw SkillLinkDescription
	dw HydrationDescription
	dw SolarPowerDescription
	dw QuickFeetDescription
	dw SniperDescription
	dw MagicGuardDescription
	dw NoGuardDescription
	dw TechnicianDescription
	dw MoldBreakerDescription
	dw SuperLuckDescription
	dw AftermathDescription
	dw TintedLensDescription
	dw FilterDescription
	dw ScrappyDescription
	dw IceBodyDescription
	dw SolidRockDescription
	dw SnowWarningDescription
	dw HoneyGatherDescription
	dw FriskDescription
	dw RecklessDescription
	dw BadDreamsDescription
	dw SheerForceDescription
	dw ContraryDescription
	dw UnnerveDescription
	dw DefiantDescription
	dw CursedBodyDescription
	dw WeakArmorDescription
	dw MultiscaleDescription
	dw OvercoatDescription
	dw PoisonTouchDescription
	dw RegeneratorDescription
	dw BigPecksDescription
	dw SandRushDescription
	dw WonderSkinDescription
	dw AnalyticDescription
	dw ImposterDescription
	dw MoxieDescription
	dw JustifiedDescription
	dw RattledDescription
	dw MagicBounceDescription
	dw SapSipperDescription
	dw PranksterDescription
	dw SandForceDescription
	dw FurCoatDescription
	dw BulletproofDescription
	dw CompetitiveDescription
	dw MegaLauncherDescription
	dw ToughClawsDescription
	dw PixilateDescription
	dw ParentalBondDescription
	dw BerserkDescription
	dw SlushRushDescription
	dw GalvanizeDescription
	dw FluffyDescription
	dw TanglingHairDescription
	dw ScreenCleanerDescription
	dw SteelySpiritDescription
	dw PerishBodyDescription
	dw NeutralizingGasDescription
	dw PastelVeilDescription
	dw WindRiderDescription
	dw SharpnessDescription
	dw ArmorTailDescription
	dw MindsEyeDescription
	dw MegaSolDescription
	dw RefrigerateDescription
	dw AerilateDescription
	dw DisguiseDescription
	dw GaleWingsDescription
	dw MercilessDescription
	dw MirrorArmorDescription
	dw StormDrainDescription
	dw StaminaDescription
	dw StrongJawDescription
	dw SupremeOverlordDescription
	dw ThermalExchangeDescription
	dw TriageDescription
	dw IronBarbsDescription
	dw PoisonPuppeteerDescription
	dw ToxicDebrisDescription
	dw QueenlyMajestyDescription
	dw GluttonyDescription
	dw RunAwayDescription
	dw InfiltratorDescription
	dw LeafGuardDescription
	dw EarlyBirdDescription
	dw UnawareDescription
	dw StenchDescription
	dw AnticipationDescription
	dw PickpocketDescription
	dw ShieldDustDescription
	dw CorrosionDescription
	dw HarvestDescription
	dw DownloadDescription
	dw SuctionCupsDescription
	dw StickyHoldDescription
	dw UnburdenDescription
	dw KlutzDescription
	dw RipenDescription
	dw CudChewDescription
	dw ForewarnDescription
	dw SupersweetSyrupDescription
	dw IllusionDescription

	dw StanceChangeDescription
	assert_table_length NUM_ABILITIES

NoAbilityDescription:
	raw_text "ABILITIES are"
	next "disabled."
	done

DrizzleDescription:
	raw_text "Summons rain when"
	next "switched in."
	done

SpeedBoostDescription:
	raw_text "Its SPEED stat is"
	next "gradually boosted."
	done

BattleArmorDescription:
ShellArmorDescription:
	raw_text "Protects from"
	next "critical hits."
	done

SturdyDescription:
	raw_text "Cannot be knocked"
	next "out with one hit."
	done

DampDescription:
	raw_text "Prevents self-"
	next "destructing moves."
	done

LimberDescription:
	raw_text "Protects from"
	next "paralysis."
	done

SandVeilDescription:
	raw_text "Boosts evasion in"
	next "a sandstorm."
	done

StaticDescription:
	raw_text "Contact may cause"
	next "paralysis."
	done

VoltAbsorbDescription:
	raw_text "Restores HP if hit"
	next "by ELECTRIC moves."
	done

WaterAbsorbDescription:
	raw_text "Restores HP if hit"
	next "by WATER moves."
	done

ObliviousDescription:
	raw_text "Prevents it from"
	next "being infatuated."
	done

CloudNineDescription:
	raw_text "Eliminates effects"
	next "of weather."
	done

CompoundEyesDescription:
	raw_text "Boosts its"
	next "accuracy."
	done

InsomniaDescription:
VitalSpiritDescription:
	raw_text "Prevents it from"
	next "falling asleep."
	done

ImmunityDescription:
PastelVeilDescription:
	raw_text "Prevents it from"
	next "getting poisoned."
	done

FlashFireDescription:
	raw_text "Absorbs FIRE. Ups"
	next "higher ATK stat."
	done

OwnTempoDescription:
	raw_text "Prevents it from"
	next "becoming confused."
	done

IntimidateDescription:
	raw_text "Lowers the foe's"
	next "ATTACK stat."
	done

ShadowTagDescription:
	raw_text "Prevents the foe"
	next "from escaping."
	done

LevitateDescription:
	raw_text "Gives immunity to"
	next "GROUND-type moves."
	done

EffectSporeDescription:
	raw_text "Contact may cause"
	next "PAR, PSN, or SLP."
	done

SynchronizeDescription:
	raw_text "Passes PSN, PAR,"
	next "or BRN to foes."
	done

ClearBodyDescription:
WhiteSmokeDescription:
	raw_text "Prevents foes from"
	next "lowering stats."
	done

NaturalCureDescription:
	raw_text "Switch-outs heal"
	next "status problems."
	done

LightningRodDescription:
	raw_text "ELECTRIC moves"
	next "boost SPCL.ATK."
	done

SereneGraceDescription:
	raw_text "Boosts the rate of"
	next "added effects."
	done

SwiftSwimDescription:
	raw_text "Boosts its SPEED"
	next "in rain."
	done

ChlorophyllDescription:
	raw_text "Boosts its SPEED"
	next "in sunshine."
	done

TraceDescription:
	raw_text "Copies the foe's"
	next "ABILITY."
	done

HugePowerDescription:
	raw_text "Boosts its ATTACK"
	next "stat."
	done

PoisonPointDescription:
	raw_text "Contact may poison"
	next "the foe."
	done

InnerFocusDescription:
	raw_text "Protects it from"
	next "flinching."
	done

MagmaArmorDescription:
	raw_text "Prevents it from"
	next "getting frostbite."
	done

WaterVeilDescription:
	raw_text "Prevents it from"
	next "getting a burn."
	done

MagnetPullDescription:
	raw_text "Prevents escape by"
	next "STEEL-type foes."
	done

SoundproofDescription:
	raw_text "Gives immunity to"
	next "sound-based moves."
	done

RainDishDescription:
	raw_text "Gradually regains"
	next "HP in rain."
	done

SandStreamDescription:
	raw_text "Summons sandstorm"
	next "when switched in."
	done

PressureDescription:
	raw_text "Raises the foe's"
	next "PP usage."
	done

ThickFatDescription:
	raw_text "Ups resistance to"
	next "FIRE and ICE."
	done

FlameBodyDescription:
	raw_text "Contact may burn"
	next "the foe."
	done

KeenEyeDescription:
	raw_text "Prevents foes from"
	next "lowering accuracy."
	done

HyperCutterDescription:
	raw_text "Prevents foes from"
	next "lowering ATTACK."
	done

PickupDescription:
	raw_text "The #MON may"
	next "pick up items."
	done

HustleDescription:
	raw_text "Boosts ATTACK, but"
	next "lowers accuracy."
	done

CuteCharmDescription:
	raw_text "Contact may cause"
	next "infatuation."
	done

ShedSkinDescription:
	raw_text "May heal its own"
	next "status problems."
	done

GutsDescription:
	raw_text "Boosts ATTACK on"
	next "status problems."
	done

MarvelScaleDescription:
	raw_text "Boosts DEFENSE on"
	next "status problems."
	done

OvergrowDescription:
	raw_text "Boosts GRASS moves"
	next "in a pinch."
	done

BlazeDescription:
	raw_text "Boosts FIRE moves"
	next "in a pinch."
	done

TorrentDescription:
	raw_text "Boosts WATER moves"
	next "in a pinch."
	done

SwarmDescription:
	raw_text "Boosts BUG moves"
	next "in a pinch."
	done

RockHeadDescription:
	raw_text "Protects it from"
	next "recoil damage."
	done

DroughtDescription:
	raw_text "Summons sunlight"
	next "when switched in."
	done

ArenaTrapDescription:
	raw_text "Prevents the foe"
	next "from fleeing."
	done

TangledFeetDescription:
	raw_text "Boosts evasion if"
	next "it is confused."
	done

MotorDriveDescription:
	raw_text "ELECTRIC moves"
	next "boost SPEED."
	done

RivalryDescription:
	raw_text "Boosts damage to"
	next "same-gender foes."
	done

SteadfastDescription:
	raw_text "Boosts SPEED when"
	next "it flinches."
	done

SnowCloakDescription:
	raw_text "Boosts evasion in"
	next "hailstorms."
	done

AngerPointDescription:
	raw_text "Maxes ATTACK after"
	next "a critical hit."
	done

DrySkinDescription:
	raw_text "Reduces HP in sun."
	next "WATER restores HP."
	done

IronFistDescription:
	raw_text "Boosts power of"
	next "punching moves."
	done

PoisonHealDescription:
	raw_text "Restores HP if"
	next "it is poisoned."
	done

AdaptabilityDescription:
	raw_text "Powers up same-"
	next "type moves."
	done

SkillLinkDescription:
	raw_text "Increases multi-"
	next "strike move hits."
	done

HydrationDescription:
	raw_text "Heals status"
	next "problems in rain."
	done

SolarPowerDescription:
	raw_text "Ups SPCL.ATK but"
	next "lowers HP in sun."
	done

QuickFeetDescription:
	raw_text "Boosts SPEED with"
	next "status problems."
	done

SniperDescription:
	raw_text "Powers up critical"
	next "hits."
	done

MagicGuardDescription:
	raw_text "Only takes damage"
	next "from attacks."
	done

NoGuardDescription:
	raw_text "Ensures attacks by"
	next "or against it hit."
	done

TechnicianDescription:
	raw_text "Powers up its"
	next "weaker moves."
	done

MoldBreakerDescription:
	raw_text "Moves disregard"
	next "the foe's ability."
	done

SuperLuckDescription:
	raw_text "Boosts the rate"
	next "of critical hits."
	done

AftermathDescription:
	raw_text "Hurts the foe if"
	next "contact KOs it."
	done

TintedLensDescription:
	raw_text "Powers up not very"
	next "effective moves."
	done

FilterDescription:
SolidRockDescription:
	raw_text "Reduces super"
	next "effective damage."
	done

ScrappyDescription:
	raw_text "Enables moves to"
	next "hit GHOST-types."
	done

IceBodyDescription:
	raw_text "Gradually regains"
	next "HP in hail."
	done

SnowWarningDescription:
	raw_text "Summons hailstorm"
	next "when switched in."
	done

HoneyGatherDescription:
	raw_text "The #MON may"
	next "find a GOLD BERRY."
	done

FriskDescription:
	raw_text "Checks the foe's"
	next "held item."
	done

RecklessDescription:
	raw_text "Powers up moves"
	next "that recoil."
	done

BadDreamsDescription:
	raw_text "Reduces a sleeping"
	next "foe's HP."
	done

SheerForceDescription:
	raw_text "Removes effects to"
	next "increase damage."
	done

ContraryDescription:
	raw_text "Inverts the effect"
	next "of stat changes."
	done

UnnerveDescription:
	raw_text "Prevents foes from"
	next "eating BERRIES."
	done

DefiantDescription:
	raw_text "Boosts ATTACK when"
	next "stats are lowered."
	done

CursedBodyDescription:
	raw_text "May disable a move"
	next "used on it."
	done

WeakArmorDescription:
	raw_text "Physical hits"
	next "trade DEF for SPD."
	done

MultiscaleDescription:
	raw_text "Reduces damage"
	next "when HP is full."
	done

OvercoatDescription:
	raw_text "Protects it from"
	next "weather damage."
	done

PoisonTouchDescription:
	raw_text "May poison the foe"
	next "on contact."
	done

RegeneratorDescription:
	raw_text "Restores HP when"
	next "withdrawn."
	done

BigPecksDescription:
	raw_text "Prevents foes from"
	next "lowering DEFENSE."
	done

SandRushDescription:
	raw_text "Boosts SPEED in"
	next "a sandstorm."
	done

WonderSkinDescription:
	raw_text "Makes status moves"
	next "miss more often."
	done

AnalyticDescription:
	raw_text "Boosts move power"
	next "when moving last."
	done

ImposterDescription:
	raw_text "Transforms itself"
	next "into the foe."
	done

MoxieDescription:
	raw_text "Boosts ATTACK when"
	next "knocking out foes."
	done

JustifiedDescription:
	raw_text "Boosts ATTACK when"
	next "hit by DARK moves."
	done

RattledDescription:
	raw_text "DARK, GHOST or BUG"
	next "moves boost SPEED."
	done

MagicBounceDescription:
	raw_text "Reflects status-"
	next "changing moves."
	done

SapSipperDescription:
	raw_text "Boosts ATTACK when"
	next "hit by GRASS."
	done

PranksterDescription:
	raw_text "Gives priority to"
	next "a status move."
	done

SandForceDescription:
	raw_text "Boosts some moves"
	next "in a sandstorm."
	done

FurCoatDescription:
	raw_text "Halves damage from"
	next "physical moves."
	done

BulletproofDescription:
	raw_text "Protects from ball"
	next "and bomb moves."
	done

CompetitiveDescription:
	raw_text "Boosts SPCL.ATK on"
	next "stat reduction."
	done

MegaLauncherDescription:
	raw_text "Powers up aura"
	next "and pulse moves."
	done

ToughClawsDescription:
	raw_text "Boosts moves that"
	next "make contact."
	done

PixilateDescription:
	raw_text "NORMAL-type moves"
	next "become FAIRY-type."
	done

ParentalBondDescription:
	raw_text "Parent and child"
	next "attack together."
	done

BerserkDescription:
	raw_text "Ups SPCL.ATK when"
	next "damaged over half."
	done

SlushRushDescription:
	raw_text "Boosts SPEED in"
	next "a hailstorm."
	done

GalvanizeDescription:
	raw_text "NORMAL-type moves"
	next "become ELECTRIC."
	done

FluffyDescription:
	raw_text "Resists contact,"
	next "but weak to FIRE."
	done

TanglingHairDescription:
	raw_text "Contact may lower"
	next "the foe's SPEED."
	done

NeutralizingGasDescription:
	raw_text "Suppresses all"
	next "other ABILITIES."
	done

WindRiderDescription:
	raw_text "Blocks wind moves"
	next "and raises ATTACK."
	done

SteelySpiritDescription:
	raw_text "Boosts STEEL-type"
	next "moves."
	done

PerishBodyDescription:
	raw_text "Contact triggers"
	next "PERISH SONG."
	done

ScreenCleanerDescription:
	raw_text "Removes screens"
	next "when switched in."
	done

SharpnessDescription:
	raw_text "Boosts power of"
	next "slicing moves."
	done

ArmorTailDescription:
	raw_text "Blocks foes'"
	next "priority moves."
	done

MindsEyeDescription:
	raw_text "Ignores evasion"
	next "& GHOST immunity."
	done

MegaSolDescription:
	raw_text "Uses moves as if"
	next "harsh sun is up."
	done

RefrigerateDescription:
	raw_text "NORMAL moves"
	next "become ICE-type."
	done

AerilateDescription:
	raw_text "NORMAL moves be-"
	next "come FLYING-type."
	done

DisguiseDescription:
	raw_text "Its disguise"
	next "blocks one hit."
	done

GaleWingsDescription:
	raw_text "FLYING moves"
	next "go first."
	done

MercilessDescription:
	raw_text "Always crits"
	next "poisoned foes."
	done

MirrorArmorDescription:
	raw_text "Bounces back"
	next "stat drops."
	done

StormDrainDescription:
	raw_text "Draws in water,"
	next "raising SPCL.ATK."
	done

StaminaDescription:
	raw_text "Boosts DEFENSE"
	next "when hit."
	done

StrongJawDescription:
	raw_text "Boosts biting"
	next "moves' power."
	done

SupremeOverlordDescription:
	raw_text "Grows stronger"
	next "for fallen pals."
	done

ThermalExchangeDescription:
	raw_text "FIRE raises ATK."
	next "Can't be burned."
	done

TriageDescription:
	raw_text "Healing moves"
	next "go first."
	done

IronBarbsDescription:
	raw_text "Hurts foes that"
	next "make contact."
	done

PoisonPuppeteerDescription:
	raw_text "Foes it poisons"
	next "become confused."
	done

ToxicDebrisDescription:
	raw_text "Lays TOXIC SPIKES"
	next "on physical hits."
	done

QueenlyMajestyDescription:
	raw_text "Blocks foes'"
	next "priority moves."
	done

GluttonyDescription:
	raw_text "Eats a held BERRY"
	next "earlier."
	done

RunAwayDescription:
	raw_text "Always flees from"
	next "wild battles."
	done

InfiltratorDescription:
	raw_text "Ignores barriers"
	next "like screens."
	done

LeafGuardDescription:
	raw_text "Blocks status in"
	next "harsh sunlight."
	done

EarlyBirdDescription:
	raw_text "Awakens from sleep"
	next "twice as fast."
	done

UnawareDescription:
	raw_text "Ignores the foe's"
	next "stat changes."
	done

StenchDescription:
	raw_text "Its stink may make"
	next "the foe flinch."
	done

AnticipationDescription:
	raw_text "Senses a foe's"
	next "dangerous moves."
	done

PickpocketDescription:
	raw_text "Steals the item of"
	next "a foe on contact."
	done

ShieldDustDescription:
	raw_text "Blocks the added"
	next "effects of moves."
	done

CorrosionDescription:
	raw_text "Can poison even"
	next "STEEL and POISON."
	done

HarvestDescription:
	raw_text "May restore a"
	next "used BERRY."
	done

DownloadDescription:
	raw_text "Adjusts power to"
	next "the foe's defense."
	done

SuctionCupsDescription:
	raw_text "Anchors down and"
	next "can't be moved."
	done

StickyHoldDescription:
	raw_text "Its held item"
	next "can't be stolen."
	done

UnburdenDescription:
	raw_text "Speeds up if its"
	next "item is lost."
	done

KlutzDescription:
	raw_text "Can't use any"
	next "held items."
	done

RipenDescription:
	raw_text "Doubles the effect"
	next "of its BERRIES."
	done

CudChewDescription:
	raw_text "Eats a used BERRY"
	next "a second time."
	done

ForewarnDescription:
	raw_text "Reveals one of the"
	next "foe's moves."
	done

SupersweetSyrupDescription:
	raw_text "Its scent lowers"
	next "the foe's evasion."
	done

IllusionDescription:
	raw_text "Disguises itself."
	next "Break: SPEED up."
	done

StanceChangeDescription:
	raw_text "Changes its stance"
	next "to fight or guard."
	done
