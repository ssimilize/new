-- Medusa looks: from the ring road as a kitten, from the saddle, somebody on her nose, the bubble and the laugh after it.
-- python tools/shot.py jelly/face --size 568x320 --scale 1 --strip 4
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Place = require(replicated.Systems.Jelly.Place)
	local Face = require(replicated.Systems.Jelly.Face)
	local Clock = require(replicated.Systems.Jelly.Clock)
	local c, h, player = s:Play({
		systems = { "bag", "big", "land", "friends", "mount", "jelly" },
		clients = { "big", "land", "friends", "mount", "hud", "jelly" },
	}, function(c, h, player)
		c:Advance(0.3)
		h:System("Mount"):Put(player, Place.X + 16, 11, Place.Z - 332, "scene")
		c:Advance(0.5)
	end)
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("jelly"), 60)
	local Mount, Stage = c.kernel:Get("Mount"), s.Core.Stage
	local function look(from, to, wide)
		s:Camera(
			CFrame.lookAt(
				Vector3.new(Place.X + from[1], from[2], Place.Z + from[3]),
				Vector3.new(Place.X + to[1], to[2], Place.Z + to[3])
			),
			wide or 60
		)
	end
	-- To this beat of the bubble's sixteen.
	local function till(beat)
		for _ = 1, 400 do
			if (Stage.LandBeat() - beat) % Clock.GUM < 0.25 then
				break
			end
			s:Step(0.05)
		end
	end
	s:Step(1)
	till(9)
	look({ 30, 17, -362 }, { 0, 42, -40 }, 46)
	s:Shot("from the road, as a kitten")
	till(0.6)
	look({ 30, 17, -362 }, { 0, 42, -40 }, 46)
	s:Shot("the bubble has burst")
	look({ 10, 62, -240 }, { 0, 44, -50 }, 52)
	s:Shot("from the saddle at the shore")
	till(14.6)
	h:System("Mount"):Put(player, Place.X, Face.NOSE.Y + 24, Place.Z + Face.NOSE.Z, "scene")
	s:Step(0.35)
	look({ 60, 92, -190 }, { 0, 52, -50 }, 52)
	s:Shot("she sees who comes")
	for _ = 1, 40 do
		s:Step(1 / 30)
		if c.kernel:Get("Jelly")._show.face.squint > 0 then
			break
		end
	end
	s:Step(0.2)
	look({ 60, 92, -190 }, { 0, 52, -50 }, 52)
	s:Shot("on her nose")
	s:Step(0.75)
	look({ 20, 84, -210 }, { 0, 46, -50 }, 52)
	s:Shot("and she laughs")
	h:System("Mount")
		:Put(player, Place.X + 60, Place.face(Place.X + 60, Place.Z + 40) + 1, Place.Z + 40, "scene")
	s:Step(0.6)
	local feet = Mount:Place().Position
	s:Camera(CFrame.lookAt(feet + Vector3.new(14, 12, 26), feet + Vector3.new(-16, 10, -40)), 62)
	s:Shot("a rider on her forehead")
	look({ -40, 330, -250 }, { 0, 10, -20 }, 50)
	s:Shot("from the sky")
end
