; the picture for each *_PIC. see engine/portraits.asm
MACRO portrait
	dwb \1, BANK(\1)
ENDM

PortraitGfxData:
	table_width 3
	portrait PlayerPortrait      ; INVALID_PIC
	portrait PlayerPortrait      ; PLAYER_PIC
	portrait RonaldPortrait      ; RONALD_PIC
	portrait SamPortrait         ; SAM_PIC
	portrait ImakuniPortrait     ; IMAKUNI_PIC
	portrait NikkiPortrait       ; NIKKI_PIC
	portrait RickPortrait        ; RICK_PIC
	portrait KenPortrait         ; KEN_PIC
	portrait AmyPortrait         ; AMY_PIC
	portrait IsaacPortrait       ; ISAAC_PIC
	portrait MitchPortrait       ; MITCH_PIC
	portrait GenePortrait        ; GENE_PIC
	portrait MurrayPortrait      ; MURRAY_PIC
	portrait CourtneyPortrait    ; COURTNEY_PIC
	portrait StevePortrait       ; STEVE_PIC
	portrait JackPortrait        ; JACK_PIC
	portrait RodPortrait         ; ROD_PIC
	portrait JosephPortrait      ; JOSEPH_PIC
	portrait DavidPortrait       ; DAVID_PIC
	portrait ErikPortrait        ; ERIK_PIC
	portrait JohnPortrait        ; JOHN_PIC
	portrait AdamPortrait        ; ADAM_PIC
	portrait JonathanPortrait    ; JONATHAN_PIC
	portrait JoshuaPortrait      ; JOSHUA_PIC
	portrait NicholasPortrait    ; NICHOLAS_PIC
	portrait BrandonPortrait     ; BRANDON_PIC
	portrait MatthewPortrait     ; MATTHEW_PIC
	portrait RyanPortrait        ; RYAN_PIC
	portrait AndrewPortrait      ; ANDREW_PIC
	portrait ChrisPortrait       ; CHRIS_PIC
	portrait MichaelPortrait     ; MICHAEL_PIC
	portrait DanielPortrait      ; DANIEL_PIC
	portrait RobertPortrait      ; ROBERT_PIC
	portrait BrittanyPortrait    ; BRITTANY_PIC
	portrait KristinPortrait     ; KRISTIN_PIC
	portrait HeatherPortrait     ; HEATHER_PIC
	portrait SaraPortrait        ; SARA_PIC
	portrait AmandaPortrait      ; AMANDA_PIC
	portrait JenniferPortrait    ; JENNIFER_PIC
	portrait JessicaPortrait     ; JESSICA_PIC
	portrait StephaniePortrait   ; STEPHANIE_PIC
	portrait AaronPortrait       ; AARON_PIC
	portrait LinkOpponentPortrait ; LINK_OPP_PIC
	portrait RocketMPortrait     ; ROCKET_M_PIC
	portrait RocketFPortrait     ; ROCKET_F_PIC
	assert_table_length NUM_PICS
