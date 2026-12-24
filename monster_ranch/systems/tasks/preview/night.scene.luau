-- The night light in Plush Hills. python tools/shot.py tasks/night --strip 3 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "warm_basket", at = { 0, -12 }, turn = 0, size = 0, lights = 3 })
	s:Step(1.5)
	s:Shot("as she sees it")
	f:Look({ -46, 34, -34 }, { 4, 0, 34 }, 58)
	s:Step(0.5)
	s:Shot("five that only glimmer")
	local slept = 0
	for step = 1, 200 do
		if f:View().done then
			break
		end
		local hint = f.real.Tasks:Hint(s.player, "warm_basket")
		-- the second one she lets through
		if hint and hint.key and not (step > 26 and step < 50) then
			f:Slide(hint.key, hint.to)
		end
		s:Step(0.3)
		local n = 0
		for _ in f:Now().sleep do
			n += 1
		end
		if f:Now().slips == 1 and not f.slipped then
			f.slipped = true
			s:Shot("one is in")
		elseif n >= slept + 3 then
			slept = n
			s:Shot(n .. " sleep")
		end
	end
	s:Step(1.4)
	s:Shot("all asleep")
end
