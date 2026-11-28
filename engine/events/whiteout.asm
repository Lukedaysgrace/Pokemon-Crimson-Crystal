; LoseWhiteOutMoney results in wScriptVar
	const_def
	const WHITEOUT_NO_MONEY_LOST   ; 0 (wild battles, poison, no money)
	const WHITEOUT_LOST_TO_TRAINER ; 1

Script_BattleWhiteout::
	callasm BattleBGMap
	sjump Script_Whiteout

Script_OverworldWhiteout::
	refreshscreen
	callasm OverworldBGMap

Script_Whiteout:
	checkflag ENGINE_BUG_CONTEST_TIMER
	iftrue .bug_contest
	callasm LoseWhiteOutMoney
	ifequal WHITEOUT_LOST_TO_TRAINER, .trainer_text
	writetext .WhitedOutText
	sjump .text_done

.trainer_text
	writetext .WhitedOutToTrainerText
.text_done
	waitbutton
	special FadeOutPalettes
	pause 40
	special HealParty
	callasm GetWhiteoutSpawn
	farscall Script_AbortBugContest
	special WarpToSpawnPoint
	newloadmap MAPSETUP_WARP
	endall

.bug_contest
; No money is lost during the Bug-Catching Contest.
	writetext .WhitedOutText
	waitbutton
	special FadeOutPalettes
	pause 40
	special HealParty
	jumpstd bugcontestresultswarp

.WhitedOutText:
	; is out of useable #MON!  whited out!
	text_far UnknownText_0x1c0a4e
	text_end

.WhitedOutToTrainerText:
	; paid ¥X to the winner. whited out!
	text_far _WhitedOutToTrainerText
	text_end

OverworldBGMap:
	call ClearPalettes
	call ClearScreen
	call WaitBGMap2
	call HideSprites
	call RotateThreePalettesLeft
	ret

BattleBGMap:
	ld b, SCGB_BATTLE_GRAYSCALE
	call GetSGBLayout
	call SetPalettes
	ret

LoseWhiteOutMoney:
; Gen 3+ whiteout penalty, instead of halving the player's money:
; lose (badge factor) x (highest party level), capped at the money on hand.
; Only losing to a trainer costs money; wild battles and poison don't.
; The amount lost is left in hMoneyTemp for the whiteout text.
	farcall StubbedTrainerRankings_WhiteOuts

	; Read and clear the "lost a battle" flags, so they can't leak
	; into a later overworld whiteout.
	ld hl, wLostBattleScriptFlags
	ld a, [hl]
	ld [hl], 0
	ld hl, wScriptVar
	ld [hl], WHITEOUT_NO_MONEY_LOST
	bit 0, a ; bit 0 of wBattleScriptFlags = trainer battle
	ret z

	; No money, nothing to lose.
	ld de, wMoney
	ld a, [de]
	inc de
	ld b, a
	ld a, [de]
	inc de
	or b
	ld b, a
	ld a, [de]
	or b
	ret z
	ld [hl], WHITEOUT_LOST_TO_TRAINER

	; Badge count (Johto + Kanto), capped at 8.
	ld hl, wBadges
	ld b, 2
	call CountSetBits
	cp 8 + 1
	jr c, .got_badges
	ld a, 8
.got_badges
	ld e, a
	ld d, 0
	ld hl, .PayoutBadgeFactors
	add hl, de
	ld a, [hl]
	ldh [hMultiplier], a

	; Highest level in the party.
	ld b, 1
	ld a, [wPartyCount]
	and a
	jr z, .got_level
	ld c, a
	ld hl, wPartyMon1Level
	ld de, PARTYMON_STRUCT_LENGTH
.level_loop
	ld a, [hl]
	cp b
	jr c, .not_higher
	ld b, a
.not_higher
	add hl, de
	dec c
	jr nz, .level_loop
.got_level

	; hMoneyTemp = factor x level
	xor a
	ldh [hMultiplicand + 0], a
	ldh [hMultiplicand + 1], a
	ld a, b
	ldh [hMultiplicand + 2], a
	call Multiply
	ldh a, [hProduct + 1]
	ldh [hMoneyTemp + 0], a
	ldh a, [hProduct + 2]
	ldh [hMoneyTemp + 1], a
	ldh a, [hProduct + 3]
	ldh [hMoneyTemp + 2], a

	; Never lose more than the player has.
	ld bc, hMoneyTemp
	ld de, wMoney
	farcall CompareMoney
	jr nc, .take_money
	ld a, [wMoney + 0]
	ldh [hMoneyTemp + 0], a
	ld a, [wMoney + 1]
	ldh [hMoneyTemp + 1], a
	ld a, [wMoney + 2]
	ldh [hMoneyTemp + 2], a

.take_money
	ld bc, hMoneyTemp
	ld de, wMoney
	farcall TakeMoney
	ret

.PayoutBadgeFactors:
; indexed by badge count (0-8)
	db   8 ; 0 badges
	db  16 ; 1 badge
	db  24 ; 2 badges
	db  36 ; 3 badges
	db  48 ; 4 badges
	db  64 ; 5 badges (Gen 3/4 used 60)
	db  80 ; 6 badges
	db 100 ; 7 badges
	db 120 ; 8+ badges

GetWhiteoutSpawn:
	ld a, [wLastSpawnMapGroup]
	ld d, a
	ld a, [wLastSpawnMapNumber]
	ld e, a
	farcall IsSpawnPoint
	ld a, c
	jr c, .yes
	xor a ; SPAWN_HOME

.yes
	ld [wDefaultSpawnpoint], a
	ret
