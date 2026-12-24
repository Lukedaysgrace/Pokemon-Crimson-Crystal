banim: MACRO
	dw \1
	db BANK(\1)
ENDM

; entries correspond to constants/move_constants.asm
; negative entries first (see the constants file for details)
	; Intro weather anims: same scripts as the move anims, but with
	; negative IDs so BattleAnimRunScript takes the .play_anyway path
	; and skips BattleAnimClearHud/BattleAnimRestoreHuds - the HUDs
	; don't exist yet during BattleIntro, and drawing them from empty
	; mon data corrupts the screen.
	banim BattleAnim_SafariBait  ; ANIM_SAFARI_BAIT
	banim BattleAnim_SafariRock  ; ANIM_SAFARI_ROCK
	banim BattleAnim_RainDance   ; ANIM_INTRO_RAIN
	banim BattleAnim_SunnyDay    ; ANIM_INTRO_SUN
	banim BattleAnim_Sandstorm   ; ANIM_INTRO_SANDSTORM
	banim BattleAnim_Hail        ; ANIM_INTRO_HAIL
	banim BattleAnim_InHail_PC4
	banim BattleAnim_ThrowPokeBall
	banim BattleAnim_SendOutMon
	banim BattleAnim_ReturnMon
	banim BattleAnim_Confused
	banim BattleAnim_Slp
	banim BattleAnim_Brn
	banim BattleAnim_Psn
	banim BattleAnim_Sap_PC3
	banim BattleAnim_Frz
	banim BattleAnim_Par
	banim BattleAnim_InLove
	banim BattleAnim_InSandstorm_PC4
	banim BattleAnim_InNightmare
	banim BattleAnim_InWhirlpool
	banim BattleAnim_Miss
	banim BattleAnim_EnemyDamage
	banim BattleAnim_EnemyStatDown
	banim BattleAnim_PlayerStatDown
	banim BattleAnim_PlayerDamage
	banim BattleAnim_Wobble
	banim BattleAnim_Shake
	banim BattleAnim_HitConfusion
