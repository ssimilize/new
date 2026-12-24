-- Those who answer: the ring of bears, the spoon and the pudding, the octopus with his balls, the old one in his shell.
-- python tools/shot.py jelly/glad --size 568x320 --scale 1 --strip 4
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Place = require(replicated.Systems.Jelly.Place)
	local c, h, player = s:Play({
		systems = { "bag", "big", "land", "friends", "mount", "jelly" },
		clients = { "big", "land", "friends", "mount", "hud", "jelly" },
	}, function(c, h, player)
		c:Advance(0.3)
		h:System("Mount"):Put(player, Place.X - 392, 20, Place.Z + 540, "scene")
		c:Advance(0.3)
	end)
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("jelly"), 60)
	local Land, Jelly, Mount, Stage =
		c.kernel:Get("Land"), c.kernel:Get("Jelly"), c.kernel:Get("Mount"), s.Core.Stage
	Land:Ask(13)
	local glad = Jelly._glad
	local rows = glad:_rows()
	local function look(at, from, wide)
		s:Camera(CFrame.lookAt(at + from, at), wide)
	end
	local ring = Vector3.new(rows.x, Land:Height(rows.x, rows.z) + 26, rows.z)
	for n = 1, 240 do
		local flight = Jelly:Flight()
		if flight and flight.till - Stage.LandBeat() < 0.12 then
			Jelly._bouncer:Tap()
		end
		s:Step(1 / 30)
		if n % 60 == 0 then
			look(ring, Vector3.new(-70, 34, -78), 58)
			s:Shot("from paw to paw " .. n // 60)
		end
	end
	local spoon = rows.spoon
	h:System("Mount")
		:Put(player, spoon.x + 40, Land:Height(spoon.x + 40, spoon.z - 30), spoon.z - 30, "scene")
	s:Step(0.5)
	local him = Vector3.new(rows.pudding.x + 15, 50, rows.pudding.z - 20)
	look(him, Vector3.new(120, 40, -190), 60)
	s:Shot("he trembles")
	glad.pushed = { t = 0, yaw = 0.6 }
	s:Step(3)
	s:Shot("the spoon lies, he is glad")
	glad:Bounced({ recipe = "jelly/octo", tapped = true, x = rows.octo.x, y = 30, z = rows.octo.z })
	glad:Bounced({ recipe = "jelly/octo", tapped = true, x = rows.octo.x, y = 30, z = rows.octo.z })
	h:System("Mount"):Put(player, rows.octo.x + 60, 1, rows.octo.z - 60, "scene")
	s:Step(0.6)
	look(Vector3.new(rows.octo.x, 28, rows.octo.z), Vector3.new(26, 14, -78), 62)
	s:Shot("he juggles")
	local bed = Jelly._sleepers:_shells()[2]
	local Clock = require(replicated.Systems.Jelly.Clock)
	local breath = Clock.breath
	Clock.breath = function()
		return 1
	end
	h:System("Mount"):Put(player, bed.x + 40, Land:Height(bed.x + 40, bed.z - 40), bed.z - 40, "scene")
	s:Step(2)
	look(Vector3.new(bed.x, Land:Height(bed.x, bed.z) + 8, bed.z), Vector3.new(34, 20, -40), 58)
	s:Shot("asleep in his shell")
	Clock.breath = breath
end
