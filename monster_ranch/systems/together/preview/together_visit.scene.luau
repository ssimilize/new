-- A visit: the bubble, the gate, my giant beside their ramp, a sticker on the board, a wave and a high five.
return function(s)
	local QUARTER = 1798891200
	local c, h, players =
		require(game:GetService("ReplicatedStorage").Systems.Together.Cast)(s, QUARTER + 60, { count = 3 })
	local Sky = s.Content.Sky
	local lookAt = c.globals.CFrame.lookAt
	local plot = Sky.plot(2)
	local function press(name)
		for _, button in c:Buttons() do
			if button.Name == name then
				c:Click(button)
				return
			end
		end
		error("no button " .. name)
	end
	local function view(from, at, fov)
		s:Camera(lookAt(plot * from, plot * at), fov or 60)
	end
	for index, name in { "star", "paw", "cloud", "egg", "moon" } do
		table.insert(h:Section(players[2], "Together").stickers, { s = name, u = index, n = "Mia" })
	end
	s:Step(1)
	local parts = c.kernel:Get("Together"):_parts()
	local home = Sky.plot(1)
	c.character:PivotTo(home * CFrame.new(47, 3, 10))
	s:Camera(lookAt(home * Vector3.new(66, 9, 30), home * Vector3.new(44, 6, 6)), 60)
	c.world:Run(function()
		c.kernel:Get("Together"):Visit(players[2].UserId)
	end)
	s:Step(0.25)
	s:Shot("bubble")
	view(Vector3.new(16, 12, -12), Vector3.new(8, 4, -50), 62)
	s:Step(2.2)
	s:Shot("at the gate")
	press("Help")
	view(Vector3.new(16, 14, 12), Vector3.new(-16, 4, -26), 66)
	s:Step(1.2)
	s:Shot("she comes")
	s:Step(1.4)
	s:Shot("she waits")
	press("Stickers")
	s:Step(0.3)
	press("Stick_heart")
	view(Vector3.new(16, 6, -42), Vector3.new(15, 4.6, -56), 56)
	s:Step(0.6)
	s:Shot("a sticker")
	s:Step(0.8)
	s:Shot("it stays")
	-- Somebody beside me.
	local twin = c.character:Clone()
	twin.Parent = s.workspace
	twin:PivotTo(plot * CFrame.new(-1, 3, -44))
	c.character:PivotTo(plot * CFrame.new(6, 3, -44))
	local me, mate = players[1].UserId, players[2].UserId
	getmetatable(parts.hello).Who = function(user)
		return if user == me then c.character else twin
	end
	s:Avatar(plot * CFrame.new(-1, 0, -44) * CFrame.Angles(0, -math.pi / 2, 0))
	s:Avatar(plot * CFrame.new(6, 0, -44) * CFrame.Angles(0, math.pi / 2, 0))
	view(Vector3.new(3, 5, -30), Vector3.new(2.5, 6, -44), 56)
	parts.hello:Waved(mate, "hello")
	s:Step(0.6)
	s:Shot("hello")
	parts.hello:Hand(mate, me)
	parts.hello:Hand(me, mate)
	s:Step(0.8)
	s:Shot("hands up")
	parts.hello:Clap(me, mate)
	s:Step(0.22)
	s:Shot("almost")
	s:Step(0.14)
	s:Shot("clap")
	s:Step(0.3)
	s:Shot("yes!")
end
