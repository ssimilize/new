-- Somebody by the wayside. python tools/shot.py tasks/hitch --strip 3 --size 568x320 --limit 700
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "big_turnip", at = { 60, 60 }, size = 1, lights = 3 })
	local Mount, Tasks = f.real.Mount, s.h:System("Tasks")
	local x, z, dx = -120, -140, 1
	local function ride(seconds, till)
		for _ = 1, seconds * 5 do
			local hitch = Tasks:Hitch(s.player)
			if till and till(hitch) then
				return
			end
			local gx, gz = x + dx * 40, -140
			if hitch and hitch.act == "waits" then
				gx, gz = hitch.x, hitch.z
			elseif x > 140 then
				dx = -1
			elseif x < -140 then
				dx = 1
			end
			local far = math.max(1, math.sqrt((gx - x) ^ 2 + (gz - z) ^ 2))
			x, z = x + (gx - x) / far * 5, z + (gz - z) / far * 5
			Mount:Put(s.player, x, s.h:System("Land"):Height(x, z), z, "film", math.atan2(x - gx, z - gz))
			s:Step(0.2)
		end
	end
	ride(60, function(hitch)
		return hitch and hitch.act == "waits" and math.abs(hitch.x - x) < 45
	end)
	s:Shot("somebody waves beside the way")
	ride(20, function(hitch)
		return hitch and hitch.act == "rides"
	end)
	ride(2.5)
	s:Shot("on her head: he would like to see more")
	local hitch = Tasks:Hitch(s.player)
	if hitch then
		s.h:System("Big"):SetSize(s.player, Mount:Lead(s.player), hitch.wish)
	end
	ride(3)
	s:Shot("that is what he wanted")
	ride(20, function(it)
		return not it or it.act == "off"
	end)
	ride(1.6)
	s:Shot("off, and ahead to where something is to be done")
end
