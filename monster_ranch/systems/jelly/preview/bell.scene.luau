-- Under the Bell: the fall in, the hall from its floor, the chain of pearls in time, the first bubble, a cracked pearl.
-- python tools/shot.py jelly/bell --size 568x320 --scale 1 --strip 4
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Place = require(replicated.Systems.Jelly.Place)
	local Bell = require(replicated.Systems.Jelly.Bell)
	local Clock = require(replicated.Systems.Jelly.Clock)
	local c, h, player = s:Play({
		systems = { "bag", "big", "land", "friends", "mount", "jelly" },
		clients = { "big", "land", "friends", "mount", "hud", "jelly" },
	}, function(c, h, player)
		c:Advance(0.5)
		h:System("Mount"):Put(player, Place.MOUTH.x, 80, Place.Z - 140, "scene")
		c:Advance(1)
	end)
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("jelly"), 100)
	local Jelly, Mount = c.kernel:Get("Jelly"), c.kernel:Get("Mount")
	local Stage = s.Core.Stage
	local hall = Jelly._hall
	local function look(from, to, wide)
		local base = Vector3.new(Place.X, Bell.Y, Place.Z)
		s:Camera(CFrame.lookAt(base + from, base + to), wide or 64)
	end
	-- From behind her, away from the middle: the way the eye of the game stands.
	local function behind()
		local at = Mount:Place().Position - Vector3.new(Place.X, Bell.Y, Place.Z)
		local out = at * Vector3.new(1, 0, 1)
		out = if out.Magnitude > 1 then out.Unit else Vector3.zAxis
		look(out * 66 + Vector3.new(0, at.Y + 16, 0), Vector3.new(0, at.Y + 8, 0), 68)
	end
	-- Down from 60 over her lips, so that she touches them while they are open (as in the spec).
	local mouth = Place.MOUTH
	for _ = 1, 600 do
		if Stage.LandBeat() % Clock.GUM >= Clock.GUM - 1.4 then
			break
		end
		s:Step(1 / 30)
	end
	h:System("Mount"):Put(player, mouth.x, Place.face(mouth.x, mouth.z) + 60, mouth.z, "scene")
	for n = 1, 120 do
		s:Step(1 / 30)
		if hall:In() then
			break
		elseif n == 14 then
			local at = Vector3.new(mouth.x, 0, mouth.z)
			s:Camera(CFrame.lookAt(at + Vector3.new(50, 90, -110), at + Vector3.new(0, 55, 0)), 64)
			s:Shot("falling into her mouth")
		end
	end
	s:Step(1.5)
	look(Vector3.new(0, 14, 70), Vector3.new(0, 44, 0), 74)
	s:Shot(if hall:In() then "the hall from its floor" else "NOT IN THE HALL")
	look(Vector3.new(40, 10, -20), Vector3.new(0, 8, -74), 60)
	s:Shot("the way out")
	local first = Bell.PEARLS[1]
	h:System("Mount"):Put(player, Place.X + first.x, Bell.Y + first.y + 8, Place.Z + first.z, "scene")
	local seen, asked = 0, false
	for n = 1, 900 do
		local flight = Jelly:Flight()
		if flight and flight.till - Stage.LandBeat() < 0.12 or n == 5 then
			Jelly._bouncer:Tap()
		end
		s:Step(1 / 30)
		if not hall:In() then
			break
		end
		if hall.at > seen and (hall.at == 2 or hall.at % 4 == 0) then
			seen = hall.at
			behind()
			s:Shot(string.format("on the way to pearl %d", seen))
		elseif hall.at > #Bell.PEARLS and not asked then
			asked = true
			behind()
			s:Shot("into the first bubble")
		end
	end
	s:Step(1)
	local at = Mount:Place().Position
	s:Camera(CFrame.lookAt(at + Vector3.new(30, 24, 60), at + Vector3.new(0, 6, 0)), 60)
	s:Shot(if hall:In() then "STILL IN THE HALL" else "out again")
end
