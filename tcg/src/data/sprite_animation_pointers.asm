; \1 = anim data pointer
MACRO anim_data_pointer
	dwb \1, BANK(\1) - BANK(SpriteAnimations)
	db $00 ; padding
ENDM

SpriteAnimations:
	table_width 4
	removed_entry ; SPRITE_ANIM_LIGHT_NPC_UP
	removed_entry ; SPRITE_ANIM_LIGHT_NPC_RIGHT
	removed_entry ; SPRITE_ANIM_LIGHT_NPC_DOWN
	removed_entry ; SPRITE_ANIM_LIGHT_NPC_LEFT
	removed_entry ; SPRITE_ANIM_DARK_NPC_UP
	removed_entry ; SPRITE_ANIM_DARK_NPC_RIGHT
	removed_entry ; SPRITE_ANIM_DARK_NPC_DOWN
	removed_entry ; SPRITE_ANIM_DARK_NPC_LEFT
	removed_entry ; SPRITE_ANIM_SGB_AMY_LAYING
	removed_entry ; SPRITE_ANIM_SGB_AMY_STAND
	removed_entry ; SPRITE_ANIM_SGB_CLERK_NPC_UP
	removed_entry ; SPRITE_ANIM_SGB_CLERK_NPC_RIGHT
	removed_entry ; SPRITE_ANIM_SGB_CLERK_NPC_DOWN
	removed_entry ; SPRITE_ANIM_SGB_CLERK_NPC_LEFT
	removed_entry ; SPRITE_ANIM_BLUE_NPC_UP
	removed_entry ; SPRITE_ANIM_BLUE_NPC_RIGHT
	removed_entry ; SPRITE_ANIM_BLUE_NPC_DOWN
	removed_entry ; SPRITE_ANIM_BLUE_NPC_LEFT
	removed_entry ; SPRITE_ANIM_PINK_NPC_UP
	removed_entry ; SPRITE_ANIM_PINK_NPC_RIGHT
	removed_entry ; SPRITE_ANIM_PINK_NPC_DOWN
	removed_entry ; SPRITE_ANIM_PINK_NPC_LEFT
	removed_entry ; SPRITE_ANIM_YELLOW_NPC_UP
	removed_entry ; SPRITE_ANIM_YELLOW_NPC_RIGHT
	removed_entry ; SPRITE_ANIM_YELLOW_NPC_DOWN
	removed_entry ; SPRITE_ANIM_YELLOW_NPC_LEFT
	removed_entry ; SPRITE_ANIM_GREEN_NPC_UP
	removed_entry ; SPRITE_ANIM_GREEN_NPC_RIGHT
	removed_entry ; SPRITE_ANIM_GREEN_NPC_DOWN
	removed_entry ; SPRITE_ANIM_GREEN_NPC_LEFT
	removed_entry ; SPRITE_ANIM_RED_NPC_UP
	removed_entry ; SPRITE_ANIM_RED_NPC_RIGHT
	removed_entry ; SPRITE_ANIM_RED_NPC_DOWN
	removed_entry ; SPRITE_ANIM_RED_NPC_LEFT
	removed_entry ; SPRITE_ANIM_PURPLE_NPC_UP
	removed_entry ; SPRITE_ANIM_PURPLE_NPC_RIGHT
	removed_entry ; SPRITE_ANIM_PURPLE_NPC_DOWN
	removed_entry ; SPRITE_ANIM_PURPLE_NPC_LEFT
	removed_entry ; SPRITE_ANIM_WHITE_NPC_UP
	removed_entry ; SPRITE_ANIM_WHITE_NPC_RIGHT
	removed_entry ; SPRITE_ANIM_WHITE_NPC_DOWN
	removed_entry ; SPRITE_ANIM_WHITE_NPC_LEFT
	removed_entry ; SPRITE_ANIM_INDIGO_NPC_UP
	removed_entry ; SPRITE_ANIM_INDIGO_NPC_RIGHT
	removed_entry ; SPRITE_ANIM_INDIGO_NPC_DOWN
	removed_entry ; SPRITE_ANIM_INDIGO_NPC_LEFT
	removed_entry ; SPRITE_ANIM_CGB_AMY_LAYING
	removed_entry ; SPRITE_ANIM_CGB_AMY_STAND
	removed_entry ; SPRITE_ANIM_CGB_CLERK_NPC_UP
	removed_entry ; SPRITE_ANIM_CGB_CLERK_NPC_RIGHT
	removed_entry ; SPRITE_ANIM_CGB_CLERK_NPC_DOWN
	removed_entry ; SPRITE_ANIM_CGB_CLERK_NPC_LEFT
	removed_entry ; SPRITE_ANIM_SGB_VOLCANO_SMOKE
	removed_entry ; SPRITE_ANIM_SGB_OWMAP_CURSOR
	removed_entry ; SPRITE_ANIM_SGB_OWMAP_CURSOR_FAST
	removed_entry ; SPRITE_ANIM_CGB_VOLCANO_SMOKE
	removed_entry ; SPRITE_ANIM_CGB_OWMAP_CURSOR
	removed_entry ; SPRITE_ANIM_CGB_OWMAP_CURSOR_FAST
	removed_entry ; SPRITE_ANIM_TORCH
	removed_entry ; SPRITE_ANIM_SGB_CARD_TOP_LEFT
	removed_entry ; SPRITE_ANIM_SGB_CARD_TOP_RIGHT
	removed_entry ; SPRITE_ANIM_SGB_CARD_LEFT_SPARK
	removed_entry ; SPRITE_ANIM_SGB_CARD_BOTTOM_LEFT
	removed_entry ; SPRITE_ANIM_SGB_CARD_BOTTOM_RIGHT
	removed_entry ; SPRITE_ANIM_SGB_CARD_RIGHT_SPARK
	removed_entry ; SPRITE_ANIM_CGB_CARD_TOP_LEFT
	removed_entry ; SPRITE_ANIM_CGB_CARD_TOP_RIGHT
	removed_entry ; SPRITE_ANIM_CGB_CARD_LEFT_SPARK
	removed_entry ; SPRITE_ANIM_CGB_CARD_BOTTOM_LEFT
	removed_entry ; SPRITE_ANIM_CGB_CARD_BOTTOM_RIGHT
	removed_entry ; SPRITE_ANIM_CGB_CARD_RIGHT_SPARK
	anim_data_pointer AnimData71  ; SPRITE_ANIM_71
	anim_data_pointer AnimData72  ; SPRITE_ANIM_72
	anim_data_pointer AnimData73  ; SPRITE_ANIM_73
	anim_data_pointer AnimData74  ; SPRITE_ANIM_74
	anim_data_pointer AnimData75  ; SPRITE_ANIM_75
	anim_data_pointer AnimData76  ; SPRITE_ANIM_76
	anim_data_pointer AnimData77  ; SPRITE_ANIM_77
	anim_data_pointer AnimData78  ; SPRITE_ANIM_78
	anim_data_pointer AnimData79  ; SPRITE_ANIM_79
	anim_data_pointer AnimData80  ; SPRITE_ANIM_80
	anim_data_pointer AnimData81  ; SPRITE_ANIM_81
	anim_data_pointer AnimData82  ; SPRITE_ANIM_82
	anim_data_pointer AnimData83  ; SPRITE_ANIM_83
	anim_data_pointer AnimData84  ; SPRITE_ANIM_84
	anim_data_pointer AnimData85  ; SPRITE_ANIM_85
	anim_data_pointer AnimData86  ; SPRITE_ANIM_86
	anim_data_pointer AnimData87  ; SPRITE_ANIM_87
	anim_data_pointer AnimData88  ; SPRITE_ANIM_88
	anim_data_pointer AnimData89  ; SPRITE_ANIM_89
	anim_data_pointer AnimData90  ; SPRITE_ANIM_90
	anim_data_pointer AnimData91  ; SPRITE_ANIM_91
	anim_data_pointer AnimData92  ; SPRITE_ANIM_92
	anim_data_pointer AnimData93  ; SPRITE_ANIM_93
	anim_data_pointer AnimData94  ; SPRITE_ANIM_94
	anim_data_pointer AnimData95  ; SPRITE_ANIM_95
	anim_data_pointer AnimData96  ; SPRITE_ANIM_96
	anim_data_pointer AnimData97  ; SPRITE_ANIM_97
	anim_data_pointer AnimData98  ; SPRITE_ANIM_98
	anim_data_pointer AnimData99  ; SPRITE_ANIM_99
	anim_data_pointer AnimData100 ; SPRITE_ANIM_100
	anim_data_pointer AnimData101 ; SPRITE_ANIM_101
	anim_data_pointer AnimData102 ; SPRITE_ANIM_102
	anim_data_pointer AnimData103 ; SPRITE_ANIM_103
	anim_data_pointer AnimData104 ; SPRITE_ANIM_104
	anim_data_pointer AnimData105 ; SPRITE_ANIM_105
	anim_data_pointer AnimData106 ; SPRITE_ANIM_106
	anim_data_pointer AnimData107 ; SPRITE_ANIM_107
	anim_data_pointer AnimData108 ; SPRITE_ANIM_108
	anim_data_pointer AnimData109 ; SPRITE_ANIM_109
	anim_data_pointer AnimData110 ; SPRITE_ANIM_110
	anim_data_pointer AnimData111 ; SPRITE_ANIM_111
	anim_data_pointer AnimData112 ; SPRITE_ANIM_112
	anim_data_pointer AnimData113 ; SPRITE_ANIM_113
	anim_data_pointer AnimData114 ; SPRITE_ANIM_114
	anim_data_pointer AnimData115 ; SPRITE_ANIM_115
	anim_data_pointer AnimData116 ; SPRITE_ANIM_116
	anim_data_pointer AnimData117 ; SPRITE_ANIM_117
	anim_data_pointer AnimData118 ; SPRITE_ANIM_118
	anim_data_pointer AnimData119 ; SPRITE_ANIM_119
	anim_data_pointer AnimData120 ; SPRITE_ANIM_120
	anim_data_pointer AnimData121 ; SPRITE_ANIM_121
	anim_data_pointer AnimData122 ; SPRITE_ANIM_122
	anim_data_pointer AnimData123 ; SPRITE_ANIM_123
	anim_data_pointer AnimData124 ; SPRITE_ANIM_124
	anim_data_pointer AnimData125 ; SPRITE_ANIM_125
	anim_data_pointer AnimData126 ; SPRITE_ANIM_126
	anim_data_pointer AnimData127 ; SPRITE_ANIM_127
	anim_data_pointer AnimData128 ; SPRITE_ANIM_128
	anim_data_pointer AnimData129 ; SPRITE_ANIM_129
	anim_data_pointer AnimData130 ; SPRITE_ANIM_130
	anim_data_pointer AnimData131 ; SPRITE_ANIM_131
	anim_data_pointer AnimData132 ; SPRITE_ANIM_132
	anim_data_pointer AnimData133 ; SPRITE_ANIM_133
	anim_data_pointer AnimData134 ; SPRITE_ANIM_134
	anim_data_pointer AnimData135 ; SPRITE_ANIM_135
	anim_data_pointer AnimData136 ; SPRITE_ANIM_136
	anim_data_pointer AnimData137 ; SPRITE_ANIM_137
	anim_data_pointer AnimData138 ; SPRITE_ANIM_138
	anim_data_pointer AnimData139 ; SPRITE_ANIM_139
	anim_data_pointer AnimData140 ; SPRITE_ANIM_140
	anim_data_pointer AnimData141 ; SPRITE_ANIM_141
	anim_data_pointer AnimData142 ; SPRITE_ANIM_142
	anim_data_pointer AnimData143 ; SPRITE_ANIM_143
	anim_data_pointer AnimData144 ; SPRITE_ANIM_144
	anim_data_pointer AnimData145 ; SPRITE_ANIM_145
	anim_data_pointer AnimData146 ; SPRITE_ANIM_146
	anim_data_pointer AnimData147 ; SPRITE_ANIM_147
	anim_data_pointer AnimData148 ; SPRITE_ANIM_148
	anim_data_pointer AnimData149 ; SPRITE_ANIM_149
	anim_data_pointer AnimData150 ; SPRITE_ANIM_150
	anim_data_pointer AnimData151 ; SPRITE_ANIM_151
	anim_data_pointer AnimData152 ; SPRITE_ANIM_152
	anim_data_pointer AnimData153 ; SPRITE_ANIM_153
	anim_data_pointer AnimData154 ; SPRITE_ANIM_154
	anim_data_pointer AnimData155 ; SPRITE_ANIM_155
	anim_data_pointer AnimData156 ; SPRITE_ANIM_156
	anim_data_pointer AnimData157 ; SPRITE_ANIM_157
	anim_data_pointer AnimData158 ; SPRITE_ANIM_158
	anim_data_pointer AnimData159 ; SPRITE_ANIM_159
	anim_data_pointer AnimData160 ; SPRITE_ANIM_160
	anim_data_pointer AnimData161 ; SPRITE_ANIM_161
	anim_data_pointer AnimData162 ; SPRITE_ANIM_162
	anim_data_pointer AnimData163 ; SPRITE_ANIM_163
	anim_data_pointer AnimData164 ; SPRITE_ANIM_164
	anim_data_pointer AnimData165 ; SPRITE_ANIM_165
	anim_data_pointer AnimData166 ; SPRITE_ANIM_166
	anim_data_pointer AnimData167 ; SPRITE_ANIM_167
	anim_data_pointer AnimData168 ; SPRITE_ANIM_168
	anim_data_pointer AnimData169 ; SPRITE_ANIM_169
	anim_data_pointer AnimData170 ; SPRITE_ANIM_170
	anim_data_pointer AnimData171 ; SPRITE_ANIM_171
	anim_data_pointer AnimData172 ; SPRITE_ANIM_172
	anim_data_pointer AnimData173 ; SPRITE_ANIM_173
	anim_data_pointer AnimData174 ; SPRITE_ANIM_174
	removed_entry ; SPRITE_ANIM_175
	removed_entry ; SPRITE_ANIM_176
	removed_entry ; SPRITE_ANIM_177
	removed_entry ; SPRITE_ANIM_178
	removed_entry ; SPRITE_ANIM_179
	removed_entry ; SPRITE_ANIM_180
	removed_entry ; SPRITE_ANIM_181
	removed_entry ; SPRITE_ANIM_182
	removed_entry ; SPRITE_ANIM_183
	removed_entry ; SPRITE_ANIM_184
	removed_entry ; SPRITE_ANIM_185
	removed_entry ; SPRITE_ANIM_186
	removed_entry ; SPRITE_ANIM_187
	removed_entry ; SPRITE_ANIM_188
	anim_data_pointer AnimData189 ; SPRITE_ANIM_189
	removed_entry ; SPRITE_ANIM_190
	removed_entry ; SPRITE_ANIM_191
	removed_entry ; SPRITE_ANIM_192
	removed_entry ; SPRITE_ANIM_193
	removed_entry ; SPRITE_ANIM_194
	removed_entry ; SPRITE_ANIM_195
	removed_entry ; SPRITE_ANIM_196
	removed_entry ; SPRITE_ANIM_197
	removed_entry ; SPRITE_ANIM_198
	removed_entry ; SPRITE_ANIM_199
	removed_entry ; SPRITE_ANIM_200
	removed_entry ; SPRITE_ANIM_201
	removed_entry ; SPRITE_ANIM_202
	removed_entry ; SPRITE_ANIM_203
	removed_entry ; SPRITE_ANIM_204
	removed_entry ; SPRITE_ANIM_205
	removed_entry ; SPRITE_ANIM_206
	removed_entry ; SPRITE_ANIM_207
	removed_entry ; SPRITE_ANIM_208
	removed_entry ; SPRITE_ANIM_209
	removed_entry ; SPRITE_ANIM_210
	removed_entry ; SPRITE_ANIM_211
	removed_entry ; SPRITE_ANIM_212
	removed_entry ; SPRITE_ANIM_213
	removed_entry ; SPRITE_ANIM_214
	removed_entry ; SPRITE_ANIM_215
	removed_entry ; SPRITE_ANIM_216
	anim_data_pointer AnimData217 ; SPRITE_ANIM_217, DUEL_ANIM_GLOW_BENCH
	anim_data_pointer AnimData218 ; SPRITE_ANIM_218, DUEL_ANIM_FIREBALL
	anim_data_pointer AnimData219 ; SPRITE_ANIM_219, DUEL_ANIM_CONTINUOUS_FIREBALL
	anim_data_pointer AnimData220 ; SPRITE_ANIM_220, DUEL_ANIM_BENCH_MANIPULATION
	anim_data_pointer AnimData221 ; SPRITE_ANIM_221, DUEL_ANIM_PSYCHIC_BEAM
	anim_data_pointer AnimData222 ; SPRITE_ANIM_222, DUEL_ANIM_PSYCHIC_BEAM_BENCH
	anim_data_pointer AnimData223 ; SPRITE_ANIM_223, DUEL_ANIM_BOULDER_SMASH
	anim_data_pointer AnimData224 ; SPRITE_ANIM_224, DUEL_ANIM_MEGA_PUNCH
	anim_data_pointer AnimData225 ; SPRITE_ANIM_225, DUEL_ANIM_PSYPUNCH
	anim_data_pointer AnimData226 ; SPRITE_ANIM_226, DUEL_ANIM_SLUDGE_PUNCH
	anim_data_pointer AnimData227 ; SPRITE_ANIM_227, DUEL_ANIM_ICE_PUNCH
	anim_data_pointer AnimData228 ; SPRITE_ANIM_228, DUEL_ANIM_KICK
	anim_data_pointer AnimData229 ; SPRITE_ANIM_229, DUEL_ANIM_TAIL_SLAP
	anim_data_pointer AnimData230 ; SPRITE_ANIM_230, DUEL_ANIM_TAIL_WHIP
	anim_data_pointer AnimData231 ; SPRITE_ANIM_231, DUEL_ANIM_SLAP
	anim_data_pointer AnimData232 ; SPRITE_ANIM_232, DUEL_ANIM_QUESTION_MARK_BENCH
	anim_data_pointer AnimData233 ; SPRITE_ANIM_233, DUEL_ANIM_SKULL_BASH
	anim_data_pointer AnimData234 ; SPRITE_ANIM_234, DUEL_ANIM_COIN_HURL
	anim_data_pointer AnimData235 ; SPRITE_ANIM_235, DUEL_ANIM_TELEPORT
	anim_data_pointer AnimData236 ; SPRITE_ANIM_236, DUEL_ANIM_FOLLOW_ME
	anim_data_pointer AnimData237 ; SPRITE_ANIM_237, DUEL_ANIM_SWIFT
	anim_data_pointer AnimData238 ; SPRITE_ANIM_238, DUEL_ANIM_3D_ATTACK
	anim_data_pointer AnimData239 ; SPRITE_ANIM_239, DUEL_ANIM_DRY_UP
	anim_data_pointer AnimData240 ; SPRITE_ANIM_240, DUEL_ANIM_FOCUS_BLAST
	anim_data_pointer AnimData241 ; SPRITE_ANIM_241, DUEL_ANIM_FOCUS_BLAST_BENCH
	anim_data_pointer AnimData242 ; SPRITE_ANIM_242, DUEL_ANIM_BONE_TOSS_BENCH
	anim_data_pointer AnimData243 ; SPRITE_ANIM_243, DUEL_ANIM_COIN_HURL_BENCH
	anim_data_pointer AnimData244 ; SPRITE_ANIM_244, DUEL_ANIM_BIG_SNORE
	anim_data_pointer AnimData245 ; SPRITE_ANIM_245, DUEL_ANIM_RAZOR_LEAF
	anim_data_pointer AnimData246 ; SPRITE_ANIM_246, DUEL_ANIM_GUILLOTINE
	anim_data_pointer AnimData247 ; SPRITE_ANIM_247, DUEL_ANIM_VINE_PULL
	anim_data_pointer AnimData248 ; SPRITE_ANIM_248, DUEL_ANIM_PERPLEX
	anim_data_pointer AnimData249 ; SPRITE_ANIM_249, DUEL_ANIM_NINE_TAILS
	anim_data_pointer AnimData250 ; SPRITE_ANIM_250, DUEL_ANIM_BONE_HEADBUTT
	anim_data_pointer AnimData251 ; SPRITE_ANIM_251, DUEL_ANIM_DRILL_DIVE
	anim_data_pointer AnimData252 ; SPRITE_ANIM_252, DUEL_ANIM_DARK_SONG
	assert_table_length NUM_SPRITE_ANIMS
