-- She comes back: her friend, over the ranch, what happened says so; then the present beside the first house, and the four bricks.
-- python tools/shot.py home/wake --strip 3 --size 568x320
return function(s)
	local Set = require("./Set")
	local Rules = require(game:GetService("ReplicatedStorage").Systems.Home.Rules)
	local set = Set.new(s, { "chain" }, function(h, p)
		local Home, Big = h:System("Home"), h:System("Big")
		h:Section(p, "Home").step = 2
		Home:RegisterLights("scene", function()
			return 8
		end)
		Big:SetSize(p, Rules.key(p.UserId, Home:Add(p, "toon/cottage", 8, -14, 0)), 2)
		Big:SetSize(p, Rules.key(p.UserId, Home:Add(p, "toon_snail", -20, 14, 1)), 1)
		Home:Add(p, "toon_bouncer", -8, 22, 0)
	end, 7)
	local h, p, home = set.h, set.p, set.home
	local Home = h:System("Home")
	set.real:Size(1)
	set:Go(0, 46)
	s:Step(2, 1 / 8)
	set:Settle()
	-- As the server says it when she was away over night.
	local tells = {}
	for _, one in { { "cottage", 8, -14 }, { "snail", -20, 14 } } do
		local x, z = Home:Spot(p, one[2], one[3])
		table.insert(tells, { name = one[1], x = x, z = z, act = "wave" })
	end
	h:Session(p, "Home").morning = tells
	h.kernel.State:Dirty(p, { "session", "Home", "morning" })
	local wake = home:Yard().extras.wake
	set:Wait(8, function()
		return wake.On
	end)
	print("wakes", wake.On)
	s:Step(0.7)
	set:Shot("she wakes")
	s:Step(2.2)
	set:Shot("over the ranch")
	s:Step(1.4)
	set:Shot("the first says so")
	s:Step(1.5)
	set:Shot("the second")
	s:Step(2.5, 1 / 15)
	set:Shot("two lights stay")
	local spot = h:Section(p, "Home").bricks
	set:Go(spot.x + 2, spot.z + 14)
	s:Step(1.4, 1 / 15)
	set:Settle()
	set:Shot("a present that cannot keep still")
	set.real:Run(function()
		task.spawn(function()
			home:Yard().extras.gift:_open()
		end)
	end)
	s:Step(1.2)
	set:Shot("they hop out")
	s:Step(2, 1 / 15)
	set:Settle()
	set:Shot("four bricks")
end
