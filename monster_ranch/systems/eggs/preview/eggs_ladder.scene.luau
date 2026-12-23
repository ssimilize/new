-- The rungs of the ladder, as the flight shows them: on the meadow and at the fair eight prints bring a coat, on the peaks they rest.  python tools/shot.py eggs_ladder --size 568x320
return function(s)
	local client, Eggs
	s:Play({ systems = { "eggs", "pets", "worlds" }, clients = { "eggs" } }, function(c, h, player)
		client = c
		Eggs = c.kernel:Get("Eggs")
		c.kernel.Core.UI.Hud:Mode("off")
		local Rules = require(game:GetService("ReplicatedStorage").Systems.Eggs.Rules)
		local home = h:Section(player, "Pets").pets
		for nest, count in { 3, 2, 0, 0, 3, 0, 0, 4 } do
			for rarity = 1, count do
				local line = Rules.line(nest, rarity)
				h:System("Pets"):Welcome(player, line, false)
				if nest == 8 then
					for _, coat in require(game:GetService("ReplicatedStorage").Content.Coats).List do
						table.insert(home[line].coats, coat.id)
					end
				end
			end
		end
		h:Section(player, "Worlds").open = 9
		h:Section(player, "Eggs").prints =
			{ toon = 5, jelly = 8, clay = 7, plush = 8, foil = 8, painted = 3, film = 6, fluff = 4, moon = 8 }
		h.kernel.State:Dirty(player, { "profile", "Eggs", "prints" })
		h.kernel.State:Dirty(player, { "profile", "Worlds", "open" })
		h.kernel.State:FlushAll()
		c:Advance(0.2)
	end)
	local UI = s.Core.UI
	local Weather = require(game:GetService("ReplicatedStorage").Systems.Eggs.Weather)
	print("weather", Weather.at(1, 0) ~= nil)
	local best = require(game:GetService("ReplicatedStorage").Packages.Live).Value(3)
	UI.Mount(client.playerGui.Hud.Layer, function()
		local children = {}
		for nest = 1, 9 do
			local card = Eggs:Card({
				Nest = nest,
				Size = 9,
				Best = function()
					return best() == nest
				end,
				Do = function()
					best(nest)
				end,
			})
			local rung = UI.Make("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(208, 50),
				Position = UDim2.fromOffset(20 + 220 * ((nest - 1) // 5), 20 + 52 * ((nest - 1) % 5)),
				Children = {
					card,
					UI.Make("Frame", {
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(1, -36, 0.5, -4),
						Size = UDim2.fromOffset(38, 38),
						ZIndex = 5,
						Visible = function()
							return best() == nest -- as the flight's ladder does
						end,
						Children = { UI.Ring({ Value = 0.7, Size = 38, Thick = 7 }) },
					}),
				},
			})
			children[nest] = rung
		end
		return UI.Make(
			"Frame",
			{ BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Children = children }
		)
	end)
	s:Step(1.5)
	s:Shot("nests")
	best(2)
	s:Step(0.4)
	s:Shot("somebody new")
	best(1)
	s:Step(0.4)
	s:Shot("a coat")
	best(5)
	s:Step(0.4)
	s:Shot("a coat now")
end
