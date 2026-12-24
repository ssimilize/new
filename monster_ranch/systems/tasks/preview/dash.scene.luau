-- The runaway sack: its sign, a run, and each of its hiding places. python tools/shot.py tasks/dash --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "runaway_sack", at = { 0, 46 }, size = 1, lights = 3, sight = 320 })
	s:Shot("a fat sack looks to the side")
	f:Go(0, 26)
	s:Step(0.8)
	s:Shot("it runs")
	local seen = {}
	for _ = 1, 9 do
		if f:View().done then
			break
		end
		local n = f:Now().n
		local stop = f:View().plan.stops[n]
		local now = f:Now()
		local way = math.atan2(-(stop.x - now.x), -(stop.z - now.z))
		local back = 16 + stop.size * 14
		f.real:Go(stop.x + math.sin(way) * back, stop.z + math.cos(way) * back, way)
		s:Step(2.4)
		if f:Now().n == n and not seen[stop.size] then
			seen[stop.size] = true
			s:Shot("this one wants " .. stop.size)
		end
		f:Size(stop.size)
		f.real:Go(stop.x + math.sin(way) * 3, stop.z + math.cos(way) * 3, way)
		s:Step(0.9)
		if n == 1 then
			s:Shot("something falls out")
		end
	end
	s:Step(1)
	s:Shot("empty")
end
