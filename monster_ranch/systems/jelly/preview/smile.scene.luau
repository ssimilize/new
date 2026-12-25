-- Medusa laughs: from the saddle, from beside, from the sky. The short one; jelly/face has all the rest.
-- python tools/shot.py jelly/smile --size 568x320 --scale 1 --strip 3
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
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("jelly"), 60)
	c.kernel:Get("Land"):Ask(13)
	local face = c.kernel:Get("Jelly")._show.face
	s:Step(0.5)
	-- Her mouth is only free between two bubbles: to there.
	for _ = 1, 200 do
		if s.Core.Stage.LandBeat() % 16 < 0.3 then
			break
		end
		s:Step(0.1)
	end
	face:Laugh(9)
	s:Step(0.5)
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
	shot("from the saddle", { 10, 62, -240 }, { 0, 40, -50 }, 50)
	shot("she sees who comes", { 60, 92, -190 }, { 0, 46, -60 }, 52)
	shot("from the sky", { -40, 330, -250 }, { 0, 10, -20 }, 46)
end
