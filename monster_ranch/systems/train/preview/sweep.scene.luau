-- No pictures: she goes once along all the rails, and what the real client has put up beside them is written down. tools/touch.py measures it.
local Film = require("../tests/Film")

return function(s)
	local f = Film.new(s, { land = "toon" })
	for _, land in { "toon", "plush", "jelly" } do
		local way = f.d.c:require(s.game:GetService("ReplicatedStorage").Systems.Train.Way).of(land)
		s.way = {}
		for at = 0, way.long, 2 do
			local p = way:At(at).Position
			table.insert(s.way, { p.X, p.Y, p.Z })
		end
		local n = math.ceil(way.long / 110)
		for i = 0, n - 1 do
			local at = way:At(i * way.long / n)
			f.d:Go(at.X, at.Z)
			s:Step(1.6)
			s:Shot(`{land} {i}`)
		end
	end
end
