AddPhoneNumber::
; Add contact c. Return carry if it's already there. There is room for all.
	call CheckCellNum
	ret c
	ld b, SET_FLAG
	jr PhoneContactFlagAction

DelCellNum::
; Delete contact c. Return carry if it isn't there.
	call CheckCellNum
	ccf
	ret c
	ld b, RESET_FLAG
	; fallthrough

PhoneContactFlagAction:
	push bc
	ld hl, wPhoneList
	ld e, c
	ld d, 0
	call FlagAction
	pop bc
	and a
	ret

CheckCellNum::
; Return carry if contact c's number is in the phone. Preserves bc and de.
	call UpgradePhoneList
	push bc
	push de
	ld hl, wPhoneList
	ld e, c
	ld d, 0
	ld b, CHECK_FLAG
	call FlagAction
	pop de
	pop bc
	ret z
	scf
	ret

UpgradePhoneList:
; Convert the list of ten contacts of a new game or an older save to flags.
; Preserves bc and de.
	ld hl, wPhoneList + PHONE_LIST_FORMAT
	ld a, [hl]
	cp PHONE_LIST_FLAGS
	ret z
	push bc
	push de
	; copy the list to the stack, as the flags go in its place
	ld hl, wPhoneList
	ld c, OLD_CONTACT_LIST_SIZE / 2
.push_loop
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	push de
	dec c
	jr nz, .push_loop
	ld hl, wPhoneList
	ld bc, OLD_CONTACT_LIST_SIZE
	xor a
	call ByteFill
	ld a, PHONE_LIST_FLAGS
	ld [wPhoneList + PHONE_LIST_FORMAT], a
	ld b, OLD_CONTACT_LIST_SIZE / 2
.pop_loop
	pop de
	ld c, d
	push de
	call .add
	pop de
	ld c, e
	call .add
	dec b
	jr nz, .pop_loop
	pop de
	pop bc
	ret

.add
	ld a, c
	and a
	ret z
	cp NUM_PHONE_CONTACTS
	ret nc
	push bc
	ld b, SET_FLAG
	call PhoneContactFlagAction
	pop bc
	ret

GetPhoneContact:
; Return contact number a (from 0) of the phone's list in a, or 0 and z if
; there are fewer. They are in PHONE_* order.
	ld b, a
	inc b
	ld c, 1
.loop
	call CheckCellNum
	jr nc, .next
	dec b
	jr z, .got_it
.next
	inc c
	ld a, c
	cp NUM_PHONE_CONTACTS
	jr c, .loop
	xor a
	ret

.got_it
	ld a, c
	and a
	ret

CountPhoneContacts:
; Return how many numbers are in the phone in b.
	lb bc, 0, 1
.loop
	call CheckCellNum
	jr nc, .next
	inc b
.next
	inc c
	ld a, c
	cp NUM_PHONE_CONTACTS
	jr c, .loop
	ret

CheckPhoneCall::
; Check if the phone is ringing in the overworld.

	call CheckStandingOnEntrance
	jr z, .no_call

	call .timecheck
	nop
	jr nc, .no_call

	call Random
	ld b, a
	and 50 percent
	cp b
	jr nz, .no_call

	call GetMapPhoneService
	and a
	jr nz, .no_call

	call ChooseRandomCaller
	jr nc, .no_call

	ld e, a
	call LoadCallerScript
	ld a, BANK(Script_ReceivePhoneCall)
	ld hl, Script_ReceivePhoneCall
	call CallScript
	scf
	ret

.no_call
	xor a
	ret

.timecheck
	farcall CheckReceiveCallTimer
	ret

CheckPhoneContactTimeOfDay:
	push hl
	push bc
	push de
	push af

	farcall CheckTime
	pop af
	and ANYTIME
	and c

	pop de
	pop bc
	pop hl
	ret

ChooseRandomCaller:
; Return a contact who can call now in a, and carry. No carry if nobody can.
	farcall CheckTime
	ld a, c
	ld [wCheckedTime], a
	ld b, -1 ; more than there are
	call .FindCaller
	ld a, c
	and a
	ret z
	call RandomRange
	ld b, a
	call .FindCaller
	scf
	ret

