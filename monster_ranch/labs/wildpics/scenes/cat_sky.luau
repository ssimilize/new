return function(s)
	W.open(s)
	W.bare()
	s:PaintedSky()
	W.meadow("toon/wp_ground", 900, 40, function(x, z) return W.soft(x, z, 170, 5) * 3 end, { z = -300, wave = 70 })
	W.pet("gravitoad", 4, 22, CFrame.new(-16, 0, -10) * CFrame.Angles(0, rad(150), 0))
	W.pet("staticat", 2, 9, CFrame.new(10, 0, 6) * CFrame.Angles(0, rad(200), 0))
	W.put("toon/cottage", 34, 0, -20, -20, 0.8)
	W.put("toon/lolly", -46, 0, -40, 0, 1.4)
	W.ready()
	local ids = {}
	for _, r in s.Content.Worlds.List do table.insert(ids, r.id) end
	for _, r in (s.Content.Dreams.List or {}) do table.insert(ids, r.id) end
	for _, id in ids do
		s.Core.Stage.World(id, 0)
		s:Step(1.2)
		W.cam(V(0, 5, 40), V(0, 13, -20), 50)
		s:Shot(id)
		print(id)
	end
end
