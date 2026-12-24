--!native
--!optimize 2
--[[
	Writer: turns a Land into smooth terrain, 32 x 32 columns at a time, 16 voxels (64 studs) thick under the surface.

		Writer.slots(terrain)                                    the ground looks of all zones
		Writer.world(terrain, land, { budget?, order?, near? }) -> report
		    budget  seconds of work a frame; nil = as fast as it goes (one breath every half second)
		    near    fn(chunk count) called once when the middle 512 x 512 studs are there
		Writer.region(terrain, heightFn, slotFn, x0, z0, nx, nz, y0, y1) -> seconds
]]

local Land = require(script.Parent.Land)

local Writer = {}

local N = 32 -- columns
local STUDS = N * 4
local THICK = 64
local clamp, floor, ceil, min, max, abs = math.clamp, math.floor, math.ceil, math.min, math.max, math.abs

function Writer.slots(terrain: any)
	for slot, row in Land.Slots do
		terrain:SetMaterialSlot(slot, (Enum.Material :: any)[row[1]], row[2], row[3])
	end
end

local pool: { [number]: any } = {}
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

local grid = table.create((N + 2) * (N + 2), 0)

-- One chunk. Returns voxels written, and seconds spent in the engine call.
local function chunk(terrain: any, land: any, x0: number, z0: number, deep: string?): (number, number)
	local height, W = land.Height, N + 2
	local low, high = math.huge, -math.huge
	for i = 0, N + 1 do
		local x = x0 + (i - 0.5) * 4
		for j = 0, N + 1 do
			local h = height(x, z0 + (j - 0.5) * 4)
			grid[i * W + j + 1] = h
			low, high = min(low, h), max(high, h)
		end
	end
	local wet = low < 0
	local y0 = floor((low - THICK) / 4)
	local y1 = ceil((if wet then max(high, 0) else high) / 4) + 1
	local ny = y1 - y0
	local solid, share, water = tables(ny)
	for i = 1, N do
		local a, b, c = solid[i], share[i], water[i]
		local x = x0 + (i - 0.5) * 4
		for j = 1, N do
			local z = z0 + (j - 0.5) * 4
			local at = i * W + j + 1
			local h = grid[at]
			local slope = max(abs(grid[at + W] - grid[at - W]), abs(grid[at + 1] - grid[at - 1])) / 8
			local first = 23 + (land.Zone(x, z) - 1) * 4
			local under = first + 2
			local top = if slope > 1.15
				then under
				elseif h < 2 then 35
				elseif land.Path(x, z) > 0.5 then first + 3
				elseif land.Patch(x, z) then first + 1
				else first
			-- in voxels above the floor of this chunk; the engine draws the skin 1.96 studs higher than the filling says
			local surface = (h - 1.96) / 4 - y0
			for y = 1, ny do
				local full = clamp(surface - y + 1, 0, 1)
				b[y][j] = full
				a[y][j] = if full == 0 then 0 elseif surface - y < 3 then top else under
				if wet then
					c[y][j] = if y + y0 <= 0 and full < 1 then 1 else 0
				end
			end
		end
	end
	local region = Region3.new(Vector3.new(x0, y0 * 4, z0), Vector3.new(x0 + STUDS, y1 * 4, z0 + STUDS))
	local began = os.clock()
	terrain:WriteVoxelChannels(
		region,
		4,
		if wet
			then { SolidMaterialIndex = solid, SolidOccupancy = share, LiquidOccupancy = water }
			else { SolidMaterialIndex = solid, SolidOccupancy = share }
	)
	return N * N * ny, os.clock() - began
end

function Writer.world(terrain: any, land: any, options: any?): any
	options = options or {}
	local list, half = {}, land.size / 2
	for x = -half, half - 1, STUDS do
		for z = -half, half - 1, STUDS do
			table.insert(list, { x, z, max(abs(x + STUDS / 2), abs(z + STUDS / 2)) })
		end
	end
	table.sort(list, function(a, b)
		if a[3] ~= b[3] then
			return a[3] < b[3]
		end
		return if a[1] ~= b[1] then a[1] < b[1] else a[2] < b[2]
	end)
	local budget = options.budget or 0.5
	local began, slice = os.clock(), os.clock()
	local work, engine, worst, voxels, frames, longest, near = 0, 0, 0, 0, 0, 0, nil
	for index, row in list do
		if not near and row[3] > 256 then
			near = os.clock() - began
			if options.near then
				options.near()
			end
		end
		local start = os.clock()
		-- a chunk is never cut in two: stop when the longest so far would not fit any more
		if start - slice + longest > budget and start > slice then
			worst = max(worst, start - slice)
			work += start - slice
			frames += 1
			task.wait()
			slice = os.clock()
			start = slice
		end
		local count, spent = chunk(terrain, land, row[1], row[2])
		voxels += count
		engine += spent
		longest = max(longest, os.clock() - start)
	end
	work += os.clock() - slice
	worst = max(worst, os.clock() - slice)
	return {
		seconds = os.clock() - began,
		work = work,
		engine = engine,
		worstSlice = worst,
		longestChunk = longest,
		frames = frames,
		chunks = #list,
		voxels = voxels,
		near = near,
	}
end

function Writer.region(terrain: any, land: any, chunks: { { number } }): number
	local began = os.clock()
	for _, at in chunks do
		chunk(terrain, land, at[1], at[2])
	end
	return os.clock() - began
end

return Writer
