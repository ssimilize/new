--[[
	Jelly: what happens in the lagoon. A bounce is only movement: nobody asks the server for it, and nobody gets anything for it.
	The one thing it keeps, as long as the server runs: what the frog hums (global.Jelly.tune, shared/Piano).
]]
return function(T)
	return {
		Actions = {
			-- Played on the keys inside him: { { key, half beats since the first } }
			Tune = {
				args = T.struct({ notes = T.array(T.array(T.integer(0, 48), 2, 2), 8, 4) }),
				rate = 0.5,
			},
			Toe = { args = T.none, rate = 1 }, -- I have made the toe of the day laugh -> { stars, toes }
			Sugar = { args = T.none, rate = 1 }, -- the ants of the beach have their castle (shared/Sugar) -> { stars }
			Look = { args = T.none, rate = 1 }, -- the bubble of the goldfish has carried me up to the feathers (shared/Lift) -> { stars }
			Swallow = { args = T.none, rate = 1 }, -- I have fallen into her mouth: down Under the Bell (shared/Bell)
			Bubble = { args = T.none, rate = 1 }, -- I am in the first bubble: what lies in it today, and out -> { stars }
			Out = { args = T.none, rate = 1 }, -- out at the door
		},
		Topics = {
			"Cured", -- player, { line }: she has frightened somebody's hiccups away (way 7), and it stays with her
			"Bubble", -- player, { stars }: up all the pearls; stars = 0 when she was there today already
		},
		State = { global = true, profile = true },
		Cues = {
			"Bounced", -- { x, y, z, recipe, tapped, high, count, late }: my own body, off a skin of jelly
			"Song", -- the harp on the bridge, end to end in time
		},
	}
end
