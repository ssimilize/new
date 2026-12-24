--[[
	Hud: the edge of the screen, the one prompt, the marks. What travels: only who does not want to see whom.
]]
return function(T, _Content)
	return {
		Actions = {
			-- We two do not see each other's signs, ask nothing and do not come in, from now on
			Hide = { args = T.struct({ user = T.userId }), rate = 1 },
			-- Everybody again
			Show = { args = T.struct({}), rate = 1 },
			-- Of those who are here: whom I have blocked in Roblox
			Blocked = { args = T.struct({ users = T.array(T.userId, 60) }), rate = 1 },
		},
		State = { profile = true, session = true },
		Cues = {
			"Photo", -- { land, size }: a photo was taken in photo mode; the first one is a memory
			"Prompted", -- id | nil: which offer is on the screen
		},
	}
end
