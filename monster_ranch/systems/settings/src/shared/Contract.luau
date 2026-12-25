--[[
	Settings: what the player prefers. Only what was changed is sent and kept; the rest is what the device says.
]]
return function(T, _Content)
	local loud = T.optional(T.number(0, 1))
	local switch = T.optional(T.boolean)
	return {
		Actions = {
			-- Any of them -> what is kept now
			Set = {
				args = T.struct({
					music = loud,
					effects = loud,
					buzz = switch,
					motion = switch,
					left = switch,
					taps = switch,
					gentle = switch,
					quality = T.optional(T.integer(0, 3)), -- 0: the game measures and chooses
					language = T.optional(T.enum({ "en", "es", "pt" })),
				}),
				rate = 3,
			},
		},
		State = { profile = true },
	}
end
