-- The parcel throw in Jelly Lagoon. python tools/shot.py tasks/parcel --strip 3 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "drop_post", at = { 0, -18 }, turn = 0, size = 0, lights = 3 })
	s:Step(1.5)
	s:Shot("as she sees it")
	f:Look({ -44, 26, 0 }, { 0, 8, 40 }, 62)
	s:Step(0.4)
	s:Shot("somebody runs from mat to mat")
	local seen, flown = 0, nil
	for _ = 1, 260 do
		if f:View().done then
			break
		end
		local hint = f.real.Tasks:Hint(s.player, "drop_post")
		if hint and not f:Now().throw then
			if hint.key then
				f:Slide(hint.key, hint.to)
			elseif hint.size then
				f:Size(hint.size)
			end
			if hint.what then
				f:Ask()
			end
		end
		s:Step(0.25)
		local throw = f:Now().throw
		if throw and flown ~= throw.at and seen < 3 then
			flown = throw.at
			seen += 1
			s:Step(0.8)
			s:Shot("it flies")
			s:Step(0.9)
			s:Shot("he has it")
		end
	end
	s:Step(1.2)
	s:Shot("all his parcels")
end
