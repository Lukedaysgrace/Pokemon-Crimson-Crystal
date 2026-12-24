; What the attacks, Pokemon Powers, Trainers and Energy cards of the second game do.
; The same format as effect_commands.asm, for functions in other banks: see CheckMatchingCommand.

EffectCommandsGR::

BulbasaurFirstAidEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, BulbasaurFirstAid_DamageCheck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, BulbasaurFirstAid_HealEffect
	db $00

BulbasaurPoisonSeedEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PoisonSeed_PoisonEffect
	dbw EFFECTCMDTYPE_AI, PoisonSeed_AIEffect
	db $00

IvysaurLeechSeedEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, IvysaurLeechSeedEffect
	db $00

DarkIvysaurVinePullEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, VinePullEffect
	db $00

DarkIvysaurFuryStrikesEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, FuryStrikesEffect
	db $00

VenusaurAltEnergyTransEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, VenusaurAltEnergyTrans_CheckPlayArea
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, VenusaurAltEnergyTrans_TransferEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, VenusaurAltEnergyTrans_PrintProcedure
	dbw EFFECTCMDTYPE_UNK_11, VenusaurAltEnergyTrans_AIEffect
	db $00

DarkVenusaurHorridPollenEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HorridPollenEffect
	db $00

MetapodGreenShieldEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, MetapodGreenShieldEffect
	db $00

MetapodMysteriousPowerEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MysteriousPowerEffect
	db $00

WeedlePoisonHornEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PoisonHorn_PoisonEffect
	dbw EFFECTCMDTYPE_AI, PoisonHorn_AIEffect
	db $00

KakunaPoisonFluidEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, KakunaPoisonFluidEffect
	db $00

EkansPoisonStingEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, EkansPoisonSting_Poison50PercentEffect
	dbw EFFECTCMDTYPE_AI, EkansPoisonSting_AIEffect
	db $00

ArbokWrapEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ArbokWrapEffect
	db $00

ArbokDeadlyPoisonEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DeadlyPoisonEffect
	dbw EFFECTCMDTYPE_AI, AddDeadlyPoisonDamageBoost
	db $00

DarkArbokStareEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Stare_BeforeDamageEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Stare_DamageBenchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Stare_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Stare_AISelectEffect
	dbw EFFECTCMDTYPE_AI, Stare_AIEffect
	db $00

DarkArbokPoisonVaporEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PoisonVapor_PoisonEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, PoisonVapor_DamageBenchEffect
	db $00

NidoranFTailWhipEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, NidoranFTailWhipEffect
	db $00

NidoranFPoisonStingEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, NidoranFPoisonSting_Poison50PercentEffect
	dbw EFFECTCMDTYPE_AI, NidoranFPoisonSting_AIEffect
	db $00

NidorinaStrengthInNumbersEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, StrengthInNumbersEffect
	dbw EFFECTCMDTYPE_AI, StrengthInNumbersEffect
	db $00

NidorinaFurySwipesEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, NidorinaFurySwipes_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, NidorinaFurySwipes_AIEffect
	db $00

NidoranMFocusEnergyEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, NidoranMFocusEnergyEffect
	db $00

NidoranMHornRushEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HornRush_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_AI, HornRush_AIEffect
	db $00

NidorinoSwiftLungeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SwiftLunge_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, SwiftLunge_RecoilEffect
	dbw EFFECTCMDTYPE_AI, SwiftLunge_AIEffect
	db $00

ZubatSuspiciousSoundwaveEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SuspiciousSoundwaveEffect
	db $00

GolbatLv25LeechLifeEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, GolbatLv25LeechLifeEffect
	db $00

GolbatNosediveEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Nosedive_Recoil50PercentEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Nosedive_RecoilEffect
	db $00

DarkGolbatSneakAttackEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, SneakAttack_InitialEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, SneakAttack_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, SneakAttack_AISelectEffect
	dbw EFFECTCMDTYPE_PKMN_POWER_TRIGGER, SneakAttack_DealDamageEffect
	db $00

DarkGolbatFlitterEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Flitter_DamageArenaEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Flitter_DamageBenchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Flitter_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Flitter_AISelectEffect
	dbw EFFECTCMDTYPE_AI, Flitter_AIEffect
	db $00

OddishSleepPowderEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SleepPowderEffect
	db $00

OddishPoisonPowderEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, OddishPoisonPowder_PoisonEffect
	dbw EFFECTCMDTYPE_AI, OddishPoisonPowder_AIEffect
	db $00

DarkGloomPollenStenchEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, PollenStench_CheckUse
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PollenStench_ConfusionEffect
	db $00

DarkGloomPoisonPowderEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DarkGloomPoisonPowder_PoisonEffect
	dbw EFFECTCMDTYPE_AI, DarkGloomPoisonPowder_AIEffect
	db $00

DarkVileplumeHayFeverEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, HayFeverEffect
	db $00

DarkVileplumePetalWhirlwindEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PetalWhirlwindEffect_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, PetalWhirlwindEffect_AIEffect
	db $00

ParasScatterSporesEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ScatterSpores_CheckDeckAndBench
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ScatterSpores_PlaceInPlayAreaEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, ScatterSpores_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, ScatterSpores_AISelectEffect
	db $00

ParasectToxicSporeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ToxicSpore_PoisonEffect
	dbw EFFECTCMDTYPE_AI, ToxicSpore_AIEffect
	db $00

ParasectLeechLifeEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ParasectLeechLifeEffect
	db $00

VenonatDisableEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Disable_CheckAttacks
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Disable_DisableEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Disable_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Disable_AISelectEffect
	db $00

VenonatPsybeamEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, VenonatPsybeamEffect
	db $00

VenomothStirUpTwisterEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, StirUpTwister_SwitchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, StirUpTwister_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, StirUpTwister_AISelectEffect
	db $00

VenomothRainbowPowderEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, RainbowPowderEffect
	db $00

BellsproutSwayEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SwayEffect
	db $00

BellsproutStunSporeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BellsproutStunSporeEffect
	db $00

WeepinbellRegenerationEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, RegenerationEffect
	db $00

WeepinbellDissolveEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Dissolve_ArenaEnergyCheck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Dissolve_DiscardEnergyEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Dissolve_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Dissolve_AISelectEffect
	db $00

GrimerPoisonGasEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, GrimerPoisonGas_PoisonEffect
	dbw EFFECTCMDTYPE_AI, GrimerPoisonGas_AIEffect
	db $00

GrimerStickyHandsEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, StickyHands_DamageBoostAndParalysisEffect
	dbw EFFECTCMDTYPE_AI, StickyHands_AIEffect
	db $00

DarkMukStickyGooEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, StickyGooEffect
	db $00

DarkMukSludgePunchEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SludgePunch_PoisonEffect
	dbw EFFECTCMDTYPE_AI, SludgePunch_AIEffect
	db $00

KoffingLv12PoisonGasEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, KoffingLv12PoisonGas_Poison50PercentEffect
	dbw EFFECTCMDTYPE_AI, KoffingLv12PoisonGas_AIEffect
	db $00

KoffingLv14PoisonGasEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, KoffingLv14PoisonGas_Poison50PercentEffect
	dbw EFFECTCMDTYPE_AI, KoffingLv14PoisonGas_AIEffect
	db $00

KoffingConfusionGasEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, KoffingConfusionGasEffect
	db $00

WeezingPoisonMistEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, PoisonMist_CheckUse
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PoisonMist_SetAffectedByPoisonMistEffect
	db $00

WeezingGasExplosionEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, GasExplosionEffect
	db $00

DarkWeezingMassExplosionEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MassExplosion_MultiplierEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, MassExplosion_DamageBenchEffect
	dbw EFFECTCMDTYPE_AI, MassExplosion_MultiplierEffect
	db $00

DarkWeezingStunGasEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, StunGasEffect
	db $00

ScytherSlashingStrikeEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, SlashingStrike_CheckUse
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SlashingStrike_CannotUseNextTurnEffect
	db $00

PinsirSlicingThrowEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SlicingThrow_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, SlicingThrow_AIEffect
	db $00

CharmanderGatherFireEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, GatherFire_CheckUse
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, GatherFire_TransferEnergyEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, GatherFire_PlayerSelectEffect
	db $00

CharmanderGrowlEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, CharmanderGrowlEffect
	db $00

DarkCharmeleonFireballEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Fireball_CheckEnergy
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Fireball_DiscardEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Fireball_PlayerSuccess50PercentEffect
	dbw EFFECTCMDTYPE_AI, Fireball_AIEffect
	dbw EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, Fireball_AISuccess50PercentEffect
	db $00

CharizardAltEnergyBurnEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CharizardAltEnergyBurnEffect
	db $00

CharizardAltFireSpinEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CharizardAltFireSpin_CheckEnergy
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, CharizardAltFireSpin_PlayerSelectEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, CharizardAltFireSpin_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, CharizardAltFireSpin_AISelectEffect
	db $00

DarkCharizardContinuousFireballEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ContinuousFireball_CheckEnergy
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ContinuousFireball_DiscardEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, ContinuousFireball_PlayerMultiplierEffect
	dbw EFFECTCMDTYPE_AI, ContinuousFireball_AIEffect
	dbw EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, ContinuousFireball_AIMultiplierEffect
	db $00

VulpixFoxFireEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FoxFire_SwitchAndDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, FoxFire_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, FoxFire_AISelectEffect
	db $00

DarkNinetalesPerplexEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PerplexEffect
	db $00

DarkNinetalesNineTailsEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, NineTails_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, NineTails_AIEffect
	db $00

GrowlitheLungeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, GrowlitheLunge_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_AI, GrowlitheLunge_AIEffect
	db $00

GrowlitheLv12EmberEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, GrowlitheLv12Ember_CheckEnergy
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, GrowlitheLv12Ember_PlayerSelectEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, GrowlitheLv12Ember_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, GrowlitheLv12Ember_AISelectEffect
	db $00

GrowlitheErrandRunningEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ErrandRunning_DeckCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ErrandRunning_SetAnimationEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ErrandRunning_AddToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, ErrandRunning_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, ErrandRunning_AISelectEffect
	db $00

GrowlitheLv16EmberEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, GrowlitheLv16Ember_CheckEnergy
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, GrowlitheLv16Ember_PlayerSelectEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, GrowlitheLv16Ember_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, GrowlitheLv16Ember_AISelectEffect
	db $00

ArcanineLv35TakeDownEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ArcanineLv35TakeDownEffect
	db $00

PonytaFireworksEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Fireworks_InitialEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Fireworks_DiscardEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Fireworks_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Fireworks_AISelectEffect
	dbw EFFECTCMDTYPE_AI, Fireworks_AIEffect
	db $00

PonytaEmberEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, PonytaEmber_CheckEnergy
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, PonytaEmber_PlayerSelectEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, PonytaEmber_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, PonytaEmber_AISelectEffect
	db $00

RapidashFlameInfernoEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FlameInferno_DiscardAndDamageBoostEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, FlameInferno_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI, FlameInferno_AIEffect
	dbw EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, FlameInferno_AISelectEffect
	db $00

RapidashKickAwayEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, KickAway_SwitchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, KickAway_CheckBench
	dbw EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, KickAway_CheckBench
	db $00

RapidashFlamePillarEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, FlamePillar_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, FlamePillar_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, FlamePillar_AISelectEffect
	db $00

