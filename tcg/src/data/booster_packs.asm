BoosterSetRarityAmountsTable:
;	db energies, commons, uncommons, rares
; commons + uncommons + rares needs to be equal to 10 minus the number of energy cards
; defined in the pack's data below; otherwise, the number of cards in the pack won't be 10.
	db 1, 5, 3, 1 ; COLOSSEUM
	db 1, 5, 3, 1 ; EVOLUTION
	db 0, 6, 3, 1 ; MYSTERY
	db 0, 6, 3, 1 ; LABORATORY
	db 0, 0, 0, 0 ; PROMOTIONAL
	db 0, 0, 0, 0 ; ENERGY
	db 1, 5, 3, 1 ; PREMIER
	db 1, 5, 3, 1 ; LEGENDS
	db 1, 5, 3, 1 ; LOST_ISLE
	db 0, 6, 3, 1 ; ASSAULT
	db 0, 6, 3, 1 ; FLIGHT
	db 0, 6, 3, 1 ; ROCKET
	db 0, 6, 3, 1 ; AMBITION

MACRO booster_set
	db \1 >> 4
ENDM

; For the energy or energy generation function, there are three options:
; - Pointer to a function that generates energies (some generate one, some generate a full pack)
; - A single energy of a specific type
; - NULL if no card in the pack is an energy

; As for Card Type Chances, note that whenever one card of the 10 is drawn, the chances of
; the type of that card are reduced by the original average of all 8 types (capping the result at 1).
; This average always outputs 17 (except for the energy-only packs).

BoosterPack_ColosseumNeutral::
	booster_set COLOSSEUM ; booster pack set
	dw GenerateRandomEnergy ; energy or energy generation function

; Card Type Chances
	db 20 ; Grass Type Chance
	db 20 ; Fire Type Chance
	db 20 ; Water Type Chance
	db 20 ; Lightning Type Chance
	db 20 ; Fighting Type Chance
	db 20 ; Psychic Type Chance
	db 20 ; Colorless Type Chance
	db 20 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_ColosseumGrass::
	booster_set COLOSSEUM ; booster pack set
	dw GRASS_ENERGY ; energy or energy generation function

; Card Type Chances
	db 48 ; Grass Type Chance
	db 16 ; Fire Type Chance
	db 16 ; Water Type Chance
	db 16 ; Lightning Type Chance
	db 16 ; Fighting Type Chance
	db 16 ; Psychic Type Chance
	db 16 ; Colorless Type Chance
	db 16 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_ColosseumFire::
	booster_set COLOSSEUM ; booster pack set
	dw FIRE_ENERGY ; energy or energy generation function

; Card Type Chances
	db 16 ; Grass Type Chance
	db 48 ; Fire Type Chance
	db 16 ; Water Type Chance
	db 16 ; Lightning Type Chance
	db 16 ; Fighting Type Chance
	db 16 ; Psychic Type Chance
	db 16 ; Colorless Type Chance
	db 16 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_ColosseumWater::
	booster_set COLOSSEUM ; booster pack set
	dw WATER_ENERGY ; energy or energy generation function

; Card Type Chances
	db 16 ; Grass Type Chance
	db 16 ; Fire Type Chance
	db 48 ; Water Type Chance
	db 16 ; Lightning Type Chance
	db 16 ; Fighting Type Chance
	db 16 ; Psychic Type Chance
	db 16 ; Colorless Type Chance
	db 16 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_ColosseumLightning::
	booster_set COLOSSEUM ; booster pack set
	dw LIGHTNING_ENERGY ; energy or energy generation function

; Card Type Chances
	db 16 ; Grass Type Chance
	db 16 ; Fire Type Chance
	db 16 ; Water Type Chance
	db 48 ; Lightning Type Chance
	db 16 ; Fighting Type Chance
	db 16 ; Psychic Type Chance
	db 16 ; Colorless Type Chance
	db 16 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_ColosseumFighting::
	booster_set COLOSSEUM ; booster pack set
	dw FIGHTING_ENERGY ; energy or energy generation function

; Card Type Chances
	db 16 ; Grass Type Chance
	db 16 ; Fire Type Chance
	db 16 ; Water Type Chance
	db 16 ; Lightning Type Chance
	db 48 ; Fighting Type Chance
	db 16 ; Psychic Type Chance
	db 16 ; Colorless Type Chance
	db 16 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_ColosseumTrainer::
	booster_set COLOSSEUM ; booster pack set
	dw GenerateRandomEnergy ; energy or energy generation function

