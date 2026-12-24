--[[
	Plush: everything in Plush Hills has a cord. One takes it in the mouth and walks.
]]
return function(T)
	return {
		Actions = {
			-- Into the mouth: the id of a row of Config.Cords, or "tug" -> { slips = boolean }: too strong for a thread
			Grab = { args = T.struct({ cord = T.string(1, 20) }), rate = 4 },
			Let = { args = T.none, rate = 4 },
			-- At the rope of the sheep: do I walk, or do I stand and hold on
			Lean = { args = T.struct({ walk = T.boolean }), rate = 6 },
			-- In the washing machine: I hold on now -> { held = 0..7, good = boolean }
			Hold = { args = T.none, rate = 4 },
		},
		Events = {
			-- { what, ... } to everybody in the land: what has just happened, for eyes and ears. what =
			--   full | slip | home { cord, user? }     curl { user }     kick { user, size, at }     wet { user }     out { user, held, size }
			--   won | lost     print { users }
			"Fact",
		},
		Topics = {
			"Pulled", -- player, { cord }: all the way out, once for each pull, for each who pulled
			"Print", -- player, { land }: the three cords of the footprint, the first time
			"Tug", -- player, { won }
			"Kicked", -- player, { size }
			"Washed", -- player, { held }
		},
		State = { global = true, profile = true, session = true },
	}
end
