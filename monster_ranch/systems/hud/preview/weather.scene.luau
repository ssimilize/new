-- The last page of the book: nothing yet, three weathers, all ten: python labs/hud/dry.py weather --size 568x320 --strip 2
return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c)
		local Hud = c.kernel:Get("Hud")
		local Kit, Live = Hud.Kit, s.Packages.Live
		local Skies = s.Content.Skies
		Kit.Loom.Share = 5
		local made, thanks = Live.Value({}), Live.Value(0)
		s.Core.UI.Mount(c.playerGui.Screens, function()
			return Kit.Page({
				Title = "Weather",
				Width = 548,
				Height = 304,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Children = { Hud:Weather({ Made = made, Thanks = thanks }) },
			})
		end)
		s:Step(2)
		s:Shot("nothing yet")
		made({ rainbow = 1, golden = 2, thunder = 1 })
		thanks(4)
		s:Step(1)
		s:Shot("three")
		local all = {}
		for _, sky in Skies.List do
			all[sky.coat] = 1
		end
		made(all)
		thanks(27)
		s:Step(1)
		c:Click(c.playerGui:FindFirstChild("Sky_comet", true))
		s:Step(0.5)
		s:Shot("all ten")
	end)
end
