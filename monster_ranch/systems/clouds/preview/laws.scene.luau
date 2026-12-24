-- A weather is a law: the glass hill under a prism sky, a bath under the rainbow, warm air over a lamp under embers.
-- python tools/shot.py clouds/laws --size 568x320 --scale 1 --strip 4
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Lands = require(replicated.Content.Lands)
	local Warm = require(replicated.Systems.Powers.Warm)
	local c, h, player = s:Play({
		systems = { "bag", "big", "land", "friends", "mount", "clouds", "powers" },
		clients = { "big", "land", "friends", "mount", "hud", "clouds", "powers" },
	}, function(c, h, player)
		c:Advance(0.5)
		h:System("Big"):Play(player, 8, "scene")
		c:Advance(1)
	end)
	local Big, Land, Seat = h:System("Big"), h:System("Land"), h:System("Mount")
	local Mount = c.kernel:Get("Mount")
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("toon"), 100)
	local function put(x, z, seconds)
		Seat:Put(player, x, Land:Floor(x, z), z, "scene", 0)
		s:Step(seconds or 1)
	end
	local function size(n)
		Big:SetSize(player, Seat:Lead(player), n)
	end
	local function look(from, to, wide)
		local feet = Mount:Place().Position
		s:Camera(CFrame.lookAt(feet + from, feet + to), wide or 60)
	end
	local function sky(coat)
		Land:SetWeather("toon", coat, 600)
		s:Step(10)
	end

	-- Deep enough to be wet, and near its shore.
	local wet, lamp
	for x = -560, 560, 24 do
		for z = -560, 560, 24 do
			local deep = Land:Water(x, z) - Land:Floor(x, z)
			if not wet and deep > 3 and deep < 9 and Lands.at(x, z) == "toon" then
				wet = { x, z }
			end
		end
	end
	for _, row in Land:Things(0, 0, 600) do
		if not lamp and Warm.is(row.recipe) and row.natural <= 1 and not row.lost then
			lamp = row
		end
	end

	sky("prism")
	put(wet[1], wet[2], 0.5)
	size(3)
	s:Step(1)
	size(0)
	for n, wait in { 0.35, 0.5, 1.2 } do
		s:Step(wait)
		look(Vector3.new(90, 40, -190), Vector3.new(0, 10, 0))
		s:Shot("prism: thrown onto the hill she was " .. n)
	end
	look(Vector3.new(9, 7, -14), Vector3.new(0, 1, 0))
	s:Shot("up there")
	s:Step(9)

	sky("rainbow")
	put(wet[1] + 30, wet[2], 2)
	look(Vector3.new(7, 5, -9), Vector3.new(0, 1, 0))
	s:Shot("rainbow: a bath in something else")

	sky("ember")
	put(lamp.x + 4, lamp.z - 4)
	look(Vector3.new(26, 16, -34), Vector3.new(0, 10, 0))
	s:Shot("ember: warm air over a lamp")
	Mount:Fling(40)
	for n = 1, 2 do
		s:Step(1)
		s:Shot("ember: up she goes " .. n)
	end
end
