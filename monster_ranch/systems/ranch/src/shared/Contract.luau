--[[
	Ranch: the plot, the pile, Big Mama, morning wind, wishes. What each payload means: README.md beside
	this folder; who talks to whom in which order: design/CORE_LOOP.md.
]]
return function(T, Content)
	return {
		Actions = {
			-- The player ran into the pile -> { stars, jar }
			Collect = { args = T.none, rate = 1 },
			-- Big Mama's jump of the day; id as in Seesaw.Jump -> Launch, and then Seesaw.Taps as always
			Mama = { args = T.struct({ id = T.integer(1, 1e9) }), rate = 1 },
			-- One stroke over a pet of the player's own -> nothing
			Pat = { args = T.struct({ line = T.key(Content.Lines.ById) }), rate = 3 },
		},
		Events = {
			"WishGranted", -- { line, kind, stars, hearts }
		},
		Topics = {
			"Collected", -- { stars }
			"WishGranted", -- { line, kind, stars }
			"MamaJumped", -- { day }
		},
		Cues = {
			"PileBurst", -- stars
			"WishShown", -- line, kind
			"WishGranted", -- line, kind
			"MamaStirred", -- awake
			"CameHome", -- the player stands on the own plot again
		},
		State = { profile = true, session = true, global = true },
	}
end
