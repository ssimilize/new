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
	f:From(0, { 60, 30, 70 }, { 0, 12, -20 }, 55)
	s:Shot("01 out of the painted tunnel")

	-- The village, from a hill away.
	d:Until(function()
		d:Beside(30, 70)
		return next(d:See().got) ~= nil
	end, 40)
	f:From(0, { 120, 62, 120 }, { -30, 16, -30 }, 50)
	s:Step(0.9)
	s:Shot("02 houses into the funnel")
	f:From(0, { 34, 20, 48 }, { -4, 24, 0 }, 60)
	d:Beside(30, 70)
	s:Step(0.7)
	s:Shot("03 the funnel, near")

	-- She is as large as a house, and he does not get past her.
	d:Size(2)
	d:Until(function()
		if d:See().lights == 0 then
			d:Beside(-Config.NOSE - 9, 0)
		end
		return d:See().lights >= 4
	end, 12)
	f:From(0, { 44, 14, 34 }, { 0, 12, 12 }, 58)
	s:Step(1.2)
	s:Shot("04 a house holds him")
	d:Until(function()
		if d:See().lights == 0 then
			d:Beside(-Config.NOSE - 9, 0)
		end
		return d:See().stood
	end, 60)
	f:Eyes()
	s:Step(1)
	s:Shot("05 held, as she sees it")

	-- In at the last platform.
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
	f:At(at, { 130, 60, 110 }, { -20, 30, -30 }, 58)
	s:Step(Config.POP.hold - 0.3)
	s:Shot("11 he swells")
	s:Step(0.7)
	s:Shot("12 bang")
	s:Step(1.6)
	s:Shot("13 houses fly home")
	s:Step(2.2)
	s:Shot("14 plop, plop, plop")
	f:From(-34, { 20, 9, 26 }, { 0, 5, 0 }, 55)
	s:Step(0.8)
	s:Shot("15 off on the handcar")
	s:Step(14)
	local left = f.h.kernel.State:GlobalRoot("Train").left
	if left then
		local base = CFrame.new(left.x, d.Land:Height(left.x, left.z), left.z)
		f:At(base, { 22, 13, 22 }, { 0, 4, 0 }, 55)
		s:Step(0.5)
		s:Shot("16 his hat stays")
	end
end
