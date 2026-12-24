-- Sixty monsters on the open ground of Toon, seen from a horse. The real server, the real stream, the real land.
-- python tools/shot.py wild/meadow --strip 3 --size 960x540
return function(s)
	s:Play(
		{ systems = { "big", "land", "friends", "mount", "wild" }, clients = { "big", "land", "wild" } },
		function() end
	)
	local h, c = s.h, s.c
	local Wild, Land = h:System("Wild"), h:System("Land")
	local Ground = require(s.game:GetService("ReplicatedStorage").Systems.Land.Ground)
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	h:Advance(((10 - Land:Hour()) % 24) * 60)

	-- A wide and quiet place: the fewest things around it, and even ground.
	local X, Z, best = 0, 0, math.huge
	for x = -240, 240, 60 do
		for z = -180, 240, 60 do
			local y = Ground.Height(x, z)
			local bad = if y < 2 then 1e6 else 0
			for _, thing in Land:Things(x, z - 40, 90) do
				bad += thing.r or 0
			end
			for _, d in { { 60, 0 }, { -60, 0 }, { 0, -90 } } do
				bad += math.abs(Ground.Height(x + d[1], z + d[2]) - y)
			end
			if bad < best then
				X, Z, best = x, z, bad
			end
		end
	end
	for _, herd in
		{
			{ line = "staticat", x = X - 40, z = Z - 20, r = 28, n = { 6, 4, 0, 0 } },
			{ line = "inklet", x = X + 36, z = Z - 34, r = 26, n = { 6, 4, 0, 0 } },
			{ line = "cometkit", x = X - 8, z = Z - 80, r = 34, n = { 5, 5, 1, 0 } },
			{ line = "mochibun", x = X + 70, z = Z - 90, r = 34, n = { 8, 4, 1, 0 } },
			{ line = "jellow", x = X - 80, z = Z - 110, r = 34, n = { 5, 4, 1, 0 } },
		}
	do
		Wild:Herd(herd)
	end

	-- The player stands there as a horse: server and client see the same figure.
	local eye = Vector3.new(X, Ground.Height(X, Z + 34), Z + 34)
	local body = s:Avatar(CFrame.new(eye))
	local root = Instance.new("Part")
	root.Name, root.Anchored, root.Transparency = "HumanoidRootPart", true, 1
	root.CFrame = CFrame.new(eye + Vector3.new(0, 3, 0))
	root.Parent = body
	body.PrimaryPart = root
	s.player.Character = body
	s.game:GetService("Players").LocalPlayer.Character = body

	h:System("Mount"):Put(s.player, eye.X, eye.Y, eye.Z, "film", 0)
	print("at", X, Z)
	s:PaintedSky()
	for x = -512, 512, 256 do
		for z = -512, 256, 256 do
			local tile =
				Far.tile(x, z, 256, if math.abs(x - X) < 260 and math.abs(z - Z) < 260 then 64 else 24)
			tile.Parent = s.workspace
		end
	end
	-- The picture tool lets the server tick once a second; then the herds would fall silent and vanish. Here it ticks at its true
	-- beat, a third of the herds every thirtieth of a second.
	local function go(seconds)
		for _ = 1, math.round(seconds * 30) do
			s:Step(1 / 30)
			h.adapters._step()
		end
	end
	local function look(from, to, fov)
		s:Camera(CFrame.lookAt(from, to), fov or 62)
	end
	local function report()
		local mine, theirs = c.kernel:Get("Wild"):Stats(), Wild:Stats()
		local bodies = s.Core.Critters.Stats()
		print(
			string.format(
				"client all %d bodies %d shapes %d %.2f ms; critters full %d light %d; server %d awake of %d, %.2f ms",
				mine.all,
				mine.bodies,
				mine.shapes,
				mine.ms,
				bodies.full,
				bodies.light,
				theirs.awake,
				theirs.all,
				theirs.ms
			)
		)
	end
	look(eye + Vector3.new(0, 12, 14), eye + Vector3.new(0, 2, -40))
	go(5)
	report()
	for i = 1, 6 do
		go(0.4)
		s:Shot("a" .. i)
	end
	go(14)
	look(eye + Vector3.new(-26, 7, -10), eye + Vector3.new(-50, 2, -56))
	go(0.5)
	s:Shot("left")
	look(eye + Vector3.new(18, 7, -20), eye + Vector3.new(40, 2, -70))
	go(0.5)
	s:Shot("right")
	go(10)
	s:Shot("later")
	report()
end
