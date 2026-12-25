-- The lagoon by night: from the road, from the saddle among the lamps, from the sky, a kitten of light in the candy wood.
-- python tools/shot.py jelly/night --size 568x320 --scale 1 --strip 4
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Place = require(replicated.Systems.Jelly.Place)
	s:PaintedSky()
	local c, h, player = s:Play({
		systems = { "bag", "big", "land", "friends", "mount", "jelly" },
		clients = { "big", "land", "friends", "mount", "hud", "jelly" },
	}, function(c, h, player)
		c:Advance(0.3)
		h:System("Mount"):Put(player, Place.X + 16, 11, Place.Z - 332, "scene")
		c:Advance(0.3)
	end)
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("jelly"), 60)
	local Land, Jelly, Mount = c.kernel:Get("Land"), c.kernel:Get("Jelly"), c.kernel:Get("Mount")
	Land:Ask(22)
	s:Step(9) -- the night comes over the sky slowly
	local function look(from, to, wide)
		s:Camera(
			CFrame.lookAt(
				Vector3.new(Place.X + from[1], from[2], Place.Z + from[3]),
				Vector3.new(Place.X + to[1], to[2], Place.Z + to[3])
			),
			wide
		)
	end
	look({ 40, 18, -372 }, { 0, 40, -40 }, 58)
	s:Shot("from the road")
	look({ -120, 60, -250 }, { 10, 34, 0 }, 62)
	s:Shot("among the lamps")
	look({ -60, 330, -330 }, { 0, 0, 0 }, 56)
	s:Shot("from the sky")
	h:System("Mount")
		:Put(player, Place.X + 470, Land:Height(Place.X + 470, Place.Z + 170), Place.Z + 170, "scene")
	s:Step(1.2)
	local best, at = nil, Mount:Place().Position
	for _, one in Jelly._night.kittens do
		local where = one.thing.instance:GetPivot().Position
		if not best or (where - at).Magnitude < (best - at).Magnitude then
			best = where
		end
	end
	if best then
		s:Camera(CFrame.lookAt(best + Vector3.new(-10, 0, -9), best), 50)
		s:Shot("a kitten of light")
		s:Camera(CFrame.lookAt(best + Vector3.new(-46, 0, -40), best + Vector3.new(0, -4, 0)), 62)
		s:Shot("the wood")
	end
end
