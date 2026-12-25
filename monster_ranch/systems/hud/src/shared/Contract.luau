--[[
	Hud: the edge of the screen, the one prompt, the marks. What travels: who does not want to see whom, and how friends find each other.
]]
return function(T, _Content)
	return {
		Actions = {
			-- We two do not see each other's signs, ask nothing and do not come in, from now on
			Hide = { args = T.struct({ user = T.userId }), rate = 1 },
			-- That one again
			Show = { args = T.struct({ user = T.userId }), rate = 1 },
			-- Of those who are here: whom I have blocked in Roblox
			Blocked = { args = T.struct({ users = T.array(T.userId, 60) }), rate = 1 },
			-- Beside a friend on Roblox who is on this server -> { x, z }; the state: session.Hud.pals (server/Pals)
			Go = { args = T.struct({ user = T.userId }), rate = 1 },
			-- "Come" to all friends on Roblox who are too far away to see me wave -> { users }
			Call = { args = T.struct({}), rate = 1 },
			-- She has called me: yes -> { told }
			Yes = { args = T.struct({ user = T.userId }), rate = 1 },
		},
		Topics = {
			"Hid", -- { by, who, on }: user ids; by hides who (on) or shows her again. What is between the two ends at once
		},
		Events = {
			"Pal", -- { user, kind = "come" | "yes" | "here" | "came", x?, z?, why? }: a friend on Roblox says a word (server/Pals)
		},
		State = { profile = true, session = true },
		Cues = {
			"Photo", -- { land, size }: a photo was taken in photo mode; the first one is a memory
			"Shutter", -- the shutter of photo mode is pressed: the picture is taken 0.12 s from now
			"Prompted", -- id | nil: which offer is on the screen
		},
	}
end
