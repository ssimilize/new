-- Eating and growing, then the evolution of a teen into an adult and of an adult into a mega.
return function(s)
	local C = s.Core.Critters
	local pet = C.New({ line = "staticat", kg = 100, still = true, own = true })
	pet:Place(CFrame.Angles(0, math.pi + 0.7, 0))
	s:Camera(CFrame.lookAt(Vector3.new(0, 5, 26), Vector3.new(0, 3.6, 0)), 24)
	s:Step(0.4)
	pet:Do("eat", { from = pet.place * Vector3.new(0, 1, -4) })
	for i = 1, 8 do
		if i % 2 == 1 then
			pet:Gulp(1.4)
			pet:Grow(100 + 45 * i, 0.5)
		end
		s:Step(0.16)
		s:Shot("gulp " .. i)
	end
	pet:Stop()
	s:Step(0.8)
	pet:Evolve(3, { seconds = 5, kg = 1000, show = true })
	for i = 1, 16 do
		s:Step(if i <= 10 then 0.36 else 0.16)
		s:Shot("evolve " .. i)
	end
end
