-- Who has no finger: keys, then a pad. python labs/hud/dry.py keys --size 1280x720 --strip 3
return function(s)
	s:Play({ systems = {}, clients = { "hud" }, touch = false }, function(c)
		local Hud = c.kernel:Get("Hud")
		local Kit = Hud.Kit
		Kit.Loom.Share = 5
		Hud:Put("ladder", function(info)
			return Kit.Ladder({ Line = "staticat", Size = 1, Free = 5, Centre = info.centre })
		end)
		Hud:Put("power", function()
			return Kit.Button({ Name = "Power", Icon = "bolt", Tone = "main", Size = 54 })
		end)
		s:Step(1.5)
		Hud:Finger("drag")
		s:Step(1.7)
		s:Shot("keys")
		c:UseGamepad(true)
		s:Step(3.6)
		s:Shot("stick")
		Hud:Quiet("dream", true)
		Hud:Put("ring", function()
			local list = {}
			for i, name in { "Keep", "Treat", "Back" } do
				list[i] = Kit.Button({
					Name = name,
					Icon = if i == 1 then "hand" elseif i == 2 then "drop" else "heart",
					Tone = if i == 3 then "main" else "soft",
					Size = 92,
					Position = UDim2.fromOffset((i - 1) * 120, 0),
				})
			end
			return s.Core.UI.Make("Frame", {
				Name = "Choice",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(332, 92),
				Children = list,
			})
		end)
		Hud:Door(function() end)
		s:Step(1.6)
		s:Shot("chosen by itself")
	end)
end
