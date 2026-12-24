--[[
	Folk: people with teams of monsters: Muchlings, rivals, champions, cups.
]]
return function(T, _Content)
	return {
		Actions = {
			-- I walk up to somebody who wants to play -> { fight }
			Greet = { args = T.struct({ who = T.id }), rate = 1 },
			-- The Small Cup or the Great Cup
			Cup = {
				args = T.struct({
					cup = function(value)
						return value == 3 or value == 8, "expected 3 or 8"
					end,
				}),
				rate = 0.5,
			},
		},
		Topics = {
			"Beaten", -- player, { who, kind, land }
		},
		State = { profile = true, global = true },
	}
end
