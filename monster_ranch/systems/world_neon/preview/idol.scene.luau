-- The singer on her own: whole, from below, close, as the crowd sees her. python tools/shot.py world_neon/idol --strip 3 --size 1136x640
return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("neon", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local base = CFrame.new(0, 300, 0)
	local head = CFrame.new(0, 48, 0) * CFrame.Angles(0, 0, math.rad(-4))
	for _, row in
		{
			{ "idol_body", CFrame.new() },
			{ "idol_head", head },
			{ "idol_hair", head },
			{ "idol_tail", head * CFrame.new(20, 33, -7) },
			{ "idol_tail", head * CFrame.new(-20, 33, -7) * CFrame.Angles(0, math.pi, 0) },
			{ "idol_arm", CFrame.new(10.5, 45, 0) },
			{ "idol_arm_left", CFrame.new(-10.5, 45, 0) },
			{ "storey_sing", CFrame.new(0, -60, 0) },
		} :: { any }
	do
		Kit:Put("neon/" .. row[1], base * row[2], { shadow = false })
	end
	Kit:Ready(Kit:Names("neon"), 60)
	local V = Vector3.new
	for _, view in
		{
			{ "whole", V(20, 10, 190), V(0, 48, 0), 50 },
			{ "from below", V(70, -60, 150), V(0, 40, 0), 60 },
			{ "close", V(-14, 66, 92), V(0, 72, 0), 50 },
			{ "the hand", V(-30, 40, 66), V(-8, 50, 16), 46 },
			{ "the dress", V(10, 24, 80), V(0, 26, 0), 50 },
			{ "side", V(150, 50, 40), V(0, 50, 0), 50 },
		} :: { any }
	do
		s:Camera(CFrame.lookAt(view[2] + V(0, 300, 0), view[3] + V(0, 300, 0)), view[4])
		s:Step(0.2)
		s:Shot(view[1])
	end
end
