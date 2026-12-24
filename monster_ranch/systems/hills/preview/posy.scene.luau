-- Posy asleep in her beds, awake, itching, and her tulips. python tools/shot.py hills/posy --strip 2 --size 960x540
return function(s)
	s:Play({ systems = {}, clients = { "world_toon", "hills" } })
	local Hills = game:GetService("ReplicatedStorage").Systems.Hills
	local Client = game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Hills
	local Config = require(Hills.Config)
	local row = table.clone(Config.ByKey.g_toon_2)
	row.x, row.z, row.turn = 0, 0, 0
	row.hides = {}
	for i = 1, 12 do
		row.hides[i] = { -40 + (i - 1) % 4 * 13, 150 + math.floor((i - 1) / 4) * 13 }
	end
	local ctx = s.kernel:_context("Hills")
	local bed = require(Client.Bed).new(ctx, row)
	s.Core.World.Kit:Ready(bed:Names(), 100)
	for _, d in s.workspace:GetDescendants() do
		if d:IsA("BasePart") and d.Size.X > 400 then
			d.Color = Color3.fromRGB(99, 201, 69)
		end
	end
	local horse = s.Core.Critters.New({ line = "mossbun", form = 2, size = 8, still = true })
	horse:Place(CFrame.lookAt(Vector3.new(-70, 0, 190), Vector3.new(0, 0, 0)))
	bed:Show(true)
	local function shot(name, from, to, fov)
		s:Camera(CFrame.lookAt(from, to), fov)
		s:Step(1 / 60)
		s:Shot(name)
	end
	bed:Pose({ now = 1, face = "asleep", up = 0 })
	shot("asleep, from a horse", Vector3.new(-88, 14, 216), Vector3.new(0, 62, 0), 62)
	shot("asleep, the side", Vector3.new(210, 70, 60), Vector3.new(0, 50, 0), 60)
	local tufts = require(Client.Tufts).new(ctx, bed)
	bed:Pose({ now = 2, face = "awake", up = 1, ear = { 14, 4 } })
	tufts:Step({ 20, 40, 0, 10 }, 2)
	shot("it itches", Vector3.new(-40, 40, 230), Vector3.new(0, 55, 0), 58)
	tufts:Destroy()
	local now = ctx:Now()
	local way = require(Client.Ways).new(ctx, row, function()
		return 0
	end)
	local see = {
		size = 0,
		mood = "hide",
		leg = { x0 = 0, z0 = 0, x1 = -14, z1 = 163, at = now - 9, till = now - 2.5 },
	}
	way:Step(CFrame.new(), now, see)
	shot("one of them sneezes", Vector3.new(-20, 14, 214), Vector3.new(-18, 5, 160), 55)
end