BattleAnimations::
	banim BattleAnim_0
	banim BattleAnim_Pound
	banim BattleAnim_KarateChop_PC3 ; KARATE_CHOP (was BattleAnim_KarateChop)
	banim BattleAnim_DoubleSlap_PC3 ; DOUBLESLAP (was BattleAnim_Doubleslap)
	banim BattleAnim_CometPunch
	banim BattleAnim_MegaPunch
	banim BattleAnim_PayDay_PC4 ; PAY_DAY (was BattleAnim_PayDay)
	banim BattleAnim_FirePunch_PC4 ; FIRE_PUNCH (was BattleAnim_FirePunch)
	banim BattleAnim_IcePunch_PC4 ; ICE_PUNCH (was BattleAnim_IcePunch)
	banim BattleAnim_Thunderpunch_PC3 ; THUNDERPUNCH (was BattleAnim_Thunderpunch)
	banim BattleAnim_Scratch_PC4 ; SCRATCH (was BattleAnim_Scratch)
	banim BattleAnim_Vicegrip
	banim BattleAnim_Guillotine
	banim BattleAnim_RazorWind
	banim BattleAnim_SwordsDance_PC3 ; SWORDS_DANCE (was BattleAnim_SwordsDance)
	banim BattleAnim_Cut_PC4 ; CUT (was BattleAnim_Cut)
	banim BattleAnim_Gust_SourApple
	banim BattleAnim_WingAttack_PC3 ; WING_ATTACK (was BattleAnim_WingAttack)
	banim BattleAnim_Whirlwind_SourApple
	banim BattleAnim_Fly_PC3 ; FLY (was BattleAnim_Fly)
	banim BattleAnim_Bind
	banim BattleAnim_Slam
	banim BattleAnim_VineWhip_PC3 ; VINE_WHIP (was BattleAnim_VineWhip)
	banim BattleAnim_Stomp_PC3 ; STOMP (was BattleAnim_Stomp)
	banim BattleAnim_DoubleKick_PC3 ; DOUBLE_KICK (was BattleAnim_DoubleKick)
	banim BattleAnim_MegaKick
	banim BattleAnim_JumpKick
	banim BattleAnim_RollingKick
	banim BattleAnim_SandAttack
	banim BattleAnim_Headbutt_PC3 ; HEADBUTT (was BattleAnim_Headbutt)
	banim BattleAnim_HornAttack_PC4 ; HORN_ATTACK (was BattleAnim_HornAttack)
	banim BattleAnim_FuryAttack
	banim BattleAnim_HornDrill
	banim BattleAnim_Tackle
	banim BattleAnim_BodySlam_PC3 ; BODY_SLAM (was BattleAnim_BodySlam)
	banim BattleAnim_Wrap_PC3 ; WRAP (was BattleAnim_Wrap)
	banim BattleAnim_TakeDown_PC3 ; TAKE_DOWN (was BattleAnim_TakeDown)
	banim BattleAnim_Thrash_PC3 ; THRASH (was BattleAnim_Thrash)
	banim BattleAnim_DoubleEdge_PC3 ; DOUBLE_EDGE (was BattleAnim_DoubleEdge)
	banim BattleAnim_TailWhip
	banim BattleAnim_PoisonSting_PC4 ; POISON_STING (was BattleAnim_PoisonSting)
	banim BattleAnim_Twineedle
	banim BattleAnim_PinMissile_PC3 ; PIN_MISSILE (was BattleAnim_PinMissile)
	banim BattleAnim_Leer_PC4 ; LEER (was BattleAnim_Leer)
	banim BattleAnim_Bite_PC3 ; BITE (was BattleAnim_Bite)
	banim BattleAnim_Growl_PC4 ; GROWL (was BattleAnim_Growl)
	banim BattleAnim_Roar_PC3 ; ROAR (was BattleAnim_Roar)
	banim BattleAnim_Sing_PC3 ; SING (was BattleAnim_Sing)
	banim BattleAnim_Supersonic_PC4 ; SUPERSONIC (was BattleAnim_Supersonic)
	banim BattleAnim_Sonicboom_PC3 ; SONICBOOM (was BattleAnim_Sonicboom)
	banim BattleAnim_Disable_PC3 ; DISABLE (was BattleAnim_Disable)
	banim BattleAnim_Acid_PC3 ; ACID (was BattleAnim_Acid)
	banim BattleAnim_Ember_PC3 ; EMBER (was BattleAnim_Ember)
	banim BattleAnim_Flamethrower_PC3 ; FLAMETHROWER (was BattleAnim_Flamethrower)
	banim BattleAnim_Mist
	banim BattleAnim_WaterGun_PC3 ; WATER_GUN (was BattleAnim_WaterGun)
	banim BattleAnim_HydroPump_PC3 ; HYDRO_PUMP (was BattleAnim_HydroPump)
	banim BattleAnim_Surf_PC3 ; SURF (was BattleAnim_Surf)
	banim BattleAnim_IceBeam_PC3 ; ICE_BEAM (was BattleAnim_IceBeam)
	banim BattleAnim_Blizzard_PC3 ; BLIZZARD (was BattleAnim_Blizzard)
	banim BattleAnim_Psybeam_PC3 ; PSYBEAM (was BattleAnim_Psybeam)
	banim BattleAnim_BubbleBeam_PC3 ; BUBBLEBEAM (was BattleAnim_Bubblebeam)
	banim BattleAnim_AuroraBeam_PC4 ; AURORA_BEAM (was BattleAnim_AuroraBeam)
	banim BattleAnim_HyperBeam_PC4 ; HYPER_BEAM (was BattleAnim_HyperBeam)
	banim BattleAnim_Peck_PC4 ; PECK (was BattleAnim_Peck)
	banim BattleAnim_DrillPeck_PC3 ; DRILL_PECK (was BattleAnim_DrillPeck)
	banim BattleAnim_Submission
	banim BattleAnim_LowKick_PC3 ; LOW_KICK (was BattleAnim_LowKick)
	banim BattleAnim_Counter_PC3 ; COUNTER (was BattleAnim_Counter)
	banim BattleAnim_SeismicToss_PC3 ; SEISMIC_TOSS (was BattleAnim_SeismicToss)
	banim BattleAnim_Strength_PC3 ; STRENGTH (was BattleAnim_Strength)
	banim BattleAnim_Absorb_PC3 ; ABSORB (was BattleAnim_Absorb)
	banim BattleAnim_MegaDrain_PC3 ; MEGA_DRAIN (was BattleAnim_MegaDrain)
	banim BattleAnim_LeechSeed_PC3 ; LEECH_SEED (was BattleAnim_LeechSeed)
	banim BattleAnim_Growth_PC3 ; GROWTH (was BattleAnim_Growth)
	banim BattleAnim_RazorLeaf_PC3 ; RAZOR_LEAF (was BattleAnim_RazorLeaf)
	banim BattleAnim_SolarBeam_PC3 ; SOLARBEAM (was BattleAnim_Solarbeam)
	banim BattleAnim_Poisonpowder_PC4 ; POISONPOWDER (was BattleAnim_Poisonpowder)
	banim BattleAnim_StunSpore_PC4 ; STUN_SPORE (was BattleAnim_StunSpore)
	banim BattleAnim_SleepPowder_PC3 ; SLEEP_POWDER (was BattleAnim_SleepPowder)
	banim BattleAnim_PetalDance_PC3 ; PETAL_DANCE (was BattleAnim_PetalDance)
	banim BattleAnim_StringShot_PC3 ; STRING_SHOT (was BattleAnim_StringShot)
	banim BattleAnim_DragonRage_PC4 ; DRAGON_RAGE (was BattleAnim_DragonRage)
	banim BattleAnim_FireSpin_PC3 ; FIRE_SPIN (was BattleAnim_FireSpin)
	banim BattleAnim_Thundershock_PC3 ; THUNDERSHOCK (was BattleAnim_Thundershock)
	banim BattleAnim_Thunderbolt_PC3 ; THUNDERBOLT (was BattleAnim_Thunderbolt)
	banim BattleAnim_ThunderWave_PC3 ; THUNDER_WAVE (was BattleAnim_ThunderWave)
	banim BattleAnim_Thunder_PC3 ; THUNDER (was BattleAnim_Thunder)
	banim BattleAnim_RockThrow_PC3 ; ROCK_THROW (was BattleAnim_RockThrow)
	banim BattleAnim_Earthquake_PC4 ; EARTHQUAKE (was BattleAnim_Earthquake)
	banim BattleAnim_Fissure
	banim BattleAnim_Dig_PC3 ; DIG (was BattleAnim_Dig)
	banim BattleAnim_Toxic_PC4 ; TOXIC (was BattleAnim_Toxic)
	banim BattleAnim_Confusion
	banim BattleAnim_PsychicM_PC3 ; PSYCHIC_M (was BattleAnim_PsychicM)
	banim BattleAnim_Hypnosis_PC4 ; HYPNOSIS (was BattleAnim_Hypnosis)
	banim BattleAnim_Meditate
	banim BattleAnim_Agility_PC3 ; AGILITY (was BattleAnim_Agility)
	banim BattleAnim_QuickAttack_PC3 ; QUICK_ATTACK (was BattleAnim_QuickAttack)
	banim BattleAnim_Rage_PC3 ; RAGE (was BattleAnim_Rage)
	banim BattleAnim_Teleport_PC3 ; TELEPORT (was BattleAnim_Teleport)
	banim BattleAnim_NightShade_PC4 ; NIGHT_SHADE (was BattleAnim_NightShade)
	banim BattleAnim_Mimic
	banim BattleAnim_Screech_PC4 ; SCREECH (was BattleAnim_Screech)
	banim BattleAnim_DoubleTeam
	banim BattleAnim_Recover_PC4 ; RECOVER (was BattleAnim_Recover)
	banim BattleAnim_Harden
	banim BattleAnim_Minimize_PC3 ; MINIMIZE (was BattleAnim_Minimize)
	banim BattleAnim_Smokescreen_PC3 ; SMOKESCREEN (was BattleAnim_Smokescreen)
	banim BattleAnim_ConfuseRay_PC3 ; CONFUSE_RAY (was BattleAnim_ConfuseRay)
	banim BattleAnim_Withdraw
	banim BattleAnim_DefenseCurl_PC3 ; DEFENSE_CURL (was BattleAnim_DefenseCurl)
	banim BattleAnim_Barrier_PC4 ; BARRIER (was BattleAnim_Barrier)
	banim BattleAnim_LightScreen_PC3 ; LIGHT_SCREEN (was BattleAnim_LightScreen)
	banim BattleAnim_Haze_PC4 ; HAZE (was BattleAnim_Haze)
	banim BattleAnim_Reflect_PC3 ; REFLECT (was BattleAnim_Reflect)
	banim BattleAnim_FocusEnergy_PC3 ; FOCUS_ENERGY (was BattleAnim_FocusEnergy)
	banim BattleAnim_Bide
	banim BattleAnim_Metronome_PC4 ; METRONOME (was BattleAnim_Metronome)
	banim BattleAnim_MirrorMove
	banim BattleAnim_Selfdestruct
	banim BattleAnim_EggBomb
	banim BattleAnim_Lick_PC4 ; LICK (was BattleAnim_Lick)
	banim BattleAnim_Smog
	banim BattleAnim_Sludge
	banim BattleAnim_BoneClub
	banim BattleAnim_FireBlast_PC3 ; FIRE_BLAST (was BattleAnim_FireBlast)
	banim BattleAnim_Waterfall_PC3 ; WATERFALL (was BattleAnim_Waterfall)
	banim BattleAnim_Clamp
	banim BattleAnim_Swift_PC3 ; SWIFT (was BattleAnim_Swift)
	banim BattleAnim_SkullBash
	banim BattleAnim_SpikeCannon
	banim BattleAnim_Constrict
	banim BattleAnim_Amnesia_PC3 ; AMNESIA (was BattleAnim_Amnesia)
	banim BattleAnim_Kinesis
	banim BattleAnim_Softboiled
	banim BattleAnim_HiJumpKick_PC3 ; HI_JUMP_KICK (was BattleAnim_HiJumpKick)
	banim BattleAnim_Glare_PC4 ; GLARE (was BattleAnim_Glare)
	banim BattleAnim_DreamEater_PC3 ; DREAM_EATER (was BattleAnim_DreamEater)
	banim BattleAnim_PoisonGas
	banim BattleAnim_Barrage
	banim BattleAnim_LeechLife_PC3 ; LEECH_LIFE (was BattleAnim_LeechLife)
	banim BattleAnim_LovelyKiss
	banim BattleAnim_SkyAttack
	banim BattleAnim_Transform_PC4 ; TRANSFORM (was BattleAnim_Transform)
	banim BattleAnim_Bubble
	banim BattleAnim_DizzyPunch_PC3 ; DIZZY_PUNCH (was BattleAnim_DizzyPunch)
	banim BattleAnim_Spore_PC3 ; SPORE (was BattleAnim_Spore)
	banim BattleAnim_Flash_PC3 ; FLASH (was BattleAnim_Flash)
	banim BattleAnim_Psywave
	banim BattleAnim_Splash
	banim BattleAnim_AcidArmor
	banim BattleAnim_Crabhammer_PC3 ; CRABHAMMER (was BattleAnim_Crabhammer)
	banim BattleAnim_Explosion_PC3 ; EXPLOSION (was BattleAnim_Explosion)
	banim BattleAnim_FurySwipes
	banim BattleAnim_Bonemerang_PC4 ; BONEMERANG (was BattleAnim_Bonemerang)
	banim BattleAnim_Rest_PC4 ; REST (was BattleAnim_Rest)
	banim BattleAnim_RockSlide_PC3 ; ROCK_SLIDE (was BattleAnim_RockSlide)
	banim BattleAnim_HyperFang_PC4 ; HYPER_FANG (was BattleAnim_HyperFang)
	banim BattleAnim_Sharpen
	banim BattleAnim_Conversion_PC3 ; CONVERSION (was BattleAnim_Conversion)
	banim BattleAnim_TriAttack_PC3 ; TRI_ATTACK (was BattleAnim_TriAttack)
	banim BattleAnim_SuperFang_PC3 ; SUPER_FANG (was BattleAnim_SuperFang)
	banim BattleAnim_Slash_PC4 ; SLASH (was BattleAnim_Slash)
	banim BattleAnim_Substitute_PC3 ; SUBSTITUTE (was BattleAnim_Substitute)
	banim BattleAnim_Struggle_PC4 ; STRUGGLE (was BattleAnim_Struggle)
	banim BattleAnim_Sketch_PC3 ; SKETCH (was BattleAnim_Sketch)
	banim BattleAnim_TripleKick
	banim BattleAnim_Thief_PC3 ; THIEF (was BattleAnim_Thief)
	banim BattleAnim_SpiderWeb
	banim BattleAnim_MindReader
	banim BattleAnim_Nightmare
	banim BattleAnim_FlameWheel
	banim BattleAnim_Snore
	banim BattleAnim_Curse_PC3 ; CURSE (was BattleAnim_Curse)
	banim BattleAnim_Flail
	banim BattleAnim_Conversion2
	banim BattleAnim_Aeroblast_PC3 ; AEROBLAST (was BattleAnim_Aeroblast)
	banim BattleAnim_CottonSpore
	banim BattleAnim_Reversal_PC3 ; REVERSAL (was BattleAnim_Reversal)
	banim BattleAnim_Spite
	banim BattleAnim_PowderSnow
	banim BattleAnim_Protect_PC3 ; PROTECT (was BattleAnim_Protect)
	banim BattleAnim_MachPunch_PC3 ; MACH_PUNCH (was BattleAnim_MachPunch)
	banim BattleAnim_ScaryFace_PC4 ; SCARY_FACE (was BattleAnim_ScaryFace)
	banim BattleAnim_FeintAttack_PC3 ; FEINT_ATTACK (was BattleAnim_FaintAttack)
	banim BattleAnim_SweetKiss_PC3 ; SWEET_KISS (was BattleAnim_SweetKiss)
	banim BattleAnim_BellyDrum_PC3 ; BELLY_DRUM (was BattleAnim_BellyDrum)
	banim BattleAnim_SludgeBomb_PC4 ; SLUDGE_BOMB (was BattleAnim_SludgeBomb)
	banim BattleAnim_MudSlap_PC4 ; MUD_SLAP (was BattleAnim_MudSlap)
	banim BattleAnim_Octazooka_PC3 ; OCTAZOOKA (was BattleAnim_Octazooka)
	banim BattleAnim_Spikes_PC3 ; SPIKES (was BattleAnim_Spikes)
	banim BattleAnim_ZapCannon_PC3 ; ZAP_CANNON (was BattleAnim_ZapCannon)
	banim BattleAnim_Foresight_PC3 ; FORESIGHT (was BattleAnim_Foresight)
	banim BattleAnim_DestinyBond_PC3 ; DESTINY_BOND (was BattleAnim_DestinyBond)
	banim BattleAnim_PerishSong_PC3 ; PERISH_SONG (was BattleAnim_PerishSong)
	banim BattleAnim_IcyWind_PC3 ; ICY_WIND (was BattleAnim_IcyWind)
	banim BattleAnim_Detect
	banim BattleAnim_BoneRush
	banim BattleAnim_LockOn
	banim BattleAnim_Outrage_PC3 ; OUTRAGE (was BattleAnim_Outrage)
	banim BattleAnim_Sandstorm_PC4 ; SANDSTORM (was BattleAnim_Sandstorm)
	banim BattleAnim_GigaDrain_PC3 ; GIGA_DRAIN (was BattleAnim_GigaDrain)
	banim BattleAnim_Endure_PC4 ; ENDURE (was BattleAnim_Endure)
	banim BattleAnim_Charm_PC3 ; CHARM (was BattleAnim_Charm)
	banim BattleAnim_Rollout_PC3 ; ROLLOUT (was BattleAnim_Rollout)
	banim BattleAnim_FalseSwipe_PC3 ; FALSE_SWIPE (was BattleAnim_FalseSwipe)
	banim BattleAnim_Swagger_PC3 ; SWAGGER (was BattleAnim_Swagger)
	banim BattleAnim_MilkDrink
	banim BattleAnim_Spark_PC3 ; SPARK (was BattleAnim_Spark)
	banim BattleAnim_FuryCutter
	banim BattleAnim_SteelWing_PC4 ; STEEL_WING (was BattleAnim_SteelWing)
	banim BattleAnim_MeanLook_PC3 ; MEAN_LOOK (was BattleAnim_MeanLook)
	banim BattleAnim_Attract_PC4 ; ATTRACT (was BattleAnim_Attract)
	banim BattleAnim_SleepTalk_PC4 ; SLEEP_TALK (was BattleAnim_SleepTalk)
	banim BattleAnim_HealBell_PC3 ; HEAL_BELL (was BattleAnim_HealBell)
	banim BattleAnim_Return_PC3 ; RETURN (was BattleAnim_Return)
	banim BattleAnim_Present
	banim BattleAnim_Frustration
	banim BattleAnim_Safeguard_PC3 ; SAFEGUARD (was BattleAnim_Safeguard)
	banim BattleAnim_PainSplit_PC3 ; PAIN_SPLIT (was BattleAnim_PainSplit)
	banim BattleAnim_SacredFire_PC3 ; SACRED_FIRE (was BattleAnim_SacredFire)
	banim BattleAnim_Magnitude_PC3 ; MAGNITUDE (was BattleAnim_Magnitude)
	banim BattleAnim_Dynamicpunch_PC4 ; DYNAMICPUNCH (was BattleAnim_Dynamicpunch)
	banim BattleAnim_Megahorn_PC3 ; MEGAHORN (was BattleAnim_Megahorn)
	banim BattleAnim_Dragonbreath_PC4 ; DRAGONBREATH (was BattleAnim_Dragonbreath)
	banim BattleAnim_BatonPass_PC4 ; BATON_PASS (was BattleAnim_BatonPass)
	banim BattleAnim_Encore_PC3 ; ENCORE (was BattleAnim_Encore)
	banim BattleAnim_Pursuit_PC3 ; PURSUIT (was BattleAnim_Pursuit)
	banim BattleAnim_RapidSpin_PC3 ; RAPID_SPIN (was BattleAnim_RapidSpin)
	banim BattleAnim_SweetScent
	banim BattleAnim_IronTail_PC3 ; IRON_TAIL (was BattleAnim_IronTail)
	banim BattleAnim_MetalClaw_PC4 ; METAL_CLAW (was BattleAnim_MetalClaw)
	banim BattleAnim_VitalThrow
	banim BattleAnim_MorningSun
	banim BattleAnim_Synthesis
	banim BattleAnim_Moonlight
	banim BattleAnim_HiddenPower_PC3 ; HIDDEN_POWER (was BattleAnim_HiddenPower)
	banim BattleAnim_CrossChop_PC3 ; CROSS_CHOP (was BattleAnim_CrossChop)
	banim BattleAnim_Twister_SourApple
	banim BattleAnim_RainDance_PC3 ; RAIN_DANCE (was BattleAnim_RainDance)
	banim BattleAnim_SunnyDay_PC3 ; SUNNY_DAY (was BattleAnim_SunnyDay)
	banim BattleAnim_Crunch_PC3 ; CRUNCH (was BattleAnim_Crunch)
	banim BattleAnim_MirrorCoat_PC3 ; MIRROR_COAT (was BattleAnim_MirrorCoat)
	banim BattleAnim_PsychUp
	banim BattleAnim_Extremespeed_PC3 ; EXTREMESPEED (was BattleAnim_Extremespeed)
	banim BattleAnim_Ancientpower_PC3 ; ANCIENTPOWER (was BattleAnim_Ancientpower)
	banim BattleAnim_ShadowBall_SourApple
	banim BattleAnim_FutureSight_PC3 ; FUTURE_SIGHT (was BattleAnim_FutureSight)
	banim BattleAnim_BrickBreak_PC3 ; ROCK_SMASH (was BattleAnim_RockSmash)
	banim BattleAnim_Whirlpool_PC3 ; WHIRLPOOL (was BattleAnim_Whirlpool)
	banim BattleAnim_BeatUp
	banim BattleAnim_GigaHammer_Creative
	banim BattleAnim_DazzlinGleam_PC3 ; DAZZLING_GLEAM (was BattleAnim_DazzlingGleam)
	banim BattleAnim_DisarmingVoice
	banim BattleAnim_DrainingKiss
	banim BattleAnim_PlayRough_PC3 ; PLAY_ROUGH (was BattleAnim_PlayRough)
	banim BattleAnim_SpiritBreak
	banim BattleAnim_FairyWind
	banim BattleAnim_SuckerPunch_PC3 ; SUCKER_PUNCH (was BattleAnim_SuckerPunch)
	banim BattleAnim_DarkPulse_PC3 ; DARK_PULSE (was BattleAnim_DarkPulse)
	banim BattleAnim_FireFang_SourApple
	banim BattleAnim_IceFang_SourApple
	banim BattleAnim_ThunderFang_SourApple
	banim BattleAnim_AquaJet_PC3 ; AQUA_JET (was BattleAnim_AquaJet)
	banim BattleAnim_WildCharge_PC3 ; WILD_CHARGE (was BattleAnim_WildCharge)
	banim BattleAnim_BitterBlade
	banim BattleAnim_HeatCrash_Creative
	banim BattleAnim_IceShard_PC3 ; ICE_SHARD (was BattleAnim_IceShard)
	banim BattleAnim_TripleAxel
	banim BattleAnim_IcicleCrash_PC3 ; ICICLE_CRASH (was BattleAnim_IcicleCrash)
	banim BattleAnim_StruggleBug
	banim BattleAnim_0 ; RETIRED_INFESTATION
	banim BattleAnim_BugBuzz_SourApple
	banim BattleAnim_Accelrock
	banim BattleAnim_StoneEdge_PC3 ; STONE_EDGE (was BattleAnim_StoneEdge)
	banim BattleAnim_AirSlash_PC3 ; AIR_SLASH (was BattleAnim_AirSlash)
	banim BattleAnim_PoisonFang_SourApple
	banim BattleAnim_Venoshock_PC3 ; VENOSHOCK (was BattleAnim_Venoshock)
	banim BattleAnim_Hail_PC4 ; HAIL (was BattleAnim_Hail)
	banim BattleAnim_LeafBlade
	banim BattleAnim_ShadowSneak_SourApple
	banim BattleAnim_ShadowPunch
	banim BattleAnim_ShadowClaw_PC3 ; SHADOW_CLAW (was BattleAnim_ShadowClaw)
	banim BattleAnim_PoisonJab_SourApple
	banim BattleAnim_Lunge
	banim BattleAnim_BugBite_PC3 ; BUG_BITE (was BattleAnim_BugBite)
	banim BattleAnim_XScissor_PC4 ; X_SCISSOR (was BattleAnim_XScissor)
	banim BattleAnim_UTurn_PC3 ; U_TURN (was BattleAnim_UTurn)
	banim BattleAnim_DragonClaw_PC3 ; DRAGON_CLAW (was BattleAnim_DragonClaw)
	banim BattleAnim_DracoMeteor
	banim BattleAnim_Moonblast_PC3 ; MOONBLAST (was BattleAnim_Moonblast)
	banim BattleAnim_PixiePunch
	banim BattleAnim_BloodMoon
	banim BattleAnim_BulletPunch_PC3 ; BULLET_PUNCH (was BattleAnim_BulletPunch)
	banim BattleAnim_DrainPunch_PC3 ; DRAIN_PUNCH (was BattleAnim_DrainPunch)
	banim BattleAnim_SolarBlade_Creative
	banim BattleAnim_CloseCombat_PC3 ; CLOSE_COMBAT (was BattleAnim_CloseCombat)
	banim BattleAnim_Acrobatics_PC3 ; ACROBATICS (was BattleAnim_Acrobatics)
	banim BattleAnim_AerialAce ; AERIAL_ACE
	banim BattleAnim_AquaTail ; AQUA_TAIL
	banim BattleAnim_Astonish ; ASTONISH
	banim BattleAnim_AuraSphere_PC3 ; AURA_SPHERE (was BattleAnim_AuraSphere)
	banim BattleAnim_Avalanche_PC3 ; AVALANCHE (was BattleAnim_Avalanche)
	banim BattleAnim_BraveBird_SourApple
	banim BattleAnim_BulkUp ; BULK_UP
	banim BattleAnim_Bulldoze_PC3 ; BULLDOZE (was BattleAnim_Bulldoze)
	banim BattleAnim_CalmMind ; CALM_MIND
	banim BattleAnim_DragonDance ; DRAGON_DANCE
	banim BattleAnim_DragonPulse ; DRAGON_PULSE
	banim BattleAnim_EarthPower ; EARTH_POWER
	banim BattleAnim_EnergyBall_PC3 ; ENERGY_BALL (was BattleAnim_EnergyBall)
	banim BattleAnim_Extrasensory ; EXTRASENSORY
	banim BattleAnim_Facade ; FACADE
	banim BattleAnim_FlameCharge_PC3 ; FLAME_CHARGE (was BattleAnim_FlameCharge)
	banim BattleAnim_FlareBlitz_PC3 ; FLARE_BLITZ (was BattleAnim_FlareBlitz)
	banim BattleAnim_FlashCannon ; FLASH_CANNON
	banim BattleAnim_FocusBlast_PC3 ; FOCUS_BLAST (was BattleAnim_FocusBlast)
	banim BattleAnim_0 ; RETIRED_GIGA_IMPACT
	banim BattleAnim_GunkShot_PC3 ; GUNK_SHOT (was BattleAnim_GunkShot)
	banim BattleAnim_GyroBall ; GYRO_BALL
	banim BattleAnim_Hex_PC3 ; HEX (was BattleAnim_Hex)
	banim BattleAnim_HoneClaws ; HONE_CLAWS
	banim BattleAnim_Hurricane ; HURRICANE
	banim BattleAnim_HyperVoice_PC3 ; HYPER_VOICE (was BattleAnim_HyperVoice)
	banim BattleAnim_IcicleSpear ; ICICLE_SPEAR
	banim BattleAnim_IronHead ; IRON_HEAD
	banim BattleAnim_KnockOff ; KNOCK_OFF
	banim BattleAnim_NastyPlot ; NASTY_PLOT
	banim BattleAnim_NightSlash ; NIGHT_SLASH
	banim BattleAnim_PowerGem_PC3 ; POWER_GEM (was BattleAnim_PowerGem)
	banim BattleAnim_PowerWhip ; POWER_WHIP
	banim BattleAnim_Psystrike_PC3 ; PSYSTRIKE (was BattleAnim_Psystrike)
	banim BattleAnim_RockBlast ; ROCK_BLAST
	banim BattleAnim_Roost ; ROOST
	banim BattleAnim_Scald_PC3 ; SCALD (was BattleAnim_Scald)
	banim BattleAnim_SeedBomb ; SEED_BOMB
	banim BattleAnim_ShellSmash ; SHELL_SMASH
	banim BattleAnim_SkillSwap ; SKILL_SWAP
	banim BattleAnim_ToxicSpikes ; TOXIC_SPIKES
	banim BattleAnim_Trick ; TRICK
	banim BattleAnim_TrickRoom ; original repeated sound effect
	banim BattleAnim_VoltSwitch_PC3 ; VOLT_SWITCH (was BattleAnim_VoltSwitch)
	banim BattleAnim_WaterPulse ; WATER_PULSE
	banim BattleAnim_WillOWisp_PC3 ; WILL_O_WISP (was BattleAnim_WillOWisp)
	banim BattleAnim_ZenHeadbutt_PC3 ; ZEN_HEADBUTT (was BattleAnim_ZenHeadbutt)
	banim BattleAnim_HiJumpKick ; TROP_KICK
	banim BattleAnim_MortalSpin ; MORTAL_SPIN
	banim BattleAnim_FirstImpression ; FIRST_IMPRESSION
	banim BattleAnim_Liquidation ; LIQUIDATION
	banim BattleAnim_SlackOff ; SLACK_OFF
	banim BattleAnim_VoltTackle_SourApple
	banim BattleAnim_Overheat_CC ; OVERHEAT
	banim BattleAnim_LeafStorm_SourApple
	banim BattleAnim_FakeOut_CC ; FAKE_OUT
	banim BattleAnim_FlipTurn_CC ; FLIP_TURN
	banim BattleAnim_IronDefense_CC ; IRON_DEFENSE
	banim BattleAnim_RockPolish_SourApple
	banim BattleAnim_WoodHammer_CC ; WOOD_HAMMER
	banim BattleAnim_HeadSmash_SourApple
	banim BattleAnim_DrillRun_CC ; DRILL_RUN
	banim BattleAnim_PsychoCut_SourApple
	banim BattleAnim_SacredSword_CC ; SACRED_SWORD
	banim BattleAnim_BrickBreak_CC ; BRICK_BREAK
	banim BattleAnim_HeatWave_CC ; HEAT_WAVE
	banim BattleAnim_Snarl_CC ; SNARL
	banim BattleAnim_Nuzzle_CC ; NUZZLE
	banim BattleAnim_BulletSeed_CC ; BULLET_SEED
	banim BattleAnim_DualWingbeat_CC ; DUALWINGBEAT
	banim BattleAnim_RockTomb_CC ; ROCK_TOMB
	banim BattleAnim_LowSweep_CC ; LOW_SWEEP
	banim BattleAnim_MudShot_CC ; MUD_SHOT
	banim BattleAnim_AirCutter_CC ; AIR_CUTTER
	banim BattleAnim_CrossPoison_SourApple
	banim BattleAnim_MagicalLeaf_CC ; MAGICAL_LEAF
	banim BattleAnim_SignalBeam_CC ; SIGNAL_BEAM
	banim BattleAnim_ScaleShot_CC ; SCALE_SHOT
	banim BattleAnim_PhantomForce_CC ; PHANTOMFORCE
	banim BattleAnim_HeadlongRush_CC ; HEADLONGRUSH
	banim BattleAnim_ShadowBone_CC ; SHADOW_BONE
	banim BattleAnim_DireClaw_Custom ; DIRE_CLAW
	banim BattleAnim_BarbBarrage_CC ; BARB_BARRAGE
	banim BattleAnim_InfernalParade_Creative ; INFERNAL_PARADE
	banim BattleAnim_KowtowCleave_CC ; KOWTOW_CLEAVE
	banim BattleAnim_ArmorCannon_Creative ; ARMOR_CANNON
	banim BattleAnim_ShellSideArm_CC ; SHELLSIDEARM
	banim BattleAnim_GlaiveRush_CC ; GLAIVE_RUSH
	banim BattleAnim_DragonDarts_Coral ; DRAGON_DARTS
	banim BattleAnim_AppleAcid_Creative ; APPLE_ACID
	banim BattleAnim_GravApple_Creative ; GRAV_APPLE
	banim BattleAnim_PsyshieldBash_Coral ; PSYSHIELD
	banim BattleAnim_RagingFury_CC ; RAGING_FURY
	banim BattleAnim_StrangeSteam_CC ; STRANGESTEAM
	banim BattleAnim_EerieSpell_CC ; EERIE_SPELL
	banim BattleAnim_BanefulBunker_CC ; BANEFUL_BUNKER
	banim BattleAnim_0 ; RETIRED_RAGING_BULL
	banim BattleAnim_FickleBeam_CC ; FICKLE_BEAM
	banim BattleAnim_StoneAxe_CC ; STONE_AXE
	banim BattleAnim_QuiverDance_Creative ; QUIVER_DANCE
	banim BattleAnim_StealthRock_SourApple
	banim BattleAnim_Defog_SourApple
	banim BattleAnim_BodyPress_CC ; BODY_PRESS
	banim BattleAnim_WorkUp_CC ; WORK_UP
	banim BattleAnim_Superpower_CC ; SUPERPOWER
	banim BattleAnim_FieryDance_Creative ; FIERY_DANCE
	banim BattleAnim_FoulPlay_Creative ; FOUL_PLAY
	banim BattleAnim_RageFist_CC ; RAGE_FIST
	banim BattleAnim_CrushClaw_CC ; CRUSH_CLAW
	banim BattleAnim_ForcePalm_CC ; FORCE_PALM
	banim BattleAnim_HammerArm_CC ; HAMMER_ARM
	banim BattleAnim_CircleThrow_CC ; CIRCLE_THROW
	banim BattleAnim_FreezeDry_CC ; FREEZE_DRY
	banim BattleAnim_Bounce_CC ; BOUNCE
	banim BattleAnim_DragonTail_CC ; DRAGON_TAIL
	banim BattleAnim_0 ; RETIRED_LUMINA_CRASH
	banim BattleAnim_Torment_PO ; TORMENT (ported from pokeorange)
	banim BattleAnim_Taunt_PO ; TAUNT (ported from pokeorange)
	banim BattleAnim_Yawn_PO ; YAWN (ported from pokeorange)
	banim BattleAnim_Wish_SourApple
	banim BattleAnim_StickyWeb ; STICKY_WEB
	banim BattleAnim_WeatherBall_PO ; WEATHER_BALL (ported from mae-pokeorange)
	banim BattleAnim_Incinerate_PC3 ; INCINERATE
	banim BattleAnim_Psyshock_Oct19 ; PSYSHOCK
	banim BattleAnim_VacuumWave_SourApple
	banim BattleAnim_Discharge_SourApple
	banim BattleAnim_LavaPlume_SourApple
	banim BattleAnim_MeteorMash_Oct19 ; METEOR_MASH
	banim BattleAnim_DragonHammer_Oct19 ; DRAGON_HAMMER
	banim BattleAnim_CottonGuard_Oct19 ; COTTON_GUARD
	banim BattleAnim_CosmicPower_Oct19 ; COSMIC_POWER
	banim BattleAnim_Eruption_Oct19 ; ERUPTION
	banim BattleAnim_WaterSpout_Oct19 ; WATER_SPOUT
	banim BattleAnim_DoomDesire_Oct19 ; DOOM_DESIRE
	banim BattleAnim_TailGlow_Creative ; TAIL_GLOW
	banim BattleAnim_Recycle_Oct19 ; RECYCLE
	banim BattleAnim_PetalBlizzard_Oct19 ; PETAL_BLIZZARD
	banim BattleAnim_BlazeKick_Oct19 ; BLAZE_KICK
	banim BattleAnim_SkyUppercut_Oct19 ; SKY_UPPERCUT
	banim BattleAnim_PoisonTail_Oct19 ; POISON_TAIL
	banim BattleAnim_OminousWind_Oct19 ; OMINOUS_WIND
	banim BattleAnim_HornLeech_PC ; HORN_LEECH
	banim BattleAnim_GrassKnot_PO ; GRASS_KNOT
	banim BattleAnim_HeavySlam ; HEAVY_SLAM
	banim BattleAnim_TwinBeam_PC ; TWIN_BEAM
	banim BattleAnim_Detect ; KINGS_SHIELD
	banim BattleAnim_0 ; RETIRED_FIRE_LASH
	banim BattleAnim_Poltergeist ; POLTERGEIST
	banim BattleAnim_SpiritBreak ; PSYCHIC_FANGS
	banim BattleAnim_JetPunch ; JET_PUNCH
	banim BattleAnim_ClearSmog_Coral ; CLEAR_SMOG
	banim BattleAnim_ElectroBall_Coral ; ELECTRO_BALL
	banim BattleAnim_RockWrecker_Coral ; ROCK_WRECKER
	banim BattleAnim_ShockWave_Coral ; SHOCK_WAVE
	banim BattleAnim_JawLock_Coral ; JAW_LOCK
	banim BattleAnim_SweetScent2
	banim BattleAnim_StatUp
	banim BattleAnim_StatDown
	banim BattleAnim_HeldItemTrigger
	banim BattleAnim_IllusionBreak

