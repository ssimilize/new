-- One single pet at home: what the ladder, the shell and the book say about the next egg.  python tools/shot.py eggs_second --strip 2 --size 568x320
return function(s)
	local client, Eggs
	s:Play({ systems = { "eggs", "pets", "worlds" }, clients = { "eggs" } }, function(c, h, player)
		client = c
		Eggs = c.kernel:Get("Eggs")
		h:System("Pets"):Welcome(player, "staticat", false)
		h.kernel.State:FlushAll()
		c:Advance(0.2)
	end)
	local UI = s.Core.UI
	local stop = UI.Mount(client.playerGui.Hud.Layer, function()
		local children = {}
		for nest = 1, 3 do
			children[nest] = UI.Make("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(208, 50),
				Position = UDim2.fromOffset(150, 220 - 52 * nest),
				Children = {
					Eggs:Card({
						Nest = nest,
						Size = 1,
						Best = function()
							return nest == 3
						end,
					}),
				},
			})
		end
		return UI.Make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Children = children })
	end)
	s:Step(1.2)
	s:Shot("the ladder with one pet")
	stop()
	client.kernel.Router:Open("Eggs.Book", { place = 10 })
	s:Step(1.2)
	s:Shot("the page with the odds")
end
