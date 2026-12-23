-- The egg on a real flight: ladder, dive, weather, pad, cradle.  python tools/shot.py eggs_flight --strip 4 --size 1136x640
return function(s)
	local film
	s:Play(
		{ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight", "eggs" } },
		function(c, h, player)
			film = c.kernel:Get("Flight").Preview(s, c, h, player, { base = 420, crew = { "budling" } })
		end
	)
	local names = { "toon/cradle", "clay/egg", "clay/egg_cup", "clay/egg_top" }
	for _, coat in
		{ "thunder", "frost", "rainbow", "golden", "shadow", "candy", "comet", "aurora", "ember", "prism" }
	do
		table.insert(names, "toon/cloud_" .. coat)
		table.insert(names, "toon/egg_" .. coat)
	end
	s.Core.World.Kit:Ready(names, 60)
	film:Until("ladder")
	film:On(1.3, "ladder")
	film:Until("dive")
	for _, more in { 0.5, 1.5, 1.5, 1, 0.7, 0.7, 0.7, 0.7 } do
		film:On(more, "dive")
	end
	film:Until("down")
	film:On(0.3, "pad")
	film:Until("home")
	for _, more in { 0.2, 0.6, 0.8, 1.2 } do
		film:On(more, "home")
	end
	film:On(8, "later")
end
