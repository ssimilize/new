-- The sticker album with 7 and 36 lines, a sticker being slapped on, and the odds.
--   python tools/shot.py eggs_book --strip 3 --size 1136x640
return function(s)
	local client, server, who
	s:Play({ systems = { "pets", "worlds", "eggs" }, clients = { "eggs" } }, function(c, h, player)
		client, server, who = c, h, player
		for _, line in { "staticat", "budling", "inklet", "bubblin", "jellow", "brassling" } do
			h:System("Pets"):Welcome(player, line, line == "budling" and "frost" or false)
		end
		h:System("Pets"):Welcome(player, "staticat", "thunder")
		h:System("Pets"):Welcome(player, "staticat", "candy")
		h.kernel.State:FlushAll()
		c:Advance(0.2)
	end)
	local Router = client.kernel.Router
	Router:Open("Eggs.Book", { place = 1 })
	s:Step(1.2)
	s:Shot("6 lines")
	Router:Close()
	s:Step(0.4)
	server:System("Pets"):Welcome(who, "cometkit", false)
	server.kernel.State:FlushAll()
	client:Advance(0.2)
	local Album = client.kernel:Get("Eggs").Album
	Album.add({ line = "cometkit", new = true })
	Router:Open("Eggs.Book")
	s:Step(1.9)
	s:Shot("she falls on it")
	s:Step(0.12)
	s:Shot("slap")
	s:Step(1.2)
	s:Shot("full")
	for _, page in { 3, 10 } do
		Router:Close()
		s:Step(0.4)
		Router:Open("Eggs.Book", { place = page })
		s:Step(1)
		s:Shot("page " .. page)
	end
end
