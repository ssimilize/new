-- The house that breathes in the washing street. python tools/shot.py tasks/house --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "street_look", at = { 0, 20 }, size = 0, lights = 3 })
	local h, Land = f.real.h, f.real.Land
	local ways = h:Session(s.player, "Tasks").ways
	local key
	for _, one in Land:Things(-332, -300, 90) do
		if string.match(one.recipe, "/cottage$") then
			key = key or one.key
		end
	end
	local house = Land:Thing(key)
	ways.house = { line = "castlet", stuff = "ink", land = "toon", tries = 1, key = key, wrong = 0 }
	h.kernel.State:Dirty(s.player, { "session", "Tasks", "ways" })
	local up = Land:Height(house.x, house.z)
	local function look(near: number)
		local out = Vector3.new(-332 - house.x, 0, -300 - house.z).Unit
		local eye = f.frame:PointToObjectSpace(Vector3.new(house.x, up + 14, house.z) + out * near)
		local at = f.frame:PointToObjectSpace(Vector3.new(house.x, up + 10, house.z))
		f:Look({ eye.X, eye.Y, eye.Z }, { at.X, at.Y, at.Z }, 58)
	end
	look(64)
	s:Step(1.6)
	s:Shot("one of them breathes")
	s:Step(1.5)
	s:Shot("and out again")
	ways.house.sneezes = true
	h.kernel.State:Dirty(s.player, { "session", "Tasks", "ways" })
	s:Step(5.9)
	s:Shot("it has to sneeze")
end
