--[[
	Probe: measures on the client. All functions wait.
		Probe.frames(seconds) -> numbers of the picture: frame time, script and drawing time, draw calls, triangles, memory
		Probe.solid(x, z, land) -> is the ground here on this client?
		Probe.flight(seconds, land) -> what was missing under and before the flyer (the server moves him)
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats") :: any

local Probe = {}

local TAGS = {
	"TerrainVoxels",
	"GraphicsTerrain",
	"GraphicsMeshParts",
	"GraphicsTexture",
	"GraphicsParts",
	"GraphicsSpatialHash",
	"Instances",
	"LuaHeap",
	"PhysicsParts",
	"PhysicsCollision",
	"GeometryCSG",
}

function Probe.memory(): any
	local out = { total = math.floor(Stats:GetTotalMemoryUsageMb()) }
	for _, tag in TAGS do
		local ok, value = pcall(function()
			return Stats:GetMemoryUsageMbForTag((Enum.DeveloperMemoryTag :: any)[tag])
		end)
		out[tag] = if ok then math.floor(value * 10) / 10 else nil
	end
	return out
end

function Probe.frames(seconds: number): any
	local list, cpu, gpu, calls, tris, shadow = {}, 0, 0, 0, 0, 0
	local till = os.clock() + seconds
	repeat
		local dt = RunService.RenderStepped:Wait()
		table.insert(list, dt * 1000)
		cpu += Stats.RenderCPUFrameTime
		gpu += Stats.RenderGPUFrameTime
		calls += Stats.SceneDrawcallCount
		tris += Stats.SceneTriangleCount
		shadow += Stats.ShadowsDrawcallCount
	until os.clock() > till
	local n, sum = #list, 0
	for _, v in list do
		sum += v
	end
	table.sort(list)
	local function round(v: number, d: number): number
		return math.floor(v * d + 0.5) / d
	end
	return {
		frames = n,
		average = round(sum / n, 10),
		p95 = round(list[math.max(1, math.floor(n * 0.95))], 10),
		worst = round(list[n], 10),
		renderCpuMs = round(cpu / n * 1000, 10),
		renderGpuMs = round(gpu / n * 1000, 10),
		drawCalls = math.floor(calls / n),
		shadowCalls = math.floor(shadow / n),
		triangles = math.floor(tris / n),
		size = tostring(workspace.CurrentCamera.ViewportSize),
	}
end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { workspace.Terrain }
params.IgnoreWater = true

function Probe.solid(x: number, z: number, land: any): boolean
	local h = land.Height(x, z)
	return workspace:Raycast(Vector3.new(x, h + 60, z), Vector3.new(0, -130, 0), params) ~= nil
end

function Probe.flight(seconds: number, land: any): any
	local player = Players.LocalPlayer
	local ahead = { 0, 128, 256, 512, 768, 1000 }
	local missing = table.create(#ahead, 0)
	local frames, paused, last, speed, worst = 0, 0, nil, 0, 0
	local till = os.clock() + seconds
	repeat
		local dt = RunService.RenderStepped:Wait()
		local character = player.Character
		local at = character and character:GetPivot().Position
		if at and last and dt > 0 then
			local step = at - last
			step = Vector3.new(step.X, 0, step.Z)
			if step.Magnitude > 0.01 then
				frames += 1
				speed += step.Magnitude / dt
				worst = math.max(worst, dt)
				paused += if player.GameplayPaused then 1 else 0
				local way = step.Unit
				for i, far in ahead do
					local p = at + way * far
					if
						math.max(math.abs(p.X), math.abs(p.Z)) < land.size / 2 - 8
						and not Probe.solid(p.X, p.Z, land)
					then
						missing[i] += 1
					end
				end
			end
		end
		last = at
	until os.clock() > till
	local out: any =
		{ frames = frames, speed = speed / math.max(frames, 1), paused = paused, worst = worst * 1000 }
	for i, far in ahead do
		out["missing" .. far] = missing[i]
	end
	return out
end

return Probe
