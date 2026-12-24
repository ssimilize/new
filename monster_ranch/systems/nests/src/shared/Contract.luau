--[[
	Nests: eggs. The land in which one hatches decides the stuff.
]]
return function(T, Content)
	local egg = T.id
	return {
		Actions = {
			-- Two friends of mine at home -> { egg }
			Lay = { args = T.struct({ a = T.id, b = T.id }), rate = 0.5 },
			-- Take it along, or "none"
			Carry = { args = T.struct({ egg = egg }), rate = 2 },
			-- Into 40 of a stuff, at home
			Bed = { args = T.struct({ egg = egg, stuff = T.key(Content.Stuffs.ById) }), rate = 1 },
			-- It is ready -> { id }
			Open = { args = T.struct({ egg = egg }), rate = 1 },
		},
		Topics = {
			"Laid", -- player, { egg, line }
			"Hatched", -- player, { id, line, stuff }
		},
		State = { profile = true },
	}
end
