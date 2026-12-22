; Made by tools/tcg/link.py. What the main game needs to know about tcg/.

DEF TCG_FIRST_BANK EQU $c0
DEF TCG_NUM_BANKS EQU 44
DEF TCG_EnterTCG EQU $7493
DEF TCG_KernelImage EQU $7525
DEF TCG_KernelStart EQU $d700
DEF TCG_KernelEnd EQU $d8bf
DEF TCG_KernelVBlank EQU $d700
DEF TCG_KernelTimer EQU $d709
DEF TCG_KernelLCD EQU $d719
DEF TCG_KernelFarCall EQU $d732
DEF TCG_wTCGParameters EQU $d69c
DEF TCG_wTCGParametersEnd EQU $d6b2
DEF TCG_wTCGMode EQU $d69c
DEF TCG_wTCGOpponentDeckID EQU $d69d
DEF TCG_wTCGPrizes EQU $d69e
DEF TCG_wTCGMatchStartTheme EQU $d69f
DEF TCG_wTCGPlayerDeck EQU $d6a0
DEF TCG_wTCGTextSpeed EQU $d6a1
DEF TCG_wTCGAnimationsDisabled EQU $d6a2
DEF TCG_wTCGSeed EQU $d6a3
DEF TCG_wTCGPlayerName EQU $d6a6
DEF TCG_KernelImage_Bank EQU $c9
DEF TCG_EnterTCG_Bank EQU $c9
