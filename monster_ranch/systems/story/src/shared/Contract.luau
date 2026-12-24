--[[
	Story: the first minute, nine footprints, the hearts of the lands, Baron Most.
]]
return function(T, _Content)
	return {
		Actions = {
			-- A film or a step was seen and does not come again
			Seen = { args = T.struct({ step = T.id }), rate = 2 },
			-- The prompt at a place of the story of the land she is in. Toon: mole, snail, rope, pants, pour (server/Toon);
			-- Fluff: ruff, back, hip, tail, pen, pillow, bag, count (server/Fluff)
			Do = { args = T.struct({ id = T.id }), rate = 3 },
		},
		Events = {
			"Film", -- { id }
			"Tread", -- { land, down = { [number of a stand as text] = true } }: what is pressed at a footprint (server/Prints)
		},
		Topics = {
			"Step", -- player, { step }
			"Heart", -- player, { land, hearts, piece }
			"Print", -- player, { land }
		},
		Cues = {
			"Minute", -- phase of the first minute, or false
			"Lead", -- { id, x, z }: the light on her shoulder flies ahead to that (shared/Pull)
		},
		State = { profile = true },
	}
end