; Card Type Chances
	db 16 ; Grass Type Chance
	db 16 ; Fire Type Chance
	db 16 ; Water Type Chance
	db 16 ; Lightning Type Chance
	db 16 ; Fighting Type Chance
	db 16 ; Psychic Type Chance
	db 16 ; Colorless Type Chance
	db 48 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_EvolutionNeutral::
	booster_set EVOLUTION ; booster pack set
	dw GenerateRandomEnergy ; energy or energy generation function

; Card Type Chances
	db 20 ; Grass Type Chance
	db 20 ; Fire Type Chance
	db 20 ; Water Type Chance
	db 20 ; Lightning Type Chance
	db 20 ; Fighting Type Chance
	db 20 ; Psychic Type Chance
	db 20 ; Colorless Type Chance
	db 20 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_EvolutionGrass::
	booster_set EVOLUTION ; booster pack set
	dw GRASS_ENERGY ; energy or energy generation function

; Card Type Chances
	db 48 ; Grass Type Chance
	db 16 ; Fire Type Chance
	db 16 ; Water Type Chance
	db 16 ; Lightning Type Chance
	db 16 ; Fighting Type Chance
	db 16 ; Psychic Type Chance
	db 16 ; Colorless Type Chance
	db 16 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_EvolutionNeutralFireEnergy::
	booster_set EVOLUTION ; booster pack set
	dw FIRE_ENERGY ; energy or energy generation function

; Card Type Chances
	db 20 ; Grass Type Chance
	db 20 ; Fire Type Chance
	db 20 ; Water Type Chance
	db 20 ; Lightning Type Chance
	db 20 ; Fighting Type Chance
	db 20 ; Psychic Type Chance
	db 20 ; Colorless Type Chance
	db 20 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_EvolutionWater::
	booster_set EVOLUTION ; booster pack set
	dw WATER_ENERGY ; energy or energy generation function

; Card Type Chances
	db 16 ; Grass Type Chance
	db 16 ; Fire Type Chance
	db 48 ; Water Type Chance
	db 16 ; Lightning Type Chance
	db 16 ; Fighting Type Chance
	db 16 ; Psychic Type Chance
	db 16 ; Colorless Type Chance
	db 16 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_EvolutionFighting::
	booster_set EVOLUTION ; booster pack set
	dw FIGHTING_ENERGY ; energy or energy generation function

; Card Type Chances
	db 16 ; Grass Type Chance
	db 16 ; Fire Type Chance
	db 16 ; Water Type Chance
	db 16 ; Lightning Type Chance
	db 48 ; Fighting Type Chance
	db 16 ; Psychic Type Chance
	db 16 ; Colorless Type Chance
	db 16 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_EvolutionPsychic::
	booster_set EVOLUTION ; booster pack set
	dw PSYCHIC_ENERGY ; energy or energy generation function

; Card Type Chances
	db 16 ; Grass Type Chance
	db 16 ; Fire Type Chance
	db 16 ; Water Type Chance
	db 16 ; Lightning Type Chance
	db 16 ; Fighting Type Chance
	db 48 ; Psychic Type Chance
	db 16 ; Colorless Type Chance
	db 16 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_EvolutionTrainer::
	booster_set EVOLUTION ; booster pack set
	dw GenerateRandomEnergy ; energy or energy generation function

; Card Type Chances
	db 16 ; Grass Type Chance
	db 16 ; Fire Type Chance
	db 16 ; Water Type Chance
	db 16 ; Lightning Type Chance
	db 16 ; Fighting Type Chance
	db 16 ; Psychic Type Chance
	db 16 ; Colorless Type Chance
	db 48 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_MysteryNeutral::
	booster_set MYSTERY ; booster pack set
	dw NULL ; energy or energy generation function

; Card Type Chances
	db 17 ; Grass Type Chance
	db 17 ; Fire Type Chance
	db 17 ; Water Type Chance
	db 17 ; Lightning Type Chance
	db 17 ; Fighting Type Chance
	db 17 ; Psychic Type Chance
	db 17 ; Colorless Type Chance
	db 17 ; Trainer Card Chance
	db 17 ; Energy Card Chance

