--[[
	Jelly: what happens in the lagoon. A bounce is only movement: nobody asks the server for it, and nobody gets anything for it.
]]
return function(_T)
	return {
		Cues = {
			"Bounced", -- { x, y, z, recipe, tapped, high, count, late }: my own body, off a skin of jelly
			"Song", -- the harp on the bridge, end to end in time
		},
	}
end
