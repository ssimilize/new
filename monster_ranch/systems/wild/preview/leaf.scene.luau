-- Whoever has no body yet sleeps under a leaf: beside one that is there, then the leaf flies off. Last the cap from the egg.
-- python tools/shot.py wild/leaf --strip 2 --size 960x540
return function(s)
	s:Play(
		{ systems = { "big", "land", "friends", "mount", "wild" }, clients = { "big", "land", "wild" } },
		function() end
	)
	local h, c = s.h, s.c
	local Land = h:System("Land")
	local Ground = require(s.game:GetService("ReplicatedStorage").Systems.Land.Ground)
	local Systems = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems
	local Far, Tuft = require(Systems.Land.Far), require(Systems.Wild.Tuft)
	h:Advance(((10 - Land:Hour()) % 24) * 60)
	s:PaintedSky()
	for x = 0, 512, 256 do
		for z = 0, 512, 256 do
			Far.tile(x, z, 256, 48).Parent = s.workspace
		end
	end
	local X, Z = 300, 330
	local tuft = Tuft.new({ World = s.Core.World, Bin = c.kernel._bin or { Add = function() end } })
	local rows = {}
	for n, one in
		{
			{ "ink", 3, -7, 0 },
			{ "ink", 3.4, -2.6, -3 },
			{ "ink", 8, 9, -9 },
			{ "plush", 3, 1.6, 2 },
			{ "jelly", 3, 6, 3 },
		}
	do
		table.insert(
			rows,
			{ id = n * 7, stuff = one[1], studs = one[2], x = X + one[3], z = Z + one[4], r = n }
		)
	end
	local function on(line, form, x, z, outfit, studs)
		local one =
			s.Core.Critters.New({ line = line, form = form, stuff = "ink", size = studs, outfit = outfit })
		one:Place(CFrame.new(x, Ground.Height(x, z), z) * CFrame.Angles(0, math.pi + 0.35, 0))
		return one
	end
	on("inklet", 1, X - 3.2, Z + 3, nil, 3)
	local mid = Vector3.new(X, Ground.Height(X, Z), Z)
	s:Camera(CFrame.lookAt(mid + Vector3.new(2, 8, 19), mid + Vector3.new(0.5, 1.4, 0)), 50)
	local now = 0
	local function go(seconds)
		for _ = 1, math.round(seconds * 30) do
			now += 1 / 30
			for _, row in rows do
				if not row.gone then
					tuft:Show(row, row.x, Ground.Height(row.x, row.z), row.z, row.r, 0, now)
				end
			end
			tuft:Step(now)
			s:Step(1 / 30)
		end
	end
	go(5)
	s:Shot("asleep")
	for _, row in rows do
		row.gone = true
		tuft:Lift(row, now)
	end
	go(0.25)
	s:Shot("off")
	go(1)
	on("inklet", 1, X - 3, Z + 9, { hat = "eggcap" }, 3)
	on("mochibun", 1, X + 1, Z + 9, { hat = "eggcap" }, 3)
	local at = Vector3.new(X - 1, Ground.Height(X, Z + 9) + 1.8, Z + 9)
	s:Camera(CFrame.lookAt(at + Vector3.new(0, 2.2, 10), at), 45)
	go(3)
	s:Shot("cap from the egg")
end
