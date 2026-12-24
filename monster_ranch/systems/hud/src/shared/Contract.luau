--[[
	Hud: the edge of the screen, the one prompt, the marks. Client only: nothing travels.
]]
return function(_T, _Content)
	return {
		Cues = {
			"Photo", -- { land, size }: a photo was taken in photo mode; the first one is a memory
			"Prompted", -- id | nil: which offer is on the screen
		},
	}
end