MagmarLv18SmogEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MagmarLv18Smog_Poison50PercentEffect
	dbw EFFECTCMDTYPE_AI, MagmarLv18Smog_AIEffect
	db $00

MagmarBurningFireEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BurningFire_DiscardAndMultiplierEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, BurningFire_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, BurningFire_AISelectEffect
	dbw EFFECTCMDTYPE_AI, BurningFire_AIEffect
	db $00

DarkFlareonRageEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DarkFlareonRage_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, DarkFlareonRage_AIEffect
	db $00

DarkFlareonPlayingWithFireEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, PlayingWithFire_InitialEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PlayingWithFire_DiscardAndDamageBonusEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, PlayingWithFire_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI, PlayingWithFire_AIEffect
	dbw EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, PlayingWithFire_AISelectEffect
	db $00

SquirtleWaterPowerEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SquirtleWaterPowerEffect
	db $00

WartortleBubbleEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, WartortleBubbleEffect
	db $00

DarkWartortleDoubleslapEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DarkWartortleDoubleslap_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, DarkWartortleDoubleslap_AIEffect
	db $00

DarkWartortleMirrorShellEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DarkWartortleMirrorShellEffect
	db $00

BlastoiseAltRainDanceEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, BlastoiseAltRainDanceEffect
	db $00

BlastoiseAltHydroPumpEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BlastoiseAltHydroPumpEffect
	dbw EFFECTCMDTYPE_AI, BlastoiseAltHydroPumpEffect
	db $00

DarkBlastoiseHydrocannonEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HydrocannonEffect
	dbw EFFECTCMDTYPE_AI, HydrocannonEffect
	db $00

DarkBlastoiseRocketTackleEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, RocketTackle_NoDamageCheckEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, RocketTackle_NoDamageEffect
	db $00

PsyduckDizzinessEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Dizziness_CheckDeck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Dizziness_DrawCardEffect
	db $00

PsyduckWaterGunEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PsyduckWaterGunEffect
	dbw EFFECTCMDTYPE_AI, PsyduckWaterGunEffect
	db $00

GolduckPsychicEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, GolduckPsychicEffect
	dbw EFFECTCMDTYPE_AI, GolduckPsychicEffect
	db $00

DarkGolduckThirdEyeEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ThirdEye_DeckAndEnergyCheck
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, ThirdEye_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ThirdEye_DrawCardsEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, ThirdEye_DiscardEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, ThirdEye_AISelectEffect
	db $00

PoliwagBubbleEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PoliwagBubbleEffect
	db $00

PoliwhirlTwiddleEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TwiddleEffect
	db $00

PoliwagBodySlamEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PoliwagBodySlamEffect
	db $00

PoliwrathHydroPumpEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PoliwrathHydroPumpEffect
	dbw EFFECTCMDTYPE_AI, PoliwrathHydroPumpEffect
	db $00

SeelGrowlEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SeelGrowlEffect
	db $00

SeelIceBeamEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SeelIceBeamEffect
	db $00

DewgongRestEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Rest_SleepEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Rest_HealEffect
	db $00

DewgongAuroraWaveEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, AuroraWaveEffect
	db $00

ShellderWaterSpoutEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, WaterSpoutEffect
	dbw EFFECTCMDTYPE_AI, WaterSpoutEffect
	db $00

KrabbyBubbleEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, KrabbyBubbleEffect
	db $00

KinglerSaltWaterEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, SaltWater_DeckCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SaltWater_ClearAnimationIfFailed
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, SaltWater_AttachToArenaEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, SaltWater_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, SaltWater_AIEffect
	db $00

KinglerDoubleEdgedPincersEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DoubleEdgedPincersEffect
	db $00

HorseaHideEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HideEffect
	db $00

HorseaWaterGunEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HorseaWaterGunEffect
	dbw EFFECTCMDTYPE_AI, HorseaWaterGunEffect
	db $00

SeadraWaterBombEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, WaterBomb_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, WaterBomb_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, WaterBomb_AISelectEffect
	db $00

StaryuStrangeBeamEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, StrangeBeamEffect
	db $00

DarkStarmieRebirthEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, Rebirth_UseCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Rebirth_DiscardAndAddStaryuEffect
	db $00

DarkStarmieSpinningShowerEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SpinningShower_Success50PercentEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, SpinningShower_AttackRandomPlayAreaCardsEffect
	db $00

MagikarpRapidEvolutionEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, RapidEvolution_CheckEvolutionAndDeck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, RapidEvolution_EvolveEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, RapidEvolution_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, RapidEvolution_AISelectEffect
	db $00

MagikarpTrickleEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Trickle_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, Trickle_AIEffect
	db $00

MagikarpDragonRageEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DragonRage_NoDamage75PercentEffect
	dbw EFFECTCMDTYPE_AI, DragonRage_AIEffect
	db $00

FinalBeamEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, FinalBeamEffect
	db $00

DarkGyaradosIceBeamEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DarkGyaradosIceBeamEffect
	db $00

LaprasSingEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, LaprasSingEffect
	db $00

DarkVaporeonWhirlpoolEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, DarkVaporeonWhirlpool_DiscardEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, DarkVaporeonWhirlpool_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, DarkVaporeonWhirlpool_AISelectEffect
	db $00

OmanytePrehistoricDreamEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, PrehistoricDream_CheckUse
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PrehistoricDream_IncrementBoostEffect
	db $00

OmanyteFossilGuidanceEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, FossilGuidance_CheckUse
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FossilGuidance_AddToHand50PercentEffect
	db $00

OmastarTentacleGripEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, TentacleGrip_DeckAndEnergyCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TentacleGrip_FlipCoinsEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, TentacleGrip_DrawEffect
	db $00

OmastarCorrosiveAcidEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CorrosiveAcid_CheckCanUse
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, CorrosiveAcid_ParalysisOrCannotUseNextTurnEffect
	db $00

ArticunoAuroraVeilEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, AuroraVeilEffect
	db $00

ArticunoIceBeamEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ArticunoIceBeamEffect
	db $00

MarillWaterGunEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MarillWaterGunEffect
	dbw EFFECTCMDTYPE_AI, MarillWaterGunEffect
	db $00

PikachuLv5ThundershockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PikachuLv5ThundershockEffect
	db $00

PikachuAgilityEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PikachuAgilityEffect
	db $00

PikachuRechargeEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Recharge_DeckCheck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Recharge_AttachFromDeckEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Recharge_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Recharge_AISelectEffect
	db $00

PikachuThunderboltEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PikachuThunderboltEffect
	db $00

FlyingPikachuAltThundershockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FlyingPikachuAltThundershockEffect
	db $00

FlyingPikachuAltFlyEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FlyingPikachuAltFly_Success50PercentEffect
	dbw EFFECTCMDTYPE_AI, FlyingPikachuAltFly_AIEffect
	db $00

RaichuShortCircuitEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ShortCircuit_WaterEnergyCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ShortCircuit_DamageArenaEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ShortCircuit_DamageBenchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, ShortCircuit_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, ShortCircuit_AISelectEffect
	db $00

RaichuSparkingKickEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SparkingKickEffect
	db $00

RaichuQuickAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, RaichuQuickAttack_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, RaichuQuickAttack_AIEffect
	db $00

RaichuThunderboltEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, RaichuThunderboltEffect
	db $00

DarkRaichuSurpriseThunderEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, SurpriseThunderEffect
	db $00

MagnemiteMagnetismEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MagnetismEffect
	dbw EFFECTCMDTYPE_AI, MagnetismEffect
	db $00

MagnetonMicrowaveEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Microwave_InitialEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Microwave_ArenaDamageEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Microwave_BenchDamageAndDiscardEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Microwave_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Microwave_AISelectEffect
	dbw EFFECTCMDTYPE_AI, Microwave_AIEffect
	db $00

DarkMagnetonSonicboomEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DarkMagnetonSonicboomEffect
	dbw EFFECTCMDTYPE_AI, DarkMagnetonSonicboomEffect
	db $00

DarkMagnetonMagneticLinesEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, MagneticLines_TransferEnergyEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, MagneticLines_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, MagneticLines_AISelectEffect
	db $00

VoltorbThundershockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, VoltorbThundershockEffect
	db $00

VoltorbGroupSparkEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, GroupSparkEffect
	dbw EFFECTCMDTYPE_AI, GroupSparkEffect
	db $00

DarkElectrodeEnergyBombEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergyBomb_CheckEnergy
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, EnergyBomb_PlayerSelectEffect
	dbw EFFECTCMDTYPE_UNK_11, TransferEnergyToPlayAreaPkmn
	db $00

ElectabuzzLv30ThundershockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ElectabuzzLv30ThundershockEffect
	db $00

DarkJolteonLightningFlashEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, LightningFlashEffect
	db $00

DarkJolteonThunderAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ThunderAttack_Paralysis50PercentEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ThunderAttack_RecoilEffect
	db $00

ZapdosRagingThunderEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, RagingThunder_InitialEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, RagingThunder_DamageOwnPlayAreaEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, RagingThunder_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, RagingThunder_AISelectEffect
	db $00

ZapdosThunderCrashEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ThunderCrash_DamageBoostOrRecoilEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ThunderCrash_RecoilEffect
	dbw EFFECTCMDTYPE_AI, ThunderCrash_AIEffect
	db $00

SandshrewPoisonStingEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SandshrewPoisonSting_Poison50PercentEffect
	dbw EFFECTCMDTYPE_AI, SandshrewPoisonSting_AIEffect
	db $00

SandshrewSwiftEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SandshrewSwift_BeforeDamage
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, SandshrewSwift_AfterDamage
	dbw EFFECTCMDTYPE_AI, SetSandshrewSwiftDamage
	db $00

SandslashSandVeilEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SandVeilEffect
	db $00

SandslashRollingNeedleEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, RollingNeedle_MultiplierEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, RollingNeedle_RecoilEffect
	dbw EFFECTCMDTYPE_AI, RollingNeedle_AIEffect
	db $00

DiglettDigUnderEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DigUnder_ArenaDamageEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, DigUnder_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, DigUnder_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, DigUnder_AISelectEffect
	dbw EFFECTCMDTYPE_AI, DigUnder_AIEffect
	db $00

DiglettTripOverEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TripOver_DamageBoost50PercentEffect
	dbw EFFECTCMDTYPE_AI, TripOver_AIEffect
	db $00

DugtrioGoUndergroundEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, GoUndergroundEffect
	db $00

DugtrioEarthWaveEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, EarthWave_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, EarthWave_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, EarthWave_AISelectEffect
	db $00

DarkDugtrioSinkholeEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, SinkholeEffect
	db $00

DarkDugtrioKnockDownEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, KnockDown_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, KnockDown_AIEffect
	db $00

MankeyAltPeekEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, MankeyAltPeek_OncePerTurnCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MankeyAltPeek_SelectEffect
	db $00

MankeyMischiefEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Mischief_CheckDeck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Mischief_ShuffleDeckEffect
	db $00

MankeyQuickAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MankeyQuickAttack_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, MankeyQuickAttack_AIEffect
	db $00

DarkPrimeapeFrenzyEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, FrenzyEffect
	db $00

DarkPrimeapeFrenziedAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FrenziedAttackEffect
	dbw EFFECTCMDTYPE_AI, CalculateFrenziedAttackDamage
	db $00

MachopFocusedOneShotEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FocusedOneShotEffect
	db $00

MachopCorkscrewPunchEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CorkscrewPunchEffect
	db $00

MachokeWickedJabEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, WickedJabEffect
	db $00

MachokeFocusBlastEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, FocusBlast_InitialEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FocusBlast_ClearAnimationEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, FocusBlast_DealDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, FocusBlast_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, FocusBlast_AISelectEffect
	dbw EFFECTCMDTYPE_AI, FocusBlast_AIEffect
	db $00

MachokeSteadyPunchEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SteadyPunch_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, SteadyPunch_AIEffect
	db $00

DarkMachokeDragOffEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, DragOff_CheckBench
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DragOff_SwitchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, DragOff_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, DragOff_AISelectEffect
	db $00

DarkMachokeKnockBackEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, KnockBack_SwitchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, KnockBack_CheckBench
	dbw EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, KnockBack_CheckBench
	db $00

MachampSeethingAngerEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SeethingAnger_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, SeethingAnger_AIEffect
	db $00

MachampFlingEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, MachampFling_SwitchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, MachampFling_CheckBench
	dbw EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, MachampFling_CheckBench
	db $00

DarkMachampFlingEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, DarkMachampFling_CheckBench
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, DarkMachampFling_ShuffleToDeckEffect
	db $00

GeodudeHardenEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, GeodudeHardenEffect
	db $00

GravelerBoulderSmashEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, BoulderSmash_InitialEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, BoulderSmash_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, BoulderSmash_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, BoulderSmash_AISelectEffect
	db $00

GravelerStoneBarrageEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, GravelerStoneBarrage_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, GravelerStoneBarrage_AIEffect
	db $00

GravelerEarthquakeEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, GravelerEarthquakeEffect
	db $00

GolemRockBlastEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, RockBlast_EnergiesCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, RockBlast_DiscardEnergiesAndDamageArenaEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, RockBlast_DamageBenchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, RockBlast_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, RockBlast_AISelectEffect
	dbw EFFECTCMDTYPE_AI, RockBlast_AIEffect
	db $00

OnixBindEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, OnixBindEffect
	db $00

OnixRockSealEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, RockSealEffect
	db $00

CuboneBoneTossEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, BoneToss_InitialEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BoneToss_ArenaDamageEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, BoneToss_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, BoneToss_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, BoneToss_AISelectEffect
	dbw EFFECTCMDTYPE_AI, BoneToss_AIEffect
	db $00

DarkMarowakBoneHeadbuttEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, BoneHeadbuttEffect
	db $00

HitmonleeDoubleKickEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HitmonleeDoubleKick_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, HitmonleeDoubleKick_AIEffect
	db $00

HitmonleeRollingKickEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, RollingKickEffect
	db $00

HitmonchanMatchPunchEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, MatchPunch_InitialEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, MatchPunch_DamageBenchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, MatchPunch_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, MatchPunch_AISelectEffect
	db $00

RhydonMountainBreakEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, MountainBreak_DeckCheck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, MountainBreak_DiscardAndAddToHandEffect
	db $00

RhydonOneTwoStrikeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, OneTwoStrike_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, OneTwoStrike_AIEffect
	db $00

KabutoFossilizeEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, Fossilize_CheckUse
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Fossilize_DevolveEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Fossilize_PlayerSelectEffect
	db $00

KabutoSharpClawsEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SharpClaws_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, SharpClaws_AIEffect
	db $00

AerodactylSupersonicEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, AerodactylSupersonicEffect
	db $00

AerodactylTailspinAttackEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, TailspinAttackEffect
	db $00

AbraPsychicEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, AbraPsychic_ArenaDamageEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, AbraPsychic_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, AbraPsychic_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, AbraPsychic_AISelectEffect
	dbw EFFECTCMDTYPE_AI, AbraPsychic_AIEffect
	db $00

AbraVanishEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, AbraVanish_CheckBench
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, AbraVanish_ReturnToDeckEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, AbraVanish_PlayerSelectEffect
	db $00

AbraLv14PsyshockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, AbraLv14PsyshockEffect
	db $00

KadabraPsychoPanicEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, KadabraPsychoPanicEffect
	dbw EFFECTCMDTYPE_AI, KadabraPsychoPanicEffect
	db $00

KadabraBlinkEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BlinkEffect
	db $00

DarkKadabraMatterExchangeEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, MatterExchange_CheckUseDeckAndHandCards
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MatterExchange_DiscardAndDrawEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, MatterExchange_PlayerSelectEffect
	db $00

DarkKadabraMindShockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DarkKadabraMindShockEffect
	dbw EFFECTCMDTYPE_AI, DarkKadabraMindShockEffect
	db $00

AlakazamPsychoPanicEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, AlakazamPsychoPanicEffect
	dbw EFFECTCMDTYPE_AI, AlakazamPsychoPanicEffect
	db $00

AlakazamTransDamageEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, TransDamage_DamageCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TransDamage_AnimateAndSetDamageEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, TransDamage_MoveCountersEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, TransDamage_DiscardAllEnergiesEffect
	dbw EFFECTCMDTYPE_AI, TransDamage_AIEffect
	db $00

DarkAlakazamTeleportBlastEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TeleportBlast_BeforeDamageEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, TeleportBlast_SwitchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, TeleportBlast_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, TeleportBlast_AISelectEffect
	db $00

DarkAlakazamMindShockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DarkAlakazamMindShockEffect
	dbw EFFECTCMDTYPE_AI, DarkAlakazamMindShockEffect
	db $00

SlowpokeAfternoonNapEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, AfternoonNap_CheckDeck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, AfternoonNap_AttachEnergyEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, AfternoonNap_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, AfternoonNap_AISelectEffect
	db $00

SlowbroBigYawnEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, BigYawn_SleepCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BigYawn_SleepEffect
	db $00

SlowbroBigSnoreEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, BigSnoreEffect
	db $00

DarkSlowbroReelInEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ReelIn_InitialEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, ReelIn_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, ReelIn_AISelectEffect
	dbw EFFECTCMDTYPE_PKMN_POWER_TRIGGER, ReelIn_AddToHandEffect
	db $00

DarkSlowbroFickleAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FickleAttack_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_AI, FickleAttack_AIEffect
	db $00

GastlySpookifyEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SpookifyEffect
	db $00

GastlyFadeToBlackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FadeToBlackEffect
	db $00

HaunterEerieLightEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, EerieLightEffect
	db $00

HaunterGrudgeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, GrudgeEffect
	dbw EFFECTCMDTYPE_AI, GrudgeEffect
	db $00

HaunterPoltergeistEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Poltergeist_10DamagePerTrainerEffect
	dbw EFFECTCMDTYPE_AI, Poltergeist_AIEffect
	db $00

HaunterBadDreamsEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BadDreamsEffect
	db $00

DarkHaunterBotherEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Bother_Success50PercentEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Bother_ReturnTrainerCardToDeckEffect
	db $00

GengarPowerOfDarknessEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, PowerOfDarkness_InitialEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, PowerOfDarkness_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, PowerOfDarkness_AISelectEffect
	dbw EFFECTCMDTYPE_PKMN_POWER_TRIGGER, PowerOfDarkness_ReturnToHandEffect
	db $00

GengarPsyHorrorEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PsyHorrorEffect
	db $00

DarkGengarPlayTricksEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, PlayTricks_CheckBenchAndDamage
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PlayTricks_ShuffleDamageEffect
	db $00

DarkGengarPushAsideEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PushAside_Success50PercentEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, PushAside_ReturnToDeckEffect
	db $00

DrowzeeLongDistanceHypnosisEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, LongDistanceHypnosis_CheckUse
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, LongDistanceHypnosis_SleepEffect
	db $00

DrowzeeNightmareEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DrowzeeNightmareEffect
	db $00

HypnoPuppetMasterEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, PuppetMasterEffect
	db $00

HypnoMindShockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HypnoMindShockEffect
	db $00

DarkHypnoBenchManipulationEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, BenchManipulation_CheckBench
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BenchManipulation_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, BenchManipulation_AIEffect
	db $00

MrMimeDampeningShieldEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, DampeningShieldEffect
	db $00

MrMimeJugglingEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Juggling_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, Juggling_AIEffect
	db $00

JynxIcePunchEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, IcePunchEffect
	db $00

JynxColdBreathEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ColdBreathEffect
	db $00

JynxDoubleSlapEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, JynxDoubleSlap_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, JynxDoubleSlap_AIEffect
	db $00

MewtwoEnergyControlEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, EnergyControl_EnergyCheck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, EnergyControl_SwitchEnergyEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, EnergyControl_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, EnergyControl_AISelectEffect
	db $00

MewtwoTelekinesisEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Telekinesis_ArenaDamageEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Telekinesis_BenchDamageEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Telekinesis_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Telekinesis_AISelectEffect
	dbw EFFECTCMDTYPE_AI, Telekinesis_UnaffectedByWREffect
	db $00

MewtwoPsycrushEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PsycrushEffect
	dbw EFFECTCMDTYPE_AI, PsycrushEffect
	db $00

MewtwoCompleteRecoveryEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CompleteRecovery_HPAndStatusCheck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, CompleteRecovery_ClearStatusAndHealDamageEffect
	db $00

MewtwoPsychoBlastEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, PsychoBlast_InitialEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, PsychoBlast_DiscardEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, PsychoBlast_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, PsychoBlast_AISelectEffect
	db $00

GRsMewtwoDarkWaveEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, DarkWaveEffect
	db $00

GRsMewtwoDarkAmplificationEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DarkAmplification_20Damage50PercentPerDarkPokemonEffect
	dbw EFFECTCMDTYPE_AI, DarkAmplification_AIEffect
	db $00

PidgeyQuickAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PidgeyQuickAttack_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, PidgeyQuickAttack_AIEffect
	db $00

PidgeottoTwisterEffectCommands:
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, TwisterEffect
	db $00

PidgeottoFlyEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PidgeottoFly_Success50PercentEffect
	dbw EFFECTCMDTYPE_AI, PidgeottoFly_AIEffect
	db $00

RattataTrickeryEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, Trickery_CheckUseAndDeck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Trickery_SwitchPrizeEffect
	db $00

RattataQuickAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, RattataQuickAttack_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, RattataQuickAttack_AIEffect
	db $00

RattataTailWhipEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, RattataTailWhipEffect
	db $00

DarkRaticateHyperFangEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HyperFang_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_AI, HyperFang_AIEffect
	db $00

SpearowFuryAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SpearowFuryAttack_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, SpearowFuryAttack_AIEffect
	db $00

FearowQuickAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FearowQuickAttack_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, FearowQuickAttack_AIEffect
	db $00

FearowDrillDescentEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DrillDescent_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_AI, DrillDescent_AIEffect
	db $00

DarkFearowFlyHighEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FlyHighEffect
	db $00

DarkFearowDrillDiveEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, DrillDive_CheckUse
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, DrillDive_CannotUseNextTurnEffect
	db $00

ClefairyFollowMeEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, FollowMe_AssertPokemonInBench
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, FollowMe_SwitchDefendingPokemon
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, FollowMe_SelectSwitchPokemon
	dbw EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, FollowMe_GetBenchPokemonWithLowestHP
	db $00

ClefairyShiningFingersEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ShiningFingersEffect
	db $00

DarkClefableDarknessVeilEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, DarknessVeilEffect
	db $00

DarkClefableDarkSongEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DarkSong_Sleep50PercentEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, DarkSong_BenchDamageEffect
	db $00

WigglytuffHelpingHandEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, HelpingHandEffect_CheckUse
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HelpingHandEffect_HealStatusEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, HelpingHandEffect_PlayerSelectEffect
	db $00

WigglytuffExpandEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, WigglytuffExpandEffect
	db $00

MeowthCoinHurlEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, CoinHurl_InitialEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, CoinHurl_DamageArenaEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, CoinHurl_DamageBenchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, CoinHurl_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI, CoinHurl_AIEffect
	dbw EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, CoinHurl_AISelectEffect
	db $00

MeowthFurySwipesEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MeowthFurySwipes_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, MeowthFurySwipes_AIEffect
	db $00

DarkPersianFascinateEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, DarkPersianFascinate_InitialEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DarkPersianFascinate_LoadAnimation
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, DarkPersianFascinate_SwitchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, DarkPersianFascinate_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, DarkPersianFascinate_AISelectEffect
	db $00

DarkPersianPoisonClawsEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PersianPoisonClaws_Poison50PercentEffect
	dbw EFFECTCMDTYPE_AI, PersianPoisonClaws_AIEffect
	db $00

DarkPersianAltFascinateEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, DarkPersianAltFascinate_InitialEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DarkPersianAltFascinate_LoadAnimation
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, DarkPersianAltFascinate_SwitchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, DarkPersianAltFascinate_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, DarkPersianAltFascinate_AISelectEffect
	db $00

PersianAltPoisonClawsEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PersianAltPoisonClaws_Poison50PercentEffect
	dbw EFFECTCMDTYPE_AI, PersianAltPoisonClaws_AIEffect
	db $00

FarfetchdAltLeekSlapEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, FarfetchdAltLeekSlap_OncePerDuelCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FarfetchdAltLeekSlap_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_DISCARD_ENERGY, FarfetchdAltLeekSlap_SetUsedThisDuelFlag
	; bug, missing AI effect command
	db $00

DoduoGrowlEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DoduoGrowlEffect
	db $00

DodrioTriAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TriAttack_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, TriAttack_AIEffect
	db $00

LickitungLickEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, LickitungLickEffect
	db $00

LickitungStompEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, LickitungStomp_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, LickitungStomp_AIEffect
	db $00

ChanseySingEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ChanseySingEffect
	db $00

ChanseyDoubleSlapEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ChanseyDoubleSlap_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, ChanseyDoubleSlap_AIEffect
	db $00

KangaskhanTailDropEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TailDrop_NoDamage25PercentEffect
	dbw EFFECTCMDTYPE_AI, TailDrop_AIEffect
	db $00

KangaskhanDizzyPunchEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DizzyPunch_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, DizzyPunch_AIEffect
	db $00

TaurosKickingAndStampingEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, KickingAndStamping_InitialEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, KickingAndStamping_DamageBoostEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, KickingAndStamping_SwitchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, KickingAndStamping_Switch50PercentEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, KickingAndStamping_Switch50PercentEffect
	dbw EFFECTCMDTYPE_AI, KickingAndStamping_AIEffect
	db $00

EeveeLungeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, EeveeLunge_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_AI, EeveeLunge_AIEffect
	db $00

EeveeSandAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, EeveeSandAttackEffect
	db $00

Porygon3DAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Porygon3DAttack_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, Porygon3DAttack_AIEffect
	db $00

PorygonLv18Conversion2EffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, PorygonLv18Conversion2_ResistanceCheck
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, PorygonLv18Conversion2_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, PorygonLv18Conversion2_ChangeResistanceEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, PorygonLv18Conversion2_AISelectEffect
	db $00

PorygonLv20Conversion1EffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, PorygonLv20Conversion1_WeaknessCheck
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, PorygonLv20Conversion1_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, PorygonLv20Conversion1_ChangeWeaknessEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, PorygonLv20Conversion1_AISelectEffect
	db $00

PorygonPsybeamEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PorygonPsybeamEffect
	db $00

CoolPorygonTextureMagicEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, TextureMagic_ResistanceCheck
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, TextureMagic_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, TextureMagic_ChangeWeaknessAndResistanceEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, TextureMagic_AISelectEffect
	db $00

CoolPorygon3DAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, CoolPorygon3DAttack_MultiplierEffect
	dbw EFFECTCMDTYPE_AI, CoolPorygon3DAttack_AIEffect
	db $00

SnorlaxGuardEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, GuardEffect
	db $00

SnorlaxRollOverEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, RollOverEffect
	db $00

HungrySnorlaxEatEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, Eat_CountersCheck
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Eat_AddFoodCounterEffect
	db $00

HungrySnorlaxRolloutEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, Rollout_PlayerSelectEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Rollout_RemoveCountersAndDamageBoostEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Rollout_AISelectEffect
	dbw EFFECTCMDTYPE_AI, Rollout_AIEffect
	db $00

DratiniWrapEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DratiniWrapEffect
	db $00

DarkDragonairEvolutionaryLightEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, EvolutionaryLight_CheckUseAndDeck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, EvolutionaryLight_AddToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, EvolutionaryLight_PlayerSelectEffect
	db $00

DarkDragonairTailStrikeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TailStrike_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, TailStrike_AIEffect
	db $00

DragoniteSpecialDeliveryEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, SpecialDelivery_UseAndDeckCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SpecialDelivery_DrawAndPlaceInDeckEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, SpecialDelivery_PlayerSelectEffect
	db $00

DragoniteSupersonicFlightEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SupersonicFlight_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_AI, SupersonicFlight_AIEffect
	db $00

DarkDragoniteSummonMinionsEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, SummonMinions_InitialEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, SummonMinions_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, SummonMinions_AISelectEffect
	dbw EFFECTCMDTYPE_PKMN_POWER_TRIGGER, SummonMinions_AddToHandEffect
	db $00

DarkDragoniteGiantTailEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, GiantTail_NoDamage50PercentEffect
	dbw EFFECTCMDTYPE_AI, GiantTail_AIEffect
	db $00

TogepiSnivelEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TogepiSnivelEffect
	db $00

TogepiMiniMetronomeEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, MiniMetronome_CheckAttacks
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, MiniMetronome_UseAttackEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, MiniMetronome_AISelectEffect
	db $00

LugiaAeroblastEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Aeroblast_DamageBoostEffect
	dbw EFFECTCMDTYPE_AI, Aeroblast_AIEffect
	db $00

PotionEnergyEffectCommands:
	dbw EFFECTCMDTYPE_PKMN_POWER_TRIGGER, PotionEnergyEffect
	db $00

FullHealEnergyEffectCommands:
	dbw EFFECTCMDTYPE_PKMN_POWER_TRIGGER, FullHealEnergyEffect
	db $00

RainbowEnergyEffectCommands:
	dbw EFFECTCMDTYPE_PKMN_POWER_TRIGGER, RainbowEnergyEffect
	db $00

RecycleEnergyEffectCommands:
	db $00

FossilExcavationEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, FossilExcavation_DeckAndDiscardPileCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, FossilExcavation_AddToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, FossilExcavation_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, FossilExcavation_AISelectEffect
	db $00

MaxReviveEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, MaxRevive_DiscardPileAndHandCheck
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, MaxRevive_PlayerSelectEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MaxRevive_DiscardAndPlaceInBenchEffect
	db $00

SuperScoopUpEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, SuperScoopUp_BenchCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SuperScoopUp_ReturnToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, SuperScoopUp_PlayerSelection
	db $00

ChallengeEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Challenge_DrawOrPlaceInPlayAreaEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Challenge_PlayerAndOpponentSelectEffect
	db $00

MoonStoneEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, MoonStone_DeckCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MoonStone_AddToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, MoonStone_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, MoonStone_AISelectEffect
	db $00

ImposterOaksRevengeEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ImposterOaksRevenge_CheckHand
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, ImposterOaksRevenge_PlayerSelectEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ImposterOaksRevenge_ReturnHandAndDrawEffect
	db $00

SleepEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, SleepCardEffect
	db $00

ComputerErrorEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ComputerError_DecksCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ComputerError_DrawEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, ComputerError_PlayerAndOppSelection
	db $00

DiggerEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DiggerEffect
	db $00

PokemonRecallEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, PokemonRecall_DiscardPileCheck
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, PokemonRecall_PlayerSelectEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, PokemonRecall_AddToHandEffect
	db $00

TheBosssWayEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, TheBosssWay_CheckDeck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TheBosssWay_AddToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, TheBosssWay_PlayerSelectEffect
	db $00

GoopGasAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, GoopGasAttackEffect
	db $00

BillsTeleporterEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BillsTeleporterEffect
	db $00

BillsComputerEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, BillsComputerEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, BillsComputerEffect
	db $00

MasterBallEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, MasterBall_DeckCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MasterBall_AddToHandEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, MasterBall_PlayerSelectEffect
	db $00

NightlyGarbageRunEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, NightlyGarbageRun_CheckDiscardPile
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, NightlyGarbageRun_ReturnToDeckEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, NightlyGarbageRun_PlayerSelectEffect
	db $00

RocketsSneakAttackEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, RocketsSneakAttack_ReturnToDeckEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, RocketsSneakAttack_PlayerSelectEffect
	db $00

HereComesTeamRocketEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, HereComesTeamRocketEffect
	db $00

TheRocketsTrapEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, TheRocketsTrap_CheckHand
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, TheRocketsTrap_ReturnToDeck50PercentEffect
	db $00

ClefairyDollMindShockEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ClefairyDollMindShockEffect
	db  $00

MagnemiteMagnetMoveEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, MagnetMove_CheckUse
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, MagnetMove_AddToPlayAreaEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, MagnetMove_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, MagnetMove_AISelectEffect
	db $00

MagnemiteSuperconductivityEffectCommands:
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, Superconductivity_DamageArenaEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, Superconductivity_DamageBenchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, Superconductivity_PlayerSelectEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, Superconductivity_AISelectEffect
	dbw EFFECTCMDTYPE_AI, Superconductivity_AIEffect
	db $00

MoltresDryUpEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, DryUp_CheckPlayAreaWaterEnergies
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_2, DryUp_PlayerSelectPlayAreaPkmnEffect
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, DryUp_DiscardFromArenaEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, DryUp_DiscardFromBenchEffect
	dbw EFFECTCMDTYPE_REQUIRE_SELECTION, DryUp_PlayerSelectEnergyEffect
	dbw EFFECTCMDTYPE_AI_SELECTION, DryUp_AISelectPlayAreaPkmnEffect
	dbw EFFECTCMDTYPE_AI_SWITCH_DEFENDING_PKMN, DryUp_AISelectEnergyEffect
	db $00

MeowthClearProfitEffectCommands:
	dbw EFFECTCMDTYPE_INITIAL_EFFECT_1, ClearProfit_DeckCheck
	dbw EFFECTCMDTYPE_BEFORE_DAMAGE, ClearProfit_FlipCoinUntilTailsEffect
	dbw EFFECTCMDTYPE_AFTER_DAMAGE, ClearProfit_DrawEffect
	db $00
