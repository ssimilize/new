-- The footprint trail. python tools/shot.py tasks/trail --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "lost_prints", at = { 14, -34 }, size = 1, lights = 3, sight = 300 })
	s:Step(1)
	s:Shot("a warm print")
	local plan = f:View().plan
	for n = 1, 2 do
		local print = plan.prints[n]
		local size = print.size
		f.real:Go(
			print.x - math.sin(print.turn) * 30,
			print.z - math.cos(print.turn) * 30,
			print.turn + math.pi
		)
		f:Size(size)
		s:Step(1.4)
		s:Shot("print " .. n .. " wants " .. size)
		f.real:Go(print.x, print.z, print.turn + math.pi)
		s:Step(2.6)
		s:Shot("it leads on")
	end
end
