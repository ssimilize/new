return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	s.Core.Stage.World("shrine", 0)
	W.part(V(900, 1, 900), CFrame.new(0, -0.5, 0), W.hex(0x5FC843))
	for _, id in
		{ "pebblet", "yetikit", "lodebug", "bubblin", "cindlet", "orbiton", "mudpuff", "nullkit", "drizzlet" }
	do
		local p = W.pet(id, 4, 34, CFrame.new(-6, 0, -24) * CFrame.Angles(0, rad(205), 0))
		p:Mood("scared")
		p:LookAt(V(4, 3, 30))
		s:Step(1.2)
		W.cam(V(2, 2.6, 36), V(-1, 14.5, -10), 52)
		s:Shot(id)
		p:Destroy()
	end
end
