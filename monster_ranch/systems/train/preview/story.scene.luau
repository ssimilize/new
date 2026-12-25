-- The whole story in one start of the game: from afar, the houses in the funnel, a house that holds him, the wagons, the pop, what stays.
local Film = require("../tests/Film")

return function(s)
	local f = Film.new(s, { land = "toon", kinds = nil })
	local d = f.d
	local Config = d.Config
	d:Come("toon", { "sleep", "jars", "loot" })
	d:Beside(20, 60)
	s:Step(2)
	f:Baked("train/", "folk_baron", "baron_", "nib")
	f:From(0, { -34, 17, 66 }, { 2, 17, -4 }, 58)
	s:Shot("01 out of the painted tunnel")

	-- The village, from a hill away.
	d:Until(function()
		d:Beside(30, 70)
		return next(d:See().got) ~= nil
	end, 40)
	f:From(0, { 104, 32, 26 }, { -60, 26, 34 }, 48)
	s:Step(0.8)
	s:Shot("02 houses into the funnel")
	f:From(0, { 56, 30, 44 }, { -14, 25, 8 }, 50)
	d:Beside(30, 70)
	s:Step(0.7)
	s:Shot("03 the funnel, near")

	-- She is as large as a house, and he does not get past her.
	d:Size(2)
	d:Until(function()
		if d:See().lights == 0 then
			d:Beside(-Config.NOSE - 14, 0)
		end
		return d:See().lights >= 4
	end, 12)
	f:From(0, { 44, 14, 34 }, { 0, 12, 12 }, 58)
	s:Step(1.2)
	s:Shot("04 a house holds him")
	d:Until(function()
		if d:See().lights == 0 then
			d:Beside(-Config.NOSE - 14, 0)
		end
		return d:See().stood
	end, 60)
	f:From(0, { 25, 7, 40 }, { -4, 9, 17 }, 62)
	s:Step(1)
	s:Shot("05 the folk push along")

	-- In at the last platform.
	f:Eyes()
	d:Size(1)
	d:Until(function()
		d:Beside(Config.TAIL, 0)
		return d.Train:Inside(d.p)
	end, 20)
	s:Step(1.4)
	f:Baked("train/")
	s:Shot("06 the wagon of the guards")
	d:Follow(function()
		return d:See().inside.room >= 2
	end, 90)
	d:Until(function()
		d:Do()
		return select(3, f.c.kernel:Get("Train"):Part("Inside"):Me(2)) and d.Mount:Where(d.p).z > 0 and false
	end, 3)
	s:Shot("07 the wagon of the jars")
	d:Follow(function()
		return d:See().inside.room >= 3
	end, 90)
	d:Until(function()
		d:Do()
		return false
	end, 5)
	s:Shot("08 the wagon of what he took")
	d:Follow(function()
		return d:See().inside.room >= 4
	end, 120)
	d:Until(function()
		d:Do()
		return false
	end, 2)
	s:Shot("09 the engine room")
	d:Follow(function()
		return d:See().inside.engine.n >= 1
	end, 30)
	s:Step(0.3)
	s:Shot("10 hic")
	d:Follow(nil, 60)
	local at = d:Place(0)
	s:Step(1.1)
	s:Shot("11 he swells")
	f:At(at, { -20, 26, -92 }, { 12, 42, 20 }, 60)
	s:Step(Config.POP.hold - 1.1 + 0.35)
	s:Shot("12 bang")
	s:Step(1.5)
	s:Shot("13 houses fly home")
	s:Step(1.3)
	f:At(f:Base(-330, -304), { 70, 26, 70 }, { 0, 14, 0 }, 58)
	s:Step(0.1)
	s:Shot("14 plop, plop, plop")
	local pop = f.c.kernel:Get("Train"):Part("Rolling").pop
	f:On(function()
		return pop.car.at * (s.CFrame or CFrame).Angles(0, math.pi, 0)
	end, { 15, 7, 17 }, { 0, 3.5, -3 }, 50)
	s:Step(0.8)
	s:Shot("15 off on the handcar")
	s:Step(14)
	local left = f.h.kernel.State:GlobalRoot("Train").left
	if left then
		local base = f:Base(left.x, left.z)
		d:Go(left.x + 140, left.z + 40)
		f:At(base, { 20, 12, 24 }, { 0, 6, 0 }, 55)
		s:Step(0.5)
		s:Shot("16 his hat stays")
	end
end
