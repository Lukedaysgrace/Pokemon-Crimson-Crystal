; What the player has done in the card game. Kept in the card block, which is saved
; with the cards (engine/tcg/save.asm), at TCG_sCrimsonProgress. CARD_PROGRESS_* in
; constants/tcg_constants.asm is what is where.

	assert NUM_TCG_OPPONENTS <= 8 * (CARD_PROGRESS_EVENTS - CARD_PROGRESS_WINS)

CheckCardWin::
; [wScriptVar] = a TCG_*_DECK. Returns TRUE if it has been beaten.
	ld b, CARD_PROGRESS_WINS
	jr CheckCardBit

CheckCardEvent::
; [wScriptVar] = a CARD_EVENT_*. Returns TRUE if it has happened.
	ld b, CARD_PROGRESS_EVENTS
	; fallthrough

CheckCardBit:
	call FindCardBit
	and [hl]
	ld a, TRUE
	jr nz, .got_it
	xor a
.got_it
	ld [wScriptVar], a
	jp CloseSRAM

RecordCardWin:
; Remember that TCG_*_DECK [wScriptVar] has been beaten, if there is a collection.
	call CheckCardCollection.Check
	and a
	ret z
	ld b, CARD_PROGRESS_WINS
	jr SetCardBit

SetCardEvent::
; [wScriptVar] = a CARD_EVENT_*
	ld b, CARD_PROGRESS_EVENTS
	; fallthrough

SetCardBit:
	call FindCardBit
	or [hl]
	ld [hl], a
	call SyncLegendaryCardFlag
	jp CloseSRAM

SyncLegendaryCardFlag:
; The duel AI checks its own byte. Keep the Hall of Honor event authoritative,
; including when loading a collection saved before this byte was set.
; The live card bank must already be open.
	ld hl, TCG_sCrimsonProgress + CARD_PROGRESS_EVENTS + CARD_EVENT_LEGENDARY_CARDS / 8
	xor a
	bit CARD_EVENT_LEGENDARY_CARDS % 8, [hl]
	jr z, .store
	inc a
.store
	ld [TCG_sReceivedLegendaryCards], a
	ret

FindCardBit:
; Open the cards' SRAM. hl = the byte and a = the bit for number [wScriptVar] in the
; bits that start at CARD_PROGRESS_* b.
	ld a, BANK(sCardBlock)
	call GetSRAMBank
	ld a, [wScriptVar]
	ld c, a
	srl a
	srl a
	srl a
	add b
	ld e, a
	ld d, 0
	ld hl, TCG_sCrimsonProgress
	add hl, de
	ld a, c
	and 7
	ld c, a
	ld a, 1
	ret z
.shift
	add a
	dec c
	jr nz, .shift
	ret

CountCardMedals::
; Returns [wScriptVar] = how many of the eight Club Masters have been beaten.
	ld hl, .Masters
	ld b, 0
.loop
	ld a, [hli]
	cp -1
	jr z, .done
	push hl
	push bc
	ld [wScriptVar], a
	call CheckCardWin
	pop bc
	pop hl
	ld a, [wScriptVar]
	add b
	ld b, a
	jr .loop
.done
	ld a, b
	ld [wScriptVar], a
	ret

.Masters:
	db TCG_ROCK_CRUSHER_DECK
	db TCG_FLOWER_POWER_DECK
	db TCG_ZAPPING_SELFDESTRUCT_DECK
	db TCG_STRANGE_PSYSHOCK_DECK
	db TCG_GO_GO_RAIN_DANCE_DECK
	db TCG_FIRST_STRIKE_DECK
	db TCG_WONDERS_OF_SCIENCE_DECK
	db TCG_FIRE_CHARGE_DECK
	db -1

CheckCardDeck::
; Returns [wScriptVar] = CARD_DECK_OK, _NO_CARDS or _NONE: whether the player can duel.
	call CheckCardCollection.Check
	and a
	ld a, CARD_DECK_NO_CARDS
	jr z, .got_it
	call GetCardDuelDeck
	cp TCG_PLAYERS_OWN_DECK
	ld a, CARD_DECK_OK
	jr z, .got_it
	ld a, CARD_DECK_NONE
.got_it
	ld [wScriptVar], a
	ret

