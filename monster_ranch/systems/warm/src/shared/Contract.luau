--[[
	Warm: a small cold kitten on the square, and lights that make her as large as the sky.
]]
return function(T, _Content)
	return {
		Actions = {
			-- One of my lights slides up on her -> { back = unix } home again then; in her last minute it is a hand on her
			Glow = { args = T.none, rate = 2 },
			-- Beside her paw, when she is larger than the clouds: up to the others
			Up = { args = T.none, rate = 1 },
			-- Where I look when she sets us down
			Down = { args = T.struct({ x = T.number(-6000, 6000), z = T.number(-6000, 6000) }), rate = 2 },
			-- A star out of the shoal round her head -> { worth }
			Catch = { args = T.struct({ k = T.integer(1, 24) }), rate = 4 },
		},
		Events = {
			"Fact", -- { what, user? }: what has just happened, for everybody's eyes and ears
			"Thanks", -- { stars, why = "glow" | "trip" | "star" }
		},
		Topics = {
			"Glowed", -- player, { land, glows }: a light of hers is in the fur
			"Called", -- nil, { land, at }: she is warm and calls everybody
			"Rode", -- player, { land }: she stands on her head, over the clouds
		},
		State = { global = true, session = true, profile = true },
	}
end
