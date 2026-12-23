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
		return UI.Make(
			"Frame",
			{ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Children = children }
		)
	end)
	s:Step(1.2)
	s:Shot("the ladder with one pet")
	stop()
	-- The shell in her world has no band for the common one; the shell from the next world has all four.
	local UP = client.globals.CFrame.new(0, 400, 0)
	local held = {}
	for nest = 1, 2 do
		held[nest] = Eggs:New(nest, 1)
		held[nest]:Place(UP * client.globals.CFrame.new(nest * 3 - 4.5, 1, 0))
		held[nest]:Odds(0)
	end
	s:Camera(UP * client.globals.CFrame.lookAt(Vector3.new(0, 2, 7), Vector3.new(0, 1, 0)), 40)
	s:Step(1)
	s:Shot("two shells")
	client.kernel.Router:Open("Eggs.Book", { place = 10 })
	s:Step(1.2)
	s:Shot("the page with the odds")
end
