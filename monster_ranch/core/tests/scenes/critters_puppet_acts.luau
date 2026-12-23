-- What the game asks of her, by the workshop's body: every act once, in its middle.
return function(s)
	local C = s.Core.Critters
	local ACTS = {
		{ "fall", 0.5 },
		{ "fly", 0.5 },
		{ "eat", 0.6 },
		{ "sleep", 2 },
		{ "sit", 1.2 },
		{ "yawn", 1.0 },
		{ "wave", 0.7 },
		{ "wink", 0.25 },
		{ "shy", 0.8 },
		{ "proud", 0.9 },
		{ "sneeze", 0.6 },
		{ "bump", 0.6 },
		{ "shove", 0.42 },
		{ "peek", 1.0 },
		{ "hop", 0.3 },
		{ "trick", 0.5 },
		{ "roll", 0.7 },
		{ "tumble", 1.7 },
	}
	local pets = {}
	for i, act in ACTS do
		local pet =
			C.New({ line = "staticat", form = 1, size = 3, still = true, detail = "full", alive = false })
		local col, row = (i - 1) % 6, (i - 1) // 6
		pet:Place(CFrame.new(col * 4.4, 0, row * 5.2) * CFrame.Angles(0, math.pi + 0.45, 0))
		pets[i] = pet
	end
	s:Camera(CFrame.lookAt(Vector3.new(11, 15, 34), Vector3.new(11, 0.6, 5)), 40)
	s:Step(1.5)
	-- They begin one after the other so that all are in the middle at the same time.
	local longest = 2
	for t = 0, longest - 0.05, 0.05 do
		for i, act in ACTS do
			if math.abs((longest - act[2]) - t) < 0.026 then
				pets[i]:Do(act[1])
			end
		end
		s:Step(0.05)
	end
	s:Shot("acts")
end
