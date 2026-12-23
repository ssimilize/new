--[[
	Worlds: which places are open, the best height, pages and medals. What each payload means: README.md
	beside this folder; who talks to whom in which order: design/CORE_LOOP.md. There is no action: a
	player opens a world by flying there, never by asking.
]]
return function(_T, _Content)
	return {
		Events = {
			"PageDone", -- { place }: all four lines of this world live here
			"Medal", -- { rule, medal }: 1 bronze, 2 silver, 3 gold
		},
		Topics = {
			"Opened", -- { place }: once for each place, from low to high
			"Record", -- { metres, before }
			"PageDone", -- { place }
			"Medal", -- { rule, medal }
		},
		Cues = {
			"Entered", -- { place, art, rule }: the flyer (or the camera) crossed into this place
			"Opened", -- place: the banner of a new world unrolls
		},
		State = { profile = true, global = true },
	}
end
