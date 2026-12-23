-- A strip of one kitten's day: walks, leaps to the plank, lands, eats, is dressed, evolves.
return function(s)
	local C = s.Core.Critters
	s:Avatar(CFrame.new(-7, 0, 3) * CFrame.Angles(0, math.pi - 0.5, 0))
	s:Camera(CFrame.lookAt(Vector3.new(0, 6, 30), Vector3.new(0, 3, 0)), 34)
	local pet = C.New({
		line = "staticat",
		kg = 160,
		own = true,
		still = true,
		detail = "full",
		outfit = { scarf = true, hat = "crown" },
	})
	pet:Place(CFrame.new(-6, 0, -2) * CFrame.Angles(0, -math.pi / 2, 0))
	s:Step(2)
	pet:WalkTo(Vector3.new(2, 0, 0))
	s:Step(1)
	s:Shot("walks")
	s:Step(3)
	pet:Do("jump", { seconds = 1.2, crouch = 0.3, to = Vector3.new(5, 1, 2), height = 5 })
	s:Step(0.22)
	s:Shot("crouches")
	s:Step(0.45)
	s:Shot("flies")
	s:Step(0.58)
	s:Shot("lands")
	s:Step(1.4)
	pet:Do("eat", { from = Vector3.new(0, 4, 6) })
	s:Step(0.5)
	pet:Gulp()
	s:Step(0.3)
	s:Shot("eats")
	pet:Stop()
	pet:Do("cheer")
	s:Step(0.7)
	s:Shot("cheers")
	s:Step(1.4)
	pet:Evolve(3, { seconds = 2.4 })
	s:Step(1.1)
	s:Shot("evolves")
	s:Step(3)
	s:Shot("grown up")
end
