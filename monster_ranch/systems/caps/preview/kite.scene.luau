-- The thirteen bands from near; then one that hangs over its place from under it, from 150, 500 and 1,300 studs on a phone, and how it flies up.
-- python tools/shot.py caps/kite --strip 3 --size 568x320 --scale 2
return function(s)
	local c = s:Play({ systems = {}, clients = { "folk", "caps" } })
	local get = c.kernel.Get
	c.kernel.Get = function(self, name)
		if name == "Land" then
			return {
				Height = function()
					return 0
				end,
				Rows = function()
					return {}
				end,
				At = function()
					return "toon"
				end,
			}
		end
		return get(self, name)
	end
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(6000, 2, 6000), Vector3.new(0, -1, 0)
	ground.Color, ground.Material = Color3.fromRGB(111, 211, 90), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	local Kit = s.Core.World.Kit
	local names = {}
	for _, name in Kit:Names("caps") do
		table.insert(names, name)
	end
	Kit:Ready(names, 90)
	local Caps, shown = c.kernel:Get("Caps"), {}
	local many = 0
	for _, id in
		{
			"race",
			"cord",
			"pearls",
			"herd",
			"pair",
			"bath",
			"trail",
			"wish",
			"lining",
			"wonder",
			"bedtime",
			"shot",
			"duet",
			"swap",
		}
	do
		local cap = Caps:Cap(id)
		many += 1
		local x, z = ((many - 1) % 7 - 3) * 4.2, (many - 1) // 7 * 4.6
		cap:At(CFrame.new(x, 0.3, 30 + z))
		table.insert(shown, cap)
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 9, 56), Vector3.new(0, 1.4, 32)), 40)
	s:Step(0.2)
	s:Shot("thirteen bands")
	s:Camera(CFrame.lookAt(Vector3.new(-9, 4, 42), Vector3.new(-9.6, 1.4, 33)), 40)
	s:Step(0.1)
	s:Shot("near")
	for _, cap in shown do
		cap:Destroy()
	end
	local place = Vector3.new(0, 0, -300)
	local function hang(id)
		c.kernel.Store:ApplyPatches({
			{ "profile.Caps.up", { id = id, land = "toon", x = place.X, z = place.Z } },
		})
	end
	local function from(far, high)
		s:Camera(
			CFrame.lookAt(
				place + Vector3.new(far * 0.2, high, far),
				place + Vector3.new(0, high + far * 0.13, 0)
			),
			70
		)
	end
	c.kernel.Store:ApplyPatches({ { "profile.Caps.up", false } })
	from(150, 6)
	hang("race")
	for n = 1, 3 do
		s:Step(0.7)
		s:Shot("flies up " .. n)
	end
	s:Step(2)
	s:Shot("from 150 studs")
	from(500, 6)
	s:Step(0.5)
	s:Shot("from 500")
	from(1300, 6)
	s:Step(0.5)
	s:Shot("from 1,300")
end
