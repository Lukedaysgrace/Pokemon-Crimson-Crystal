; Follower dialogue. These are placeholder lines for Crimson Crystal; the
; selection logic is in engine/overworld/follower_talk.asm.
; wStringBuffer1 holds the follower's nickname.

FollowerGenericTexts:
	dw FollowerGenericText1
	dw FollowerGenericText2
	dw FollowerGenericText3
	dw FollowerGenericText4
.end

FollowerHappinessTexts:
; threshold (at least), text
	dbw 250, FollowerHappiness250Text
	dbw 200, FollowerHappiness200Text
	dbw 150, FollowerHappiness150Text
	dbw 100, FollowerHappiness100Text
	dbw 70, FollowerHappiness70Text
	dbw 50, FollowerHappiness50Text
	dbw 20, FollowerHappiness20Text
	dbw 0, FollowerHappiness0Text

FollowerTypeTexts:
	dbw FIRE, FollowerFireTypeText
	dbw WATER, FollowerWaterTypeText
	dbw GRASS, FollowerGrassTypeText
	dbw ELECTRIC, FollowerElectricTypeText
	dbw GHOST, FollowerGhostTypeText
	dbw DRAGON, FollowerDragonTypeText
	dbw FLYING, FollowerFlyingTypeText
	db -1

FollowerMapTexts:
; map group, map number, text (first match wins)
	db GROUP_NEW_BARK_TOWN, MAP_NEW_BARK_TOWN
	dw FollowerNewBarkText
	db -1

FollowerGenericText1:
	text_ram wStringBuffer1
	text " is"
	line "happily following"
	cont "you."
	done

FollowerGenericText2:
	text_ram wStringBuffer1
	text " looks"
	line "around curiously."
	done

FollowerGenericText3:
	text_ram wStringBuffer1
	text " is"
	line "keeping close"
	cont "behind you."
	done

FollowerGenericText4:
	text_ram wStringBuffer1
	text " is"
	line "humming to itself."
	done

FollowerHappiness250Text:
	text_ram wStringBuffer1
	text " adores"
	line "you!"
	done

FollowerHappiness200Text:
	text_ram wStringBuffer1
	text " seems"
	line "really happy!"
	done

FollowerHappiness150Text:
	text_ram wStringBuffer1
	text " is"
	line "in a good mood."
	done

FollowerHappiness100Text:
	text_ram wStringBuffer1
	text " seems"
	line "content."
	done

FollowerHappiness70Text:
	text_ram wStringBuffer1
	text " is"
	line "warming up to you."
	done

FollowerHappiness50Text:
	text_ram wStringBuffer1
	text " is"
	line "watching you."
	done

FollowerHappiness20Text:
	text_ram wStringBuffer1
	text " looks"
	line "a little distant."
	done

FollowerHappiness0Text:
	text_ram wStringBuffer1
	text " is"
	line "ignoring you…"
	done

FollowerMorningText:
	text_ram wStringBuffer1
	text " is"
	line "still yawning."
	done

FollowerDayText:
	text_ram wStringBuffer1
	text " is"
	line "enjoying the day."
	done

FollowerEveningText:
	text_ram wStringBuffer1
	text " is"
	line "watching the"
	cont "sunset."
	done

FollowerNightText:
	text_ram wStringBuffer1
	text " is"
	line "staring at the"
	cont "night sky."
	done

FollowerHometownText:
	text_ram wStringBuffer1
	text " seems"
	line "to remember this"
	cont "place."
	done

FollowerGrassText:
	text_ram wStringBuffer1
	text " is"
	line "rustling through"
	cont "the grass."
	done

FollowerIceText:
	text_ram wStringBuffer1
	text " is"
	line "trying not to slip."
	done

FollowerWaterText:
	text_ram wStringBuffer1
	text " is"
	line "gazing at the"
	cont "water."
	done

FollowerFireTypeText:
	text_ram wStringBuffer1
	text " is"
	line "giving off a gentle"
	cont "warmth."
	done

FollowerWaterTypeText:
	text_ram wStringBuffer1
	text " wants"
	line "to go swimming."
	done

FollowerGrassTypeText:
	text_ram wStringBuffer1
	text " is"
	line "soaking up the"
	cont "sunlight."
	done

FollowerElectricTypeText:
	text_ram wStringBuffer1
	text "'s fur"
	line "is crackling."
	done

FollowerGhostTypeText:
	text_ram wStringBuffer1
	text " is"
	line "flickering in and"
	cont "out of view."
	done

FollowerDragonTypeText:
	text_ram wStringBuffer1
	text " lets"
	line "out a proud roar."
	done

FollowerFlyingTypeText:
	text_ram wStringBuffer1
	text " is"
	line "watching the birds."
	done

FollowerNewBarkText:
	text_ram wStringBuffer1
	text " is"
	line "sniffing the sea"
	cont "breeze."
	done

FollowerPoisonedText:
	text_ram wStringBuffer1
	text " is"
	line "shivering from the"
	cont "poison."
	done

FollowerBurnedText:
	text_ram wStringBuffer1
	text "'s burn"
	line "looks painful."
	done

FollowerFrostbiteText:
	text_ram wStringBuffer1
	text " is"
	line "numb from the"
	cont "frostbite."
	done

FollowerParalyzedText:
	text_ram wStringBuffer1
	text " can"
	line "barely move…"
	done

FollowerLowHPText:
	text_ram wStringBuffer1
	text " is"
	line "exhausted…"
	done

FollowerSlidIceText:
	text_ram wStringBuffer1
	text " is"
	line "dizzy from sliding"
	cont "on the ice."
	done

FollowerWalkedIceText:
	text_ram wStringBuffer1
	text " walked"
	line "on the ice without"
	cont "slipping!"
	done

FollowerFloatedIceText:
	text_ram wStringBuffer1
	text " floated"
	line "right over the ice."
	done

FollowerLedgeText:
	text_ram wStringBuffer1
	text " had"
	line "fun jumping down"
	cont "the ledge!"
	done
