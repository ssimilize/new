-- What stands on the glass at home: three flags, the house, the map, the sizes, and a present that waits in the corner behind them.
-- python labs/hud/dry.py home --size 568x320 --strip 2
return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c)
		local Hud = c.kernel:Get("Hud")
		local Kit = Hud.Kit
		Kit.Loom.Share = 5
		Hud:Put("team", function()
			return Kit.Team({
				Rows = function()
					return {
						{ id = "a", line = "staticat", size = 1 },
						{ id = "b", line = "mochibun", size = 0 },
						{ id = "c", line = "inklet", size = 0, away = true },
					}
				end,
			})
		end)
		Hud:Put("tool", function()
			return Kit.Button({ Name = "Build", Icon = "home", Size = 54 })
		end)
		c.localPlayer.Character:FindFirstChild("HumanoidRootPart").CFrame = CFrame.new(0, 0, 8)
		s:Camera(CFrame.lookAt(Vector3.new(0, 14, 34), Vector3.new(0, 10, 0)), 60)
		for i, x in { -18, -10, 20 } do
			local away = Hud:Offer("gift", {
				icon = "gift",
				picture = if i == 3 then { line = "cometkit", form = 1 } else nil, -- who works there looks out
				x = x,
				y = 20,
				z = 0,
				reach = 60,
				fn = function() end,
			})
			local gone = Hud:Mark("now", { icon = "egg", x = x - 8, y = 21, z = 0 })
			s:Step(1.5)
			s:Shot("a present " .. i)
			away()
			gone()
		end
	end)
end
