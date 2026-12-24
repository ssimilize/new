-- Honest scales. python tools/shot.py tasks/scales --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "snail_scale", at = { 0, 52 }, size = 1, lights = 3 })
	s:Step(2)
	s:Shot("from the saddle")
	f:Look({ 10, 22, 66 }, { 0, 8, 0 }, 55)
	s:Shot("crooked")
	for _ = 1, 6 do
		local hint = f.real.Tasks:Hint(s.player, "snail_scale")
		if hint and hint.key and not f:View().done then
			f:Slide(hint.key, hint.to)
			s:Step(2.6)
			s:Shot("one slide more")
		end
	end
end
