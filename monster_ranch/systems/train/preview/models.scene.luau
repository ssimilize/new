-- The things of the train by themselves. python tools/shot.py train/models --size 960x540 --strip 2
return function(s)
	local Stage = require("../tests/Stage")
	s:Play({ systems = Stage.SERVER, clients = Stage.CLIENT, save = Stage.ready })
	local Kit = s.Core.World.Kit
	local O = Vector3.new(5000, 0, 5000)
	local floor = Instance.new("Part")
	floor.Anchored, floor.Size, floor.Position = true, Vector3.new(1600, 1, 1600), O - Vector3.new(0, 0.5, 0)
	floor.Color, floor.Material = Color3.fromRGB(112, 204, 84), Enum.Material.SmoothPlastic
	floor.Parent = s.workspace
	s:PaintedSky()
	local names = {}
	for _, name in Kit:Names() do
		if string.find(name, "train/", 1, true) == 1 then
			table.insert(names, name)
		end
	end
	for _ = 1, 60 do
		if Kit:Expect(names, 900) then
			break
		end
		s:Step(0.5)
	end
	local put = {}
	local function thing(name, x, y, z, turn, scale)
		table.insert(
			put,
			Kit:Put(
				name,
				CFrame.new(O + Vector3.new(x, y, z)) * CFrame.Angles(0, math.rad(turn or 0), 0),
				{ scale = scale }
			)
		)
	end
	local function shot(name, from, at, fov)
		s:Camera(CFrame.lookAt(O + from, O + at), fov)
		s:Step(0.6)
		s:Camera(CFrame.lookAt(O + from, O + at), fov)
		s:Shot(name)
		for _, one in put do
			Kit:Drop(one)
		end
		table.clear(put)
	end
	local V = Vector3.new
	local function train()
		thing("train/engine", 0, 1.6, 0)
		thing("train/funnel", 0, 18, 6.5)
		for _, z in { -10.5, -2.5, 5.5 } do
			thing("train/axle", 0, 4.7, z)
		end
		thing("train/rod", 0, 4.2, -2.5)
		for n, at in { 34, 63, 92 } do
			thing("train/car_" .. n, 0, 1.6, -at)
			for side = -1, 1, 2 do
				thing("train/axle", 0, 4.7, -at + side * 8)
			end
		end
		for n = -16, 6 do
			thing("train/rail", 0, 1.6, n * 8)
		end
	end
	train()
	shot("side", V(110, 34, 20), V(0, 13, -44), 60)
	train()
	shot("nose", V(26, 12, 52), V(0, 13, 4), 46)
	train()
	shot("tail", V(40, 24, -140), V(0, 11, -70), 46)
	thing("train/tunnel", 0, 0, 0)
	thing("train/handcar", 34, 0, 20, 40, 2)
	thing("train/leg", -40, 10, 10, 20)
	thing("train/patch", 42, 8, 0)
	shot("boards", V(12, 16, 84), V(0, 18, 0), 50)
end