BattleAnim_0:
BattleAnim_MirrorMove:
	anim_ret

BattleAnim_GigaHammer:
; SameBoy reference: two gray metallic sweeps, a held wind-up, two pale
; impact stars with a brief inverted flash, then rocks bursting outward.
	anim_3gfx ANIM_GFX_REFLECT, ANIM_GFX_ROCKS, ANIM_GFX_HIT
	anim_obp0 $e4
	anim_call BattleAnim_TargetObj_1Row
	anim_call BattleAnim_MetalClaw_branch_cbc43
	anim_call BattleAnim_ShowMon_0
	anim_wait 46
	anim_resetobp0
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $3, $4
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_HIT, 128, 64, $0
	anim_wait 6
	anim_obj ANIM_OBJ_HIT_BIG, 128, 52, $0
	anim_wait 6
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_ROCK_SMASH, 128, 64, $28
	anim_obj ANIM_OBJ_ROCK_SMASH, 128, 64, $5c
	anim_obj ANIM_OBJ_ROCK_SMASH, 128, 64, $10
	anim_obj ANIM_OBJ_ROCK_SMASH, 128, 64, $e8
	anim_obj ANIM_OBJ_ROCK_SMASH, 128, 64, $9c
	anim_obj ANIM_OBJ_ROCK_SMASH, 128, 64, $d0
	anim_wait 22
	anim_ret

BattleAnim_DisarmingVoice:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_BRIGHT_PINK
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_RED
	anim_bgeffect ANIM_BG_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $4, $0
	anim_2gfx ANIM_GFX_HEARTS, ANIM_GFX_PSYCHIC
	anim_battlergfx_2row
.loop
	anim_sound 0, 0, SFX_ATTRACT
	anim_obj ANIM_OBJ_SHOOTING_HEART, 64, 88, $4
	anim_wait 6
	anim_obj ANIM_OBJ_SHOOTING_HEART, 64, 80, $4
	anim_obj ANIM_OBJ_WAVE, 64, 88, $2
	anim_wait 6
	anim_obj ANIM_OBJ_SHOOTING_HEART, 64, 96, $4
	anim_wait 6
	anim_loop 3, .loop
	anim_wait 16
	anim_bgeffect ANIM_BG_BATTLEROBJ_1ROW, $0, $1, $0
	anim_wait 6
	anim_bgeffect ANIM_BG_VIBRATE_MON, $0, $0, $0
	anim_wait 32
	anim_call BattleAnim_ShowMon_1
	anim_ret

BattleAnim_DrainingKiss:
	anim_3gfx ANIM_GFX_OBJECTS, ANIM_GFX_CHARGE, ANIM_GFX_SHINE
	anim_setobjpal PAL_BATTLE_OB_GREEN, PAL_BTLCUSTOM_BRIGHT_PINK
	anim_sound 0, 1, SFX_SWEET_KISS
	anim_obj ANIM_OBJ_HEART, 120, 40, $0
	anim_wait 8
.loop
	anim_sound 0, 1, SFX_SWEET_KISS_2
	anim_obj ANIM_OBJ_ABSORB, 128, 48, $2
	anim_wait 5
	anim_sound 0, 1, SFX_SWEET_KISS_2
	anim_obj ANIM_OBJ_ABSORB, 136, 64, $3
	anim_wait 5
	anim_sound 0, 1, SFX_SWEET_KISS_2
	anim_obj ANIM_OBJ_ABSORB, 136, 32, $4
	anim_wait 5
	anim_loop 5, .loop
	anim_wait 32
	anim_bgeffect ANIM_BG_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $0, $0
; BattleAnimSub_Glimmer lives in "Move Animations 2" (another bank); anim_jump
; cannot cross banks, so the glimmer is inlined here (same fix as _PC4 copies).
	anim_sound 0, 0, SFX_METRONOME
	anim_obj ANIM_OBJ_GLIMMER,   5, 4,   8, 0, $0
	anim_wait 5
	anim_obj ANIM_OBJ_GLIMMER,   3, 0,  12, 0, $0
	anim_wait 5
	anim_obj ANIM_OBJ_GLIMMER,   7, 0,  13, 0, $0
	anim_wait 21
	anim_ret

BattleAnim_SpiritBreak:
; Psychic shockwave then crushing bite-like strike (spirit shattered)
	anim_3gfx ANIM_GFX_PSYCHIC, ANIM_GFX_CUT, ANIM_GFX_HIT
	anim_bgp $1b
	anim_obp0 $c0
	anim_bgeffect ANIM_BG_ALTERNATE_HUES, $0, $2, $0
	anim_bgeffect ANIM_BG_PSYCHIC, $0, $0, $0
	anim_sound 6, 2, SFX_PSYCHIC
	anim_obj ANIM_OBJ_WAVE, 80, 88, $2
	anim_wait 8
	anim_sound 6, 2, SFX_PSYCHIC
	anim_obj ANIM_OBJ_WAVE, 72, 92, $2
	anim_wait 8
	anim_sound 6, 2, SFX_PSYCHIC
	anim_obj ANIM_OBJ_WAVE, 88, 84, $2
	anim_wait 32
	anim_incbgeffect ANIM_BG_PSYCHIC
	anim_sound 0, 1, SFX_BITE
	anim_obj ANIM_OBJ_BITE, 136, 56, $a8
	anim_obj ANIM_OBJ_BITE, 136, 56, $28
	anim_wait 8
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj ANIM_OBJ_00, 136, 52, $18
	anim_wait 16
	anim_ret

BattleAnim_BitterBlade:
; Quick Attack–style vanish, slashes + foot embers + hit, user returns
	anim_3gfx ANIM_GFX_CUT, ANIM_GFX_FIRE, ANIM_GFX_HIT
	anim_bgp $1b
	anim_obp0 $c0
	anim_sound 0, 0, SFX_MENU
	anim_bgeffect ANIM_BG_HIDE_MON, $0, $1, $0
	anim_wait 12
	anim_sound 0, 1, SFX_CUT
	anim_obj ANIM_OBJ_3A, 152, 40, $0
	anim_wait 6
	anim_sound 0, 1, SFX_CUT
	anim_obj ANIM_OBJ_3A, 144, 36, $0
	anim_wait 10
; Ember-like cascade along the bottom (same layout as BattleAnim_Ember on foe)
	anim_sound 0, 1, SFX_EMBER
	anim_obj ANIM_OBJ_EMBER, 120, 68, $30
	anim_obj ANIM_OBJ_EMBER, 132, 68, $30
	anim_obj ANIM_OBJ_EMBER, 144, 68, $30
	anim_wait 10
	anim_sound 0, 1, SFX_EMBER
	anim_obj ANIM_OBJ_EMBER, 114, 72, $30
	anim_obj ANIM_OBJ_EMBER, 126, 74, $30
	anim_obj ANIM_OBJ_EMBER, 138, 72, $30
	anim_wait 10
	anim_sound 0, 1, SFX_EMBER
	anim_obj ANIM_OBJ_EMBER, 120, 76, $30
	anim_obj ANIM_OBJ_EMBER, 132, 76, $30
	anim_obj ANIM_OBJ_EMBER, 144, 76, $30
	anim_wait 12
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj ANIM_OBJ_01, 136, 50, $0
	anim_wait 16
	anim_bgeffect ANIM_BG_SHOW_MON, $0, $1, $0
	anim_wait 12
	anim_resetobp0
	anim_ret

BattleAnim_TripleAxel:
; Hits 1-2: icy kick. Hit 3: icy kick with the Ice Punch burst.
	anim_2gfx ANIM_GFX_ICE, ANIM_GFX_HIT
	anim_if_param_equal $1, BattleAnim_TripleAxel_branch_a
	anim_if_param_equal $2, BattleAnim_TripleAxel_branch_b
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_07, 136, 56, $0
	anim_wait 6
	anim_sound 6, 2, SFX_SHINE
	anim_obj ANIM_OBJ_12, 136, 56, $0
	anim_wait 6
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj ANIM_OBJ_01, 136, 56, $0
	anim_wait 8
	anim_ret

BattleAnim_TripleAxel_branch_a:
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_07, 136, 56, $0
	anim_wait 6
	anim_sound 6, 2, SFX_SHINE
	anim_obj ANIM_OBJ_12, 136, 56, $0
	anim_wait 6
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj ANIM_OBJ_01, 136, 56, $0
	anim_wait 8
	anim_ret

