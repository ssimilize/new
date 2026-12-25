-- A thorn out of both paws of Bolster, from the thought to its eye.
-- python tools/shot.py care/thorn --strip 3 --size 960x540
return function(s)
	local T = require(game:GetService("ReplicatedStorage").Systems.Care.Thorn)
	local w = require("./Set")(s, "g_toon_1", "thorn", { n = 3 })
	local x, z = T.paw(w.site, 1)
	local x2, z2 = T.paw(w.site, 2)
	w.Look("from the road: its paw hurts", { 170, 14, 330 }, { -40, 90, -120 }, 62)
	w.On("what sticks in it, and who has lost it", x, z, { -34, 24, 92 }, 10, 62)
	w.Play(function(play)
		return play.stage == 0 and next(play.inn) ~= nil
	end)
	w.On("in the gap, as a horse", x, z, { 26, 16, 44 }, 8, 60)
	w.Play(function(play)
		return play.stage >= 1 and next(play.inn) ~= nil
	end)
	w.On("and as a house", x, z, { 34, 22, 74 }, 12, 60)
	for _, one in { { 0.7, "out!" }, { 2.6, "somebody hangs on it" } } do
		w.Play(function(play, now)
			return play.step == "fly" and now - play.at > one[1]
		end)
		w.Look(one[2], { 40, 14, 120 }, { -14, 74, -70 }, 74)
	end
	w.Play(function(play, now)
		return play.step == "ease" and now - play.at > 1.4
	end)
	w.Look("he has it back", { 26, 9, 34 }, { -4, 9, -30 }, 62)
	w.Play(function(play)
		return play.round == 2 and next(play.inn) ~= nil
	end)
	w.On("the other paw", x2, z2, { -26, 18, 56 }, 10, 60)
	w.Play(function(play, now)
		return play.step == "thanks" and now - play.at > 5.6
	end)
	w.On("at its eye", x, z, { 34, 34, 62 }, 30, 60)
	w.Play(function(play)
		return play.step == "done"
	end)
	w.Look("asleep, with a plaster", { 40, 20, 90 }, { -6, 26, -90 }, 66)
end
