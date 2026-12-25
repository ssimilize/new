-- Medusa's arms and the lights in her, by day and at 22. Short enough for one slot: no painted sky, no long waits.
-- python tools/shot.py jelly/arms --size 568x320 --scale 1 --strip 3
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Place = require(replicated.Systems.Jelly.Place)
	local c = s:Play({
		systems = { "bag", "big", "land", "friends", "mount", "jelly" },
		clients = { "big", "land", "friends", "mount", "hud", "jelly" },
	}, function(c, h, player)
		c:Advance(0.3)
		h:System("Mount"):Put(player, Place.X + 16, 11, Place.Z - 332, "scene")
		c:Advance(0.3)
	end)
	local Kit, Land = s.Core.World.Kit, c.kernel:Get("Land")
	Kit:Ready(Kit:Names("jelly"), 60)
	local function shot(name, from, to, wide)
		s:Camera(
			CFrame.lookAt(
				Vector3.new(Place.X + from[1], from[2], Place.Z + from[3]),
				Vector3.new(Place.X + to[1], to[2], Place.Z + to[3])
			),
			wide
		)
		s:Shot(name)
	end
	Land:Ask(13)
	s:Step(0.4)
	shot("day: from the sky", { -60, 330, -330 }, { 0, 0, 0 }, 48)
	shot("day: her arms", { -150, 60, -230 }, { -96, 5, -70 }, 55)
	Land:Ask(22)
	s:Step(2)
	-- In the game the client of world_jelly says to the Kit how dark it is; it is not in this scene.
	Kit:Lit(Land:Dark(), true)
	s:Step(0.1)
	shot("22: from the sky", { -60, 330, -330 }, { 0, 0, 0 }, 48)
	shot("22: among the lamps", { -120, 60, -250 }, { 10, 34, 0 }, 62)
	shot("22: her arms", { -150, 60, -230 }, { -96, 5, -70 }, 55)
end
