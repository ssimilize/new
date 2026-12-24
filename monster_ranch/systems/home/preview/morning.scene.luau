-- Film two, the shots of home (design/wild/FILM.md: 1, 2, 5, 12), played on the real ground with her own camera: out of the pocket and
-- through the sizes, in through the door, a tower that thinks about it, and home at night from far away.
-- python tools/shot.py home/morning --strip 3 --size 568x320
return function(s)
	local Real = require("../../tasks/tests/Real")
	local replicated = game:GetService("ReplicatedStorage")
	local Lands = require(replicated.Content.Lands)
	local Rules = require(replicated.Systems.Home.Rules)
	local server, client = table.clone(Real.SERVER), table.clone(Real.CLIENT)
	for _, list in { server, client } do
		table.insert(list, "home")
	end
	local function till(h, hour)
		h:Advance((hour / 24 * Lands.DAY - h.adapters.Clock.Unix() % Lands.DAY) % Lands.DAY)
	end
	local c, h, p = s:Play({
		systems = server,
		clients = client,
		save = function(h, p)
			Real.ready(h, p)
			local Home, Bag, Big = h:System("Home"), h:System("Bag"), h:System("Big")
			h:Section(p, "Home").step = 3
			Home:RegisterLights("scene", function()
				return 16
			end)
			for _, one in
				{
					{ "toon_fountain", -26, 24, 0, 1 },
					{ "toon_snail", 26, -12, 6, 1 },
					{ "toon/sunflower", -24, -18, 0, 1 },
					{ "toon/sunflower", -12, -24, 2, 1 },
					{ "toon/sunflower", 2, -22, 4, 1 },
				}
			do
				local slot = Home:Add(p, one[1], one[2], one[3], one[4])
				Big:SetSize(p, Rules.key(p.UserId, slot), one[5])
			end
			Bag:Add(p, "thing", "toon/cottage", 2, "scene")
			Bag:Add(p, "thing", "toon_bouncer", 1, "scene")
			Bag:Add(p, "thing", "toon/sheep", 2, "scene")
			Bag:Add(p, "thing", "plush_bed", 1, "scene")
			till(h, 10)
		end,
	})
	local real = Real.new(h, c, p, 6)
	local Home = h:System("Home")
	Home:RegisterLights("scene", function()
		return 16
	end)
	local home = c.kernel:Get("Home")
	real:Run(function()
		c.kernel:Get("Land"):Ask(nil, "clear")
	end)
	local function go(x, z, turn)
		local X, Z = Home:Spot(p, x, z)
		real:Go(X, Z, turn)
	end
	local function settle()
		for _ = 1, 60 do
			s:Step(0.1)
			if c.kernel:Get("Land"):Settled() then
				break
			end
		end
		s.Core.World.Kit:Ready(nil, 30)
		s:Step(0.1)
	end
	local function press(name)
		c:Click(s.gui:FindFirstChild(name, true) or error("nothing is called " .. name))
	end
	local site = Home:Site(p)
	local toward = math.atan2(-site.x, -site.z)
	s:PaintedSky()
	-- Shot 1.
	real:Size(0)
	go(2, 30, toward)
	s:Step(2.5)
	settle()
	press("HomeBuild")
	s:Step(1.4)
	press("Shelf_toon/cottage")
	s:Step(0.9)
	press("HomeSize0")
	s:Step(1)
	settle()
	s:Shot("1 as small as a teacup")
	for size = 1, 2 do
		press("HomeSize" .. size)
		s:Step(0.22)
		s:Shot("1 pop")
		s:Step(1)
	end
	local slot = Home:Find(p, "toon/cottage")
	press("HomeDone")
	s:Step(1.6)
	settle()
	s:Shot("1 the door is as high as I")
	-- Shot 2.
	local function put(recipe, on, at, n)
		h:Advance(1.2)
		return h:Call(p, "Home.Place", { recipe = recipe, x = 0, z = 0, turn = 0, on = on, at = at, n = n }).slot
	end
	put("plush_bed", slot, "heart")
	put("toon/sheep", slot, "shelf", 2)
	put("toon/sheep", slot, "corner", 3)
	local want = home:Yard().want[slot]
	real:Size(1)
	local thing = home:Yard().pieces[slot]
	local reach = thing.Size * thing.Scale
	go(want.x, want.z + reach + 14, toward)
	s:Step(1.4)
	go(want.x, want.z + reach + 2, toward)
	s:Step(0.35)
	s:Shot("2 the front is gone, for me")
	go(want.x + 3, want.z + 4, toward)
	s:Step(1.4)
	settle()
	s:Shot("2 a doll's house")
	print("inside", home:Yard().open, "with", #home:Yard().room.veiled, "hidden next door")
	go(want.x, want.z + reach + 16, toward)
	s:Step(2)
	-- Shot 5: a second cottage on the first, a mushroom on top (Toon has no drum yet).
	local drum = put("toon/cottage", slot, "top")
	local mushroom = put("toon_bouncer", drum, "top")
	s:Step(0.7)
	go(want.x + 6, want.z + 58, toward)
	s:Step(1.6)
	settle()
	local function lean()
		local piece = home:Yard().pieces[mushroom]
		return piece and math.floor(math.deg(math.acos(math.clamp(piece.At.UpVector.Y, -1, 1))) * 10) / 10
	end
	for index = 1, 3 do
		s:Shot("5 the tower leans " .. tostring(lean()))
		s:Step(1.1)
		if index == 1 then
			h:Call(p, "Home.Move", { slot = mushroom, x = 0, z = 0, turn = 1, on = drum, at = "top" })
		end
	end
	-- Shot 12: a hill, at night, from the seam.
	till(h, 21.5)
	local out = Vector3.new(site.x, 0, site.z).Unit
	real:Go(site.x - out.X * 330 + 40, site.z - out.Z * 330, toward)
	s:Step(3)
	settle()
	s:Shot("12 home from far away, at night")
	real:Go(site.x - out.X * 130 + 20, site.z - out.Z * 130, toward)
	s:Step(3)
	settle()
	s:Shot("12 and nearer")
end