FindCardCounter:
; Open the cards' SRAM. hl = CARD_COUNTER_* [wScriptVar].
	ld a, BANK(sCardBlock)
	call GetSRAMBank
	ld a, [wScriptVar]
	ld e, a
	ld d, 0
	ld hl, TCG_sCrimsonProgress + CARD_PROGRESS_COUNTERS
	add hl, de
	ret

ReadCardCounter::
	call FindCardCounter
	ld a, [hl]
	ld [wScriptVar], a
	jp CloseSRAM

AddCardCounter::
; Add one, up to 255.
	call FindCardCounter
	inc [hl]
	jr nz, .done
	dec [hl]
.done
	jp CloseSRAM

FindCard:
; Open the cards' SRAM. hl = how many of TCG_CARD_* [wScriptVar] are not in a deck.
; Bit 7 is set if there has never been one.
	ld a, BANK(sCardBlock)
	call GetSRAMBank
	ld a, [wScriptVar]
	ld e, a
	ld d, 0
	ld hl, TCG_sCardCollection
	add hl, de
	ret

TakeCard::
; Take away one TCG_CARD_* [wScriptVar] that is not in a deck.
	call FindCard
	ld a, [hl]
	and a
	jr z, .done
	bit 7, a
	jr nz, .done
	dec [hl]
.done
	jp CloseSRAM

CheckCardToTrade::
; Returns [wScriptVar] = CARD_TO_TRADE_* for the TCG_CARD_* it was.
	call FindCard
	ld a, [hl]
	and a
	jr z, .look_in_decks
	bit 7, a
	ld b, CARD_TO_TRADE_LOOSE
	jr z, .got_it
.look_in_decks
	ld a, [wScriptVar]
	ld d, a
	ld hl, TCG_sDeck1Cards
	ld e, TCG_NUM_DECKS
.deck
	ld c, 0
.card
	ld a, [hli]
	cp d
	call z, .IsOldCard
	ld b, CARD_TO_TRADE_IN_DECK
	jr z, .got_it
	inc c
	ld a, c
	cp TCG_DECK_SIZE
	jr nz, .card
	push de
	ld de, TCG_sDeck2Cards - TCG_sDeck1Cards - TCG_DECK_SIZE
	add hl, de
	pop de
	dec e
	jr nz, .deck
	ld b, CARD_TO_TRADE_NONE
.got_it
	ld a, b
	ld [wScriptVar], a
	jp CloseSRAM

.IsOldCard:
; hl = just after card c of a deck. Returns z if the high bit of its number is 0. These
; bits are after all of the cards, the first one in bit 0.
	push hl
	push bc
	ld a, c
	and 7
	ld b, a
	ld a, c
	srl a
	srl a
	srl a
	add TCG_DECK_SIZE - 1
	sub c
	ld c, a
	ld a, b
	ld b, 0
	add hl, bc
	ld b, a
	inc b
	ld a, [hl]
.shift
	rrca
	dec b
	jr nz, .shift
	sbc a ; the bit that came out
	and a
	pop bc
	pop hl
	ret

CountLooseEnergy::
; Returns [wScriptVar] = how many Energy cards are not in a deck.
	ld a, TCG_CARD_GRASS_ENERGY
	ld [wScriptVar], a
	call FindCard
	lb bc, 0, TCG_CARD_DOUBLE_COLORLESS_ENERGY - TCG_CARD_GRASS_ENERGY + 1
.loop
	ld a, [hli]
	bit 7, a
	jr nz, .next
	add b
	ld b, a
	jr nc, .next
	ld b, -1
.next
	dec c
	jr nz, .loop
	ld a, b
	ld [wScriptVar], a
	jp CloseSRAM

TakeLooseEnergy::
	ld a, TCG_CARD_GRASS_ENERGY
	ld [wScriptVar], a
	call FindCard
	ld c, TCG_CARD_DOUBLE_COLORLESS_ENERGY - TCG_CARD_GRASS_ENERGY + 1
.loop
	bit 7, [hl]
	jr nz, .next
	ld [hl], 0
.next
	inc hl
	dec c
	jr nz, .loop
	jp CloseSRAM

CheckCardEventA:
; a = CARD_EVENT_*. Returns nz if it has happened.
	ld [wScriptVar], a
	call CheckCardEvent
	jr AndScriptVar

