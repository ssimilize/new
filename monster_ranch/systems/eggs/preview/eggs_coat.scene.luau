-- A newborn, and her weather finds her.  python tools/shot.py eggs_coat --strip 3 --size 1136x640
return function(s)
	local film
	s:Play({ systems = { "pets", "worlds", "eggs" }, clients = { "eggs", "pets" } }, function(c, h, player)
		film = c.kernel:Get("Eggs").Preview(s, c, h, player, { crew = { { "budling", 12 } } })
	end)
	s.Core.World.Kit:Ready(
		{ "toon/cradle", "toon/egg", "toon/egg_thunder", "jelly/egg", "toon/egg_rainbow" },
		40
	)
	s:Step(1)
	for _, row in { { "staticat", "thunder" }, { "bubblin", "rainbow" } } do
		film:Egg({ line = row[1], size = 2, coat = row[2], bullseye = true })
		film:Until("love")
		film:On(2.3, row[2] .. ": her own colours")
		film:On(0.9, "it finds her")
		film:On(0.3, "and again")
		film:On(1, "worn")
		film:Tap()
		film:On(0.3)
	end
end
