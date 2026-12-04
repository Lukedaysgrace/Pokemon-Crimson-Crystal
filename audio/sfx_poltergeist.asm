; Poltergeist's impact: Spite's falling arpeggio an octave lower, on a thin
; pulse with a wide, fast warble.

Sfx_SpiteDistorted:
	musicheader 1, 5, Sfx_SpiteDistorted_Ch5

Sfx_SpiteDistorted_Ch5:
	togglesfx
	vibrato $0, $36
	dutycycle $0
	soundinput $f5
	notetype $3, $f8
	octave 2
	note F_, 3
	note G#, 3
	note B_, 3
	note E_, 3
	note G_, 3
	note A#, 3
	intensity $bf
	note D#, 3
	note F#, 3
	note A_, 3
	intensity $5f
	note D_, 3
	intensity $2f
	note F_, 3
	note G#, 3
	soundinput $8
	togglesfx
	endchannel
