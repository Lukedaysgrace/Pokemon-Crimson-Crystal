; Amaura base cry by Ax6 from CryEd. See docs/cryed-cries.md.

Cry_Amaura:
	channel_count 2
	channel 5, Cry_Amaura_Ch5
	channel 6, Cry_Amaura_Ch6

Cry_Amaura_Ch5:
	dutycycle 1
	square_note  5,  6, 8, $075c
	square_note  3, 14, 8, $0764
	square_note  3, 14, 8, $076b
	square_note  3, 14, 8, $0770
	square_note  4, 15, 4, $076b
	square_note  5,  7, 9, $075d
	square_note  7, 14, 8, $0782
	square_note  7, 14, 8, $0780
	square_note  7, 15, 1, $077e
	sound_ret

Cry_Amaura_Ch6:
	sound_duty 1, 0, 0, 1
	square_note  5,  6, 8, $0758
	square_note  3, 14, 8, $0760
	square_note  3, 14, 8, $0767
	square_note  3, 14, 8, $076c
	square_note  4, 15, 4, $0767
	square_note  5,  7, 9, $0759
	square_note  7, 14, 8, $077e
	square_note  7, 14, 8, $077c
	square_note  7, 15, 1, $077a
	sound_ret
