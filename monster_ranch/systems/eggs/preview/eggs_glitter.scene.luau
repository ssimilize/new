-- The weather on the stickers, ten coats on three pages.  python tools/shot.py eggs_glitter --strip 3 --size 1136x640
return function(s)
	local client
	local Content = game:GetService("ReplicatedStorage").Content
	local Lines, Coats = require(Content.Lines), require(Content.Coats)
	s:Play({ systems = { "pets", "worlds", "eggs" }, clients = { "eggs" } }, function(c, h, player)
		client = c
		local save = h:Section(player, "Pets")
		for index = 1, 12 do
			local line, coat = Lines.List[index].id, Coats.List[(index - 1) % 10 + 1].id
			h:System("Pets"):Welcome(player, line, coat)
			save.pets[line].worn = coat
		end
		h.kernel.State:Dirty(player, { "profile", "Pets", "pets" })
		h.kernel.State:FlushAll()
		c:Advance(0.2)
	end)
	for page = 1, 3 do
		client.kernel.Router:Open("Eggs.Book", { place = page })
		s:Step(1.9)
		s:Shot("page " .. page)
		s:Step(0.35)
		s:Shot("a little later")
		s:Step(0.5)
		s:Shot("later")
		client.kernel.Router:Close()
		s:Step(0.4)
	end
end
