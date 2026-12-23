--[[
	Decor: pieces somebody owns, where they stand, hearts to spend, and food from the hand. What each payload
	means: README.md beside this folder.
]]
return function(T, Content)
	local cell = T.integer(-28, 28) -- two studs each, in the frame of the plot
	return {
		Actions = {
			-- One more of this piece for its price in hearts -> { count, hearts }. `have`: how many the phone knows of, so
			-- the same question asked twice over a bad line buys one, not two
			Buy = { args = T.struct({ id = T.key(Content.Decor.ById), have = T.integer(0, 99) }), rate = 4 },
			-- One that lies in the chest gets a place -> { slot, x, z, turn }
			Place = {
				args = T.struct({
					id = T.key(Content.Decor.ById),
					x = cell,
					z = cell,
					turn = T.integer(0, 7), -- eighths of a circle
				}),
				rate = 6,
			},
			-- One that stands goes somewhere else -> { slot, x, z, turn }
			Move = {
				args = T.struct({ slot = T.string(4), x = cell, z = cell, turn = T.integer(0, 7) }),
				rate = 6,
			},
			-- Back into the chest -> { slot }
			Away = { args = T.struct({ slot = T.string(4) }), rate = 6 },
			-- A bite from the hand -> { taste = "love" | "like" | "no", first, hearts }
			Treat = {
				args = T.struct({ line = T.key(Content.Lines.ById), food = T.key(Content.Foods.ById) }),
				rate = 3,
			},
		},
		Events = {
			"Gift", -- { ids = { id }, why = "world" | "page" | "season" | ... }: pieces that came by themselves
		},
		Topics = {
			"Bought", -- { id }
			"Given", -- { id, why }
			"Placed", -- { id }: a piece got its first place
			"Loved", -- { line, food }: somebody found out what she loves
		},
		Cues = {
			"Played", -- id, "touch" | "pet" | "giant"
			"Placing", -- true while the player arranges the ranch
		},
		State = { profile = true },
	}
end
