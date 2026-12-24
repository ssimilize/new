--[[
	Land: the Patchwork. What stands where is a pure function (Ground.luau) and is never sent; only what differs is.
]]
return function(T, _Content)
	return {
		Actions = {
			-- My finger went along the cloth of the folded land: so many stitches with stars (-> { ok, n, left } | { ok = false, why })
			Sew = { args = T.struct({ n = T.integer(1, 10) }), rate = 4 },
		},
		Events = {
			"Stitched", -- { n, first, mine }: stitches of mine lie there, from the first-th of all on (shared/Hem.place)
		},
		Topics = {
			"Weather", -- nil, { land, weather }: a coat id, or "clear"
			"Hour", -- nil, { hour }: 0 to 23, one a minute
			"Regrown", -- nil, { key }
			"Stitched", -- player, { n, why, mine }: she has sewn on the hem of the folded land
			"Woken", -- player, { key, power }: a power has woken a thing
		},
		Cues = {
			"Built", -- land: its things stand
			"Dropped", -- land
			"Cloud", -- the cloud over a folded land has thrown me back
			"Hound", -- "beats" | "wakes" | "stands" | "turns" | "lies": the dog of Toon, once a week, when I am near; "rolls": somebody leans on him
		},
		State = { global = true, profile = true },
	}
end
