-- The line with three flags at a snail race: nothing won yet, then all three come flying; then the lines at six other places.
-- python tools/shot.py tasks/flags --strip 3 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "round_dog", at = { 0, 14 }, size = 0, lights = 3 })
	s:Step(1)
	s:Shot("as she sees it")
	local line = f:View().frame
	local spot = f.frame:PointToObjectSpace((line * CFrame.new(10, 0, -4)).Position)
	f:Look({ spot.X * 0.4, 9, spot.Z + 22 }, { spot.X, 4, spot.Z }, 50)
	s:Step(0.5)
	s:Shot("nothing won yet")
	f:Eyes()
	f.real.Tasks:Finish(s.player, "round_dog")
	f:Look({ spot.X * 0.4, 9, spot.Z + 22 }, { spot.X, 4, spot.Z }, 50)
	s:Step(1.5)
	s:Shot("the first one flies")
	s:Step(1.2)
	s:Shot("there")
	for _, row in
		{
			{ "goose_crossing", 40 },
			{ "lost_prints", 30 },
			{ "big_pan", 80 },
			{ "runaway_sack", 30 },
			{ "stump_count", 40 },
			{ "three_rocks", 48 },
			{ "snail_scale", 40 },
		}
	do
		f:At(row[1], 0, row[2], 0)
		f:Look({ row[2] * 0.3, row[2] * 0.4, row[2] }, { 0, 3, 0 }, 60)
		s:Step(0.6)
		s:Shot(row[1])
	end
end
