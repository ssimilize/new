-- A bath: the cat of the first evening goes into jelly and comes out of it, from the feet up in one second.
return function(s)
	local C = s.Core.Critters
	require(s.c.core.Cover).Share = function() -- nobody plays here: a body may take its seconds in one go
		return 2
	end
	local pet = C.New({ line = "staticat", form = 3, stuff = "ink", size = 5, still = true, detail = "full" })
	pet:Place(CFrame.new() * CFrame.Angles(0, math.pi + 0.45, 0))
	s:Camera(CFrame.lookAt(Vector3.new(1, 4.4, 15), Vector3.new(0, 2.9, 0)), 34)
	s:Step(3)
	pet:Bathe("jelly", 1)
	for _ = 1, 60 do
		s:Step(0.5)
		if pet.bath.whole and pet.bath.new and pet.bath.old then
			break
		end
	end
	for i, at in { 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.8 } do
		s:Step(at)
		s:Shot("bath " .. i)
	end
end
