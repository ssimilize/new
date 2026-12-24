-- The ladder in minute one: the finger of light, a light lost, a grey one asked, the first house, the finger taps.
return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c)
		local Hud = c.kernel:Get("Hud")
		local Kit, Live = Hud.Kit, s.Packages.Live
		Kit.Loom.Share = 5
		local size, free = Live.Value(3), Live.Value(0)
		Hud:Quiet("dream", true)
		Hud:Put("ladder", function(info)
			return Kit.Ladder({
				Line = "dawnling",
				Size = size,
				Free = free,
				Centre = info.centre,
				Tap = size,
			})
		end)
		local function go(seconds)
			for _ = 1, math.floor(seconds * 60 + 0.5) do
				s:Step(1 / 60)
			end
		end
		local pull = Live.Value(0)
		Hud:Put("skip", function()
			return Kit.Ribbon({ Name = "Skip", Icon = "skip", Pull = pull })
		end)
		go(1.5)
		local back = Hud:Finger("drag")
		go(0.9)
		s:Shot("drag a")
		go(1)
		s:Shot("drag b")
		pull(0.9)
		back()
		size(1)
		go(1)
		s:Shot("two are out")
		c:Click(Hud:Find("ladder"):FindFirstChild("Size2", true))
		go(0.35)
		s:Shot("asked for the house")
		go(2.5)
		free(2)
		Hud:Lit(2)
		go(0.45)
		s:Shot("lights run")
		go(0.35)
		s:Shot("the house glows")
		go(2.5)
		s:Shot("it goes on")
		Hud:Finger("tap", 2)
		go(0.45)
		s:Shot("tap")
		go(0.35)
		s:Shot("tapped")
	end)
end
