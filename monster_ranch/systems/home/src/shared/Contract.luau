--[[
	Home: a player's ranch: its place, what stands there, who may touch it. x and z are studs from its middle.
]]
return function(T, _Content)
	local cell = T.integer(-48, 48)
	local turn = T.integer(0, 7)
	local slot = T.id
	return {
		Actions = {
			-- A kitten-sized thing of a land goes into the bag -> { recipe }
			Pocket = { args = T.struct({ key = T.id }), rate = 2 },
			-- One out of the bag -> { slot }
			Place = {
				args = T.struct({ recipe = T.string(48, 3), x = cell, z = cell, turn = turn }),
				rate = 6,
			},
			Move = { args = T.struct({ slot = slot, x = cell, z = cell, turn = turn }), rate = 6 },
			Away = { args = T.struct({ slot = slot }), rate = 6 },
			-- The next home step
			Step = { args = T.none, rate = 1 },
			-- What stands at a site; rev = what I know -> { rev, pieces | nil when nothing changed }
			Look = { args = T.struct({ site = T.id, rev = T.integer(0, 1e9) }), rate = 4 },
			-- May change sizes and pieces here
			Invite = { args = T.struct({ user = T.userId, on = T.boolean }), rate = 2 },
			Visit = { args = T.struct({ site = T.id }), rate = 1 },
		},
		Topics = {
			"Placed", -- player, { slot, recipe }
			"Stepped", -- player, { step }
			"Visited", -- player, { owner = user id }
			"Moved", -- player, { site }: the ranch walked to another place
		},
		Cues = {
			"Placing", -- true while the player builds
		},
		State = { profile = true, global = true },
	}
end
