-- The first evening at home, one: she comes home, puts a house down and makes it large; somebody saw it, comes with a present and
-- plays with it. Played on the real ground with the real screen. Two, the work, the step and the eye: first_b.
-- python tools/shot.py home/first --strip 3 --size 568x320
return function(s)
	local Set = require("./Set")
	local set = Set.new(s, { "work" }, nil, 10.5)
	set.real:Size(1)
	set:Go(0, 74)
	s:Step(2, 1 / 8)
	set:Settle()
	set:Shot("home, for the first time")
	set.h:System("Bag"):Add(set.p, "thing", "toon/cottage", 1, "scene")
	set:Go(4, 26)
	s:Step(1.5, 1 / 8)
	set:Settle()
	set:Press("HomeBuild")
	s:Step(1.2, 1 / 15)
	set:Shot("what was in the pocket")
	set:Press("Shelf_toon/cottage")
	s:Step(1.2, 1 / 15)
	set:Press("HomeSize1")
	s:Step(1.2, 1 / 15)
	set:Shot("a horse")
	set:Press("HomeSize2")
	s:Step(1.5, 1 / 15)
	set:Settle()
	set:Shot("a house")
	set:Press("HomeDone")
	s:Step(1.5, 1 / 15)
	set:Shot("and I stand before it")
	-- Whoever saw it from afar comes in through the gate.
	local folk = set.home:Yard().extras.folk
	local guest = set:Wait(30, function()
		for _, one in folk.all do
			if one.row.gift then
				return one
			end
		end
		return nil
	end)
	print("a visitor", guest and guest.row.line, guest and guest.row.stuff)
	s:Step(1.5, 1 / 15)
	set:Settle()
	set:Shot("somebody comes, with a present")
	if guest then
		s:Step(2, 1 / 15)
		set:Shot("and runs to me")
		set.real:Run(function()
			folk:Greet(guest.name)
		end)
		s:Step(0.8)
		set:Shot("for me")
		set:Wait(20, function()
			return guest.guest
		end)
		s:Step(0.8)
		set:Shot("it tries the house")
	end
end