.FindCaller:
; Skip b callers and return the next one in a. If there aren't that many, c is
; how many there are.
	ld c, 0
	ld e, 1
.loop
	push bc
	push de
	ld c, e
	call .CanCall
	pop de
	pop bc
	jr nc, .next
	ld a, c
	cp b
	ld a, e
	ret z
	inc c
.next
	inc e
	ld a, e
	cp NUM_PHONE_CONTACTS
	jr c, .loop
	ret

.CanCall:
; Return carry if contact c is in the phone, calls at this time of day, and
; isn't on this map.
	call CheckCellNum
	ret nc
	ld a, c
	ld hl, PhoneContacts + PHONE_CONTACT_SCRIPT2_TIME
	ld bc, PHONE_CONTACT_SIZE
	call AddNTimes
	ld a, [wCheckedTime]
	and [hl]
	ret z
	ld bc, PHONE_CONTACT_MAP_GROUP - PHONE_CONTACT_SCRIPT2_TIME
	add hl, bc
	ld a, [wMapGroup]
	cp [hl]
	jr nz, .different_map
	inc hl
	ld a, [wMapNumber]
	cp [hl]
	ret z
.different_map
	scf
	ret

CheckSpecialPhoneCall::
	ld a, [wSpecialPhoneCallID]
	and a
	jr z, .NoPhoneCall

	dec a
	ld c, a
	ld b, 0
	ld hl, SpecialPhoneCallList
	ld a, 6
	call AddNTimes
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call _hl_
	jr nc, .NoPhoneCall

	call .DoSpecialPhoneCall
	inc hl
	inc hl
	ld a, [hli]
	ld e, a
	push hl
	call LoadCallerScript
	pop hl
	ld de, wCallerContact + PHONE_CONTACT_SCRIPT2_BANK
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	ld a, BANK(.script)
	ld hl, .script
	call CallScript
	scf
	ret
.NoPhoneCall:
	xor a
	ret

.script
	pause 30
	sjump Script_ReceivePhoneCall

.DoSpecialPhoneCall:
	ld a, [wSpecialPhoneCallID]
	dec a
	ld c, a
	ld b, 0
	ld hl, SpecialPhoneCallList
	ld a, 6
	call AddNTimes
	ret

SpecialCallOnlyWhenOutside:
	ld a, [wEnvironment]
	cp TOWN
	jr z, .outside
	cp ROUTE
	jr z, .outside
	xor a
	ret

.outside
	scf
	ret

SpecialCallWhereverYouAre:
	scf
	ret

Function90199:
	; Don't do the call if you're in a link communication
	ld a, [wLinkMode]
	and a
	jr nz, .OutOfArea
	; If you're in an area without phone service, don't do the call
	call GetMapPhoneService
	and a
	jr nz, .OutOfArea
	; If the person can't take a call at that time, don't do the call
	ld a, b
	ld [wCurCaller], a
	ld hl, PhoneContacts
	ld bc, PHONE_CONTACT_SIZE
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, PHONE_CONTACT_SCRIPT1_TIME
	add hl, de
	ld a, [hl]
	call CheckPhoneContactTimeOfDay
	jr z, .OutOfArea
	; If we're in the same map as the person we're calling,
	; use the "Just talk to that person" script.
	ld hl, PHONE_CONTACT_MAP_GROUP
	add hl, de
	ld a, [wMapGroup]
	cp [hl]
	jr nz, .GetPhoneScript
	ld hl, PHONE_CONTACT_MAP_NUMBER
	add hl, de
	ld a, [wMapNumber]
	cp [hl]
	jr nz, .GetPhoneScript
	ld b, BANK(PhoneScript_JustTalkToThem)
	ld hl, PhoneScript_JustTalkToThem
	jr .DoPhoneCall

.GetPhoneScript:
	ld hl, PHONE_CONTACT_SCRIPT1_BANK
	add hl, de
	ld b, [hl]
	ld hl, PHONE_CONTACT_SCRIPT1_ADDR_LO
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jr .DoPhoneCall

.OutOfArea:
	ld b, BANK(UnknownScript_0x90209)
	ld de, UnknownScript_0x90209
	jp ExecuteCallbackScript

