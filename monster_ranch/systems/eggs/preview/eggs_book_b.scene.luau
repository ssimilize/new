-- The full album, page by page.  python tools/shot.py eggs_book_b --strip 2 --size 1136x640
return function(s)
	local client
	local Lines = require(game:GetService("ReplicatedStorage").Content.Lines)
	s:Play({ systems = { "pets", "worlds", "eggs" }, clients = { "eggs" } }, function(c, h, player)
		client = c
		for _, line in Lines.List do
			h:System("Pets"):Welcome(player, line.id, false)
		end
		h.kernel.State:FlushAll()
		c:Advance(0.2)
	end)
	for _, page in { 6, 7, 8, 9 } do
		client.kernel.Router:Open("Eggs.Book", { place = page })
		s:Step(1)
		s:Shot("page " .. page)
		client.kernel.Router:Close()
		s:Step(0.4)
	end
end