BoosterPack_MysteryGrassColorless::
	booster_set MYSTERY ; booster pack set
	dw NULL ; energy or energy generation function

; Card Type Chances
	db 48 ; Grass Type Chance
	db 12 ; Fire Type Chance
	db 12 ; Water Type Chance
	db 12 ; Lightning Type Chance
	db 12 ; Fighting Type Chance
	db 12 ; Psychic Type Chance
	db 22 ; Colorless Type Chance
	db 12 ; Trainer Card Chance
	db 12 ; Energy Card Chance

BoosterPack_MysteryWaterColorless::
	booster_set MYSTERY ; booster pack set
	dw NULL ; energy or energy generation function

; Card Type Chances
	db 12 ; Grass Type Chance
	db 12 ; Fire Type Chance
	db 48 ; Water Type Chance
	db 12 ; Lightning Type Chance
	db 12 ; Fighting Type Chance
	db 12 ; Psychic Type Chance
	db 22 ; Colorless Type Chance
	db 12 ; Trainer Card Chance
	db 12 ; Energy Card Chance

BoosterPack_MysteryLightningColorless::
	booster_set MYSTERY ; booster pack set
	dw NULL ; energy or energy generation function

; Card Type Chances
	db 12 ; Grass Type Chance
	db 12 ; Fire Type Chance
	db 12 ; Water Type Chance
	db 48 ; Lightning Type Chance
	db 12 ; Fighting Type Chance
	db 12 ; Psychic Type Chance
	db 22 ; Colorless Type Chance
	db 12 ; Trainer Card Chance
	db 12 ; Energy Card Chance

BoosterPack_MysteryFightingColorless::
	booster_set MYSTERY ; booster pack set
	dw NULL ; energy or energy generation function

; Card Type Chances
	db 12 ; Grass Type Chance
	db 12 ; Fire Type Chance
	db 12 ; Water Type Chance
	db 12 ; Lightning Type Chance
	db 48 ; Fighting Type Chance
	db 12 ; Psychic Type Chance
	db 22 ; Colorless Type Chance
	db 12 ; Trainer Card Chance
	db 12 ; Energy Card Chance

BoosterPack_MysteryTrainerColorless::
	booster_set MYSTERY ; booster pack set
	dw NULL ; energy or energy generation function

; Card Type Chances
	db 12 ; Grass Type Chance
	db 12 ; Fire Type Chance
	db 12 ; Water Type Chance
	db 12 ; Lightning Type Chance
	db 12 ; Fighting Type Chance
	db 12 ; Psychic Type Chance
	db 22 ; Colorless Type Chance
	db 48 ; Trainer Card Chance
	db 12 ; Energy Card Chance

BoosterPack_LaboratoryMostlyNeutral::
	booster_set LABORATORY ; booster pack set
	dw NULL ; energy or energy generation function

; Card Type Chances
	db 20 ; Grass Type Chance
	db 20 ; Fire Type Chance
	db 20 ; Water Type Chance
	db 20 ; Lightning Type Chance
	db 16 ; Fighting Type Chance
	db 20 ; Psychic Type Chance
	db 20 ; Colorless Type Chance
	db 24 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_LaboratoryGrass::
	booster_set LABORATORY ; booster pack set
	dw NULL ; energy or energy generation function

; Card Type Chances
	db 48 ; Grass Type Chance
	db 16 ; Fire Type Chance
	db 16 ; Water Type Chance
	db 16 ; Lightning Type Chance
	db 16 ; Fighting Type Chance
	db 16 ; Psychic Type Chance
	db 16 ; Colorless Type Chance
	db 16 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_LaboratoryWater::
	booster_set LABORATORY ; booster pack set
	dw NULL ; energy or energy generation function

; Card Type Chances
	db 16 ; Grass Type Chance
	db 16 ; Fire Type Chance
	db 48 ; Water Type Chance
	db 16 ; Lightning Type Chance
	db 16 ; Fighting Type Chance
	db 16 ; Psychic Type Chance
	db 16 ; Colorless Type Chance
	db 16 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_LaboratoryPsychic::
	booster_set LABORATORY ; booster pack set
	dw NULL ; energy or energy generation function

