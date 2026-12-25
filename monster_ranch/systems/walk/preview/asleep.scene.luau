-- Asleep round a ranch, as one sees him from the meadow, from the gate and from behind. python tools/shot.py walk/asleep --strip 3 --size 960x540
return function(s)
	s:Play({ systems = {}, clients = { "world_toon", "walk" } })
	local Client = game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Walk
	local Giant = require(Client.Giant)
	local Kit, V = s.Core.World.Kit, Vector3.new
	local ctx = s.kernel:_context("Walk")
	local GREEN = Color3.fromRGB(99, 201, 69)
	for _, d in s.workspace:GetDescendants() do
		if d:IsA("BasePart") and d.Size.X > 400 then
			d.Color = GREEN
		end
	end
	-- Its hill, 11 high, in steps so low that one takes them for a slope.
	local function hill(r: number): number
		local t = math.clamp((r - 50) / 22, 0, 1)
		return 11 * (1 - t * t * (3 - 2 * t))
	end
	for i = 0, 21 do
		local high = hill(50 + i)
		local disc = Instance.new("Part")
		disc.Shape = Enum.PartType.Cylinder
		disc.Anchored, disc.Color, disc.Material = true, GREEN, Enum.Material.SmoothPlastic
		disc.Size = V(high, 2 * (50 + i), 2 * (50 + i))
		disc.CFrame = CFrame.new(0, high / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
		disc.Parent = s.workspace
	end
	local EDGE = 45
	local names = Giant.Names(true)
	for _, one in
		{
			{ "toon/cottage", -14, -14, 30, 1.5 },
			{ "toon/mill", 22, -20, -30, 1.2 },
			{ "toon/decor_tree", -30, 8, 0, 1.4 },
			{ "toon/decor_tree_crown", -30, 8, 0, 1.4 },
			{ "toon/decor_fountain", 6, 14, 0, 1.4 },
			{ "toon/sunflower", -14, 26, 0, 1.4 },
			{ "toon/home_gate", 0, 47, 0, 1 },
			{ "toon/home_rim", 0, 0, 0, EDGE / 40 },
		}
	do
		if Kit:Has(one[1]) then
			table.insert(names, one[1])
			Kit:Put(
				one[1],
				CFrame.new(one[2], 11, one[3]) * CFrame.Angles(0, math.rad(one[4]), 0),
				{ scale = one[5] }
			)
		end
	end
	Kit:Ready(names, 200)
	local kitten = s.Core.Critters.New({ line = "staticat", form = 3, size = 18, still = true })
	kitten:Place(CFrame.new(14, 0, 118) * CFrame.Angles(0, math.rad(200), 0))
	local giant = Giant.new(ctx, function(x, z)
		return hill(math.sqrt(x * x + z * z))
	end)
	local function shot(name, from, look, fov, far, face)
		if face then
			giant:Face(face, 600)
		end
		for _ = 1, 12 do
			giant:Rest(1 / 10, ctx:Now(), CFrame.new(0, 11, 0), EDGE, far)
			s:Step(1 / 10)
		end
		s:Camera(CFrame.lookAt(from, look), fov)
		s:Step(1 / 60)
		s:Shot(name)
	end
	shot("from the meadow", V(40, 24, 262), V(-18, 16, 20), 42, 100)
	shot("his face", V(26, 22, 206), V(-44, 18, 84), 40, 100)
	shot("from his left", V(-230, 60, 120), V(-14, 10, 20), 42, 100)
	shot("from behind", V(140, 80, -200), V(0, 8, -10), 44, 100)
	shot("from far away", V(70, 60, 330), V(-10, 14, 20), 34, 330)
	shot("one eye", V(26, 22, 206), V(-44, 18, 84), 40, 100, "peek")
	giant:Destroy()
end