CheckCardWinA:
; a = TCG_*_DECK. Returns nz if it has been beaten.
	ld [wScriptVar], a
	call CheckCardWin
	; fallthrough

AndScriptVar:
	ld a, [wScriptVar]
	and a
	ret

; medals the player has when Ronald wants to duel
RONALD_MEDALS_1 EQU 2
RONALD_MEDALS_2 EQU 5

PickClubVisitor::
; Who else is in a club's entrance? Returns [wScriptVar] = CLUB_VISITOR_*.
	call CheckCardCollection.Check
	and a
	jr z, .got_it ; CLUB_VISITOR_NONE
	ld a, CARD_EVENT_MET_RONALD
	call CheckCardEventA
	jr z, .ronald
	call CountCardMedals
	ld a, [wScriptVar]
	cp RONALD_MEDALS_1
	jr c, .imakuni
	push af
	ld a, TCG_IM_RONALD_DECK
	call CheckCardWinA
	pop bc
	jr z, .ronald
	ld a, b
	cp RONALD_MEDALS_2
	jr c, .imakuni
	ld a, TCG_POWERFUL_RONALD_DECK
	call CheckCardWinA
	jr z, .ronald
	; once he has lost the Legendary Cards he comes for the fun of it
	ld a, CARD_EVENT_LEGENDARY_CARDS
	call CheckCardEventA
	jr z, .imakuni
	call Random
	cp 256 / 6
	jr c, .ronald
.imakuni
	call Random
	cp 256 / 6
	ld a, CLUB_VISITOR_IMAKUNI
	jr c, .got_it
	xor a
	assert CLUB_VISITOR_NONE == 0
	jr .got_it

.ronald
	ld a, CLUB_VISITOR_RONALD
.got_it
	ld [wScriptVar], a
	ret

; The Challenge Cup

FIRST_CLUB_MEMBER_DECK EQU TCG_MUSCLES_FOR_BRAINS_DECK
NUM_CLUB_MEMBERS EQU TCG_IMAKUNI_DECK - FIRST_CLUB_MEMBER_DECK

CheckCardCup::
; Returns [wScriptVar] = TRUE if the next Challenge Cup can be entered. The first ones
; are held once the player has some medals, and all the others after the Dome.
	ld a, CARD_COUNTER_CUPS
	ld [wScriptVar], a
	call ReadCardCounter
	ld a, [wScriptVar]
	cp 2
	jr nc, .champion
	and a
	ld b, 3
	jr z, .medals
	ld b, 5
.medals
	push bc
	call CountCardMedals
	pop bc
	ld a, [wScriptVar]
	cp b
	ld a, FALSE
	jr c, .got_it
	ld a, TRUE
.got_it
	ld [wScriptVar], a
	ret

.champion
	ld a, CARD_EVENT_LEGENDARY_CARDS
	ld [wScriptVar], a
	jp CheckCardEvent

PickCupOpponent::
; [wScriptVar] = the round, from 0. Pick somebody new and get everything ready for them:
; the map's CUP_OPPONENT_OBJECT will look like them, and wStringBuffer3 is their name.
; The last opponent of the first two cups is Ronald.
	ld a, [wScriptVar]
	ld c, a
	cp CARD_CUP_ROUNDS - 1
	jr nz, .anybody
	ld a, CARD_COUNTER_CUPS
	ld [wScriptVar], a
	push bc
	call ReadCardCounter
	pop bc
	ld a, [wScriptVar]
	cp 2
	jr nc, .anybody
	ld b, TCG_INVINCIBLE_RONALD_DECK
	jr .picked

.anybody
	call Random
	and 31
	cp NUM_CLUB_MEMBERS
	jr nc, .anybody
	add FIRST_CLUB_MEMBER_DECK
	ld b, a
	call OpenCup
	ld d, c
.check
	ld a, d
	and a
	jr z, .picked
	dec d
	ld a, [hli]
	cp b
	jr z, .anybody
	jr .check

