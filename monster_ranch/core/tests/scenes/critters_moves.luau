-- Walk, eat, jump and land from the side: one line of each kind of body, four at a time.
return function(s)
	local C = s.Core.Critters
	s:Camera(CFrame.lookAt(Vector3.new(0, 6, 40), Vector3.new(0, 3.7, 0)), 17)

	local function film(cast, name)
		local pets = {}
		local function home(i)
			return CFrame.new((i - (#cast + 1) / 2) * 6.6, 0, 0) * CFrame.Angles(0, math.pi * 0.68, 0)
		end
		local function shots(label, count, gap)
			for i = 1, count do
				s:Step(gap)
				s:Shot(name .. " " .. label .. " " .. i)
			end
		end
		for i, who in cast do
			pets[i] = C.New({ line = who[1], form = who[2], size = 4, still = true, own = true })
			pets[i]:Place(home(i))
		end
		s:Step(0.5)
		for _, pet in pets do
			pet:WalkTo(pet.place * Vector3.new(0, 0, -40), { speed = pet.height * 0.7 })
		end
		shots("walk", 4, 0.12)
		for _, pet in pets do
			pet:Stop()
			pet:Do("eat", { from = pet.place * Vector3.new(0, 1, -4) })
			pet:Gulp()
		end
		shots("eat", 4, 0.2)
		for i, pet in pets do
			pet:Stop()
			pet:Place(home(i))
			pet:Do("jump", { seconds = 1.5, crouch = 0.5, to = home(i).Position, height = 3.4 })
		end
		shots("jump", 10, 0.145)
		shots("land", 6, 0.07)
		for _, pet in pets do
			pet:Destroy()
		end
		s:Step(1.5)
	end
	film({ { "staticat", 2 }, { "budling", 2 }, { "pebblet", 2 }, { "bubblin", 1 } }, "a")
	film({ { "inklet", 1 }, { "tempestray", 1 }, { "scarabit", 1 }, { "aurowl", 2 } }, "b")
end
