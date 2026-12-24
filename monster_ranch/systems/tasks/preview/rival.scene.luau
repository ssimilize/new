-- Way "race" and way "plank": who scrapes at the start, runs ahead and smells a flower; who sits on the scales.
-- python tools/shot.py tasks/rival --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local Rival = require(s.game:GetService("ReplicatedStorage").Systems.Tasks.Kinds.Rival)
	local f = Film.new(s, { task = "round_dog", at = { 4, 30 }, size = 1, lights = 3, sight = 360 })
	local h, p = f.real.h, f.real.p
	local function waits(ways)
		h:Session(p, "Tasks").ways = ways
		h.kernel.State:Dirty(p, { "session", "Tasks", "ways" })
	end
	waits({ race = { line = "cindlet", stuff = "ink", land = "toon", tries = 4 } })
	s:Step(8)
	f:Look({ 18, 7, 20 }, { 3, 3, 0 }, 50)
	s:Step(0.5)
	s:Shot("it scrapes a line into the ground and looks at me")
	f:Eyes()
	f:Ask()
	local gates = f:Now().gates
	-- right behind it, as somebody who is nearly as fast
	local function behind(seconds: number, back: number)
		for t = 0, seconds, 0.1 do
			local this = f.real.c:Store("session.Tasks.now")
			local now = Rival.at(f.place, gates, 4, f:View().shelf.Now() - this.at)
			f.real:Go(now.x + math.sin(now.turn) * back, now.z + math.cos(now.turn) * back, now.turn)
			s:Step(0.1)
			if t > 0.3 and now.state == "smells" then
				break
			end
		end
	end
	s:Step(1)
	behind(2.5, 16)
	s:Shot("it runs beside me")
	behind(30, 18)
	s:Step(2.4)
	s:Shot("the fifth time there is a flower")

	waits({ plank = { line = "mochibun", stuff = "ink", land = "toon", tries = 0 } })
	h.kernel.State:GlobalRoot("Tasks").open.snail_scale.till = 1 -- the next one begins there now
	s:Step(1)
	f:At("snail_scale", 0, 46, 1)
	s:Step(3)
	s:Shot("somebody shy sits on the scales")
	for _ = 1, 40 do
		if f.real:Follow("snail_scale") then
			break
		end
		s:Step(0.4)
	end
	s:Step(0.5)
	s:Shot("level: it slides over")
end