.picked
	call OpenCup
	ld e, c
	ld d, 0
	add hl, de
	ld [hl], b
	ld a, b
	ld [TCG_sCrimsonProgress + CARD_PROGRESS_CUP + CARD_CUP_ROUNDS], a ; for GetCardClubSprite
	call CloseSRAM
	push bc
	call GetCupOpponent
	inc hl ; character
	ld a, [hl]
	; the object's palette: high nybble of its color and type
	swap a
	ld b, a
	ld hl, wPlayerObject + (CUP_OPPONENT_OBJECT - 1) * (wMap2Object - wMap1Object) + MAPOBJECT_COLOR
	ld a, [hl]
	and $f
	or b
	ld [hl], a
	pop bc
	jr CopyCupOpponentName

ShowCupOpponentName::
; [wScriptVar] = the round, from 0. The name goes to wStringBuffer3.
	call SetCupDeck
	ld a, [wScriptVar]
	ld b, a
	; fallthrough

CopyCupOpponentName:
; b = TCG_*_DECK
	call GetCupOpponent
	inc hl
	inc hl
	ld de, wStringBuffer3
	ld bc, CUP_NAME_LENGTH
	jp CopyBytes

SetCupDeck::
; [wScriptVar] = the round, from 0. Returns the deck of the opponent in it.
	call OpenCup
	ld a, [wScriptVar]
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	ld [wScriptVar], a
	jp CloseSRAM

OpenCup:
; Open the cards' SRAM. hl = the decks of this cup's opponents. Preserves bc, de.
	ld a, BANK(sCardBlock)
	call GetSRAMBank
	ld hl, TCG_sCrimsonProgress + CARD_PROGRESS_CUP
	ret

GetCupOpponent:
; b = TCG_*_DECK -> hl = their entry in CupOpponents
	ld hl, CupOpponents.Ronald
	ld a, b
	cp TCG_INVINCIBLE_RONALD_DECK
	ret z
	sub FIRST_CLUB_MEMBER_DECK
	ld hl, CupOpponents
	ld bc, CUP_NAME_LENGTH + 2
	jp AddNTimes

CheckNewCardEverOwned:
; [wScriptVar] = a TCG_NEW_CARD_*. Returns z if the player has never had one.
	ld hl, TCG_sCardCollection + $100
	jr CheckCardEverOwned.got_page

CheckCardEverOwned:
; [wScriptVar] = a TCG_CARD_*. Returns z if the player has never had one.
	ld hl, TCG_sCardCollection
.got_page
	ld a, BANK(sCardBlock)
	call GetSRAMBank
	ld a, [wScriptVar]
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	call CloseSRAM
	cpl
	bit 7, a
	ret

GetCupPrize:
; What the cup being won is worth. The first ones have a prize each. After that it is a
; card that the player has never had, or any of them once there is none left.
; Returns [wScriptVar] = the card, with carry if it is a TCG_NEW_CARD_*.
	ld a, CARD_COUNTER_CUPS
	ld [wScriptVar], a
	call ReadCardCounter
	ld a, [wScriptVar]
	cp .Others - .Prizes
	jr c, .got_prize
	ld b, .NewCards - .Prizes
	ld c, .End - .NewCards
	call .FindNew
	jr z, .got_prize
	ld b, .Others - .Prizes
	ld c, .NewCards - .Others
	call .FindNew
	jr z, .got_prize
.random
	call Random
	and 63
	cp .End - .Prizes
	jr nc, .random
.got_prize
	call .Get
	ld a, e
	cp .NewCards - .Prizes
	ccf
	ret

.FindNew:
; Look at c prizes from number b on. Returns z and a = its number if there is one that the
; player has never had.
	push bc
	ld a, b
	call .Get
	ld a, e
	cp .NewCards - .Prizes
	jr nc, .new
	call CheckCardEverOwned
	jr .checked
.new
	call CheckNewCardEverOwned
.checked
	pop bc
	ld a, b
	ret z
	inc b
	dec c
	jr nz, .FindNew
	inc c ; nz
	ret

.Get:
; [wScriptVar] = prize number a. Returns that number in e.
	ld e, a
	ld d, 0
	ld hl, .Prizes
	add hl, de
	ld a, [hl]
	ld [wScriptVar], a
	ret

.Prizes:
	db TCG_CARD_MEWTWO_LV60
	db TCG_CARD_MEW_LV8
	; TCG gave these two away over Card Pop! only
	db TCG_CARD_VENUSAUR_LV64
	db TCG_CARD_MEW_LV15
