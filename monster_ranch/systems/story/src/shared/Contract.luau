--[[
	Story: the first minute, nine footprints, the hearts of the lands, Baron Most.
]]
return function(T, _Content)
	return {
		Actions = {
			-- A film or a step was seen and does not come again
			Seen = { args = T.struct({ step = T.id }), rate = 2 },
			-- A photo was taken: the first one is a memory of the whole team, later ones change nothing
			Photo = { args = T.none, rate = 0.5 },
			-- All her light into the first new friend, and Mama onto its head: once (server/Pour)
			Pour = { args = T.none, rate = 1 },
			-- She stands before a place of `tasks` and nothing comes of it: what would somebody do who knows the game? (Tasks:Hint)
			How = { args = T.struct({ task = T.id }), rate = 1 },
			-- The prompt at a place of the story of the land she is in. Toon: mole, snail, rope, pants, pour, swing (server/Toon);
			-- Fluff: ruff, back, hip, tail, pen, pillow, bag, count (server/Fluff); Painted: eye1, eye2, snuff, brush (server/Painted);
			-- Plush: thread, needle, pull, ball, slide, swing (server/Plush); Jelly: hat, tub, pour (server/Jelly)
			Do = { args = T.struct({ id = T.id }), rate = 3 },
		},
		Events = {
			"Film", -- { id }
			"Paint", -- { wet, down }: seconds her paint stays wet, and which cells of the mane she has (server/Painted)
			"Sea", -- { what, n }: the bathtub with the sea on her back, and what becomes of it (server/Jelly)
			"Thread", -- { what, n }: the red thread in her hand, the paw above her, the post it hangs on (server/Plush)
			"Tread", -- { land, down = { [number of a stand as text] = true } }: what is pressed at a footprint (server/Prints)
		},
		Topics = {
			"Step", -- player, { step }
			"Heart", -- player, { land, hearts, piece, enough }: enough = with this one its Hill may be called
			"Print", -- player, { land }
		},
		Cues = {
			"Minute", -- phase of the first minute, or false
			"Lead", -- { id, x, z }: the light on her shoulder flies ahead to that (shared/Pull)
		},
		-- session hands = { what her hands did last, before that } (shared/Pull)
		State = { profile = true, session = true },
	}
end
