-- The rocks that sing. python tools/shot.py tasks/copy --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "three_rocks", at = { 2, 34 }, size = 1, lights = 3 })
	s:Shot("three rocks beside a stage")
	f:Go(0, 4, math.pi)
	s:Step(0.5)
	f:Ask()
	local shots = 0
	local Plan = require(s.game:GetService("ReplicatedStorage").Systems.Tasks.Kinds.Copy)
	for _ = 1, 200 do
		local this = f.real.h:Session(s.player, "Tasks").now
		if not this then
			break
		end
		if this.mine then
			local size = Plan.row(this.seed, this.round, this.top)[this.step + 1]
			f:Size(size)
			s:Step(0.35)
			if shots == 2 then
				shots = 3
				s:Shot("the same with my body")
			end
		else
			local n, share = Plan.note(this.round, this.since, s.kernel:Now())
			if n > 0 and share > 0.2 and shots < 2 and this.round == 1 + shots then
				shots += 1
				s:Shot("they sing " .. Plan.row(this.seed, this.round, this.top)[n])
			end
			s:Step(0.1)
		end
	end
	s:Step(0.7)
	s:Shot("the whole song")
end
