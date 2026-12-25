--[[
	Land: the Patchwork. What stands where is a pure function (Ground.luau) and is never sent; only what differs is.
]]
return function(T, _Content)
	return {
		Actions = {
			-- My finger went along the cloth of the folded land: so many stitches with stars (-> { ok, n, left } | { ok = false, why })
			Sew = { args = T.struct({ n = T.integer(1, 10) }), rate = 4 },
			-- A thing with a golden rim (shared/Golden): it does its act for everybody near it (-> { ok, n = the how manieth in a row })
			Touch = { args = T.struct({ key = T.id }), rate = 4 },
		},
		Events = {
			"Stitched", -- { n, first, mine }: stitches of mine lie there, from the first-th of all on (shared/Hem.place)
			"Touched", -- { key, user, size, n, x, z }: somebody near has touched a golden thing and stood there
		},
		Topics = {
			"Weather", -- nil, { land, weather }: a coat id, or "clear"
			"Hour", -- nil, { hour }: 0 to 23, one a minute
			"Regrown", -- nil, { key }
			"Stitched", -- player, { n, why, mine }: she has sewn on the hem of the folded land
			"Touched", -- player, { key, recipe, act, size, n }: a golden thing has answered her
			"Woken", -- player, { key, power }: a power has woken a thing
		},
		Cues = {
			"Built", -- land: its things stand
			"Dropped", -- land
			"Cloud", -- the cloud over a folded land has thrown me back
			"Golden", -- key, recipe, act, size, n, mine: a golden thing does its act on this screen
			"Hound", -- "beats" | "wakes" | "stands" | "turns" | "lies": the dog of Toon, once a week, when I am near; "rolls": somebody leans on him
		},
		State = { global = true, profile = true },
	}
end
