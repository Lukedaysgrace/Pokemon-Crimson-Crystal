INCLUDE "macros.asm"
INCLUDE "constants.asm"

SECTION "Audio 1", ROMX
INCLUDE "audio/music1.asm"

SECTION "Audio 2", ROMX
INCLUDE "audio/music2.asm"

; Every song's bank needs the same code at the same address, so any change to
; music1.asm must also be made in music2.asm.
MACRO assert_same_place
	REPT _NARG
		ASSERT Music1_\1 - _SetupSound == Music2_\1 - _SetupSound_2, \
			"music1.asm and music2.asm differ before \1"
		SHIFT
	ENDR
ENDM
	assert_same_place Update, CheckForNewSound, StopAllChannels, BeginSong, UpdateChannel1
	assert_same_place PlayNextNote, CheckForEndOfSong, SFXPriorities
	ASSERT NumberOfSongs1 - _SetupSound == NumberOfSongs2 - _SetupSound_2, \
		"music1.asm and music2.asm differ before the song headers"

SECTION "Audio 3", ROMX
INCLUDE "audio/sfx.asm"

SECTION "Audio 4", ROMX
INCLUDE "audio/sfx_gr.asm"
