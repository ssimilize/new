-- Everything one wants to look at, in one run (a turn in the queue is dear). sheet.py cuts it into its parts by COUNT.
local MINE, WILD = "staticat", "gravitoad"

return function(s)
	s:Play({ systems = {}, clients = { "ring_lab" } })
	local Ring = s.kernel:Get("RingLab")
	local game = Ring.Open({ mine = MINE, wild = WILD, hill = 96 })
	repeat
		s:Step(0.2)
	until Ring.Ready()

	-- 16: the pairs, standing
	for a = 1, 4 do
		for b = 1, 4 do
			Ring.Pair(a, b)
			s:Step(0.7)
			s:Shot("pair " .. a .. " " .. b)
		end
	end

	-- 24: pops of mine
	for _, pop in { { 1, 3 }, { 4, 1 }, { 2, 4 } } do
		Ring.Pair(pop[1], 2)
		s:Step(0.7)
		game:Try(pop[2])
		for i = 1, 8 do
			s:Step(if i == 1 then 0.03 else 0.05)
			s:Shot(string.format("pop %d-%d  %.2f", pop[1], pop[2], 0.03 + (i - 1) * 0.05))
		end
		s:Step(0.5)
	end

	-- 60: the six clashes and the four ties
	for _, pair in
		{ { 4, 3 }, { 4, 2 }, { 3, 2 }, { 2, 1 }, { 1, 3 }, { 1, 4 }, { 1, 1 }, { 2, 2 }, { 3, 3 }, { 4, 4 } }
	do
		Ring.Clash(pair[1], pair[2], true)
		s:Step(0.14)
		for i, wait in { 0.02, 0.1, 0.14, 0.2, 0.26, 0.24 } do
			s:Step(wait)
			s:Shot(string.format("clash %d %d  %d", pair[1], pair[2], i))
		end
		s:Step(1.2)
	end

	-- 4: kitten against hill, four ideas for one picture
	local V, look = Vector3.new, CFrame.lookAt
	local function idea(name, lens, kitten, turnK, hill, turnH, pose)
		Ring.Pair(1, 4)
		game.me:Set(1, kitten, turnK)
		game.it:Set(4, hill, turnH)
		game.it.pose = pose
		game.arena:Spot(nil, 0, 0)
		game.lens.free = lens
		s:Step(0.8)
		s:Shot(name)
		game.lens.free = nil
	end
	idea("A from the side", look(V(0, 42, 12), V(0, 42, -100)), V(-62, 0, -100), 90, V(22, 0, -100), -90)
	idea(
		"B over its shoulder",
		look(V(44, 104, -150), V(-14, 22, -30)),
		V(-14, 0, -18),
		170,
		V(0, 0, -112),
		0
	)
	Ring.Pair(1, 4)
	s:Step(0.8)
	s:Shot("C the group photo")
	local far = V(10, 0, -84)
	idea("D it bends down", look(V(0, 1, 0), V(0, 2.4, -10)), V(-1.7, 0, -5.6), 46, far, -8, {
		at = far,
		turn = -8,
		pitch = -48,
		mid = 0,
	})

	-- 18: the chosen one with a hill of 96, 72 and 60 studs
	for _, hill in { 96, 72, 60 } do
		Ring.Places.use(hill)
		game.arena:Rows()
		for _, pair in { { 1, 4 }, { 4, 1 }, { 2, 4 }, { 3, 4 }, { 4, 3 }, { 4, 4 } } do
			Ring.Pair(pair[1], pair[2])
			s:Step(0.8)
			s:Shot(string.format("hill %d: %d against %d", hill, pair[1], pair[2]))
		end
	end
end
