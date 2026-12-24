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
			-- This one of mine has just done it here -> { size, hours }: so large is she here, so long takes one work
			Show = { args = T.struct({ place = place, id = T.id }), rate = 1 },
			Rest = { args = T.struct({ place = place }), rate = 2 },
			-- What lies on the tables, onto the washing line -> { works = { { id, uses } } }: what found a free peg
			Fetch = { args = T.none, rate = 1 },
		},
		Topics = {
			"Shown", -- player, { place, id }
			"Fetched", -- player, { works = { { id, uses } } }
		},
		-- session: { lamp = hours, speed = { [place] = n } }: with the save enough to count along (Tables.later)
		-- global: crews = { [u<id>] = { [place] = { id, line, stuff, coat, hat, size, name, away?, done?, on? } } }, heaps = { [u<id>] = { [good] = 0..5 } }
		State = { profile = true, session = true, global = true },
	}
end
