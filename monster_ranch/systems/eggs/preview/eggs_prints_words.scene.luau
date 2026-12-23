-- The paw prints in Spanish and Portuguese: card, book, page with the odds.  python tools/shot.py eggs_prints_words --strip 3 --size 568x320
return function(s)
	local client, Eggs
	s:Play({ systems = { "eggs", "pets", "worlds" }, clients = { "eggs" } }, function(c, h, player)
		client = c
		Eggs = c.kernel:Get("Eggs")
		for _, line in { "staticat", "budling", "bubblin", "jellow" } do
			h:System("Pets"):Welcome(player, line, false)
		end
		h:Section(player, "Worlds").open = 3
		h:Section(player, "Eggs").prints = { toon = 5, jelly = 8, clay = 8 }
		h.kernel.State:Dirty(player, { "profile", "Worlds", "open" })
		h.kernel.State:Dirty(player, { "profile", "Eggs", "prints" })
		h.kernel.State:FlushAll()
		c:Advance(0.2)
	end)
	local UI = s.Core.UI
	for _, language in { "es", "pt" } do
		(Eggs.Show()._ctx :: any).Prefs.Language(language)
		s:Step(0.3)
		local stop = UI.Mount(client.playerGui.Hud.Layer, function()
			local children = {}
			for nest = 1, 3 do
				children[nest] = UI.Make("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(208, 50),
					Position = UDim2.fromOffset(180, 220 - 52 * nest),
					Children = { Eggs:Card({ Nest = nest, Size = 5, Best = nest == 3 }) },
				})
			end
			return UI.Make(
				"Frame",
				{ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Children = children }
			)
		end)
		s:Step(1.2)
		s:Shot(language .. " ladder")
		stop()
		for _, page in { 2, 10 } do
			client.kernel.Router:Open("Eggs.Book", { place = page })
			s:Step(1.5)
			s:Shot(language .. " page " .. page)
			client.kernel.Router:Close()
			s:Step(0.4)
		end
	end
end
