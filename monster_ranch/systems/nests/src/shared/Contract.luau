--[[
	Nests: eggs. The land in which one hatches decides the stuff. An egg id is "e7", "none" = no egg on my back.
]]
return function(T, Content)
	local egg = T.id
	return {
		Actions = {
			-- Two friends of mine, at my nest: a gives the family, b the coat -> { egg }
			Lay = { args = T.struct({ a = T.id, b = T.id }), rate = 0.5 },
			-- Onto my back, at my nest; "none": back home, from anywhere -> { egg }
			Carry = { args = T.struct({ egg = egg }), rate = 2 },
			-- Into 40 of a stuff, at my nest -> { till }
			Bed = { args = T.struct({ egg = egg, stuff = T.key(Content.Stuffs.ById) }), rate = 1 },
			-- It is ready, here -> { id, line, stuff, coat }
			Open = { args = T.struct({ egg = egg }), rate = 1 },
			-- The egg that hops after me may come along -> { egg }
			Adopt = { args = T.none, rate = 1 },
			-- The egg on my back: it thinks of something it wants to see -> { wish = false | { kind, land, at, coat? } }
			Stroke = { args = T.none, rate = 2 },
			-- A jar of weather over an egg, on my back or at my nest -> { left }
			Pour = { args = T.struct({ egg = egg, coat = T.key(Content.Coats.ById) }), rate = 1 },
		},
		Events = {
			"Liked", -- { egg, kind, granted, x, z }: it has seen what it wanted to see
			"Dyed", -- { egg, coat }: a whole minute under this weather, now it wears it
			"Dewed", -- { egg, left }: a shower of dew has warmed it; left = so many still wait
			"Sat", -- { egg, sits, well }: well = false: nobody sat down in time, it asks again
			"Born", -- { user, id, line, stuff, coat, cap, x, z }: to everybody near
		},
		Topics = {
			"Laid", -- player, { egg, line, way }
			"Hatched", -- player, { id, line, stuff, coat, way }
		},
		Cues = {
			"Hatched", -- { id, line, stuff, coat }: it is out of the shell, in this frame
		},
		State = { profile = true, session = true, global = true },
	}
end
