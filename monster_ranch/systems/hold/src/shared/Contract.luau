--[[
	Hold: it sits in your hands. The touch game, and what becomes of its Big.
]]
return function(T, Content)
	return {
		Actions = {
			-- The touch game is over; share = how well, percent
			Done = { args = T.struct({ share = T.integer(0, 100) }), rate = 1 },
			-- back = true: it gets its Big back; false: I keep it for its 90 seconds -> { joined = id | false, hearts }
			Give = { args = T.struct({ back = T.boolean }), rate = 1 },
			Treat = { args = T.struct({ food = T.key(Content.Foods.ById) }), rate = 1 },
		},
		Topics = {
			"Held", -- player, { key, line, right }
			"Given", -- player, { key, lights }
		},
		State = { session = true },
	}
end
