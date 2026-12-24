-- The large picture: kitten against hill, four moments to choose from (it blinks), and the other way round.
return function(s)
	s:Play({ systems = {}, clients = { "ring_lab" } })
	local Ring = s.kernel:Get("RingLab")
	Ring.Open({ mine = "staticat", wild = "gravitoad" })
	repeat
		s:Step(0.2)
	until Ring.Ready()
	Ring.Pair(1, 4)
	s:Step(0.8)
	for i = 1, 4 do
		s:Step(0.7)
		s:Shot("kitten against hill " .. i)
	end
	Ring.Pair(4, 1)
	s:Step(1.2)
	s:Shot("hill against kitten")
end
