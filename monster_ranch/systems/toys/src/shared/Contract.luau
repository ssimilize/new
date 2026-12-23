--[[
	Toys: things played with by hand, hats of the pets, the trail of the flyer. What each payload means: README.md beside this
	folder. Food is `Decor.Treat`.
]]
return function(T, Content)
	local things = {}
	for _, list in { Content.Toys.Toys, Content.Toys.Hats, Content.Trails.List } do
		for _, row in list do
			things[row.id] = true
		end
	end
	local function orNone(check: any)
		return function(value: any): (boolean, string?)
			if value == "none" then
				return true
			end
			return check(value)
		end
	end
	return {
		Actions = {
			-- A toy, a hat or a trail, once and for ever -> { hearts }. Asked twice it costs once
			Buy = { args = T.struct({ id = T.key(things) }), rate = 4 },
			-- What this pet has on her head, or "none" -> { line, hat }
			Wear = {
				args = T.struct({
					line = T.key(Content.Lines.ById),
					hat = orNone(T.key(Content.Toys.HatById)),
				}),
				rate = 5,
			},
			-- What the player draws through the sky, or "none" -> { trail }
			Trail = { args = T.struct({ id = orNone(T.key(Content.Trails.ById)) }), rate = 5 },
		},
		Events = {
			"Gift", -- { ids = { id }, why }: things that came by themselves
		},
		Topics = {
			"Bought", -- { id }
			"Given", -- { id, why }
			"Worn", -- { line, hat }
		},
		Cues = {
			"Playing", -- true while the player plays by hand
			"Threw", -- id
			"Fetched", -- line: a pet brought it back
			"Ate", -- line, food, "love" | "like" | "no"
		},
		State = { profile = true },
	}
end
