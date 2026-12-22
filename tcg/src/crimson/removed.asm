; Stand-ins for systems that were not ported: the link cable, the Super Game
; Boy, the Game Boy Printer, Card Pop!, the overworld and its save file.
; Callers were left as they are where the call is harmless, so that the code
; around it still reads like the original.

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
