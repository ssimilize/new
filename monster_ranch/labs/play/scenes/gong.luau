-- The gong (NUMBERS.md 14.11): twenty bots who ride, sixty monsters and twenty hills around the player, at the weakest quality.
-- First as Critters/Limits has it, then with room for everybody. What a frame, the memory and the picture itself then cost.
-- Goal: 30 pictures a second and 600 MB on the weakest phone; here only the difference to the empty meadow counts. Lane engine.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")

local FAMILIES = {
	"staticat",
	"mossbun",
	"drizzlet",
	"jellow",
	"mochibun",
	"inklet",
	"bubblin",
	"pengling",
	"yetikit",
	"cindlet",
}

return {
	seconds = 110,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local core = Players.LocalPlayer.PlayerScripts.Core
		local Critters = require(core.Critters) :: any
		local Play = require(ReplicatedStorage.PlayLab.Play)
		stage.call("pref", { name = "Auto", value = false })
		stage.call("pref", { name = "Quality", value = 1 })
		Workspace:SetAttribute("PlayStep", "empty")

		local function pose(): (number, number)
			for _, row in stage.call("costs") or {} do
				if row.name == "Critters.Pose" then
					return row.averageMs * row.calls, row.calls
				end
			end
			return 0, 0
		end
		local function look(name: string)
			task.wait(6) -- bodies are built while we wait
			local spent, calls = pose()
			local stop = Play.Frames()
			local drawn, triangles, gpu, cpu, n = 0, 0, 0, 0, 0
			local till = os.clock() + 8
			while os.clock() < till do
				task.wait(0.25)
				pcall(function()
					local s = Stats :: any
					drawn += s.SceneDrawcallCount
					triangles += s.SceneTriangleCount
					gpu += s.RenderGPUFrameTime
					cpu += s.RenderCPUFrameTime
					n += 1
				end)
			end
			local frames, memory, bodies = stop(), Play.Memory(), Critters.Stats()
			local after, more = pose()
			n = math.max(n, 1)
			stage.note(
				name,
				string.format(
					"%.0f fps, median %.1f ms, 95 %% %.1f; pose %.2f ms a frame; draws %.0f, triangles %.0f k, gpu %.2f ms, cpu %.2f ms; full %d, light %d, off %d, bodies %.0f MB; heap %.0f MB, meshes %d, pictures %d, whole %.0f MB",
					frames.fps,
					frames.ms or 0,
					frames.p95 or 0,
					(after - spent) / math.max(more - calls, 1),
					drawn / n,
					triangles / n / 1000,
					gpu / n * 1000,
					cpu / n * 1000,
					bodies.full or 0,
					bodies.light or 0,
					bodies.off or 0,
					bodies.mb or 0,
					memory.heap,
					memory.tags.GraphicsMeshParts or 0,
					memory.tags.GraphicsTexture or 0,
					memory.total
				)
			)
		end
		look("1 empty")

		local root = Players.LocalPlayer.Character:WaitForChild("HumanoidRootPart") :: BasePart
		local rays = RaycastParams.new()
		rays.IgnoreWater = true
		rays.FilterDescendantsInstances = { Players.LocalPlayer.Character }
		local rng = Random.new(1)
		local all = {}
		local function add(far: number, near: number, size: number, form: number)
			local angle = rng:NextNumber(0, math.pi * 2)
			local r = rng:NextNumber(near, far)
			local at = root.Position + Vector3.new(math.cos(angle) * r, 300, math.sin(angle) * r)
			local hit = Workspace:Raycast(at, Vector3.new(0, -900, 0), rays)
			local ground = Vector3.new(at.X, if hit then hit.Position.Y else root.Position.Y, at.Z)
			local critter = Critters.New({
				line = FAMILIES[#all % #FAMILIES + 1],
				form = form,
				size = size,
				own = #all < 3,
			})
			critter:Place(CFrame.lookAt(ground, Vector3.new(root.Position.X, ground.Y, root.Position.Z)))
			table.insert(
				all,
				{ critter = critter, home = ground, r = size * 1.5, at = angle, turn = 2 / (size + 4) }
			)
			if #all % 4 == 0 then
				task.wait()
			end
		end
		for _ = 1, 20 do -- ridden by somebody
			add(60, 15, rng:NextNumber(6, 24), 3)
		end
		for _ = 1, 60 do
			add(140, 12, rng:NextNumber(2, 9), rng:NextInteger(1, 3))
		end
		for _ = 1, 20 do
			add(420, 120, rng:NextNumber(60, 150), 4)
		end
		local walk = RunService.PreRender:Connect(function(dt)
			for i, one in all do
				if i % 2 == 0 then
					one.at += one.turn * dt
					local way = Vector3.new(math.cos(one.at), 0, math.sin(one.at))
					one.critter:Place(CFrame.lookAlong(one.home + way * one.r, Vector3.new(-way.Z, 0, way.X)))
				end
			end
		end)
		Workspace:SetAttribute("PlayStep", "crowd")
		look("2 crowd, limits of today")

		local world = Critters.World
		local was = world.limits
		world.limits = { { full = 4, light = 100, mb = 50, keep = 4, idle = 20 }, was[2], was[3] }
		Workspace:SetAttribute("PlayStep", "everybody")
		look("3 crowd, everybody drawn")
		world.limits = { { full = 0, light = 100, mb = 50, keep = 0, idle = 5 }, was[2], was[3] }
		look("4 crowd, everybody light")

		walk:Disconnect()
		world.limits = was
		for _, one in all do
			one.critter:Destroy()
		end
		Workspace:SetAttribute("PlayStep", "gone")
		task.wait(12)
		look("5 gone again")
	end,
}
