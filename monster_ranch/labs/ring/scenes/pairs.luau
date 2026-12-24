-- Only the sixteen pairs, in the order of sheet.py: mine (row) against its (column).
return function(s)
	s:Play({ systems = {}, clients = { "ring_lab" } })
	local Ring = s.kernel:Get("RingLab")
	Ring.Open({ mine = "staticat", wild = "gravitoad" })
	local waited = 0
	repeat
		s:Step(0.2)
		waited += 0.2
		assert(waited < 60, "the bodies never came")
	until Ring.Ready()
	for mine = 1, 4 do
		for its = 1, 4 do
			Ring.Pair(mine, its)
			s:Step(1)
			s:Shot(string.format("%d against %d", mine, its))
		end
	end
end
