-- The gong: Bolster gets up, seen from a horse and from a kitten at his toe. python tools/shot.py hills/waking --strip 3 --size 960x540
return function(s)
	s:Play({ systems = {}, clients = { "world_toon", "hills" } })
	local Hills = game:GetService("ReplicatedStorage").Systems.Hills
	local Client = game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Hills
	local row = table.clone(require(Hills.Config).ByKey.g_toon_1)
	row.x, row.z, row.turn = 0, 0, 0
	local ctx = s.kernel:_context("Hills")
	local bed = require(Client.Bed).new(ctx, row)
	local names = bed:Names()
	for _, more in { "toon/mill", "toon/mill_sails", "toon/bolster_bird", "toon/hill_hole" } do
		table.insert(names, more)
	end
	s.Core.World.Kit:Ready(names, 100)
	for _, d in s.workspace:GetDescendants() do
		if d:IsA("BasePart") and d.Size.X > 400 then
			d.Color = Color3.fromRGB(99, 201, 69)
		end
	end
	local horse = s.Core.Critters.New({ line = "mossbun", form = 2, size = 8, still = true })
	horse:Place(CFrame.lookAt(Vector3.new(-66, 0, 196), Vector3.new(0, 0, 0)))
	local kitten = s.Core.Critters.New({ line = "budling", form = 1, size = 2, still = true })
	kitten:Place(CFrame.lookAt(Vector3.new(-24, 0, 146), Vector3.new(-40, 0, 90)))
	local actor = require(Client.Actor).new(ctx, bed, function()
		return 0
	end)
	local begin = ctx:Now()
	local see = {
		key = row.key,
		mood = "wake",
		size = 3,
		at = begin,
		till = begin + 14,
		spots = { 0, 0, 0, 0 },
		pulled = 0,
		leg = { x0 = 0, z0 = 0, x1 = 0, z1 = 0, at = begin, till = begin },
	}
	local eye = {
		side = { Vector3.new(-190, 60, 120), Vector3.new(0, 78, 0), 58 },
		horse = { Vector3.new(-84, 13, 222), Vector3.new(0, 62, 0), 62 },
		kitten = { Vector3.new(-27, 2.2, 154), Vector3.new(-4, 58, 30), 80 },
	}
	for _, shot in
		{
			{ 0.6, "horse" },
			{ 1.9, "horse" },
			{ 2.9, "kitten" },
			{ 4.4, "horse" },
			{ 4.7, "horse" },
			{ 5.1, "horse" },
			{ 6.6, "horse" },
			{ 7.4, "kitten" },
			{ 8.6, "side" },
			{ 9.6, "horse" },
			{ 11.7, "horse" },
			{ 13.2, "kitten" },
		}
	do
		while ctx:Now() - begin < shot[1] do
			actor:Step(1 / 20, ctx:Now(), see, {})
			s:Step(1 / 20)
		end
		local e = eye[shot[2]]
		s:Camera(CFrame.lookAt(e[1], e[2]), e[3])
		actor:Step(0, ctx:Now(), see, {})
		s:Step(1 / 60)
		s:Shot(string.format("%.1f %s", shot[1], shot[2]))
	end
end
