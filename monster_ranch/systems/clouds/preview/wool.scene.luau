-- A cat as tall as a hill with a cloud between her paws: she bats it, takes it, soaks it in the low sun, wrings it out.
-- python tools/shot.py clouds/wool --size 568x320 --scale 1 --strip 4
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Sky = require(replicated.Systems.Clouds.Sky)
	local Config = require(replicated.Systems.Clouds.Config)
	local X, Z = 60, 180 -- a free meadow
	local c, h, player = s:Play({
		systems = { "bag", "big", "land", "friends", "mount", "clouds" },
		clients = { "big", "land", "friends", "mount", "hud", "clouds" },
	}, function(c, h, player)
		c:Advance(0.5)
		h:System("Big"):Play(player, 8, "scene")
		h:System("Big"):SetSize(player, h:System("Mount"):Lead(player), 3)
		h:System("Mount"):Put(player, X, 4, Z, "scene", 0)
		local row = h:System("Clouds")._row("toon_1")
		row.x, row.z, row.at = X, Z - Config.HEAD - 30, h:System("Clouds")._now()
		c:Advance(1)
	end)
	local Clouds, Mount = c.kernel:Get("Clouds"), c.kernel:Get("Mount")
	local server = h:System("Clouds")
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("toon"), 100)
	local function look(from, to, wide)
		s:Camera(
			CFrame.lookAt(
				Vector3.new(X + from[1], from[2], Z + from[3]),
				Vector3.new(X + to[1], to[2], Z + to[3])
			),
			wide or 60
		)
	end
	local function shot(name)
		s:Shot(name)
	end
	s:Step(1.5)
	look({ 150, 90, -170 }, { 0, 75, -20 })
	shot("it sleeps over her")
	assert(Mount:Size() == 3, "she is no hill")
	h:Call(player, "Clouds.Take", { id = "toon_1" })
	s:Step(1.6)
	look({ 60, 60, -200 }, { 0, 55, 0 })
	shot("between her paws")
	look({ 150, 40, -90 }, { 0, 55, -20 })
	shot("from the side")
	local row = server._row("toon_1")
	for _, share in { 0.35, 0.7, 1 } do
		row.coat, row.full, row.since = "golden", share, false
		h.kernel.State:FlushAll()
		c:Advance(0.1)
		s:Step(0.6)
		look({ 60, 60, -200 }, { 0, 55, 0 })
		shot(string.format("gold, %d of 100", share * 100))
	end
	h:Call(player, "Clouds.Wring")
	s:Step(0.35)
	shot("wrung out")
	s:Step(0.6)
	look({ 190, 90, -260 }, { 0, 60, 0 })
	shot("and it rains gold")
	s:Step(1.5)
	h:Call(player, "Clouds.Drop")
	s:Step(1)
	h:Call(player, "Clouds.Bat", { id = "toon_1", x = 0.6, z = -0.8 })
	for n = 1, 3 do
		s:Step(0.5)
		local at = Clouds:Where("toon_1")
		s:Camera(CFrame.lookAt(Vector3.new(X + 190, 120, Z - 60), at:Lerp(Vector3.new(X, 70, Z), 0.4)), 66)
		shot("it rolls " .. n)
	end
	-- One of each land beside each other, asleep.
	for index, land in { "toon", "plush", "jelly" } do
		local one = server._row(land .. "_2")
		one.x, one.z, one.at = X - 90 + index * 70 - 50, Z - 420, server._now()
		h.kernel.State:FlushAll()
	end
	assert(Sky)
	s:Step(1)
	look({ -10, 125, -250 }, { -10, 128, -420 }, 62)
	shot("ink, cotton, jelly")
end
