--[[
	Postcards: a picture is taken on the device of the player; the server only keeps which stamps a ranch has.
]]
return function(T, _Content)
	return {
		Actions = {
			-- A picture on the paper of this world (its place, 1 to 9) was taken -> { new = is this stamp a new one }
			Taken = { args = T.struct({ place = T.integer(1, 9) }), rate = 1 },
		},
		Topics = {
			"Taken", -- { place, places }: places = how many different stamps there are now
		},
		State = { profile = true },
	}
end
