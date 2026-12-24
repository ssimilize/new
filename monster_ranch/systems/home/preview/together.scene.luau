-- What guests leave behind: lights with faces at my gate in the evening, and a blanket over a friend who sleeps.
-- python tools/shot.py home/together --strip 2 --size 568x320
return function(s)
	local Real = require("../../tasks/tests/Real")
	local Set = require("./Set")
	local set = Set.new(s, {}, function(h, p)
		local Home = h:System("Home")
		h:Section(p, "Home").step = 2
		Home:Add(p, "toon/cottage", 8, -14, 0)
		Home:Add(p, "toon_snail", -20, -4, 1)
	end, 21)
	local h, p = set.h, set.p
	local Home, Mount, Land = h:System("Home"), h:System("Mount"), h:System("Land")
	local yard = set.home:Yard()
	set.real:Size(1)
	set:Go(0, 46)
	s:Step(2, 1 / 8)
	set:Settle()
	set:Shot("the gate in the evening, before")
	local guests = {}
	for index = 1, 3 do
		local guest = h:Join()
		Real.ready(h, guest)
		guests[index] = guest
		local x, z = Home:Spot(p, 10 + 5 * index, 44)
		Mount:Put(guest, x, Land:Height(x, z), z, "film")
		h:Advance(1)
		print("light", index, pcall(h.Call, h, guest, "Home.Light", { user = p.UserId, on = true }))
	end
	set:Wait(4, function()
		return yard.extras.left.all[guests[3].UserId]
	end)
	set:Shot("three lights burn there")
	local name, one = nil, nil
	set:Wait(8, function()
		for id, each in yard.extras.folk.all do
			if each.row.size and each.asleep and (not name or id < name) then
				name, one = id, each
			end
		end
		return name
	end)
	if not name then
		print("nobody sleeps")
		return
	end
	local place = one.critter.place.Position
	set.real:Go(place.X + 7, place.Z + 7, math.atan2(-7, -7))
	s:Step(2, 1 / 8)
	set:Shot("it sleeps at home, " .. name)
	Mount:Put(guests[1], place.X - 5, place.Y, place.Z, "film")
	h:Advance(2)
	print("tuck", pcall(h.Call, h, guests[1], "Home.Tuck", { user = p.UserId, name = name }))
	set:Wait(4, function()
		return yard.extras.tuck.all[name]
	end)
	s:Step(1, 1 / 12)
	set:Shot("tucked in")
end
