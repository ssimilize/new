--# selene: allow(mixed_table)
-- He gets up with a ranch on his back, and walks. python tools/shot.py walk/walk --strip 3 --size 960x540
return function(s)
	s:Play({ systems = {}, clients = { "world_toon", "walk" } })
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Client = game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Walk
	local Walk = require(ReplicatedStorage.Systems.Walk.Walk)
	local Giant = require(Client.Giant)
	local Kit, V = s.Core.World.Kit, Vector3.new
	local ctx = s.kernel:_context("Walk")
	for _, d in s.workspace:GetDescendants() do
		if d:IsA("BasePart") and d.Size.X > 400 then
			d.Color = Color3.fromRGB(99, 201, 69)
		end
	end
	local names = Giant.Names()
	local HOME = { -- recipe, x, z, turn, scale
		{ "toon/cottage", -20, -14, 30, 1.5 },
		{ "toon/cottage", 26, -20, -30, 1.1 },
		{ "toon/decor_tree", -34, 14, 0, 1.6 },
		{ "toon/decor_tree_crown", -34, 14, 0, 1.6 },
		{ "toon/grove", 36, 8, 70, 0.5 },
		{ "toon/decor_fountain", 2, 18, 0, 1.4 },
		{ "toon/laundry", -10, -34, 0, 1 },
		{ "toon/cottage", 16, 14, 200, 0.8 },
		{ "toon/sunflower", -12, 26, 0, 1.4 },
		{ "toon/sunflower", -5, 30, 40, 1.1 },
		{ "toon/sheep", 4, 4, 120, 1 },
		{ "toon/home_gate", 0, 47, 0, 1 },
		{ "toon/home_rim", 0, 0, 0, 1.12 },
	}
	local stands = {}
	for _, one in HOME do
		if Kit:Has(one[1]) then
			table.insert(names, one[1])
			table.insert(stands, {
				thing = Kit:Put(one[1], CFrame.new(), { scale = one[5] }),
				at = CFrame.new(one[2], 0, one[3]) * CFrame.Angles(0, math.rad(one[4]), 0),
			})
		else
			print("no recipe " .. one[1])
		end
	end
	table.insert(names, "toon/umble_patch")
	Kit:Ready(names, 200)
	local rider = s.Core.Critters.New({ line = "mossbun", form = 2, size = 8, still = true })
	local below = s.Core.Critters.New({ line = "staticat", form = 3, size = 26, still = true })
	local function flat()
		return 0
	end
	local begin = ctx:Now()
	local row = Walk.row("s3>b_jelly_1", begin)
	row.sewn = { "toon", "plush", "jelly" }
	local giant = Giant.new(ctx, flat)
	local function to(t)
		local dt = 1 / 10
		while ctx:Now() - begin < t do
			local now = ctx:Now()
			giant:Step(dt, now, row, 200)
			local deck = Walk.deck(row, now, flat)
			for _, one in stands do
				one.thing:PivotTo(deck * one.at)
			end
			rider:Place(deck * CFrame.new(3, 0, 38) * CFrame.Angles(0, math.pi, 0))
			local at = deck * V(64, 0, 20)
			below:Place(CFrame.new(at.X, 0, at.Z) * deck.Rotation * CFrame.Angles(0, math.pi, 0))
			s:Step(dt)
		end
		return Walk.deck(row, ctx:Now(), flat)
	end
	local function shot(name, from, look, fov)
		s:Camera(CFrame.lookAt(from, look), fov or 55)
		s:Step(1 / 60)
		s:Shot(name)
	end
	local deck = to(3.2) -- he yawns while he rises
	shot("he gets up", deck * V(-110, 26, 190), deck.Position + V(0, 0, 20))
	deck = to(14)
	shot("he walks", deck * V(-150, -20, 190), deck.Position + V(0, -14, 0))
	deck = to(15.2)
	shot("the side", deck * V(-250, -10, 20), deck.Position + V(0, -10, 10))
	deck = to(16)
	shot("his face", deck * V(-34, -8, 200), deck * V(0, 6, 90), 45)
	shot("from the deck", deck * V(4, 14, 10), deck * V(0, 4, 90), 70)
	for i, name in { "glad", "hum", "wow", "yawn" } do
		giant:Face(name, 600)
		deck = to(16 + i * 0.9)
		shot(name, giant.head * V(-52, 10, 150), giant.head * V(0, 8, 20), 42)
	end
	giant.shown = nil
	to(21)
	giant:Flick(ctx:Now())
	deck = to(21.5)
	shot("his tail throws", deck * V(-90, -46, -190), deck * V(0, -34, -90), 60)
	deck = to(24)
	shot("from the ground, a kitten", deck * V(-70, -62, 120), deck.Position + V(0, -10, 0), 70)
end
