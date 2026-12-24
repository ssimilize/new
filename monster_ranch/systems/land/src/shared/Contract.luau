--[[
	Land: the Patchwork. What stands where is a pure function (Ground.luau) and is never sent; only what differs is.
]]
return function(_T, _Content)
	return {
		Topics = {
			"Weather", -- nil, { land, weather }: a coat id, or "clear"
			"Hour", -- nil, { hour }: 0 to 23, one a minute
			"Regrown", -- nil, { key }
			"Woken", -- player, { key, power }: a power has woken a thing
		},
		Cues = {
			"Built", -- land: its things stand
			"Dropped", -- land
			"Cloud", -- the cloud over a folded land has thrown me back
			"Hound", -- "beats" | "wakes" | "stands" | "turns" | "lies": the dog of Toon, once a week, when I am near
		},
		State = { global = true },
	}
end
