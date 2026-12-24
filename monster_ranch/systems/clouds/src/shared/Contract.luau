--[[
	Clouds: whoever is as big as a hill makes the weather. Rows as in shared/Sky. Only somebody who rides a hill may touch one.
]]
return function(T)
	local id = T.string(16, 2)
	return {
		Actions = {
			Bat = { args = T.struct({ id = id, x = T.number(-1, 1), z = T.number(-1, 1) }), rate = 2 }, -- which way it goes
			Take = { args = T.struct({ id = id }), rate = 1 },
			Wring = { args = T.none, rate = 1 }, -- -> { stars, later }: full, it is the weather; white, a shower; later = the land still rests, it stays full
			Drop = { args = T.none, rate = 1 },
		},
		Events = {
			"Wrung", -- to everybody: { id, land, coat | false, x, z }
			"Heart", -- to the maker and to her who thanks: { from, to = userId, coat }
		},
		Topics = {
			"Rain", -- nil, { land, coat, by = { userId }, till, x, z }: somebody has wrung out a weather, or a Hill has
			"Made", -- player, { coat, first }
			"Shower", -- player, { land, x, z }: a white one: what lies under it is wet
			"Used", -- player, { coat, by = { userId } }: the first time this weather was good for something she did; by = who made it, {} = the land
			"Thanked", -- player, { n }
		},
		State = { global = true, profile = true },
	}
end