; Card Type Chances
	db 16 ; Grass Type Chance
	db 16 ; Fire Type Chance
	db 16 ; Water Type Chance
	db 16 ; Lightning Type Chance
	db 16 ; Fighting Type Chance
	db 48 ; Psychic Type Chance
	db 16 ; Colorless Type Chance
	db 16 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_LaboratoryTrainer::
	booster_set LABORATORY ; booster pack set
	dw NULL ; energy or energy generation function

; Card Type Chances
	db 16 ; Grass Type Chance
	db 16 ; Fire Type Chance
	db 16 ; Water Type Chance
	db 16 ; Lightning Type Chance
	db 16 ; Fighting Type Chance
	db 16 ; Psychic Type Chance
	db 16 ; Colorless Type Chance
	db 48 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_EnergyLightningFire::
	booster_set COLOSSEUM ; booster pack set
	dw GenerateEnergyBoosterLightningFire ; energy or energy generation function

; Card Type Chances
	db  0 ; Grass Type Chance
	db  0 ; Fire Type Chance
	db  0 ; Water Type Chance
	db  0 ; Lightning Type Chance
	db  0 ; Fighting Type Chance
	db  0 ; Psychic Type Chance
	db  0 ; Colorless Type Chance
	db  0 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_EnergyWaterFighting::
	booster_set COLOSSEUM ; booster pack set
	dw GenerateEnergyBoosterWaterFighting ; energy or energy generation function

; Card Type Chances
	db  0 ; Grass Type Chance
	db  0 ; Fire Type Chance
	db  0 ; Water Type Chance
	db  0 ; Lightning Type Chance
	db  0 ; Fighting Type Chance
	db  0 ; Psychic Type Chance
	db  0 ; Colorless Type Chance
	db  0 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_EnergyGrassPsychic::
	booster_set COLOSSEUM ; booster pack set
	dw GenerateEnergyBoosterGrassPsychic ; energy or energy generation function

; Card Type Chances
	db  0 ; Grass Type Chance
	db  0 ; Fire Type Chance
	db  0 ; Water Type Chance
	db  0 ; Lightning Type Chance
	db  0 ; Fighting Type Chance
	db  0 ; Psychic Type Chance
	db  0 ; Colorless Type Chance
	db  0 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_RandomEnergies::
	booster_set COLOSSEUM ; booster pack set
	dw GenerateRandomEnergyBooster ; energy or energy generation function

; Card Type Chances
	db  0 ; Grass Type Chance
	db  0 ; Fire Type Chance
	db  0 ; Water Type Chance
	db  0 ; Lightning Type Chance
	db  0 ; Fighting Type Chance
	db  0 ; Psychic Type Chance
	db  0 ; Colorless Type Chance
	db  0 ; Trainer Card Chance
	db  0 ; Energy Card Chance

; The second game's packs. Like there, any type of card is as likely as another

BoosterPack_Premier::
	booster_set PREMIER ; booster pack set
	dw GenerateRandomEnergy ; energy or energy generation function

; Card Type Chances
	db 20 ; Grass Type Chance
	db 20 ; Fire Type Chance
	db 20 ; Water Type Chance
	db 20 ; Lightning Type Chance
	db 20 ; Fighting Type Chance
	db 20 ; Psychic Type Chance
	db 20 ; Colorless Type Chance
	db 20 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_Legends::
	booster_set LEGENDS ; booster pack set
	dw GenerateRandomEnergy ; energy or energy generation function

; Card Type Chances
	db 20 ; Grass Type Chance
	db 20 ; Fire Type Chance
	db 20 ; Water Type Chance
	db 20 ; Lightning Type Chance
	db 20 ; Fighting Type Chance
	db 20 ; Psychic Type Chance
	db 20 ; Colorless Type Chance
	db 20 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_LostIsle::
	booster_set LOST_ISLE ; booster pack set
	dw GenerateRandomEnergy ; energy or energy generation function

; Card Type Chances
	db 20 ; Grass Type Chance
	db 20 ; Fire Type Chance
	db 20 ; Water Type Chance
	db 20 ; Lightning Type Chance
	db 20 ; Fighting Type Chance
	db 20 ; Psychic Type Chance
	db 20 ; Colorless Type Chance
	db 20 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_Assault::
	booster_set ASSAULT ; booster pack set
	dw NULL ; energy or energy generation function

; Card Type Chances
	db 20 ; Grass Type Chance
	db 20 ; Fire Type Chance
	db 20 ; Water Type Chance
	db 20 ; Lightning Type Chance
	db 20 ; Fighting Type Chance
	db 20 ; Psychic Type Chance
	db 20 ; Colorless Type Chance
	db 20 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_Flight::
	booster_set FLIGHT ; booster pack set
	dw NULL ; energy or energy generation function

