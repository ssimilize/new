--[[
	Chain: things that set each other off.
]]
return function(T, _Content)
	return {
		Actions = {
			-- The first touch, by anybody who stands there -> { at = when it began, the server's clock }
			Tickle = { args = T.struct({ site = T.id, slot = T.id }), rate = 1 },
		},
		Events = {
			-- { site, slot, user = whose home, by, rev, at }: every phone works out the same row from its own list
			"Chain",
		},
		Topics = {
			"Ran", -- player who touched it, { owner, by, kinds = { recipe }, links, hill, laugh = boolean, seconds }
		},
		Cues = {
			"Laugh", -- { user, seconds }: the one below laughs
		},
		-- best = { slot, kinds = { recipe } } | false: the flags over the gate; played = { [recipe] = true }: has paid its stars
		-- global best = { ["u" .. user id] = the same }, for everybody who comes by
		State = { profile = true, global = true },
	}
end
