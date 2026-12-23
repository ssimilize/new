-- Every form from the side, on the ground: standing, sitting, lying, asleep, and with her mouth in the bowl.
return function(s)
	local C = s.Core.Critters
	for form = 1, 4 do
		local pet =
			C.New({ line = "staticat", form = form, size = 6, own = true, still = true, detail = "full" })
		pet:Place(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi / 2 + 0.35, 0))
		s:Camera(CFrame.lookAt(Vector3.new(0, 2.4, 24), Vector3.new(0, 2.6, 0)), 24)
		s:Step(2)
		C.World.sparks:Ready("staticat")
		s:Step(1)
		s:Shot(form .. " stands")
		for _, act in { "sit", "lie", "sleep" } do
			local handle = pet:Do(act)
			s:Step(3)
			s:Shot(form .. " " .. act)
			handle:Stop()
			s:Step(2)
		end
		local handle = pet:Own("eat")
		s:Step(0.84 / (pet.pace * pet.mood.quick)) -- the second bite
		s:Shot(form .. " eats")
		handle:Stop()
		s:Step(1.2)
		pet:Destroy()
		s:Step(1)
	end
end