.DoPhoneCall:
	ld a, b
	ld [wPhoneScriptBank], a
	ld a, l
	ld [wPhoneCaller], a
	ld a, h
	ld [wPhoneCaller + 1], a
	ld b, BANK(UnknownScript_0x90205)
	ld de, UnknownScript_0x90205
	jp ExecuteCallbackScript

UnknownScript_0x90205:
	memcall wPhoneScriptBank
	return

UnknownScript_0x90209:
	scall UnknownScript_0x90657
	return

LoadCallerScript:
	nop
	nop
	ld a, e
	ld [wCurCaller], a
	and a
	jr nz, .actualcaller
	ld a, BANK(WrongNumber)
	ld hl, WrongNumber
	jr .proceed

.actualcaller
	ld hl, PhoneContacts
	ld bc, PHONE_CONTACT_SIZE
	ld a, e
	call AddNTimes
	ld a, BANK(PhoneContacts)
.proceed
	ld de, wCallerContact
	ld bc, PHONE_CONTACT_SIZE
	call FarCopyBytes
	ret

WrongNumber:
	db TRAINER_NONE, PHONE_00
	dba .script
.script
	writetext .text
	end
.text
	; Huh? Sorry, wrong number!
	text_far UnknownText_0x1c5565
	text_end

Script_ReceivePhoneCall:
	refreshscreen
	callasm RingTwice_StartCall
	memcall wCallerContact + PHONE_CONTACT_SCRIPT2_BANK
	waitbutton
	callasm HangUp
	closetext
	callasm InitCallReceiveDelay
	end

Script_SpecialCrystalCall::
; Make Crystal call right away, without waiting for CountStep.
	callasm .LoadCrystalScript
	pause 30
	sjump Script_ReceivePhoneCall

.LoadCrystalScript:
	ld e, PHONE_CRYSTAL
	jp LoadCallerScript

Script_SpecialBillCall::
	callasm .LoadBillScript
	sjump Script_ReceivePhoneCall

.LoadBillScript:
	ld e, PHONE_BILL
	jp LoadCallerScript

Script_SpecialElmCall::
	callasm .LoadElmScript
	pause 30
	sjump Script_ReceivePhoneCall

.LoadElmScript:
	ld e, PHONE_ELM
	jp LoadCallerScript

RingTwice_StartCall:
	call .Ring
	call .Ring
	ret

.Ring:
	call Phone_StartRinging
	call Phone_Wait20Frames
	call Phone_CallerTextboxWithName
	call Phone_Wait20Frames
	call Phone_CallerTextbox
	call Phone_Wait20Frames
	; fallthrough

Phone_CallerTextboxWithName:
	ld a, [wCurCaller]
	ld b, a
	jp Function90363

PhoneCall::
	ld a, b
	ld [wPhoneScriptBank], a
	ld a, e
	ld [wPhoneCaller], a
	ld a, d
	ld [wPhoneCaller + 1], a
	call Phone_FirstOfTwoRings
	call Phone_FirstOfTwoRings
	ret

Phone_FirstOfTwoRings:
	call Phone_StartRinging
	call Phone_Wait20Frames
	call Phone_CallerTextboxWithName2
	call Phone_Wait20Frames
	call Phone_CallerTextbox
	call Phone_Wait20Frames
	; fallthrough

Phone_CallerTextboxWithName2:
	call Phone_CallerTextbox
	hlcoord 1, 2
	ld [hl], '☎'
	inc hl
	inc hl
	ld a, [wPhoneCaller]
	ld e, a
	ld a, [wPhoneCaller + 1]
	ld d, a
	ld a, [wPhoneScriptBank]
	jp FarPlaceString

Phone_NoSignal:
	ld de, SFX_NO_SIGNAL
	call PlaySFX
	jr Phone_CallEnd

HangUp::
	call HangUp_Beep
	call HangUp_Wait20Frames
Phone_CallEnd:
	call HangUp_BoopOn
	call HangUp_Wait20Frames
	call HangUp_BoopOff
	call HangUp_Wait20Frames
	call HangUp_BoopOn
	call HangUp_Wait20Frames
	call HangUp_BoopOff
	call HangUp_Wait20Frames
	call HangUp_BoopOn
	call HangUp_Wait20Frames
	call HangUp_BoopOff
	call HangUp_Wait20Frames
	ret

