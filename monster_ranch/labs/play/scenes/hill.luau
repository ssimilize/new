--# selene: allow(mixed_table)
-- Bolster wakes with twenty riders around him, at the weakest quality (lane hills). One client. What a frame costs while he sleeps, in the fourteen
-- seconds of waking (gong, birds, he stands, he lies down again and itches), and after that. A film: start the recording at PlayStep "asleep".
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local KEY = "g_toon_1"
local FAMILIES = { "mossbun", "budling", "pebblet", "emberkit", "mochibun", "inklet" }

local function bed(): CFrame
	local row = (require :: any)(ReplicatedStorage.Systems.Hills.Config).ByKey[KEY]
	return CFrame.new(row.x, 8, row.z) * CFrame.Angles(0, math.rad(row.turn), 0)
end

return {
	seconds = 95,
	server = function(stage)
		local player = stage.players[1]
		pcall(
			stage.call,
			"call",
			{ userId = player.UserId, action = "Story.Seen", payload = { step = "mama" } }
		)
		local at = (bed() * CFrame.new(-60, 0, 215)).Position
		stage.call("system", { system = "Mount", method = "Put", args = { player, at.X, 9, at.Z, "lab" } })
		task.wait(25) -- the land comes, bodies are built
		workspace:SetAttribute("PlayStep", "asleep")
		task.wait(14)
		stage.call("system", { system = "Hills", method = "Wake", args = { KEY } })
		workspace:SetAttribute("PlayStep", "waking")
		task.wait(14)
		workspace:SetAttribute("PlayStep", "itch")
		task.wait(22)
		local own = stage.call("system", { system = "Hills", method = "Stats" })[1]
		workspace:SetAttribute(
			"PlayHills",
			string.format("%.3f ms a step, at most %.2f", own.ms or 0, own.most or 0)
		)
		workspace:SetAttribute("PlayStep", "end")
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local core = Players.LocalPlayer.PlayerScripts.Core
		local Critters = require(core.Critters) :: any
		local Play = require(ReplicatedStorage.PlayLab.Play)
		stage.call("pref", { name = "Auto", value = false })
		stage.call("pref", { name = "Quality", value = 1 })
		local home = bed()

		local rays = RaycastParams.new()
		rays.IgnoreWater = true
		rays.FilterDescendantsInstances = { Players.LocalPlayer.Character }
		local riders = {}
		for i = 1, 20 do
			local size = if i % 5 == 0 then 24 elseif i % 2 == 0 then 8 else 2.6
			riders[i] = {
				critter = Critters.New({
					line = FAMILIES[i % #FAMILIES + 1],
					form = if size > 20 then 3 elseif size > 5 then 2 else 1,
					size = size,
				}),
				at = i / 20 * math.pi * 1.4 - math.pi * 0.7,
				far = 150 + i % 4 * 22,
				size = size,
				y = 8,
				look = 0,
			}
			task.wait()
		end
		local walk = RunService.PreRender:Connect(function(dt)
			for i, one in riders do
				one.at += (if i % 2 == 0 then 1 else -1) * (10 + one.size) / one.far * dt
				local way = Vector3.new(math.sin(one.at), 0, math.cos(one.at))
				local p = home * (way * one.far)
				one.look -= dt
				if one.look <= 0 then
					one.look = 0.3 + i * 0.01
					local hit = workspace:Raycast(Vector3.new(p.X, 200, p.Z), Vector3.new(0, -300, 0), rays)
					one.y = if hit then hit.Position.Y else 8
				end
				one.critter:Place(
					CFrame.lookAt(Vector3.new(p.X, one.y, p.Z), Vector3.new(home.X, one.y, home.Z))
				)
			end
		end)

		local function step(name: string, till: string)
			while workspace:GetAttribute("PlayStep") ~= name do
				task.wait()
			end
			local stop = Play.Frames()
			local cpu, gpu, triangles, draws, n = 0, 0, 0, 0, 0
			while workspace:GetAttribute("PlayStep") ~= till do
				task.wait(0.25)
				pcall(function()
					local s = Stats :: any
					cpu += s.RenderCPUFrameTime
					gpu += s.RenderGPUFrameTime
					triangles += s.SceneTriangleCount
					draws += s.SceneDrawcallCount
					n += 1
				end)
			end
			n = math.max(n, 1)
			local frames, memory = stop(), Play.Memory()
			stage.note(
				name,
				string.format(
					"%.0f fps, median %.1f ms, 95 %% %.1f, worst %.0f, over 33 ms: %d; draws %.0f, triangles %.0f k, cpu %.2f ms, gpu %.2f ms; heap %.0f MB, whole %.0f MB",
					frames.fps,
					frames.ms or 0,
					frames.p95 or 0,
					frames.worst or 0,
					frames.over33 or 0,
					draws / n,
					triangles / n / 1000,
					cpu / n * 1000,
					gpu / n * 1000,
					memory.heap,
					memory.total
				)
			)
		end
		step("asleep", "waking")
		step("waking", "itch")
		step("itch", "end")
		stage.note("server", workspace:GetAttribute("PlayHills"))
		walk:Disconnect()
		for _, one in riders do
			one.critter:Destroy()
		end
	end,
}
