--[[
	Odd: five ways in which one is not what it seems. What she does is a size and a place, so there is hardly an action. Shapes: src/server.
]]
return function(T, _Content)
	return {
		Actions = {
			-- "There, on your back!" (way 17): whoever says so first gets a treat and a heart -> {}
			Point = { args = T.struct({ user = T.userId }), rate = 2 },
			-- The shutter has clicked (way 28). Who stands where is known here -> { stranger = boolean }
			Snap = { args = T.none, rate = 1 },
			-- This one holds on to the ground (way 14) -> { right = boolean }
			Tap = { args = T.none, rate = 4 },
		},
		Events = {
			"Told", -- { way, what, .. }: something to see right now; the fields of each stand in src/server/<Way>.luau
			"Found", -- { way, line, stuff, egg = boolean, heart = boolean }: in my hands
		},
		Topics = {
			"Found", -- player, { way, line, stuff }
		},
		State = { profile = true, session = true, global = true },
	}
end
