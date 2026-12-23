--[[
	Opening: the first minute and the steps after it. What each payload means: README.md beside this folder.
]]
return function(T, Content)
	return {
		Actions = {
			-- Big Mama jumps, once in the life of a ranch; id as in Seesaw.Jump -> Launch, and then Seesaw.Taps as always
			Throw = { args = T.struct({ id = T.integer(1, 1e9) }), rate = 2 },
			-- A step after the opening was shown and is not shown again
			Seen = {
				args = T.struct({ step = T.enum({ "friend", "trick", "place", "teen", "jelly" }) }),
				rate = 2,
			},
		},
		Topics = {
			"Thrown", -- {}: the first flight has landed, or was settled because the player left
			"Done", -- {}: the first jump of the player's own pet has landed
		},
		Cues = {
			"Began", -- the first picture stands
			"Woke", -- Big Mama opens her eyes
			"Fed", -- the kitten ate for the first time
			"Step", -- step, on: a step after the opening begins or ends
		},
		State = { profile = true },
	}
end
