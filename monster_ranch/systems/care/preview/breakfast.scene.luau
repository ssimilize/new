-- Breakfast for Bolster, from the thought one sees from the road to the last lick.
-- python tools/shot.py care/breakfast --strip 3 --size 960x540
return function(s)
	local w
	w = require("./Set")(s, "g_toon_1", "breakfast", {
		n = 6,
		does = function(n, hint) -- side by side, as many bodies stand
			local side, row = (n - 1) % 2 * 2 - 1, (n - 1) // 2
			if hint and hint.beat then
				return { x = side * 12, z = 46 + row * 22, size = hint.size, beat = true }
			elseif hint and w and w.play.step == "dough" then
				return { x = side * (10 + row * 10), z = 44, size = hint.size }
			end
			return hint
		end,
	})
	w.Look("from the road: what it dreams of", { 170, 14, 330 }, { -40, 90, -120 }, 62)
	w.Play(function(play)
		return next(play.carry) ~= nil and play.berries >= 2
	end)
	w.Look("berries, an egg, flour", { 62, 22, 124 }, { 4, 22, -20 }, 70)
	w.Play(function(play)
		return play.step == "dough" and play.dough > 8
	end)
	w.Look("lights into the dough", { -58, 20, 92 }, { 0, 14, -10 }, 66)
	w.Play(function(play, now)
		return play.step == "turn" and play.good == 1 and now - play.drum > 0
	end)
	w.Look("on the beat", { 78, 16, 118 }, { 0, 20, 10 }, 66)
	w.Free()
	for _, one in
		{ { 1.1, "it flies" }, { 2.2, "over all their heads" }, { 3.2, "and turns" }, { 4.3, "down again" } }
	do
		w.Play(function(play, now)
			return play.step == "fly" and now - play.at > one[1]
		end)
		w.Shot(one[2])
	end
	w.Play(function(play, now)
		return play.step == "eat" and now - play.at > 1.7
	end)
	w.Shot("in one bite")
	w.Play(function(play, now)
		return play.step == "eat" and now - play.at > 4.2
	end)
	w.Look("the lick", { 34, 14, 40 }, { 0, 24, -70 }, 62)
	w.Play(function(play)
		return play.step == "done"
	end)
	w.Look("fed", { 60, 20, 90 }, { -4, 26, -60 }, 66)
end
