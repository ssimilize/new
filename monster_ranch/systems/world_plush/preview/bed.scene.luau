-- What a stranger called flat: the sleeping rabbit's pile, the headboard behind her, the night light.
-- python tools/shot.py world_plush/bed --size 1136x640 --strip 2
return function(s)
	local Kit = s.Core.World.Kit
	local list = { "plush/sleeper", "plush/sleeper_nap", "plush/headboard", "plush/lamp" }
	Kit:Put(list[1], CFrame.new(0, 300, 0))
	Kit:Put(list[2], CFrame.new(0, 300, 0))
	for i = -1, 1 do
		Kit:Put(list[3], CFrame.new(i * 236, 256, -110))
	end
	Kit:Put(list[4], CFrame.new(-86, 330, 70) * CFrame.Angles(0, 0.3, 0), { scale = 0.65 })
	Kit:Put(list[4], CFrame.new(86, 330, 70) * CFrame.Angles(0, math.pi - 0.3, 0), { scale = 0.65 })
	s:Avatar(CFrame.new(0, 250, 150))
	Kit:Ready(list, 60)
	s:Camera(CFrame.lookAt(Vector3.new(60, 330, 330), Vector3.new(0, 320, 0)), 60)
	s:Step(0.2)
	s:Shot("as one meets her")
	s:Camera(CFrame.lookAt(Vector3.new(-60, 335, 130), Vector3.new(-86, 332, 70)), 50)
	s:Step(0.2)
	s:Shot("the night light")
end
