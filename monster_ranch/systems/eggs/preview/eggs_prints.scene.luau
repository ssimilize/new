-- The paw prints in the book: five, all eight, and the page with the odds.  python tools/shot.py eggs_prints --strip 3 --size 568x320
return function(s)
	local client
	s:Play({ systems = { "eggs", "pets", "worlds" }, clients = { "eggs" } }, function(c, h, player)
		client = c
		for _, line in { "staticat", "budling", "bubblin", "jellow" } do
			h:System("Pets"):Welcome(player, line, false)
		end
		h:Section(player, "Worlds").open = 3
		h:Section(player, "Eggs").prints = { toon = 5, jelly = 8 }
		h.kernel.State:Dirty(player, { "profile", "Worlds", "open" })
		h.kernel.State:Dirty(player, { "profile", "Eggs", "prints" })
		h.kernel.State:FlushAll()
		c:Advance(0.2)
	end)
	for index, page in { 1, 2, 10 } do
		client.kernel.Router:Open("Eggs.Book", { place = page })
		s:Step(if index == 1 then 2.5 else 2)
		s:Shot("page " .. page)
		client.kernel.Router:Close()
		s:Step(0.5)
	end
end
