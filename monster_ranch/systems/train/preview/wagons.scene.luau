-- The other three wagons: upside down, the kitchen, the stoker.
local Film = require("../tests/Film")

return function(s)
	local f = Film.new(s, { land = "toon", sight = 200 })
	local d = f.d
	local Config = d.Config
	d:Come("toon", { "upside", "kitchen", "stoker" })
	d:Beside(20, 40)
	s:Step(1)
	d:Size(1)
	d:Until(function()
		d:Beside(Config.TAIL, 0)
		return d.Train:Inside(d.p)
	end, 20)
	s:Step(1.4)
	f:Baked("train/", "nib")
	s:Shot("1 upside down")
	d:Follow(function()
		local past = d:See().inside.rooms.r1.past
		return next(past) ~= nil
	end, 40)
	s:Step(0.5)
	s:Shot("2 further on")
	d:Follow(function()
		return d:See().inside.room >= 2
	end, 90)
	d:Follow(function()
		return d:See().inside.rooms.r2.got >= 1
	end, 40)
	s:Step(1.6)
	s:Shot("3 the kitchen")
	s:Step(1.3)
	s:Shot("4 it comes down")
	d:Follow(function()
		return d:See().inside.room >= 3
	end, 120)
	d:Follow(function()
		return d:See().inside.rooms.r3.phase == "aims" and d:Now() - d:See().inside.rooms.r3.since > 1.2
	end, 40)
	s:Shot("5 he aims")
	d:Follow(function()
		return d:See().inside.rooms.r3.phase == "dizzy"
	end, 20)
	s:Step(0.6)
	s:Shot("6 stars")
	d:Follow(function()
		return d:See().inside.rooms.r3.phase == "flies"
	end, 20)
	s:Step(0.35)
	s:Shot("7 he flies")
end
