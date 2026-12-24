-- Film two, the shots of home (design/wild/FILM.md: 1, 2, 5, 12), played on the real ground with her own camera: out of the pocket and
-- through the sizes, in through the door, a tower that thinks about it, and home at night from far away.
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
	put("toon/sheep", slot, "corner", 3)
	local want, thing = home:Yard().want[slot], home:Yard().pieces[slot]
	local reach = thing.Size * thing.Scale
	set:Go(want.x, want.z + reach + 14)
	s:Step(1.2, 1 / 15)
	set:Go(want.x, want.z + reach + 2)
	s:Step(0.35)
	set:Shot("2 the front is gone, for me")
	set:Go(want.x + 3, want.z + 4)
	s:Step(1.2, 1 / 15)
	set:Settle()
	set:Shot("2 a doll's house")
	print("inside", home:Yard().open)
	set:Go(want.x, want.z + reach + 16)
	s:Step(1.5, 1 / 15)
	-- Shot 5: a second cottage on the first, a mushroom on top (Toon has no drum yet).
	local second = put("toon/cottage", slot, "top")
	local mushroom = put("toon_bouncer", second, "top")
	set:Go(want.x + 6, want.z + 58)
	s:Step(1.2, 1 / 15)
	set:Settle()
	h:Call(p, "Home.Move", { slot = mushroom, x = 0, z = 0, turn = 1, on = second, at = "top" })
	for _ = 1, 3 do
		local piece = home:Yard().pieces[mushroom]
		local lean = if piece then math.deg(math.acos(math.clamp(piece.At.UpVector.Y, -1, 1))) else -1
		set:Shot(string.format("5 the tower leans %.1f", lean))
		s:Step(1.1, 1 / 15)
	end
	-- Shot 12: a hill, at night, from the seam.
	set:Till(21.5)
	local site = set.site
	local out = Vector3.new(site.x, 0, site.z).Unit
	for _, far in { 330, 130 } do
		set.real:Go(site.x - out.X * far + 30, site.z - out.Z * far, set.toward)
		s:Step(2, 1 / 8)
		set:Settle()
		set:Shot("12 home at night, from " .. far .. " studs")
	end
end
