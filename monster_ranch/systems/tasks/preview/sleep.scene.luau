-- Who of Toon Meadows still sleeps, each under its nightcap; then the snail race: a kitten knocks, a house stamps, and it is awake.
-- python tools/shot.py tasks/sleep --strip 3 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f =
		Film.new(s, { task = "round_dog", at = { 0, 24 }, size = 0, lights = 3, with = { "folk", "caps" } })
	f:Look({ -4, 9, 20 }, { -6, 4, 0 }, 55)
	s:Step(1.5)
	s:Shot("round_dog")
	f:Ask()
	s:Step(0.4)
	s:Shot("a kitten knocks")
	f:Size(2)
	s:Step(1)
	f:Ask()
	s:Step(0.5)
	s:Shot("a house stamps")
	s:Step(1.2)
	s:Shot("awake")
	for _, row in
		{
			{ "goose_crossing", 26 },
			{ "lost_prints", 22 },
			{ "big_pan", 34 },
			{ "picnic", 24 },
			{ "runaway_sack", 20 },
			{ "flower_door", 34 },
			{ "stump_count", 28 },
			{ "hedge_cart", 34 },
			{ "sun_shade", 34 },
			{ "soft_ground", 26 },
			{ "third_stone", 26 },
		}
	do
		f:At(row[1], 0, row[2] + 12, 0)
		f:Look({ row[2] * 0.35, row[2] * 0.42, row[2] }, { 0, 3, 0 }, 55)
		s:Step(1.2)
		s:Shot(row[1])
	end
end
