-- The race: its start, and the hoops as one comes to them. python tools/shot.py tasks/race --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "round_dog", at = { 6, 34 }, size = 1, lights = 3, sight = 320 })
	s:Shot("the snail with the flag")
	f:Ask()
	s:Step(1.2)
	local gates = f:Now().gates
	local x, z = f.place.x, f.place.z
	for n = 1, 3 do
		local gate = gates[n]
		local far = math.sqrt((gate.x - x) ^ 2 + (gate.z - z) ^ 2)
		local back = 26 + gate.size * 26
		local px, pz = gate.x - (gate.x - x) / far * back, gate.z - (gate.z - z) / far * back
		f.real:Go(px, pz, math.atan2(-(gate.x - x), -(gate.z - z)))
		f.real:Run(function()
			f.real.c.kernel:Get("Mount"):Eye():Behind()
		end)
		s:Step(1.4)
		s:Shot("gate " .. n .. " wants " .. gate.size)
		f:Size(gate.size)
		f.real:Go(gate.x, gate.z, math.atan2(-(gate.x - x), -(gate.z - z)))
		s:Step(0.5)
		x, z = gate.x, gate.z
	end
	s:Shot("through the third")
end