; Card Type Chances
	db 20 ; Grass Type Chance
	db 20 ; Fire Type Chance
	db 20 ; Water Type Chance
	db 20 ; Lightning Type Chance
	db 20 ; Fighting Type Chance
	db 20 ; Psychic Type Chance
	db 20 ; Colorless Type Chance
	db 20 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_Rocket::
	booster_set ROCKET ; booster pack set
	dw NULL ; energy or energy generation function

; Card Type Chances
	db 20 ; Grass Type Chance
	db 20 ; Fire Type Chance
	db 20 ; Water Type Chance
	db 20 ; Lightning Type Chance
	db 20 ; Fighting Type Chance
	db 20 ; Psychic Type Chance
	db 20 ; Colorless Type Chance
	db 20 ; Trainer Card Chance
	db  0 ; Energy Card Chance

BoosterPack_Ambition::
	booster_set AMBITION ; booster pack set
	dw NULL ; energy or energy generation function

; Card Type Chances
	db 20 ; Grass Type Chance
	db 20 ; Fire Type Chance
	db 20 ; Water Type Chance
	db 20 ; Lightning Type Chance
	db 20 ; Fighting Type Chance
	db 20 ; Psychic Type Chance
	db 20 ; Colorless Type Chance
	db 20 ; Trainer Card Chance
	db  0 ; Energy Card Chance

