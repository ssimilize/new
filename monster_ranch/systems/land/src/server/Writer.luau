--!native
--!optimize 2
--[[
	Writer: makes the terrain of the Patchwork from Ground.Fine, 32 x 32 columns at a time, from the start outward, a few
	milliseconds a frame. The players' machines get it from the engine as they come near.

		Writer.world(terrain, near) -> report      near() once when everything within Config.STAND studs of the start is there
		Writer.chunk(terrain, cx, cz)              one piece of 128 x 128 studs again
		Writer.slots(terrain)                      the looks of the ground (Palette)

	The engine draws the skin higher than the filling says: LIFT, measured (README).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Land.Config)
local Fold = require(ReplicatedStorage.Systems.Land.Fold)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Palette = require(ReplicatedStorage.Systems.Land.Palette)

local Writer = {}

local N = 32
local W = N + 2
local STUDS = N * 4
local LIFT = 1.96
local clamp, floor, ceil, min, max, abs = math.clamp, math.floor, math.ceil, math.min, math.max, math.abs

function Writer.slots(terrain: any)
	for slot, row in Palette.Slots do
		terrain:SetMaterialSlot(slot, (Enum.Material :: any)[row[1]], row[2], row[3])
	end
	terrain.WaterColor = Color3.fromRGB(38, 176, 224)
	terrain.WaterTransparency = 0.35
	terrain.WaterReflectance = 0.12
	terrain.WaterWaveSize = 0.08
	terrain.WaterWaveSpeed = 8
end

-- Tables for the engine call, one set for each height, used again and again.
local pool: { [number]: { any } } = {}
local function tables(ny: number): (any, any, any)
	local set = pool[ny]
	if not set then
		set = {}
		for i = 1, 3 do
			local cube = table.create(N)
			for x = 1, N do
				local wall = table.create(ny)
				for y = 1, ny do
					wall[y] = table.create(N, 0)
				end
				cube[x] = wall
			end
			set[i] = cube
		end
		pool[ny] = set
	end
	return set[1], set[2], set[3]
end

local heights, ways = table.create(W * W, 0), table.create(W * W, 0)

function Writer.chunk(terrain: any, cx: number, cz: number)
	local x0, z0 = cx * STUDS, cz * STUDS
	local fine, look = Ground.Fine, Ground.Look
	local low, high = math.huge, -math.huge
	for i = 0, N + 1 do
		local x = x0 + (i - 0.5) * 4
		for j = 0, N + 1 do
			local h, road = fine(x, z0 + (j - 0.5) * 4)
			local at = i * W + j + 1
			heights[at], ways[at] = h, road
			low, high = min(low, h), max(high, h)
		end
	end
	local own = buffer.create(N * N * 2)
	local wet = low < 0
	local y0 = floor((low - Config.THICK) / 4)
	local y1 = ceil((if wet then max(high, 0) else high) / 4) + 1
	local ny = y1 - y0
	local solid, share, water = tables(ny)
	for i = 1, N do
		local a, b, c = solid[i], share[i], water[i]
		local x = x0 + (i - 0.5) * 4
		for j = 1, N do
			local at = i * W + j + 1
			local h = heights[at]
			buffer.writei16(own, ((i - 1) * N + j - 1) * 2, clamp(floor(h * 64 + 0.5), -32768, 32767))
			local slope = max(abs(heights[at + W] - heights[at - W]), abs(heights[at + 1] - heights[at - 1]))
				/ 8
			local top = look(x, z0 + (j - 0.5) * 4, h, slope, ways[at])
			-- in voxels above the floor of this chunk
			local surface = (h - LIFT) / 4 - y0
			for y = 1, ny do
				local full = clamp(surface - y + 1, 0, 1)
				b[y][j] = full
				a[y][j] = if full == 0 then 0 else top
				if wet then
					c[y][j] = if y + y0 <= 0 and full < 1 then 1 else 0
				end
			end
		end
	end
	Ground.Keep(cx, cz, own)
	terrain:WriteVoxelChannels(
		Region3.new(Vector3.new(x0, y0 * 4, z0), Vector3.new(x0 + STUDS, y1 * 4, z0 + STUDS)),
		4,
		if wet
			then { SolidMaterialIndex = solid, SolidOccupancy = share, LiquidOccupancy = water }
			else { SolidMaterialIndex = solid, SolidOccupancy = share }
	)
end

function Writer.world(terrain: any, near: (() -> ())?): any
	Writer.slots(terrain)
	local list, half = {}, ceil((Lands.HALF + 64) / STUDS)
	for cx = -half, half - 1 do
		for cz = -half, half - 1 do
			local x, z = (cx + 0.5) * STUDS, (cz + 0.5) * STUDS
			if Fold.depth(x, z) < Fold.BLANK then -- deep in the cloud the far shape of the map is enough (client/Far)
				table.insert(list, { cx, cz, x * x + z * z })
			end
		end
	end
	table.sort(list, function(a, b)
		if a[3] ~= b[3] then
			return a[3] < b[3]
		end
		return if a[1] ~= b[1] then a[1] < b[1] else a[2] < b[2]
	end)
	local began = os.clock()
	local slice, longest, worst, frames, work = began, 0, 0, 0, 0
	local told = false
	local reach = (Config.STAND + STUDS * 0.7) ^ 2
	for _, row in list do
		if not told and row[3] > reach then
			told = true
			if near then
				near()
			end
		end
		local start = os.clock()
		-- a chunk is never cut in two: stop when the longest so far would not fit any more
		if start - slice + longest > Config.BUDGET and start > slice then
			worst = max(worst, start - slice)
			work += start - slice
			frames += 1
			task.wait()
			slice = os.clock()
			start = slice
		end
		Writer.chunk(terrain, row[1], row[2])
		-- the first ones are slow because the lands are read; that is no measure for the others
		longest = max(longest * 0.98, os.clock() - start)
	end
	return { seconds = os.clock() - began, work = work, worst = worst, frames = frames, chunks = #list }
end

return Writer
