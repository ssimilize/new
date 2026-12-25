-- A bath for Bolster, from the brown spots one sees from the road to the butterflies.
-- python tools/shot.py care/bath --strip 3 --size 960x540
return function(s)
	local w = require("./Set")(s, "g_toon_1", "bath", { n = 4 })
	w.Look("from the road: it dreams of a tub", { 170, 14, 330 }, { -40, 90, -120 }, 62)
	w.Look("the tub, the prints, the flies", { 70, 24, 130 }, { -10, 30, -60 }, 68)
	local function spot(play, fits)
		for _, one in play.spots do
			if fits(one) then
				return one
			end
		end
		return nil
	end
	local one
	w.Play(function(play)
		one = spot(play, function(it)
			return it.foam > 0.6 and not it.clean
		end)
		return one ~= nil
	end)
	w.On("kittens are the sponges", one.x, one.z, { 14, 26, 46 }, 4)
	w.Play(function(play, now)
		return play.step == "shake" and now - play.at > 1.3
	end)
	w.Look("there it is ticklish", { 60, 34, 150 }, { -10, 60, -120 }, 66)
	w.Play(function(play, now)
		one = spot(play, function(it)
			return it.clean and now - it.clean > -0.55 and now - it.clean < -0.35
		end)
		return one ~= nil
	end)
	w.Look("a house blows an arc", { 92, 24, 96 }, { -14, 52, -60 }, 72)
	w.Play(function(play, now)
		one = spot(play, function(it)
			return it.clean and now - it.clean > 0.6 and now - it.clean < 0.9
		end)
		return one ~= nil
	end)
	w.On("the foam slides away", one.x, one.z, { 20, 26, 52 }, 2)
	w.Play(function(play, now)
		return play.step == "turn" and now - play.at > 2.4
	end)
	w.Look("clean, and it sighs", { 60, 30, 150 }, { -10, 60, -120 }, 66)
	w.Play(function(play)
		return play.step == "done"
	end)
	w.Look("shines until sunrise", { -60, 22, 120 }, { 0, 46, -90 }, 66)
end
