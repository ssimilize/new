-- Bedtime: the sleeper on the road, on my back, in its bed. python tools/shot.py tasks/bedtime --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "snore", at = { 10, 78 }, size = 1, lights = 3, sight = 300 })
	s:Step(3)
	s:Shot("somebody lies in the road")
	f:Look({ 30, 14, 44 }, { 0, 8, 4 }, 60)
	s:Shot("asleep")
	f:Eyes()
	f:Go(0, 22)
	for _ = 1, 40 do
		local hint = f.real.Tasks:Hint(s.player, "snore")
		if hint.key then
			f:Slide(hint.key, 0)
			break
		end
		s:Step(0.2)
	end
	s:Step(1)
	f:Go(0, 2)
	s:Step(1.2)
	s:Shot("on my back")
	local view = f:View()
	local bed = view.plan.bed
	f.real:Go(bed.x + math.sin(bed.turn) * 46, bed.z + math.cos(bed.turn) * 46, bed.turn)
	s:Step(1.5)
	s:Shot("its bed")
	f.real:Go(bed.x + 8, bed.z, bed.turn)
	s:Step(1)
	f.real:Go(bed.x + math.sin(bed.turn + 0.5) * 52, bed.z + math.cos(bed.turn + 0.5) * 52, bed.turn + 0.5)
	for _ = 1, 40 do
		local hint = f.real.Tasks:Hint(s.player, "snore")
		if hint.key then
			f:Slide(hint.key, 2)
			break
		end
		s:Step(0.2)
	end
	s:Step(1.6)
	s:Shot("good night")
end
