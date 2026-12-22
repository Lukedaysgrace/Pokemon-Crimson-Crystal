; switch ROM bank to a, which must be a TCG code bank: banks without the common
; block can only be read through the kernel (crimson/kernel.asm)
BankswitchROM::
	rst Bankswitch
	ret