.Others:
	db TCG_CARD_ARCANINE_LV34
	db TCG_CARD_PIKACHU_LV16
	db TCG_CARD_SURFING_PIKACHU_LV13
	db TCG_CARD_ELECTABUZZ_LV20
	db TCG_CARD_SLOWPOKE_LV9
	db TCG_CARD_JIGGLYPUFF_LV12
	db TCG_CARD_SUPER_ENERGY_RETRIEVAL
.NewCards: ; the second game's cards that are in none of its packs
	db TCG_NEW_CARD_GRS_MEWTWO
	db TCG_NEW_CARD_LUGIA
	db TCG_NEW_CARD_VENUSAUR_ALT_LV67
	db TCG_NEW_CARD_CHARIZARD_ALT_LV76
	db TCG_NEW_CARD_MOLTRES_LV40
	db TCG_NEW_CARD_BLASTOISE_ALT_LV52
	db TCG_NEW_CARD_MAGIKARP_LV10
	db TCG_NEW_CARD_OMASTAR_LV36
	db TCG_NEW_CARD_MARILL
	db TCG_NEW_CARD_PIKACHU_LV13
	db TCG_NEW_CARD_FLYING_PIKACHU_ALT_LV12
	db TCG_NEW_CARD_DIGLETT_LV16
	db TCG_NEW_CARD_DUGTRIO_LV40
	db TCG_NEW_CARD_MANKEY_ALT_LV7
	db TCG_NEW_CARD_MACHAMP_LV54
	db TCG_NEW_CARD_GOLEM_LV37
	db TCG_NEW_CARD_ALAKAZAM_LV45
	db TCG_NEW_CARD_GENGAR_LV40
	db TCG_NEW_CARD_MEWTWO_LV30
	db TCG_NEW_CARD_DARK_PERSIAN_ALT_LV28
	db TCG_NEW_CARD_FARFETCHD_ALT_LV20
	db TCG_NEW_CARD_KANGASKHAN_LV38
	db TCG_NEW_CARD_COOL_PORYGON
	db TCG_NEW_CARD_HUNGRY_SNORLAX
	db TCG_NEW_CARD_DRAGONITE_LV43
	db TCG_NEW_CARD_TOGEPI
	db TCG_NEW_CARD_COMPUTER_ERROR
	db TCG_NEW_CARD_BILLS_COMPUTER
	db TCG_NEW_CARD_HERE_COMES_TEAM_ROCKET
	db TCG_NEW_CARD_MEOWTH_GB2_LV14
.End:
	assert .End - .Prizes <= 64

CollectorsNextCard::
; What the collector in the Fighting Club wants next. Returns [wScriptVar] = the
; TCG_CARD_*, or 0 if he has everything, and its name in wStringBuffer3.
	ld a, CARD_COUNTER_GIFTS
	ld [wScriptVar], a
	call ReadCardCounter
	ld a, [wScriptVar]
	ld hl, .Cards
	ld bc, .Second - .Cards
	call AddNTimes
	ld a, [hli]
	ld [wScriptVar], a
	and a
	ret z
	ld de, wStringBuffer3
	ld bc, .Second - .Cards - 1
	jp CopyBytes

.Cards:
	db TCG_CARD_GRAVELER, "GRAVELER@"
.Second:
	db TCG_CARD_OMASTAR,  "OMASTAR@@"
	db TCG_CARD_PARASECT, "PARASECT@"
	db TCG_CARD_RAPIDASH, "RAPIDASH@"
	db TCG_CARD_WEEZING,  "WEEZING@@"
	db 0

INCLUDE "data/tcg/cup_opponents.asm"

CardClubNoDeckScript::
; for a duelist, instead of a duel. [wScriptVar] is from CheckCardDeck.
	ifequal CARD_DECK_NONE, .NoDeck
	writetext .NoCardsText
	waitbutton
	closetext
	end

.NoDeck:
	writetext .NoDeckText
	waitbutton
	closetext
	end

.NoCardsText:
	text "But you don't have"
	line "any cards!"

	para "DR. MASON gives"
	line "beginners a deck."

	para "His laboratory is"
	line "in CHERRYGROVE."
	done

.NoDeckText:
	text "But you haven't"
	line "chosen a deck!"

	para "You need 60 cards."
	line "Look in your DUEL"
	cont "CASE."
	done

INCLUDE "engine/tcg/visitors.asm"