; which of the second game's sets each card of the first game was in there
SecondGameCardSets:
	table_width 1
	db CARD_SET_ENERGY      ; GRASS_ENERGY
	db CARD_SET_ENERGY      ; FIRE_ENERGY
	db CARD_SET_ENERGY      ; WATER_ENERGY
	db CARD_SET_ENERGY      ; LIGHTNING_ENERGY
	db CARD_SET_ENERGY      ; FIGHTING_ENERGY
	db CARD_SET_ENERGY      ; PSYCHIC_ENERGY
	db CARD_SET_LEGENDS     ; DOUBLE_COLORLESS_ENERGY
	db CARD_SET_AMBITION    ; BULBASAUR
	db CARD_SET_ASSAULT     ; IVYSAUR
	db CARD_SET_PROMOS_2    ; VENUSAUR_LV64
	db CARD_SET_LEGENDS     ; VENUSAUR_LV67
	db CARD_SET_LEGENDS     ; CATERPIE
	db CARD_SET_LEGENDS     ; METAPOD
	db CARD_SET_LEGENDS     ; BUTTERFREE
	db CARD_SET_PREMIER     ; WEEDLE
	db CARD_SET_PREMIER     ; KAKUNA
	db CARD_SET_PREMIER     ; BEEDRILL
	db CARD_SET_LOST_ISLE   ; EKANS
	db CARD_SET_ASSAULT     ; ARBOK
	db CARD_SET_LEGENDS     ; NIDORANF
	db CARD_SET_LEGENDS     ; NIDORINA
	db CARD_SET_LOST_ISLE   ; NIDOQUEEN
	db CARD_SET_PREMIER     ; NIDORANM
	db CARD_SET_PREMIER     ; NIDORINO
	db CARD_SET_LEGENDS     ; NIDOKING
	db CARD_SET_LOST_ISLE   ; ZUBAT
	db CARD_SET_FLIGHT      ; GOLBAT
	db CARD_SET_LOST_ISLE   ; ODDISH
	db CARD_SET_LOST_ISLE   ; GLOOM
	db CARD_SET_LOST_ISLE   ; VILEPLUME
	db CARD_SET_ASSAULT     ; PARAS
	db CARD_SET_ASSAULT     ; PARASECT
	db CARD_SET_ASSAULT     ; VENONAT
	db CARD_SET_PREMIER     ; VENOMOTH
	db CARD_SET_LOST_ISLE   ; BELLSPROUT
	db CARD_SET_LOST_ISLE   ; WEEPINBELL
	db CARD_SET_LOST_ISLE   ; VICTREEBEL
	db CARD_SET_LOST_ISLE   ; GRIMER
	db CARD_SET_LOST_ISLE   ; MUK
	db CARD_SET_LEGENDS     ; EXEGGCUTE
	db CARD_SET_LEGENDS     ; EXEGGUTOR
	db CARD_SET_ASSAULT     ; KOFFING
	db CARD_SET_LOST_ISLE   ; WEEZING
	db CARD_SET_PREMIER     ; TANGELA_LV8
	db CARD_SET_ASSAULT     ; TANGELA_LV12
	db CARD_SET_ROCKET      ; SCYTHER
	db CARD_SET_LOST_ISLE   ; PINSIR
	db CARD_SET_PREMIER     ; CHARMANDER
	db CARD_SET_PREMIER     ; CHARMELEON
	db CARD_SET_PREMIER     ; CHARIZARD
	db CARD_SET_PREMIER     ; VULPIX
	db CARD_SET_PREMIER     ; NINETALES_LV32
	db CARD_SET_ASSAULT     ; NINETALES_LV35
	db CARD_SET_ASSAULT     ; GROWLITHE
	db CARD_SET_PROMOS_2    ; ARCANINE_LV34
	db CARD_SET_LEGENDS     ; ARCANINE_LV45
	db CARD_SET_PREMIER     ; PONYTA
	db CARD_SET_PREMIER     ; RAPIDASH
	db CARD_SET_LOST_ISLE   ; MAGMAR_LV24
	db CARD_SET_ROCKET      ; MAGMAR_LV31
	db CARD_SET_ASSAULT     ; FLAREON_LV22
	db CARD_SET_LEGENDS     ; FLAREON_LV28
	db CARD_SET_LEGENDS     ; MOLTRES_LV35
	db NONE                 ; MOLTRES_LV37 (the second game's is another card)
	db CARD_SET_LOST_ISLE   ; SQUIRTLE
	db CARD_SET_LOST_ISLE   ; WARTORTLE
	db CARD_SET_LEGENDS     ; BLASTOISE
	db CARD_SET_LOST_ISLE   ; PSYDUCK
	db CARD_SET_FLIGHT      ; GOLDUCK
	db CARD_SET_LOST_ISLE   ; POLIWAG
	db CARD_SET_FLIGHT      ; POLIWHIRL
	db CARD_SET_FLIGHT      ; POLIWRATH
	db CARD_SET_LEGENDS     ; TENTACOOL
	db CARD_SET_LEGENDS     ; TENTACRUEL
	db CARD_SET_PREMIER     ; SEEL
	db CARD_SET_PREMIER     ; DEWGONG
	db CARD_SET_LEGENDS     ; SHELLDER
	db CARD_SET_LEGENDS     ; CLOYSTER
	db CARD_SET_PREMIER     ; KRABBY
	db CARD_SET_PREMIER     ; KINGLER
	db CARD_SET_LOST_ISLE   ; HORSEA
	db CARD_SET_LOST_ISLE   ; SEADRA
	db CARD_SET_LEGENDS     ; GOLDEEN
	db CARD_SET_LEGENDS     ; SEAKING
	db CARD_SET_PREMIER     ; STARYU
	db CARD_SET_PREMIER     ; STARMIE
	db CARD_SET_PREMIER     ; MAGIKARP
	db CARD_SET_PREMIER     ; GYARADOS
	db CARD_SET_FLIGHT      ; LAPRAS
	db CARD_SET_ASSAULT     ; VAPOREON_LV29
	db CARD_SET_LEGENDS     ; VAPOREON_LV42
	db CARD_SET_LOST_ISLE   ; OMANYTE
	db CARD_SET_LOST_ISLE   ; OMASTAR
	db CARD_SET_LOST_ISLE   ; ARTICUNO_LV35
	db CARD_SET_PROMOS_2    ; ARTICUNO_LV37
	db CARD_SET_PREMIER     ; PIKACHU_LV12
	db CARD_SET_LOST_ISLE   ; PIKACHU_LV14
	db CARD_SET_PROMOS_2    ; PIKACHU_LV16
	db CARD_SET_PROMOS_2    ; PIKACHU_ALT_LV16
	db CARD_SET_PROMOS_2    ; FLYING_PIKACHU
	db CARD_SET_PROMOS_2    ; SURFING_PIKACHU_LV13
	db CARD_SET_PROMOS_2    ; SURFING_PIKACHU_ALT_LV13
	db CARD_SET_ASSAULT     ; RAICHU_LV40
	db CARD_SET_LOST_ISLE   ; RAICHU_LV45
	db CARD_SET_ASSAULT     ; MAGNEMITE_LV13
	db NONE                 ; MAGNEMITE_LV15 (the second game's is another card)
	db CARD_SET_ASSAULT     ; MAGNETON_LV28
	db CARD_SET_FLIGHT      ; MAGNETON_LV35
	db CARD_SET_LOST_ISLE   ; VOLTORB
	db CARD_SET_LOST_ISLE   ; ELECTRODE_LV35
	db CARD_SET_FLIGHT      ; ELECTRODE_LV42
	db CARD_SET_PROMOS_2    ; ELECTABUZZ_LV20
	db CARD_SET_LEGENDS     ; ELECTABUZZ_LV35
	db CARD_SET_ASSAULT     ; JOLTEON_LV24
	db CARD_SET_LEGENDS     ; JOLTEON_LV29
	db CARD_SET_FLIGHT      ; ZAPDOS_LV40
	db CARD_SET_PREMIER     ; ZAPDOS_LV64
	db CARD_SET_PROMOS_2    ; ZAPDOS_LV68
	db CARD_SET_LEGENDS     ; SANDSHREW
	db CARD_SET_LEGENDS     ; SANDSLASH
	db CARD_SET_PREMIER     ; DIGLETT
	db CARD_SET_PREMIER     ; DUGTRIO
	db CARD_SET_LOST_ISLE   ; MANKEY
	db CARD_SET_LOST_ISLE   ; PRIMEAPE
	db CARD_SET_PREMIER     ; MACHOP
	db CARD_SET_PREMIER     ; MACHOKE
	db CARD_SET_PREMIER     ; MACHAMP
	db CARD_SET_FLIGHT      ; GEODUDE
	db CARD_SET_LEGENDS     ; GRAVELER
	db CARD_SET_LOST_ISLE   ; GOLEM
	db CARD_SET_PREMIER     ; ONIX
	db CARD_SET_FLIGHT      ; CUBONE
	db CARD_SET_FLIGHT      ; MAROWAK_LV26
	db CARD_SET_LEGENDS     ; MAROWAK_LV32
	db CARD_SET_FLIGHT      ; HITMONLEE
	db CARD_SET_PREMIER     ; HITMONCHAN
	db CARD_SET_LEGENDS     ; RHYHORN
	db CARD_SET_LEGENDS     ; RHYDON
	db CARD_SET_LOST_ISLE   ; KABUTO
	db CARD_SET_ASSAULT     ; KABUTOPS
	db CARD_SET_ROCKET      ; AERODACTYL
	db CARD_SET_LEGENDS     ; ABRA
	db CARD_SET_LEGENDS     ; KADABRA
	db CARD_SET_LOST_ISLE   ; ALAKAZAM
	db CARD_SET_PROMOS_2    ; SLOWPOKE_LV9
	db CARD_SET_LOST_ISLE   ; SLOWPOKE_LV18
	db CARD_SET_LOST_ISLE   ; SLOWBRO
	db CARD_SET_PREMIER     ; GASTLY_LV8
	db CARD_SET_ASSAULT     ; GASTLY_LV17
	db CARD_SET_ASSAULT     ; HAUNTER_LV17
	db CARD_SET_PREMIER     ; HAUNTER_LV22
	db CARD_SET_LOST_ISLE   ; GENGAR
	db CARD_SET_PREMIER     ; DROWZEE
	db CARD_SET_PREMIER     ; HYPNO
	db CARD_SET_ASSAULT     ; MR_MIME
	db CARD_SET_LOST_ISLE   ; JYNX
	db CARD_SET_ROCKET      ; MEWTWO_LV53
	db CARD_SET_PROMOS_2    ; MEWTWO_LV60
	db CARD_SET_PROMOS_2    ; MEWTWO_ALT_LV60
	db CARD_SET_PROMOS_2    ; MEW_LV8
	db CARD_SET_PROMOS_2    ; MEW_LV15
	db CARD_SET_ASSAULT     ; MEW_LV23
	db CARD_SET_ASSAULT     ; PIDGEY
	db CARD_SET_FLIGHT      ; PIDGEOTTO
	db CARD_SET_ASSAULT     ; PIDGEOT_LV38
	db CARD_SET_FLIGHT      ; PIDGEOT_LV40
	db CARD_SET_PREMIER     ; RATTATA
	db CARD_SET_PREMIER     ; RATICATE
	db CARD_SET_FLIGHT      ; SPEAROW
	db CARD_SET_ASSAULT     ; FEAROW
	db CARD_SET_ASSAULT     ; CLEFAIRY
	db CARD_SET_LOST_ISLE   ; CLEFABLE
	db CARD_SET_PROMOS_2    ; JIGGLYPUFF_LV12
	db CARD_SET_ASSAULT     ; JIGGLYPUFF_LV13
	db CARD_SET_LEGENDS     ; JIGGLYPUFF_LV14
	db CARD_SET_LEGENDS     ; WIGGLYTUFF
	db NONE                 ; MEOWTH_LV14 (the second game's is another card)
	db CARD_SET_LOST_ISLE   ; MEOWTH_LV15
	db CARD_SET_LOST_ISLE   ; PERSIAN
	db CARD_SET_LEGENDS     ; FARFETCHD
	db CARD_SET_ASSAULT     ; DODUO
	db CARD_SET_ASSAULT     ; DODRIO
	db CARD_SET_AMBITION    ; LICKITUNG
	db CARD_SET_PREMIER     ; CHANSEY
	db CARD_SET_LEGENDS     ; KANGASKHAN
	db CARD_SET_ROCKET      ; TAUROS
	db CARD_SET_ASSAULT     ; DITTO
	db CARD_SET_PREMIER     ; EEVEE
	db CARD_SET_PREMIER     ; PORYGON
	db CARD_SET_PREMIER     ; SNORLAX
	db CARD_SET_LEGENDS     ; DRATINI
	db CARD_SET_LEGENDS     ; DRAGONAIR
	db CARD_SET_PROMOS_2    ; DRAGONITE_LV41
	db CARD_SET_LEGENDS     ; DRAGONITE_LV45
	db CARD_SET_PREMIER     ; PROFESSOR_OAK
	db CARD_SET_ASSAULT     ; IMPOSTER_PROFESSOR_OAK
	db CARD_SET_PREMIER     ; BILL
	db CARD_SET_FLIGHT      ; MR_FUJI
	db CARD_SET_ASSAULT     ; LASS
	db CARD_SET_PROMOS_2    ; IMAKUNI_CARD
	db CARD_SET_LEGENDS     ; POKEMON_TRADER
	db CARD_SET_LEGENDS     ; POKEMON_BREEDER
	db CARD_SET_LOST_ISLE   ; CLEFAIRY_DOLL
	db CARD_SET_LOST_ISLE   ; MYSTERIOUS_FOSSIL
	db CARD_SET_PREMIER     ; ENERGY_RETRIEVAL
	db CARD_SET_PROMOS_2    ; SUPER_ENERGY_RETRIEVAL
	db CARD_SET_PREMIER     ; ENERGY_SEARCH
	db CARD_SET_LEGENDS     ; ENERGY_REMOVAL
	db CARD_SET_LOST_ISLE   ; SUPER_ENERGY_REMOVAL
	db CARD_SET_PREMIER     ; SWITCH
	db CARD_SET_LEGENDS     ; POKEMON_CENTER
	db CARD_SET_LOST_ISLE   ; POKE_BALL
	db CARD_SET_PREMIER     ; SCOOP_UP
	db CARD_SET_LOST_ISLE   ; COMPUTER_SEARCH
	db CARD_SET_PREMIER     ; POKEDEX
	db CARD_SET_LEGENDS     ; PLUSPOWER
	db CARD_SET_LEGENDS     ; DEFENDER
	db CARD_SET_LOST_ISLE   ; ITEM_FINDER
	db CARD_SET_LEGENDS     ; GUST_OF_WIND
	db CARD_SET_ROCKET      ; DEVOLUTION_SPRAY
	db CARD_SET_PREMIER     ; POTION
	db CARD_SET_PREMIER     ; SUPER_POTION
	db CARD_SET_PREMIER     ; FULL_HEAL
	db CARD_SET_LEGENDS     ; REVIVE
	db CARD_SET_FLIGHT      ; MAINTENANCE
	db CARD_SET_FLIGHT      ; POKEMON_FLUTE
	db CARD_SET_ASSAULT     ; GAMBLER
	db CARD_SET_ASSAULT     ; RECYCLE
	assert_table_length NUM_OLD_CARDS
