--[[
	Walk: the one underneath gets up with the whole ranch on his back and walks to another land.
]]
return function(T, Content)
	return {
		Actions = {
			-- Where he shall sleep next, -> { soon = boolean }: soon = he yawns first, somebody is in his way or four are on their feet
			Go = { args = T.struct({ land = T.key(Content.Lands.ById) }), rate = 0.5 },
			-- Whoever on his back hums along makes him quicker
			Hum = { args = T.struct({ on = T.boolean }), rate = 1 },
			-- She has touched the tail of this ranch's giant: it throws her onto his back (her client does it, the server lets it be so fast)
			Tail = { args = T.struct({ user = T.userId }), rate = 1 },
		},
		Topics = {
			"Stood", -- player, { on = { userId } }: he has got up, with those on his back
			"Left", -- player, { land, bed }: he sets off to there
			"Lay", -- player, { land, bed, first, on = { userId } }: he sleeps there; first = never slept in this land before
		},
		-- Global walks = { [u<user>] = row of shared/Walk | false, wait = { [u<user>] = land | false } }
		State = { global = true, profile = true },
	}
end
