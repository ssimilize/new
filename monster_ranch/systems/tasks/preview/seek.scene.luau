-- One bale too many. python tools/shot.py tasks/seek --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "stump_count", at = { 0, 30 }, size = 1, lights = 3 })
	s:Shot("five sit around a stump with a blindfold")
	f:Ask()
	s:Step(0.5)
	s:Shot("one counts, they burst apart")
	s:Step(4)
	local rows = f:View().rows
	local shown: { [number]: boolean } = {}
	for n, row in rows do
		local plan = row.plan
		local out = f.place
		local way = math.atan2(-(plan.x - out.x), -(plan.z - out.z))
		local back = plan.wide * 0.5 + ({ 14, 24, 46 })[plan.size + 1]
		f:Size(plan.size)
		f.real:Go(plan.x + math.sin(way) * back, plan.z + math.cos(way) * back, way)
		row.blink = 0.6
		s:Step(1)
		if not shown[plan.size] then
			s:Shot(
				"which " .. string.gsub(string.match(plan.recipe, "/(.+)$") :: string, "_", " ") .. " is it"
			)
		end
		f.real:Go(plan.x + math.sin(way) * 2, plan.z + math.cos(way) * 2, way)
		s:Step(0.75)
		if not shown[plan.size] then
			s:Shot("found")
		end
		shown[plan.size] = true
		if n == #rows then
			s:Step(0.8)
			s:Shot("all five")
		end
	end
end
