-- The very first seconds: the fur, the breath, the line for a slow phone, half an eye, and the sleeping face behind it.
return function(s)
	local c = s:Play({
		cover = true,
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "opening" },
		clients = {},
		noBoot = true,
	})
	s:Step(1.1)
	s:Shot("nothing has arrived")
	s:Step(1.4)
	s:Shot("she breathes")
	s:Step(4.5)
	s:Shot("a slow phone")
	s.game:GetService("ReplicatedFirst"):SetAttribute("Ready", "awake")
	s:Step(0.1)
	s:Shot("ready")
	s:Step(0.22)
	s:Shot("she looks")
	s:Step(0.25)
	s:Shot("it opens")

	c = s:Play({
		cover = true,
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "opening" },
		clients = { "pets", "eggs", "flight", "seesaw", "ranch", "opening" },
	})
	local gui = c.playerGui.Cover
	local waited = 0
	while not s.game:GetService("ReplicatedFirst"):GetAttribute("Ready") and waited < 10 do
		s:Step(1 / 60)
		waited += 1 / 60
	end
	print("ready after", waited)
	s:Step(0.26)
	s:Shot("a new player: half an eye")
	s:Step(0.25)
	s:Shot("falls shut again")
	s:Step(0.15)
	s:Shot("through the fur")
	s:Step(0.25)
	s:Shot("she sleeps " .. tostring(gui.Parent == nil))
end
