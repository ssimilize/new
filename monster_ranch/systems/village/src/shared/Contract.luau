--[[
	Village: what visitors at a ranch wish for, and who fits it. (Who moves in, and what they sell: an update; the pure half is in
	Shops, Rules, Streets.)
]]
return function(T, _Content)
	return {
		Actions = {
			-- My light is the one that is missing: the wished thing becomes as large as it was wished -> { size }. The server knows
			-- thing and size; the light comes home after 90 seconds, or when the wish is met
			Fit = { args = T.struct({ user = T.userId, name = T.id }), rate = 2 },
		},
		Events = {
			"Fitted", -- { user, name, wish, first, gives = { [stuff | treat | star | thing | seed] = n }, helped }: paid to me
			"Lent", -- { n }: a neighbour has lent me so many lights for a wish; n < 0: they fly home again
		},
		Topics = {
			"Fitted", -- player, { owner, by = false | user id, wish, first }: once for the owner, once for who helped
		},
		State = { profile = true, session = false, global = true },
	}
end
