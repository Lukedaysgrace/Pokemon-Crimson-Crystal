; decompresses data from a given bank
; uses values initialized by InitDataDecompression
; input:
; bc = buffer length
; de = buffer to place decompressed data
DecompressDataFromBank::
	ld a, [wTempPointerBank]
	ldh [hDataBank], a
	jp KernelDecompressData

; Copies bc bytes from [wTempPointer] to de
CopyBankedDataToDE::
	ld a, [wTempPointerBank]
	ldh [hDataBank], a
	push hl
	push de
	push bc
	ld a, [wTempPointer]
	ld l, a
	ld a, [wTempPointer + 1]
	ld h, a
	call KernelCopyData
	pop bc
	pop de
	pop hl
	ret

; fill bc bytes of data at hl with a
FillMemoryWithA::
	push hl
	push de
	push bc
	ld e, a
.loop
	ld [hl], e
	inc hl
	dec bc
	ld a, b
	or c
	jr nz, .loop
	pop bc
	pop de
	pop hl
	ret

; fill 2*bc bytes of data at hl with d,e
FillMemoryWithDE::
	push hl
	push bc
.loop
	ld [hl], e
	inc hl
	ld [hl], d
	inc hl
	dec bc
	ld a, b
	or c
	jr nz, .loop
	pop bc
	pop hl
	ret

; gets far byte a:hl, outputs value in a. preserves flags
GetFarByte::
	push bc
	push af
	ldh [hDataBank], a
	call KernelReadByte
	pop bc
	ld b, a
	push bc
	pop af
	pop bc
	ret

; CopyGfxData for graphics in bank [wTempPointerBank]
CopyGfxDataFromTempBank::
	ld a, [wTempPointerBank]
	ldh [hDataBank], a
	jp KernelCopyGfxData
