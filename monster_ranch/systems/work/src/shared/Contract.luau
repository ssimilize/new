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
			-- Another workplace, for stars; it stands at once -> { slot }. have = how many stand, so a lost answer costs nothing
			Build = { args = T.struct({ place = place, have = T.integer(0, 12) }), rate = 1 },
			-- This one of mine has just done it here -> { rate = units an hour }
			Show = { args = T.struct({ place = place, id = T.id }), rate = 1 },
			Rest = { args = T.struct({ place = place }), rate = 2 },
			-- The store into the bag -> { goods = { [good] = n } }: what came into the bag, in whole things
			Fetch = { args = T.none, rate = 1 },
		},
		Topics = {
			"Shown", -- player, { place, id }
			"Fetched", -- player, { goods }
		},
		-- session: { rates = { [place] = units an hour }, room = hours, at = unix of profile.store }
		-- global: crews = { [u<id>] = { [place] = { id, line, stuff, coat, hat, size, name, away = true? } } }, heaps = { [u<id>] = { [good] = 0..5 } }
		State = { profile = true, session = true, global = true },
	}
end
