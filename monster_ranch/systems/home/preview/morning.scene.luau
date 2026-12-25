-- Film two, the shots of home (design/wild/FILM.md: 1, 2), played on the real ground with her own camera: out of the pocket and through
-- the sizes, in through the door. The tower and the night (5, 12): scene tower.
-- python tools/shot.py home/morning --strip 3 --size 568x320
return function(s)
	local Set = require("./Set")
	local Rules = require(game:GetService("ReplicatedStorage").Systems.Home.Rules)
	local function lights(h)
		h:System("Home"):RegisterLights("scene", function()
			return 16
		end)
	end
	local set = Set.new(s, {}, function(h, p)
		local Home, Bag, Big = h:System("Home"), h:System("Bag"), h:System("Big")
		h:Section(p, "Home").step = 3
		lights(h)
		for _, one in
			{
				{ "toon_fountain", -26, 24, 0, 1 },
				{ "toon_snail", 26, -12, 6, 1 },
				{ "toon/sunflower", -24, -18, 0, 1 },
				{ "toon/sunflower", -12, -24, 2, 1 },
				{ "toon/sunflower", 2, -22, 4, 1 },
			}
		do
			Big:SetSize(p, Rules.key(p.UserId, Home:Add(p, one[1], one[2], one[3], one[4])), one[5])
		end
		Bag:Add(p, "thing", "toon/cottage", 2, "scene")
		Bag:Add(p, "thing", "toon_bouncer", 1, "scene")
		Bag:Add(p, "thing", "toon/sheep", 2, "scene")
		Bag:Add(p, "thing", "plush_bed", 1, "scene")
	end, 10)
	local h, p, home = set.h, set.p, set.home
	-- Shot 1.
	set.real:Size(0)
	set:Go(2, 30)
	s:Step(2, 1 / 8)
	set:Settle()
	set:Press("HomeBuild")
	s:Step(1.2, 1 / 15)
	set:Press("Shelf_toon/cottage")
	s:Step(0.9, 1 / 15)
	set:Press("HomeSize0")
	s:Step(1, 1 / 15)
	set:Shot("1 as small as a teacup")
	for size = 1, 2 do
		set:Press("HomeSize" .. size)
		s:Step(0.22)
		set:Shot("1 pop")
		s:Step(1, 1 / 15)
	end
	local slot = h:System("Home"):Find(p, "toon/cottage")
	set:Press("HomeDone")
	s:Step(1.6, 1 / 15)
	set:Settle()
	set:Shot("1 the door is as high as I")
	-- Shot 2.
	local function put(recipe, on, at, n)
		h:Advance(1.2)
		return h:Call(p, "Home.Place", { recipe = recipe, x = 0, z = 0, turn = 0, on = on, at = at, n = n }).slot
	end
	put("plush_bed", slot, "heart")
	put("toon/sheep", slot, "shelf", 2)
	put("toon/sheep", slot, "shelf", 3)
	local want, thing = home:Yard().want[slot], home:Yard().pieces[slot]
	local reach = thing.Size * thing.Scale
	set:Go(want.x, want.z + reach + 14)
	s:Step(1.2, 1 / 15)
	set:Go(want.x, want.z + reach + 2)
	for _ = 1, 4 do
		s:Step(0.25)
		set:Shot("2 the front goes")
	end
	set:Go(want.x + 3, want.z + 4)
	s:Step(1.2, 1 / 15)
	set:Settle()
	set:Shot("2 a doll's house")
	print("inside", home:Yard().open)
end
