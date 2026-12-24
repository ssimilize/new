-- The beat: one bounce after the other in time, seen from the side; what lands, how high it goes, who watches.
-- python tools/shot.py jelly/bounce --size 568x320 --scale 1 --strip 6
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Place = require(replicated.Systems.Jelly.Place)
	local c = s:Play({
		systems = { "bag", "big", "land", "friends", "mount", "jelly" },
		clients = { "big", "land", "friends", "mount", "hud", "jelly" },
	}, function(c, h, player)
		c:Advance(0.3)
		h:System("Mount")
			:Put(player, Place.X + 10, Place.face(Place.X + 10, Place.Z + 18) + 14, Place.Z + 18, "scene")
		c:Advance(0.3)
	end)
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("jelly"), 60)
	local Jelly, Mount, Stage = c.kernel:Get("Jelly"), c.kernel:Get("Mount"), s.Core.Stage
	local shots = 0
	for n = 1, 300 do
		local flight = Jelly:Flight()
		if flight and flight.till - Stage.LandBeat() < 0.12 then
			Jelly._bouncer:Tap()
		end
		s:Step(1 / 30)
		if n % 14 == 0 and Jelly:Count() >= 1 then
			shots += 1
			local at = Mount:Place().Position
			s:Camera(
				CFrame.lookAt(
					Vector3.new(Place.X - 120, 66, Place.Z - 200),
					Vector3.new(Place.X, math.max(56, at.Y * 0.55 + 20), Place.Z - 10)
				),
				56
			)
			s:Shot(string.format("%d in time, %.0f high", Jelly:Count(), at.Y))
			if shots == 12 then
				break
			end
		end
	end
end
