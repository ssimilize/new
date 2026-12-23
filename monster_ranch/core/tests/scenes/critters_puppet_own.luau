-- The moves only this line has, each at its loudest moment.
return function(s)
	local C = s.Core.Critters
	for form = 1, 4 do
		local pet =
			C.New({ line = "staticat", form = form, size = 6, own = true, still = true, detail = "full" })
		pet:Place(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi + 0.5, 0))
		s:Camera(CFrame.lookAt(Vector3.new(0, 7, 27), Vector3.new(0, 4.6, 0)), 34)
		s:Step(2)
		C.World.sparks:Ready("staticat")
		s:Step(1)
		for _, name in pet:Tricks() do
			for _, share in { 0.3, 0.6 } do
				local handle = pet:Own(name)
				local seconds = pet.puppet:Own(name) / (pet.pace * pet.mood.quick)
				s:Step(seconds * share)
				s:Shot(`{form} {name} {share}`)
				handle:Stop()
				s:Step(1.2)
			end
		end
		pet:Destroy()
		s:Step(1.5)
	end
end
