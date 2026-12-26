; Stand-ins for what was not ported: link cable, Super Game Boy, printer, Card
; Pop!, overworld and save file.

SECTION "Removed", ROMX

; link cable. what these did when there was no link opponent
ExchangeRNG::
ResetSerial::
SerialSend8Bytes::
	ret

SetOppAction_SerialSendDuelData::
	ldh [hOppActionTableIndex], a
	ret

; with a link opponent only. there is none, so these are never reached
SerialRecv8Bytes::
SerialRecvByte::
SerialSendByte::
SerialExchangeBytes::
SerialRecvDuelData::
DuelTransmissionError::
LinkOpponentTurnFrameFunction::
	ret

; Super Game Boy: every caller checks wConsole first
SendSGB::
	ret

; the overworld's music, which played again after a duel. EnterTCG hands the
; sound hardware back to Crimson soon after
PlayDefaultSong::
	push hl
	push bc
	call StopMusic
	pop bc
	pop hl
	ret