BattleAnim_TripleAxel_branch_b:
; Final hit: kick, then full Ice Punch ice burst, then slam.
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_07, 136, 56, $0
	anim_wait 8
	anim_call BattleAnim_IcePunch_branch_cbbdf
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj ANIM_OBJ_01, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_StruggleBug:
; Powder cloud rush + tremor, light finish hit (weak Bug special)
	anim_3gfx ANIM_GFX_POWDER, ANIM_GFX_NOISE, ANIM_GFX_HIT
	anim_bgeffect ANIM_BG_ALTERNATE_HUES, $0, $2, $0
	anim_sound 0, 1, SFX_MENU
	anim_obj ANIM_OBJ_POWDER, 96, 84, $11
	anim_wait 4
	anim_sound 0, 1, SFX_MENU
	anim_obj ANIM_OBJ_POWDER, 104, 80, $13
	anim_wait 4
	anim_sound 0, 1, SFX_MENU
	anim_obj ANIM_OBJ_POWDER, 112, 76, $14
	anim_wait 4
	anim_sound 0, 1, SFX_MENU
	anim_obj ANIM_OBJ_POWDER, 120, 72, $12
	anim_wait 12
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj ANIM_OBJ_01, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_Accelrock:
; Priority dash like Aqua Jet, stone shards on impact
	anim_3gfx ANIM_GFX_SPEED, ANIM_GFX_ROCKS, ANIM_GFX_HIT
	anim_sound 0, 0, SFX_MENU
	anim_bgeffect ANIM_BG_HIDE_MON, $0, $1, $0
	anim_obj ANIM_OBJ_SPEED_LINE, 24, 88, $2
	anim_obj ANIM_OBJ_SPEED_LINE, 32, 88, $1
	anim_obj ANIM_OBJ_SPEED_LINE, 40, 88, $0
	anim_obj ANIM_OBJ_SPEED_LINE, 48, 88, $80
	anim_obj ANIM_OBJ_SPEED_LINE, 56, 88, $81
	anim_obj ANIM_OBJ_SPEED_LINE, 64, 88, $82
	anim_wait 12
	anim_sound 0, 1, SFX_STRENGTH
	anim_obj ANIM_OBJ_SMALL_ROCK, 104, 80, $35
	anim_wait 4
	anim_sound 0, 1, SFX_STRENGTH
	anim_obj ANIM_OBJ_SMALL_ROCK, 96, 76, $40
	anim_wait 4
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj ANIM_OBJ_01, 136, 56, $0
	anim_wait 8
	anim_bgeffect ANIM_BG_SHOW_MON, $0, $1, $0
	anim_wait 16
	anim_ret

BattleAnim_SweetScent2:
	anim_2gfx ANIM_GFX_FLOWER, ANIM_GFX_MISC
	anim_obj ANIM_OBJ_FLOWER, 64, 96, $2
	anim_wait 2
	anim_obj ANIM_OBJ_FLOWER, 64, 80, $2
	anim_wait 64
	anim_obj ANIM_OBJ_COTTON, 136, 40, $15
	anim_obj ANIM_OBJ_COTTON, 136, 40, $2a
	anim_obj ANIM_OBJ_COTTON, 136, 40, $3f
	anim_bgeffect ANIM_BG_06, $0, $2, $0
	anim_wait 128
	anim_ret

