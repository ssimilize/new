--[[
	Dusk: every third sunset a giant out of a dream comes over the horizon and has three wishes.
]]
return function(_T, _Content)
	return {
		Events = {
			"Fact", -- what Visit.step says has happened, for everybody's eyes and ears
			"Thanks", -- { share, stars, gift = recipe | nil }: for each who has helped
		},
		Topics = {
			"Came", -- nil, { giant, land, at }: told a minute before
			"Gone", -- player, { giant, land, share }: once for everybody who helped
		},
		State = { global = true, profile = true },
	}
end
