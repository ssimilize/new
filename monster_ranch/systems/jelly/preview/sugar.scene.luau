-- A kitten rolls sugar to the ants of the beach; the castle on their hill.
-- python tools/shot.py jelly/sugar --size 568x320 --scale 1 --strip 4
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Rules = require(replicated.Systems.Jelly.Sugar)
	local Place = require(replicated.Systems.Jelly.Place)
	local X, Z = Place.X + Rules.X, Place.Z + Rules.Z
	local c = s:Play({
		systems = { "bag", "big", "land", "friends", "mount", "jelly" },
		clients = { "big", "land", "friends", "mount", "hud", "jelly" },
	}, function(c, h, player)
		c:Advance(0.5)
		h:System("Mount")
			:Put(player, X - 10, h:System("Land"):Height(X - 10, Z + 14) + 1, Z + 13.5, "scene", 0)
		c:Advance(1)
	end)
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("jelly"), 100)
	local sugar, Land = c.kernel:Get("Jelly")._sugar, c.kernel:Get("Land")
	local y = Land:Height(X, Z)
	local function look(from, to, wide)
		s:Camera(CFrame.lookAt(Vector3.new(X, y, Z) + from, Vector3.new(X, y, Z) + to), wide or 55)
	end
	s:Step(1.5)
	look(Vector3.new(-6, 9, 26), Vector3.new(0, 1, 0))
	s:Shot("the crumbs, the road, the hill")
	look(Vector3.new(-3, 2.2, 6), Vector3.new(-1, 0.8, 0), 50)
	s:Shot("the ants")
	local one = sugar.run.crumbs[1]
	one.vz = -9
	s:Step(0.4)
	look(Vector3.new(-14, 5, 20), Vector3.new(-9, 1.5, 6))
	s:Shot("it rolls")
	s:Step(2.6)
	look(Vector3.new(-6, 4, 10), Vector3.new(-6, 1.5, 0))
	s:Shot("four carry it")
	for n = 2, 5 do
		local crumb = sugar.run.crumbs[n]
		crumb.x, crumb.z, crumb.vx, crumb.vz = -12 + n * 5, 0.5, 0, 0
	end
	s:Step(10)
	look(Vector3.new(6, 6, 16), Vector3.new(16, 4, 0), 50)
	s:Shot("the castle")
end