; SAFARI ZONE: the player tosses BAIT or a ROCK at the wild #MON
; (Red/Blue's BAIT_ANIM / ROCK_ANIM).
BattleAnim_SafariBait:
	anim_1gfx ANIM_GFX_BERRY
	anim_sound 6, 2, SFX_THROW_BALL
	anim_obj ANIM_OBJ_SAFARI_BAIT, 64, 92, $20
	anim_wait 40
	anim_ret

BattleAnim_SafariRock:
	anim_2gfx ANIM_GFX_ROCKS, ANIM_GFX_HIT
	anim_sound 6, 2, SFX_THROW_BALL
	anim_obj ANIM_OBJ_SAFARI_ROCK, 64, 92, $20
	anim_wait 36
	anim_sound 0, 1, SFX_TACKLE
	anim_obj ANIM_OBJ_01, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_ThrowPokeBall:
	anim_if_param_equal NO_ITEM, .TheTrainerBlockedTheBall
	anim_if_param_equal MASTER_BALL, .MasterBall
	anim_if_param_equal ULTRA_BALL, .UltraBall
	anim_if_param_equal GREAT_BALL, .GreatBall
	; any other ball
	anim_2gfx ANIM_GFX_POKE_BALL, ANIM_GFX_SMOKE
	anim_sound 6, 2, SFX_THROW_BALL
	anim_obj ANIM_OBJ_POKE_BALL, 68, 92, $40
	anim_wait 36
	anim_obj ANIM_OBJ_POKE_BALL, 136, 65, $0
	anim_setobj $2, $7
	anim_wait 16
	anim_sound 0, 1, SFX_BALL_POOF
	anim_obj ANIM_OBJ_BALL_POOF, 136, 64, $10
	anim_wait 16
	anim_jump .Shake

.TheTrainerBlockedTheBall:
	anim_2gfx ANIM_GFX_POKE_BALL, ANIM_GFX_HIT
	anim_sound 6, 2, SFX_THROW_BALL
	anim_obj ANIM_OBJ_POKE_BALL_BLOCKED, 64, 92, $20
	anim_wait 20
	anim_obj ANIM_OBJ_01, 112, 40, $0
	anim_wait 32
	anim_ret

.UltraBall:
	anim_2gfx ANIM_GFX_POKE_BALL, ANIM_GFX_SMOKE
	anim_sound 6, 2, SFX_THROW_BALL
	anim_obj ANIM_OBJ_POKE_BALL, 68, 92, $40
	anim_wait 36
	anim_obj ANIM_OBJ_POKE_BALL, 136, 65, $0
	anim_setobj $2, $7
	anim_wait 16
	anim_sound 0, 1, SFX_BALL_POOF
	anim_obj ANIM_OBJ_BALL_POOF, 136, 64, $10
	anim_wait 16
	anim_jump .Shake

.GreatBall:
	anim_2gfx ANIM_GFX_POKE_BALL, ANIM_GFX_SMOKE
	anim_sound 6, 2, SFX_THROW_BALL
	anim_obj ANIM_OBJ_POKE_BALL, 68, 92, $40
	anim_wait 36
	anim_obj ANIM_OBJ_POKE_BALL, 136, 65, $0
	anim_setobj $2, $7
	anim_wait 16
	anim_sound 0, 1, SFX_BALL_POOF
	anim_obj ANIM_OBJ_BALL_POOF, 136, 64, $10
	anim_wait 16
	anim_jump .Shake

.MasterBall:
	anim_3gfx ANIM_GFX_POKE_BALL, ANIM_GFX_SMOKE, ANIM_GFX_SPEED
	anim_sound 6, 2, SFX_THROW_BALL
	anim_obj ANIM_OBJ_POKE_BALL, 64, 92, $20
	anim_wait 36
	anim_obj ANIM_OBJ_POKE_BALL, 136, 65, $0
	anim_setobj $2, $7
	anim_wait 16
	anim_sound 0, 1, SFX_BALL_POOF
	anim_obj ANIM_OBJ_BALL_POOF, 136, 64, $10
	anim_wait 24
	anim_sound 0, 1, SFX_MASTER_BALL
	anim_obj ANIM_OBJ_MASTER_BALL_SPARKLE, 136, 56, $30
	anim_obj ANIM_OBJ_MASTER_BALL_SPARKLE, 136, 56, $31
	anim_obj ANIM_OBJ_MASTER_BALL_SPARKLE, 136, 56, $32
	anim_obj ANIM_OBJ_MASTER_BALL_SPARKLE, 136, 56, $33
	anim_obj ANIM_OBJ_MASTER_BALL_SPARKLE, 136, 56, $34
	anim_obj ANIM_OBJ_MASTER_BALL_SPARKLE, 136, 56, $35
	anim_obj ANIM_OBJ_MASTER_BALL_SPARKLE, 136, 56, $36
	anim_obj ANIM_OBJ_MASTER_BALL_SPARKLE, 136, 56, $37
	anim_wait 64
.Shake:
	anim_bgeffect ANIM_BG_RETURN_MON, $0, $0, $0
	anim_wait 8
	anim_incobj 2
	anim_wait 16
	anim_sound 0, 1, SFX_CHANGE_DEX_MODE
	anim_incobj 1
	anim_wait 32
	anim_sound 0, 1, SFX_BALL_BOUNCE
	anim_wait 32
	anim_wait 32
	anim_wait 32
	anim_wait 8
	anim_setvar $0
.Loop:
	anim_wait 48
	anim_checkpokeball
	anim_if_var_equal $1, .Click
	anim_if_var_equal $2, .BreakFree
	anim_incobj 1
	anim_sound 0, 1, SFX_BALL_WOBBLE
	anim_jump .Loop

.Click:
	anim_keepsprites
	anim_ret

.BreakFree:
	anim_setobj $1, $b
	anim_sound 0, 1, SFX_BALL_POOF
	anim_obj ANIM_OBJ_BALL_POOF, 136, 64, $10
	anim_wait 2
	anim_bgeffect ANIM_BG_ENTER_MON, $0, $0, $0
	anim_wait 32
	anim_ret

BattleAnim_SendOutMon:
	anim_if_param_equal $0, .Normal
	anim_if_param_equal $1, .Shiny
	anim_if_param_equal $2, .Unknown
	anim_1gfx ANIM_GFX_SMOKE
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect ANIM_BG_2B, $0, $1, $0
	anim_sound 0, 0, SFX_BALL_POOF
	anim_obj ANIM_OBJ_1B, 48, 96, $0
	anim_bgeffect ANIM_BG_ENTER_MON, $0, $1, $0
	anim_wait 128
	anim_wait 4
	anim_call BattleAnim_ShowMon_0
	anim_ret

.Unknown:
	anim_1gfx ANIM_GFX_SMOKE
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect ANIM_BG_2A, $0, $1, $0
	anim_wait 1
	anim_bgeffect ANIM_BG_SHOW_MON, $0, $1, $0
	anim_wait 4
	anim_sound 0, 0, SFX_BALL_POOF
	anim_obj ANIM_OBJ_1B, 48, 96, $0
	anim_incbgeffect ANIM_BG_2A
	anim_wait 96
	anim_incbgeffect ANIM_BG_2A
	anim_call BattleAnim_ShowMon_0
	anim_ret

.Shiny:
; anim_wait includes its command tick: 3 gives four frames between sparkles.
	anim_1gfx ANIM_GFX_SPEED
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $4, $3
	anim_bgeffect ANIM_BG_06, $0, $2, $0
	anim_sound 0, 0, SFX_SHINE
	anim_obj ANIM_OBJ_SHINY_ENTRANCE, 48, 96, $0
	anim_wait 3
	anim_sound 0, 0, SFX_SHINE
	anim_obj ANIM_OBJ_SHINY_ENTRANCE, 48, 96, $8
	anim_wait 3
	anim_sound 0, 0, SFX_SHINE
	anim_obj ANIM_OBJ_SHINY_ENTRANCE, 48, 96, $10
	anim_wait 3
	anim_sound 0, 0, SFX_SHINE
	anim_obj ANIM_OBJ_SHINY_ENTRANCE, 48, 96, $18
	anim_wait 3
	anim_sound 0, 0, SFX_SHINE
	anim_obj ANIM_OBJ_SHINY_ENTRANCE, 48, 96, $20
	anim_wait 3
	anim_sound 0, 0, SFX_SHINE
	anim_obj ANIM_OBJ_SHINY_ENTRANCE, 48, 96, $28
	anim_wait 3
	anim_sound 0, 0, SFX_SHINE
	anim_obj ANIM_OBJ_SHINY_ENTRANCE, 48, 96, $30
	anim_wait 3
	anim_sound 0, 0, SFX_SHINE
	anim_obj ANIM_OBJ_SHINY_ENTRANCE, 48, 96, $38
	anim_wait 16
	anim_ret

.Normal:
	anim_2gfx ANIM_GFX_POKE_BALL, ANIM_GFX_SMOKE
	anim_sound 6, 2, SFX_THROW_BALL
	anim_obj ANIM_OBJ_SEND_OUT_POKE_BALL, 16, 110, $0
	anim_wait 14
	anim_setobj $1, $b
	anim_sound 0, 0, SFX_BALL_POOF
	anim_obj ANIM_OBJ_BALL_POOF, 44, 96, $0
	anim_wait 4
	anim_bgeffect ANIM_BG_ENTER_MON, $0, $1, $0
	anim_wait 32
	anim_ret

BattleAnim_ReturnMon:
	anim_sound 0, 0, SFX_BALL_POOF
BattleAnim_BatonPass_branch_c9486:
	anim_bgeffect ANIM_BG_RETURN_MON, $0, $1, $0
	anim_wait 32
	anim_ret

BattleAnim_Confused:
	anim_1gfx ANIM_GFX_STATUS
	anim_sound 0, 0, SFX_KINESIS
	anim_obj ANIM_OBJ_CHICK, 44, 56, $15
	anim_obj ANIM_OBJ_CHICK, 44, 56, $aa
	anim_obj ANIM_OBJ_CHICK, 44, 56, $bf
	anim_wait 96
	anim_ret

BattleAnim_Slp:
	anim_1gfx ANIM_GFX_STATUS
	anim_sound 0, 0, SFX_TAIL_WHIP
.loop
	anim_obj ANIM_OBJ_ASLEEP, 64, 80, $0
	anim_wait 40
	anim_loop 3, .loop
	anim_wait 32
	anim_ret

BattleAnim_Brn:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_1gfx ANIM_GFX_FIRE
.loop
	anim_sound 0, 0, SFX_BURN
	anim_obj ANIM_OBJ_BURNED, 56, 88, $10
	anim_wait 4
	anim_loop 3, .loop
	anim_wait 6
	anim_ret

BattleAnim_Psn:
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_1gfx ANIM_GFX_POISON
	anim_sound 0, 0, SFX_POISON
	anim_obj ANIM_OBJ_SKULL, 64, 56, $0
	anim_wait 8
	anim_sound 0, 0, SFX_POISON
	anim_obj ANIM_OBJ_SKULL, 48, 56, $0
	anim_wait 8
	anim_ret

BattleAnim_Frz:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_ICE
	anim_1gfx ANIM_GFX_ICE
	anim_obj ANIM_OBJ_FROZEN, 48, 112, $0
	anim_sound 0, 0, SFX_SHINE
	anim_wait 16
	anim_sound 0, 0, SFX_SHINE
	anim_wait 16
	anim_ret

BattleAnim_Par:
	anim_1gfx ANIM_GFX_STATUS
	anim_bgeffect ANIM_BG_CYCLE_OBPALS_GRAY_AND_YELLOW, $0, $2, $0
	anim_sound 0, 0, SFX_ZAP_CANNON
	anim_obj ANIM_OBJ_PARALYZED, 20, 90, $42
	anim_obj ANIM_OBJ_PARALYZED, 76, 90, $c2
	anim_wait 32
	anim_ret

BattleAnim_InLove:
	anim_1gfx ANIM_GFX_OBJECTS
	anim_sound 0, 0, SFX_LICK
	anim_obj ANIM_OBJ_HEART, 64, 76, $0
	anim_wait 32
	anim_sound 0, 0, SFX_LICK
	anim_obj ANIM_OBJ_HEART, 36, 72, $0
	anim_wait 32
	anim_ret

BattleAnim_Hail:
BattleAnim_InHail:
	anim_1gfx ANIM_GFX_ICE
	anim_bgeffect ANIM_BG_WHITE_HUES, $0, $8, $0
	anim_obj ANIM_OBJ_HAIL, 88, 0, $0
	anim_wait 8
	anim_obj ANIM_OBJ_HAIL, 72, 0, $1
	anim_wait 8
	anim_obj ANIM_OBJ_HAIL, 56, 0, $2
.loop
	anim_sound 0, 1, SFX_SHINE
	anim_wait 8
	anim_loop 8, .loop
	anim_wait 8
	anim_ret

BattleAnim_InNightmare:
	anim_1gfx ANIM_GFX_ANGELS
	anim_sound 0, 0, SFX_BUBBLEBEAM
	anim_obj ANIM_OBJ_IN_NIGHTMARE, 68, 80, $0
	anim_wait 40
	anim_ret

BattleAnim_InWhirlpool:
	anim_1gfx ANIM_GFX_WIND
	anim_bgeffect ANIM_BG_WHIRLPOOL, $0, $0, $0
	anim_sound 0, 1, SFX_SURF
.loop
	anim_obj ANIM_OBJ_GUST, 132, 72, $0
	anim_wait 6
	anim_loop 6, .loop
	anim_incbgeffect ANIM_BG_WHIRLPOOL
	anim_wait 1
	anim_ret

BattleAnim_HitConfusion:
	anim_1gfx ANIM_GFX_HIT
	anim_sound 0, 0, SFX_POUND
	anim_obj ANIM_OBJ_04, 44, 96, $0
	anim_wait 16
	anim_ret

BattleAnim_Miss:
	anim_ret

BattleAnim_EnemyDamage:
.loop
	anim_bgeffect ANIM_BG_HIDE_MON, $0, $0, $0
	anim_wait 5
	anim_bgeffect ANIM_BG_SHOW_MON, $0, $0, $0
	anim_wait 5
	anim_loop 3, .loop
	anim_ret

BattleAnim_EnemyStatDown:
	anim_call BattleAnim_UserObj_1Row
	anim_bgeffect ANIM_BG_VIBRATE_MON, $0, $0, $0
	anim_wait 40
	anim_call BattleAnim_ShowMon_1
	anim_wait 1
	anim_ret

BattleAnim_PlayerStatDown:
	anim_call BattleAnim_UserObj_1Row
	anim_bgeffect ANIM_BG_WOBBLE_PLAYER, $0, $0, $0
	anim_wait 40
	anim_call BattleAnim_ShowMon_1
	anim_wait 1
	anim_ret

BattleAnim_PlayerDamage:
	anim_bgeffect ANIM_BG_20, $20, $2, $20
	anim_wait 40
	anim_ret

BattleAnim_Wobble:
	anim_bgeffect ANIM_BG_35, $0, $0, $0
	anim_wait 40
	anim_ret

BattleAnim_Shake:
	anim_bgeffect ANIM_BG_1F, $20, $2, $40
	anim_wait 40
	anim_ret

BattleAnim_Pound:
	anim_1gfx ANIM_GFX_HIT
	anim_sound 0, 1, SFX_POUND
	anim_obj ANIM_OBJ_08, 136, 56, $0
	anim_wait 6
	anim_obj ANIM_OBJ_01, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_CometPunch:
	anim_1gfx ANIM_GFX_HIT
	anim_if_param_equal $1, BattleAnim_CometPunch_branch_c9641
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj ANIM_OBJ_06, 144, 48, $0
	anim_wait 6
	anim_obj ANIM_OBJ_01, 144, 48, $0
	anim_wait 8
	anim_ret

BattleAnim_CometPunch_branch_c9641:
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj ANIM_OBJ_06, 120, 64, $0
	anim_wait 6
	anim_obj ANIM_OBJ_01, 120, 64, $0
	anim_wait 8
	anim_ret

BattleAnim_Bide_branch_c9651:
BattleAnim_MegaPunch:
	anim_1gfx ANIM_GFX_HIT
	anim_bgeffect ANIM_BG_1F, $40, $2, $0
	anim_wait 48
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $8, $3
.loop
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj ANIM_OBJ_06, 136, 56, $0
	anim_obj ANIM_OBJ_00, 136, 56, $0
	anim_wait 6
	anim_obj ANIM_OBJ_06, 136, 56, $0
	anim_wait 6
	anim_loop 3, .loop
	anim_ret

BattleAnim_JumpKick:
	anim_1gfx ANIM_GFX_HIT
	anim_if_param_equal $1, BattleAnim_JumpKick_branch_c96f1
	anim_sound 0, 1, SFX_JUMP_KICK
	anim_obj ANIM_OBJ_07, 112, 72, $0
	anim_obj ANIM_OBJ_07, 100, 60, $0
	anim_setobj $1, $2
	anim_setobj $2, $2
	anim_wait 24
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_04, 136, 48, $0
	anim_wait 16
	anim_ret

BattleAnim_JumpKick_branch_c96f1:
	anim_wait 8
	anim_sound 0, 0, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_04, 44, 88, $0
	anim_wait 16
	anim_ret

BattleAnim_HiJumpKick:
	anim_1gfx ANIM_GFX_HIT
	anim_bgeffect ANIM_BG_1F, $40, $2, $0
	anim_if_param_equal $1, BattleAnim_HiJumpKick_branch_c971e
	anim_wait 32
	anim_sound 0, 1, SFX_JUMP_KICK
	anim_obj ANIM_OBJ_07, 112, 72, $0
	anim_setobj $1, $2
	anim_wait 16
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_04, 136, 48, $0
	anim_wait 16
	anim_ret

BattleAnim_HiJumpKick_branch_c971e:
	anim_wait 16
	anim_sound 0, 0, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_04, 44, 88, $0
	anim_wait 16
	anim_ret

BattleAnim_RollingKick:
	anim_1gfx ANIM_GFX_HIT
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_07, 112, 56, $0
	anim_setobj $1, $3
	anim_wait 12
	anim_obj ANIM_OBJ_01, 136, 48, $0
	anim_wait 16
	anim_ret

BattleAnim_MegaKick:
	anim_1gfx ANIM_GFX_HIT
	anim_bgeffect ANIM_BG_1F, $40, $2, $0
	anim_wait 67
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $8, $3
.loop
	anim_sound 0, 1, SFX_MEGA_KICK
	anim_obj ANIM_OBJ_07, 136, 56, $0
	anim_obj ANIM_OBJ_00, 136, 56, $0
	anim_wait 6
	anim_obj ANIM_OBJ_07, 136, 56, $0
	anim_wait 6
	anim_loop 3, .loop
	anim_ret

BattleAnim_Bubble:
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_BUBBLE
	anim_1gfx ANIM_GFX_BUBBLE
	anim_sound 32, 2, SFX_WATER_GUN
	anim_obj ANIM_OBJ_BUBBLE, 64, 92, $c1
	anim_wait 6
	anim_sound 32, 2, SFX_WATER_GUN
	anim_obj ANIM_OBJ_BUBBLE, 64, 92, $e1
	anim_wait 6
	anim_sound 32, 2, SFX_WATER_GUN
	anim_obj ANIM_OBJ_BUBBLE, 64, 92, $d1
	anim_wait 128
	anim_wait 32
	anim_ret

BattleAnim_RazorWind:
	anim_if_param_equal $1, BattleAnim_RazorWind_branch_c9fb5
	anim_1gfx ANIM_GFX_WHIP
	anim_bgeffect ANIM_BG_06, $0, $1, $0
.loop
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $4, $2
	anim_sound 0, 1, SFX_RAZOR_WIND
	anim_obj ANIM_OBJ_42, 152, 40, $3
	anim_wait 4
	anim_sound 0, 1, SFX_RAZOR_WIND
	anim_obj ANIM_OBJ_42, 136, 56, $3
	anim_wait 4
	anim_sound 0, 1, SFX_RAZOR_WIND
	anim_obj ANIM_OBJ_42, 152, 64, $3
	anim_wait 4
	anim_sound 0, 1, SFX_RAZOR_WIND
	anim_obj ANIM_OBJ_41, 120, 40, $83
	anim_wait 4
	anim_sound 0, 1, SFX_RAZOR_WIND
	anim_obj ANIM_OBJ_41, 120, 64, $83
	anim_wait 4
	anim_loop 3, .loop
	anim_wait 24
	anim_ret

BattleAnim_Selfdestruct:
	anim_1gfx ANIM_GFX_EXPLOSION
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $8, $24
	anim_if_param_equal $1, .loop
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_call BattleAnim_Selfdestruct_branch_cbb8f
	anim_wait 16
	anim_ret

.loop
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_call BattleAnim_Selfdestruct_branch_cbb62
	anim_wait 5
	anim_bgeffect ANIM_BG_HIDE_MON, $0, $1, $0
	anim_loop 2, .loop
	anim_wait 16
	anim_ret

BattleAnim_Vicegrip:
	anim_1gfx ANIM_GFX_CUT
	anim_sound 0, 1, SFX_VICEGRIP
	anim_obj ANIM_OBJ_37, 152, 40, $0
	anim_obj ANIM_OBJ_39, 120, 72, $0
	anim_wait 32
	anim_ret

BattleAnim_FurySwipes:
	anim_1gfx ANIM_GFX_CUT
	anim_if_param_equal $1, BattleAnim_FurySwipes_branch_c9dd9
	anim_sound 0, 1, SFX_SCRATCH
	anim_obj ANIM_OBJ_37, 144, 48, $0
	anim_obj ANIM_OBJ_37, 140, 44, $0
	anim_obj ANIM_OBJ_37, 136, 40, $0
	anim_sound 0, 1, SFX_SCRATCH
	anim_wait 32
	anim_ret

BattleAnim_FurySwipes_branch_c9dd9:
	anim_sound 0, 1, SFX_SCRATCH
	anim_obj ANIM_OBJ_38, 120, 48, $0
	anim_obj ANIM_OBJ_38, 124, 44, $0
	anim_obj ANIM_OBJ_38, 128, 40, $0
	anim_sound 0, 1, SFX_SCRATCH
	anim_wait 32
	anim_ret

BattleAnim_Clamp:
	anim_2gfx ANIM_GFX_CUT, ANIM_GFX_HIT
	anim_obj ANIM_OBJ_CLAMP, 136, 56, $a0
	anim_obj ANIM_OBJ_CLAMP, 136, 56, $20
	anim_wait 16
	anim_sound 0, 1, SFX_BITE
	anim_obj ANIM_OBJ_01, 144, 48, $18
	anim_wait 32
	anim_sound 0, 1, SFX_BITE
	anim_obj ANIM_OBJ_01, 128, 64, $18
	anim_wait 16
	anim_ret

BattleAnim_DoubleTeam:
	anim_call BattleAnim_TargetObj_2Row
	anim_sound 0, 0, SFX_PSYBEAM
	anim_bgeffect ANIM_BG_DOUBLE_TEAM, $0, $1, $0
	anim_wait 96
	anim_incbgeffect ANIM_BG_DOUBLE_TEAM
	anim_wait 24
	anim_incbgeffect ANIM_BG_DOUBLE_TEAM
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_EggBomb:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_2gfx ANIM_GFX_EGG, ANIM_GFX_EXPLOSION
	anim_sound 0, 0, SFX_SWITCH_POKEMON
	anim_obj ANIM_OBJ_EGG, 44, 104, $1
	anim_wait 128
	anim_wait 96
	anim_incobj 1
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $8, $3
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_18, 128, 64, $0
	anim_wait 8
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_18, 144, 68, $0
	anim_wait 8
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_18, 136, 72, $0
	anim_wait 24
	anim_ret

BattleAnim_Softboiled:
	anim_2gfx ANIM_GFX_EGG, ANIM_GFX_BUBBLE
	anim_call BattleAnim_TargetObj_1Row
	anim_sound 0, 0, SFX_SWITCH_POKEMON
	anim_obj ANIM_OBJ_EGG, 44, 104, $6
	anim_wait 128
	anim_incobj 2
	anim_obj ANIM_OBJ_EGG, 76, 104, $b
	anim_wait 16
	anim_bgeffect ANIM_BG_18, $0, $1, $40
	anim_sound 0, 0, SFX_METRONOME
.loop
	anim_obj ANIM_OBJ_RECOVER, 44, 88, $20
	anim_wait 8
	anim_loop 8, .loop
	anim_wait 128
	anim_incbgeffect ANIM_BG_18
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_FocusEnergy:
BattleAnim_RazorWind_branch_c9fb5:
BattleAnim_SkullBash_branch_c9fb5:
BattleAnim_SkyAttack_branch_c9fb5:
	anim_1gfx ANIM_GFX_SPEED
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect ANIM_BG_16, $0, $1, $40
	anim_bgeffect ANIM_BG_06, $0, $2, $0
.loop
	anim_sound 0, 0, SFX_SWORDS_DANCE
	anim_obj ANIM_OBJ_47, 44, 108, $6
	anim_wait 2
	anim_obj ANIM_OBJ_47, 36, 108, $6
	anim_wait 2
	anim_obj ANIM_OBJ_47, 52, 108, $8
	anim_wait 2
	anim_obj ANIM_OBJ_47, 28, 108, $8
	anim_wait 2
	anim_obj ANIM_OBJ_47, 60, 108, $6
	anim_wait 2
	anim_obj ANIM_OBJ_47, 20, 108, $8
	anim_wait 2
	anim_obj ANIM_OBJ_47, 68, 108, $8
	anim_wait 2
	anim_loop 3, .loop
	anim_wait 8
	anim_incbgeffect ANIM_BG_16
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_Bide:
	anim_if_param_equal $0, BattleAnim_Bide_branch_c9651
	anim_1gfx ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_1Row
	anim_sound 0, 0, SFX_ESCAPE_ROPE
	anim_bgeffect ANIM_BG_1A, $0, $1, $20
	anim_wait 72
	anim_incbgeffect ANIM_BG_1A
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_Bind:
	anim_1gfx ANIM_GFX_ROPE
	anim_sound 0, 1, SFX_BIND
	anim_obj ANIM_OBJ_48, 132, 64, $0
	anim_wait 8
	anim_obj ANIM_OBJ_49, 132, 56, $0
	anim_wait 8
	anim_obj ANIM_OBJ_48, 132, 48, $0
	anim_wait 64
	anim_sound 0, 1, SFX_BIND
	anim_incobj 1
	anim_incobj 2
	anim_incobj 3
	anim_wait 96
	anim_ret

BattleAnim_Confusion:
	anim_1gfx ANIM_GFX_HIT
	anim_call BattleAnim_UserObj_2Row
	anim_sound 0, 1, SFX_PSYCHIC
	anim_bgeffect ANIM_BG_NIGHT_SHADE, $0, $0, $8
	anim_wait 128
	anim_incbgeffect ANIM_BG_NIGHT_SHADE
	anim_call BattleAnim_ShowMon_1
	anim_ret

BattleAnim_Constrict:
	anim_1gfx ANIM_GFX_ROPE
	anim_sound 0, 1, SFX_BIND
	anim_obj ANIM_OBJ_49, 132, 64, $0
	anim_wait 8
	anim_obj ANIM_OBJ_48, 132, 48, $0
	anim_wait 8
	anim_obj ANIM_OBJ_49, 132, 40, $0
	anim_wait 8
	anim_obj ANIM_OBJ_48, 132, 56, $0
	anim_wait 64
	anim_ret

BattleAnim_Fissure:
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $8, $40
	anim_bgeffect ANIM_BG_1F, $60, $4, $0
.loop
	anim_sound 0, 1, SFX_EMBER
	anim_wait 24
	anim_loop 4, .loop
	anim_ret

BattleAnim_AcidArmor:
	anim_purplepal
	anim_1gfx ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect ANIM_BG_ACID_ARMOR, $0, $1, $8
	anim_sound 0, 0, SFX_MEGA_PUNCH
	anim_wait 64
	anim_incbgeffect ANIM_BG_ACID_ARMOR
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_Splash:
	anim_1gfx ANIM_GFX_HIT
	anim_sound 0, 0, SFX_VICEGRIP
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect ANIM_BG_BOUNCE_DOWN, $0, $1, $0
	anim_wait 96
	anim_incbgeffect ANIM_BG_BOUNCE_DOWN
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_SandAttack:
	anim_1gfx ANIM_GFX_SAND
	anim_call BattleAnim_SandAttack_branch_cbc5b
	anim_ret

BattleAnim_Tackle:
	anim_1gfx ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect ANIM_BG_TACKLE, $0, $1, $0
	anim_wait 4
	anim_sound 0, 1, SFX_TACKLE
	anim_obj ANIM_OBJ_00, 136, 48, $0
	anim_wait 8
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_Submission:
	anim_1gfx ANIM_GFX_HIT
	anim_call BattleAnim_UserObj_1Row
	anim_bgeffect ANIM_BG_26, $0, $0, $0
	anim_sound 0, 1, SFX_SUBMISSION
	anim_wait 32
	anim_obj ANIM_OBJ_01, 120, 48, $0
	anim_wait 32
	anim_obj ANIM_OBJ_01, 152, 56, $0
	anim_wait 32
	anim_obj ANIM_OBJ_01, 136, 52, $0
	anim_wait 32
	anim_incbgeffect ANIM_BG_26
	anim_call BattleAnim_ShowMon_1
	anim_ret

BattleAnim_Mist:
	anim_obp0 $54
	anim_1gfx ANIM_GFX_HAZE
	anim_sound 0, 0, SFX_SURF
.loop
	anim_obj ANIM_OBJ_MIST, 48, 56, $0
	anim_wait 8
	anim_loop 10, .loop
	anim_wait 96
	anim_ret

BattleAnim_Smog:
	anim_purplepal
	anim_1gfx ANIM_GFX_HAZE
	anim_sound 0, 1, SFX_BUBBLEBEAM
.loop
	anim_obj ANIM_OBJ_SMOG, 132, 16, $0
	anim_wait 8
	anim_loop 10, .loop
	anim_wait 96
	anim_ret

BattleAnim_PoisonGas:
	anim_purplepal
	anim_1gfx ANIM_GFX_HAZE
	anim_sound 16, 2, SFX_BUBBLEBEAM
.loop
	anim_obj ANIM_OBJ_POISON_GAS, 44, 80, $2
	anim_wait 8
	anim_loop 10, .loop
	anim_wait 128
	anim_ret

BattleAnim_FuryAttack:
	anim_2gfx ANIM_GFX_HORN, ANIM_GFX_HIT
	anim_obj ANIM_OBJ_HORN, 72, 72, $2
	anim_wait 8
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj ANIM_OBJ_04, 128, 40, $0
	anim_wait 8
	anim_obj ANIM_OBJ_HORN, 80, 88, $2
	anim_wait 8
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj ANIM_OBJ_04, 136, 56, $0
	anim_wait 8
	anim_obj ANIM_OBJ_HORN, 76, 80, $2
	anim_wait 8
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj ANIM_OBJ_04, 132, 48, $0
	anim_wait 8
	anim_ret

BattleAnim_HornDrill:
	anim_2gfx ANIM_GFX_HORN, ANIM_GFX_HIT
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $8, $40
	anim_obj ANIM_OBJ_HORN, 72, 80, $3
	anim_wait 8
.loop
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj ANIM_OBJ_00, 132, 40, $0
	anim_wait 8
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj ANIM_OBJ_00, 140, 48, $0
	anim_wait 8
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj ANIM_OBJ_00, 132, 56, $0
	anim_wait 8
	anim_sound 0, 1, SFX_HORN_ATTACK
	anim_obj ANIM_OBJ_00, 124, 48, $0
	anim_wait 8
	anim_loop 3, .loop
	anim_ret

BattleAnim_Twineedle:
	anim_2gfx ANIM_GFX_HORN, ANIM_GFX_HIT
	anim_sound 0, 1, SFX_POISON_STING
	anim_obj ANIM_OBJ_60, 64, 92, $14
	anim_obj ANIM_OBJ_60, 56, 84, $14
	anim_wait 16
	anim_sound 0, 1, SFX_POISON_STING
	anim_obj ANIM_OBJ_05, 136, 56, $0
	anim_obj ANIM_OBJ_05, 128, 48, $0
	anim_wait 16
	anim_ret

BattleAnim_SpikeCannon:
	; This engine's medium horn uses BLUE; Pokeorange's uses YELLOW.
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_GRAY
	anim_2gfx ANIM_GFX_HORN, ANIM_GFX_HIT
	anim_sound 0, 1, SFX_MEGA_PUNCH
.loop
	anim_obj ANIM_OBJ_MEDIUM_HORN, 52, 88, $18
	anim_wait 12
	anim_obj ANIM_OBJ_MEDIUM_HORN, 64, 92, $18
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_04, 130, 50, $0
	anim_wait 12
	anim_obj ANIM_OBJ_MEDIUM_HORN, 56, 84, $18
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_04, 136, 56, $0
	anim_wait 12
	anim_obj ANIM_OBJ_MEDIUM_HORN, 60, 96, $18
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_04, 128, 48, $0
	anim_wait 12
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_04, 137, 57, $0
	anim_wait 16
	anim_ret

BattleAnim_Barrage:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_2gfx ANIM_GFX_EGG, ANIM_GFX_EXPLOSION
	anim_sound 6, 2, SFX_THROW_BALL
	anim_obj ANIM_OBJ_SLUDGE_BOMB, 64, 92, $10
	anim_wait 36
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_18, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_Mimic:
	anim_1gfx ANIM_GFX_SPEED
	anim_obp0 $fc
	anim_sound 63, 3, SFX_LICK
	anim_obj ANIM_OBJ_MIMIC, 132, 44, $0
	anim_obj ANIM_OBJ_MIMIC, 132, 44, $8
	anim_obj ANIM_OBJ_MIMIC, 132, 44, $10
	anim_obj ANIM_OBJ_MIMIC, 132, 44, $18
	anim_obj ANIM_OBJ_MIMIC, 132, 44, $20
	anim_obj ANIM_OBJ_MIMIC, 132, 44, $28
	anim_obj ANIM_OBJ_MIMIC, 132, 44, $30
	anim_obj ANIM_OBJ_MIMIC, 132, 44, $38
	anim_wait 128
	anim_wait 48
	anim_ret

BattleAnim_LovelyKiss:
	anim_2gfx ANIM_GFX_OBJECTS, ANIM_GFX_ANGELS
	anim_bgeffect ANIM_BG_07, $0, $2, $0
	anim_obj ANIM_OBJ_LOVELY_KISS, 152, 40, $0
	anim_wait 32
	anim_sound 0, 1, SFX_LICK
	anim_obj ANIM_OBJ_HEART, 128, 40, $0
	anim_wait 40
	anim_ret

BattleAnim_SkullBash:
	anim_if_param_equal $1, BattleAnim_SkullBash_branch_c9fb5
	anim_1gfx ANIM_GFX_HIT
	anim_bgeffect ANIM_BG_1F, $14, $2, $0
	anim_wait 32
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $8, $3
	anim_bgeffect ANIM_BG_TACKLE, $0, $1, $0
	anim_wait 4
.loop
	anim_sound 0, 1, SFX_HEADBUTT
	anim_obj ANIM_OBJ_01, 136, 56, $0
	anim_wait 8
	anim_loop 3, .loop
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_Guillotine:
	anim_1gfx ANIM_GFX_CUT
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $8, $10
	anim_bgeffect ANIM_BG_1F, $40, $2, $0
	anim_sound 0, 1, SFX_VICEGRIP
	anim_obj ANIM_OBJ_37, 156, 44, $0
	anim_obj ANIM_OBJ_37, 152, 40, $0
	anim_obj ANIM_OBJ_37, 148, 36, $0
	anim_obj ANIM_OBJ_39, 124, 76, $0
	anim_obj ANIM_OBJ_39, 120, 72, $0
	anim_obj ANIM_OBJ_39, 116, 68, $0
	anim_obj ANIM_OBJ_39, 120, 72, $0
	anim_wait 32
	anim_ret

BattleAnim_SkyAttack:
	anim_if_param_equal $1, BattleAnim_SkyAttack_branch_c9fb5
	anim_1gfx ANIM_GFX_SKY_ATTACK
	anim_bgeffect ANIM_BG_27, $0, $1, $0
	anim_wait 32
	anim_sound 0, 0, SFX_HYPER_BEAM
	anim_obj ANIM_OBJ_SKY_ATTACK, 48, 88, $40
	anim_wait 64
	anim_incobj 1
	anim_wait 21
	anim_sound 0, 1, SFX_HYPER_BEAM
	anim_bgeffect ANIM_BG_ALTERNATE_HUES, $0, $2, $0
	anim_wait 64
	anim_incobj 1
	anim_wait 32
	anim_bgeffect ANIM_BG_SHOW_MON, $0, $1, $0
	anim_wait 16
	anim_ret

BattleAnim_Withdraw:
	anim_1gfx ANIM_GFX_REFLECT
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect ANIM_BG_WITHDRAW, $0, $1, $50
	anim_wait 48
	anim_sound 0, 0, SFX_SHINE
	anim_obj ANIM_OBJ_WITHDRAW, 48, 88, $0
	anim_wait 64
	anim_incobj 2
	anim_wait 1
	anim_incbgeffect ANIM_BG_WITHDRAW
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_Harden:
	anim_1gfx ANIM_GFX_REFLECT
	anim_obp0 $0
	anim_call BattleAnim_TargetObj_1Row
	anim_call BattleAnim_Harden_branch_cbc43
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_Psywave:
	anim_1gfx ANIM_GFX_PSYCHIC
	anim_bgeffect ANIM_BG_PSYCHIC, $0, $0, $0
.loop
	anim_sound 6, 2, SFX_PSYCHIC
	anim_obj ANIM_OBJ_WAVE, 64, 80, $2
	anim_wait 8
	anim_sound 6, 2, SFX_PSYCHIC
	anim_obj ANIM_OBJ_WAVE, 64, 88, $3
	anim_wait 8
	anim_sound 6, 2, SFX_PSYCHIC
	anim_obj ANIM_OBJ_WAVE, 64, 96, $4
	anim_wait 8
	anim_loop 3, .loop
	anim_wait 32
	anim_incbgeffect ANIM_BG_PSYCHIC
	anim_wait 4
	anim_ret

BattleAnim_Conversion2:
	anim_1gfx ANIM_GFX_EXPLOSION
	anim_sound 63, 3, SFX_SHARPEN
	anim_obj ANIM_OBJ_CONVERSION2, 132, 44, $0
	anim_obj ANIM_OBJ_CONVERSION2, 132, 44, $8
	anim_obj ANIM_OBJ_CONVERSION2, 132, 44, $10
	anim_obj ANIM_OBJ_CONVERSION2, 132, 44, $18
	anim_obj ANIM_OBJ_CONVERSION2, 132, 44, $20
	anim_obj ANIM_OBJ_CONVERSION2, 132, 44, $28
	anim_obj ANIM_OBJ_CONVERSION2, 132, 44, $30
	anim_obj ANIM_OBJ_CONVERSION2, 132, 44, $38
	anim_wait 128
	anim_wait 48
	anim_ret

BattleAnim_Meditate:
	anim_1gfx ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_1Row
	anim_sound 0, 0, SFX_PSYBEAM
	anim_bgeffect ANIM_BG_WAVE_DEFORM_USER, $0, $1, $0
	anim_wait 48
	anim_incbgeffect ANIM_BG_WAVE_DEFORM_USER
	anim_wait 48
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_Sharpen:
	anim_1gfx ANIM_GFX_SHAPES
	anim_obp0 $e4
	anim_call BattleAnim_TargetObj_1Row
	anim_sound 0, 0, SFX_SHARPEN
	anim_bgeffect ANIM_BG_18, $0, $1, $40
	anim_obj ANIM_OBJ_SHARPEN, 48, 88, $0
	anim_wait 96
	anim_incobj 2
	anim_incbgeffect ANIM_BG_18
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_BoneClub:
	anim_2gfx ANIM_GFX_HIT, ANIM_GFX_MISC
	anim_obj ANIM_OBJ_BONE_CLUB, 64, 88, $2
	anim_wait 32
	anim_sound 0, 1, SFX_BONE_CLUB
	anim_obj ANIM_OBJ_01, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_Sludge:
	anim_purplepal
	anim_1gfx ANIM_GFX_POISON
	anim_call BattleAnim_Sludge_branch_cbc15
	anim_wait 56
	anim_ret

BattleAnim_Slam:
	anim_1gfx ANIM_GFX_HIT
	anim_sound 0, 1, SFX_WING_ATTACK
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $8, $2
	anim_obj ANIM_OBJ_01, 124, 40, $0
	anim_wait 16
	anim_ret

BattleAnim_TailWhip:
	anim_1gfx ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_2Row
	anim_sound 0, 0, SFX_TAIL_WHIP
	anim_bgeffect ANIM_BG_26, $0, $1, $0
	anim_wait 32
	anim_incbgeffect ANIM_BG_26
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_TripleKick:
	anim_1gfx ANIM_GFX_HIT
	anim_if_param_equal $1, BattleAnim_TripleKick_branch_cac95
	anim_if_param_equal $2, BattleAnim_TripleKick_branch_caca5
	anim_sound 0, 1, SFX_MEGA_KICK
	anim_obj ANIM_OBJ_07, 144, 48, $0
	anim_wait 6
	anim_obj ANIM_OBJ_01, 144, 48, $0
	anim_wait 8
	anim_ret

BattleAnim_TripleKick_branch_cac95:
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_07, 120, 64, $0
	anim_wait 6
	anim_obj ANIM_OBJ_01, 120, 64, $0
	anim_wait 8
	anim_ret

BattleAnim_TripleKick_branch_caca5:
	anim_sound 0, 1, SFX_DOUBLE_KICK
	anim_obj ANIM_OBJ_07, 132, 32, $0
	anim_wait 6
	anim_obj ANIM_OBJ_01, 132, 32, $0
	anim_wait 8
	anim_ret

BattleAnim_SpiderWeb:
	; Poison bubbles begin with the web, then pop in a quick staggered burst.
	; Four web/string objects + six bubbles fit the ten-object animation pool.
	anim_setobjpal PAL_BATTLE_OB_GRAY, PAL_BTLCUSTOM_PURPLE
	anim_2gfx ANIM_GFX_WEB, ANIM_GFX_POISON
	anim_bgeffect ANIM_BG_07, $0, $2, $0
	anim_obj ANIM_OBJ_SPIDER_WEB, 132, 48, $0
	anim_sound 6, 2, SFX_SPIDER_WEB
	anim_obj ANIM_OBJ_STRING_SHOT, 64, 80, $0
	anim_obj ANIM_OBJ_SLUDGE, 116, 72, $0
	anim_wait 4
	anim_obj ANIM_OBJ_STRING_SHOT, 64, 88, $0
	anim_obj ANIM_OBJ_SLUDGE, 132, 68, $0
	anim_wait 4
	anim_obj ANIM_OBJ_STRING_SHOT, 64, 84, $0
	anim_sound 0, 1, SFX_TOXIC
	anim_obj ANIM_OBJ_SLUDGE, 148, 72, $0
	anim_wait 4
	anim_obj ANIM_OBJ_SLUDGE, 124, 64, $0
	anim_wait 4
	anim_obj ANIM_OBJ_SLUDGE, 140, 64, $0
	anim_wait 4
	anim_obj ANIM_OBJ_SLUDGE, 132, 76, $0
	anim_wait 28
	anim_clearobjs
	anim_ret

BattleAnim_StickyWeb:
	anim_1gfx ANIM_GFX_WEB
	anim_bgeffect ANIM_BG_07, $0, $2, $0
	anim_obj ANIM_OBJ_SPIDER_WEB, 132, 48, $0
	anim_sound 6, 2, SFX_SPIDER_WEB
	anim_obj ANIM_OBJ_STRING_SHOT, 64, 80, $0
	anim_wait 4
	anim_obj ANIM_OBJ_STRING_SHOT, 64, 88, $0
	anim_wait 4
	anim_obj ANIM_OBJ_STRING_SHOT, 64, 84, $0
	anim_wait 64
	anim_ret

BattleAnim_MindReader:
	anim_1gfx ANIM_GFX_MISC
	anim_sound 0, 1, SFX_MIND_READER
.loop
	anim_obj ANIM_OBJ_MIND_READER, 132, 48, $3
	anim_obj ANIM_OBJ_MIND_READER, 132, 48, $12
	anim_obj ANIM_OBJ_MIND_READER, 132, 48, $20
	anim_obj ANIM_OBJ_MIND_READER, 132, 48, $31
	anim_wait 16
	anim_loop 2, .loop
	anim_wait 32
	anim_ret

BattleAnim_Nightmare:
	anim_1gfx ANIM_GFX_ANGELS
	anim_bgp $1b
	anim_obp0 $f
	anim_obj ANIM_OBJ_NIGHTMARE, 132, 40, $0
	anim_obj ANIM_OBJ_NIGHTMARE, 132, 40, $a0
	anim_sound 0, 1, SFX_NIGHTMARE
	anim_wait 96
	anim_ret

BattleAnim_FlameWheel:
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_1gfx ANIM_GFX_FIRE
.loop
	anim_sound 0, 0, SFX_EMBER
	anim_obj ANIM_OBJ_FLAME_WHEEL, 48, 96, $0
	anim_wait 6
	anim_loop 8, .loop
	anim_wait 96
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect ANIM_BG_TACKLE, $0, $1, $0
	anim_wait 4
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $4, $3
	anim_sound 0, 1, SFX_EMBER
	anim_obj ANIM_OBJ_FIRE_BLAST, 136, 48, $1
	anim_obj ANIM_OBJ_FIRE_BLAST, 136, 48, $4
	anim_obj ANIM_OBJ_FIRE_BLAST, 136, 48, $5
	anim_wait 8
	anim_bgeffect ANIM_BG_SHOW_MON, $0, $0, $0
	anim_wait 4
	anim_incobj 9
	anim_wait 8
	anim_ret

BattleAnim_Snore:
	anim_2gfx ANIM_GFX_STATUS, ANIM_GFX_NOISE
	anim_obj ANIM_OBJ_ASLEEP, 64, 80, $0
	anim_wait 32
	anim_bgeffect ANIM_BG_1F, $60, $2, $0
	anim_sound 0, 0, SFX_SNORE
.loop
	anim_call BattleAnim_Snore_branch_cbbbc
	anim_wait 16
	anim_loop 2, .loop
	anim_wait 8
	anim_ret

BattleAnim_Flail:
	anim_1gfx ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_1Row
	anim_sound 0, 0, SFX_SUBMISSION
	anim_bgeffect ANIM_BG_2C, $0, $1, $0
	anim_wait 8
	anim_obj ANIM_OBJ_01, 120, 48, $0
	anim_wait 8
	anim_obj ANIM_OBJ_01, 152, 48, $0
	anim_wait 8
	anim_obj ANIM_OBJ_01, 136, 48, $0
	anim_wait 8
	anim_incbgeffect ANIM_BG_2C
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_CottonSpore:
	anim_obp0 $54
	anim_1gfx ANIM_GFX_MISC
	anim_sound 0, 1, SFX_POWDER
.loop
	anim_obj ANIM_OBJ_COTTON_SPORE, 132, 32, $0
	anim_wait 8
	anim_loop 5, .loop
	anim_wait 96
	anim_ret

BattleAnim_Spite:
	anim_1gfx ANIM_GFX_ANGELS
	anim_obj ANIM_OBJ_SPITE, 132, 16, $0
	anim_sound 0, 1, SFX_SPITE
	anim_wait 96
	anim_ret

BattleAnim_PowderSnow:
	anim_1gfx ANIM_GFX_ICE
.loop
	anim_sound 6, 2, SFX_SHINE
	anim_obj ANIM_OBJ_POWDER_SNOW, 64, 88, $23
	anim_wait 2
	anim_sound 6, 2, SFX_SHINE
	anim_obj ANIM_OBJ_POWDER_SNOW, 64, 80, $24
	anim_wait 2
	anim_sound 6, 2, SFX_SHINE
	anim_obj ANIM_OBJ_POWDER_SNOW, 64, 96, $23
	anim_wait 2
	anim_loop 2, .loop
	anim_bgeffect ANIM_BG_WHITE_HUES, $0, $8, $0
	anim_wait 40
	anim_setobjpal PAL_BATTLE_OB_BLUE, PAL_BTLCUSTOM_ICE
	anim_call BattleAnim_PowderSnow_branch_cbbdf
	anim_wait 32
	anim_ret

BattleAnim_Detect:
	anim_1gfx ANIM_GFX_SHINE
	anim_bgeffect ANIM_BG_07, $0, $0, $0
	anim_sound 0, 0, SFX_FORESIGHT
	anim_obj ANIM_OBJ_FORESIGHT, 64, 88, $0
	anim_wait 24
	anim_ret

BattleAnim_BoneRush:
	anim_2gfx ANIM_GFX_HIT, ANIM_GFX_MISC
	anim_sound 0, 1, SFX_BONE_CLUB
	anim_obj ANIM_OBJ_BONE_RUSH, 132, 56, $2
	anim_wait 16
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj ANIM_OBJ_01, 120, 48, $0
	anim_wait 16
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj ANIM_OBJ_01, 144, 64, $0
	anim_wait 16
	anim_ret

BattleAnim_LockOn:
	anim_1gfx ANIM_GFX_MISC
	anim_sound 0, 1, SFX_MIND_READER
.loop
	anim_obj ANIM_OBJ_LOCK_ON, 132, 48, $3
	anim_obj ANIM_OBJ_LOCK_ON, 132, 48, $12
	anim_obj ANIM_OBJ_LOCK_ON, 132, 48, $20
	anim_obj ANIM_OBJ_LOCK_ON, 132, 48, $31
	anim_wait 16
	anim_loop 2, .loop
	anim_wait 32
	anim_ret

BattleAnim_Sandstorm:
	anim_1gfx ANIM_GFX_POWDER
	anim_obj ANIM_OBJ_SANDSTORM, 88, 0, $0
	anim_wait 8
	anim_obj ANIM_OBJ_SANDSTORM, 72, 0, $1
	anim_wait 8
	anim_obj ANIM_OBJ_SANDSTORM, 56, 0, $2
.loop
	anim_sound 0, 1, SFX_MENU
	anim_wait 8
	anim_loop 16, .loop
	anim_wait 8
	anim_ret

BattleAnim_MilkDrink:
	anim_2gfx ANIM_GFX_MISC, ANIM_GFX_BUBBLE
	anim_call BattleAnim_TargetObj_1Row
	anim_obj ANIM_OBJ_MILK_DRINK, 74, 104, $0
	anim_wait 16
	anim_bgeffect ANIM_BG_18, $0, $1, $40
	anim_sound 0, 0, SFX_MILK_DRINK
.loop
	anim_obj ANIM_OBJ_RECOVER, 44, 88, $20
	anim_wait 8
	anim_loop 8, .loop
	anim_wait 128
	anim_incbgeffect ANIM_BG_18
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_FuryCutter:
	anim_1gfx ANIM_GFX_CUT
.loop
	anim_sound 0, 1, SFX_CUT
	anim_if_param_and %00000001, .obj1
	anim_obj ANIM_OBJ_3A, 152, 40, $0
	anim_jump .okay

.obj1
	anim_obj ANIM_OBJ_3B, 112, 40, $0
.okay
	anim_wait 16
	anim_jumpuntil .loop
	anim_ret

BattleAnim_Present:
	anim_2gfx ANIM_GFX_STATUS, ANIM_GFX_BUBBLE
	anim_sound 0, 1, SFX_PRESENT
	anim_obj ANIM_OBJ_PRESENT, 64, 88, $6c
	anim_wait 56
	anim_obj ANIM_OBJ_AMNESIA, 104, 48, $0
	anim_wait 48
	anim_incobj 2
	anim_if_param_equal $3, .heal
	anim_incobj 1
	anim_wait 1
	anim_1gfx ANIM_GFX_EXPLOSION
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $8, $12
.loop
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_FIRE
	anim_call BattleAnim_Present_branch_cbb8f
	anim_wait 16
	anim_jumpuntil .loop
	anim_ret

.heal
	anim_sound 0, 1, SFX_METRONOME
.loop2
	anim_obj ANIM_OBJ_RECOVER, 132, 48, $24
	anim_wait 8
	anim_loop 8, .loop2
	anim_wait 128
	anim_ret

BattleAnim_Frustration:
	anim_1gfx ANIM_GFX_MISC
	anim_sound 0, 0, SFX_KINESIS_2
	anim_obj ANIM_OBJ_ANGER, 72, 80, $0
	anim_wait 40
	anim_1gfx ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect ANIM_BG_26, $0, $1, $0
	anim_wait 8
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj ANIM_OBJ_01, 120, 48, $0
	anim_wait 8
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj ANIM_OBJ_01, 152, 48, $0
	anim_wait 8
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj ANIM_OBJ_01, 136, 48, $0
	anim_wait 8
	anim_incbgeffect ANIM_BG_26
	anim_wait 1
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_MortalSpin:
; Poison-type spin: tint the effect purple, then reuse the Rapid Spin script.
	anim_purplepal
	anim_jump BattleAnim_RapidSpin

BattleAnim_RapidSpin:
	anim_2gfx ANIM_GFX_WIND, ANIM_GFX_HIT
	anim_obp0 $e4
.loop
	anim_sound 0, 0, SFX_MENU
	anim_obj ANIM_OBJ_RAPID_SPIN, 44, 112, $0
	anim_wait 2
	anim_loop 5, .loop
	anim_wait 24
	anim_call BattleAnim_TargetObj_2Row
	anim_bgeffect ANIM_BG_25, $0, $1, $0
	anim_wait 4
	anim_resetobp0
	anim_sound 0, 1, SFX_MEGA_KICK
	anim_obj ANIM_OBJ_04, 136, 40, $0
	anim_wait 8
	anim_bgeffect ANIM_BG_SHOW_MON, $0, $0, $0
	anim_wait 4
	anim_incobj 6
	anim_wait 1
	anim_ret

BattleAnim_SweetScent:
	anim_2gfx ANIM_GFX_FLOWER, ANIM_GFX_MISC
	anim_sound 0, 0, SFX_SWEET_SCENT
	anim_obj ANIM_OBJ_FLOWER, 64, 96, $2
	anim_wait 2
	anim_obj ANIM_OBJ_FLOWER, 64, 80, $2
	anim_wait 96
	anim_obp0 $54
	anim_sound 0, 1, SFX_SWEET_SCENT_2
	anim_obj ANIM_OBJ_COTTON, 136, 40, $15
	anim_obj ANIM_OBJ_COTTON, 136, 40, $2a
	anim_obj ANIM_OBJ_COTTON, 136, 40, $3f
	anim_wait 128
	anim_ret

BattleAnim_VitalThrow:
	anim_1gfx ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect ANIM_BG_2F, $0, $1, $0
	anim_wait 16
	anim_sound 0, 0, SFX_MENU
	anim_obj ANIM_OBJ_04, 64, 96, $0
	anim_wait 8
	anim_sound 0, 0, SFX_MENU
	anim_obj ANIM_OBJ_04, 56, 88, $0
	anim_wait 8
	anim_sound 0, 0, SFX_MENU
	anim_obj ANIM_OBJ_04, 68, 104, $0
	anim_wait 8
	anim_incbgeffect ANIM_BG_2F
	anim_wait 16
	anim_call BattleAnim_ShowMon_0
	anim_sound 0, 1, SFX_MEGA_PUNCH
	anim_obj ANIM_OBJ_03, 132, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_MorningSun:
	anim_1gfx ANIM_GFX_SHINE
	anim_bgeffect ANIM_BG_07, $0, $0, $0
	anim_sound 0, 0, SFX_MORNING_SUN
.loop
	anim_obj ANIM_OBJ_MORNING_SUN, 16, 48, $88
	anim_wait 6
	anim_loop 5, .loop
	anim_wait 32
	anim_if_param_equal 0, .zero
	anim_call BattleAnim_MorningSun_branch_cbc6a
	anim_ret

.zero
	anim_call BattleAnim_MorningSun_branch_cbc80
	anim_ret

BattleAnim_Synthesis:
	anim_1gfx ANIM_GFX_SHINE
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect ANIM_BG_18, $0, $1, $40
	anim_bgeffect ANIM_BG_07, $0, $0, $0
	anim_sound 0, 0, SFX_OUTRAGE
	anim_wait 72
	anim_incbgeffect ANIM_BG_18
	anim_call BattleAnim_ShowMon_0
	anim_if_param_equal $1, .one
	anim_call BattleAnim_Synthesis_branch_cbc6a
	anim_ret

.one
	anim_call BattleAnim_Synthesis_branch_cbc80
	anim_ret

BattleAnim_Moonlight:
; A pale moon globe rises up, then shimmers for the heal.
	anim_2gfx ANIM_GFX_GLOBE, ANIM_GFX_SHINE
	anim_bgp $1b
	anim_bgeffect ANIM_BG_07, $0, $0, $0
	anim_obj ANIM_OBJ_MOON_GLOBE, 88, 104, $1
	anim_wait 1
	anim_sound 0, 0, SFX_MOONLIGHT
	anim_wait 130
	; a silvery shimmer wavers over the Pokemon right before the heal
	anim_bgeffect ANIM_BG_ALTERNATE_HUES, $0, $2, $0
	anim_sound 0, 0, SFX_SHINE
	anim_obj ANIM_OBJ_GLIMMER, 48, 48, $0
	anim_wait 4
	anim_obj ANIM_OBJ_GLIMMER, 60, 64, $0
	anim_wait 4
	anim_obj ANIM_OBJ_GLIMMER, 36, 72, $0
	anim_wait 4
	anim_obj ANIM_OBJ_GLIMMER, 56, 88, $0
	anim_wait 4
	anim_obj ANIM_OBJ_GLIMMER, 44, 60, $0
	anim_wait 4
	anim_obj ANIM_OBJ_GLIMMER, 64, 80, $0
	anim_wait 8
	anim_if_param_equal $3, .three
	anim_call BattleAnim_Moonlight_branch_cbc6a
	anim_ret

.three
	anim_call BattleAnim_Moonlight_branch_cbc80
	anim_ret

BattleAnim_RainDance:
	anim_1gfx ANIM_GFX_WATER
	anim_bgp $f8
	anim_obp0 $7c
	anim_sound 0, 1, SFX_RAIN_DANCE_FAST
	anim_obj ANIM_OBJ_RAIN, 88, 0, $0
	anim_wait 8
	anim_obj ANIM_OBJ_RAIN, 88, 0, $1
	anim_wait 8
	anim_obj ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 128
	anim_ret

BattleAnim_SunnyDay:
	anim_1gfx ANIM_GFX_WATER
	anim_bgp $90
	anim_sound 0, 1, SFX_MORNING_SUN
	anim_obj ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 8
	anim_obj ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 8
	anim_obj ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 128
	anim_ret

BattleAnim_PsychUp:
	anim_1gfx ANIM_GFX_STATUS
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect ANIM_BG_1A, $0, $1, $20
	anim_sound 0, 0, SFX_PSYBEAM
	anim_obj ANIM_OBJ_PSYCH_UP, 44, 88, $0
	anim_obj ANIM_OBJ_PSYCH_UP, 44, 88, $10
	anim_obj ANIM_OBJ_PSYCH_UP, 44, 88, $20
	anim_obj ANIM_OBJ_PSYCH_UP, 44, 88, $30
	anim_wait 64
	anim_incbgeffect ANIM_BG_1A
	anim_call BattleAnim_ShowMon_0
	anim_wait 16
	anim_ret

BattleAnim_BeatUp:
	anim_if_param_equal $0, .current_mon
	anim_sound 0, 0, SFX_BALL_POOF
	anim_bgeffect ANIM_BG_RETURN_MON, $0, $1, $0
	anim_wait 16
	anim_beatup
	anim_sound 0, 0, SFX_BALL_POOF
	anim_bgeffect ANIM_BG_ENTER_MON, $0, $1, $0
	anim_wait 16
.current_mon
	anim_1gfx ANIM_GFX_HIT
	anim_call BattleAnim_TargetObj_1Row
	anim_bgeffect ANIM_BG_TACKLE, $0, $1, $0
	anim_wait 4
	anim_sound 0, 1, SFX_BEAT_UP
	anim_obj ANIM_OBJ_00, 136, 48, $0
	anim_wait 8
	anim_call BattleAnim_ShowMon_0
	anim_ret

BattleAnim_Explosion_branch_cbb62:
BattleAnim_Selfdestruct_branch_cbb62:
	anim_sound 0, 0, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_17, 24, 64, $0
	anim_wait 5
	anim_sound 0, 0, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_17, 56, 104, $0
	anim_wait 5
	anim_sound 0, 0, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_17, 24, 104, $0
	anim_wait 5
	anim_sound 0, 0, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_17, 56, 64, $0
	anim_wait 5
	anim_sound 0, 0, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_17, 40, 84, $0
	anim_ret

BattleAnim_Dynamicpunch_branch_cbb8f:
BattleAnim_Explosion_branch_cbb8f:
BattleAnim_Present_branch_cbb8f:
BattleAnim_Selfdestruct_branch_cbb8f:
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_17, 148, 32, $0
	anim_wait 5
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_17, 116, 72, $0
	anim_wait 5
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_17, 148, 72, $0
	anim_wait 5
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_17, 116, 32, $0
	anim_wait 5
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_17, 132, 52, $0
	anim_ret

BattleAnim_Growl_branch_cbbbc:
BattleAnim_Roar_branch_cbbbc:
BattleAnim_Snore_branch_cbbbc:
	anim_obj ANIM_OBJ_4B, 64, 76, $0
	anim_obj ANIM_OBJ_4B, 64, 88, $1
	anim_obj ANIM_OBJ_4B, 64, 100, $2
	anim_ret

BattleAnim_IcePunch_branch_cbbdf:
BattleAnim_PowderSnow_branch_cbbdf:
BattleAnim_TriAttack_branch_cbbdf:
	anim_sound 0, 1, SFX_SHINE
	anim_obj ANIM_OBJ_12, 128, 42, $0
	anim_wait 6
	anim_sound 0, 1, SFX_SHINE
	anim_obj ANIM_OBJ_12, 144, 70, $0
	anim_wait 6
	anim_sound 0, 1, SFX_SHINE
	anim_obj ANIM_OBJ_12, 120, 56, $0
	anim_wait 6
	anim_sound 0, 1, SFX_SHINE
	anim_obj ANIM_OBJ_12, 152, 56, $0
	anim_wait 6
	anim_sound 0, 1, SFX_SHINE
	anim_obj ANIM_OBJ_12, 144, 42, $0
	anim_wait 6
	anim_sound 0, 1, SFX_SHINE
	anim_obj ANIM_OBJ_12, 128, 70, $0
	anim_ret

BattleAnim_SludgeBomb_branch_cbc15:
BattleAnim_Sludge_branch_cbc15:
BattleAnim_Toxic_branch_cbc15:
.loop
	anim_sound 0, 1, SFX_TOXIC
	anim_obj ANIM_OBJ_1A, 132, 72, $0
	anim_wait 8
	anim_sound 0, 1, SFX_TOXIC
	anim_obj ANIM_OBJ_1A, 116, 72, $0
	anim_wait 8
	anim_sound 0, 1, SFX_TOXIC
	anim_obj ANIM_OBJ_1A, 148, 72, $0
	anim_wait 8
	anim_loop 5, .loop
	anim_ret

BattleAnim_Harden_branch_cbc43:
BattleAnim_IronTail_branch_cbc43:
BattleAnim_MetalClaw_branch_cbc43:
BattleAnim_SteelWing_branch_cbc43:
	anim_sound 0, 0, SFX_SHINE
	anim_bgeffect ANIM_BG_17, $0, $1, $40
	anim_wait 8
	anim_obj ANIM_OBJ_HARDEN, 48, 84, $0
	anim_wait 32
	anim_obj ANIM_OBJ_HARDEN, 48, 84, $0
	anim_wait 64
	anim_incbgeffect ANIM_BG_17
	anim_ret

BattleAnim_MudSlap_branch_cbc5b:
BattleAnim_SandAttack_branch_cbc5b:
.loop
	anim_sound 6, 2, SFX_MENU
	anim_obj ANIM_OBJ_58, 64, 92, $4
	anim_wait 4
	anim_loop 8, .loop
	anim_wait 32
	anim_ret

BattleAnim_Moonlight_branch_cbc6a:
BattleAnim_MorningSun_branch_cbc6a:
BattleAnim_Synthesis_branch_cbc6a:
	anim_sound 0, 0, SFX_METRONOME
	anim_obj ANIM_OBJ_GLIMMER, 44, 64, $0
	anim_wait 5
	anim_obj ANIM_OBJ_GLIMMER, 24, 96, $0
	anim_wait 5
	anim_obj ANIM_OBJ_GLIMMER, 56, 104, $0
	anim_wait 21
	anim_ret

BattleAnim_Moonlight_branch_cbc80:
BattleAnim_MorningSun_branch_cbc80:
BattleAnim_Synthesis_branch_cbc80:
	anim_sound 0, 0, SFX_METRONOME
.loop
	anim_obj ANIM_OBJ_GLIMMER, 24, 64, $0
	anim_wait 5
	anim_obj ANIM_OBJ_GLIMMER, 56, 104, $0
	anim_wait 5
	anim_obj ANIM_OBJ_GLIMMER, 24, 104, $0
	anim_wait 5
	anim_obj ANIM_OBJ_GLIMMER, 56, 64, $0
	anim_wait 5
	anim_obj ANIM_OBJ_GLIMMER, 40, 84, $0
	anim_wait 5
	anim_loop 2, .loop
	anim_wait 16
	anim_ret

BattleAnim_TargetObj_1Row:
	anim_battlergfx_2row
	anim_bgeffect ANIM_BG_BATTLEROBJ_1ROW, $0, $0, $0
	anim_wait 6
	anim_ret

BattleAnim_TargetObj_2Row:
	anim_battlergfx_1row
	anim_bgeffect ANIM_BG_BATTLEROBJ_2ROW, $0, $0, $0
	anim_wait 6
	anim_ret

BattleAnim_ShowMon_0:
	anim_wait 1
	anim_bgeffect ANIM_BG_SHOW_MON, $0, $0, $0
	anim_wait 5
	anim_incobj 1
	anim_wait 1
	anim_ret

BattleAnim_UserObj_1Row:
	anim_battlergfx_2row
	anim_bgeffect ANIM_BG_BATTLEROBJ_1ROW, $0, $1, $0
	anim_wait 6
	anim_ret

BattleAnim_UserObj_2Row:
	anim_battlergfx_1row
	anim_bgeffect ANIM_BG_BATTLEROBJ_2ROW, $0, $1, $0
	anim_wait 4
	anim_ret

BattleAnim_ShowMon_1:
	anim_wait 1
	anim_bgeffect ANIM_BG_SHOW_MON, $0, $1, $0
	anim_wait 4
	anim_incobj 1
	anim_wait 1
	anim_ret

BattleAnim_Lunge:
; Bug-quick dash: speed lines + powder trail, no hide-mon
	anim_3gfx ANIM_GFX_SPEED, ANIM_GFX_POWDER, ANIM_GFX_HIT
	anim_sound 0, 0, SFX_MENU
	anim_obj ANIM_OBJ_SPEED_LINE, 24, 88, $2
	anim_obj ANIM_OBJ_SPEED_LINE, 40, 88, $0
	anim_obj ANIM_OBJ_SPEED_LINE, 56, 88, $81
	anim_obj ANIM_OBJ_SPEED_LINE, 64, 88, $82
	anim_wait 8
	anim_sound 0, 1, SFX_MENU
	anim_obj ANIM_OBJ_POWDER, 88, 84, $11
	anim_obj ANIM_OBJ_POWDER, 96, 80, $13
	anim_wait 4
	anim_sound 0, 1, SFX_MENU
	anim_obj ANIM_OBJ_POWDER, 104, 76, $12
	anim_wait 4
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_obj ANIM_OBJ_01, 136, 56, $0
	anim_wait 16
	anim_ret

BattleAnim_DracoMeteor:
; from SourApple: rain streaks on a darkened sky, small meteors streak past,
; then large meteors crash down on the target with explosions
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_DRAGON_PULSE
	anim_setobjpal PAL_BATTLE_OB_RED, PAL_BTLCUSTOM_DRAGON_PULSE
	anim_3gfx ANIM_GFX_METEOR, ANIM_GFX_WATER, ANIM_GFX_EXPLOSION
	anim_bgeffect ANIM_BG_CYCLE_MID_OBPALS_GRAY_AND_YELLOW, $0, $8, $0
	anim_bgp $1b
	anim_sound 0, 1, SFX_MORNING_SUN
	anim_obj ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 8
	anim_obj ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 8
	anim_obj ANIM_OBJ_RAIN, 88, 0, $2
	anim_wait 32
	anim_clearobjs
	anim_obj ANIM_OBJ_METEOR_SMALL, 88, 0, $2
	anim_wait 8
	anim_obj ANIM_OBJ_METEOR_SMALL, 238, 0, $2
	anim_wait 8
	anim_obj ANIM_OBJ_METEOR_SMALL, 138, 0, $2
	anim_wait 8
	anim_obj ANIM_OBJ_METEOR_SMALL, 188, 0, $2
	anim_wait 8
	anim_obj ANIM_OBJ_METEOR_SMALL, 38, 0, $2
	anim_obj ANIM_OBJ_METEOR_BIG, 80, 0, $2
	anim_wait 12
	anim_bgeffect ANIM_BG_SHAKE_SCREEN_X, $8, $3, $0
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_EXPLOSION2, 142, 64, $0
	anim_wait 8
	anim_obj ANIM_OBJ_METEOR_BIG, 64, 0, $2
	anim_wait 12
	anim_bgeffect ANIM_BG_SHAKE_SCREEN_X, $8, $3, $0
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_EXPLOSION2, 136, 64, $0
	anim_wait 4
	anim_obj ANIM_OBJ_METEOR_BIG, 88, 0, $2
	anim_wait 12
	anim_bgeffect ANIM_BG_SHAKE_SCREEN_X, $60, $3, $0
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_EXPLOSION2, 150, 64, $0
	anim_wait 4
	anim_obj ANIM_OBJ_METEOR_BIG, 68, 0, $2
	anim_wait 12
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_EXPLOSION2, 130, 64, $0
	anim_obj ANIM_OBJ_METEOR_BIG, 76, 0, $2
	anim_wait 12
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_EXPLOSION2, 138, 64, $0
	anim_obj ANIM_OBJ_METEOR_BIG, 88, 0, $2
	anim_wait 12
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_EXPLOSION2, 142, 64, $0
	anim_obj ANIM_OBJ_METEOR_BIG, 68, 0, $2
	anim_wait 12
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_EXPLOSION2, 130, 64, $0
	anim_obj ANIM_OBJ_METEOR_BIG, 76, 0, $2
	anim_wait 12
	anim_sound 0, 1, SFX_EGG_BOMB
	anim_obj ANIM_OBJ_EXPLOSION2, 138, 64, $0
	anim_wait 32
	anim_ret

BattleAnim_BloodMoon:
; A blood-red globe rises and floats up, gathers crimson energy, then fires a Hyper Beam-style blast.
	anim_3gfx ANIM_GFX_GLOBE, ANIM_GFX_CHARGE, ANIM_GFX_BEAM
	anim_bgp $1b
	anim_bgeffect ANIM_BG_07, $0, $0, $0
	anim_obj ANIM_OBJ_BLOOD_MOON_GLOBE, 88, 104, $1
	anim_wait 1
	anim_sound 0, 0, SFX_MOONLIGHT
	anim_wait 130
	; moon has risen to its peak and stopped; gather crimson energy into the Pokemon before firing
	anim_sound 0, 0, SFX_CHARGE
	anim_obj ANIM_OBJ_BLOOD_MOON_CHARGE_CORE, 48, 84, $0
	anim_obj ANIM_OBJ_BLOOD_MOON_CHARGE, 48, 84, $0
	anim_obj ANIM_OBJ_BLOOD_MOON_CHARGE, 48, 84, $8
	anim_obj ANIM_OBJ_BLOOD_MOON_CHARGE, 48, 84, $10
	anim_obj ANIM_OBJ_BLOOD_MOON_CHARGE, 48, 84, $18
	anim_obj ANIM_OBJ_BLOOD_MOON_CHARGE, 48, 84, $20
	anim_obj ANIM_OBJ_BLOOD_MOON_CHARGE, 48, 84, $28
	anim_obj ANIM_OBJ_BLOOD_MOON_CHARGE, 48, 84, $30
	anim_obj ANIM_OBJ_BLOOD_MOON_CHARGE, 48, 84, $38
	anim_wait 104
	anim_bgeffect ANIM_BG_1F, $30, $4, $10
	anim_bgeffect ANIM_BG_FLASH_INVERTED, $0, $8, $40
	anim_bgeffect ANIM_BG_06, $0, $2, $0
	anim_wait 16
	anim_sound 0, 0, SFX_HYPER_BEAM
	anim_obj ANIM_OBJ_BLOOD_MOON_BEAM, 64, 92, $0
	anim_wait 4
	anim_sound 0, 0, SFX_HYPER_BEAM
	anim_obj ANIM_OBJ_BLOOD_MOON_BEAM, 80, 84, $0
	anim_wait 4
	anim_sound 0, 1, SFX_HYPER_BEAM
	anim_obj ANIM_OBJ_BLOOD_MOON_BEAM, 96, 76, $0
	anim_wait 4
	anim_sound 0, 1, SFX_HYPER_BEAM
	anim_obj ANIM_OBJ_BLOOD_MOON_BEAM, 112, 68, $0
	anim_obj ANIM_OBJ_BLOOD_MOON_BEAM_END, 126, 62, $0
	anim_wait 40
	anim_ret

BattleAnim_PixiePunch:
; Thunder Punch fist impact, hearts rise from contact on the punch sound
	anim_2gfx ANIM_GFX_HIT, ANIM_GFX_OBJECTS
	anim_obj ANIM_OBJ_0A, 136, 56, $43
	anim_sound 0, 1, SFX_COMET_PUNCH
	anim_sound 0, 0, SFX_SWEET_KISS_2
	anim_obj ANIM_OBJ_HEART, 136, 56, $0
	anim_wait 8
	anim_obj ANIM_OBJ_HEART, 132, 44, $0
	anim_wait 8
	anim_obj ANIM_OBJ_HEART, 128, 32, $0
	anim_wait 8
	anim_obj ANIM_OBJ_HEART, 124, 20, $0
	anim_wait 40
	anim_ret

BattleAnim_StatUp:
; Generic stat raise animation (ported from Polished Crystal).
; Rising bars + SFX; the mon pulses to black. Loops once per stage.
; The arrows are tinted per stat by BattleAnimSub_StatChange.
	anim_call BattleAnimSub_StatChange
.loop
	anim_sound 0, 0, SFX_STAT_UP
	anim_obj ANIM_OBJ_STAT_UP, 44, 107, $30
	anim_wait 12
	anim_statloop .loop
	anim_wait 8
	anim_incbgeffect ANIM_BG_19
	anim_ret

BattleAnim_StatDown:
; Generic stat drop animation (ported from Polished Crystal).
	anim_call BattleAnimSub_StatChange
.loop
	anim_sound 0, 0, SFX_STAT_DOWN
	anim_obj ANIM_OBJ_STAT_DOWN, 44, 56, $10
	anim_wait 12
	anim_statloop .loop
	anim_wait 8
	anim_incbgeffect ANIM_BG_19
	anim_ret

BattleAnimSub_StatChange:
; Shared setup for BattleAnim_StatUp/StatDown (ported from Polished Crystal).
; wBattleAnimParam holds the stat that changed (set by PlayStatChangeAnim_Core);
; each stat recolors the arrows with its own palette from
; gfx/battle_anims/custom.pal. Multi-stat flushes pass $f and stay gray.
; ANIM_BG_19 = fade mon to black repeating (Polished's ANIM_BG_FADE_MON_TO_BLACK_REPEATING)
	anim_1gfx ANIM_GFX_STATS
	anim_bgeffect ANIM_BG_19, $0, $1, $40
	anim_if_param_equal ATTACK, .attack
	anim_if_param_equal DEFENSE, .defense
	anim_if_param_equal SP_ATTACK, .sp_atk
	anim_if_param_equal SP_DEFENSE, .sp_def
	anim_if_param_equal SPEED, .speed
	anim_if_param_equal ACCURACY, .accuracy
	anim_if_param_equal EVASION, .evasion
.gray
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_GRAY
	anim_jump .continue
.attack
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_ATTACK
	anim_jump .continue
.defense
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_DEFENSE
	anim_jump .continue
.sp_atk
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_SP_ATTACK
	anim_jump .continue
.sp_def
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_SP_DEFENSE
	anim_jump .continue
.speed
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_SPEED
	anim_jump .continue
.accuracy
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_ACCURACY
	anim_jump .continue
.evasion
	anim_setobjpal PAL_BATTLE_BG_USER, PAL_BTLCUSTOM_EVASION
.continue
	anim_obp0 $30
	anim_ret

BattleAnim_FairyWind:
; Sparkling gust like Gust but with fairy shimmer
; (the shimmer used to be ANIM_OBJ_MOONLIGHT, which is the slanted solid
; beam segment from Moonlight - it drew a yellow slab next to the target.
; Use the Dazzling Gleam sparkles, tinted pink, instead.)
	anim_setobjpal PAL_BATTLE_OB_YELLOW, PAL_BTLCUSTOM_BRIGHT_PINK
	anim_3gfx ANIM_GFX_WIND, ANIM_GFX_SPEED, ANIM_GFX_SHINE
	anim_bgeffect ANIM_BG_ALTERNATE_HUES, $0, $2, $0
.loop
	anim_sound 0, 1, SFX_RAZOR_WIND
	anim_obj ANIM_OBJ_GUST, 136, 72, $0
	anim_wait 4
	anim_sound 0, 1, SFX_SHINE
	anim_obj ANIM_OBJ_DAZZLE, 136, 56, $0
	anim_obj ANIM_OBJ_DAZZLE, 136, 56, $10
	anim_obj ANIM_OBJ_DAZZLE, 136, 56, $20
	anim_obj ANIM_OBJ_DAZZLE, 136, 56, $30
	anim_wait 4
	anim_loop 8, .loop
	anim_sound 0, 1, SFX_SPARK
	anim_obj ANIM_OBJ_GLIMMER, 136, 56, $0
	anim_wait 8
	anim_obj ANIM_OBJ_GLIMMER, 128, 48, $18
	anim_wait 16
	anim_ret
