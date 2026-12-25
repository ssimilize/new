-- Film two, the shots 5 and 12 of home (design/wild/FILM.md): a tower that thinks about it, and home at night from far away.
-- python tools/shot.py home/tower --strip 3 --size 568x320
return function(s)
	local Set = require("./Set")
	local Rules = require(game:GetService("ReplicatedStorage").Systems.Home.Rules)
	local tower = {}
	local set = Set.new(s, {}, function(h, p)
		local Home, Bag, Big = h:System("Home"), h:System("Bag"), h:System("Big")
		h:Section(p, "Home").step = 3
		Home:RegisterLights("scene", function()
			return 24
		end)
		local function size(slot, n)
			Big:SetSize(p, Rules.key(p.UserId, slot), n)
			return slot
		end
		size(Home:Add(p, "toon_fountain", -26, 18, 0), 1)
		size(Home:Add(p, "toon/sunflower", -24, -18, 0), 1)
		size(Home:Add(p, "toon/cottage", 22, 6, 7), 1)
		tower[1] = size(Home:Add(p, "toon/cottage", -4, -8, 0), 2)
		Bag:Add(p, "thing", "toon/cottage", 1, "scene")
		Bag:Add(p, "thing", "toon_bouncer", 1, "scene")
	end, 10)
	local h, p, home = set.h, set.p, set.home
	local Land = h:System("Land")
	set.real:Size(1)
	set:Go(4, 34)
	s:Step(2, 1 / 8)
	set:Settle()
	local function on(recipe, below)
		h:Advance(1.2)
		local slot =
			h:Call(p, "Home.Place", { recipe = recipe, x = 0, z = 0, turn = 0, on = below, at = "top" }).slot
		s:Step(1, 1 / 8)
		return slot
	end
	tower[2] = on("toon/cottage", tower[1])
	print("the house on it", home:Yard().pieces[tower[2]] ~= nil)
	tower[3] = on("toon_bouncer", tower[2])
	set:Settle()
	local yard = home:Yard()
	print("the mushroom on that", yard.pieces[tower[3]] ~= nil, yard.want[tower[3]] ~= nil)
	local foot = yard.pieces[tower[1]].At.Position
	h:Call(p, "Home.Move", { slot = tower[3], x = 0, z = 0, turn = 1, on = tower[2], at = "top" })
	for _ = 1, 3 do
		local piece = yard.pieces[tower[3]]
		local lean = if piece then math.deg(math.acos(math.clamp(piece.At.UpVector.Y, -1, 1))) else -1
		s:Camera(CFrame.lookAt(foot + Vector3.new(30, 14, 52), foot + Vector3.new(0, 24, 0)), 60)
		set:Shot(string.format("5 the tower leans %.1f", lean))
		s:Step(0.7, 1 / 15)
	end
	-- Shot 12: is anybody at home? From the middle of the land, and from the fence.
	set:Till(21.5)
	local site = set.site
	local out = Vector3.new(site.x, 0, site.z).Unit
	for _, far in { 330, 130 } do
		local x, z = site.x - out.X * far, site.z - out.Z * far
		set.real:Go(x, z, math.atan2(out.X, out.Z))
		s:Step(2, 1 / 8)
		set:Settle()
		s:Camera(
			CFrame.lookAt(
				Vector3.new(x, Land:Height(x, z) + 24 + far / 10, z),
				Vector3.new(site.x, Land:Height(site.x, site.z) + 10, site.z)
			),
			50
		)
		set:Shot("12 home at night, from " .. far .. " studs")
	end
end
