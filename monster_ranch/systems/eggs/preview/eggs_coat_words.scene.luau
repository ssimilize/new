-- The paw prints in three languages: card, book, page with the odds. Here a nest whose next egg wears a new coat.
-- python tools/shot.py eggs_coat_words --strip 3 --size 568x320
return function(s)
	local client, Eggs, send
	s:Play({ systems = { "eggs", "pets", "worlds" }, clients = { "eggs" } }, function(c, h, player)
		client = c
		Eggs = c.kernel:Get("Eggs")
		for _, line in { "staticat", "budling", "inklet", "bubblin", "jellow" } do
			h:System("Pets"):Welcome(player, line, false)
		end
		h:Section(player, "Worlds").open = 3
		h.kernel.State:Dirty(player, { "profile", "Worlds", "open" })
		send = function(prints)
			h:Section(player, "Eggs").prints = prints
			h.kernel.State:Dirty(player, { "profile", "Eggs", "prints" })
			h.kernel.State:FlushAll()
			c:Advance(0.2)
		end
	end)
	local UI = s.Core.UI
	local function ladder(best: number, label: string)
		local stop = UI.Mount(client.playerGui.Hud.Layer, function()
			local children = {}
			for nest = 1, 3 do
				children[nest] = UI.Make("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(208, 50),
					Position = UDim2.fromOffset(180, 220 - 52 * nest),
					Children = { Eggs:Card({ Nest = nest, Size = 5, Best = nest == best }) },
				})
			end
			return UI.Make(
				"Frame",
				{ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Children = children }
			)
		end)
		s:Step(1.2)
		s:Shot(label)
		stop()
	end
	local function page(place: number, label: string)
		client.kernel.Router:Open("Eggs.Book", { place = place })
		s:Step(1.5)
		s:Shot(label)
		client.kernel.Router:Close()
		s:Step(0.4)
	end
	for _, language in { "en", "es", "pt" } do
		(Eggs.Show()._ctx :: any).Prefs.Language(language)
		send({ toon = 8, jelly = 3, clay = 2 })
		s:Step(0.3)
		ladder(1, language .. " a full nest, marked")
		page(1, language .. " her page")
		page(10, language .. " a coat next")
	end
end
