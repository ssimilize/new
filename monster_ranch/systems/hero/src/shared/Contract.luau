--[[
	Hero: what one shows the others. What she looks like belongs to HeroStudio.
]]
return function(T, _Content)
	return {
		Actions = {
			-- One of the eight feelings (Feelings), n = which of its movements; "none" ends it -> { id }
			Feel = {
				args = T.struct({
					id = T.enum({
						"wave",
						"laugh",
						"dance",
						"sit",
						"cheer",
						"help",
						"thank",
						"hide",
						"fond", -- no disc of the wheel: she strokes her own monster
						"none",
					}),
					n = T.integer(1, 8),
				}),
				rate = 2,
			},
			-- She comes with the entrance she wears (client Enters)
			Enter = { args = T.none, rate = 1 },
		},
		Events = {
			"Felt", -- { user, id, n }: somebody shows a feeling
			"Entered", -- { user }: somebody comes with her entrance
		},
		Cues = {
			"Felt", -- userId, id: the same, also of my own
		},
	}
end
