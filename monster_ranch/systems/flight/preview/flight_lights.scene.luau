-- The flyer from behind in the light of every world: a child in the wind, never a dark block.
--     python tools/shot.py flight/flight_lights --strip 3 --size 1136x640
return function(s)
	for _, world in s.Content.Worlds.List do
		local film: any
		s:Play(
			{ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight" } },
			function(c, h, player)
				film = c.kernel:Get("Flight").Preview(s, c, h, player, {
					base = 420,
					world = world.id,
					crew = { "budling", "staticat", "inklet" },
				})
			end
		)
		film:To(5.6, world.name)
	end
end
