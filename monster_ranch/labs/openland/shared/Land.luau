--!native
--!optimize 2
--[[
	Land: one square world as pure numbers. The same function serves the server (voxels), the client (far shell, what
	stands where) and later any rule that asks how high the ground is.

		local land = Land.new(size, seed)      size in studs, the middle is 0, 0; water stands at height 0
		land.Height(x, z) -> studs             land.Zone(x, z) -> 1 toon, 2 plush, 3 clay
		land.Path(x, z) -> 0..1                how much of a way lies here
		Land.Slots                             [slot] = { zone, kind, base material, variant, colour }
]]

local Land = {}

local noise, abs, clamp, floor, min, max, sqrt, sin =
	math.noise, math.abs, math.clamp, math.floor, math.min, math.max, math.sqrt, math.sin

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

-- Four slots a zone: top, patches, cliff, way. 35 is the bed of the lakes.
Land.Slots = {
	[23] = { "Grass", "OL_Flat", rgb(0x74DB4C) },
	[24] = { "Grass", "OL_Flat", rgb(0x53C23B) },
	[25] = { "Rock", "OL_FlatRock", rgb(0xC98A4B) },
	[26] = { "Ground", "OL_FlatGround", rgb(0xFFE3A1) },
	[27] = { "Snow", "OL_Felt", rgb(0xFFB3C7) },
	[28] = { "Snow", "OL_Felt", rgb(0xC9B3FF) },
	[29] = { "Snow", "OL_Felt", rgb(0xFF8FA8) },
	[30] = { "Snow", "OL_Felt", rgb(0xFFF0D8) },
	[31] = { "Sandstone", "OL_Clay", rgb(0xE8804E) },
	[32] = { "Sandstone", "OL_Clay", rgb(0xD9653A) },
	[33] = { "Sandstone", "OL_Clay", rgb(0xB9502F) },
	[34] = { "Sandstone", "OL_Clay", rgb(0xFFC27A) },
	[35] = { "Sand", "OL_FlatSand", rgb(0xFFE7B0) },
}

function Land.new(size: number, seed: number)
	local land = { size = size, seed = seed }
	local s = seed * 13.37 % 1000
	local half = size / 2
	local lakeX, lakeZ, lakeR = 0.17 * size, -0.12 * size, 0.085 * size

	local function way(x: number): number
		return sin(x / 310 + s) * 150 + sin(x / 97 + s * 2) * 28
	end

	local function path(x: number, z: number): number
		local d = min(abs(z - way(x)), abs(x - way(z + 777)))
		return clamp((17 - d) / 9, 0, 1)
	end

	local function height(x: number, z: number): number
		-- wide swells, hills, small bumps
		local broad = noise(x / 830, z / 830, s) * 78
		local hills = noise(x / 270, z / 270, s + 7) * 40
		local bumps = noise(x / 74, z / 74, s + 19) * 5
		local h = 38 + broad + hills
		-- terraces: where the mask is on, the hill becomes steps of 34 studs with steep fronts
		local mask = clamp(noise(x / 610, z / 610, s + 31) * 5 - 0.4, 0, 1)
		if mask > 0 then
			local step = h / 34
			local whole = floor(step)
			local part = clamp((step - whole - 0.42) / 0.16, 0, 1)
			h += ((whole + part * part * (3 - 2 * part)) * 34 - h) * mask
		end
		-- one large lake
		local dx, dz = x - lakeX, z - lakeZ
		local lake = clamp(1.25 - sqrt(dx * dx + dz * dz) / lakeR, 0, 1)
		h += (-26 - h) * lake * lake * (3 - 2 * lake)
		-- a wall of cliffs around the world
		local rim = clamp((max(abs(x), abs(z)) - half + 150) / 90, 0, 1)
		h += rim * rim * (3 - 2 * rim) * 95
		-- ways are smooth and lie a little deeper
		local p = path(x, z)
		return h + bumps * (1 - p) - p * 1.5
	end

	function land.Zone(x: number, z: number): number
		local at = (x + noise(z / 160, s) * 90) / size
		return if at < -1 / 6 then 1 elseif at < 1 / 6 then 2 else 3
	end
	function land.Patch(x: number, z: number): boolean
		return noise(x / 58, z / 58, s + 50) > 0.18
	end
	land.Height, land.Path = height, path
	return land
end

return Land
