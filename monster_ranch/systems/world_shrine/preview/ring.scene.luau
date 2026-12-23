-- The fox as she waits for somebody who comes flying: a ring of fur, her face in it, nine tails behind. Only her, in the
-- light and at the place of a real flight. python tools/shot.py world_shrine/ring --strip 3 --size 1136x640
return function(s)
	s:Play({ systems = {}, clients = { "world_shrine" } }, function() end)
	local Sky = s.Content.Sky
	local Kit = s.Core.World.Kit
	local Ribbon = require(s.game:GetService("ReplicatedStorage").Systems.WorldShrine.Ribbon)
	s.Core.Stage.World("shrine", 0)
	Kit:Ready(Kit:Names("shrine"), 60)
	s:Step(1)
	s:PaintedSky()
	local plot = Sky.plot(1)
	local way = Sky.way({
		from = (plot * CFrame.new(20, 6, -34)).Position,
		to = (plot * CFrame.new(38, 1, 2)).Position,
		top = 4.4,
	})
	local at = way:Up(way:Crossing(2) + 2)
	local flat = Vector3.new(at.LookVector.X, 0, at.LookVector.Z).Unit
	local aim = flat * math.cos(math.rad(52)) + Vector3.yAxis * math.sin(math.rad(52))
	local lens = CFrame.lookAt(at.Position, at.Position + aim)
	local SIZE = 1.4
	local things = {}
	for index, piece in Ribbon.PIECES do
		things[index] = Kit:Put(piece.name, lens, { scale = piece.scale * SIZE, shadow = false })
	end
	local lids = Kit:Put("shrine/fox_lids", lens, { scale = 1.15 * SIZE, shadow = false })
	for _, shot in { { 128, 0, 0, -1 }, { 100, 0, 1, -0.55 }, { 76, 0.6, 1, -0.3 } } do
		local far, aside, smile, time = shot[1], shot[2], shot[3], shot[4]
		local eye = lens * CFrame.new(0, -3, 22)
		local frame = lens * CFrame.new(0, -8, -far)
		local line =
			Ribbon.ring(frame, { radius = 50, long = Ribbon.LONG * SIZE, time = time, aside = aside })
		local places = Ribbon.lay(line, time, {
			scale = SIZE,
			flat = true,
			head = function(own)
				local look = (eye.Position - own.Position).Unit
				local x = frame.UpVector:Cross(look).Unit
				return CFrame.fromMatrix(own.Position, x, look:Cross(x), look)
			end,
		})
		for index, thing in things do
			thing:PivotTo(places[index])
			if Ribbon.PIECES[index].kind == "head" then
				lids:PivotTo(places[index] * CFrame.new(0, 0, -8 * (1 - smile)))
			end
		end
		s:Camera(eye, 80)
		s:Step(0.1)
		local flyer = s:Avatar(lens * CFrame.Angles(math.rad(-60), 0, 0) * CFrame.new(0, -2.5, 0))
		s:Shot(string.format("%d studs ahead", far))
		flyer:Destroy()
	end
end
