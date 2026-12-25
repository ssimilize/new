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
	-- under thunder, frost and a golden hour she has won here before; now a rainbow
	local function dyed(bits: number)
		f.real.c.kernel.Store:ApplyPatches({ { "profile.Caps.stripes", { round_dog = bits } } })
	end
	dyed(1 + 2 + 8)
	s:Step(4)
	dyed(1 + 2 + 4 + 8)
	s:Step(2.4)
	s:Shot("the rainbow's ribbon flies")
	dyed(1023)
	f:Look({ spot.X * 0.7, 6, spot.Z + 13 }, { spot.X - 3, 4, spot.Z }, 50)
	s:Step(8)
	s:Shot("all ten")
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
