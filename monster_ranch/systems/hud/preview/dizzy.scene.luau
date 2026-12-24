-- A body she only holds a moment longer: the lights around it run out. python labs/hud/dry.py dizzy --size 568x320 --strip 3
return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c)
		local Hud = c.kernel:Get("Hud")
		Hud.Kit.Loom.Share = 5
		c.kernel._systems.Friends = {
			state = "ready",
			module = {
				Name = "Friends",
				Team = function()
					return { "a" }
				end,
				Get = function()
					return { id = "a", line = "staticat" }
				end,
			},
		}
		local share = s.Packages.Live.Value(1)
		Hud:Put("ladder", function(info)
			return Hud.Kit.Ladder({
				Line = "staticat",
				Size = 2,
				Free = 0,
				Centre = info.centre,
				Dizzy = function()
					return share()
				end,
			})
		end)
		for _, n in { 1, 0.6, 0.2 } do
			share(n)
			s:Step(1.5)
			s:Shot("left " .. n)
		end
	end)
end
