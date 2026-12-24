--!native
--!optimize 2
--[[
	Ebb: takes the water out of a basin (shared/Tide) and lets it in again: only the water of the terrain is written, a square of
	128 studs at a time, a few a tick, those that lag most first.

		Ebb.new(terrain, region?) -> ebb      ebb:Step(now) -> squares written
		                                      region(low, high): Region3.new; a spec, which has none, gives its own
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Land.Config)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Tide = require(ReplicatedStorage.Systems.Land.Tide)

local floor, clamp = math.floor, math.clamp

local N, STUD = 32, 4
local WIDE = N * STUD
local STEP = 0.5 -- studs: finer than this nobody sees
local LIFT = 1.96 -- see Writer

local Ebb = {}
Ebb.__index = Ebb

function Ebb.new(terrain: any, region: ((Vector3, Vector3) -> any)?)
	local squares = {}
	for _, basin in Tide.List do
		local layers = -basin.low // STUD
		for cx = floor((basin.x - basin.r) / WIDE), floor((basin.x + basin.r) / WIDE) do
			for cz = floor((basin.z - basin.r) / WIDE), floor((basin.z + basin.r) / WIDE) do
				-- the nearest corner of the square to the middle: does the circle touch it?
				local x = clamp(basin.x, cx * WIDE, (cx + 1) * WIDE)
				local z = clamp(basin.z, cz * WIDE, (cz + 1) * WIDE)
				if Tide.In(basin, x, z) then
					table.insert(squares, { basin = basin, cx = cx, cz = cz, layers = layers, level = 0 })
				end
			end
		end
	end
	return setmetatable({ _terrain = terrain, _region = region or Region3.new, _squares = squares }, Ebb)
end

local function write(self: any, square: any, level: number)
	local basin, layers = square.basin, square.layers
	local x0, z0 = square.cx * WIDE, square.cz * WIDE
	local cube = table.create(N)
	for i = 1, N do
		local x = x0 + (i - 0.5) * STUD
		local wall = table.create(layers)
		for y = 1, layers do
			wall[y] = table.create(N, 0)
		end
		for j = 1, N do
			local z = z0 + (j - 0.5) * STUD
			local surface = Ground.Floor(x, z) - LIFT
			local own = if Tide.In(basin, x, z) then level else 0
			for y = 1, layers do
				local low = basin.low + (y - 1) * STUD
				if surface < low + STUD then -- not full of ground
					wall[y][j] = clamp((own - low) / STUD, 0, 1)
				end
			end
		end
		cube[i] = wall
	end
	self._terrain:WriteVoxelChannels(
		self._region(Vector3.new(x0, basin.low, z0), Vector3.new(x0 + WIDE, 0, z0 + WIDE)),
		STUD,
		{ LiquidOccupancy = cube }
	)
	square.level = level
end

function Ebb:Step(now: number): number
	local done = 0
	while done < Config.EBB do
		local most, worst, level = STEP * 0.5, nil, 0
		for _, square in self._squares do
			local want = floor(Tide.level(square.basin.id, now) / STEP + 0.5) * STEP
			local lag = math.abs(square.level - want)
			if lag > most then
				most, worst, level = lag, square, want
			end
		end
		if not worst then
			break
		end
		write(self, worst, level)
		done += 1
	end
	return done
end

return Ebb
