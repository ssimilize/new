-- The singer on her own: from afar, from below, close. python tools/shot.py world_neon/idol --strip 3 --size 1136x640
return function(s)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("neon", 0)
	if s.PaintedSky then
		s:PaintedSky()
	end
	local base = CFrame.new(0, 300, 0)
	for name, at in
		{
			idol_body = CFrame.new(),
			idol_head = CFrame.new(0, 48, 0) * CFrame.Angles(0, 0, math.rad(-4)),
			idol_arm = CFrame.new(11, 45, 0),
			idol_arm_left = CFrame.new(-11, 45, 0),
		}
	do
		Kit:Put("neon/" .. name, base * at, { shadow = false })
	end
	Kit:Put("neon/storey_sing", base * CFrame.new(0, -60, 0), { shadow = false })
	Kit:Ready(
		{ "neon/idol_body", "neon/idol_head", "neon/idol_arm", "neon/idol_arm_left", "neon/storey_sing" },
		60
	)
	local V = Vector3.new
	for _, view in
		{
			{ "whole", V(20, 10, 170), V(0, 48, 0), 50 },
			{ "from below", V(70, -60, 150), V(0, 40, 0), 60 },
			{ "close", V(-24, 60, 78), V(0, 70, 0), 50 },
			{ "side", V(150, 50, 40), V(0, 50, 0), 50 },
			{ "behind", V(-60, 70, -150), V(0, 50, 0), 50 },
		} :: { any }
	do
		s:Camera(CFrame.lookAt(view[2] + V(0, 300, 0), view[3] + V(0, 300, 0)), view[4])
		s:Step(0.2)
		s:Shot(view[1])
	end
end
