-- The lagoon: Medusa's face with a horse on it, a bounce in time seen from the side, the bubble, the cow, the bridge.
-- python tools/shot.py jelly/lagoon --size 568x320 --scale 1 --strip 4
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Place = require(replicated.Systems.Jelly.Place)
	local c = s:Play({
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
