-- The lagoon: Medusa's face with a horse on it, a bounce in time seen from the side, the bubble, the cow, the bridge.
-- python tools/shot.py jelly/lagoon --size 568x320 --scale 1 --strip 4
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Place = require(replicated.Systems.Jelly.Place)
	local c, h, player = s:Play({
		systems = { "bag", "big", "land", "friends", "mount", "jelly" },
		clients = { "big", "land", "friends", "mount", "hud", "jelly" },
	}, function(c, h, player)
		c:Advance(0.5)
		h:System("Mount")
			:Put(player, Place.X + 40, Place.face(Place.X + 40, Place.Z + 50) + 1, Place.Z + 50, "scene")
		c:Advance(1)
	end)
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("jelly"), 100)
	local Jelly, Mount = c.kernel:Get("Jelly"), c.kernel:Get("Mount")
	local function look(from, to, wide)
		s:Camera(
			CFrame.lookAt(
				Vector3.new(Place.X + from[1], from[2], Place.Z + from[3]),
				Vector3.new(Place.X + to[1], to[2], Place.Z + to[3])
			),
			wide or 60
		)
	end
	s:Step(2)
	look({ 0, 260, 360 }, { 0, 20, 0 })
	s:Shot("the face")
	look({ 120, 60, 130 }, { 30, 45, 40 })
	-- In time, five times: she climbs.
	local Stage = s.Core.Stage
	for n = 1, 420 do
		local flight = Jelly:Flight()
		if flight and flight.till - Stage.LandBeat() < 0.12 then
			Jelly._bouncer:Tap()
		end
		s:Step(1 / 30)
		if n % 35 == 0 then
			local at = Mount:Place().Position
			look({ 150, 60, 170 }, { 30, math.max(45, at.Y * 0.6), 40 }, 64)
			s:Shot(string.format("bounce %d, %.0f high", Jelly:Count(), at.Y))
		end
	end
	look({ 0, 55, 420 }, { 0, 14, 330 })
	s:Shot("the bridge")
	look({ 60, 60, -330 }, { 60, 20, -470 })
	s:Shot("the steps")
	look({ 40, 150, -20 }, { 190, 150, -190 })
	s:Shot("the cow")
	-- The jar of the frog: the door, and the keys with a kitten on them (the camera is inside the glass).
	h:System("Big"):SetSize(player, h:System("Mount"):Lead(player), 0)
	h:System("Mount"):Put(player, Place.FROG.x + 57, 18, Place.FROG.z - 5, "scene")
	s:Step(1.5)
	look({ -240, 34, -360 }, { -285, 20, -345 }, 50)
	s:Shot("the mouse door")
	local frame = Jelly._frog:_frame()
	local over = frame * Vector3.new(0, 9, 30)
	h:System("Mount"):Put(player, over.X, over.Y, over.Z, "scene")
	s:Step(1.6)
	s:Camera(CFrame.lookAt(frame * Vector3.new(14, 32, 40), frame * Vector3.new(0, 22, 17)), 60)
	s:Shot("a kitten on the keys")
	-- The sock in the jar of the hippo: the toe of the day, and a kitten in the middle of her bounce under it.
	local Toe = require(replicated.Systems.Jelly.Toe)
	h:System("Mount"):Put(player, Place.HIPPO.x, 18, Place.HIPPO.z + 57, "scene")
	s:Step(0.5)
	local sock = Jelly._sock
	local jar = sock.jar:Frame()
	local inside = Vector3.new(math.sin(math.rad(50)), 0, math.cos(math.rad(50)))
	local way = jar * (inside * 57 + Vector3.new(0, 2, 0))
	h:System("Mount"):Put(player, way.X, way.Y, way.Z, "scene")
	s:Step(0.6)
	local under = jar * Vector3.new(30, 9, 0)
	h:System("Mount"):Put(player, under.X, under.Y, under.Z, "scene")
	local shown = false
	for _ = 1, 900 do
		local flight = Jelly:Flight()
		if flight and flight.till - Stage.LandBeat() < 0.12 and Toe.out(sock.n, flight.till + 1) > 0.9 then
			Jelly._bouncer:Tap()
		end
		s:Step(1 / 30)
		s:Camera(CFrame.lookAt(jar * Vector3.new(40, 14, 30), jar * Vector3.new(25, 13, 0)), 62)
		if sock.run.count == 2 and not shown then
			shown = true
			s:Shot(string.format("toe %d, tickled twice", sock.n))
		elseif sock.laughs > 0 then
			s:Shot("the toe laughs")
			break
		end
	end
	-- The Long Breath: the floor, and the lagoon in her bubble.
	local Tide = require(replicated.Systems.Land.Tide)
	local Clock = require(replicated.Systems.Jelly.Clock)
	local real = Clock.breath
	Clock.breath = function()
		return 1
	end
	Tide.Register("lagoon", Clock.breath)
	s:Step(2)
	look({ -40, 30, -330 }, { 20, -4, -150 }, 66)
	s:Shot("the floor in the Long Breath")
	look({ 30, 2, -262 }, { 72, -4, -230 }, 60)
	s:Shot("a cup from near")
	Clock.breath = real
	Tide.Register("lagoon", real)
end
