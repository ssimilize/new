-- Where they look: at the player, at food, at somebody in the sky, at each other. One of every form, not to scale.
return function(s)
	local C = s.Core.Critters
	s:Avatar(CFrame.new(0, 0, 9) * CFrame.Angles(0, 0, 0))
	s:Camera(CFrame.lookAt(Vector3.new(0, 5, 24), Vector3.new(0, 4, 0)), 42)
	local pets = {}
	for form = 1, 4 do
		local pet = C.New({
			line = "staticat",
			form = form,
			size = 3.4 + form * 0.7,
			own = true,
			still = true,
			detail = "full",
		})
		pet:Place(CFrame.new((form - 2.5) * 6.4, 0, 0) * CFrame.Angles(0, math.pi, 0))
		pets[form] = pet
	end
	s:Step(2)
	local function all(where)
		for _, pet in pets do
			pet:LookAt(where)
		end
	end
	all(Vector3.new(0, 5, 14))
	s:Step(1.2)
	s:Shot("the player")
	local berry = Vector3.new(-1, 0.4, 5)
	all(berry)
	s:Step(1.2)
	s:Shot("food on the ground")
	local fly = Vector3.new(14, 26, 14)
	all(nil)
	C.Watch("flyer", function()
		return fly
	end)
	s:Step(1.6)
	s:Shot("somebody flies, right")
	fly = Vector3.new(-14, 30, 8)
	s:Step(1.2)
	s:Shot("and left")
	C.Watch("flyer", nil)
end
