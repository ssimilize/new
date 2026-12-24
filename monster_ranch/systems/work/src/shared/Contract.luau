--[[
	Work: shown once, done for ever.
]]
return function(T, Content)
	local works = {}
	for _, power in Content.Powers.List do
		works[power.work] = true
	end
	local place = T.key(works)
	return {
		Actions = {
			-- This one of mine has just done it here -> { rate = units an hour }
			Show = { args = T.struct({ place = place, id = T.id }), rate = 1 },
			Rest = { args = T.struct({ place = place }), rate = 2 },
			-- The store into the bag -> { goods = { [place] = n } }
			Fetch = { args = T.none, rate = 1 },
		},
		Topics = {
			"Shown", -- player, { place, id }
			"Fetched", -- player, { goods }
		},
		State = { profile = true },
	}
end