HangUp_Beep:
	ld hl, UnknownText_0x9032a
	call PrintText
	ld de, SFX_HANG_UP
	call PlaySFX
	ret

UnknownText_0x9032a:
	text_far UnknownText_0x1c5580
	text_end

HangUp_BoopOn:
	ld hl, UnknownText_0x90336
	call PrintText
	ret

UnknownText_0x90336:
	text_far UnknownText_0x1c5588
	text_end

HangUp_BoopOff:
	call SpeechTextbox
	ret

Phone_StartRinging:
	call WaitSFX
	ld de, SFX_CALL
	call PlaySFX
	call Phone_CallerTextbox
	call UpdateSprites
	farcall PhoneRing_CopyTilemapAtOnce
	ret

HangUp_Wait20Frames:
	jr Phone_Wait20Frames

Phone_Wait20Frames:
	ld c, 20
	call DelayFrames
	farcall PhoneRing_CopyTilemapAtOnce
	ret

Function90363:
	push bc
	call Phone_CallerTextbox
	hlcoord 1, 1
	ld [hl], '☎'
	inc hl
	inc hl
	ld d, h
	ld e, l
	pop bc
	jp Function90380

Phone_CallerTextbox:
	hlcoord 0, 0
	ld b, 2
	ld c, SCREEN_WIDTH - 2
	call Textbox
	ret

Function90380:
	ld h, d
	ld l, e
	ld a, b
	call GetCallerTrainerClass
	jp GetCallerName

CheckCanDeletePhoneNumber:
	ld a, c
	call GetCallerTrainerClass
	ld a, c
	; and a
	ret nz
	ld a, b
	cp PHONECONTACT_MOM
	ret z
	cp PHONECONTACT_ELM
	ret z
	ld c, $1
	ret

GetCallerTrainerClass:
	push hl
	ld hl, PhoneContacts + PHONE_CONTACT_TRAINER_CLASS
	ld bc, PHONE_CONTACT_SIZE
	call AddNTimes
	ld a, [hli]
	ld b, [hl]
	ld c, a
	pop hl
	ret

GetCallerName:
	ld a, c
	and a
	jr z, .NotTrainer

	call Phone_GetTrainerName
	push hl
	push bc
	call PlaceString
	ld a, ':'
	ld [bc], a
	pop bc
	pop hl
	ld de, SCREEN_WIDTH + 3
	add hl, de
	call Phone_GetTrainerClassName
	call PlaceString
	ret

.NotTrainer:
	push hl
	ld c, b
	ld b, 0
	ld hl, NonTrainerCallerNames
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld e, a
	ld d, [hl]
	pop hl
	call PlaceString
	ret

INCLUDE "data/phone/non_trainer_names.asm"

Phone_GetTrainerName:
	push hl
	push bc
	farcall GetTrainerName
	pop bc
	pop hl
	ret

Phone_GetTrainerClassName:
	push hl
	push bc
	farcall GetTrainerClassName
	pop bc
	pop hl
	ret

GetCallerLocation:
	ld a, [wCurCaller]
	call GetCallerTrainerClass
	ld d, c
	ld e, b
	push de
	ld a, [wCurCaller]
	ld hl, PhoneContacts + PHONE_CONTACT_MAP_GROUP
	ld bc, PHONE_CONTACT_SIZE
	call AddNTimes
	ld b, [hl]
	inc hl
	ld c, [hl]
	push bc
	call GetWorldMapLocation
	ld e, a
	farcall GetLandmarkName
	pop bc
	pop de
	ret

INCLUDE "data/phone/phone_contacts.asm"

INCLUDE "data/phone/special_calls.asm"

UnknownScript_0x90657:
	writetext UnknownText_0x9065b
	end

UnknownText_0x9065b:
	; That number is out of the area.
	text_far UnknownText_0x1c558b
	text_end

PhoneScript_JustTalkToThem:
	writetext UnknownText_0x90664
	end

UnknownText_0x90664:
	; Just go talk to that person!
	text_far UnknownText_0x1c55ac
	text_end
