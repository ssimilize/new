-- The flags with their keys: T, F2, F3 on a keyboard, LB and RB on a pad. python labs/hud/dry.py flagkeys --size 1280x720 --strip 2
return function(s)
	s:Play({ systems = {}, clients = { "hud" }, touch = false }, function(c)
		c.kernel:Get("Hud").Kit.Loom.Share = 5
		local lines = { a = "staticat", b = "mochibun", d = "inklet" }
		c.kernel._systems.Friends = {
			state = "ready",
			module = {
				Name = "Friends",
				Team = function()
					return { "a", "b", "d" }
				end,
				Get = function(_, id)
					return { id = id, line = lines[id] }
				end,
				IsOut = function()
					return false
				end,
			},
		}
		s:Step(3)
		s:Shot("keyboard")
		c:UseGamepad(true)
		s:Step(2)
		s:Shot("pad")
	end)
end
