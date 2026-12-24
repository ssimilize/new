-- The nine tricks as cards, a thought over a wild one's head, then small beside it; and a card for something won.
-- python labs/hud/dry.py trick --size 568x320 --strip 2
return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c)
		local Hud = c.kernel:Get("Hud")
		local Kit, Make = Hud.Kit, s.Core.UI.Make
		Kit.Loom.Share = 5
		local stop = s.Core.UI.Mount(c.playerGui.Screens, function()
			local cards = {}
			for i, stuff in { "ink", "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon" } do
				local card =
					Hud:TrickCard({ Stuff = stuff, Known = i ~= 6, Line = "mochibun", Mine = "staticat" })
				card.Position = UDim2.fromOffset((i - 1) % 3 * 172, (i - 1) // 3 * 66)
				cards[i] = card
			end
			return Kit.Page({
				Title = "Book",
				Width = 548,
				Height = 304,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Children = {
					Make(
						"Frame",
						{ BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Children = cards }
					),
				},
			})
		end)
		s:Step(2.5)
		s:Shot("nine cards")
		stop()
		Hud:Quiet("fight", true)
		Hud:Heart(1, {
			Left = function()
				return 2
			end,
			Got = function()
				return 1
			end,
			Over = function()
				return Vector2.new(390, 130)
			end,
		})
		local away = Hud:Trick({
			Stuff = "film",
			Line = "mochibun",
			Mine = "staticat",
			Over = function()
				return Vector2.new(390, 130)
			end,
		})
		s:Step(1.4)
		s:Shot("it remembers")
		s:Step(2)
		s:Shot("small beside it")
		away()
		Hud:Trick({
			Stuff = "paint",
			Line = "inklet",
			Mine = "staticat",
			Over = function()
				return Vector2.new(400, 40)
			end,
		})
		s:Step(1.4)
		s:Shot("a high head")
		Hud:Heart(nil)
		Hud:Quiet("fight", false)
		Hud:Gift({
			Art = function(side)
				return Kit.Icon("feather", { Size = side, On = "page" })
			end,
			Text = "Starfeather wings",
			Raw = true,
			Do = function() end,
		})
		s:Step(1.6)
		s:Shot("won")
	end)
end
