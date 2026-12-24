--[[
	Home: a player's ranch: its place, what stands there, who may touch it. x and z are studs in its own frame (shared/Rules).
	Place, Move and Away work on the ranch one stands on: the own one, or one where one is invited.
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
			-- A finished piece of content/Decor, made of stuff and stars, into the bag -> { count }. have = how many I know of,
			-- so a lost answer never costs twice
			Make = { args = T.struct({ id = T.id, have = T.integer(0, 999) }), rate = 3 },
			-- The next home step -> { step }. to = the step I want: asked twice it is one
			Step = { args = T.struct({ to = T.integer(2, 10) }), rate = 1 },
			-- What stands at a site; rev = what I know -> { rev, pieces = { { slot, recipe, x, z, turn } } | nil: nothing changed }
			Look = { args = T.struct({ site = T.id, rev = T.integer(0, 1e9) }), rate = 4 },
			-- May change sizes and pieces here
			Invite = { args = T.struct({ user = T.userId, on = T.boolean }), rate = 2 },
			-- Takes me to the gate of a ranch
			Visit = { args = T.struct({ site = T.id }), rate = 1 },
		},
		Topics = {
			"Placed", -- player, { slot, recipe, owner = user id }
			"Stepped", -- player, { step }
			"Visited", -- player, { owner = user id }: walked in, once a day for each ranch
			"Moved", -- player, { site }: the ranch walked to another place
		},
		Cues = {
			"Placing", -- true while the player builds
		},
		-- session: { site = id | false, lights, free }; lights of the home, all and those nobody uses
		State = { profile = true, session = true, global = true },
	}
end
