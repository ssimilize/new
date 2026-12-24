--[[
	Hold: it sits in your hands. The touch game, and what becomes of its Big.
]]
return function(T, Content)
	return {
		Actions = {
			-- The touch game is over; share = how much of it was held right, percent -> { hearts, need, over, joined = id | false }
			Done = { args = T.struct({ share = T.integer(0, 100) }), rate = 1 },
			-- back = true: it gets its Big back; false: I keep it for its 90 seconds, or just put it down -> the same
			Give = { args = T.struct({ back = T.boolean }), rate = 1 },
			-- Something to eat out of my basket. Without id for whom I hold, else for a friend of mine -> { love, hearts? }
			Treat = {
				args = T.struct({ food = T.key(Content.Foods.ById), id = T.optional(T.string(8)) }),
				rate = 1,
			},
		},
		Events = {
			"Comfort", -- player, { key | false, line, hearts, need }: it has beaten her three times today and comes with a treat
		},
		Topics = {
			"Held", -- player, { key, line, right }
			"Given", -- player, { key, lights }
		},
		-- On my screen: it is in my hands (row), it is out of them (joined = id | false)
		Cues = { "Taken", "Over" },
		State = { session = true },
	}
end
