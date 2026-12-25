-- The lawn of a home that is still young: by day, at dusk and at night, and how it makes room for a house.
-- python tools/shot.py home/lawn --strip 2 --size 568x320
return function(s)
	local Set = require("./Set")
	local set = Set.new(s, {}, function(h, p)
		local Home = h:System("Home")
		Home:Add(p, "toon/cottage", 12, -12, 0)
		Home:Add(p, "toon_snail", -14, 2, 1)
	end, 10)
	local h, p = set.h, set.p
	local Home, Land = h:System("Home"), set.c.kernel:Get("Land")
	local yard = set.home:Yard()
	set.real:Size(1)
	set:Go(0, 40)
	s:Step(2, 1 / 8)
	set:Settle()
	for _, when in { { 10, "by day" }, { 18.6, "at dusk" }, { 22, "at night" } } do
		set.real:Run(function()
			Land:Ask(when[1], "clear")
		end)
		s:Step(3, 1 / 8)
		set:Shot("the lawn " .. when[2])
	end
	set.real:Run(function()
		Land:Ask(10, "clear")
	end)
	set:Go(-8, -4)
	s:Step(2, 1 / 8)
	set:Shot("flowers along the wreath")
	local before = 0
	for _, one in yard.extras.lawn.plants do
		before += one.up
	end
	print("plants up", before, "of", #yard.extras.lawn.plants)
	local slot = Home:Add(p, "toon/cottage", -16, -16, 1)
	print("a second house", slot)
	h:Advance(1.2)
	s:Step(1.5, 1 / 12)
	local after = 0
	for _, one in yard.extras.lawn.plants do
		after += one.up
	end
	print("plants up", after)
	set:Shot("they made room for a second house")
end
