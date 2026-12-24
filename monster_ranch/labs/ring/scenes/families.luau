-- Other families in the same ring: does the camera hold for a wide one, a flying one, a long one? 3 x (8 pairs + 6 clashes of 3).
return function(s)
	s:Play({ systems = {}, clients = { "ring_lab" } })
	local Ring = s.kernel:Get("RingLab")
	for _, two in { { "yetikit", "tempestray" }, { "inklet", "mossbun" }, { "budling", "cindlet" } } do
		Ring.Open({ mine = two[1], wild = two[2] })
		repeat
			s:Step(0.2)
		until Ring.Ready()
		for _, pair in { { 1, 4 }, { 4, 1 }, { 3, 4 }, { 4, 3 }, { 2, 3 }, { 2, 1 }, { 2, 2 }, { 1, 3 } } do
			Ring.Pair(pair[1], pair[2])
			s:Step(0.7)
			s:Shot(string.format("%s %d  %s %d", two[1], pair[1], two[2], pair[2]))
		end
		for _, pair in { { 4, 3 }, { 4, 2 }, { 3, 2 }, { 2, 1 }, { 1, 3 }, { 1, 4 } } do
			Ring.Clash(pair[1], pair[2], true)
			s:Step(0.2)
			for i, wait in { 0.22, 0.24, 0.32 } do
				s:Step(wait)
				s:Shot(string.format("%d %d  %d", pair[1], pair[2], i))
			end
			s:Step(1.2)
		end
	end
end
