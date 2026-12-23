-- The kittens' own evolution: the cloud swallows her, a storm rages in it, it bursts.
return function(s)
	local C = s.Core.Critters
	for i, form in { 1, 3 } do
		local kg = if form == 1 then 60 else 2600
		local pet =
			C.New({ line = "staticat", form = form, kg = kg, own = true, still = true, detail = "full" })
		local h = pet.height
		pet:Place(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi + 0.4, 0))
		s:Camera(CFrame.lookAt(Vector3.new(0, h * 1.1, h * 5.4), Vector3.new(0, h * 0.95, 0)), 34)
		s:Step(2)
		C.World.sparks:Ready("staticat")
		s:Step(2)
		pet:Evolve(form + 1, { seconds = 6, kg = kg * 1.6 })
		local t = 0
		for _, at in { 0.9, 2.05, 3.9, 4.5, 4.75, 5.6 } do
			s:Step(at - t)
			t = at
			s:Shot(`{form} at {at}`)
		end
		s:Step(3)
		pet:Destroy()
	end
end
