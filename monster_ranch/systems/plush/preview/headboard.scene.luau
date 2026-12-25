-- One quick look at the headboard, three fields side by side and one of them close.
-- python tools/line.py dreams + look ! python tools/shot.py plush/headboard --size 1136x640 --strip 2 --scale 1
return function(s)
	local Kit = s.Core.World.Kit
	for i = -1, 1 do
		Kit:Put("plush/headboard", CFrame.new(i * 236, 256, 0))
	end
	Kit:Ready({ "plush/headboard" }, 30)
	s:Camera(CFrame.lookAt(Vector3.new(90, 330, 420), Vector3.new(0, 335, 0)), 60)
	s:Step(0.2)
	s:Shot("three fields")
	s:Camera(CFrame.lookAt(Vector3.new(-50, 300, 110), Vector3.new(0, 330, 0)), 60)
	s:Step(0.2)
	s:Shot("close")
	s:Camera(CFrame.lookAt(Vector3.new(-120, 290, -330), Vector3.new(0, 340, 0)), 60)
	s:Step(0.2)
	s:Shot("from behind")
	s:Camera(CFrame.lookAt(Vector3.new(60, 330, -130), Vector3.new(0, 345, 0)), 60)
	s:Step(0.2)
	s:Shot("behind, close")
end
